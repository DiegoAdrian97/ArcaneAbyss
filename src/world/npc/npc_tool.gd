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
	t.call("_" + what)
	t.visible = false
	return t

func _martillo() -> void:
	Props.part(self, Props.drum(0.014, 0.017, 0.36), "madera_viga", Vector3(0, 0.11, 0))
	Props.part(self, Props._slab(Vector3(0.055, 0.055, 0.13)), "hierro", Vector3(0, 0.29, 0))
	Props.part(self, Props.drum(0.030, 0.026, 0.035), "hierro", Vector3(0, 0.29, -0.078), Vector3(PI / 2.0, 0, 0))

func _cuchillo() -> void:
	Props.part(self, Props.drum(0.011, 0.013, 0.12), "madera_viga", Vector3(0, 0.0, 0))
	Props.part(self, Props.drum(0.016, 0.016, 0.012), "bronce", Vector3(0, 0.064, 0))
	var hoja := PrismMesh.new()
	hoja.size = Vector3(0.032, 0.17, 0.004)
	hoja.left_to_right = 0.0
	Props.part(self, hoja, "hierro", Vector3(0, 0.155, 0), Vector3(0, PI / 2.0, 0))

func _pluma() -> void:
	Props.part(self, Props.drum(0.0035, 0.0025, 0.20), "hueso", Vector3(0, 0.03, 0))
	var barba := PrismMesh.new()
	barba.size = Vector3(0.030, 0.13, 0.003)
	Props.part(self, barba, "hueso", Vector3(0, 0.11, 0))

func _cucharon() -> void:
	Props.part(self, Props.drum(0.008, 0.008, 0.34), "madera_viga", Vector3(0, 0.09, 0))
	Props.part(self, Props.drum(0.040, 0.026, 0.035), "madera_viga", Vector3(0, 0.27, 0))

func _azada() -> void:
	Props.part(self, Props.drum(0.016, 0.018, 1.05), "madera_viga", Vector3(0, 0.34, 0))
	Props.part(self, Props._slab(Vector3(0.12, 0.02, 0.17)), "hierro", Vector3(0, 0.86, -0.08))

func _hacha() -> void:
	Props.part(self, Props.drum(0.016, 0.019, 0.7), "madera_viga", Vector3(0, 0.24, 0))
	Props.part(self, Props._slab(Vector3(0.025, 0.13, 0.19)), "hierro", Vector3(0, 0.53, -0.09))

func _pico() -> void:
	Props.part(self, Props.drum(0.016, 0.019, 0.8), "madera_viga", Vector3(0, 0.27, 0))
	Props.part(self, Props._slab(Vector3(0.04, 0.05, 0.52)), "hierro", Vector3(0, 0.66, 0))

func _monedas() -> void:
	for i in 3:
		Props.part(self, Props.drum(0.028, 0.028, 0.008), "bronce", Vector3(0, 0.05 + i * 0.01, 0))

func _lanza() -> void:
	Props.part(self, Props.drum(0.016, 0.016, 1.9), "madera_viga", Vector3(0, 0.25, 0))
	Props.part(self, Props.drum(0.001, 0.035, 0.2), "hierro", Vector3(0, 1.3, 0))

func _cana() -> void:
	Props.part(self, Props.drum(0.005, 0.014, 1.7), "madera_viga", Vector3(0, 0.75, 0))
	Props.part(self, Props.drum(0.002, 0.002, 0.9), "hueso", Vector3(0, 1.6, -0.45), Vector3(PI / 2.0, 0, 0))
