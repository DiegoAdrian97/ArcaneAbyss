class_name LootDrop
extends Interactable
## Botín en el suelo. Oro y materiales se juntan solos; objetos con F.
## Lo no recogido queda en world.flags[PENDING] y reaparece al volver.

const PENDING := &"botin_pendiente"
const COLORS := {&"comun": Color(0.75, 0.75, 0.72), &"magico": Color(0.35, 0.6, 1.0), &"raro": Color(1.0, 0.85, 0.2), &"conjunto": Color(0.2, 1.0, 0.5),
	&"legendario": Color(1.0, 0.45, 0.05), &"mitico": Color(1.0, 0.15, 0.25)}
const BEAM := {&"comun": 0.0, &"magico": 1.2, &"raro": 2.0, &"conjunto": 4.0, &"legendario": 5.0, &"mitico": 8.0}
const NAMES := {&"oro": "Oro", &"madera": "Madera", &"mineral": "Mineral", &"esencia": "Esencia arcana",
	&"fragmento_runa": "Fragmento de runa", &"hierba": "Hierba"}
const GRAVITY := 14.0

var item: ItemInstance
var resource: StringName
var amount: int = 0
var _velocity := Vector3.ZERO
var _floor_y := 0.0
var _delay := 0.0
var _halo: Node3D

const ANCESTRAL_COLOR := Color(0.72, 0.35, 1.0)

static func resource_name(id: StringName) -> String:
	return NAMES.get(id, String(id).replace("_", " ").capitalize())

static func of_item(it: ItemInstance) -> LootDrop:
	var d := LootDrop.new()
	d.item = it
	d.uid = StringName("botin:" + it.uid)
	return d

static func of_resource(id: StringName, n: int) -> LootDrop:
	var d := LootDrop.new()
	d.resource = id
	d.amount = n
	d.uid = StringName("botin:" + LootService.new_uid())
	return d

## pop = salto físico desde pos.
static func spawn(parent: Node, pos: Vector3, drop: LootDrop, pop: bool = true) -> LootDrop:
	drop.position = pos
	drop._floor_y = pos.y
	if pop:
		var a := randf() * TAU
		drop._velocity = Vector3(cos(a) * 1.6, 4.0, sin(a) * 1.6)
		drop._delay = 0.5
	parent.add_child(drop)
	drop._remember()
	return drop

func _setup() -> void:
	use_size = Vector3(0.7, 0.6, 0.7)
	var rarity := item.rarity if item else &"comun"
	var color: Color = COLORS.get(rarity, Color.WHITE)
	var text := ""
	if item:
		text = item.display_name() + (" x%d" % item.count if item.count > 1 else "")
		prompt = "Recoger " + item.display_name()
		add_child(_shape(LootLook.of_item(item)))
		if item.ancestral: # se reconoce de lejos: otro color, haz doble y astillas girando
			color = ANCESTRAL_COLOR
			_halo = LootLook.halo(color)
			add_child(_halo)
			add_child(beam(color, 10.0, 0.25))
	else:
		color = Color(1.0, 0.8, 0.25) if resource == &"oro" else Color(0.55, 0.85, 0.6)
		text = "%s x%d" % [resource_name(resource), amount]
		# Se junta solo: ni foco ni cartel.
		remove_from_group(&"interactable")
		collision_layer = 0
		add_child(_shape(LootLook.of_resource(resource, amount)))
	add_child(Props.label(text, color, Vector3(0, 0.55, 0)))
	var h: float = BEAM.get(rarity, 0.0)
	if h > 0.0:
		add_child(beam(color, h * 1.4, 0.55))
		add_child(Props.light(color, 0.6, 2.5, Vector3(0, 0.4, 0)))
	if rarity == &"legendario" or rarity == &"mitico":
		sound(StringName("botin_" + rarity))
	elif rarity == &"conjunto":
		sound(&"botin_legendario")

static var _beams: Dictionary = {}

static func beam(color: Color, height: float, width: float) -> MeshInstance3D:
	if not _beams.has(color):
		_beams[color] = MaterialLibrary.shader_material("haz")
		_beams[color].set_shader_parameter(&"color", color)
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height)
	quad.material = _beams[color]
	var mi := MeshInstance3D.new()
	mi.mesh = quad
	mi.position.y = height * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

