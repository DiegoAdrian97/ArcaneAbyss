class_name ClassTrial
extends Node3D
## Motor de las pruebas de clase. Vive en el claro al oeste de la casa de Ysra: pone al instructor, corre la tabla de
## trials.gd y devuelve todo lo prestado. Las condiciones salen de las señales de EventBus.

const Trials := preload("res://src/world/tutorial/trials.gd")
const LOAN := &"prueba_prestamo" ## flag guardado: lo que había en las manos antes de prestar un arma
const SILENCE := &"prestado" ## CombatController.loan inválido: las teclas de habilidad son de la prueba
const INSTRUCTOR_AT := Vector3(7, 0, -5)
const HOUSE_AT := Vector3(20, 0, -10) ## la casa de Ysra vista desde el claro
const HOUSE_OUT := 4.6
const OMIT_KEY := KEY_BACKSPACE
const OMIT_HOLD := 1.2
const SNEAK_START := Vector3(9, 0, -4) ## fuera de la vista de los guardias
const SIGHT := 8.0
const SIGHT_HALF := 45.0
const FOE_DAMAGE := 0.3

var lesson := "" ## "" sin prueba; la clase o la rama
var steps: Array = []
var index := 0
var progress := 0
var foes: Array[Enemy] = []
var villagers: Array[SummonAlly] = []
var instructor: Npc
var _dummy: TrainingDummy
var _seen := {}
var _wave := 0
var _time := 0.0
var _last_kill := -100.0
var _counter_until := 0.0
var _chain := 0
var _chain_until := 0.0
var _window := 0.0
var _weak := &"fuego"
var _cones: Array[MeshInstance3D] = []
var _extras: Array[Node3D] = [] ## pergamino, brasero
var _goal := Vector3.INF
var _tick := 0.0
var _omit := 0.0
var _held := -1 ## tecla de técnica apretada (0 = Q, 1 = E)
var _rama_told := false
var _only := false ## repaso de un solo paso: no toca el progreso ni el premio

static var _cone_mesh: ArrayMesh

class Gate:
	extends Node
	var rule: Callable
	var foe: Enemy
	func filter_hit(hit: HitInfo) -> bool:
		return rule.call(foe, hit) and foe.filter_hit(hit)

## Marco que late sobre la técnica y la casilla Q dentro del Grimorio, con la orden arriba.
class Highlight:
	extends Control
	var trial: ClassTrial
	var targets: Array[Control] = []
	var _wait := 0.0

	func _init() -> void:
		top_level = true
		mouse_filter = MOUSE_FILTER_IGNORE
		process_mode = Node.PROCESS_MODE_ALWAYS

	## La Q vacía: la técnica y sus casillas. Ya puesta, nada.
	static func names(id: StringName, key: StringName, has_q: bool) -> PackedStringArray:
		if has_q or not id in [&"grimorio", &"equipar"]:
			return PackedStringArray()
		return PackedStringArray(["h_" + String(key).replace(".", "_"), "barra_q", "slot_q"])

	func _process(delta: float) -> void:
		_wait -= delta
		if _wait <= 0.0: # el Grimorio se rearma al tocarlo
			_wait = 0.15
			targets.clear()
			var has_q: bool = GameSession.character.loadout.get(&"q", &"") != &""
			for n: String in names(trial.step_id(), SpellFactory.Kit.key(ClassTrial.role(), 0), has_q):
				var c := get_parent().find_child(n, true, false) as Control
				if c:
					targets.append(c)
		queue_redraw()

	func _draw() -> void:
		var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
		for c in targets:
			if is_instance_valid(c) and c.is_visible_in_tree():
				draw_rect(c.get_global_rect().grow(4.0 + beat * 5.0), Color(UiGlyphs.QUEST_GOLD, 0.6 + 0.4 * beat), false, 4.0)
		var done: bool = GameSession.character.loadout.get(&"q", &"") != &""
		var line := "Listo. Cerrá el Grimorio y usala." if done else "Elegí «%s» y ponela en la casilla %s" % [
			SpellFactory.Kit.title(ClassTrial.role(), 0), UiKit.key_label(&"habilidad_q")]
		var at := Vector2(0, 44)
		var w := get_viewport_rect().size.x
		draw_string_outline(UiKit.bold(), at, line, HORIZONTAL_ALIGNMENT_CENTER, w, UiKit.fs(28), 8, UiKit.OBSIDIAN)
		draw_string(UiKit.bold(), at, line, HORIZONTAL_ALIGNMENT_CENTER, w, UiKit.fs(28), UiGlyphs.QUEST_GOLD)

class Scroll:
	extends Interactable
	var trial: ClassTrial
	func _setup() -> void:
		prompt = "Tomar el pergamino"
		use_size = Vector3(0.8, 1.0, 0.8)
		add_child(Props.box(Vector3(0.45, 0.8, 0.45), Color(0.28, 0.2, 0.13), Vector3(0, 0.4, 0)))
		var roll := LootLook.kit("rollo")
		roll.position.y = 0.82
		add_child(roll)
		add_child(Props.light(Color(1.0, 0.85, 0.6), 1.2, 4.0, Vector3(0, 1.3, 0)))
	func _use(_player: Node) -> bool:
		trial._event(["take"])
		return true

static func role() -> String:
	return GameSession.character.hero_class

static func branch_pending() -> String:
	var path := SpellFactory.Kit.path_for(GameSession.character)
	return path if path != "" and not GameSession.flag(StringName("diploma_" + path), false) else ""

## Para el "!" sobre el instructor.
static func pending() -> bool:
	if not Trials.TRIALS.has(role()) or QuestService.state(&"m1_despertar") == &"activa":
		return false
	return branch_pending() != "" or not (GameSession.flag(&"prueba_hecha", false) or GameSession.flag(&"prueba_omitida", false))

## Devuelve las armas prestadas. También al cargar una partida guardada en medio de una prueba.
static func restore_loan() -> void:
	var was: Dictionary = GameSession.flag(LOAN, {})
	if was.is_empty():
		return
	for key: Variant in was:
		var slot := StringName(key)
		if was[key] is Dictionary and not (was[key] as Dictionary).is_empty():
			GameSession.character.equipment[slot] = ItemInstance.from_dict(was[key])
		else:
			GameSession.character.equipment.erase(slot)
	GameSession.world.flags.erase(LOAN)
	for key: Variant in was:
		EventBus.equipment_changed.emit(StringName(key))

func _ready() -> void:
	add_to_group(&"class_trial")
	restore_loan()
	GameSession.set_flag(&"prueba_activa", false)
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.actor_died.connect(_on_died)
	EventBus.spell_cast.connect(_on_cast)
	EventBus.combat_event.connect(_on_combat_event)
	EventBus.player_died.connect(_on_player_died)
	EventBus.quest_completed.connect(_on_quest_completed)
	UiManager.screen_opened.connect(_on_screen)
	UiManager.screen_closed.connect(_on_screen_closed)
	EventBus.loadout_changed.connect(_check_q)
	QuestService.trial_requested.connect(command)
	_spawn_instructor.call_deferred()

func _exit_tree() -> void:
	if lesson != "":
		_clear()
		lesson = ""
		QuestService.guide = ""

func _spawn_instructor() -> void:
	if not is_inside_tree() or is_instance_valid(instructor) or not Trials.TRIALS.has(role()):
		return
	instructor = Npc.new()
	instructor.npc_id = Trials.TRIALS[role()].npc
	instructor.position = INSTRUCTOR_AT
	add_child(instructor)
	if instructor.anim and not instructor.anim.has_animation_library(&"combate"):
		instructor.anim.add_animation_library(&"combate", load("res://assets/models/chars/guardia_orden_anims.res"))
	_dummy = TrainingDummy.new()
	_dummy.uid = &"valle/muneco_prueba"
	_dummy.position = INSTRUCTOR_AT + Vector3(-2.6, 0, 1.2)
	add_child(_dummy)

# --- Órdenes ---

## Desde el diálogo del instructor: empezar, omitir, rama.
func command(what: StringName) -> void:
	match what:
		&"empezar": start(role())
		&"rama": start(SpellFactory.Kit.path_for(GameSession.character)) # se puede repetir
		&"omitir": skip()

## Lo que están pidiendo los primeros pasos (&"" fuera de la prueba o en los pasos propios).
func step_id() -> StringName:
	return step().get("id", &"")

func start(id: String) -> void:
	var trial: Dictionary = Trials.TRIALS.get(role(), {})
	if trial.is_empty() or id == "":
		return
	if lesson != "":
		_clear()
	_only = false
	lesson = id
	steps = trial.steps if id == role() else Trials.branch(role(), id)
	GameSession.set_flag(&"prueba_activa", true)
	var resume := int(GameSession.flag(&"prueba_paso", 0)) if id == role() and not GameSession.flag(&"prueba_hecha", false) else 0
	_enter(clampi(resume, 0, steps.size() - 1))

## Repasar un paso de la prueba: presta lo que ese paso necesita y lo devuelve al cumplirlo.
func repetir(i: int) -> void:
	var trial: Dictionary = Trials.TRIALS.get(role(), {})
	if trial.is_empty() or i < 0 or i >= (trial.steps as Array).size():
		return
	if lesson != "":
		_clear()
	_only = true
	lesson = role()
	steps = trial.steps
	GameSession.set_flag(&"prueba_activa", true)
	_enter(i)

## Vale también sin haber empezado: quien omite queda con el tutorial hecho.
func skip() -> void:
	if lesson == "" and QuestService.tutorial_done():
		return
	var main := not _only and (lesson == "" or lesson == role())
	if main:
		GameSession.set_flag(&"prueba_omitida", true)
		GameSession.set_flag(&"prueba_paso", 0)
	_say("Cuando quieras, volvés. Acá no se anota nada en contra.")
	_end()
	if main:
		QuestService.finish_tutorial()

func _finish() -> void:
	if lesson == role():
		var trial: Dictionary = Trials.TRIALS[role()]
		GameSession.set_flag(&"prueba_hecha", true)
		GameSession.set_flag(&"prueba_paso", 0)
		_say(trial.end)
		_end()
		if not GameSession.flag(&"prueba_premio", false):
			GameSession.set_flag(&"prueba_premio", true)
			var item := LootService.make_item(trial.prize)
			if item:
				if not InventoryService.loot(item):
					GameSession.character.stash.append(item)
				EventBus.toast.emit("Recompensa · " + item.display_name(), &"bien")
		QuestService.finish_tutorial()
	else:
		var flag := StringName("diploma_" + lesson)
		var path := lesson
		_say("Esa es tu rama. Cuidala.")
		_end()
		if not GameSession.flag(flag, false):
			GameSession.set_flag(flag, true)
			GameSession.add_resource(&"oro", 100, true)
			EventBus.toast.emit(path + " · Lección superada · 100 de oro", &"bien")

func _end() -> void:
	_clear()
	lesson = ""
	steps = []
	_only = false
	QuestService.guide = ""
	GameSession.set_flag(&"prueba_activa", false)
	if is_instance_valid(instructor):
		instructor.update_marker()

# --- Pasos ---

func step() -> Dictionary:
	return steps[index] if lesson != "" and index < steps.size() else {}

func _enter(i: int) -> void:
	_clear()
	index = i
	progress = 0
	_seen = {}
	_wave = 0
	_time = 0.0
	_chain = 0
	_window = 0.0
	_last_kill = -100.0
	if lesson == role() and not _only:
		GameSession.set_flag(&"prueba_paso", i)
	var s := step()
	var p := _player()
	if p:
		var c := p.combatant
		c.health = c.max_health() * float(s.get("hurt", 1.0))
		c.mana = c.max_mana() * float(s.get("mana", 1.0))
		c.stamina = c.max_stamina()
		c.health_changed.emit(c.health, c.max_health())
		c.resources_changed.emit()
		if p.discipline:
			p.discipline.end_form()
			p.discipline.ready_at = 0.0
		if not p.dodged.is_connected(_on_dash):
			p.dodged.connect(_on_dash)
	_lend()
	for n in int(s.get("villagers", 0)):
		_add_villager(n, s.get("wounded", false))
	if s.get("brazier", false):
		_add_brazier()
	_spawn_wave()
	if s.has("goal") and p and p.is_inside_tree():
		var from := _ground(global_position + SNEAK_START)
		p.place(Transform3D(Basis(Vector3.UP, atan2(SNEAK_START.x, SNEAK_START.z)), from))
	_say(s.say)
	_demo(s.get("demo", []))
	_show()

func _event(kinds: Array, key: int = 0) -> void:
	var s := step()
	if s.is_empty():
		return
	var cond: Variant = s.cond
	var wanted: Array = cond if cond is Array else [cond]
	for kind: String in wanted:
		if not kinds.has(kind):
			continue
		match String(s.get("distinct", "")):
			"target": _seen[key] = true
			"cond": _seen[kind] = true
		progress = _seen.size() if s.has("distinct") else progress + 1
		if progress >= int(s.n):
			_next()
		else:
			_show()
		return

func _next() -> void:
	if _only:
		AudioService.play(&"runa_nueva")
		_say("Bien hecho. Cuando quieras, otra.")
		_end()
		return
	if index + 1 >= steps.size():
		_finish()
		return
	AudioService.play(&"runa_nueva")
	_enter(index + 1)

func _retry(why: String) -> void:
	if lesson == "":
		return
	_enter(index)
	_say(why)

func _show() -> void:
	var s := step()
	if s.is_empty():
		return
	var head := "%s · %d/%d" % [Trials.TRIALS[role()].title if lesson == role() else lesson, index + 1, steps.size()]
	var goal := String(s.text) + (" (%d/%d)" % [progress, int(s.n)] if int(s.n) > 1 else "")
	var text := head + "\n" + goal + "\n" + String(s.hint)
	if s.has("limit"):
		text += "\nQuedan %d s" % ceili(maxf(0.0, float(s.limit) - _time))
	QuestService.guide = text + "\nMantené Retroceso para omitir"

func _say(line: String) -> void:
	var def := Database.get_def(&"npc", Trials.TRIALS.get(role(), {}).get("npc", &"")) as NpcDefinition
	EventBus.subtitle.emit(def.display_name if def else "Instructor", line, 6.0)

## El instructor muestra la técnica contra su muñeco.
func _demo(demo: Array) -> void:
	if demo.is_empty() or not is_instance_valid(instructor) or not is_instance_valid(_dummy):
		return
	var to := _dummy.global_position - instructor.global_position
	instructor.demo(StringName("combate/" + demo[0]), atan2(-to.x, -to.z), 1.6)
	if demo[0] in ["dodge", "block"]:
		return
	get_tree().create_timer(0.55, false).timeout.connect(func() -> void:
		if is_instance_valid(_dummy) and is_instance_valid(instructor):
			var color := EnemyFx.color(StringName(demo[1]))
			if String(demo[0]).begins_with("cast"):
				EnemyAttacks.beam_visual(self, instructor.global_position + Vector3.UP * 1.4, _dummy.global_position + Vector3.UP, StringName(demo[1]), 0.05)
			EnemyFx.burst(self, _dummy.global_position + Vector3.UP, color, 18, 1.4)
			var hit := HitInfo.make(null, 12.0 if demo[0] != "cast_big" else 40.0, StringName(demo[1]))
			hit.position = _dummy.global_position + Vector3.UP
			_dummy._combatant.receive(hit))

# --- Enemigos y compañía de práctica ---

func _ground(at: Vector3) -> Vector3:
	if not is_inside_tree():
		return at
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 6.0, at + Vector3.DOWN * 8.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return hit.position if hit else at

func _spawn_wave() -> void:
	var s := step()
	var list: Array = s.waves[_wave] if s.has("waves") else s.get("foes", [])
	var total := 0
	for g: Array in list:
		total += int(g[1])
	var i := 0
	for g: Array in list:
		for n in int(g[1]):
			var angle := TAU * i / maxi(1, total) + 0.6
			var at := _ground(global_position + Vector3(cos(angle), 0, sin(angle)) * (4.5 if total > 1 else 3.0) + Vector3.UP * 0.1)
			_add_foe(StringName(g[0]), at, s)
			i += 1
	if s.get("goal", "") == "detras" and not foes.is_empty():
		_goal = foes[0].global_position - foes[0].facing() * 1.8
		_add_marker(_goal)
	elif s.get("goal", "") == "pergamino":
		var scroll := Scroll.new()
		scroll.uid = &"valle/pergamino_prueba"
		scroll.trial = self
		add_child(scroll)
		scroll.global_position = _ground(global_position + Vector3(0, 0.1, 0))
		_extras.append(scroll)

func _add_foe(id: StringName, at: Vector3, s: Dictionary) -> void:
	var level := GameSession.character.level
	var e := EnemyFactory.spawn(id, level, at, {"parent": self})
	if e == null:
		return
	e.set_meta(&"elite_spawn", true) # muere sin botín, experiencia ni avance de misiones
	e.raider = true
	e.damage_mult = FOE_DAMAGE
	var c := e.combatant
	c.set_meta(&"practica", true)
	var boss: bool = s.has("gate") and s.gate != "control" and (s.gate == "capitan" or id == &"hechicero")
	c.stats.set_base(&"vida_max", Formulas.enemy_hp(40.0, level) * float(s.get("hp", 1.0)) * (3.0 if boss and s.gate == "elemental" else 1.0))
	c.refill()
	e.state_changed.connect(_on_foe_state.bind(e))
	if s.has("gate") and (s.gate == "control" or boss):
		var gate := Gate.new()
		gate.foe = e
		gate.rule = _gate_captain if s.gate == "capitan" else (_gate_elemental if s.gate == "elemental" else _gate_control)
		e.add_child(gate)
		c.owner_actor = gate
		if boss:
			var tag := Props.label("", Color.WHITE, Vector3(0, 2.5, 0))
			tag.name = "Aviso"
			e.add_child(tag)
			if s.gate == "elemental":
				_set_weak(e, &"fuego")
	if s.get("frozen", false):
		e.set_physics_process(false) # guardia quieto: lo mueve y lo hace ver la prueba
		e.rotation.y = atan2(-(global_position.x - at.x), -(global_position.z - at.z)) + PI
		e.play(&"idle")
		var cone := MeshInstance3D.new()
		cone.mesh = _cone()
		cone.position.y = 0.08
		cone.set_meta(&"yaw", e.rotation.y)
		e.add_child(cone)
		_cones.append(cone)
	foes.append(e)

