class_name MindEffect
extends VfxNode
## Lo que un control mental le hace a un enemigo: miedo, confusión, alucinación o levitación. Hijo del
## enemigo; maneja hacia dónde va mientras dura el control, se ve de un vistazo y se va solo.

const FEAR := &"miedo"
const CONFUSION := &"confusion"
const HALLUCINATION := &"alucinacion"
const LEVITATE := &"levitar"
const SECONDS := {FEAR: 3.0, CONFUSION: 3.5, HALLUCINATION: 3.0, LEVITATE: 1.5}
const COLORS := {FEAR: Color("8fdcff"), CONFUSION: Color("ffb13b"), HALLUCINATION: Color("c45cff")}
## Qué hace cada técnica de ilusión; las que no figuran son alucinaciones.
const BY_SPELL := {"Falso enemigo": HALLUCINATION, "Mirada perdida": CONFUSION, "Espejo de miedo": FEAR, "Eco de pánico": FEAR,
	"Pesadilla colectiva": FEAR, "Duda": CONFUSION, "Delirio": CONFUSION, "Reflejo imposible": HALLUCINATION}
const TEXT := {FEAR: "El enemigo huye aterrado.", CONFUSION: "El enemigo tambalea y ataca a los suyos.",
	HALLUCINATION: "El enemigo ataca a dobles que no existen."}
const MAX_DOUBLES := 6
const FALL_DAMAGE := 0.08

static var _symbols := {}
static var _ghost_mat: StandardMaterial3D
static var _doubles := 0

var kind: StringName
var enemy: Enemy
var caster: Combatant
var _ghosts: Array[Node3D] = []
var _symbol: MeshInstance3D
var _base := Transform3D.IDENTITY
var _posed := false
var _swing := 0.0
var _foe: Combatant
var _scan := 0.0
var _fell := false
var _ended := false

static func kind_of(spell_name: String) -> StringName:
	return BY_SPELL.get(spell_name, HALLUCINATION)

## Controla a `target` y le pone lo visible. null si es inmune (jefe, muerto o recién controlado).
static func apply(target: Enemy, what: StringName, source: Combatant) -> MindEffect:
	if not is_instance_valid(target) or target.combatant.boss or target.is_dead() or target.combatant.clock < target._mind_ready:
		return null
	target.mind_control(what == LEVITATE)
	target._mind_until = target.combatant.clock + float(SECONDS[what])
	target._mind_ready = target._mind_until + 4.0
	var old := target.get_node_or_null(^"control_mental") as MindEffect
	if old:
		old._end()
		old.name = "control_viejo"
	var e := MindEffect.new()
	e.name = "control_mental"
	e.kind = what
	e.enemy = target
	e.caster = source
	e.mine = true
	target.add_child(e)
	e._start()
	return e

func _start() -> void:
	var h := float(enemy.get_meta(&"height", 1.8))
	if enemy.model:
		_base = enemy.model.transform
		_posed = true
	if kind == LEVITATE:
		VfxParticles.add(self, &"orbit_rocks", &"gravedad", 1.2, 0.8, 0.8, false, Vector3(0, h * 0.5, 0))
		VfxParticles.add(self, &"puff", &"gravedad", 0.5, 0.5, 0.5, true, Vector3(0, 0.1, 0))
		VfxElements.seed_rng(31)
		var rocks := Node3D.new()
		rocks.position.y = h * 0.4
		add_child(rocks)
		for i in 5:
			var a := TAU * i / 5.0
			VfxElements.rock(rocks, &"gravedad", VfxElements.rf(0.06, 0.13), Vector3(cos(a) * 0.75, VfxElements.rf(-0.3, 0.6), sin(a) * 0.75))
		VfxElements.spin(self, rocks, Vector3.UP, 2.6)
		return
	_symbol = MeshInstance3D.new()
	_symbol.name = "simbolo"
	_symbol.mesh = symbol(kind)
	_symbol.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_symbol.position.y = h + (0.25 if kind == FEAR else 0.4)
	_symbol.set_meta(&"own_fade", true)
	add_child(_symbol)
	match kind:
		FEAR:
			VfxParticles.add(self, &"mist", &"hielo", 0.8, 0.45, 0.8, false, Vector3(0, 0.3, 0))
			VfxParticles.add(self, &"glints", &"hielo", 1.0, 0.5, 0.6, false, Vector3(0, h * 0.5, 0))
		CONFUSION:
			VfxParticles.add(self, &"motes", &"fuego", 1.0, 0.45, 0.9, false, Vector3(0, h * 0.8, 0))
		HALLUCINATION:
			VfxParticles.add(self, &"dark_smoke", &"oscuridad", 0.6, 0.35, 0.5, false, Vector3(0, h * 0.8, 0))
			_spawn_doubles()

