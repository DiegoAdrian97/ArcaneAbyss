extends SetPower
## El Rey Quieto: no se mueve y lo paga el que pega.

const STILL := 1.0
const GUARD := 0.75
const EVERY := 5
const RADIUS := 5.0
const HEAL := 0.1
const TIMES := 3.0

var _still := 0.0
var _last := Vector3.INF
var _count := 0
var _got := 0.0

func _rooted() -> bool:
	return n >= 4 and _still >= STILL

func step(delta: float) -> void:
	var at := pos()
	_still = _still + delta if at.distance_to(_last) < 0.02 else 0.0
	_last = at
	if not _rooted():
		unbuff(&"cj_rey_quieto_4")
	elif GameSession.buffs.has(&"cj_rey_quieto_4"):
		GameSession.buffs[&"cj_rey_quieto_4"].left = 0.3
	else:
		buff(&"cj_rey_quieto_4", {&"espinas": me.stats.get_stat(&"espinas")}, 0.3, "Raíces")

func taken(_hit: HitInfo, amount: float) -> float:
	return amount * GUARD if _rooted() else amount

func hurt(h: HitInfo, r: HitResult) -> void:
	if n < 6 or r.final + r.absorbed <= 0.0 or h.tags.has(&"dot"):
		return
	_got += r.final + r.absorbed
	_count += 1
	if _count < EVERY:
		return
	var dealt := 0.0
	SpellVfx.gear_burst(&"zarza", pos() + Vector3.UP, RADIUS)
	for f: Combatant in foes(RADIUS):
		var before := f.health
		strike(f, _got * TIMES, &"fisico")
		dealt += before - f.health
	me.heal(dealt * HEAL)
	_count = 0
	_got = 0.0
