class_name EliteAffixes
extends RefCounted
## Afijos de élite: estadísticas, aura visible y comportamiento periódico.

const ALL: Array[StringName] = [&"veloz", &"blindado", &"vampirico", &"explosivo", &"glacial", &"tormentoso", &"espejado", &"regenerador", &"comandante",
	&"gemelo", &"carcelero", &"teletransportador", &"berserker", &"antimagia", &"invocador", &"acorazado", &"devorador"]
const COLORS := {
	&"gemelo": Color("77cccc"), &"carcelero": Color("b3834b"), &"teletransportador": Color("9f65e7"), &"berserker": Color("d54726"),
	&"antimagia": Color("6863cd"), &"invocador": Color("88ce42"), &"acorazado": Color("9fabbf"), &"devorador": Color("993867"),
	&"veloz": Color(1.0, 0.9, 0.3), &"blindado": Color(0.65, 0.68, 0.75), &"vampirico": Color(0.8, 0.05, 0.1),
	&"explosivo": Color(1.0, 0.4, 0.05), &"glacial": Color(0.4, 0.85, 1.0), &"tormentoso": Color(0.55, 0.4, 1.0),
	&"espejado": Color(0.9, 0.95, 1.0), &"regenerador": Color(0.3, 1.0, 0.35), &"comandante": Color(1.0, 0.75, 0.2),
}
const NAMES := {
	&"gemelo": "Gemelo", &"carcelero": "Carcelero", &"teletransportador": "Teletransportador", &"berserker": "Berserker",
	&"antimagia": "Antimagia", &"invocador": "Invocador", &"acorazado": "Acorazado", &"devorador": "Devorador",
	&"veloz": "Veloz", &"blindado": "Blindado", &"vampirico": "Vampírico", &"explosivo": "Explosivo", &"glacial": "Glacial",
	&"tormentoso": "Tormentoso", &"espejado": "Espejado", &"regenerador": "Regenerador", &"comandante": "Comandante",
}

static func roll(rng: RandomNumberGenerator, count: int) -> Array[StringName]:
	var pool := ALL.duplicate()
	var out: Array[StringName] = []
	for i in clampi(count, 0, 2):
		out.append(pool.pop_at(rng.randi() % pool.size()))
	return out

static func apply(e: Enemy, list: Array[StringName]) -> void:
	if list.is_empty():
		return
	e.affixes = list
	e.elite = true
	var names: PackedStringArray = []
	for i in list.size():
		var id := list[i]
		names.append(NAMES[id])
		var ring := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.75 + i * 0.22
		t.outer_radius = t.inner_radius + 0.07
		t.material = EnemyFx.glow_material(COLORS[id], 3.0, 0.8)
		ring.mesh = t
		ring.position.y = 0.08 + i * 0.03
		ring.name = "aura_" + String(id)
		e.add_child(ring)
		if id == &"veloz":
			e.speed_factor *= 1.4
			e.cooldown_factor *= 0.7
		elif id == &"comandante":
			e.add_to_group(&"comandantes")
	var light := OmniLight3D.new()
	light.light_color = COLORS[list[0]]
	light.omni_range = 4.0
	light.position.y = 1.0
	e.add_child(light)
	var label := Label3D.new()
	label.text = "◆ " + " · ".join(names)
	label.modulate = COLORS[list[0]]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.005
	label.position.y = float(e.get_meta(&"height", 1.8)) + 0.45
	e.add_child(label)
	e.tint = COLORS[list[0]].darkened(0.25)

static func tick(e: Enemy, delta: float) -> void:
	if e.affixes.is_empty():
		return
	var fighting := e.target != null
	var t: float = e.get_meta(&"affix_t", 0.0) + delta
	if fighting and e.affixes.has(&"gemelo") and not e.has_meta(&"doble"):
		e.set_meta(&"doble", true)
		e.summon({"unit": e.def.id, "count": 1, "weak": true})
	if fighting and e.affixes.has(&"antimagia") and e.global_position.distance_squared_to(e.target.world_position()) < 36.0:
		e.target.procs[&"antimagia"] = e.target.clock + 0.4
	if fighting and t >= 6.0:
		if e.affixes.has(&"teletransportador"):
			e.blink(3.0)
		if e.affixes.has(&"invocador"):
			e.summon({"unit": &"esbirro_oseo", "count": 1, "max": 2})
		if e.affixes.has(&"carcelero") and e.global_position.distance_to(e.target.world_position()) < 9.0:
			e.target.procs[&"prision"] = e.target.clock + 1.1
			EnemyFx.burst(e, e.target.world_position(), COLORS[&"carcelero"], 15, 1.5)
		t = 0.0
		var dmg := Formulas.enemy_damage(e.def.base_damage, e.level)
		if e.affixes.has(&"tormentoso"):
			Hazard.spawn(e, e.combatant, EnemyFx.ground_point(e.get_world_3d(), e.target.world_position()),
				{"radius": 2.0, "delay": 1.1, "element": &"electricidad", "damage": dmg})
		if e.affixes.has(&"glacial"):
			Hazard.spawn(e, e.combatant, e.global_position, {"radius": 3.5, "delay": 1.0, "element": &"hielo",
				"damage": dmg * 0.7, "statuses": [{"id": &"helado", "seconds": 3.0, "potency": 45.0}]})
	e.set_meta(&"affix_t", t)
	# El fuego corta la regeneración.
	if e.affixes.has(&"regenerador") and not e.combatant.has_status(&"quemado") and e.combatant.health < e.combatant.max_health():
		e.combatant.health = minf(e.combatant.max_health(), e.combatant.health + e.combatant.max_health() * 0.02 * delta)
		e.combatant.health_changed.emit(e.combatant.health, e.combatant.max_health())