static func _cone() -> ArrayMesh:
	if _cone_mesh:
		return _cone_mesh
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := deg_to_rad(SIGHT_HALF)
	for i in 12:
		for a: float in [lerpf(-half, half, i / 12.0), lerpf(-half, half, (i + 1) / 12.0)]:
			tool.add_vertex(Vector3(sin(a), 0, -cos(a)) * SIGHT)
		tool.add_vertex(Vector3.ZERO)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color(1.0, 0.25, 0.15, 0.28)
	_cone_mesh = tool.commit()
	_cone_mesh.surface_set_material(0, mat)
	return _cone_mesh

func _add_marker(at: Vector3) -> void:
	var ring := Node3D.new()
	ring.add_child(Props.box(Vector3(0.6, 0.05, 0.6), Color(0.3, 1.0, 0.5), Vector3(0, 0.05, 0), 2.0))
	add_child(ring)
	ring.global_position = at
	_extras.append(ring)

func _add_brazier() -> void:
	var b := Props.model("brasero", Vector3(0.8, 1.0, 0.8), Color(0.4, 0.38, 0.36))
	b.add_child(Props.light(Color(1.0, 0.55, 0.2), 3.0, 8.0, Vector3(0, 1.3, 0)))
	b.set_meta(&"brasero", true)
	add_child(b)
	b.global_position = _ground(global_position + Vector3(0, 0.1, 0))
	_extras.append(b)

func _add_villager(n: int, wounded: bool) -> void:
	var p := _player()
	if not p:
		return
	var at := _ground(global_position + Vector3(n * 1.6 - 1.6, 0.1, 1.5))
	var v := SummonAlly.decoy(p.combatant, at, 100000.0)
	if v.look:
		v.look.hide()
	var model := (load("res://assets/models/chars/%s.tscn" % ("aldeana" if n % 2 else "aldeano")) as PackedScene).instantiate() as Node3D
	v.add_child(model)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if players:
		(players[0] as AnimationPlayer).play(&"afraid")
	var c := v.combatant
	c.stats.set_base(&"vida_max", p.combatant.max_health() * 1.5)
	c.refill()
	if wounded:
		c.health = c.max_health() * 0.4
	villagers.append(v)

func _clear() -> void:
	_held = -1
	var p := _player()
	if p:
		if p.combat.loan == SILENCE:
			p.combat.loan = &""
		if p.caster:
			p.caster.cancel_hold()
			p.caster.stop_channel()
	restore_loan()
	for e: Variant in foes:
		if is_instance_valid(e):
			(e as Enemy)._cancel_attack()
			(e as Node).remove_from_group(&"enemies")
			(e as Node).queue_free()
	foes.clear()
	_cones.clear()
	for v: Variant in villagers:
		if is_instance_valid(v):
			(v as SummonAlly).expire()
	villagers.clear()
	for x in _extras:
		if is_instance_valid(x):
			x.queue_free()
	_extras.clear()
	_goal = Vector3.INF

# --- Préstamos ---

func _lend() -> void:
	var p := _player()
	var s := step()
	if s.is_empty() or UiManager.is_open(): # se presta al cerrar la pantalla
		return
	if p:
		p.combat.loan = SILENCE if s.has("tech") else &""
	var trial: Dictionary = Trials.TRIALS[role()]
	var lend: Dictionary = (trial.get("arms", {}) as Dictionary).duplicate()
	lend.merge(s.get("lend", {}), true)
	var gear := GameSession.character.equipment
	if not lend.has(&"arma_principal") and not gear.has(&"arma_principal") and LootService.PREFERRED.has(role()):
		lend[&"arma_principal"] = LootService.PREFERRED[role()]
	var was := {}
	var given := {}
	for slot: StringName in lend:
		var want: StringName = lend[slot]
		var have: ItemInstance = gear.get(slot)
		# Lo que ya es de la misma familia sirve: no se cambia una buena daga por una prestada.
		if (want == &"" and have == null) or (have and want != &"" and have.definition().category == (Database.get_def(&"item", want) as ItemDefinition).category):
			continue
		was[String(slot)] = have.to_dict() if have else {}
		given[slot] = want
	if was.is_empty():
		return
	GameSession.set_flag(LOAN, was)
	for slot: StringName in given:
		if given[slot] == &"":
			gear.erase(slot)
		else:
			gear[slot] = LootService.make_item(given[slot])
		EventBus.equipment_changed.emit(slot)

## Con una pantalla abierta (pausa, inventario) se devuelve: así nunca se guarda algo prestado.
func _on_screen(id: StringName) -> void:
	if lesson == "":
		return
	_held = -1
	var p := _player()
	if p and p.caster:
		p.caster.cancel_hold()
		p.caster.stop_channel()
	restore_loan()
	if id == &"grimorio":
		_event(["grimorio"])
		var screen: Node = UiManager.get(&"_screen")
		if screen and step_id() in [&"grimorio", &"equipar", &"usar"]:
			var mark := Highlight.new()
			mark.trial = self
			screen.add_child(mark)