## Tres dobles espectrales y deformados alrededor; el primero es al que le tira.
func _spawn_doubles() -> void:
	if not _ghost_mat:
		_ghost_mat = StandardMaterial3D.new()
		_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ghost_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_ghost_mat.albedo_color = Color(0.45, 0.16, 0.7, 0.4)
	for i in mini(3, MAX_DOUBLES - _doubles):
		var g: Node3D
		if enemy.model:
			g = enemy.model.duplicate(0) as Node3D
			for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
				m.material_override = _ghost_mat
				m.material_overlay = null
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			g = VfxLib.part(self, &"ico", _ghost_mat, &"", Vector3(0.3, 0.9, 0.3))
			remove_child(g)
		g.top_level = true
		add_child(g)
		var a := enemy.rotation.y + PI * 0.5 + TAU * i / 3.0
		g.global_position = enemy.global_position + Vector3(sin(a), 0.0, cos(a)) * (2.2 + 0.5 * i)
		g.set_meta(&"scale", g.scale)
		var anim := g.find_children("*", "AnimationPlayer", true, false)
		if not anim.is_empty():
			var idle: StringName = enemy.def.anim_map.get(&"idle", &"idle")
			if (anim[0] as AnimationPlayer).has_animation(idle):
				(anim[0] as AnimationPlayer).play(idle)
		_ghosts.append(g)
		_doubles += 1
	if not _ghosts.is_empty():
		enemy._phantom = _ghosts[0].global_position

func _physics_process(delta: float) -> void:
	step(delta)

func step(delta: float) -> void:
	if _ended:
		return
	if not is_instance_valid(enemy) or enemy.is_dead():
		_end()
		return
	var holding := enemy.combatant.clock < enemy._mind_until
	if kind == LEVITATE:
		_levitate(holding, delta)
		return
	if not holding:
		_end()
		return
	_swing -= delta
	var here := enemy.global_position
	match kind:
		FEAR:
			var from := caster.world_position() if is_instance_valid(caster) else here - enemy.facing()
			var away := (here - from).slide(Vector3.UP).normalized()
			enemy._phantom = here + (away if away != Vector3.ZERO else enemy.facing()) * 4.0
			enemy.play(&"run", 1.4)
			_pose(Vector3(0.28 + 0.05 * sin(age * 30.0), 0, 0), Vector3(1.0, 0.8, 1.0))
		CONFUSION:
			_scan -= delta
			if _scan <= 0.0 or not is_instance_valid(_foe) or _foe.dead:
				_scan = 0.5
				_foe = null
				for other in MagicUtil.allies(enemy.combatant.faction, here, 8.0):
					if other != enemy.combatant:
						_foe = other
						break
			var stumble := Vector3(sin(age * 4.0), 0, cos(age * 2.7))
			enemy._phantom = here + stumble
			if is_instance_valid(_foe):
				var gap := _foe.world_position() - here
				if gap.length() > 1.7:
					enemy._phantom = _foe.world_position() + stumble * 0.6
					enemy.play(&"walk")
				else:
					enemy._phantom = here
					_strike(_foe)
			# Gira sobre sí mismo de a ratos y se ladea buscando el equilibrio.
			var turn := TAU * smoothstep(0.0, 0.6, fmod(age, 1.6))
			_pose(Vector3(0, turn, 0.2 * sin(age * 6.0)), Vector3.ONE)
		HALLUCINATION:
			for i in _ghosts.size():
				var g := _ghosts[i]
				var s: Vector3 = g.get_meta(&"scale")
				g.scale = s * Vector3(1.0 + 0.18 * sin(age * 7.0 + i * 2.0), 1.0 + 0.14 * sin(age * 5.0 + i), 1.0 - 0.12 * sin(age * 9.0 + i))
				g.look_at(Vector3(here.x, g.global_position.y, here.z), Vector3.UP, true)
			if not _ghosts.is_empty():
				var goal := _ghosts[0].global_position
				if here.distance_to(goal) > 1.3:
					enemy._phantom = goal
					enemy.play(&"walk")
				else:
					enemy._phantom = here
					enemy.look_at(Vector3(goal.x, here.y, goal.z), Vector3.UP)
					_strike(null)
	if _symbol:
		_symbol.scale = Vector3.ONE * (1.0 + 0.15 * sin(age * 8.0))