## Cada cosa cae girada a su manera, siempre igual para el mismo botín.
func _shape(look: Node3D) -> Node3D:
	look.rotation.y = float(absi(hash(uid)) % 628) / 100.0
	return look

func _physics_process(delta: float) -> void:
	if _halo:
		_halo.rotate_y(delta * 1.8)
	if _velocity != Vector3.ZERO:
		var next := position + _velocity * delta
		# Sin esto el salto lo mete adentro de un árbol o una roca y no se puede agarrar.
		var lift := Vector3.UP * 0.3
		var to_next := next - position
		if not _ray(global_position + lift, global_position + lift + Vector3(to_next.x, 0.0, to_next.z) * 4.0).is_empty():
			_velocity.x = 0.0
			_velocity.z = 0.0
			next.x = position.x
			next.z = position.z
		_velocity.y -= GRAVITY * delta
		if _velocity.y < 0.0:
			var hit := _ray(global_position + Vector3.UP * 0.5, global_position + Vector3.DOWN * 0.1)
			var fell := next.y <= _floor_y - 3.0
			if hit.is_empty() and fell:
				# Atravesó el piso o cae por un barranco: se busca el suelo desde arriba.
				var top := Vector3(global_position.x, (get_parent() as Node3D).global_position.y + _floor_y + 1.0, global_position.z)
				hit = _ray(top, top + Vector3.DOWN * 40.0)
			if not hit.is_empty() or fell:
				next.y = (get_parent() as Node3D).to_local(hit.position).y if not hit.is_empty() else _floor_y
				_velocity = Vector3.ZERO
				_remember()
		position = next
		return
	_delay -= delta
	if _delay <= 0.0 and item == null and not is_in_group(&"pickup_auto"):
		add_to_group(&"pickup_auto")

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1))

## Contrato de Interactor para lo automático.
func collect(_player: Node) -> void:
	if item != null or is_queued_for_deletion():
		return
	GameSession.add_resource(resource, amount)
	_forget()

func _use(_player: Node) -> bool:
	if item == null:
		collect(_player)
		return true
	var copy := ItemInstance.from_dict(item.to_dict())
	if not InventoryService.loot(item):
		item = copy
		return false
	use_sound = &"recoger_raro" if item.rarity != &"comun" else &"recoger"
	_forget()
	return true

## En una mazmorra la región sigue siendo la de afuera: se anota aparte para no recrearlo en el valle.
static func place_of(at: Vector3) -> String:
	if Expedition.active():
		return "mazmorra/%s" % GameSession.world.expedition.get(&"seed", 0)
	if not is_instance_valid(World.current) or World.current.continent == null:
		return String(GameSession.world.region)
	var hand := Continent.at_mano(at)
	return String(hand if hand != &"" else Mundo.ficha(at.x, at.z))

func _remember() -> void:
	var all: Dictionary = GameSession.world.flags.get_or_add(PENDING, {})
	all[uid] = {"region": place_of(position), "pos": [position.x, position.y, position.z],
		"item": item.to_dict() if item else {}, "res": String(resource), "n": amount}

func _forget() -> void:
	(GameSession.world.flags.get(PENDING, {}) as Dictionary).erase(uid)
	remove_from_group(&"interactable")
	enabled = false
	queue_free()

## Recrea lo pendiente de una región o de esta mazmorra.
static func restore(parent: Node, here: String) -> void:
	var all: Dictionary = GameSession.world.flags.get(PENDING, {})
	for key: Variant in all.keys():
		var e: Dictionary = all[key]
		var place := String(e.get("region", ""))
		if place != here:
			if place.begins_with("mazmorra/") and not Expedition.active():
				all.erase(key) # esa mazmorra ya no existe
			continue
		var d := LootDrop.new()
		var data: Dictionary = e.get("item", {})
		if data.is_empty():
			d.resource = StringName(e.get("res", ""))
			d.amount = int(e.get("n", 0))
		else:
			d.item = ItemInstance.from_dict(data)
		d.uid = StringName(key)
		var at := JsonUtil.vec3(e.get("pos"))
		if at.y < -500.0: # guardado antes de que cambiara el relieve
			at.y = World.ground_y(at) + 0.4
			e["pos"] = [at.x, at.y, at.z]
		spawn(parent, at, d, false)
