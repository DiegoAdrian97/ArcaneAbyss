class_name Jobs
extends RefCounted
## Los encargos: catálogo, estado guardado, premios y la lista que muestra el diario.

## kind: guion que lo corre ("" = no tiene escena). once: se hace una sola vez.
const LIST: Array[Dictionary] = [
	{"title": "La tinta delatora · Investigación", "kind": "case", "bloc": "Liga", "gold": 400, "xp": 900, "once": true, "level": 1,
		"text": "Mataron al escribano junto al camino de la laguna. Juntá pruebas, escuchá a los tres sospechosos y acusá."},
	{"title": "Un sello para tres · Decisión", "kind": "", "bloc": "", "gold": 50, "xp": 0, "once": true, "level": 1,
		"text": "Cedé el sello de aduanas a una facción. No se deshace."},
	{"title": "Última línea · Defensa", "kind": "waves", "bloc": "Orden", "gold": 350, "xp": 800, "once": false, "level": 3,
		"text": "Cinco oleadas van por el carro de grano. Que no lo rompan."},
	{"title": "Carga frágil · Escolta", "kind": "escort", "bloc": "Liga", "gold": 350, "xp": 800, "once": false, "level": 3,
		"text": "Llevá la caravana por el camino del este. Si te alejás, frena."},
	{"title": "Manos ligeras · Persecución", "kind": "chase", "bloc": "Liga", "gold": 200, "xp": 500, "once": false, "level": 1,
		"text": "Corré al ladrón. Se cansa. Cortá camino."},
	{"title": "Garras de bronce · Cacería", "kind": "hunt", "bloc": "Círculo", "gold": 300, "xp": 800, "once": false, "level": 4,
		"text": "Seguí el rastro. La sangre y las ramas rotas no mienten."},
	{"title": "Silenciar el eco · Exterminio", "kind": "", "bloc": "Orden", "gold": 200, "xp": 0, "once": false, "level": 1,
		"text": "Eliminá veinte espectros, en cualquier región."},
	{"title": "La ciudad sepultada · Exploración", "kind": "city", "bloc": "Círculo", "gold": 450, "xp": 1200, "once": true, "level": 4,
		"text": "Al oeste del Valle hay calles que nadie pisa. Encontrá el cofre."},
	{"title": "El último maestro · Clase", "kind": "master", "bloc": "", "gold": 400, "xp": 1500, "once": true, "level": 5,
		"text": "El maestro de tu clase te espera para un duelo. Ganale y es tuya su técnica."},
	{"title": "Sin tregua · Extrema contra reloj", "kind": "waves", "bloc": "Orden", "gold": 1200, "xp": 5000, "once": false, "level": 100,
		"text": "Cuatro oleadas, dos élites por oleada, 150 segundos.", "extreme": true},
	{"title": "Sangre seca · Extrema sin curas", "kind": "waves", "bloc": "Círculo", "gold": 800, "xp": 3000, "once": false, "level": 40,
		"text": "Nada te cura: ni pociones ni hechizos. Cuidá cada golpe.", "extreme": true},
	{"title": "Doble corona · Extrema doble élite", "kind": "waves", "bloc": "Liga", "gold": 1000, "xp": 4000, "once": false, "level": 60,
		"text": "Dos jefes de banda a la vez. Si uno cae, el otro enfurece.", "extreme": true},
]
const NO_HEAL := 10

static var live: Mission ## la escena en curso, si hay
static var beacon := Vector3.INF ## dónde empieza, mientras la escena no está armada

static func current() -> int:
	var i := int(GameSession.world.flags.get(&"encargo", -1))
	return i if i < LIST.size() else -1

## Lo que hay que recordar del encargo activo. Se guarda con el mundo.
static func state() -> Dictionary:
	var d: Dictionary = GameSession.world.flags.get(&"encargo_est", {})
	if int(d.get(&"job", -1)) != current():
		d = {&"job": current()}
		GameSession.world.flags[&"encargo_est"] = d
	return d

