class_name DragonAlly
extends Node3D
## Dragón espectral: orbita sobre los enemigos y arrasa con su aliento. No se lo puede dañar.

const MODEL := "res://assets/models/chars/dragon.tscn"
const HEIGHT := 6.0
const ORBIT := 10.0
const ORBIT_SPEED := 0.9
const BREATH_RANGE := 16.0
const BREATH_COS := 0.9
const BREATH_TICK := 0.25
const BREATH_MULT := 0.9

## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var master: Combatant:
	get:
		return master if is_instance_valid(master) else null
var element: StringName
var spec: SpellSpec
var left := 15.0
var focus: Vector3
var _angle := 0.0
var _acc := 0.0
var _roar := 0.0
var _flap := 0.0
var _beam: Node3D

static func summon(owner_c: Combatant, s: SpellSpec, seconds: float) -> DragonAlly:
	var d := DragonAlly.new()
	d.master = owner_c
	d.element = s.element
	d.spec = s
	d.left = seconds
	d.focus = owner_c.world_position()
	d.add_to_group(&"allies")
	SpellVfx.effects_root().add_child(d)
	d.global_position = d.focus + Vector3(0.0, HEIGHT + 6.0, ORBIT)
	if ResourceLoader.exists(MODEL):
		var model := (load(MODEL) as PackedScene).instantiate() as Node3D
		d.add_child(model)
		var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if anim and anim.has_animation(&"idle"):
			anim.play(&"idle")
		var aura := SpellVfx.aura(s.color, 2.0)
		d.add_child(aura)
	else:
		d.add_child(SpellVfx.dragon_body(s.element))
	d._beam = SpellVfx.beam(s)
	d._beam.visible = false
	SpellVfx.effects_root().add_child(d._beam)
	d.tree_exiting.connect(func() -> void: SpellVfx.release(d._beam))
	MagicUtil.sfx("dragon_rugido", d.global_position)
	return d

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if is_queued_for_deletion():
		return
	left -= delta
	if left <= 0.0 or not is_instance_valid(master) or master.dead:
		queue_free()
		return
	var foes := MagicUtil.hostiles(master.faction, master.world_position(), 30.0,master)
	var aim := foes[0].world_position() if not foes.is_empty() else master.world_position() + master.forward() * 8.0
	focus = focus.lerp(aim, minf(1.0, 1.5 * delta))
	_angle += ORBIT_SPEED * delta
	var goal := focus + Vector3(cos(_angle) * ORBIT, HEIGHT, sin(_angle) * ORBIT)
	global_position = global_position.lerp(goal, minf(1.0, 3.0 * delta))
	var look := aim - global_position
	if Vector2(look.x, look.z).length() > 0.1:
		basis = Basis.looking_at(look.normalized())
	_flap -= delta
	if _flap <= 0.0:
		_flap = 0.9
		MagicUtil.sfx("dragon_aleteo", global_position)
	_roar += delta
	if _roar >= 5.0:
		_roar = 0.0
		MagicUtil.sfx("dragon_rugido", global_position)
	var mouth := global_position - basis.z * 2.2
	_beam.visible = not foes.is_empty() and mouth.distance_to(aim) <= BREATH_RANGE
	if _beam.visible:
		SpellVfx.beam_update(_beam, mouth, aim)
	_acc += delta
	if _acc >= BREATH_TICK:
		_acc -= BREATH_TICK
		if _beam.visible:
			_breathe(mouth, (aim + Vector3.UP - mouth).normalized(), aim)

## Cono de aliento más salpicadura donde toca el suelo.
func _breathe(mouth: Vector3, dir: Vector3, at: Vector3) -> void:
	for c: Combatant in MagicUtil.hostiles(master.faction, at, BREATH_RANGE,master):
		var to := c.aim_point() - mouth
		if c.world_position().distance_to(at) <= 3.5 or (to.length() <= BREATH_RANGE and dir.dot(to.normalized()) >= BREATH_COS):
			SpellEffects.hit(master, spec, c, BREATH_MULT, {"from": mouth, "pull_to": at, "tags": [&"definitiva"]})
	SpellVfx.impact(spec, at, Vector3.UP)
