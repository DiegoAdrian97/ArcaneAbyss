class_name NpcTool
extends BoneAttachment3D
## Lo que un vecino tiene en la mano mientras trabaja. El mango va a lo largo del puño (+Y de `handslot`), como las armas.

const DE := {&"herrero_bram": &"martillo", &"erudito": &"pluma", &"maga_circulo": &"pluma", &"sacerdote_orden": &"pluma",
	&"anciana_ysra": &"", &"guardia": &""} ## los demás cortan: cuchillo; Ysra y la guardia ya llevan algo

## Se la pone en la mano derecha; null si el modelo no tiene puños o ya lleva algo.
static func give(model: Node3D, who: StringName, job: StringName = &"") -> NpcTool:
	var what: StringName = DE.get(who, &"cuchillo")
	if job != &"":
		what = StringName(Oficio.MOVES[job].tool)
	if what == &"":
		return null
	var found := model.find_children("*", "Skeleton3D", true, false)
	if found.is_empty():
		return null
	var skel := found[0] as Skeleton3D
	var bone := maxi(skel.find_bone("handslot.r"), skel.find_bone("handslot_r"))
	if bone < 0:
		return null
	var t := NpcTool.new()
	t.name = "Herramienta"
	skel.add_child(t)
	t.bone_idx = bone
	Props.Batcher._atlas(Props.add_mesh(t, String(what)))
	t.visible = false
	return t

