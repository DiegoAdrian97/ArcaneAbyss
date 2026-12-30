class_name Ardor
extends Node3D
## Lava al aire: pisarla quema de a golpes.

const RADIO := 4.3
var _wait := 0.0

func _physics_process(delta: float) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = 0.5
	var p := GameSession.player
	if not is_instance_valid(p):
		return
	var off := p.global_position - global_position
	if absf(off.y) > 1.2 or Vector2(off.x, off.z).length() > RADIO:
		return
	var c := GameSession.player_combatant()
	if c:
		c.receive(HitInfo.make(null, c.max_health() * 0.05, &"fuego", [&"dot"]))
