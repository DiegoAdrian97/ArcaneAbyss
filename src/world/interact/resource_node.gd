class_name ResourceNode
extends Interactable
## Árbol, veta, cristal de esencia o hierbas. Se junta a golpes; rebrota al día siguiente.

## [prompt, sonido, color, tamaño, golpes, min, max]
const KINDS := {
	&"madera": ["Talar", &"talar", Color(0.35, 0.24, 0.14), Vector3(0.6, 3.0, 0.6), 3, 3, 6],
	&"mineral": ["Picar la veta", &"picar", Color(0.45, 0.42, 0.5), Vector3(2.0, 1.2, 1.4), 3, 2, 5],
	&"esencia": ["Extraer esencia", &"picar", Color(0.6, 0.35, 0.95), Vector3(1.6, 1.0, 1.6), 2, 1, 2],
	&"hierba": ["Juntar hierbas", &"recoger", Color(0.55, 0.85, 0.45), Vector3(0.8, 0.85, 0.8), 1, 1, 3],
}

@export_enum("madera", "mineral", "esencia", "hierba") var kind: String = "madera"

var hits := 0
var _visual: Node3D
var _combatant: Combatant

func _info() -> Array:
	return KINDS[StringName(kind)]

func _setup() -> void:
	var size: Vector3 = _info()[3]
	prompt = _info()[0]
	use_sound = _info()[1]
	use_size = size + Vector3(0.4, 0.2, 0.4)
	if kind == "hierba":
		_visual = Props.model("hierba_medicinal", size, _info()[2])
		add_child(_visual)
	else:
		_combatant = add_hittable(size, Combatant.Faction.NEUTRAL, 1000000.0)
		_visual = Props.model({"madera": "arbol_bosque_a", "mineral": "veta_mineral", "esencia": "veta_cristal"}[kind], size, _info()[2])
		_combatant.body().add_child(_visual)
		_combatant.damaged.connect(func(h: HitInfo, _r: HitResult) -> void:
			_combatant.health = _combatant.max_health()
			if h.tags.has(&"arma"):
				sound(use_sound)
				_hit())
	# Un destello que se ve de cerca lo distingue del decorado.
	var glint := Props.label("✦", (_info()[2] as Color).lightened(0.45), Vector3(0, size.y + 0.25, 0))
	glint.visibility_range_end = 28.0
	_visual.add_child(glint)
	_refresh()
	EventBus.hour_changed.connect(func(_h: float) -> void: _refresh())

func depleted() -> bool:
	return int(GameSession.world.opened.get(uid, 0)) >= GameSession.world.day

func _refresh() -> void:
	enabled = not depleted()
	_visual.visible = enabled
	if _combatant: # agotada no deja una caja invisible
		for cs: CollisionShape3D in _combatant.body().find_children("*", "CollisionShape3D", true, false):
			cs.set_deferred(&"disabled", not enabled)

func _use(_player: Node) -> bool:
	if depleted():
		return false
	_hit()
	return true

func _hit() -> void:
	if depleted():
		return
	hits += 1
	vfx(_info()[2], 10, 0.8)
	if hits < int(_info()[4]):
		prompt = "%s  %d/%d" % [_info()[0], hits, _info()[4]]
		var p := GameSession.player as Player
		if is_instance_valid(p) and p.interactor.target == self:
			EventBus.interaction_focus.emit(self)
		return
	prompt = _info()[0]
	hits = 0
	mark_done(GameSession.world.day)
	var rng := LootService.seeded(hash([uid, GameSession.world.day]))
	World.spill(get_parent(), position + Vector3(0, 0.8, 0.7),
		{"items": [], "resources": {StringName(kind): rng.randi_range(_info()[5], _info()[6])}})
	_refresh()
