class_name Chest
extends Interactable
## Cofre por niveles; puede estar cerrado, con trampa u oculto.

## Objetos que trae cada nivel.
const TIERS := {&"comun": 1, &"raro": 1, &"oculto": 2, &"jefe": 3}

@export_enum("comun", "raro", "oculto", "jefe") var tier: String = "comun"
@export var level: int = 1
## Flag que hace de llave (vacío = sin cerradura).
@export var key_flag: StringName
@export var trapped: bool = false
## Invisible hasta reveal() (pared ilusoria, palanca, acertijo).
@export var hidden: bool = false

var _lid: Node3D

func _setup() -> void:
	use_sound = &"cofre_abrir"
	prompt = "Abrir cofre"
	add_child(Props.solid(Vector3(0.9, 0.55, 0.6)))
	var base := KitLib.visual(&"cofre")
	base.rotation.y = PI
	add_child(base)
	_lid = Node3D.new()
	_lid.position = Vector3(0, 0.4, -0.3)
	var lid := KitLib.visual(&"cofre_tapa")
	lid.rotation.y = PI
	lid.position = Vector3(0, 0.15, -0.06)
	_lid.add_child(lid)
	add_child(_lid)
	if is_done():
		_lid.rotation.x = -1.9
	_set_shown(is_done() or not hidden or GameSession.world.opened.has(StringName(uid + ":visto")))

## Se asigna siempre: las regiones se empaquetan con el estado que tengan al construirse.
func _set_shown(on: bool) -> void:
	visible = on
	enabled = on and not is_done()
	process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED

func reveal() -> void:
	if is_done():
		return
	GameSession.world.opened[StringName(uid + ":visto")] = true
	_set_shown(true)
	vfx(Color(0.9, 0.8, 0.4))

func _use(_player: Node) -> bool:
	if is_done():
		return false
	if key_flag != &"" and not GameSession.flag(key_flag, false):
		say("Está cerrado con llave.", &"mal")
		sound(&"ui_error")
		return false
	mark_done()
	enabled = false
	if trapped:
		TrapZone.burst(self, &"fuego", 2.2, 0.9)
	if is_inside_tree():
		# Espera a las manos; la tapa golpea y rebota.
		var open := create_tween()
		open.tween_interval(0.3)
		open.tween_property(_lid, ^"rotation:x", -2.15, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		open.tween_property(_lid, ^"rotation:x", -1.9, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_shine()
	vfx(Color(1.0, 0.8, 0.35))
	_spill()
	if uid == &"valle/cofre_ysra":
		QuestService.notify(&"tutorial_action", &"abrir_cofre")
	return true

## Color de la luz que sale según lo que guarda el nivel.
const GLOW := {"comun": Color("e8d9a8"), "raro": Color("4aa3ff"), "oculto": Color("c45bff"), "jefe": Color("ff9a1f")}

func _shine() -> void:
	var color: Color = GLOW.get(tier, GLOW["comun"])
	var power := 1.0 + 0.5 * GLOW.keys().find(tier)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 0.0
	light.omni_range = 2.5 + power
	light.position = Vector3(0, 0.7, 0)
	add_child(light)
	var beam := LootDrop.beam(color, 0.8 + 0.5 * power, 0.5)
	beam.position.y += 0.4
	beam.scale.y = 0.001
	add_child(beam)
	var t := create_tween()
	t.tween_interval(0.35)
	t.tween_property(light, ^"light_energy", power, 0.25)
	t.parallel().tween_property(beam, ^"scale:y", 1.0, 0.35)
	t.tween_interval(1.4)
	t.tween_property(light, ^"light_energy", 0.0, 0.8)
	t.parallel().tween_property(beam, ^"scale:x", 0.001, 0.8)
	t.tween_callback(light.queue_free)
	t.tween_callback(beam.queue_free)

## Determinista por cofre y personaje.
func contents() -> Dictionary:
	var rng := LootService.seeded(hash([uid, GameSession.character.name, GameSession.world.expedition.get(&"seed", 0)]))
	var table := Database.get_def(&"loot", StringName("cofre_" + tier)) as LootTable
	if table == null:
		table = LootTable.new()
	var items: Array[ItemInstance] = []
	if tier == "oculto" and level >= 4 and rng.randf() < 0.45:
		var regional := LootService.special_piece(GameSession.world.region, level, rng)
		if regional:
			items.append(regional)
	for i in int(TIERS[StringName(tier)]):
		var it := LootService.roll_item(table, level, rng, GameSession.character.pity,
			GameSession.stats.get_stat(&"hallazgo_magico"), &"", items, LootService.zone_table())
		if it:
			items.append(it)
	var res := {&"oro": roundi(rng.randi_range(table.gold_min, table.gold_max) * Formulas.price_level_mult(level))}
	for m: Dictionary in table.materials:
		if rng.randf() < float(m.get("chance", 1.0)):
			res[StringName(m.id)] = rng.randi_range(int(m.get("min", 1)), int(m.get("max", 1)))
	return {"items": items, "resources": res}

func _spill() -> void:
	World.spill(get_parent(), position + Vector3(0, 0.7, 0), contents())
