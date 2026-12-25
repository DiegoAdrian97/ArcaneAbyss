extends SetPower
## Lodo Viejo: charcos donde se pisa.

const RESIST := 0.8
const EVERY_M := 3.0
const LIFE := 4.0
const TOP := 5
const RADIUS := 1.3
const TICK := 0.25
const DOSE := 0.2 ## veneno por toque, en partes del poder; se acumula hasta cinco
const SLOW := 40.0
const FIGHT := 14.0
const HEAL := 0.02
const BONUS := 35.0

var _puddles: Array[Dictionary] = []
var _walked := 0.0
var _last := Vector3.INF
var _wait := 0.0

func taken(h: HitInfo, amount: float) -> float:
	var src: Combatant = h.source if is_instance_valid(h.source) else null
	return amount * RESIST if src and src.has_status(&"envenenado") else amount

func step(delta: float) -> void:
	if n < 4:
		return
	var at := pos()
	if _last != Vector3.INF:
		_walked += minf(at.distance_to(_last), 1.0)
	_last = at
	if _walked >= EVERY_M:
		_walked = 0.0
		if not foes(FIGHT).is_empty():
			_drop_puddle(at)
	for p: Dictionary in _puddles.duplicate():
		p.left -= delta
		if p.left <= 0.0:
			_puddles.erase(p)
			drop(p.node)
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = TICK
	var mine := false
	for p: Dictionary in _puddles:
		mine = mine or _on(p, at)
	for f: Combatant in (foes(FIGHT) if not _puddles.is_empty() else [] as Array[Combatant]): # una sola búsqueda
		var where := f.world_position()
		if _puddles.any(_on.bind(where)):
			f.apply_status(&"envenenado", 2.0, power() * DOSE, me)
			chill(f, SLOW)
	if mine and n >= 6:
		me.heal(me.max_health() * HEAL * TICK)
		buff(&"cj_lodo_viejo_6", {&"dano_total_pct": BONUS}, TICK * 2.0, "En el lodo")

func _on(puddle: Dictionary, at: Vector3) -> bool:
	return Vector2(puddle.at.x - at.x, puddle.at.z - at.z).length() <= RADIUS

func _drop_puddle(at: Vector3) -> void:
	if _puddles.size() >= TOP:
		drop(_puddles.pop_front().node)
	var node := VfxNode.new()
	VfxElements.ground_mark(node, &"veneno", RADIUS)
	VfxParticles.add(node, &"mist", &"veneno", 0.4, RADIUS * 0.6, 0.3)
	_puddles.append({"at": at, "left": LIFE, "node": keep(node, at)})

func off() -> void:
	_puddles.clear()
	super()
