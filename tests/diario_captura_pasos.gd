extends Node
## Pasos de diario_captura.gd: misiones en cada estado y una foto de cada vista.
var dir := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	dir = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(dir)
	SettingsService.path = "user://test/settings.cfg"
	SaveService.dir = "user://test/diario"
	SaveService.autosave_enabled = false
	await get_tree().process_frame
	GameSession.new_game(1, "Prueba", &"normal")
	await SceneRouter.start_game(1)
	await _frames(4)
	var c := GameSession.character
	c.quests.clear()
	for q: Array in [[&"s2_herramientas", &"activa", 1, 2], [&"m1_despertar", &"completada", 11, 0], [&"m2_fractura", &"completada", 6, 0],
			[&"s3_santuario", &"activa", 2, 0], [&"s4_materiales", &"activa", 0, 12]]:
		c.quests[q[0]] = {&"state": q[1], &"step": q[2], &"progress": q[3]}
	for id: StringName in [&"rescoldo", &"mina_vieja", &"santuario_mudo", &"campamento_nara", &"atalaya_rota"]:
		GameSession.world.pois[id] = true
	UiManager.open(&"misiones")
	await _photo("curso")
	var s := UiManager.get("_screen") as Control
	s.call(&"select", &"s3_santuario")
	await _photo("entregar")
	var offers := QuestPlaces.offers()
	print("ofrecen: ", offers.map(func(o: Dictionary) -> StringName: return o.quest))
	if not offers.is_empty():
		s.call(&"select", offers[0].quest)
		await _photo("esperan")
	UiManager.open(&"misiones", {"tablon": true, "contratos": [&"contrato_mineral", &"contrato_acechadores"]})
	await _photo("tablon")
	UiManager.open(&"mapa")
	await _photo("mapa")
	get_window().size = Vector2i(1280, 720)
	SettingsService.set_value(&"accessibility", &"text_size", 1.5)
	UiManager.open(&"misiones")
	await _photo("grande_150")
	SettingsService.set_value(&"accessibility", &"text_size", 1.0)
	get_tree().quit()

func _photo(name_: String) -> void:
	await _frames(5)
	get_tree().root.get_texture().get_image().save_png(dir.path_join(name_ + ".png"))
	print("foto ", name_)

func _frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw
