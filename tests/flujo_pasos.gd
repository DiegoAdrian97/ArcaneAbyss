extends Node
## Recorrido real con capturas: gd flujo <carpeta> <paso>…  Pasos: menu | juego | region=id[,entrada] | hora=H | ir=x,z,yaw[,pitch] | cripta[=sala] | ui=pantalla | foto=nombre | esperar=n | accion=nombre | mision=limpiar | mision=id,estado,paso,progreso | enemigo=id | nivel=n | estado=id | conjunto=id | equipar=id[,rareza] | pose=clip,t | rematar[=cuadros] | estallido=elemento
## Recorrido (tools/recorrido/recorrer.py): real | clase=Rol | subir=nivel | secuencia=nombre,n,cada | tutorial=Rol | movimientos |
## jefes | encargos | monturas | estacion=n | basico=nombre | armas | tecnicas | tecnica=i[,nombre] | definitiva | lugares=n,nombre | casas=n | salas=n | enemigos | escala=f | morir | revivir
## Nunca toca las partidas reales: guarda en user://test/saves_recorrido.
const SAVES := "user://test/saves_recorrido"
const CFG := "user://test/settings.cfg"
const Kit := preload("res://src/magic/class_kit.gd")
var dir := ""
var rol := "" ## clase pedida antes de "juego"
var _sin_ventana := DisplayServer.get_name() == "headless"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var a := OS.get_cmdline_user_args()
	dir = a[0]
	World.warm = false
	World.stream = false # dos regiones y el dibujo por software no entran en la memoria: se pide con "vecina"
	_aislar()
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
				SaveService.delete(1) # si quedó una de otra corrida, se cargaría esa (en SAVES, no la del jugador)
				GameSession.new_game(1, "Prueba", &"normal")
				if rol != "":
					GameSession.character.hero_class = rol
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
					GameSession.character.quests[&"m1_despertar"] = {&"state": &"completada", &"step": 99, &"progress": 0}
					QuestService.finish_tutorial() # con el tutorial pendiente no hay encargos ni misiones nuevas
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
			"real": # como juega el dueño: shaders precalentados y regiones vecinas
				World.warm = not _sin_ventana
				World.stream = not _sin_ventana
			"clase":
				rol = v
			"subir":
				await _subir(v.to_int())
			"secuencia":
				var q := v.split(",")
				await _secuencia(q[0], q[1].to_int(), q[2].to_int())
			"tutorial":
				await _tutorial()
			"movimientos":
				await _movimientos()
			"basico":
				await _basico(v)
			"armas":
				await _armas()
			"tecnicas":
				for i in (Kit.SKILLS[rol] as Array).size():
					await _tecnica(i, "tecnica_%02d" % i)
			"tecnica":
				await _tecnica(v.get_slice(",", 0).to_int(), v.get_slice(",", 1) if "," in v else "tecnica_" + v)
			"definitiva":
				await _definitiva()
			"jefes":
				await _jefes()
			"encargos":
				await _encargos()
			"monturas":
				await _monturas()
			"estacion": # 0 primavera … 3 invierno, ya entrada
				GameSession.world.day = 28 + 7 * v.to_int() + 3
				await _frames(20)
			"lugares":
				await _lugares(v.get_slice(",", 0).to_int(), v.get_slice(",", 1))
			"casas":
				await _casas(v.to_int())
			"salas":
				await _salas(v.to_int())
			"enemigos":
				await _enemigos()
			"escala":
				SettingsService.set_value(&"accessibility", &"ui_scale", v.to_float())
				await _frames(4)
			"morir":
				World.current.player.combatant.receive(HitInfo.make(null, 9999999.0, &"fisico"))
				await _frames(150)
			"revivir":
				if UiManager.current == &"muerte":
					(UiManager.get("_screen") as Node).call(&"_respawn")
				await _frames(60)
			"foto":
				await _foto(v)
		print("paso %s  %.1fs" % [s, (Time.get_ticks_msec() - t) / 1000.0])
	get_tree().quit()
func _frames(n: int) -> void:
	for i in n:
		if _sin_ventana: # sin ventana no se dibuja: frame_post_draw no llega nunca
			await get_tree().process_frame
		else:
			await RenderingServer.frame_post_draw

## Partidas y ajustes de prueba: las del jugador no se leen ni se escriben.
func _aislar() -> void:
	SaveService.dir = SAVES
	DirAccess.make_dir_recursive_absolute(SAVES)
	SettingsService.set(&"path", CFG)
	SettingsService.load_settings()
	for kv: Array in [[&"window_mode", "ventana"], [&"vsync", false], [&"max_fps", 0], [&"resolucion_dinamica", false]]:
		SettingsService.set_value(&"video", kv[0], kv[1])

func _imagen() -> Image:
	if _sin_ventana:
		return null
	await RenderingServer.frame_post_draw
	return get_tree().root.get_texture().get_image()

func _foto(nombre: String) -> void:
	var img := await _imagen()
	if img == null:
		print("foto %s  (sin imagen)" % nombre)
		return
	img.save_jpg(dir.path_join(nombre + ".jpg"), 0.85)
	var pl: Player = World.current.player if World.current else null
	print("foto %s  dibujos=%d tris=%.2fM video=%.0f MB  jugador=%s" % [nombre,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1e6,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6, pl.global_position if pl else "-"])

## n cuadros, uno cada `cada`, pegados en una sola grilla de 4 columnas. `paso` corre antes de cada cuadro.
func _secuencia(nombre: String, n: int, cada: int, paso := Callable()) -> void:
	var hoja: Image = null
	for i in n:
		for k in cada:
			if paso.is_valid():
				paso.call()
			await _frames(1)
		var img := await _imagen()
		if img == null:
			continue
		img.convert(Image.FORMAT_RGB8)
		img.resize(480, 270)
		if hoja == null:
			hoja = Image.create(480 * mini(n, 4), 270 * ceili(n / 4.0), false, Image.FORMAT_RGB8)
		hoja.blit_rect(img, Rect2i(0, 0, 480, 270), Vector2i(480 * (i % 4), 270 * (i / 4)))
	if hoja == null:
		print("secuencia %s  (sin imagen)" % nombre)
		return
	hoja.save_jpg(dir.path_join(nombre + ".jpg"), 0.85)
	print("secuencia %s" % nombre)

func _ubicar(at: Vector3, yaw: float, pitch := 0.0) -> void:
	var p: Player = World.current.player
	p.global_position = at
	p.velocity = Vector3.ZERO
	p.look_yaw = yaw
	p.rotation.y = yaw
	p.look_pitch = pitch
	p.reset_physics_interpolation()

func _hacia(from: Vector3, to: Vector3) -> float:
	return atan2(from.x - to.x, from.z - to.z)

## El claro de las pruebas de clase: piso llano al aire libre en el valle.
func _al_claro() -> void:
	var t := get_tree().get_first_node_in_group(&"class_trial") as Node3D
	if t == null:
		print("aviso: no hay claro de pruebas; se sigue donde está")
		return
	var at := t.global_position + Vector3(0, 0, 3)
	at.y = World.ground_y(at) + 0.1
	_ubicar(at, _hacia(at, t.global_position + Vector3(7, 0, -5)))
	await _frames(20)

func _subir(nivel: int) -> void:
	var c := GameSession.character
	c.level = nivel
	c.attr[&"vitalidad"] = 5000
	for r: RuneDefinition in Database.all(&"rune"):
		GameSession.unlock_rune(r.id)
	GameSession.rebuild_stats()
	World.current.player.combatant.refill()
	await _frames(4)

func _tutorial() -> void:
	var t := get_tree().get_first_node_in_group(&"class_trial") as ClassTrial
	if t == null:
		push_error("recorrido: no está la prueba de clase")
		return
	await _al_claro()
	await _foto("prueba_00_instructor")
	t.start(rol)
	for i in t.steps.size():
		t._enter(i)
		await _frames(75) # la demostración del instructor
		World.current.player.combatant.refill()
		var paso := t.step_id()
		await _foto("prueba_%02d" % (i + 1))
		if paso in [&"grimorio", &"equipar"]: # la técnica se elige en el Grimorio; Q arranca vacía
			UiManager.open(&"grimorio")
			await _frames(20)
			await _foto("prueba_%02d_grimorio" % (i + 1))
			UiManager.close()
			if paso == &"equipar":
				GameSession.character.loadout[&"q"] = Kit.key(rol, 0)
				EventBus.loadout_changed.emit()
	t.skip()
	await _frames(10)

func _movimientos() -> void:
	await _al_claro()
	var p: Player = World.current.player
	var casa := p.global_position
	await _secuencia("manos_quieto", 8, 12)
	Input.action_press(&"mover_adelante")
	await _secuencia("caminar", 8, 6)
	Input.action_press(&"correr")
	await _secuencia("correr", 8, 6)
	Input.action_release(&"correr")
	Input.action_release(&"mover_adelante")
	_ubicar(casa, p.look_yaw)
	await _frames(30)
	Input.action_press(&"saltar")
	await _secuencia("saltar", 8, 6, Input.action_release.bind(&"saltar"))
	await _secuencia("girar", 8, 6, func() -> void:
		p.look_yaw += deg_to_rad(4.0)
		p.rotation.y = p.look_yaw)
	_ubicar(casa + Vector3.UP * 7.0, p.look_yaw, deg_to_rad(-20.0))
	await _secuencia("caer", 8, 8)
	p.combatant.refill()
	_ubicar(casa, p.look_yaw)
	await _frames(30)

## Enemigo quieto y con vida de sobra delante del jugador, que lo mira.
func _blanco(metros: float) -> Enemy:
	var p: Player = World.current.player
	var at := p.global_position - p.global_basis.z * metros
	at.y = World.ground_y(at) + 0.1
	var e := EnemyFactory.spawn(&"guardian", 3, at, {"parent": World.current.actors})
	e.combatant.stats.set_base(&"vida_max", 1e7)
	e.combatant.refill()
	e.raider = true
	e.rotation.y = p.rotation.y + PI
	e.play(&"idle")
	e.set_physics_process(false)
	await _frames(3)
	var to := e.combatant.aim_point() - p.eye_position()
	p.look_pitch = atan2(to.y, Vector2(to.x, to.z).length())
	return e

func _quitar(e: Enemy) -> void:
	if is_instance_valid(e):
		e.remove_from_group(&"enemies")
		e.queue_free()
	World.current.player.look_pitch = 0.0
	await _frames(2)

func _listo_para_lanzar() -> void:
	var p: Player = World.current.player
	p.caster.cancel_hold()
	p.caster.stop_channel()
	p.caster.cooldowns.clear()
	p.caster.recovery = 0.0
	p.combat.cancel()
	p.combatant.refill()

func _basico(nombre: String) -> void:
	await _al_claro()
	var lejos: bool = World.current.player.combat.weapon_kind() in [&"baston", &"varita", &"arco"]
	var e := await _blanco(6.0 if lejos else 2.0)
	Input.action_press(&"atacar")
	# El arco dispara al soltar; las armas de mano encadenan el combo si se vuelve a tocar.
	var n := [0]
	await _secuencia(nombre, 8, 6, func() -> void:
		n[0] += 1
		if n[0] % 24 == 12:
			Input.action_release(&"atacar")
		elif n[0] % 24 == 0:
			Input.action_press(&"atacar"))
	Input.action_release(&"atacar")
	await _quitar(e)

func _armas() -> void:
	for cat: String in Kit.WEAPONS[rol]:
		var found := Database.all(&"item").filter(func(d: ItemDefinition) -> bool: return String(d.category) == cat)
		if found.is_empty():
			continue
		found.sort_custom(func(a: ItemDefinition, b: ItemDefinition) -> bool: return String(a.id) < String(b.id))
		var it := LootService.make_item(found[0].id)
		InventoryService.add(it)
		var why := InventoryService.equip(it.uid)
		if why != &"":
			print("aviso: no se pudo equipar %s (%s)" % [found[0].id, why])
			continue
		await _secuencia("arma_" + cat, 8, 6)
	# Con el arma propia de la clase para lo que sigue.
	await _equipar_clase()

func _equipar_clase() -> void:
	var it := LootService.make_item(LootService.PREFERRED[rol])
	InventoryService.add(it)
	InventoryService.equip(it.uid)
	await _frames(20)

func _tecnica(i: int, nombre: String) -> void:
	if i == 0:
		await _al_claro()
	_listo_para_lanzar()
	GameSession.character.loadout[&"q"] = Kit.key(rol, i)
	EventBus.loadout_changed.emit()
	var e := await _blanco(6.0)
	Input.action_press(&"habilidad_q")
	await _frames(4)
	if World.current.player.caster.holding != null: # se carga: sale al soltar. Los canalizados siguen apretados
		Input.action_release(&"habilidad_q")
	await _secuencia(nombre, 8, 6)
	Input.action_release(&"habilidad_q")
	var salio: bool = World.current.player.caster.cooldown_left(Kit.key(rol, i)) > 0.0
	print("técnica %d: %s%s" % [i, Kit.title(rol, i), "" if salio else "  (aviso: no salió)"])
	await _quitar(e)

