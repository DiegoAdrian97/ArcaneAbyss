extends SetPower
## Espejo Roto: se repite y junta esquirlas.

const TWICE := 0.15
const TOP := 6
const EACH := 3.0
const SHOT := 0.8

var _shards: Array[Node3D] = []

func raw_hit(target: Combatant, h: HitInfo, r: HitResult) -> void:
	if h.tags.has(&"hechizo") and not target.dead and chance(TWICE):
		SpellVfx.spark(target.aim_point(), h.element, 1.0)
		fx.strike(target, r.final, h.element)
	if n >= 6 and _shards.size() >= TOP:
		_fire(target)

func cast(_spec: SpellSpec) -> void:
	if n >= 4 and _shards.size() < TOP:
		_shards.append(mote(&"arcano", 0.11))
		buff(&"cj_espejo_roto_4", {&"dano_total_pct": EACH * _shards.size()}, 3600.0, "Esquirlas", _shards.size())

func _fire(target: Combatant) -> void:
	for shard: Node3D in _shards:
		drop(shard)
	_shards.clear()
	unbuff(&"cj_espejo_roto_4")
	for element: StringName in SpellFactory.ELEMENTS:
		var f := target
		if f.dead:
			var list := foes(8.0)
			if list.is_empty():
				return
			f = list[0]
		arc(element, pos() + Vector3.UP * 1.4, f.aim_point())
		strike(f, power() * SHOT, element)

func step(_delta: float) -> void:
	orbit(_shards, 0.9, 1.5, 2.0)

func off() -> void:
	_shards.clear()
	super()
