extends SetPower
## Los Tres Oficios: alternar rinde.

const WINDOW := 3.0
const CROSS := 1.2
const COMBO := 6.0
const BLAST := 1.5
const EVERY := 8.0
const RADIUS := 4.0
const FURY := 30.0
const SPEED := 15.0
const MASTERY := 6.0

var _weapon := -100.0
var _spell := -100.0
## Lo mismo para el combo: se gasta al explotar.
var _done: Array[float] = [-100.0, -100.0, -100.0] ## arma, hechizo, esquive o bloqueo
var _element: StringName = &"arcano"
var _at := Vector3.INF

func boost(_target: Combatant, h: HitInfo) -> float:
	var other := _weapon if h.tags.has(&"hechizo") else (_spell if h.tags.has(&"arma") else -100.0)
	return CROSS if me.clock - other <= WINDOW else 1.0

func raw_hit(target: Combatant, h: HitInfo, _r: HitResult) -> void:
	_at = target.world_position()
	if h.tags.has(&"arma"):
		_weapon = me.clock
		_done[0] = me.clock
	elif h.tags.has(&"hechizo"):
		_spell = me.clock
		_done[1] = me.clock
		_element = h.element
	_combo()

func dodge() -> void:
	_done[2] = me.clock
	_combo()

func hurt(_hit: HitInfo, r: HitResult) -> void:
	if r.blocked or r.parried:
		dodge()

func _combo() -> void:
	if n < 4 or _done.any(func(t: float) -> bool: return me.clock - t > COMBO):
		return
	if not cool(&"cj_tres_oficios_4", EVERY):
		return
	_done = [-100.0, -100.0, -100.0]
	blast(_element, _at, RADIUS, power() * BLAST)
	if n >= 6:
		buff(&"cj_tres_oficios_6", {&"dano_total_pct": FURY, &"vel_ataque": SPEED, &"vel_lanzamiento": SPEED}, MASTERY, "Maestría")
