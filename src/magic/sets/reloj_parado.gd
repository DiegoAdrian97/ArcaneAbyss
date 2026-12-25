extends SetPower
## Reloj Parado: un hechizo gratis y el tiempo quieto.

const EVERY := 5
const LOW := 0.3
const STOP := 3.0
const RADIUS := 12.0
const REPEAT := 0.5
const CD := 45.0
const TRIPLE := 3.0

var _count := 0
var _charged := -1.0 ## hasta cuándo pega el triple el hechizo que sale
var _left := 0.0
var _echo: Dictionary[int, Array] = {} ## enemigo -> [combatiente, lo pegado]

func cast(spec: SpellSpec) -> void:
	if n < 4:
		return
	_count += 1
	if _count % EVERY == 0:
		me.restore_mana(spec.spent)
		fx.caster.cooldowns.erase(spec.key)
		fx.caster.recovery = 0.0
		_charged = me.clock + 1.5
		SpellVfx.spark(me.aim_point(), &"hielo", 1.2)

func boost(_target: Combatant, h: HitInfo) -> float:
	return TRIPLE if me.clock < _charged and h.tags.has(&"hechizo") else 1.0

func raw_hit(target: Combatant, _hit: HitInfo, r: HitResult) -> void:
	if _left > 0.0 and _echo.has(target.uid):
		_echo[target.uid][1] += r.final

func step(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			for e: Array in _echo.values():
				if is_instance_valid(e[0]) and e[1] > 0.0:
					strike(e[0], e[1] * REPEAT, &"arcano")
			_echo.clear()
	elif n >= 6 and me.health < me.max_health() * LOW and cool(&"cj_reloj_parado_6", CD):
		_left = STOP
		buff(&"cj_reloj_parado_6", {}, STOP, "Tiempo parado")
		SpellVfx.gear_burst(&"hielo", pos() + Vector3.UP, RADIUS * 0.5)
		for f: Combatant in foes(RADIUS):
			f.apply_status(&"aturdido", STOP, 0.0, me)
			_echo[f.uid] = [f, 0.0]
