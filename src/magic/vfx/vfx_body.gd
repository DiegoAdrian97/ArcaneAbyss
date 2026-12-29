class_name VfxBody
extends Node3D
## Lo que un hechizo le hace al cuerpo de un enemigo: la piel cambia (cuerpo.gdshader) y las llamas y los arcos
## salen de sus huesos, así lo siguen cuando se mueve. Una por objetivo; se va sola cuando no queda nada.

const SKIN := {&"quemado": &"fuego", &"helado": &"hielo", &"congelado": &"hielo", &"electrizado": &"rayo", &"maldito": &"sombra",
	&"veneno": &"veneno", &"envenenado": &"veneno", &"sangrado": &"sangre"}
const AMOUNT := {&"helado": 0.6, &"congelado": 1.0}
const HIT_SKIN := {&"fuego": &"fuego", &"hielo": &"hielo", &"electricidad": &"rayo", &"oscuridad": &"sombra"}
const SKIP: Array[String] = ["root", "slot", "capa", "toes", "ik", "finger", "dedo", "jaw", "eye"]
const FLAMES := 11
const CUTS := 6

var height := 1.8
var _skel: Skeleton3D
var _bones: PackedInt32Array = []
var _skin: ShaderMaterial
var _hosts: Array[Material] = []
var _naked: Array[MeshInstance3D] = []
var _goal: Dictionary[StringName, float] = {}
var _now: Dictionary[StringName, float] = {}
var _flames: Array[MeshInstance3D] = []
var _ice: Array[MeshInstance3D] = []
var _rim := 0.0
var _cuts: Array[MeshInstance3D] = []
static var _cut_mat: StandardMaterial3D
var _last := Vector3.ZERO
var _lean := Vector3.ZERO

static func of(target: Node3D) -> VfxBody:
	var b := target.get_node_or_null(^"estado_cuerpo") as VfxBody
	if b == null or b.is_queued_for_deletion():
		b = VfxBody.new()
		b.name = "estado_cuerpo"
		target.add_child(b)
		b._bind(target)
	return b

## Prende o apaga un estado.
func hold(id: StringName, on: bool) -> void:
	if not SKIN.has(id):
		return
	_goal[id] = AMOUNT.get(id, 1.0) if on else 0.0
	if not on and id == &"sangrado":
		for c in _cuts:
			c.queue_free()
		_cuts.clear()
	if on and id == &"quemado" and _flames.is_empty():
		_ignite()
	if on and id in [&"helado", &"congelado"]:
		_freeze(1.0 if id == &"helado" else 1.9)

## Un golpe de ese elemento: la piel lo acusa un instante.
func strike(element: StringName) -> void:
	if HIT_SKIN.has(element):
		var id := StringName("golpe_" + element)
		_now[id] = 0.85
		_goal[id] = 0.0
	_rim = 1.0
	_skin.set_shader_parameter(&"borde_color", VfxLib.pal(element)[1])

## Tajo abierto del lado de donde vino el golpe. `dir` en el mundo; `tilt` inclina la marca como la hoja.
func cut(dir: Vector3, tilt: float) -> MeshInstance3D:
	if not _cut_mat:
		_cut_mat = StandardMaterial3D.new()
		_cut_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_cut_mat.albedo_color = Color(0.85, 0.02, 0.03)
		_cut_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	while _cuts.size() >= CUTS:
		(_cuts.pop_front() as MeshInstance3D).queue_free()
	var local := (global_basis.inverse() * dir).slide(Vector3.UP).normalized()
	var out := -local if local != Vector3.ZERO else Vector3.FORWARD
	var side := out.cross(Vector3.UP).normalized()
	var x := side.rotated(out, tilt)
	var mi := VfxLib.part(self, &"ico", _cut_mat, &"", Vector3.ONE)
	var n := _cuts.size()
	var size := height / 1.8
	mi.transform = Transform3D(Basis(x * 0.17 * size, out.cross(x) * 0.014 * size, out * 0.012 * size),
		out * 0.24 * size + side * (float(n % 3) - 1.0) * 0.08 * size + Vector3.UP * height * (0.48 + 0.07 * float(n % 4)))
	_cuts.append(mi)
	return mi

