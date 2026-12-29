class_name Market
extends RefCounted
## Precio y stock según lo que pasa: caminos revueltos, la caravana, el clima y lo que vendés de más.

const GLUT := 5 ## unidades de una misma categoría en el día

static func _within(flag: StringName, days: int) -> bool:
	var day := int(GameSession.world.flags.get(flag, -100))
	return GameSession.world.day - day < days and day > 0

static func invasion() -> void:
	GameSession.set_flag(&"invasion_dia", GameSession.world.day)

static func caravan(saved: bool) -> void:
	GameSession.set_flag(&"caravana_dia", GameSession.world.day)
	GameSession.set_flag(&"caravana_ok", saved)

static func sold_today(category: StringName) -> int:
	var d: Dictionary = GameSession.world.flags.get(&"vendidos", {})
	return int(d.get(category, 0)) if int(d.get(&"dia", -1)) == GameSession.world.day else 0

static func note_sale(it: ItemInstance, count: int) -> void:
	var d: Dictionary = GameSession.world.flags.get(&"vendidos", {})
	if int(d.get(&"dia", -1)) != GameSession.world.day:
		d = {&"dia": GameSession.world.day}
	var cat := it.definition().category
	d[cat] = int(d.get(cat, 0)) + count
	GameSession.set_flag(&"vendidos", d)

## [{pct, why}], de mayor a menor peso.
static func causes(category: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var goods := category == &"consumible"
	if _within(&"invasion_dia", 2):
		out.append({"pct": 25 if goods else 10, "why": "Los caminos están revueltos."})
	if _within(&"caravana_dia", 3):
		var ok := bool(GameSession.world.flags.get(&"caravana_ok", false))
		out.append({"pct": -10 if ok else 20, "why": "Llegó la caravana que cuidaste." if ok else "Se perdió la caravana."})
	if GameSession.world.weather in [&"tormenta", &"ventisca", &"nieve"]:
		out.append({"pct": 12 if goods else 5, "why": "Con este tiempo nadie trae nada."})
	if sold_today(category) >= GLUT:
		out.append({"pct": -15, "why": "Me llenaste el depósito de eso."})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absi(a.pct) > absi(b.pct))
	return out

static func percent(category: StringName) -> int:
	var total := 0
	for c in causes(category):
		total += int(c.pct)
	return clampi(total, -35, 50)

static func stock_delta() -> int:
	var n := 0
	if _within(&"caravana_dia", 3):
		n += 2 if GameSession.world.flags.get(&"caravana_ok", false) else -2
	if _within(&"invasion_dia", 2):
		n -= 1
	return n

## "▲ 25 % · Los caminos están revueltos." o "".
static func note(category: StringName) -> String:
	var pct := percent(category)
	if pct == 0:
		return ""
	var why := ""
	for c in causes(category):
		if signi(c.pct) == signi(pct):
			why = c.why
			break
	return "%s %d %% · %s" % ["▲" if pct > 0 else "▼", absi(pct), why]

static func says() -> String:
	var all := causes(&"consumible")
	return "Hoy todo está como siempre." if all.is_empty() else String(all[0].why)
