class_name Factions
extends RefCounted
## Liga, Orden y Círculo: cómo te tratan y cómo se llevan entre ellas. Todo vive en los flags del mundo.

const ALL: Array[String] = ["Liga", "Orden", "Círculo"]
const BY_ID := {&"liga_artesanos": "Liga", &"orden_sello": "Orden", &"circulo_vacio": "Círculo"}
const START := {"Liga_Orden": 0, "Liga_Círculo": 10, "Orden_Círculo": -30}

static func _key(a: String, b: String) -> String:
	return a + "_" + b if ALL.find(a) < ALL.find(b) else b + "_" + a

static func relation(a: String, b: String) -> int:
	var key := _key(a, b)
	return int(GameSession.world.flags.get(StringName("rel_" + key), START[key]))

static func _shift(a: String, b: String, by: int) -> void:
	GameSession.set_flag(StringName("rel_" + _key(a, b)), clampi(relation(a, b) + by, -100, 100))

static func standing(bloc: String) -> int:
	return int(GameSession.world.flags.get(StringName("trato_" + bloc), 0))

static func _favor(bloc: String, by: int) -> void:
	GameSession.set_flag(StringName("trato_" + bloc), clampi(standing(bloc) + by, -30, 30))

static func word(value: int) -> String:
	return "aliadas" if value >= 25 else ("en guerra" if value <= -25 else "tensas")

## Ayudaste a `bloc`: sus aliadas lo celebran, sus enemigas te lo cobran, y entre ellas algo se mueve.
static func help(bloc: String, amount: int = 4) -> void:
	if not bloc in ALL:
		return
	_favor(bloc, amount)
	var said: Array[String] = []
	for other in ALL:
		if other == bloc:
			continue
		var was := word(relation(bloc, other))
		if was == "en guerra":
			_favor(other, -maxi(1, amount / 2))
			_shift(bloc, other, -amount * 2)
		elif was == "aliadas":
			_favor(other, maxi(1, amount / 2))
		else:
			_shift(bloc, other, amount if relation(bloc, other) > 0 else -amount)
		if word(relation(bloc, other)) != was:
			said.append("%s y %s ahora están %s" % [bloc, other, word(relation(bloc, other))])
	EventBus.toast.emit("La %s te lo agradece%s" % [bloc, "" if said.is_empty() else " · " + said[0]], &"info")

static func of_npc(npc_id: StringName) -> String:
	if String(npc_id).begins_with("guardia") or npc_id in [&"ines", &"sargento_montiel"]:
		return "Orden"
	var d := Database.get_def(&"npc", npc_id) as NpcDefinition
	return String(BY_ID.get(d.faction, "")) if d else ""

static func on_quest(id: StringName) -> void:
	var q := Database.get_def(&"quest", id) as QuestDefinition
	if q and q.giver != &"":
		var bloc := of_npc(q.giver)
		if bloc != "":
			help(bloc, 2)

## Saludo según el trato, "" si no hay nada que decir.
static func greeting(npc_id: StringName) -> String:
	var bloc := of_npc(npc_id)
	if bloc == "":
		return ""
	var guard := String(npc_id).begins_with("guardia") or npc_id == &"ines"
	var v := standing(bloc)
	if v >= 8:
		return "Firme. La Orden te tiene anotado como amigo. Pasá." if guard else "La %s habla bien de vos. Te hago precio." % bloc
	if v <= -8:
		return "Quieto ahí. La Orden no te quiere cerca. Te estoy mirando." if guard else "La %s no olvida. Pagá y andate." % bloc
	for other in ALL:
		if other != bloc and relation(bloc, other) <= -25:
			return "Ojo con la %s. Con ellos estamos en guerra." % other
	return ""

static func lines() -> Array[String]:
	var out: Array[String] = []
	for bloc in ALL:
		out.append("%s: trato con vos %+d" % [bloc, standing(bloc)])
	for pair: Array in [["Liga", "Orden"], ["Liga", "Círculo"], ["Orden", "Círculo"]]:
		out.append("%s y %s: %s" % [pair[0], pair[1], word(relation(pair[0], pair[1]))])
	return out
