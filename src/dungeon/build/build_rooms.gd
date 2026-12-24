extends SceneTree
## Regenera scenes/rooms/cripta/*.tscn:  tools/gd run -s res://src/dungeon/build/build_rooms.gd [-- sala…]

func _initialize() -> void:
	var composer: GDScript = load("res://src/dungeon/build/room_composer.gd")
	var rooms: Object = (load("res://src/dungeon/build/crypt_rooms.gd") as GDScript).new()
	var only := OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute("res://scenes/rooms/cripta")
	var failed := 0
	for id: StringName in RoomCatalog.ROOMS:
		if not only.is_empty() and not only.has(String(id)):
			continue
		var c: Object = composer.new(id)
		rooms.call(id, c)
		var root: Node = c.get(&"root")
		var packed := PackedScene.new()
		if packed.pack(root) != OK or ResourceSaver.save(packed, RoomCatalog.PATH % id) != OK:
			failed += 1
			print("FALLA ", id)
		root.free()
	print("salas: %d, fallan: %d" % [RoomCatalog.ROOMS.size(), failed])
	quit(1 if failed else 0)
