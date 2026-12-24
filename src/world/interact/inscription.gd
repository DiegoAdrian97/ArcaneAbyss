class_name Inscription
extends Interactable
## Inscripción o libro: se lee las veces que quieras; la primera queda en colecciones.

@export var title: String = "Inscripción"
@export_multiline var text: String = ""
@export var book: bool = false
## Flag que se activa al leer (pista, receta…).
@export var sets_flag: StringName

func _setup() -> void:
	prompt = "Leer " + title
	use_sound = &"ui_pagina"
	use_size = Vector3(0.9, 1.4, 0.6)
	if book:
		add_child(Props.box(Vector3(0.35, 0.1, 0.45), Color(0.45, 0.12, 0.1), Vector3(0, 0.9, 0)))
	else:
		add_child(Props.model("inscripcion", Vector3(0.8, 1.2, 0.15), Color(0.38, 0.38, 0.4)))

func _use(_player: Node) -> bool:
	var read: Array = GameSession.character.collections.get_or_add(&"inscripciones", [])
	if not read.has(String(uid)):
		read.append(String(uid))
		vfx(Color(0.7, 0.8, 1.0), 10, 1.0)
	if sets_flag != &"":
		GameSession.set_flag(sets_flag, true)
	EventBus.subtitle.emit(title, text, clampf(text.length() * 0.07, 3.0, 14.0))
	return true
