class_name Mannequin
extends Node3D
## Un maniquí de madera con una armadura completa puesta: las mismas mallas y colores que vestiría el jugador.
## Se arma al entrar al local, como Ware: la ropa de un esqueleto no se guarda en la escena.

@export var suit: Array[StringName] = [] ## objetos que lleva puestos
@export var clip: StringName = &"idle"

func _ready() -> void:
	var n := PlayerBody.ESCENA.instantiate() as Node3D
	add_child(n)
	var skeleton := n.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var on: Dictionary[String, Dictionary] = {}
	var hood := false
	for id in suit:
		var d := Database.get_def(&"item", id) as ItemDefinition
		if d == null:
			continue
		var piece := "%s_%s_%d" % [SetColors.family(d), d.slot, SetColors.variant(d)]
		var colors := SetColors.of(d, &"comun")
		on[piece] = colors
		on[piece + "_brazos"] = colors
		hood = hood or (d.slot == &"cabeza" and piece not in ["placas_cabeza_1"])
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if not on.has(String(mi.name)):
			mi.free()
			continue
		mi.material_override = PlayerBody.family_material(String(mi.name).get_slice("_", 0))
		mi.visibility_range_end = 34.0
		mi.extra_cull_margin = 0.5
		for k: StringName in on[String(mi.name)]:
			mi.set_instance_shader_parameter(k, on[String(mi.name)][k])
	var anim := n.get_node(^"AnimationPlayer") as AnimationPlayer
	anim.play(clip)
	anim.advance(0.0)
	anim.active = false
	var head := skeleton.get_bone_global_pose(skeleton.find_bone("head")).origin
	_part("maniqui_poste", Vector3(head.x * 0.5, 0, 0.02)).scale.y = head.y
	_part("maniqui_base", Vector3.ZERO)
	if hood or suit.is_empty():
		_part("maniqui_cabeza", head + Vector3(0, 0.105, -0.015))

func _part(model: String, at: Vector3) -> MeshInstance3D:
	var mi := Props.add_mesh(self, model, at)
	mi.visibility_range_end = 34.0
	return mi

## Un juego completo de una familia: `tier` 0 sencillo, 4 el más adornado.
static func common(family: String, tier: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for slot in PlayerBody.RANURAS:
		var t := tier if slot in [&"cabeza", &"torso"] else (4 if tier >= 3 else 0)
		out.append(StringName("%s_%s_%d" % [family, slot, t]))
	return out

static func collection(id: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for slot in PlayerBody.RANURAS:
		out.append(StringName("cj_%s_%s" % [id, slot]))
	return out
