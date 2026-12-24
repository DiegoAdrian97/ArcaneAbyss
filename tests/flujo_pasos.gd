extends Node
## Recorrido real con capturas: gd flujo <carpeta> <paso>…  Pasos: menu | juego | hora=H | ir=x,z,yaw[,pitch] | cripta[=sala] | ui=pantalla | foto=nombre | esperar=n | accion=nombre | mision=limpiar | mision=id,estado,paso,progreso | enemigo=id
var dir := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	dir = a[0]
	DirAccess.make_dir_recursive_absolute(dir)
	await get_tree().process_frame
	for s: String in a.slice(1):
		var kv := s.split("=", true, 1)
		var v := kv[1] if kv.size() > 1 else ""
		var t := Time.get_ticks_msec()
		match kv[0]:
			"menu":
				get_tree().change_scene_to_file("res://scenes/ui/menu.tscn")
				await _frames(6)
			"juego":
				GameSession.new_game(1, "Prueba", &"normal")
				await SceneRouter.start_game(1)
				await _frames(4)
			"hora":
				GameSession.world.hour = v.to_float()
				await _frames(2)
			"ir":
				var p := v.split_floats(",")
				var pl: Player = World.current.player
				var y: float = World.current.level_root.call(&"height_at", p[0], p[1]) if World.current.level_root.has_method(&"height_at") else p[4]
				pl.global_position = Vector3(p[0], y + 0.05, p[1])
				pl.velocity = Vector3.ZERO
				pl.look_yaw = deg_to_rad(p[2])
				pl.rotation.y = deg_to_rad(p[2])
				if p.size() > 3:
					pl.look_pitch = deg_to_rad(p[3])
				pl.reset_physics_interpolation()
				await _frames(6)
			"cripta":
				await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": 7, &"stratum": 0, &"depth": 1, &"modifiers": []})
				await _frames(4)
			"ui":
				UiManager.open(StringName(v))
				await _frames(3)
			"cerrar":
				UiManager.close()
				await _frames(1)
			"dar":
				InventoryService.add(LootService.make_item(StringName(v.get_slice(",", 0)), maxi(1, v.get_slice(",", 1).to_int() if "," in v else 1)))
			"recurso":
				GameSession.add_resource(StringName(v.get_slice(",", 0)), v.get_slice(",", 1).to_int())
			"enfocar":
				(UiManager.get_child(-1).find_child(v, true, false) as Control).grab_focus()
				await _frames(2)
			"hechizo":
				GameSession.character.loadout[&"q"] = StringName(v)
				EventBus.loadout_changed.emit()
			"mision": # id,estado,paso,progreso   (primero "limpiar" para sacar el tutorial)
				if v == "limpiar":
					GameSession.character.quests.clear()
				else:
					var q := v.split(",")
					GameSession.character.quests[StringName(q[0])] = {&"state": StringName(q[1]), &"step": q[2].to_int(), &"progress": q[3].to_int()}
				EventBus.quest_updated.emit(&"")
				await _frames(2)
			"enemigo":
				var foe := World.current.player
				var made := EnemyFactory.spawn(StringName(v), 3, foe.global_position + -foe.global_basis.z * 5.0, {"parent": World.current.actors})
				if made is Espectro: # su peor momento para verlo
					made._set_ethereal(true)
				await _frames(3)
			"golpe":
				World.current.player.combatant.receive(HitInfo.make(null, v.to_float(), &"fisico"))
				await _frames(1)
			"accion":
				Input.action_press(v)
				await _frames(2)
				Input.action_release(v)
			"esperar":
				await _frames(v.to_int())
			"foto":
				await RenderingServer.frame_post_draw
				get_tree().root.get_texture().get_image().save_png(dir.path_join(v + ".png"))
				var pl2: Player = World.current.player if World.current else null
				print("foto %s  dibujos=%d tris=%.2fM  jugador=%s" % [v, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, pl2.global_position if pl2 else "-"])
		print("paso %s  %.1fs" % [s, (Time.get_ticks_msec() - t) / 1000.0])
	get_tree().quit()
func _frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw
