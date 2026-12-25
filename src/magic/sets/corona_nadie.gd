extends SetPower
## Corona de Nadie: un cortejo que crece y se junta.

const GROW := 0.1
const TOP := 5
const EVERY := 20.0
const FIRST := 5.0
const LASTS := 8.0
const MIGHT := 3.0
const SPLASH := 3.0
const TICK := 0.2

var _grown := 0
var _wait := FIRST
var _giant: Variant = null
var _left := 0.0
var _mine: Array = []
var _tick := 0.0

func _merged() -> bool:
	return is_instance_valid(_giant) and not (_giant as SummonAlly).combatant.dead

func kill(target: Combatant, _hit: HitInfo) -> void:
	if n < 4:
		return
	if not _merged(): # el tope echaría justo al grande
		_mine.append(raise_anima(target.world_position()))
	_grown = mini(_grown + 1, TOP)
	buff(&"cj_corona_nadie_4", {}, 3600.0, "Cortejo", _grown)

func step(delta: float) -> void:
	_tick += delta
	if _tick < TICK:
		return
	delta = _tick
	_tick = 0.0
	if n >= 6:
		if _merged():
			_left -= delta
			if _left <= 0.0:
				dismiss(_giant)
		else:
			_wait -= delta
			if _wait <= 0.0 and not animas().is_empty():
				_merge()
	if n >= 4:
		for a: SummonAlly in animas():
			var big: bool = a == _giant
			a.might = (1.0 + GROW * _grown) * (MIGHT if big else 1.0)
			a.look.scale = Vector3.ONE * (1.0 + GROW * _grown) * (2.0 if big else 1.0)

func _merge() -> void:
	var at := pos() + Vector3(1.5, 0.0, 0.0)
	for a: SummonAlly in animas():
		a.expire()
	_giant = raise_anima(at)
	(_giant as SummonAlly).splash = SPLASH
	_mine.append(_giant)
	_left = LASTS
	_wait = EVERY
	SpellVfx.gear_burst(&"oscuridad", at + Vector3.UP, 2.0)

func off() -> void:
	for a: Variant in _mine:
		dismiss(a)
	_mine.clear()
	_giant = null
	super()