static func blocked() -> bool:
	return not QuestService.tutorial_done() or QuestService.state(&"m1_despertar") == &"activa" or bool(GameSession.flag(&"prueba_activa", false))

static func available(i: int) -> bool:
	var j := LIST[i]
	var f := GameSession.world.flags
	if GameSession.character.level < int(j.level) or (j.once and f.get(StringName("hecho_%d" % i), false)):
		return false
	return int(f.get(StringName("encargo_dia_%d" % i), -1)) != GameSession.world.day

static func start(i: int) -> bool:
	if current() >= 0 or blocked() or not available(i):
		return false
	GameSession.set_flag(&"encargo", i)
	GameSession.world.flags.erase(&"encargo_est")
	if i == 6:
		GameSession.set_flag(&"bajas_eco", 0)
	return true

static func abandon() -> void:
	GameSession.set_flag(&"encargo", -1)
	GameSession.world.flags.erase(&"encargo_est")

static func complete(extra_gold: int = 0, bloc: String = "") -> void:
	var i := current()
	if i < 0:
		return
	var j := LIST[i]
	GameSession.set_flag(StringName("hecho_%d" % i), true)
	GameSession.set_flag(StringName("encargo_dia_%d" % i), GameSession.world.day)
	abandon()
	var gold := int(j.gold) + extra_gold
	GameSession.add_resource(&"oro", gold)
	GameSession.grant_xp(int(j.xp))
	EventBus.toast.emit("Encargo cumplido · %d de oro" % gold, &"bien")
	AudioService.play(&"mision_completa")
	if j.get("extreme", false) and LootService.PREFERRED.has(GameSession.character.hero_class):
		var prize := LootService.make_item(LootService.tier_of(LootService.PREFERRED[GameSession.character.hero_class], GameSession.character.level), GameSession.character.level, &"epico")
		if InventoryService.loot(prize):
			EventBus.toast.emit("Premio extremo: " + prize.definition().display_name, &"bien")
	Factions.help(bloc if bloc != "" else String(j.bloc))

static func fail(why: String) -> void:
	var i := current()
	if i < 0:
		return
	GameSession.set_flag(StringName("encargo_dia_%d" % i), GameSession.world.day)
	abandon()
	EventBus.toast.emit("Encargo fallido · " + why, &"mal")
	AudioService.play(&"ui_error")

static func decide(bloc: String) -> void:
	if current() != 1 or not bloc in Factions.ALL:
		return
	GameSession.set_flag(&"pacto", bloc)
	complete(0, bloc)
	Factions.help(bloc, 6)

## Lista de encargos y relaciones, para el diario. `redraw` vuelve a armar la pantalla.
static func fill(col: VBoxContainer, redraw: Callable) -> void:
	var i := current()
	if i < 0:
		col.add_child(UiKit.wrap_label("Elegí un encargo. El rastreador te marca dónde empieza.", UiKit.SMALL))
		for n in LIST.size():
			if not available(n):
				continue
			col.add_child(UiKit.button(String(LIST[n].title), func() -> void:
				start(n)
				redraw.call()))
			col.add_child(UiKit.wrap_label(String(LIST[n].text), UiKit.SMALL, UiKit.ASH))
	else:
		col.add_child(UiKit.label(String(LIST[i].title), UiKit.H2))
		col.add_child(UiKit.wrap_label(String(LIST[i].text), UiKit.SMALL))
		if i == 1:
			for bloc in Factions.ALL:
				col.add_child(UiKit.button("Dar el sello a la " + bloc, func() -> void:
					decide(bloc)
					redraw.call()))
		elif i == 6:
			col.add_child(UiKit.label("Espectros %d/20" % int(GameSession.flag(&"bajas_eco", 0)), UiKit.H3))
		col.add_child(UiKit.button("Abandonar encargo", func() -> void:
			abandon()
			redraw.call()))
	col.add_child(UiKit.rule())
	col.add_child(UiKit.label("Facciones", UiKit.H3))
	for line in Factions.lines():
		col.add_child(UiKit.label(line, UiKit.SMALL))