## El paso de la Q (y el de abrir el Grimorio) ya están hechos si la casilla tiene algo.
func _check_q() -> void:
	if lesson != "" and GameSession.character.loadout.get(&"q", &"") != &"" and step_id() == &"equipar":
		_event(["equip_q"])

func _on_screen_closed(_id: StringName) -> void:
	if lesson != "" and not UiManager.is_open():
		_lend()

# --- Técnicas prestadas ---

## Lanza la técnica del paso aunque el nivel no alcance: se sube solo durante la llamada y se restituye.
func _with_level(idx: int, what: Callable) -> void:
	var ch := GameSession.character
	var was := ch.level
	ch.level = maxi(was, SpellFactory.Kit.LEVELS[idx])
	what.call()
	ch.level = was

func _spec(idx: int) -> SpellSpec:
	var parts := String(SpellFactory.Kit.key(role(), idx)).split(".")
	var p := _player()
	var made: Array[SpellSpec] = [] # la función anónima no puede asignar una variable local: la agrega a la lista
	_with_level(idx, func() -> void: made.append(SpellFactory.build(parts[0], parts[1], parts[2], p.combatant)))
	var spec := made[0]
	spec.cooldown = minf(spec.cooldown, 1.0)
	spec.cost = minf(spec.cost, p.combatant.max_mana() * 0.2)
	return spec

func _physics_process(delta: float) -> void:
	var s := step()
	var p := _player()
	if s.is_empty() or not s.has("tech") or not p or not p.caster or UiManager.is_open() or p.dead:
		return
	var from := p.eye_position()
	var dir := p.aim_dir()
	var actions: Array[StringName] = [&"habilidad_q", &"habilidad_e"]
	var techs: Array = s.tech
	if _held < 0:
		for i in techs.size():
			if Input.is_action_just_pressed(actions[i]):
				_press(i, int(techs[i]), from, dir)
				break
		return
	var idx := int(techs[_held])
	var holding := Input.is_action_pressed(actions[_held])
	if is_instance_valid(p.caster.channel):
		p.caster.set_aim(from, dir)
		if not holding:
			p.caster.stop_channel()
			_held = -1
	elif p.caster.holding:
		p.caster.update_hold(from, dir, delta)
		if not holding:
			var strong := p.caster.overcharge_mult() >= 1.45
			var done := [false]
			_with_level(idx, func() -> void: done[0] = p.caster.release(from, dir))
			_held = -1
			if done[0] and strong:
				_event(["charged"])
	else:
		_held = -1

func _press(i: int, idx: int, from: Vector3, dir: Vector3) -> void:
	var p := _player()
	var spec := _spec(idx)
	# La prueba no espera el enfriamiento de lo que el alumno ya usó: si no, Q no responde sin aviso.
	p.caster.cooldowns[spec.key] = 0.0
	var held := spec.form != &"escudo" and spec.dash == Vector2.ZERO
	var channel := spec.form == &"rayo" and spec.modifier == &"persistencia"
	_with_level(idx, func() -> void:
		if held and not channel:
			if p.caster.begin_hold(spec) == &"":
				_held = i
		elif p.caster.cast(spec, from, dir):
			_held = i if channel else -1)

# --- Señales ---

func _on_damaged(target: Combatant, hit: HitInfo, r: HitResult) -> void:
	var p := _player()
	if lesson == "" or not p:
		return
	var me := p.combatant
	if target == me:
		if r.blocked or r.parried:
			_counter_until = me.clock + 2.5
			_event(["block"])
		if r.dodged:
			_event(["dodge", "decoy"] if me.procs.has(&"velo_ninja") else ["dodge"])
		if r.absorbed > 0.0:
			_event(["shielded"])
		if r.final > 0.0 and not hit.tags.has(&"dot"):
			_event(["endure"])
		if me.health < me.max_health() * 0.2 and not r.killed:
			_retry.call_deferred("Arriba. Otra vez, sin apuro.")
		return
	if hit.source != me or r.final <= 0.0 or hit.tags.has(&"dot"):
		return
	var foe := target.body() as Enemy
	if foe == null or not foes.has(foe):
		return
	var kinds := ["hit"]
	for tag: StringName in [&"arma", &"remate", &"dominio"]:
		if hit.tags.has(tag):
			kinds.append(String(tag))
	if hit.tags.has(&"arma") and me.clock < _counter_until:
		kinds.append("counter")
		_counter_until = 0.0
	if foe.get_meta(&"atacando", false):
		kinds.append("interrupt")
		foe.set_meta(&"atacando", false)
		if not foe.combatant.boss:
			foe._stagger()
	if target.clock < target.procs.get(&"vital", 0.0):
		kinds.append("vital")
	if step().get("frozen", false) and not _sees(foe, p):
		kinds.append("sombras")
	if hit.spell:
		if hit.spell.basic:
			kinds.append("basic")
		else:
			kinds.append("tech:" + hit.spell.technique)
			kinds.append("effect:" + hit.spell.effect)
			kinds.append("elem:" + String(hit.element))
	for id: StringName in target.statuses:
		kinds.append("status:" + String(id))
	_event(kinds, target.uid)

