
extends Node

const MapPackage = preload("res://src/ui/map_package.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()

	if DisplayServer.get_name() == "headless" and args.has("--verify-map-package"):
		get_tree().quit(0 if MapPackage.verify() else 1)
		return

	# tools/ se excluye del PCK. Nunca precargar el capturador en una exportación.
	if OS.has_feature("editor") and ("--map-bake-area" in args or "--map-bake-full" in args or "--map-bake-resume" in args):
		var script := load("res://tools/mapa/map_baker_runner.gd") as Script
		if script == null or not script.can_instantiate():
			push_error("Map Baker no disponible.")
			get_tree().quit(1)
			return
		var runner: Node = script.new()
		runner.set(&"arguments", args)
		get_tree().root.add_child.call_deferred(runner)
		return

	var medir := Medidor.pedido()

	if medir != "":
		var m := Medidor.new()
		m.salida = medir
		get_tree().root.add_child.call_deferred(m)
		return

	SceneRouter.to_menu.call_deferred()
