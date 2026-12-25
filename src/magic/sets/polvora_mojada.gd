extends SetPower
## Pólvora Mojada: mechas que se encadenan.

const FUSE := 2.0
const PART := 0.3
const RADIUS := 2.5
const KIDS := 2
const KID_REACH := 4.0
const TOP := 8

var _wicks: Dictionary[int, Dictionary] = {} ## enemigo -> {foe, left, hp, at, child}

func raw_hit(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if n >= 4 and not target.dead:
		_light(target, target.health + r.final, false)

func _light(f: Combatant, hp: float, child: bool) -> bool:
	if _wicks.has(f.uid) or _wicks.size() >= TOP:
		return false
	_wicks[f.uid] = {"foe": f, "left": FUSE, "hp": hp, "at": f.world_position(), "child": child}
	SpellVfx.spark(f.aim_point(), &"fuego", 0.6)
	return true

func kill(target: Combatant, _hit: HitInfo) -> void:
	if _wicks.has(target.uid):
		_wicks[target.uid].left = 0.0

func step(delta: float) -> void:
	for uid: int in _wicks.keys():
		var w: Dictionary = _wicks[uid]
		w.left -= delta
		var f: Combatant = w.foe if is_instance_valid(w.foe) else null
		if f:
			w.at = f.world_position()
		if w.left <= 0.0 or f == null or f.dead:
			_wicks.erase(uid)
			_explode(w, f)

func _explode(w: Dictionary, f: Combatant) -> void:
	blast(&"fuego", w.at, RADIUS, (w.hp - (f.health if f else 0.0)) * PART)
	if n < 6 or w.child: # las de segunda mano no prenden otras: el freno
		return
	var left := KIDS
	for o: Combatant in foes(KID_REACH, w.at):
		if left > 0 and o != f and _light(o, o.health, true):
			left -= 1
