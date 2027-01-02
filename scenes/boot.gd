
extends Node

const MapBakerRunner = preload("res://tools/mapa/map_baker_runner.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()

	if MapBakerRunner.requested(args):
		var runner := MapBakerRunner.new()
		runner.arguments = args
		get_tree().root.add_child.call_deferred(runner)
		return

	var medir := Medidor.pedido()

	if medir != "":
		var m := Medidor.new()
		m.salida = medir
		get_tree().root.add_child.call_deferred(m)
		return

	SceneRouter.to_menu.call_deferred()
