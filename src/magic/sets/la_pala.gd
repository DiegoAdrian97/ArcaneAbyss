extends SetPower
## La Pala: desentierra ayudantes.

const RAISE := 0.35
const SHARE := 0.15
const MIGHT := 2.0
const ORDER := 4.0

var _mine: Array = []

func kill(target: Combatant, _hit: HitInfo) -> void:
	if chance(RAISE):
		_raise(target.world_position())

func _raise(at: Vector3) -> void:
	var a := raise_anima(at)
	a.might = MIGHT if n >= 4 else 1.0
	_mine.append(a)

func taken(h: HitInfo, amount: float) -> float:
	if n < 4 or amount <= 0.0:
		return amount
	var list := animas()
	if list.is_empty():
		return amount
	var part := HitInfo.make(null, amount * SHARE, h.element, [&"reflejo"])
	part.blockable = false
	part.dodgeable = false
	(list[0] as SummonAlly).combatant.receive(part)
	return amount * (1.0 - SHARE)

func hit(target: Combatant, h: HitInfo, _r: HitResult) -> void:
	if n < 6 or not h.tags.has(&"pesado") or not cool(&"cj_la_pala_6", 0.3): # una vez por golpe, no por enemigo tocado
		return
	if animas().is_empty():
		_raise(pos() + Vector3(1.0, 0.0, 0.0))
	for a: SummonAlly in animas():
		if not target.dead:
			a.global_position = target.world_position() + Vector3(a.global_position.x - target.world_position().x, 0.0, a.global_position.z - target.world_position().z).limit_length(1.2)
			var might := a.might
			a.might = might * ORDER
			a.attack(target)
			a.might = might

func off() -> void:
	for a: Variant in _mine:
		dismiss(a)
	_mine.clear()
	super()
