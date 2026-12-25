class_name BossCapitan
extends BossInquisidor
## Capitán Ferro: para de frente como todo inquisidor, llama a los suyos en la segunda fase y pelea prendido fuego en la tercera.

func _ready() -> void:
	super()
	intro_line = "Otro más que viene a cerrar cosas. Sentate, que esto termina rápido."
	phase_lines = {2: "¡A mí, los que quedan!", 3: "Miré adentro. Ahí nadie tiene frío."}

func apply_alternate() -> void:
	super()
	display_name = "Ferro, el que miró"

func reset_fight() -> void:
	if fighting:
		VfxBody.of(self).hold(&"quemado", false)
	super()

func on_phase(p: int) -> void:
	super(p)
	if p == 3:
		SpellEffects.watch(combatant)
		VfxBody.of(self).hold(&"quemado", true) # arde, y no le hace nada
