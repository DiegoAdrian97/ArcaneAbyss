class_name BossBody
extends RefCounted
## Transformación a la vista: fase 1 armadura, fase 2 se le cae, fase 3 le crece algo, fase 4 le crece más y se encorva.
## Todo son mallas propias enganchadas a huesos (o a la altura si no hay esqueleto): no toca el modelo de base.

## id -> [armadura, brillo, lo que crece en la fase 3, lo que crece en la 4]
const STYLE := {
	&"custodio": [Color(0.3, 0.28, 0.27), Color(1.0, 0.4, 0.05), &"cuernos", &"brazos"],
	&"capitan_ferro": [Color(0.42, 0.4, 0.36), Color(1.0, 0.3, 0.05), &"cuernos", &"alas"],
	&"coloso_prismatico": [Color(0.3, 0.28, 0.42), Color(0.55, 0.45, 1.0), &"cristales", &"brazos"],
	&"coloso_lunar": [Color(0.4, 0.42, 0.5), Color(0.7, 0.82, 1.0), &"cristales", &"cuernos"],
	&"gran_inquisidor": [Color(0.55, 0.5, 0.36), Color(1.0, 0.85, 0.4), &"alas", &"cuernos"],
	&"archimaga_selene": [Color(0.14, 0.11, 0.3), Color(0.55, 0.3, 1.0), &"alas", &"cristales"],
	&"madre_ecos": [Color(0.16, 0.25, 0.2), Color(0.35, 0.95, 0.7), &"brazos", &"cuernos"],
	&"primer_arcanista": [Color(0.12, 0.1, 0.16), Color(1.0, 0.25, 0.75), &"cristales", &"alas"],
}
## Dónde queda cada hueso si el modelo no tiene esqueleto (fracción de la altura).
const FALLBACK := {&"head": Vector3(0, 0.86, 0), &"chest": Vector3(0, 0.66, 0),
	&"upperarm.l": Vector3(-0.22, 0.76, 0), &"upperarm.r": Vector3(0.22, 0.76, 0)}
const HUNCH := -0.2
## Corrimiento por jefe de cada juego de piezas (fracción de la altura; x hacia afuera, y arriba, z atrás) para que asomen
## de su cuerpo. Lo mide tools/arte/criaturas/piezas_fase.py.
const AJUSTE := {
	&"archimaga_selene": {&"alas": Vector3(0, 0.02, 0.05)},
	&"gran_inquisidor": {&"alas": Vector3(0, 0, 0.07)},
	&"coloso_prismatico": {&"cristales": Vector3(0, 0.05, 0.035)},
}

var model: Node3D
var height: float
var color: Color
var armor: Array[Node3D] = []
var growths: Array[Node3D] = []
var _style: Array
var _metal: StandardMaterial3D
var _fit: Dictionary

const WING := "res://assets/models/bosses/ala.glb"
const ARM := "res://assets/models/bosses/brazo.glb"

static var _metals: Dictionary = {}

func _init(boss_id: StringName, boss_model: Node3D, model_height: float) -> void:
	_style = STYLE.get(boss_id, STYLE[&"custodio"])
	_fit = AJUSTE.get(boss_id, {})
	model = boss_model
	height = model_height
	color = _style[1]
	if not _metals.has(boss_id):
		var m := StandardMaterial3D.new()
		m.albedo_color = _style[0]
		m.metallic = 0.55
		m.roughness = 0.45
		if GfxQuality.metal_real():
			# Metal pleno: el tono oscuro sube hasta reflejar, sin perder el color del jefe.
			m.metallic = 0.95
			var flat := m.albedo_color.srgb_to_linear()
			var lift := maxf(1.0, 0.3 / maxf(flat.get_luminance(), 0.01))
			m.albedo_color = Color(minf(flat.r * lift, 0.9), minf(flat.g * lift, 0.9), minf(flat.b * lift, 0.9)).linear_to_srgb()
		MaterialLibrary.relieve(m, "hierro", true)
		_metals[boss_id] = m
	_metal = _metals[boss_id]
	_wear()

## Un punto enganchado al hueso (sigue la animación); `at` en unidades del modelo desde el hueso.
func anchor(bone: StringName, at: Vector3, piece: StringName = &"") -> Node3D:
	var fit: Vector3 = _fit.get(piece, Vector3.ZERO) * height
	at += Vector3(fit.x * signf(at.x), fit.y, fit.z)
	var holder := Node3D.new()
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		var sk := skeletons[0] as Skeleton3D
		var i := sk.find_bone(bone)
		if i >= 0:
			var to_model := Transform3D.IDENTITY
			var up: Node = sk
			while up != model and up is Node3D:
				to_model = (up as Node3D).transform * to_model
				up = up.get_parent()
			var rest := to_model * sk.get_bone_global_rest(i)
			var follow := BoneAttachment3D.new()
			follow.bone_name = bone
			sk.add_child(follow)
			follow.add_child(holder)
			holder.transform = rest.affine_inverse() * Transform3D(Basis.IDENTITY, rest.origin + at)
			return holder
	var rig := model.get_node_or_null(^"rig") as Node3D
	(rig if rig else model).add_child(holder)
	holder.position = (FALLBACK.get(bone, Vector3(0, 0.6, 0)) as Vector3) * height + at
	return holder