## Puntos repartidos por el cuerpo, en el espacio de este nodo.
func points() -> PackedVector3Array:
	var out := PackedVector3Array()
	if is_instance_valid(_skel):
		var to_me := global_transform.affine_inverse() * _skel.global_transform
		for b in _bones:
			out.append(to_me * _skel.get_bone_global_pose(b).origin)
	else:
		for i in 8:
			out.append(Vector3(cos(i * 2.4) * 0.13, 0.15 + 0.1 * i, sin(i * 2.4) * 0.13) * height)
	return out

func _bind(target: Node3D) -> void:
	height = float(target.get_meta(&"height", 1.8))
	_last = target.global_position if target.is_inside_tree() else Vector3.ZERO
	_skin = VfxLib.mat("cuerpo").duplicate() as ShaderMaterial
	_skin.set_shader_parameter(&"alto", height)
	var model: Variant = target.get(&"model")
	var root: Node = model if model is Node3D and is_instance_valid(model) else target
	for m: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if is_ancestor_of(m) or m.has_meta(&"dissolve") or m.get_parent() is VfxNode:
			continue
		if m.material_overlay == null:
			m.material_overlay = _skin
			_naked.append(m)
		elif not _hosts.has(m.material_overlay) and m.material_overlay != _skin:
			_hosts.append(m.material_overlay)
			m.material_overlay.next_pass = _skin
	var found := root.find_children("*", "Skeleton3D", true, false)
	if not found.is_empty():
		_skel = found[0]
		_pick_bones()

## Los huesos más separados entre sí: cubre cabeza, torso y extremidades en cualquier esqueleto.
func _pick_bones() -> void:
	var all: Array[int] = []
	for b in _skel.get_bone_count():
		var n := _skel.get_bone_name(b).to_lower()
		if not SKIP.any(func(s: String) -> bool: return n.contains(s)):
			all.append(b)
	if all.is_empty():
		_skel = null
		return
	var at := func(b: int) -> Vector3: return _skel.get_bone_global_rest(b).origin
	var centre := Vector3.ZERO
	for b in all:
		centre += at.call(b) / all.size()
	all.sort_custom(func(a: int, b: int) -> bool: return (at.call(a) as Vector3).distance_squared_to(centre) < (at.call(b) as Vector3).distance_squared_to(centre))
	_bones.append(all.pop_front())
	while _bones.size() < FLAMES and not all.is_empty():
		var best := 0
		var far := -1.0
		for i in all.size():
			var near := INF
			for b in _bones:
				near = minf(near, (at.call(all[i]) as Vector3).distance_squared_to(at.call(b)))
			if near > far:
				far = near
				best = i
		_bones.append(all[best])
		all.remove_at(best)

func _ignite() -> void:
	VfxElements.seed_rng(hash(get_parent().name))
	var n := points().size()
	for i in FLAMES + 3: # las últimas refuerzan el centro del cuerpo
		var core := i >= FLAMES or i == 0
		var w := height * (0.1 if core else 0.055)
		var f := VfxElements.flame(self, &"fuego", Vector3.ZERO, Vector3.UP, w, w * (4.4 if core else 4.0), 2.1)
		f.set_meta(&"base", Vector3(w, w * (4.4 if core else 4.0), w))
		f.set_meta(&"hueso", i % n if i < FLAMES else (i - FLAMES) % mini(3, n))
		f.set_meta(&"giro", i * 2.4)
		_flames.append(f)

## Cristales clavados en el cuerpo, hacia afuera; congelado de verdad son más grandes.
func _freeze(size: float) -> void:
	if _ice.is_empty():
		VfxElements.seed_rng(hash(get_parent().name) + 5)
		var n := points().size()
		for i in FLAMES + 5:
			var w := height * VfxElements.rf(0.022, 0.036)
			var c := VfxElements.shard(self, Vector3.ZERO, Vector3.UP, w, w * VfxElements.rf(3.2, 5.0))
			c.set_meta(&"base", c.scale)
			c.set_meta(&"hueso", i % n)
			c.set_meta(&"giro", i * 2.4)
			_ice.append(c)
	for c in _ice:
		c.set_meta(&"grande", size)

