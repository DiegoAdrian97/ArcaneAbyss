extends Node
## Arranque: va al menú principal.

func _ready() -> void:
	if ResourceLoader.exists(SceneRouter.MENU):
		SceneRouter.to_menu.call_deferred()
	else:
		push_warning("Todavía no existe la escena de menú: " + SceneRouter.MENU)
