extends Node
## Renders any UI screen with fake but realistic data:
## tools/gd shot res://tests/escenas/ui_demo.tscn out.png 8 1280x720 pantalla=inventario texto=1.0 variante=x

var pantalla := "hud"
var texto := 1.0
var variante := ""

func _ready() -> void:
	SettingsService.path = "user://ui_demo_settings.cfg"
	SettingsService.load_settings()
	SettingsService.set_value(&"accessibility", &"text_size", texto)
	SaveService.autosave_enabled = false
	SaveService.dir = "user://ui_demo_saves"
	_character()
	process_mode = PROCESS_MODE_ALWAYS
	match pantalla:
		"hud":
			_world()
			UiManager.show_hud()
			_hud_events.call_deferred()
		"menu":
			_saves()
			var m := _screen("menu")
			m.set("panel", variante)
			add_child(m)
		"muerte":
			_world()
			_add("muerte", {"lost": {&"oro": 140, &"esencia": 3}})
		"pausa":
			_world()
			_add("pausa", {})
		"carga":
			_add("carga", {"progress": 0.62, "region": &"cripta"})
		_:
			var d := {}
			if variante != "":
				d["tab"] = variante
			_add(pantalla, d)

func _screen(id: String) -> Control:
	return (load("res://scenes/ui/%s.tscn" % id) as PackedScene).instantiate()

func _add(id: String, d: Dictionary) -> void:
	var s := _screen(id)
	s.call(&"setup", d)
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(s)

func _item(base: StringName, level: int, rarity: StringName, leg: StringName = &"") -> ItemInstance:
	var rng := LootService.seeded(hash(String(base) + rarity + str(level) + str(GameSession.character.inventory.size())))
	return LootService.make_item(base, level, rarity, rng, leg)

func _character() -> void:
	GameSession.new_game(1, "Malena", &"normal")
	var c := GameSession.character
	c.level = 23
	c.xp = 3100
	c.attr_points = 6
	c.talent_points = 2
	c.attr = {&"vitalidad": 14, &"intelecto": 21, &"destreza": 6, &"voluntad": 12, &"fortaleza": 9}
	c.resources = {&"oro": 1284, &"madera": 37, &"mineral": 52, &"esencia": 18, &"fragmento_runa": 4, &"fragmento_hielo": 2, &"hierba": 9}
	c.unsecured = {&"oro": 210}
	c.stats_log = {&"tiempo": 15840, &"muertes": 4, &"enemigos": 388}
	c.equipment = {&"arma_principal": _item(&"baston_aprendiz", 20, &"raro"), &"cabeza": _item(&"capucha_viajero", 14, &"magico"),
		&"torso": _item(&"tunica_gastada", 18, &"magico"), &"anillo_1": _item(&"anillo_cobre", 22, &"legendario", &"anillo_invierno")}
	var list := [[&"espada_hierro", 23, &"raro"], [&"baston_aprendiz", 25, &"raro"], [&"escudo_madera", 9, &"comun"], [&"anillo_cobre", 23, &"mitico", &"corazon_abismo"],
		[&"capucha_viajero", 23, &"raro"], [&"tunica_gastada", 4, &"comun"], [&"espada_hierro", 12, &"magico"], [&"anillo_cobre", 19, &"magico"],
		[&"escudo_madera", 21, &"magico"], [&"tunica_gastada", 23, &"raro"], [&"espada_hierro", 3, &"comun"], [&"capucha_viajero", 40, &"comun"]]
	for e: Array in list:
		c.inventory.append(_item(e[0], e[1], e[2], e[3] if e.size() > 3 else &""))
	var potion := _item(&"pocion_vida", 1, &"comun")
	potion.count = 7
	c.inventory.append(potion)
	c.inventory[1].favorite = true
	c.inventory[5].junk = true
	c.inventory[10].junk = true
	c.inventory[6].upgrade = 2
	c.inventory[2].durability = 0
	c.runes = [&"fuego", &"hielo", &"electricidad", &"arcano", &"proyectil", &"rayo", &"area", &"escudo", &"explosion", &"encadenamiento", &"absorcion"]
	c.loadout = {&"q": &"fuego.proyectil.explosion", &"e": &"hielo.area.encadenamiento", &"rapido_1": &"electricidad.rayo.encadenamiento",
		&"rapido_2": &"arcano.escudo.absorcion", &"rapido_3": &"oscuridad.area.persistencia", &"rapido_4": &"gravedad.area.explosion"}
	GameSession.rebuild_stats()
	_quests()

func _quests() -> void:
	for q: Array in [[&"demo_cripta", "La Cripta de la Fractura", "Llegá al fondo de la cripta, al norte del Cruce.", 1, &"cripta"],
			[&"demo_luces", "Luces en el bosque", "Seguí las luces hasta donde terminan.", 3, &""]]:
		var def := QuestDefinition.new()
		def.id = q[0]
		def.display_name = q[1]
		var step := QuestStep.new()
		step.id = &"paso"
		step.text = q[2]
		step.type = &"reach"
		step.count = q[3]
		step.marker = q[4]
		def.steps = [step]
		Database.register(def)
		GameSession.character.quests[def.id] = {&"state": &"activa", &"step": 0, &"progress": 1 if step.count > 1 else 0}

func _saves() -> void:
	for slot: int in [1, 2]:
		GameSession.slot = slot
		SaveService.save(slot)