func _on_died(target: Combatant, _hit: HitInfo) -> void:
	if lesson == "":
		return
	for e in foes:
		if not is_instance_valid(e) or e.combatant != target:
			continue
		e.set_physics_process(true) # que caiga y se disuelva como cualquiera
		var s := step()
		var now := Time.get_ticks_msec() / 1000.0
		if s.has("within") and now - _last_kill > float(s.within):
			progress = 0
		_last_kill = now
		_event(["kill"], target.uid)
		return

func _on_cast(spec: SpellSpec, caster: Combatant) -> void:
	var p := _player()
	if lesson == "" or not p or caster != p.combatant or spec.basic or spec.role != role():
		return
	var idx := SpellFactory.Kit.index(spec.role, spec.key)
	var s := step()
	if s.has("seq"):
		var seq: Array = s.seq
		if caster.clock >= _chain_until:
			_chain = 0
		_chain = _chain + 1 if idx == seq[_chain] else (1 if idx == seq[0] else 0)
		_chain_until = caster.clock + 15.0
		if _chain >= seq.size():
			_event(["chain"])
		else:
			s["tech"] = [seq[_chain]] # Q pasa a la que sigue
		return
	_event(["cast", "move:%d" % idx])

func _on_combat_event(ev: Dictionary) -> void:
	if lesson == "" or ev.type != "heal":
		return
	var p := _player()
	if p and ev.dst == p.combatant.uid:
		_event(["selfheal"])
	for v in villagers:
		if is_instance_valid(v) and ev.dst == v.combatant.uid:
			if step().get("wounded", false): # sigue herido: hay que volver a curarlo
				v.combatant.health = v.combatant.max_health() * 0.4
			_event(["heal"])

func _on_dash() -> void:
	_event(["dash"])

func _on_foe_state(state: StringName, foe: Enemy) -> void:
	if state == &"ataque":
		foe.set_meta(&"atacando", true)
	elif state != &"aturdido":
		foe.set_meta(&"atacando", false)
	if state == &"recuperacion" and step().get("gate", "") == "capitan" and EnemyAttacks.is_strong(foe.attack):
		_window = foe.combatant.clock + 3.0

func _on_player_died() -> void:
	_retry.call_deferred("Nadie cuenta esa. Cuando vuelvas, la repetimos.")

func _on_quest_completed(id: StringName) -> void:
	if id == &"m1_despertar" and pending() and is_instance_valid(instructor):
		instructor.update_marker()
		EventBus.toast.emit("%s te espera en el claro, al oeste de la casa de Ysra." % instructor.def.display_name, &"bien")

# --- Ventanas de daño ---

func _gate_captain(foe: Enemy, hit: HitInfo) -> bool:
	if foe.combatant.clock >= _window:
		hit.amount *= 0.08
	return true

func _gate_elemental(_foe: Enemy, hit: HitInfo) -> bool:
	return hit.element == _weak

func _gate_control(foe: Enemy, hit: HitInfo) -> bool:
	if not (hit.tags.has(&"entorno") or hit.tags.has(&"dominio") or foe.controlled() or foe.state == &"aturdido" or foe.combatant.has_status(&"aturdido")):
		hit.amount *= 0.15
	return true

func _set_weak(foe: Enemy, element: StringName) -> void:
	_weak = element
	var tag := foe.get_node_or_null(^"Aviso") as Label3D
	if tag:
		tag.text = "Débil al " + String(element)
		tag.modulate = EnemyFx.color(element)

# --- Reloj lento ---

func _player() -> Player:
	var p := GameSession.player as Player
	return p if is_instance_valid(p) else null

func _sees(foe: Enemy, p: Player) -> bool:
	if p.combatant.clock < p.combatant.procs.get(&"velo_ninja", 0.0):
		return false
	var to := p.global_position - foe.global_position
	to.y = 0.0
	if to.length() > SIGHT or rad_to_deg(foe.facing().angle_to(to.normalized())) > SIGHT_HALF:
		return false
	return to.length() < 0.5 or EnemyFx.clear_line(get_world_3d(), foe.global_position + Vector3.UP * 1.4, p.combatant.aim_point())

