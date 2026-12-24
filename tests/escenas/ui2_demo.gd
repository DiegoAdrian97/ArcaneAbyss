extends "res://tests/escenas/ui_demo.gd"
## Same fake character as ui_demo, plus the data the second batch of screens needs.
## tools/gd shot res://tests/escenas/ui2_demo.tscn out.png 4 1280x720 pantalla=dialogo texto=1.0 variante=x

func _add(id: String, d: Dictionary) -> void:
	_extra(id)
	d.merge(_data(id), true)
	super(id, d)

func _data(id: String) -> Dictionary:
	match id:
		"dialogo":
			return {"npc": &"bram", "dialogue": &"dlg_bram"}
	return {}

func _extra(id: String) -> void:
	if id == "dialogo":
		_world()
	var c := GameSession.character
	var n := 3
	for k: StringName in c.loadout.values() + [&"fuego.proyectil.ninguno", &"fuego.rayo.ninguno", &"hielo.proyectil.ninguno"]:
		c.grimoire[k] = {&"casts": n * 41, &"kills": n * 7, &"discovered_at": n * 600}
		n += 1
	for note: String in ["nota_01", "nota_02", "pista_torre"]:
		GameSession.set_flag(StringName("leida_" + note), true)

func _quests() -> void:
	QuestService.check_auto_start()
