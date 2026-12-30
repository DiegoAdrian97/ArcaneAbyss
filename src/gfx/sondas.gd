class_name Sondas
extends Node
## Reflejos locales bajo techo: casas, salas de mazmorra y cuevas anotan su caja (grupo "sonda") y las pocas sondas
## vivas se reparten entre las más cercanas a la cámara. Se pueblan de a una por cuadro. Tope por calidad (0 = nada).

const GROUP := &"sonda"
const RANGE := 30.0
const PERIOD := 0.5

var _probes: Array[ReflectionProbe] = []
var _held: Array[Node3D] = [] ## zona de cada sonda (null = libre)
var _queue: Array[Node3D] = []
var _clock := 0.0


## Anota `zone` con su caja en metros locales.
static func mark(zone: Node3D, box: AABB) -> void:
	zone.set_meta(GROUP, box)
	zone.add_to_group(GROUP)


func _process(delta: float) -> void:
	_clock -= delta
	if _clock <= 0.0:
		_clock = PERIOD
		var cam := get_viewport().get_camera_3d()
		if cam != null:
			_choose(cam.global_position, int(GfxQuality.get_value("sondas")))
	if not _queue.is_empty():
		_place(_queue.pop_front())


## Decide qué zonas tienen sonda: las `limit` más cercanas a menos de RANGE metros.
func _choose(at: Vector3, limit: int) -> void:
	var near: Array[Array] = []
	if limit > 0:
		for n: Node in get_tree().get_nodes_in_group(GROUP):
			var zone := n as Node3D
			if zone == null or not zone.is_visible_in_tree():
				continue
			var box := zone.global_transform * (zone.get_meta(GROUP) as AABB)
			var d := at.distance_to(at.clamp(box.position, box.end))
			if d < RANGE:
				near.append([d, at.distance_squared_to(box.get_center()), zone])
		near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
		near.resize(mini(near.size(), limit))
	var wanted := near.map(func(row: Array) -> Node3D: return row[2])
	while _probes.size() > limit:
		_probes.pop_back().queue_free()
		_held.pop_back()
	for i in _held.size():
		if not is_instance_valid(_held[i]) or not wanted.has(_held[i]):
			_held[i] = null
			_probes[i].visible = false
	_queue.clear()
	for zone: Node3D in wanted:
		if not _held.has(zone):
			_queue.append(zone)


func _place(zone: Node3D) -> void:
	if not is_instance_valid(zone) or not zone.is_inside_tree():
		return
	var i := _held.find(null)
	if i < 0:
		if _probes.size() >= int(GfxQuality.get_value("sondas")):
			return
		var fresh := ReflectionProbe.new()
		fresh.update_mode = ReflectionProbe.UPDATE_ONCE
		fresh.interior = true
		fresh.cull_mask &= ~RayosSol.CAPA
		fresh.box_projection = true
		fresh.enable_shadows = false
		fresh.ambient_mode = ReflectionProbe.AMBIENT_DISABLED # no cambia la luz, solo el reflejo
		add_child(fresh)
		i = _probes.size()
		_probes.append(fresh)
		_held.append(null)
	_held[i] = zone
	var box := zone.get_meta(GROUP) as AABB
	var xf := zone.global_transform
	var probe := _probes[i]
	probe.size = box.size * xf.basis.get_scale().abs()
	probe.max_distance = probe.size.length()
	probe.global_transform = Transform3D(xf.basis.orthonormalized(), xf * box.get_center())
	probe.visible = true
