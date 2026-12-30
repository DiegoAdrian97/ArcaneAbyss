class_name ConfigService
extends RefCounted
## Configuraciones guardadas del personaje: técnicas de la barra, especialización, talentos y consumibles.
## Se cambian en cualquier lado, fuera de combate. Errores como StringName ("" = ok).

const MAX := 10
const NAME_LENGTH := 24


static func all() -> Array:
	return GameSession.character.configs


static func _snapshot(name: String) -> Dictionary:
	var c := GameSession.character
	return {&"nombre": name, &"barra": c.loadout.duplicate(), &"rama": c.combat_path, &"talentos": c.talents.duplicate(),
		&"consumibles": c.consumables.duplicate()}


static func save_new(name := "") -> StringName:
	if all().size() >= MAX:
		return &"lleno"
	all().append(_snapshot(_clean(name, all().size())))
	GameSession.character.config = all().size() - 1
	EventBus.loadout_changed.emit()
	return &""


## Pisa la configuración `i` con lo que tenés puesto ahora.
static func update(i: int) -> void:
	if _valid(i):
		all()[i] = _snapshot(all()[i][&"nombre"])
		GameSession.character.config = i


static func rename(i: int, name: String) -> void:
	if _valid(i):
		all()[i][&"nombre"] = _clean(name, i)


static func remove(i: int) -> void:
	if not _valid(i):
		return
	all().remove_at(i)
	var c := GameSession.character
	c.config = -1 if c.config == i else (c.config - 1 if c.config > i else c.config)


static func use(i: int) -> StringName:
	if not _valid(i):
		return &"no_existe"
	if GameSession.in_combat:
		return &"en_combate"
	var c := GameSession.character
	var kept: Dictionary = all()[i]
	if String(kept[&"rama"]) != c.combat_path:
		SpellFactory.Kit.select_path(String(kept[&"rama"]))
	TalentService.set_all(kept[&"talentos"])
	c.loadout.clear()
	for slot: Variant in kept[&"barra"]:
		var key := StringName(kept[&"barra"][slot])
		# Lo que ya no se puede usar (otra clase, runa perdida) queda vacío y no traba el lanzamiento.
		if slot == &"definitiva" or not "." in key or c.hero_class == "" or SpellFactory.Kit.allowed(c, key):
			c.loadout[StringName(slot)] = key
	for n in 3:
		c.consumables[n] = StringName(kept[&"consumibles"][n])
	c.config = i
	EventBus.loadout_changed.emit()
	EventBus.inventory_changed.emit()
	EventBus.toast.emit("Configuración: %s" % kept[&"nombre"], &"bien")
	return &""


## La siguiente de la lista, con una sola tecla.
static func next() -> StringName:
	if all().is_empty():
		EventBus.toast.emit("Todavía no guardaste configuraciones. Se guardan en el Grimorio.", &"info")
		return &"no_existe"
	var err := use((GameSession.character.config + 1) % all().size())
	if err == &"en_combate":
		EventBus.toast.emit("No se puede cambiar en combate.", &"mal")
	return err


static func _valid(i: int) -> bool:
	return i >= 0 and i < all().size()


static func _clean(name: String, i: int) -> String:
	var out := name.strip_edges().left(NAME_LENGTH)
	return out if out != "" else "Configuración %d" % (i + 1)
