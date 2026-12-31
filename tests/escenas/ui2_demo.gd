extends "res://tests/escenas/ui_demo.gd"
## Same fake character as ui_demo, plus the data the second batch of screens needs.
## tools/gd shot res://tests/escenas/ui2_demo.tscn out.png 4 1280x720 pantalla=dialogo texto=1.0 variante=x

## lote="mapa,misiones:contratos,…" captures each screen (optionally with a tab) into `carpeta`, then quits.
## Conjuntos: lote=conjuntos conjunto=enjambre carpeta=/tmp/x
var lote := ""
var conjunto := "" ## id de un conjunto: cuatro piezas puestas y dos en la bolsa
var carpeta := "/home/claude/prev/ui2"

func _ready() -> void:
	if lote == "":
		super()
		return
	pantalla = "carga"
	super()
	_run_batch.call_deferred()

func _run_batch() -> void:
	DirAccess.make_dir_recursive_absolute(carpeta)
	for child in get_children():
		child.queue_free()
	for entry: String in lote.split(","):
		var id := entry.get_slice(":", 0)
		var tab := entry.get_slice(":", 1) if ":" in entry else ""
		var holder := get_child_count()
		_add(id, {"tab": tab} if tab != "" else {})
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s%s%s.png" % [carpeta, id, "_" + tab if tab != "" else "",
			"_%d" % roundi(texto * 100) if texto != 1.0 else ""])
		var layer := get_child(get_child_count() - 1)
		remove_child(layer)
		layer.queue_free()
	get_tree().quit()

func _add(id: String, d: Dictionary) -> void:
	_extra(id)
	d.merge(_data(id), true)
	super(id, d)

func _data(id: String) -> Dictionary:
	match id:
		"dialogo":
			return {"npc": &"bram", "dialogue": &"dlg_bram"}
		"comercio":
			return {"npc": &"bram"}
		"epilogo":
			return {"value": "limitar"}
		"expedicion":
			return {"portal": self, "profundidad_max": 4}
		"construccion":
			return {"mode": null}
	return {}

func _extra(id: String) -> void:
	if id == "dialogo":
		_world()
	if id == "mapa":
		_level()
	if id == "construccion" and lote != "":
		_world()
	var c := GameSession.character
	if conjunto != "":
		c.level = 15
		c.inventory.clear()
		c.equipment.clear()
		c.equipment[&"arma_principal"] = LootService.make_item(&"espada_acero", 14, &"raro", LootService.seeded(4))
		var i := 0
		for p: StringName in (Database.get_def(&"collection", StringName(conjunto)) as CollectionDefinition).pieces:
			var it := LootService.make_item(p, 15, &"conjunto", LootService.seeded(i))
			i += 1
			if i <= 4:
				c.equipment[it.definition().slot] = it
			else:
				c.inventory.append(it)
		c.inventory.append(LootService.make_set_piece(15, LootService.seeded(5)))
		GameSession.rebuild_stats()
	var n := 3
	for k: StringName in c.loadout.values() + [&"fuego.proyectil.ninguno", &"fuego.rayo.ninguno", &"hielo.proyectil.ninguno"]:
		c.grimoire[k] = {&"casts": n * 41, &"kills": n * 7, &"discovered_at": n * 600}
		n += 1
	for note: String in ["nota_01", "nota_02", "pista_torre"]:
		GameSession.set_flag(StringName("leida_" + note), true)

func _quests() -> void:
	QuestService.check_auto_start()

func _level() -> void:
	var w := World.new()
	for n: String in ["actors", "effects", "drops"]:
		var c := Node3D.new()
		c.name = n
		w.add_child(c)
	add_child(w)
	w.level_root = Node3D.new()
	w.add_child(w.level_root)
	for p: Array in [["rescoldo_plaza", "Rescoldo", 0, 150], ["cruce", "El Cruce", 20, 20], ["atalaya_rota", "Atalaya Rota", 120, -20],
			["cripta_fractura", "Cripta de la Fractura", 8, -200], ["campamento_nara", "Campamento de Nara", -150, -130], ["mina_vieja", "Mina Vieja", 100, 85]]:
		var t := TriggerZone.new()
		t.reach_id = StringName(p[0])
		t.title = p[1]
		t.position = Vector3(p[2], 0, p[3])
		w.level_root.add_child(t)
		GameSession.world.pois[t.reach_id] = true
	GameSession.world.pois.erase(&"cripta_fractura")
	for s: Array in [["santuario_rescoldo", "Santuario de Rescoldo", -11.5, 156.5], ["santuario_cruce", "Santuario del Cruce", 29.4, 22.65]]:
		GameSession.world.shrines[StringName(s[0])] = true
		GameSession.set_flag(StringName("santuario:" + s[0]), {"nombre": s[1], "region": "valle", "pos": [s[2], 0, s[3]]})
	var player := CharacterBody3D.new()
	add_child(player)
	player.position = Vector3(2, 0, 60)
	player.rotation.y = 0.5
	GameSession.player = player
	QuestService.check_auto_start()
	QuestService.start(&"s1_nara")
	GameSession.character.quests[&"s1_nara"] = {&"state": &"activa", &"step": 0, &"progress": 0}
