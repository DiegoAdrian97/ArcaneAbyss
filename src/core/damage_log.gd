class_name DamageLog
extends RefCounted
## Cuánto daño hizo cada técnica: en la pelea (la de ahora o la última) y en total, que se guarda con el personaje.

const WEAPON := &"arma"
const ALLIES := &"aliados"
const OTHER := &"otros"

## clave -> {dano, golpes, criticos, mayor, bajas}
var fight: Dictionary = {}
var _started := 0
var _last := 0
var _over := true


## Arranca una pelea nueva con el próximo golpe; la anterior se puede seguir mirando.
func end_fight() -> void:
	_over = true


func seconds() -> float:
	return maxf(1.0, (_last - _started) / 1000.0)


func note(hit: HitInfo, r: HitResult, me: Combatant, total: Dictionary) -> void:
	if r.final <= 0.0:
		return
	var now := Time.get_ticks_msec()
	if _over:
		fight.clear()
		_started = now
		_over = false
	_last = now
	var key := key_of(hit, me)
	for book: Dictionary in [fight, total]:
		var e: Dictionary = book.get_or_add(key, {&"dano": 0.0, &"golpes": 0, &"criticos": 0, &"mayor": 0.0, &"bajas": 0})
		e[&"dano"] += r.final
		e[&"golpes"] += 1
		e[&"criticos"] += int(r.crit)
		e[&"mayor"] = maxf(e[&"mayor"], r.final)
		e[&"bajas"] += int(r.killed)


static func key_of(hit: HitInfo, me: Combatant) -> StringName:
	if hit.spell:
		return WEAPON if hit.spell.basic else hit.spell.key
	if hit.origin_spell != &"":
		return hit.origin_spell
	if hit.source != me:
		return ALLIES
	return WEAPON if hit.tags.has(&"arma") or hit.tags.has(&"melee") else OTHER


static func title(key: StringName, role: String) -> String:
	match key:
		WEAPON: return "Golpes de arma"
		ALLIES: return "Aliados e invocaciones"
		OTHER: return "Efectos de equipo"
	var i: int = SpellFactory.Kit.index(role, key) if role != "" else -1
	if i >= 0:
		return SpellFactory.Kit.title(role, i)
	var p := String(key).split(".")
	return SpellFactory.build(p[0], p[1], p[2]).name if p.size() == 3 else String(key).capitalize()


## [[clave, datos, parte del total 0..1]…] de mayor a menor.
static func ranking(book: Dictionary) -> Array:
	var sum := 0.0
	for k: Variant in book:
		sum += float(book[k][&"dano"])
	var out: Array = book.keys().map(func(k: Variant) -> Array: return [StringName(k), book[k], float(book[k][&"dano"]) / maxf(1.0, sum)])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[2] > b[2])
	return out