func _process(delta: float) -> void:
	for id: StringName in _goal:
		# La escarcha crece a la vista; lo demás prende enseguida.
		var fast := 3.0
		if id.begins_with("golpe_"):
			fast = 1.6
		elif id in [&"helado", &"congelado"] and _goal[id] > _now.get(id, 0.0):
			fast = 0.55
		_now[id] = move_toward(_now.get(id, 0.0), _goal[id], delta * fast)
	_rim = maxf(0.0, _rim - delta * 4.0)
	_skin.set_shader_parameter(&"borde", _rim)
	var skin := {&"fuego": 0.0, &"hielo": 0.0, &"rayo": 0.0, &"sombra": 0.0, &"veneno": 0.0, &"sangre": 0.0}
	var alive := _rim > 0.0
	for id: StringName in _now:
		var ch: StringName = SKIN.get(id, HIT_SKIN.get(StringName(id.trim_prefix("golpe_")), &""))
		skin[ch] = maxf(skin[ch], _now[id])
		alive = alive or _now[id] > 0.0 or _goal[id] > 0.0
	for ch: StringName in skin:
		_skin.set_shader_parameter(ch, skin[ch])
	if not alive:
		_strip()
		queue_free()
		return
	if not _flames.is_empty():
		_burn(delta)
	if not _ice.is_empty():
		if _goal.get(&"helado", 0.0) <= 0.0 and _goal.get(&"congelado", 0.0) <= 0.0:
			_crack()
		else:
			_crust()

## Se fue el frío: los cristales se parten.
func _crack() -> void:
	for c in _ice:
		c.queue_free()
	_ice.clear()
	if is_inside_tree():
		SpellVfx.shatter(global_position + Vector3.UP * height * 0.55)
		MagicUtil.sfx("romper_hielo", global_position, -6.0)

func _crust() -> void:
	var power := maxf(_now.get(&"helado", 0.0) / 0.6, _now.get(&"congelado", 0.0))
	var pts := points()
	var mid := Vector3.ZERO
	for p in pts:
		mid += p / pts.size()
	var index := 0
	for c in _ice:
		index += 1
		c.visible = power > 0.02 + 0.7 * float(index - 1) / _ice.size() # brotan de a uno
		if not c.visible or pts.is_empty():
			continue
		var a: float = c.get_meta(&"giro")
		var at := pts[mini(int(c.get_meta(&"hueso")), pts.size() - 1)]
		var out := ((at - mid).normalized() * 0.7 + Vector3(cos(a), 0.55, sin(a))).normalized()
		c.transform = Transform3D(VfxElements.aim(out, a) * Basis.from_scale((c.get_meta(&"base") as Vector3) * float(c.get_meta(&"grande")) * power), at + out * height * 0.02)

func _burn(delta: float) -> void:
	var speed := (global_position - _last) / maxf(delta, 0.001)
	_last = global_position
	_lean = _lean.lerp(speed.limit_length(8.0), minf(1.0, delta * 6.0))
	var power: float = _now.get(&"quemado", 0.0)
	var axis := (global_basis.inverse() * (Vector3.UP - _lean * 0.11)).normalized()
	var pts := points()
	var t := Time.get_ticks_msec() * 0.001
	for f in _flames:
		f.visible = power > 0.02
		if not f.visible or pts.is_empty():
			continue
		var base: Vector3 = f.get_meta(&"base")
		var a: float = f.get_meta(&"giro")
		var wave := 0.75 + 0.35 * sin(t * (5.0 + fmod(a, 3.0)) + a)
		var side := Vector3(cos(a), 0.0, sin(a)) * base.x * 0.9
		f.transform = Transform3D(VfxElements.aim(axis, a) * Basis.from_scale(base * Vector3(1.0, wave, 1.0) * power), pts[mini(int(f.get_meta(&"hueso")), pts.size() - 1)] + side)

func _strip() -> void:
	for h in _hosts:
		if is_instance_valid(h) and h.next_pass == _skin:
			h.next_pass = null
	for m in _naked:
		if is_instance_valid(m) and m.material_overlay == _skin:
			m.material_overlay = null

func _exit_tree() -> void:
	_strip()
