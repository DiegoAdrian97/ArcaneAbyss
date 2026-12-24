extends SceneTree
## Headless entry point: tools/gd run -s res://src/world/build/region_builder.gd -- valle

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Loaded late so the autoload names used by the build scripts already exist.
	var args := OS.get_cmdline_user_args()
	var id := args[0] if args.size() > 0 else "valle"
	var builder: Object = (load("res://src/world/build/build_%s.gd" % id) as GDScript).new()
	builder.call(&"build")
	quit()
