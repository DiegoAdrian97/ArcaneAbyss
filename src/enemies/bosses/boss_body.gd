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

var model: Node3D
var height: float
var color: Color
var armor: Array[Node3D] = []
var growths: Array[Node3D] = []
var _style: Array
var _metal: StandardMaterial3D

static var _wing: ArrayMesh
static var _metals: Dictionary = {}

func _init(boss_id: StringName, boss_model: Node3D, model_height: float) -> void:
	_style = STYLE.get(boss_id, STYLE[&"custodio"])
	model = boss_model
	height = model_height
	color = _style[1]
	if not _metals.has(boss_id):
		var m := StandardMaterial3D.new()
		m.albedo_color = _style[0]
		m.metallic = 0.55
		m.roughness = 0.45
		_metals[boss_id] = m
	_metal = _metals[boss_id]
	_wear()

## Un punto enganchado al hueso (sigue la animación); `at` en unidades del modelo desde el hueso.
func anchor(bone: StringName, at: Vector3) -> Node3D:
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
	for side: float in [-1.0, 1.0]:
		var pad := anchor(&"upperarm.l" if side < 0.0 else &"upperarm.r", Vector3(side * h * 0.05, h * 0.035, 0))
		var dome := BossKit.taper(h * 0.13, h * 0.04, h * 0.09, _metal)
		dome.rotation.z = -side * 0.45
		pad.add_child(dome)
		var spike := BossKit.taper(h * 0.03, 0.0, h * 0.1, _metal, 5)
		spike.position = Vector3(side * h * 0.05, h * 0.08, 0)
		spike.rotation.z = -side * 0.6
		pad.add_child(spike)
		armor.append(pad)
	var chest := anchor(&"chest", Vector3(0, 0, -h * 0.13))
	var plate := BossKit.taper(h * 0.09, h * 0.15, h * 0.17, _metal, 6)
	plate.scale.z = 0.35
	chest.add_child(plate)
	armor.append(chest)
	var helm := anchor(&"head", Vector3(0, h * 0.1, 0))
	helm.add_child(BossKit.taper(h * 0.08, h * 0.02, h * 0.09, _metal, 6))
	armor.append(helm)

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
		t.tween_interval(3.0)
		t.tween_property(piece, ^"scale", Vector3.ONE * 0.01, 0.6)
		t.tween_callback(piece.queue_free)
	armor.clear()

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
				var horn := anchor(&"head", Vector3(side * h * 0.07, h * 0.08, 0))
				var base := BossKit.taper(h * 0.04, h * 0.026, h * 0.14, _metal, 6)
				base.position = Vector3(side * h * 0.055, h * 0.03, 0)
				base.rotation.z = -side * 1.1
				var tip := BossKit.taper(h * 0.026, 0.0, h * 0.18, lit, 6)
				tip.position = Vector3(side * h * 0.13, h * 0.12, 0)
				tip.rotation.z = -side * 0.25
				horn.add_child(base)
				horn.add_child(tip)
				born.append(horn)
		&"alas":
			for side: float in [-1.0, 1.0]:
				var wing := anchor(&"chest", Vector3(side * h * 0.06, h * 0.05, h * 0.13))
				var mesh := MeshInstance3D.new()
				mesh.mesh = _wing_mesh()
				mesh.material_override = lit
				mesh.scale = Vector3(side, 1, 1) * h * 0.55
				mesh.rotation.y = -side * 0.35
				wing.add_child(mesh)
				born.append(wing)
		&"cristales":
			for i in 7:
				var spot := anchor(&"chest", Vector3((i - 3) * h * 0.06, h * (0.1 - 0.012 * absi(i - 3)), h * 0.1))
				var gem := BossKit.gem(h * 0.04, h * (0.3 - 0.035 * absi(i - 3)), lit)
				gem.position.y = h * 0.08
				gem.rotation = Vector3(0.5, 0, -(i - 3) * 0.2)
				spot.add_child(gem)
				born.append(spot)
		&"brazos":
			for side: float in [-1.0, 1.0]:
				var arm := anchor(&"chest", Vector3(side * h * 0.12, -h * 0.05, h * 0.05))
				var upper := BossKit.taper(h * 0.045, h * 0.03, h * 0.24, _metal, 6)
				upper.position = Vector3(side * h * 0.1, h * 0.03, 0)
				upper.rotation.z = -side * 1.2
				var fore := BossKit.taper(h * 0.032, h * 0.022, h * 0.24, _metal, 6)
				fore.position = Vector3(side * h * 0.23, -h * 0.02, -h * 0.07)
				fore.rotation = Vector3(1.0, 0, side * 0.35)
				arm.add_child(upper)
				arm.add_child(fore)
				for c in 3:
					var claw := BossKit.taper(h * 0.015, 0.0, h * 0.09, lit, 4)
					claw.position = Vector3(side * h * 0.2 + (c - 1) * h * 0.03, -h * 0.08, -h * 0.19)
					claw.rotation.x = -2.0
					arm.add_child(claw)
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

## Ala de murciélago: abanico de membrana entre cuatro dedos, hacia +X.
static func _wing_mesh() -> ArrayMesh:
	if _wing:
		return _wing
	var tips: Array[Vector3] = [Vector3(0.55, 0.75, 0.05), Vector3(1.0, 0.45, 0.12), Vector3(0.9, -0.05, 0.12), Vector3(0.6, -0.45, 0.08), Vector3(0.1, -0.3, 0)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in tips.size() - 1:
		var mid := (tips[i] + tips[i + 1]) * 0.38 # el borde entre dedos se mete hacia adentro
		for v: Vector3 in [Vector3.ZERO, tips[i], mid, Vector3.ZERO, mid, tips[i + 1], Vector3.ZERO, mid, tips[i], Vector3.ZERO, tips[i + 1], mid]:
			st.add_vertex(v)
	st.generate_normals()
	_wing = st.commit()
	return _wing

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
