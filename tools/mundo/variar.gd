extends SceneTree
## Aplica VegVariar a las dispersiones ya horneadas. region_assembler lo hace solo al rehornear una región.
##   godot --headless --path . -s tools/mundo/variar.gd

func _initialize() -> void:
	for id: String in ["valle", "ciudad", "marjal", "cordillera"]:
		var path := "res://assets/regions/%s/dispersion.res" % id
		var d := load(path) as VegData
		VegVariar.apply(d, id)
		ResourceSaver.save(d, path, ResourceSaver.FLAG_COMPRESS)
		print(id, ": ", d.instances.keys().map(func(k: String) -> String: return "%s %d" % [k, d.instances[k].size() / 5]))
	quit()
