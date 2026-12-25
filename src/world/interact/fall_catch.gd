class_name FallCatch
extends Area3D
## Fondo de un pozo: el que cae vuelve arriba, golpeado pero vivo.

@export var back := Vector3.ZERO ## Dónde aparece, respecto del padre.
@export var radius := 18.0 ## Más ancho que el pozo: también atrapa al que baja pegado a la pared.
const COST := 0.2 ## Parte de la vida máxima.

func _ready() -> void:
	collision_layer = 0
	collision_mask = (1 << 1) | (1 << 2)
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = 6.0
	cs.shape = shape
	add_child(cs)
	body_entered.connect(_caught)

func _caught(body: Node3D) -> void:
	if body is Enemy: # el pozo cuenta como muerte
		var fall := HitInfo.make(GameSession.player_combatant(), 999999.0, &"fisico", [&"caida", &"dot"])
		(body as Enemy).combatant.receive(fall)
	elif body is Player:
		var p := body as Player
		p.place(Transform3D(p.global_basis, (get_parent() as Node3D).to_global(back)))
		p.velocity = Vector3.ZERO
		var c := p.combatant
		c.health = maxf(1.0, c.health - c.max_health() * COST)
		c.health_changed.emit(c.health, c.max_health())
		EventBus.toast.emit("El pozo te devolvió. Esta vez.", &"mal")