func _process(delta: float) -> void:
	if lesson != "":
		var down := Input.is_physical_key_pressed(OMIT_KEY) and not UiManager.is_open()
		_omit = _omit + delta if down else 0.0
		if _omit >= OMIT_HOLD:
			_omit = 0.0
			skip()
	_tick += delta
	if _tick >= 0.2:
		tick(_tick)
		_tick = 0.0

## `cond` es un texto o una lista: comparar directo revienta con las listas.
static func _is(s: Dictionary, kind: String) -> bool:
	return s.cond is String and s.cond == kind

## Lo que no avisa ninguna señal: salir de la casa, la forma puesta, los conos y el reloj.
func tick(delta: float) -> void:
	var p := _player()
	if not p:
		return
	_check_q() # casilla ya cargada (repaso o partida vieja)
	var m1 := QuestService.current_step(&"m1_despertar")
	if m1 and m1.id == &"salir" and p.global_position.distance_to(global_position) < 60.0:
		var out := p.global_position - (global_position + HOUSE_AT)
		if Vector2(out.x, out.z).length() > HOUSE_OUT:
			QuestService.notify(&"reach", m1.target)
	if not is_instance_valid(instructor):
		_spawn_instructor()
	var rama := branch_pending()
	if rama != "" and not _rama_told and lesson == "" and is_instance_valid(instructor):
		_rama_told = true
		instructor.update_marker()
		EventBus.toast.emit("%s tiene una lección para tu rama." % instructor.def.display_name, &"info")
	GameSession.world.flags[&"rama_lista"] = SpellFactory.Kit.path_for(GameSession.character) != ""
	if lesson == "" or UiManager.is_open():
		return
	if GameSession.world.flags.has(LOAN):
		SaveService.set(&"_timer", 0.0) # sin autoguardado periódico con un arma prestada en la mano
	var s := step()
	_time += delta
	if s.has("limit"):
		if _time >= float(s.limit):
			_retry("Llegó la guardia. Otra vez, más rápido.")
			return
		_show()
	if _is(s, "form") and p.discipline and p.discipline.form == "Oso":
		_event(["form"])
		return
	if s.get("frozen", false):
		for i in _cones.size():
			var cone := _cones[i]
			if not is_instance_valid(cone):
				continue
			var foe := cone.get_parent() as Enemy
			if foe.is_dead():
				cone.hide()
				continue
			if s.get("goal", "") == "pergamino":
				foe.rotation.y = float(cone.get_meta(&"yaw")) + sin(_time * 0.6 + i * 2.1) * 1.1
			if s.get("goal", "") != "" and _sees(foe, p):
				_retry("¡Te vio! Volvé a empezar, por las sombras.")
				return
		if _is(s, "sneak") and p.global_position.distance_to(_goal) < 1.2:
			_event(["sneak"])
			return
	for v in villagers:
		if not is_instance_valid(v) or v.combatant.dead:
			_retry("Cayó un aldeano. De nuevo: ellos primero.")
			return
	if s.get("gate", "") == "elemental":
		for e in foes:
			if is_instance_valid(e) and e.has_node(^"Aviso"):
				_set_weak(e, &"fuego" if int(_time / 8.0) % 2 == 0 else &"hielo")
	elif s.get("gate", "") == "capitan":
		for e in foes:
			if is_instance_valid(e) and e.has_node(^"Aviso"):
				(e.get_node(^"Aviso") as Label3D).text = "¡AHORA!" if e.combatant.clock < _window else "Acorazado"
	var live := false
	for e in foes:
		if not is_instance_valid(e) or e.is_dead():
			continue
		live = true
		if not s.get("frozen", false):
			var prey := p.combatant
			if not villagers.is_empty() and s.has("waves"):
				prey = villagers[hash(e.name) % villagers.size()].combatant
			if e.target == null:
				e.engage(prey)
		for x in _extras:
			if is_instance_valid(x) and x.has_meta(&"brasero") and e.global_position.distance_to(x.global_position) < 1.8:
				var burn := HitInfo.make(p.combatant, e.combatant.max_health() * 0.06, &"fuego", [&"entorno", &"reflejo"])
				burn.can_crit = false
				e.combatant.receive(burn)
	if _is(s, "selfheal") and p.combatant.health > p.combatant.max_health() * 0.9:
		p.combatant.health = p.combatant.max_health() * float(s.hurt)
		p.combatant.health_changed.emit(p.combatant.health, p.combatant.max_health())
	if live or s.has("goal") or (not s.has("foes") and not s.has("waves")):
		return
	if s.has("waves") and _wave + 1 < s.waves.size():
		_wave += 1
		_spawn_wave()
	elif progress < int(s.n):
		# Se murieron todos antes de cumplir: vienen otros, sin perder lo hecho.
		foes.clear()
		_cones.clear()
		_wave = 0
		_spawn_wave()
