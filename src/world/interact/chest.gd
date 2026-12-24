class_name Chest
extends Interactable
## Cofre por niveles; puede estar cerrado, con trampa u oculto.

const TIERS := {&"comun": [1, Color(0.35, 0.22, 0.12)], &"raro": [1, Color(0.2, 0.28, 0.45)],
	&"oculto": [2, Color(0.25, 0.2, 0.3)], &"jefe": [3, Color(0.5, 0.35, 0.1)]}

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
	var color: Color = TIERS[StringName(tier)][1]
	add_child(Props.solid(Vector3(0.9, 0.55, 0.6)))
	add_child(Props.model("cofre_" + tier, Vector3(0.9, 0.4, 0.6), color))
	_lid = Node3D.new()
	_lid.position = Vector3(0, 0.4, -0.3)
	_lid.add_child(Props.box(Vector3(0.94, 0.16, 0.64), color.lightened(0.12), Vector3(0, 0.08, 0.3)))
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
		create_tween().tween_property(_lid, ^"rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK)
	vfx(Color(1.0, 0.8, 0.35))
	_spill()
	QuestService.notify(&"tutorial_action", &"abrir_cofre")
	return true

## Determinista por cofre y personaje.
func contents() -> Dictionary:
	var rng := LootService.seeded(hash([uid, GameSession.character.name, GameSession.world.expedition.get(&"seed", 0)]))
	var table := Database.get_def(&"loot", StringName("cofre_" + tier)) as LootTable
	if table == null:
		table = LootTable.new()
	var items: Array[ItemInstance] = []
	for i in int(TIERS[StringName(tier)][0]):
		var it := LootService.roll_item(table, level, rng, GameSession.character.pity,
			GameSession.stats.get_stat(&"hallazgo_magico"))
		if it:
			items.append(it)
	var res := {&"oro": roundi(rng.randi_range(table.gold_min, table.gold_max) * Formulas.price_level_mult(level))}
	for m: Dictionary in table.materials:
		if rng.randf() < float(m.get("chance", 1.0)):
			res[StringName(m.id)] = rng.randi_range(int(m.get("min", 1)), int(m.get("max", 1)))
	return {"items": items, "resources": res}

func _spill() -> void:
	World.spill(get_parent(), position + Vector3(0, 0.7, 0), contents())