func _definitiva() -> void:
	await _al_claro()
	_listo_para_lanzar()
	var p: Player = World.current.player
	# Una distinta por clase, así entre las seis se ven las cuatro.
	var cual: StringName = SpellCaster.ULTIMATES.keys()[maxi(0, Kit.ROLES.keys().find(rol)) % SpellCaster.ULTIMATES.size()]
	p.combatant.stats.add_flag(&"recorrido", SpellCaster.ULTIMATES[cual])
	GameSession.character.loadout[&"definitiva"] = cual
	p.caster.ult_charge = 1.0
	var e := await _blanco(8.0)
	Input.action_press(&"definitiva")
	await _frames(4)
	Input.action_release(&"definitiva")
	await _secuencia("definitiva", 12, 15)
	if not is_instance_valid(p.caster.ultimate) and p.caster.ult_charge >= 1.0:
		print("aviso: la definitiva no salió")
	await _quitar(e)

## Puntos interesantes de la región: zonas de misión y santuarios, separados entre sí.
func _puntos(n: int) -> Array[Vector3]:
	var all: Array[Node] = World.current.level_root.find_children("Zona_*", "Area3D", true, false)
	all.append_array(get_tree().get_nodes_in_group(&"interactable").filter(func(x: Node) -> bool: return x is Shrine))
	all.append_array(get_tree().get_nodes_in_group(&"npcs"))
	var out: Array[Vector3] = []
	for node: Node in all:
		var at := (node as Node3D).global_position
		if out.size() < n and out.all(func(o: Vector3) -> bool: return Vector2(o.x - at.x, o.z - at.z).length() > 25.0):
			out.append(at)
	return out

func _lugares(n: int, nombre: String) -> void:
	var land := World.current.level_root as Region
	var puntos := _puntos(n)
	print("lugares: %d" % puntos.size())
	for i in puntos.size():
		# Unos metros antes del punto, mirándolo.
		var at := puntos[i] + Vector3(0, 0, 9)
		at.y = land.height_at(at.x - land.position.x, at.z - land.position.z) + land.position.y + 0.1
		_ubicar(at, _hacia(at, puntos[i]))
		await _frames(20)
		World.current.player.combatant.refill()
		await _foto("%s_%02d" % [nombre, i])

func _casas(n: int) -> void:
	# Casas en las que se entra (interiores.gd las marca): una por oficio, mirando del lado de la puerta hacia adentro.
	var vistas := {}
	for node: Node in World.current.level_root.find_children("*", "Node3D", true, false):
		if vistas.size() >= n + 4 or not node.has_meta(&"interior") or vistas.has(node.get_meta(&"interior")):
			continue
		var casa := node as Node3D
		vistas[casa.get_meta(&"interior")] = true
		var at := casa.global_transform * Vector3(0, 0.25, -1.3)
		_ubicar(at, casa.global_rotation.y + PI, deg_to_rad(-8.0))
		await _frames(30)
		await _foto("casa_%s" % casa.get_meta(&"interior"))
	print("casas con interior: %s" % [vistas.keys()])
	var luces := World.current.level_root.find_children("luz_*", "", true, false).filter(func(x: Node) -> bool: return x is Node3D)
	var hechas: Array[Vector3] = []
	for node: Node in luces:
		var at := (node as Node3D).global_position
		if hechas.size() >= n or not hechas.all(func(o: Vector3) -> bool: return o.distance_to(at) > 8.0):
			continue
		hechas.append(at)
		_ubicar(Vector3(at.x, World.ground_y(at) + 0.1, at.z), PI * 0.5 * hechas.size())
		await _frames(20)
		await _foto("adentro_%d" % hechas.size())
	print("interiores: %d" % hechas.size())

func _salas(n: int) -> void:
	var d := World.current.level_root as DungeonBuilder
	var p: Player = World.current.player
	for i in mini(n, d.rooms.size()):
		var k := i * d.rooms.size() / mini(n, d.rooms.size())
		var marks: Array = d.rooms[k].markers(&"centro")
		if marks.is_empty():
			continue
		p.place(Transform3D(Basis.IDENTITY, d.rooms[k].global_transform * marks[0].position + Vector3.UP * 0.4))
		await _frames(30)
		p.combatant.refill()
		await _secuencia("sala_%02d" % k, 4, 8, func() -> void:
			p.look_yaw += deg_to_rad(11.25)
			p.rotation.y = p.look_yaw)

