extends SceneTree
## La gente de la ciudad, sin dibujar: nadie queda flotando ni trabado, y se entra a comprar a todos los locales.
##   tools/gd run --fixed-fps 30 -s res://tests/ciudad_viva.gd
func _initialize() -> void:
	root.add_child.call_deferred((load("res://tests/ciudad_viva_pasos.gd") as GDScript).new())
