extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var script := load("res://tests/coop/group_services_steps.gd") as GDScript
	if not script or not script.can_instantiate():
		quit(1)
		return
	root.add_child(script.new())