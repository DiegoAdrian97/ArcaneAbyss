extends "res://tests/partida_bot_pasos.gd"
## Galopar por los caminos sin trabarse: mide los frenazos que no pidió nadie y cuánto salta el lomo.
##   T=500 tools/gd run --fixed-fps 60 -s res://tests/galope.gd [-- ciudad]

func _run() -> void:
	var where := StringName(OS.get_cmdline_user_args()[0]) if not OS.get_cmdline_user_args().is_empty() else &"valle"
	World.stream = false
	GameSession.new_game(0, "Galope", &"normal")
	GameSession.character.level = 60
	GameSession.world.region = where
	await SceneRouter.start_game(0)
	await loaded()
	buff()
	for d: Node in get_tree().get_nodes_in_group(&"spawners"):
		d.queue_free()
	for e: Node in get_tree().get_nodes_in_group(&"enemies"):
		e.queue_free()
	GameSession.set_flag(Mounts.flag(&"caballo"), true)
	var region := World.current.continent.regions[where]
	var roads: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/mundo/out/%s/senderos.json" % where))
	var stops := 0
	var metres := 0.0
	for road: String in roads:
		var pts: Array = roads[road].points
		if pts.size() < 25:
			continue
		var at := region.position + Vector3(pts[3][0], pts[3][1], pts[3][2])
		player.riding.dismount(true)
		await teleport(at)
		GameSession.set_in_combat(false)
		player.riding.mount(&"caballo")
		await frames(5)
		var near := 3
		var was := player.global_position
		var top := 0.0
		for i in 60 * 60:
			while near < pts.size() - 1 and flat_dist(player.global_position, region.position + Vector3(pts[near][0], 0, pts[near][2])) < 7.0:
				near += 1
			if near >= pts.size() - 4:
				break
			face(region.position + Vector3(pts[near][0], pts[near][1] + 1.7, pts[near][2]))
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
	get_tree().quit(1 if stops else 0)