func _wear() -> void:
	var h := height
	var steel := {&"armadura": _metal}
	for side: float in [-1.0, 1.0]:
		var pad := anchor(&"upperarm.l" if side < 0.0 else &"upperarm.r", Vector3(side * h * 0.05, h * 0.035, 0), &"hombrera")
		var plate := Piezas.nodo(&"hombrera", steel)
		plate.scale = Vector3(side * h, h, h)
		pad.add_child(plate)
		armor.append(pad)
	for piece: Array in [[&"chest", Vector3(0, 0, -h * 0.13), &"peto"], [&"head", Vector3(0, h * 0.1, 0), &"yelmo"]]:
		var holder := anchor(piece[0], piece[1], piece[2])
		var mi := Piezas.nodo(piece[2], steel)
		mi.scale = Vector3.ONE * h
		holder.add_child(mi)
		armor.append(holder)

## La armadura se desprende y cae al piso.
func shed() -> void:
	for piece in armor:
		if not is_instance_valid(piece):
			continue
		if not piece.is_inside_tree():
			piece.queue_free()
			continue
		var at := piece.global_transform
		var floor_y := model.global_position.y
		var follow := piece.get_parent()
		piece.reparent(EnemyFx.root_of(model), false)
		piece.global_transform = at
		if follow is BoneAttachment3D:
			follow.queue_free()
		var away := (at.origin - model.global_position).slide(Vector3.UP).normalized() * 1.6
		var t := piece.create_tween()
		t.tween_property(piece, ^"global_position", Vector3(at.origin.x + away.x, floor_y + 0.15, at.origin.z + away.z), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(piece, ^"rotation", Vector3(randf_range(-3, 3), randf_range(-3, 3), randf_range(-3, 3)), 0.55)
		t.tween_callback(_split.bind(piece, floor_y, clampf(height * model.scale.y * 0.11, 0.08, 0.5))) # al tocar el piso se parte
	armor.clear()

func _split(piece: Node3D, floor_y: float, size: float) -> void:
	var dark := Rotos.mate(_metal.albedo_color.darkened(0.5), 0.6)
	Rotos.soltar(piece.get_parent(), &"placa", Transform3D(Basis.from_scale(Vector3.ONE * size), piece.global_position), _metal, dark, floor_y)
	piece.queue_free()

func set_phase(p: int) -> void:
	if p >= 2:
		shed()
	if p >= 3 and growths.is_empty():
		_grow(_style[2], 1.0)
	if p >= 4:
		_grow(_style[3], 1.2)
		model.rotation.x = HUNCH

func _grow(kind: StringName, size: float) -> void:
	var h := height
	var lit := BossKit.glow(color)
	var born: Array[Node3D] = []
	match kind:
		&"cuernos":
			for side: float in [-1.0, 1.0]:
				var horn := anchor(&"head", Vector3(side * h * 0.07, h * 0.08, 0), kind)
				var mi := Piezas.nodo(&"cuerno", {&"armadura": _metal, &"brillo": lit})
				mi.scale = Vector3(side * h, h, h)
				horn.add_child(mi)
				born.append(horn)
		&"alas":
			var skin := Rotos.mate(color.darkened(0.55), 0.7, 0.9, "membrana")
			for side: float in [-1.0, 1.0]:
				var wing := anchor(&"chest", Vector3(side * h * 0.06, h * 0.05, h * 0.13), kind)
				var rig := _rigged(WING, {&"armadura": _metal, &"membrana": skin}, &"abrir", &"aleteo")
				rig.scale = Vector3(side, 1, 1) * h * 0.55
				rig.rotation.y = -side * 0.35
				wing.add_child(rig)
				born.append(wing)
		&"cristales":
			for i in 7:
				var spot := anchor(&"chest", Vector3((i - 3) * h * 0.06, h * (0.1 - 0.012 * absi(i - 3)), h * 0.1), kind)
				var gem := BossKit.gem(h * 0.04, h * (0.3 - 0.035 * absi(i - 3)), lit)
				gem.position.y = h * 0.08
				gem.rotation = Vector3(0.5, i * 0.9, -(i - 3) * 0.2)
				spot.add_child(gem)
				born.append(spot)
		&"brazos":
			for side: float in [-1.0, 1.0]:
				var arm := anchor(&"chest", Vector3(side * h * 0.12, -h * 0.05, h * 0.05), kind)
				var rig := _rigged(ARM, {&"armadura": _metal, &"brillo": lit}, &"abrir", &"reposo")
				rig.scale = Vector3(side * h, h, h)
				arm.add_child(rig)
				born.append(arm)
	for n in born:
		var full := Vector3.ONE * size
		for child: Node3D in n.get_children():
			child.position *= size
			child.scale *= size
		growths.append(n)
		if n.is_inside_tree():
			full = n.scale
			n.scale = full * 0.05
			n.create_tween().tween_property(n, ^"scale", full, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Pieza con huesos: se abre una vez y queda viva en bucle, con mezcla entre los dos clips.
static func _rigged(path: String, materials: Dictionary, first: StringName, idle: StringName) -> Node3D:
	var rig := (load(path) as PackedScene).instantiate() as Node3D
	for mi: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		Piezas.vestir(mi, materials)
	var player := rig.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	player.get_animation(idle).loop_mode = Animation.LOOP_LINEAR
	player.playback_default_blend_time = 0.3
	player.autoplay = idle
	player.ready.connect(func() -> void:
		player.play(first)
		player.queue(idle), CONNECT_ONE_SHOT)
	return rig

func clear() -> void:
	for n in armor + growths:
		if is_instance_valid(n):
			var follow := n.get_parent()
			(follow if follow is BoneAttachment3D else n).queue_free()
	armor.clear()
	growths.clear()
	model.rotation.x = 0.0

func reset() -> void:
	clear()
	_wear()
