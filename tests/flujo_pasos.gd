extends Node
## Recorrido real con capturas: gd flujo <carpeta> <paso>…  Pasos: menu | juego | region=id[,entrada] | hora=H | ir=x,z,yaw[,pitch] | cripta[=sala] | ui=pantalla | foto=nombre | esperar=n | accion=nombre | mision=limpiar | mision=id,estado,paso,progreso | enemigo=id | nivel=n | estado=id | conjunto=id | equipar=id[,rareza] | pose=clip,t | rematar[=cuadros] | estallido=elemento
var dir := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	dir = a[0]
	World.warm = false
	World.stream = false # dos regiones y el dibujo por software no entran en la memoria: se pide con "vecina"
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
				SaveService.delete(1) # si quedó una de otra corrida, se cargaría esa
				GameSession.new_game(1, "Prueba", &"normal")
				if v != "": # juego=ciudad: arranca directo en esa región
					GameSession.world.region = StringName(v)
					GameSession.world.position = Continent.origin_of(StringName(v))
				await SceneRouter.start_game(1)
				await _frames(4)
			"region": # id[,entrada]
				await SceneRouter.goto_region(StringName(v.get_slice(",", 0)), StringName(v.get_slice(",", 1)) if "," in v else &"inicio")
				await _frames(4)
			"calidad": # bajo | medio | alto: antes de "juego"; con dibujo por software la ciudad solo entra en "bajo"
				GfxQuality.apply(v)
			"hora":
				GameSession.world.hour = v.to_float()
				await _frames(2)
			"ir":
				var p := v.split_floats(",")
				var pl: Player = World.current.player
				var home := (World.current.level_root as Region).position if World.current.level_root is Region else Vector3.ZERO
				p[0] += home.x # se piden en metros de la región
				p[1] += home.z
				var y: float = World.current.level_root.call(&"height_at", p[0], p[1]) if World.current.level_root.has_method(&"height_at") else p[4]
				pl.global_position = Vector3(p[0], y + 0.05, p[1])
				pl.velocity = Vector3.ZERO
				pl.look_yaw = deg_to_rad(p[2])
				pl.rotation.y = deg_to_rad(p[2])
				if p.size() > 3:
					pl.look_pitch = deg_to_rad(p[3])
				pl.reset_physics_interpolation()
				await _frames(6)
			"clima": # id: cambia el clima de golpe
				for a_: Node in get_tree().get_nodes_in_group(&"atmosfera"):
					(a_ as Atmosphere).set_weather(StringName(v), 0.0)
				await _frames(20)
			"vecina":
				await World.current.continent.bring_neighbours()
				await _frames(4)
			"volar": # x,z,altura,yaw,pitch en metros del mundo: cámara suelta
				var q := v.split_floats(",")
				var fly: Player = World.current.player
				fly.modo_vuelo = true
				fly.global_position = Vector3(q[0], q[2], q[1])
				fly.look_yaw = deg_to_rad(q[3])
				fly.rotation.y = deg_to_rad(q[3])
				fly.look_pitch = deg_to_rad(q[4])
				fly.reset_physics_interpolation()
				for a_: Node in get_tree().get_nodes_in_group(&"atmosfera"):
					(a_ as Atmosphere).altitude = 100.0
				await _frames(8)
			"montar": # id: arriba de una
				GameSession.set_flag(Mounts.flag(StringName(v)), true)
				World.current.player.riding.dismount(true)
				World.current.player.riding.mount(StringName(v))
				await _frames(20)
			"suelta": # id: parada adelante, para mirarla
				GameSession.set_flag(Mounts.flag(StringName(v)), true)
				var pl2: Player = World.current.player
				var spot := pl2.global_position - pl2.global_basis.z * (5.5 if v == "grifo" else 3.6)
				spot.y = World.ground_y(spot) + 0.1
				MountActor.stand(StringName(v), MountLook.make(StringName(v)), spot, pl2.rotation.y + 2.2)
				await _frames(20)
			"galope": # cuadros corriendo hacia donde mira
				Input.action_press(&"mover_adelante")
				Input.action_press(&"correr")
				await _frames(v.to_int())
			"despegar": # cuadros subiendo
				Input.action_press(&"mover_adelante")
				Input.action_press(&"saltar")
				await _frames(v.to_int())
				Input.action_release(&"saltar")
			"frenar":
				Input.action_release(&"mover_adelante")
				Input.action_release(&"correr")
				await _frames(30)
			"cripta":
				await SceneRouter.goto_dungeon({&"id": &"cripta_fractura", &"active": true, &"seed": 7, &"stratum": 0, &"depth": 1, &"modifiers": []})
				await _frames(4)
			"estrato": # el de abajo del ascensor, en la sala n
				await SceneRouter.goto_dungeon(Expedition.start(&"estrato_1", 1, [], 7))
				await _frames(60)
				var d := World.current.level_root as DungeonBuilder
				World.current.player.place(Transform3D(Basis.IDENTITY, d.rooms[v.to_int()].global_transform * d.rooms[v.to_int()].markers(&"centro")[0].position + Vector3.UP * 0.4))
			"trampa": # frente | encima: junto a la primera placa de pinchos de la cripta
				var trap := World.current.level_root.find_children("*", "TrapZone", true, false)[0] as TrapZone
				var who: Player = World.current.player
				who.global_position = trap.global_transform * (Vector3(1.0, 0.05, 1.0) if v == "encima" else Vector3(1.6, 0.05, 3.4))
				who.velocity = Vector3.ZERO
				who.look_yaw = trap.global_rotation.y + (0.6 if v == "encima" else 0.4)
				who.rotation.y = who.look_yaw
				who.look_pitch = deg_to_rad(-38.0 if v == "encima" else -20.0)
				who.reset_physics_interpolation()
				await _frames(4)
			"nivel": # sube al nivel pedido y no muere: para mirar lugares con enemigos
				GameSession.character.level = v.to_int()
				GameSession.character.attr[&"vitalidad"] = 5000
				GameSession.rebuild_stats()
				World.current.player.combatant.refill()
			"ui":
				UiManager.open(StringName(v))
				await _frames(3)
			"cerrar":
				UiManager.close()
				await _frames(1)
			"dar":
				InventoryService.add(LootService.make_item(StringName(v.get_slice(",", 0)), maxi(1, v.get_slice(",", 1).to_int() if "," in v else 1)))
			"equipar": # id[,rareza]
				var it := LootService.make_item(StringName(v.get_slice(",", 0)), 1, StringName(v.get_slice(",", 1)) if "," in v else &"comun")
				InventoryService.add(it)
				GameSession.character.level = 30
				InventoryService.equip(it.uid)
				await _frames(3)
			"pose": # clip,t: congela las manos en ese instante del gesto
				var vm := World.current.player.get_children().filter(func(n: Node) -> bool: return n is Viewmodel)[0] as Viewmodel
				vm.pose(StringName(v.get_slice(",", 0)), v.get_slice(",", 1).to_float())
				await _frames(3)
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
				var made := EnemyFactory.spawn(StringName(v.trim_suffix("!")), 3, foe.global_position + -foe.global_basis.z * 3.2 + foe.global_basis.x * (1.2 if v.ends_with("!") else -1.2), {"parent": World.current.actors})
				if made is Espectro and v.ends_with("!"): # su peor momento para verlo
					made._set_ethereal(true)
				await _frames(3)
			"estado": # id: deja al último enemigo quieto delante y con ese estado encima
				var held := World.current.actors.find_children("*", "CharacterBody3D", true, false).filter(func(n: Node) -> bool: return n is Enemy).back() as Enemy
				SpellEffects.watch(held.combatant)
				held.play(&"idle")
				held.set_physics_process(false)
				held.global_position = World.current.player.global_position - World.current.player.global_basis.z * 4.0
				held.combatant.apply_status(StringName(v), 60.0, 1.0, World.current.player.combatant)
				await _frames(20)
			"conjunto": # las seis piezas puestas
				var c := GameSession.character
				for piece: StringName in (Database.get_def(&"collection", StringName(v)) as CollectionDefinition).pieces:
					var worn := LootService.make_item(piece, 15, &"conjunto")
					c.equipment[worn.definition().slot] = worn
				GameSession.rebuild_stats()
				EventBus.equipment_changed.emit(&"torso")
				await _frames(2)
			"rematar": # mata al último enemigo con un golpe del jugador: salen los efectos de matar
				var prey := World.current.actors.find_children("*", "CharacterBody3D", true, false).filter(func(n: Node) -> bool: return n is Enemy and not n.combatant.dead).back() as Enemy
				var blow := HitInfo.make(World.current.player.combatant, 99999.0, &"fisico")
				blow.can_crit = false
				prey.combatant.receive(blow)
				await _frames(maxi(1, v.to_int()))
			"vida": # al último enemigo, para que aguante la toma
				for n: Node in World.current.actors.find_children("*", "CharacterBody3D", true, false):
					if n is Enemy:
						(n as Enemy).combatant.stats.set_base(&"vida_max", v.to_float())
						(n as Enemy).combatant.refill()
			"pegar": # n golpes de arma y hechizos alternados del jugador al último enemigo, con tiempo entre uno y otro
				for i in v.to_int():
					var prey := World.current.actors.find_children("*", "CharacterBody3D", true, false).filter(func(n: Node) -> bool: return n is Enemy and not n.combatant.dead)
					if prey.is_empty():
						break
					var spell := i % 2 == 1
					var tags: Array[StringName] = [&"hechizo"]
					if not spell:
						tags = [&"arma", &"melee"]
					var hit := HitInfo.make(World.current.player.combatant, 40.0, &"fuego" if spell else &"fisico", tags)
					(prey.back() as Enemy).combatant.receive(hit)
					await _frames(3)
			"estallido": # elemento: el estallido del conjunto, delante del jugador
				var eye := World.current.player
				SpellVfx.gear_burst(StringName(v), eye.global_position - eye.global_basis.z * 5.0 + Vector3.UP * 0.6, 3.5)
				await _frames(2)
			"flag":
				GameSession.set_flag(StringName(v), true)
			"tienda":
				UiManager.open(&"comercio", {"npc": StringName(v)})
				await _frames(3)
			"medir":
				var r := RenderingServer
				print("MEDIDA %s: video %d MB, texturas %d MB, mallas %d MB, RAM %d MB, triángulos %d mil, dibujos %d, objetos %d" % [v,
					r.get_rendering_info(r.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, r.get_rendering_info(r.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576,
					r.get_rendering_info(r.RENDERING_INFO_BUFFER_MEM_USED) / 1048576, OS.get_static_memory_usage() / 1048576,
					r.get_rendering_info(r.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, r.get_rendering_info(r.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
					r.get_rendering_info(r.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
			"oclusion":
				get_viewport().use_occlusion_culling = v == "1"
				await _frames(2)
			"dbg":
				var d := World.current.level_root as DungeonBuilder
				var cam := get_viewport().get_camera_3d()
				print("DBG sala ", d.current_room, " en ", d.room_at(cam.global_position), " cam ", cam.global_position, " far ", cam.far, " mask ", cam.cull_mask, " env ", cam.environment)
				for i in d.rooms.size():
					if d.rooms[i].visible:
						var r: Node3D = d.rooms[i]
						print("DBG visible ", i, " ", d.layout.rooms[i].template, " pos ", r.position, " hijos ", r.get_child_count(), " enarbol ", r.is_visible_in_tree())
						for c in r.get_children().slice(0, 4):
							print("   ", c.name, " ", c.get_class(), " ", (c as MultiMeshInstance3D).multimesh.instance_count if c is MultiMeshInstance3D else "")
				for e in get_tree().root.find_children("*", "WorldEnvironment", true, false):
					var env := (e as WorldEnvironment).environment
					print("DBG env ", e.get_path(), " fondo ", env.background_mode, " energia ", env.background_energy_multiplier, " amb ", env.ambient_light_energy, " expo ", env.tonemap_exposure)
			"golpe":
				World.current.player.combatant.receive(HitInfo.make(null, v.to_float(), &"fisico"))
				await _frames(1)
			"runas":
				for r: RuneDefinition in Database.all(&"rune"):
					GameSession.unlock_rune(r.id)
				await _frames(2)
			"mantener", "soltar": # tecla de hechizo sostenida entre fotos
				if kv[0] == "mantener":
					World.current.player.caster.cooldowns.clear()
					World.current.player.combatant.refill()
					Input.action_press(v)
				else:
					Input.action_release(v)
				await _frames(6)
			"mirar": # giro,cabeceo en grados, sin moverse
				var see: Player = World.current.player
				see.look_yaw += deg_to_rad(v.get_slice(",", 0).to_float())
				see.look_pitch = deg_to_rad(v.get_slice(",", 1).to_float())
				see.rotation.y = see.look_yaw
				await _frames(12)
			"montura_dbg":
				var rr: Riding = World.current.player.riding
				print("DBG jugador ", World.current.player.global_position, " animal ", rr.look.global_transform, " silla ", (rr.look.global_transform * rr.look.saddle()).origin, " ojo ", World.current.player.head.global_position, " cuerpo ", World.current.player.body.global_transform, " clip ", rr.look.clip(), " ", rr.look.anim.current_animation_position, " escala ", rr.look.anim.speed_scale)
			"apretar": # nombre de un botón de la pantalla actual
				(get_tree().root.find_child(v, true, false) as Button).pressed.emit()
				await _frames(4)
			"accion":
				Input.action_press(v)
				await _frames(2)
				Input.action_release(v)
			"esperar":
				await _frames(v.to_int())
			"huesos": # TEMPORAL: dónde cae en pantalla cada falange derecha y cuánto mira su dorso a la cámara
				var sk := World.current.player.find_children("*", "Skeleton3D", true, false).filter(func(n: Node) -> bool: return (n as Skeleton3D).find_bone("anular_1.r") >= 0)[0] as Skeleton3D
				var cam := get_viewport().get_camera_3d()
				for f: String in ["indice", "medio", "anular", "menique", "pulgar"]:
					for sd: String in ["r", "l"]:
						var g := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("%s_1.%s" % [f, sd]))
						var p := cam.global_transform.affine_inverse() * (g.origin + g.basis.y.normalized() * 0.022)
						var k := 270.0 / tan(deg_to_rad(31.0)) / -p.z
						var dors := -g.basis.z.normalized()
						print("MEDIDA %s %s.%s pantalla=(%d,%d) z=%.2f dorso_a_camara=%.2f" % [v, f, sd, 480 + p.x * k, 270 - p.y * k, p.z, dors.dot((cam.global_position - g.origin).normalized())])
			"foto":
				await RenderingServer.frame_post_draw
				get_tree().root.get_texture().get_image().save_png(dir.path_join(v + ".png"))
				var pl2: Player = World.current.player if World.current else null
				print("foto %s  memoria: texturas %.0f, mallas %.0f, total video %.0f, resto %.0f MB" % [v, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1e6, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6, Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6])
				print("foto %s  dibujos=%d tris=%.2fM  jugador=%s" % [v, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, pl2.global_position if pl2 else "-"])
		print("paso %s  %.1fs" % [s, (Time.get_ticks_msec() - t) / 1000.0])
	get_tree().quit()
func _frames(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw
