class_name Siege
extends QuestSpot
## Un lugar que al usarlo trae oleadas; el paso se cumple cuando no queda nadie en pie.

const LEAVE := 95.0 ## Alejarse tanto lo abandona: hay que empezar de nuevo.

@export var waves: Array = []
@export var level: int = 1
@export var ring: float = 10.0
## De dónde salen, respecto de este lugar.
@export var from: Vector3

var _director: EncounterDirector


func _setup() -> void:
	super()
	if quest_id == &"telescopio_mayor":
		EventBus.spell_cast.connect(_charge_telescope)
	_director = EncounterDirector.new()
	_director.name = "Oleadas"
	_director.waves = waves
	_director.level = level
	_director.radius = ring
	_director.position = from
	add_child(_director)
	_director.wave_started.connect(func(i: int) -> void:
		say("Oleada %d de %d" % [i + 1, waves.size()], &"mal"))
	_director.finished.connect(func() -> void:
		mark_done()
		sound(&"runa_nueva")
		QuestService.notify(&"interact", quest_id if quest_id != &"" else uid)
		_refresh())


func _charge_telescope(_spell: SpellSpec, caster: Combatant) -> void:
	var step := QuestService.current_step(&"a7_observatorio")
	if step == null or step.target != &"carga_observatorio" or not is_instance_valid(caster) or caster.faction != Combatant.Faction.PLAYER:
		return
	if caster.world_position().distance_squared_to(global_position) > 256.0:
		return
	QuestService.notify(&"cast", &"carga_observatorio")
	sound(&"runa_nueva")

func _use(_player: Node) -> bool:
	if is_done() or _director.running:
		return false
	sound(use_sound)
	_director.start()
	return false # el aviso a la misión sale al terminar


func _physics_process(_delta: float) -> void:
	if _director.running and is_instance_valid(GameSession.player) and GameSession.player.global_position.distance_to(global_position) > LEAVE:
		_director.reset()
		say("Te fuiste. Vas a tener que empezar de nuevo.", &"mal")
