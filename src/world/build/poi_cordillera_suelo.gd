extends Node3D
## Zona de terreno raro alrededor del nodo: hielo que patina (`patina`) o gravedad baja (`gravedad` < 1).

@export var radio := 20.0
@export var gravedad := 1.0
@export var patina := false
@export var agarre := 2.2 ## cuánto corrige el hielo por segundo: menos = más resbaloso

var _impulso := Vector3.ZERO
var _adentro := false


func _ready() -> void:
	process_physics_priority = 10 # después del jugador: corrige lo que él calculó
	add_to_group(&"suelo_cordillera")


func _physics_process(delta: float) -> void:
	var p := GameSession.player as Player
	if not is_instance_valid(p) or Vector2(p.global_position.x - global_position.x, p.global_position.z - global_position.z).length_squared() > radio * radio:
		_adentro = false
		return
	aplicar(p, delta)


func aplicar(p: Player, delta: float) -> void:
	var piso := p.is_on_floor()
	if gravedad < 1.0 and not piso and not p.modo_vuelo and not p.dead:
		p.velocity -= p.get_gravity() * (1.0 - gravedad) * delta
	if not patina:
		return
	var plano := Vector3(p.velocity.x, 0.0, p.velocity.z)
	if not piso or p.dodge_left > 0.0 or p.riding.active() or not _adentro:
		_impulso = plano
	else:
		_impulso = _impulso.lerp(plano, minf(agarre * delta, 1.0))
		p.velocity.x = _impulso.x
		p.velocity.z = _impulso.z
	_adentro = true
