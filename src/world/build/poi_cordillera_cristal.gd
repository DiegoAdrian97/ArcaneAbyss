extends CrystalTuner
## Cristal grande de la Cordillera (m8): solo responde en su paso, muestra la nota buscada y cuenta recién afinado.

const MODELO := "res://assets/regions/cordillera/cristal_afinar.glb"
const MISION := &"m8_cristal"
const OBJETIVO := &"cristal_afinar"

var _cuerpo: Node3D


func _setup() -> void:
	super()
	use_size = Vector3(2.6, 3.0, 2.6)
	_mesh.visible = false
	_cuerpo = (load(MODELO) as PackedScene).instantiate() as Node3D
	MaterialLibrary.apply(_cuerpo)
	add_child(_cuerpo)
	_marks.position.y = 4.4
	_light.position.y = 3.6
	_light.omni_range = 12.0
	var buscada := Props.label("Nota buscada  " + "|".repeat(target_tone + 1), COLORS[target_tone], Vector3(0, 4.9, 0))
	add_child(buscada)
	_show()
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated, EventBus.quest_completed]:
		s.connect(func(_id: StringName) -> void: _habilitar())
	_habilitar()


func _habilitar() -> void:
	var step := QuestService.current_step(MISION)
	enabled = not is_done() and step != null and step.target == OBJETIVO


func _show() -> void:
	super()
	if _cuerpo == null:
		return
	var skin := Props.material(COLORS[tone], 2.2 if is_done() else 0.7)
	for mi: MeshInstance3D in _cuerpo.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			if String(mi.mesh.surface_get_material(i).resource_name).begins_with("cristal"):
				mi.set_surface_override_material(i, skin)


## Cada toque cambia el tono; el paso recibe un solo aviso, cuando quedó en la nota.
func interact(player: Node) -> void:
	if not enabled or not _use(player):
		return
	sound(&"runa_nueva" if is_done() else &"ui_pagina")
	if is_done():
		QuestService.notify(&"interact", OBJETIVO)
		used.emit(player)
