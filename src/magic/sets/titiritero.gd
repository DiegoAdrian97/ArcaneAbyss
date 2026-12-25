extends SetPower
## El Titiritero: un ánima siempre, y todas pegan a la par.

const SHARE := 0.25
const BACK := 3.0
const TICK := 0.2
const FAR := 12.0

var _puppet: Variant = null
var _wait := 0.0
var _seen: Dictionary[int, Vector3] = {} ## ánima -> dónde estaba
var _revived: Dictionary[int, bool] = {}
var _coming: Array[Dictionary] = []
var _tick := 0.0

func _alive(a: Variant) -> bool:
	return is_instance_valid(a) and not (a as SummonAlly).combatant.dead

func hit(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if n < 4:
		return
	for a: SummonAlly in animas():
		if not target.dead:
			arc(&"oscuridad", a.combatant.aim_point(), target.aim_point())
			echo(target, r.final * SHARE, &"oscuridad")

func step(delta: float) -> void:
	_tick += delta
	if _tick < TICK and _alive(_puppet):
		return
	delta = _tick
	_tick = 0.0
	if not _alive(_puppet):
		_wait -= delta
		if _wait <= 0.0:
			_puppet = raise_anima(pos() + Vector3(1.2, 0.0, 0.5))
			(_puppet as SummonAlly).left = INF
			_wait = BACK
	elif (_puppet as SummonAlly).global_position.distance_to(pos()) > FAR: # no sabe subir ni rodear: vuelve al lado
		(_puppet as SummonAlly).global_position = pos() + Vector3(1.2, 0.0, 0.5)
	if n < 6:
		return
	var now: Dictionary[int, Vector3] = {}
	for a: SummonAlly in animas():
		if a != _puppet: # el fijo vuelve solo
			now[a.get_instance_id()] = a.global_position
	for id: int in _seen:
		if not now.has(id) and not _revived.has(id):
			_coming.append({"left": BACK, "at": _seen[id]})
	_seen = now
	for c: Dictionary in _coming.duplicate():
		c.left -= delta
		if c.left <= 0.0:
			_coming.erase(c)
			if animas().size() < SummonAlly.cap_of(me):
				_revived[raise_anima(c.at).get_instance_id()] = true

func off() -> void:
	dismiss(_puppet)
	_puppet = null
	super()