## Uno de cada enemigo común.
func _enemigos() -> void:
	await _al_claro()
	var p: Player = World.current.player
	var defs := Database.all(&"enemy").filter(func(d: EnemyDefinition) -> bool: return not d.boss)
	defs.sort_custom(func(a: EnemyDefinition, b: EnemyDefinition) -> bool: return String(a.id) < String(b.id))
	for d: EnemyDefinition in defs:
		var at := p.global_position - p.global_basis.z * 3.8
		at.y = World.ground_y(at) + 0.1
		var e := EnemyFactory.spawn(d.id, 3, at, {"parent": World.current.actors})
		if e == null:
			continue
		e.rotation.y = p.rotation.y + PI
		e.play(&"idle")
		e.set_physics_process(false)
		await _frames(12)
		await _foto("enemigo_" + d.id)
		await _quitar(e)

## El jugador no se muere mientras se mira.
func _vivo() -> void:
	if not World.current.player.dead:
		World.current.player.combatant.refill()

func _jefes() -> void:
	var defs := Database.all(&"enemy").filter(func(d: EnemyDefinition) -> bool: return d.boss)
	defs.sort_custom(func(a: EnemyDefinition, b: EnemyDefinition) -> bool: return String(a.id) < String(b.id))
	for d: EnemyDefinition in defs:
		await _jefe(String(d.id))

## Entrada, las cuatro fases con su mecánica de escenario, un punto débil roto y la muerte.
func _jefe(id: String) -> void:
	await _al_claro()
	var p: Player = World.current.player
	var at := p.global_position - p.global_basis.z * 11.0
	at.y = World.ground_y(at) + 0.1
	var b := EnemyFactory.spawn(StringName(id), 30, at, {"parent": World.current.actors, "arena_radius": 14.0}) as Boss
	if b == null:
		print("FALLA jefe %s: no aparece" % id)
		return
	b.raider = true # el claro toca el pueblo: sin esto los golpes desde adentro no cuentan
	await _frames(5)
	_apuntar(b)
	b.start_fight(p.combatant)
	await _secuencia(id + "_1_entrada", 8, 18, _vivo)
	await _foto_jefe(b, id + "_1_fase")
	var mecanicas: Array[Callable] = [b.start_ritual, b.start_cover, b.start_pattern]
	for i in b.def.phases.size():
		b.combatant.health = b.combatant.max_health() * b.def.phases[i] - 1.0
		b.combatant.health_changed.emit(b.combatant.health, b.combatant.max_health())
		b._phase_lock = 0.0
		_apuntar(b)
		await _secuencia("%s_%d_cambio" % [id, i + 2], 8, 12, _vivo) # la transformación
		await _foto_jefe(b, "%s_%d_fase" % [id, i + 2])
		if i < mecanicas.size():
			mecanicas[i].call()
			_apuntar(b)
			await _secuencia("%s_%d_mecanica" % [id, i + 2], 8, 24, _vivo) # aparatos, coberturas y golpes avisados
			b.cast.clear()
			b.strikes.clear()
		print("jefe %s: fase %d" % [id, b.phase])
	var debiles := b.parts.filter(func(x: Variant) -> bool: return is_instance_valid(x))
	if not debiles.is_empty():
		var parte := debiles[0] as Destructible
		parte.combatant.receive(_golpe(1e9))
		await _frames(20)
		await _foto_jefe(b, id + "_6_punto_debil_roto")
	b._invulnerable = 0.0
	b.combatant.health = 1.0
	_apuntar(b)
	b.combatant.receive(_golpe(1e9))
	await _secuencia(id + "_7_muerte", 8, 18, _vivo)
	if not b.is_dead():
		print("aviso: %s no murió con el golpe final" % id)
		b.reset_fight()
	b.queue_free()
	p.look_pitch = 0.0
	await _frames(30)

func _golpe(cuanto: float) -> HitInfo:
	var hit := HitInfo.make(World.current.player.combatant, cuanto, &"fisico")
	hit.can_crit = false
	hit.blockable = false # los jefes se cubren de frente
	hit.dodgeable = false
	return hit

func _apuntar(e: Node3D) -> void:
	var p: Player = World.current.player
	var to := e.global_position + Vector3.UP * 1.8 - p.eye_position()
	p.look_yaw = atan2(-to.x, -to.z)
	p.rotation.y = p.look_yaw
	p.look_pitch = atan2(to.y, Vector2(to.x, to.z).length())

func _foto_jefe(b: Boss, nombre: String) -> void:
	_vivo()
	_apuntar(b)
	await _frames(4)
	await _foto(nombre)

