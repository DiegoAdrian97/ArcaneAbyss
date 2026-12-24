extends Node
## Arranque: menú principal, o medición de rendimiento con `-- --medir[=ruta]`.

func _ready() -> void:
	var medir := Medidor.pedido()
	if medir != "":
		var m := Medidor.new()
		m.salida = medir
		get_tree().root.add_child.call_deferred(m)
		return
	SceneRouter.to_menu.call_deferred()