## Grey-box scene so the HUD is judged over something like gameplay.
func _world() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("39434b")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("6a6a72")
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("ffcf9a")
	sun.rotation_degrees = Vector3(-35, 40, 0)
	add_child(sun)
	_box(Vector3(0, -0.5, -20), Vector3(60, 1, 60), Color("3f3a30"))
	for i in 7:
		_box(Vector3(-14 + i * 4.6, 2.5, -24 - (i % 3) * 3), Vector3(1.4, 5 + i % 3, 1.4), Color("55534f"))
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.7, 0)
	cam.rotation_degrees = Vector3(-3, 0, 0)
	add_child(cam)
	var player := CharacterBody3D.new()
	var pc := Combatant.new()
	pc.name = "Combatant"
	pc.faction = Combatant.Faction.PLAYER
	pc.stats = GameSession.stats
	pc.level = 23
	player.add_child(pc)
	add_child(player)
	player.position = Vector3(0, -50, 0)
	GameSession.player = player
	for e: Array in [[Vector3(-1.6, 0, -7), 22, []], [Vector3(2.8, 0, -9), 24, [&"veloz", &"glacial"]]]:
		var body := FakeEnemy.new()
		body.affixes.assign(e[2])
		body.def = Database.get_def(&"enemy", &"acechador")
		body.add_to_group(&"enemies")
		var cb := Combatant.new()
		cb.name = "Combatant"
		var st := StatBlock.new()
		st.set_base(&"vida_max", 400.0)
		cb.stats = st
		cb.level = e[1]
		body.add_child(cb)
		add_child(body)
		body.position = e[0]
		var mesh := MeshInstance3D.new()
		mesh.mesh = CapsuleMesh.new()
		mesh.position.y = 1.0
		body.add_child(mesh)
	for p: Array in [[Vector3(4, 0, -90), &"cripta", "Cripta de la Fractura"], [Vector3(-40, 0, -70), &"atalaya", "Atalaya Rota"]]:
		var n := Node3D.new()
		n.set_meta(&"poi_id", p[1])
		n.set_meta(&"label", p[2])
		n.add_to_group(&"poi")
		add_child(n)
		n.position = p[0]

func _box(at: Vector3, s: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = s
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	b.material = mat
	m.mesh = b
	m.position = at
	add_child(m)

class FakeEnemy extends Node3D:
	signal state_changed(state: StringName)
	var def: EnemyDefinition
	var attack: Dictionary = {}
	var affixes: Array[StringName] = []

func _hud_events() -> void:
	var hud: Control = UiManager.get_child(0)
	var pc := GameSession.player_combatant()
	pc.health = pc.max_health() * (0.22 if variante == "baja" else 0.68)
	pc.mana = pc.max_mana() * 0.42
	pc.stamina = pc.max_stamina() * 0.8
	var foes := get_tree().get_nodes_in_group(&"enemies")
	var foe := foes[1].get_node(^"Combatant") as Combatant
	var other := foes[0].get_node(^"Combatant") as Combatant
	foe.health = 260.0
	other.health = 110.0
	for pair: Array in [[foe, 84.0, true, &"fuego"], [other, 31.0, false, &"hielo"]]:
		var hit := HitInfo.make(pc, pair[1], pair[3])
		var r := HitResult.new()
		r.final = pair[1]
		r.crit = pair[2]
		EventBus.actor_damaged.emit(pair[0], hit, r)
	var back := HitInfo.make(other, 12.0)
	var br := HitResult.new()
	br.final = 12.0
	EventBus.actor_damaged.emit(pc, back, br)
	pc.statuses[&"quemado"] = {"time": 3.0, "potency": 4.0, "acc": 0.0}
	pc.statuses[&"fortalecido"] = {"time": 12.0, "potency": 0.0, "acc": 0.0}
	pc.set_physics_process(false)
	var target := Node.new()
	target.set_script(_interactable())
	add_child(target)
	EventBus.interaction_focus.emit(target)
	if variante == "jefe":
		var boss: Node = foes[0]
		(boss as FakeEnemy).def = (boss as FakeEnemy).def.duplicate()
		(boss as FakeEnemy).def.display_name = "Custodio de Ceniza"
		(boss as FakeEnemy).def.phases = [0.65, 0.3]
		EventBus.boss_started.emit(boss)
	if variante == "nivel":
		EventBus.interaction_focus.emit(null)
		EventBus.level_up.emit(20)
		EventBus.milestone_unlocked.emit(&"muro")
		EventBus.tutorial_hint.emit(&"esquivar")
	else:
		EventBus.toast.emit("Santuario activado", &"bien")
		EventBus.toast.emit("Inventario lleno", &"mal")
		EventBus.item_looted.emit(GameSession.character.inventory[3])
		EventBus.resource_changed.emit(&"oro", 1284, 36)
		EventBus.resource_changed.emit(&"esencia", 18, 2)
		EventBus.subtitle.emit("Exploradora Nara", "No pises las raíces que brillan. No es una sugerencia.", 9.0)
		hud.call(&"caption", "Ataque fuerte", Vector3(-20, 0, 4))
		hud.call(&"no_mana")
		hud.set("_mark", {"kind": "crit", "t": 60.0})

func _interactable() -> GDScript:
	var s := GDScript.new()
	s.source_code = "extends Node\nvar prompt := \"Abrir el cofre antiguo\"\nvar enabled := true\n"
	s.reload()
	return s