## Cada encargo con escena: al llegar, andando y al cumplirlo.
func _encargos() -> void:
	var p: Player = World.current.player
	for i in Jobs.LIST.size():
		if Jobs.LIST[i].kind == "":
			continue
		Jobs.abandon()
		GameSession.world.flags.erase(StringName("hecho_%d" % i))
		GameSession.world.flags.erase(StringName("encargo_dia_%d" % i))
		if not Jobs.start(i):
			print("aviso: no se pudo tomar el encargo %d" % i)
			continue
		for intento in 3:
			await _frames(30)
			if is_instance_valid(Jobs.live):
				break
			if Jobs.beacon != Vector3.INF:
				_ubicar(Vector3(Jobs.beacon.x, World.ground_y(Jobs.beacon) + 0.2, Jobs.beacon.z + 8.0), 0.0)
		if not is_instance_valid(Jobs.live):
			print("FALLA encargo %d: no se arma la escena" % i)
			continue
		var escena := Jobs.live
		await _ante(escena)
		await _foto("encargo_%02d_1" % i)
		for n: Node in escena.get_children():
			if n is Mission.Spot:
				(n as Mission.Spot).action.call()
				break
		if UiManager.is_open():
			await _foto("encargo_%02d_dialogo" % i)
			UiManager.close()
		for k in 6:
			await _frames(60)
			_vivo()
		if is_instance_valid(escena):
			await _ante(escena)
		await _foto("encargo_%02d_2" % i)
		if is_instance_valid(escena):
			for e: Variant in escena.enemies:
				if is_instance_valid(e):
					(e as Enemy).combatant.receive(_golpe(1e9))
		Jobs.complete()
		await _frames(60)
		await _foto("encargo_%02d_3" % i)
		print("encargo %d: %s" % [i, Jobs.LIST[i].title])

## Unos metros antes de lo que marca el rastreador, mirándolo.
func _ante(escena: Mission) -> void:
	_vivo()
	var to := escena.target
	if to == Vector3.ZERO:
		return
	var at := to + Vector3(0, 0, 8)
	at.y = World.ground_y(at) + 0.2
	_ubicar(at, _hacia(at, to), deg_to_rad(-6.0))
	await _frames(30)

## Cada montura: suelta, galope, frenada, salto y aterrizaje, y descansando.
func _monturas() -> void:
	var p: Player = World.current.player
	var camino := Vector3(0, 0, 252)
	for id: StringName in Mounts.IDS:
		GameSession.set_flag(Mounts.flag(id), true)
		p.riding.dismount(true)
		for e: Node in get_tree().get_nodes_in_group(&"enemies"): # con pelea encima no se monta
			e.queue_free()
		await _frames(5)
		GameSession.set_in_combat(false)
		camino.y = World.ground_y(camino) + 0.2
		_ubicar(camino, PI)
		await _frames(30)
		p.riding.mount(id)
		await _frames(60)
		if not p.riding.active():
			print("FALLA montura %s: no se pudo montar" % id)
			continue
		await _foto(String(id) + "_montado")
		Input.action_press(&"mover_adelante")
		Input.action_press(&"correr")
		await _secuencia(String(id) + "_galope", 8, 8)
		Input.action_release(&"mover_adelante")
		Input.action_release(&"correr")
		await _secuencia(String(id) + "_frenada", 8, 6)
		_ubicar(camino, PI)
		await _frames(30)
		Input.action_press(&"mover_adelante")
		Input.action_press(&"saltar")
		if id == &"grifo": # acá saltar es levantar vuelo
			await _secuencia("grifo_despegue", 8, 12)
			Input.action_release(&"saltar")
			p.look_pitch = deg_to_rad(-35.0)
			await _secuencia("grifo_aterrizaje", 12, 15)
		else:
			await _frames(4)
			Input.action_release(&"saltar")
			await _secuencia(String(id) + "_aterrizaje", 8, 8)
		Input.action_release(&"mover_adelante")
		p.look_pitch = 0.0
		await _frames(60)
		p.riding.dismount()
		await _frames(30)
		var a := p.riding.actor
		if not is_instance_valid(a):
			print("aviso: %s no quedó suelta al bajar" % id)
			continue
		_ubicar(a.global_position + Vector3(3.5, 0.2, 3.5), _hacia(a.global_position + Vector3(3.5, 0, 3.5), a.global_position), deg_to_rad(-10.0))
		for n in 2:
			var cual := MountActor.rest_after(n)
			a.look.act(cual, 6.0)
			await _secuencia("%s_descanso_%s" % [id, cual], 8, 20)
