extends "res://tests/partida_bot_pasos.gd"
## Galopar por los caminos sin trabarse: mide los frenazos que no pidió nadie y cuánto salta el lomo.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/galope.gd [-- ciudad]

func _run() -> void:
	var where := StringName(OS.get_cmdline_user_args()[0]) if not OS.get_cmdline_user_args().is_empty() else &"valle"
	World.stream = false
	GameSession.new_game(0, "Galope", &"normal")
	GameSession.character.level = 60
	GameSession.world.region = where
	GameSession.world.flags[&"paso_agujas"] = true # si no, el camino del sur termina en el derrumbe
	await SceneRouter.start_game(0)
	await loaded()
	buff()
	# Las emboscadas y los jefes del mundo bajan del caballo a cualquiera: acá se miden los caminos.
	World.current.continent.get_node(^"Ciclos").process_mode = Node.PROCESS_MODE_DISABLED
	player.combatant.damaged.connect(func(hit: HitInfo, _r: HitResult) -> void:
		print("GOLPE %s %s en %s" % [hit.source.get_path() if hit.source else "nadie", hit.tags, player.global_position.round()]))
	for d: Node in get_tree().get_nodes_in_group(&"spawners"):
		d.queue_free()
	for e: Node in get_tree().get_nodes_in_group(&"enemies"):
		e.queue_free()
	GameSession.set_flag(Mounts.flag(&"caballo"), true)
	var region := World.current.continent.regions[where]
	var roads := _roads(where)
	check(not roads.is_empty(), "hay caminos para galopar en %s" % where)
	var stops := 0
	var metres := 0.0
	for road: String in roads:
		var pts: PackedVector2Array = roads[road]
		if pts.size() < 25:
			continue
		var at := region.position + Vector3(pts[3].x, 0, pts[3].y)
		at.y = World.ground_y(at)
		player.riding.dismount(true)
		await teleport(at)
		GameSession.set_in_combat(false)
		player.riding.mount(&"caballo")
		await frames(5)
		var near := 3
		var was := player.global_position
		var top := 0.0
		for i in 60 * 60:
			while near < pts.size() - 1 and flat_dist(player.global_position, region.position + Vector3(pts[near].x, 0, pts[near].y)) < 7.0:
				near += 1
			if near >= pts.size() - 4:
				break
			face(region.position + Vector3(pts[near].x, 0, pts[near].y))
			cmd.pitch = 0.0
			cmd.move = Vector2(0, 1)
			cmd.buttons = PlayerCommand.SPRINT
			await frames(1)
			var step := flat_dist(player.global_position, was) * 60.0
			metres += step / 60.0
			if step < top * 0.75 and top > 3.0:
				stops += 1
				var why := ""
				for k in player.get_slide_collision_count():
					var c := player.get_slide_collision(k)
					if c.get_normal().y < 0.75:
						why += " %s n%.2f" % [String((c.get_collider() as Node).get_path()).right(60), c.get_normal().y]
				print("FRENAZO %s %s de %.1f a %.1f piso %s%s" % [road, (player.global_position - region.position).snappedf(0.1), top, step, player.is_on_floor(), why])
				top = 0.0
			top = maxf(top * 0.999, step)
			was = player.global_position
		cmd.move = Vector2.ZERO
	print("galope %s: %.0f m, %d frenazos" % [where, metres, stops])
	get_tree().quit(1 if stops or roads.is_empty() else 0)

## Los caminos tal como los traza tools/mundo/terreno.py (la misma curva, un punto cada 2 m): lo que hornea en
## tools/mundo/out no se sube al repo.
func _roads(where: StringName) -> Dictionary:
	var out := {}
	var line := RegEx.create_from_string("\"(\\w+)\": \\([\\d.]+, \\[(.*)\\]\\)")
	var pair := RegEx.create_from_string("\\((-?[\\d.]+), (-?[\\d.]+)\\)")
	var layout := FileAccess.get_file_as_string("res://tools/mundo/%s.py" % where)
	for road in line.search_all(layout.get_slice("\nROADS = {", 1).get_slice("\n}", 0)):
		var p := PackedVector2Array()
		for q in pair.search_all(road.get_string(2)):
			p.append(Vector2(q.get_string(1).to_float(), q.get_string(2).to_float()))
		var n := p.size()
		var pts := PackedVector2Array()
		for i in n - 1:
			var pre := p[i - 1] if i > 0 else 2.0 * p[0] - p[1]
			var post := p[i + 2] if i + 2 < n else 2.0 * p[n - 1] - p[n - 2]
			var steps := maxi(int(p[i].distance_to(p[i + 1]) / 2.1), 1)
			for k in steps:
				pts.append(p[i].cubic_interpolate(p[i + 1], pre, post, float(k) / steps))
		pts.append(p[n - 1])
		out[road.get_string(1)] = pts
	return out
