class_name Ultimate
extends Node3D
## Base de las definitivas: elemento dominante, duración y golpes propios (tag "definitiva").

signal finished()

const Look := preload("res://src/magic/ultimates/ultimate_look.gd")

var caster: SpellCaster
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var owner_c: Combatant:
	get:
		return owner_c if is_instance_valid(owner_c) else null
var element: StringName
## Clase del que la lanzó: decide cómo se ve ("" = efectos genéricos).
var role := ""
## Color, estado y sonido del elemento; damage = potencia base del portador.
var spec: SpellSpec
var left := 5.0
var _over := false

func start(from_caster: SpellCaster, dominant: StringName, origin: Vector3, dir: Vector3) -> void:
	caster = from_caster
	owner_c = from_caster.combatant
	element = dominant
	role = owner_c.hero_class
	spec = SpellFactory.build(element, &"area", &"ninguno", owner_c)
	spec.key = &""
	spec.set_meta("source_peer",owner_c.peer_id if owner_c.peer_id else (1 if owner_c == GameSession.player_combatant() else 0))
	spec.set_meta("ultimate_role",role)
	EventBus.coop_visual.emit(spec,"ultimate",owner_c.world_position(),dir,0.0)
	spec.damage = MagicUtil.power(owner_c)
	add_to_group(&"magic_ultimates")
	SpellVfx.effects_root().add_child(self)
	global_position = owner_c.world_position()
	if Look.tiene(role):
		Look.activar(role, spec.color, global_position)
	else:
		SpellVfx.ultimate_cast(element, global_position)
	MagicUtil.sfx("impacto_%s" % element, global_position, 4.0)
	MagicUtil.shake(0.8, 0.5)
	EventBus.screen_flash.emit(SpellVfx.color_of(element), 0.5)
	EventBus.noise_made.emit(global_position, 40.0, owner_c.body())
	_begin(origin, dir)

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if _over:
		return
	if not is_instance_valid(owner_c) or owner_c.dead:
		finish()
		return
	left -= delta
	_update(delta)
	if left <= 0.0:
		finish()

func finish() -> void:
	if _over:
		return
	_over = true
	_end()
	finished.emit()
	queue_free()

## Onda de la definitiva, con la marca de la clase.
func wave(at: Vector3, radius: float) -> void:
	EventBus.coop_visual.emit(spec,"wave",at,Vector3.ZERO,radius)
	if Look.tiene(role):
		Wildfire.touch(spec, at) # la onda genérica también lo hacía
		Look.onda(role, spec.color, at, radius)
	else:
		SpellVfx.pulse(spec, at, radius)

func foes(at: Vector3, radius: float) -> Array[Combatant]:
	return MagicUtil.hostiles(owner_c.faction, at, radius,owner_c)

func strike(c: Combatant, mult: float, from: Vector3) -> void:
	SpellEffects.hit(owner_c, spec, c, mult, {"from": from, "pull_to": from, "tags": [&"definitiva"]})

func blast(at: Vector3, radius: float, mult: float) -> void:
	SpellEffects.explosion(owner_c, owner_c.faction, spec, at, radius, mult, [], {"tags": [&"definitiva"], "knockback": 7.0, "sin_vfx": Look.tiene(role)})

func _begin(_origin: Vector3, _dir: Vector3) -> void:
	pass

func _update(_delta: float) -> void:
	pass

func _end() -> void:
	pass