## Ataque al aire (null) o contra un compañero.
func _strike(victim: Combatant) -> void:
	if _swing > 0.0 or enemy.def.attacks.is_empty():
		return
	_swing = 1.1
	var a: Dictionary = enemy.def.attacks[0]
	enemy.play(StringName(a.get("anim", "attack_a")))
	if victim:
		var h := HitInfo.make(caster if is_instance_valid(caster) else null, enemy.attack_damage(a) * 0.7, &"fisico", [&"reflejo", &"confusion"])
		h.can_crit = false
		h.dodgeable = false
		h.direction = (victim.world_position() - enemy.global_position).slide(Vector3.UP).normalized()
		victim.receive(h)
		SpellVfx.spark(victim.aim_point(), &"fisico")

## Levanta, da vueltas y, al soltarlo, cae y se golpea.
func _levitate(holding: bool, delta: float) -> void:
	var h := float(enemy.get_meta(&"height", 1.8))
	if holding:
		_pose_around(Basis.from_euler(Vector3(sin(age * 3.0) * 0.5, age * 4.0, cos(age * 2.3) * 0.4)), h * 0.5)
		return
	_fell = true
	_pose_around(Basis.IDENTITY, 0.0)
	_scan += delta
	if (_scan > 0.15 and enemy.is_on_floor()) or _scan > 2.5:
		var hit := HitInfo.make(caster if is_instance_valid(caster) else null, enemy.combatant.max_health() * FALL_DAMAGE, &"fisico", [&"reflejo", &"caida"])
		hit.can_crit = false
		hit.blockable = false
		hit.dodgeable = false
		hit.stagger = 40.0
		var at := enemy.global_position
		enemy.combatant.receive(hit)
		SpellVfx.gear_burst(&"gravedad", at, 1.4)
		MagicUtil.sfx("impacto_piedra", at)
		_end()

func _pose(euler: Vector3, scaled: Vector3) -> void:
	if _posed and enemy.model:
		enemy.model.transform = Transform3D(Basis.from_euler(euler) * _base.basis.scaled(scaled), _base.origin)

func _pose_around(turn: Basis, mid: float) -> void:
	if _posed and enemy.model:
		var c := Vector3(0, mid, 0)
		enemy.model.transform = Transform3D(turn * _base.basis, c + turn * (_base.origin - c))

func _end() -> void:
	if _ended:
		return
	_ended = true
	if is_instance_valid(enemy) and _posed and is_instance_valid(enemy.model):
		enemy.model.transform = _base
	_doubles -= _ghosts.size()
	for g in _ghosts:
		if is_instance_valid(g):
			g.queue_free()
	_ghosts.clear()
	queue_free()

func _exit_tree() -> void:
	_end()

func _process(delta: float) -> void:
	age += delta

## Símbolo plano de cada estado: rayas heladas hacia abajo, espiral o un ojo.
static func symbol(what: StringName) -> ArrayMesh:
	if _symbols.has(what):
		return _symbols[what]
	var lines: Array[PackedVector2Array] = []
	match what:
		FEAR:
			for x: float in [-0.16, 0.0, 0.16]:
				lines.append(PackedVector2Array([Vector2(x, 0.22), Vector2(x + 0.05, 0.08), Vector2(x - 0.03, -0.02), Vector2(x + 0.01, -0.16 - absf(x) * 0.3)]))
		CONFUSION:
			var spiral := PackedVector2Array()
			for i in 40:
				var a := i * 0.42
				spiral.append(Vector2(cos(a), sin(a)) * (0.02 + i * 0.0058))
			lines.append(spiral)
		_:
			for side: float in [1.0, -1.0]:
				var lid := PackedVector2Array()
				for i in 13:
					var t := i / 6.0 - 1.0
					lid.append(Vector2(t * 0.26, (1.0 - t * t) * 0.14 * side))
				lines.append(lid)
			var iris := PackedVector2Array()
			for i in 13:
				iris.append(Vector2(cos(TAU * i / 12.0), sin(TAU * i / 12.0)) * 0.065)
			lines.append(iris)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line in lines:
		for i in line.size() - 1:
			var n := (line[i + 1] - line[i]).orthogonal().normalized() * 0.022
			for p: Vector2 in [line[i] + n, line[i + 1] + n, line[i] - n, line[i] - n, line[i + 1] + n, line[i + 1] - n]:
				st.add_vertex(Vector3(p.x, p.y, 0.0))
	var mesh := st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = (COLORS[what] as Color) * 1.8
	mesh.surface_set_material(0, mat)
	_symbols[what] = mesh
	return mesh
