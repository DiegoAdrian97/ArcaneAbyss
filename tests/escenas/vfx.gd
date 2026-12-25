extends Node3D
## VFX harness. tools/gd shot res://tests/escenas/vfx.tscn out.png 4 960x540 vista=proy tier=3 t=0.5
## vista: proy rayo rayos rayos_inst rayo_mods rayo_1p cadenas area muro escudo impacto explosion tiers meteoro dragon forma tormenta mundo estados hechizo

@export var vista := "proy"
@export var elemento := "fuego"
@export var forma := "proyectil"
@export var mod := "ninguno"
@export var tier := 3
@export var t := 0.5
@export var fuerza := 1.0

const ELEMENTS: Array[StringName] = [&"fuego", &"hielo", &"electricidad", &"oscuridad", &"arcano", &"gravedad"]
const STEP := 1.0 / 30.0

var _cam := Camera3D.new()
## [{node, velocity}]
var _movers: Array[Dictionary] = []
var _ready_done := false


func _ready() -> void:
	VfxLib.manual = true
	SpellVfx.root_override = self
	_room()
	add_child(_cam)
	_cam.fov = 60.0
	_look(Vector3(0, 2.6, 5.5), Vector3(0, 1.1, -3.0))
	_cam.make_current()
	_run.call_deferred()


func _look(from: Vector3, to: Vector3) -> void:
	_cam.look_at_from_position(from, to)


func _room() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.008, 0.008, 0.012)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.34, 0.38, 0.48)
	e.ambient_light_energy = 0.45
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.glow_enabled = true
	e.glow_hdr_threshold = 1.0
	e.glow_intensity = 0.7
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 0.25
	sun.light_color = Color(0.6, 0.65, 0.8)
	add_child(sun)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var mats: Array[StandardMaterial3D] = []
	for i in 4:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("5b5a58").darkened(0.25 + i * 0.07)
		m.roughness = 0.9
		mats.append(m)
	for x in range(-9, 10, 2):
		for z in range(-17, 8, 2):
			_block(Vector3(x, -0.25, z), Vector3(1.94, 0.5, 1.94), mats[rng.randi() % 4])
	for y in 7:
		for x in range(-10, 11, 2):
			_block(Vector3(x + (y % 2), y * 0.8 + 0.4, -15), Vector3(1.94, 0.76, 0.6), mats[rng.randi() % 4])
	for x: float in [-7.5, 7.5]:
		for z: float in [-11.0, -5.0]:
			_block(Vector3(x, 2.5, z), Vector3(0.9, 5.0, 0.9), mats[1])
	var col := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	shape.position.y = -0.5
	col.add_child(shape)
	var wall := CollisionShape3D.new()
	var wall_box := BoxShape3D.new()
	wall_box.size = Vector3(22, 6, 0.6)
	wall.shape = wall_box
	wall.position = Vector3(0, 3, -15)
	col.add_child(wall)
	add_child(col)


func _block(pos: Vector3, size: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	add_child(mi)


func _dummy(pos: Vector3) -> Node3D:
	var body := Node3D.new()
	body.position = pos
	add_child(body)
	var mi := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = 0.35
	c.height = 1.8
	mi.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("6f6a63")
	mi.material_override = m
	mi.position.y = 0.9
	body.add_child(mi)
	return body


func _spec(element: StringName, form: StringName, modifier: StringName = &"ninguno", tier_ := -1) -> SpellSpec:
	var s := SpellSpec.new()
	s.element = element
	s.form = form
	s.modifier = modifier
	s.tier = tier if tier_ < 0 else tier_
	s.radius = 1.9 if form == &"area" else 1.7
	s.color = SpellVfx.color_of(element)
	return s


func _put(n: Node3D, pos: Vector3) -> Node3D:
	add_child(n)
	n.position = pos
	return n


func _grid(i: int, dx: float, dz: float) -> Vector3:
	return Vector3((i % 3 - 1) * dx, 0, -(i / 3) * dz)


func _run() -> void:
	match vista:
		"proy":
			for i in 6:
				var p := Vector3((i % 3 - 1) * 3.0 + 0.9, 2.5 - (i / 3) * 1.6, -1.0 - (i / 3) * 0.6)
				var n := SpellVfx.projectile(_spec(ELEMENTS[i], &"proyectil"))
				_put(n, p - Vector3(6.0 * t, 0, 0))
				n.rotation.y = -PI * 0.5 + 0.35
				n.position -= -n.basis.z * 6.0 * t - Vector3(6.0 * t, 0, 0)
				_movers.append({"node": n, "vel": -n.basis.z * 6.0})
			_look(Vector3(0, 2.0, 4.2), Vector3(0, 1.6, -1.0))
		"proy_atras":
			# Como lo ve quien lanza: fila de abajo a 3 m, fila de arriba a 8 m.
			for i in 6:
				for d: float in [3.0, 8.0]:
					var n := SpellVfx.projectile(_spec(ELEMENTS[i], &"proyectil", StringName(mod)))
					_put(n, Vector3((i - 2.5) * (0.95 if d < 5.0 else 2.1), 1.2 if d < 5.0 else 2.6, -d + 6.0 * t))
					_movers.append({"node": n, "vel": Vector3(0, 0, -6.0)})
			_look(Vector3(0, 1.6, 0), Vector3(0, 1.5, -5))
		"proy_mods":
			var mods: Array[StringName] = [&"ninguno", &"explosion", &"encadenamiento", &"persistencia", &"absorcion"]
			for i in 5:
				var n := SpellVfx.projectile(_spec(StringName(elemento), &"proyectil", mods[i]))
				_put(n, Vector3((i % 2) * 5.0 - 1.0 - 6.0 * t, 3.5 - (i / 2) * 1.5, -0.5))
				n.rotation.y = -PI * 0.5 + 0.3
				_movers.append({"node": n, "vel": -n.basis.z * 6.0})
			_look(Vector3(0, 2.4, 5.4), Vector3(0, 1.8, -1.0))
		"choque":
			# Contra la pared del fondo (impact con normal horizontal).
			for i in 6:
				SpellVfx.impact(_spec(ELEMENTS[i], &"proyectil"), Vector3((i % 3 - 1) * 4.0, 3.6 - (i / 3) * 2.2, -14.69), Vector3.BACK)
			_look(Vector3(0, 2.6, -6.0), Vector3(0, 2.4, -15.0))
		"rayo":
			for i in 6:
				var b := SpellVfx.beam(_spec(ELEMENTS[i], &"rayo"))
				add_child(b)
				var y := 3.4 - i * 0.6
				SpellVfx.beam_update(b, Vector3(-3.6, y, -0.5), Vector3(3.4, y, -2.0))
			_look(Vector3(0, 1.9, 4.6), Vector3(0, 1.8, -1.0))
		"area", "muro":
			for i in 6:
				var s := _spec(ELEMENTS[i], &"area", &"persistencia")
				var p := _grid(i, 4.6, 4.8) + Vector3(0, 0, -0.5)
				if vista == "area":
					_put(SpellVfx.area(s), p)
					_dummy(p)
				else:
					_put(SpellVfx.wall_segment(s, Vector3(3.8, 2.5, 0.9)), p)
			_look(Vector3(0, 6.2, 6.0), Vector3(0, 0.2, -3.2))
		"escudo":
			for i in 6:
				var p := _grid(i, 3.8, 4.5) + Vector3(0, 0, -0.5)
				_dummy(p)
				var s := SpellVfx.shield(_spec(ELEMENTS[i], &"escudo"))
				_put(s, p + Vector3(0, 1.0, 0))
				SpellVfx.shield_strength(s, 0.35 if i >= 3 else 1.0)
				SpellVfx.shield_hit(_spec(ELEMENTS[i], &"escudo"), p + Vector3(0.6, 1.5, 1.2))
			_look(Vector3(0, 4.0, 5.5), Vector3(0, 0.8, -2.5))
		"zonas", "escudos":
			for i in 6:
				var p := _grid(i, 4.6, 4.8) + Vector3(0, 0, -0.5)
				_dummy(p)
				var s := _spec(ELEMENTS[i], &"area" if vista == "zonas" else &"escudo", StringName(mod))
				if vista == "zonas":
					_put(SpellVfx.area(s), p)
				else:
					var sh := SpellVfx.shield(s)
					_put(sh, p + Vector3(0, 1.0, 0))
					SpellVfx.shield_strength(sh, fuerza)
					if t > 0.3:
						_advance(t - 0.12)
						SpellVfx.shield_hit(s, p + Vector3(0.6, 1.5, 1.2))
						t = 0.12
			_look(Vector3(0, 5.6, 6.6), Vector3(0, 0.9, -3.0))
		"zonamods", "escudomods":
			var mods: Array[StringName] = [&"ninguno", &"explosion", &"encadenamiento", &"persistencia", &"absorcion"]
			for i in 5:
				var p := Vector3((i % 3 - 1) * 4.4 + (2.2 if i > 2 else 0.0), 0, -(i / 3) * 4.6 - 0.5)
				_dummy(p)
				var s := _spec(StringName(elemento), &"area" if vista == "zonamods" else &"escudo", mods[i])
				if vista == "escudomods":
					_put(SpellVfx.shield(s), p + Vector3(0, 1.0, 0))
				elif mods[i] == &"explosion":
					SpellVfx.pulse(s, p, s.radius)
					SpellVfx.explosion(s, p, s.radius)
				else:
					_put(SpellVfx.area(s), p)
			_look(Vector3(0, 5.6, 6.6), Vector3(0, 0.6, -2.5))
		"roturas":
			for i in 6:
				var p := _grid(i, 4.4, 4.6) + Vector3(0, 0, -0.5)
				SpellVfx.shield_break(_spec(ELEMENTS[i], &"escudo"), p + Vector3(0, 1.2, 0))
			_look(Vector3(0, 5.0, 6.2), Vector3(0, 0.7, -2.8))
		"escudo1p":
			_look(Vector3(0, 1.6, 0), Vector3(0, 1.5, -5))
			_dummy(Vector3(1.0, 0, -5))
			var s := SpellVfx.shield(_spec(StringName(elemento), &"escudo", StringName(mod)))
			_put(s, Vector3(0, 1.0, 0))
			SpellVfx.shield_strength(s, fuerza)
			# Cruz de la mira, para ver que nada la tape.
			var dot := Label3D.new()
			dot.text = "+"
			dot.font_size = 64
			dot.pixel_size = 0.001
			dot.no_depth_test = true
			_put(dot, Vector3(0, 1.58, -1.0))
		"equipo": # lo que estalla por los conjuntos
			for i in 3:
				var p := Vector3((i - 1) * 6.5, 0, -2.5)
				_dummy(p)
				SpellVfx.gear_burst([&"veneno", &"sangre", &"zarza"][i], p + Vector3(0, 0.6, 0), [3.5, 1.4, 3.5][i])
			_look(Vector3(0, 3.4, 8.0), Vector3(0, 0.8, -2.5))
		"impacto", "explosion":
			for i in 6:
				var p := _grid(i, 4.4, 4.6) + Vector3(0, 0, -0.5)
				if vista == "impacto":
					SpellVfx.impact(_spec(ELEMENTS[i], &"proyectil"), p + Vector3(0, 0.6, 0), Vector3.UP)
				else:
					SpellVfx.explosion(_spec(ELEMENTS[i], &"proyectil", &"explosion"), p + Vector3(0, 0.7, 0), 1.8)
			_look(Vector3(0, 5.0, 6.2), Vector3(0, 0.4, -2.8))
		"tiers":
			var tiers := [0, 2, 4, 6]
			for i in 4:
				var x := (i - 1.5) * 3.3
				var s := _spec(StringName(elemento), StringName(forma), StringName(mod), tiers[i])
				if forma == "proyectil":
					var n := SpellVfx.projectile(s)
					_put(n, Vector3(x, 2.4, -1.0 - 4.0 * t))
					n.rotation.y = PI
					_movers.append({"node": n, "vel": -n.basis.z * 4.0})
					SpellVfx.impact(s, Vector3(x, 0.5, -3.0), Vector3.UP)
				elif forma == "area":
					s.radius = 1.5
					_put(SpellVfx.area(s), Vector3(x, 0, -3.0))
				elif forma == "rayo":
					var b := SpellVfx.beam(s)
					add_child(b)
					SpellVfx.beam_update(b, Vector3(x, 3.6, -4.0), Vector3(x, 0.3, -1.0))
				else:
					_put(SpellVfx.shield(s), Vector3(x, 1.2, -3.0))
			_look(Vector3(0, 3.0, 6.0), Vector3(0, 1.2, -2.0))
		"rayos", "rayos_inst", "rayo_mods":
			var mods: Array[StringName] = [&"ninguno", &"explosion", &"encadenamiento", &"persistencia", &"absorcion"]
			for i in (5 if vista == "rayo_mods" else 6):
				var s := _spec(StringName(elemento) if vista == "rayo_mods" else ELEMENTS[i], &"rayo", mods[i] if vista == "rayo_mods" else &"ninguno")
				var y := 4.7 - i * (1.05 if vista == "rayo_mods" else 0.9)
				var a := Vector3(-3.8, y, -1.0)
				var b := Vector3(3.3, y, -1.6)
				if vista == "rayos" or s.modifier == &"persistencia":
					var beam := SpellVfx.beam(s)
					add_child(beam)
					SpellVfx.beam_update(beam, a, b)
				else:
					SpellVfx.ray(s, a, b)
			_look(Vector3(0, 2.6, 5.2), Vector3(0, 2.4, -1.0))
		"rayo_1p":
			_look(Vector3(0, 1.6, 0), Vector3(0, 1.6, -5))
			_cam.fov = 75.0
			_dummy(Vector3(0, 0, -8.4))
			var beam := SpellVfx.beam(_spec(StringName(elemento), &"rayo", StringName(mod)))
			add_child(beam)
			SpellVfx.beam_update(beam, Vector3(-0.2, 1.45, -0.6), Vector3(0, 1.6, -8))
			var cross := Label.new()
			cross.text = "+"
			cross.position = get_viewport().get_visible_rect().size * 0.5 - Vector2(5, 12)
			add_child(cross)
		"cadenas":
			for i in 6:
				var p := Vector3((i % 2) * 4.6 - 4.0, 3.6 - (i / 2) * 1.5, -1.5)
				SpellVfx.chain_arc(_spec(ELEMENTS[i], &"rayo"), p, p + Vector3(3.2, 0.1, -0.6))
			_look(Vector3(0, 2.4, 4.6), Vector3(0, 2.2, -1.5))
		"varios":
			# chain, drain, pulse, muzzle, telegraphs
			var e := StringName(elemento)
			for k in 3:
				_dummy(Vector3(-4.0 + k * 2.0, 0, -3.0 - (k % 2) * 2.0))
			SpellVfx.chain_arc(_spec(e, &"rayo"), Vector3(-4, 1.1, -3), Vector3(-2, 1.1, -5))
			SpellVfx.chain_arc(_spec(e, &"rayo"), Vector3(-2, 1.1, -5), Vector3(0, 1.1, -3))
			SpellVfx.drain(_spec(e, &"rayo"), Vector3(0, 1.1, -3), Vector3(2.5, 1.5, 0))
			SpellVfx.pulse(_spec(e, &"area"), Vector3(4, 0, -5), 2.2)
			SpellVfx.telegraph(Vector3(-4, 0.05, 0), 1.4, t * 1.6, Color("ff5a2a"))
			SpellVfx.telegraph_cone(Vector3(0, 0.05, 1.0), Vector3(0, 0, -1), 2.6, 0.6, t * 1.6, Color("ffcf3a"))
			SpellVfx.telegraph_line(Vector3(3, 0.05, 1), Vector3(5, 0.05, -2), 1.2, t * 1.6, Color("e0335a"))
			var hand := Node3D.new()
			_put(hand, Vector3(1.6, 1.8, 1.5))
			SpellVfx.muzzle(_spec(e, &"proyectil"), hand)
			_look(Vector3(0, 4.6, 5.8), Vector3(0, 0.5, -2.0))
		"estados":
			var ids: Array[StringName] = [&"quemado", &"helado", &"electrizado", &"maldito", &"marcado", &"atraido", &"aturdido"]
			for i in ids.size():
				var d := _dummy(Vector3((i - 3) * 1.6, 0, -2.0))
				SpellVfx.status_loop(ids[i], d)
			var fr := _dummy(Vector3(-2.4, 0, 0.3))
			SpellVfx.freeze_shell(fr)
			for i in 2:
				var a := SpellVfx.anima(SpellVfx.color_of(ELEMENTS[3 + i]))
				_put(a, Vector3(0.2 + i * 1.6, 0.2, 0.3))
			_look(Vector3(0, 2.6, 4.6), Vector3(0, 1.0, -1.0))
		"muertes":
			for i in 6:
				SpellVfx.death(ELEMENTS[i], Vector3((i - 2.5) * 2.0, 0, -2.0))
			_look(Vector3(0, 2.8, 5.0), Vector3(0, 1.2, -2.0))
		"meteoro":
			SpellVfx.telegraph(Vector3(-2, 0.05, -4), 3.0, 1.0, SpellVfx.color_of(StringName(elemento)))
			var m := SpellVfx.meteor(_spec(StringName(elemento), &"area"))
			_put(m, Vector3(-3.1, 3.9, -4.7))
			SpellVfx.explosion(_spec(StringName(elemento), &"area", &"explosion", 5), Vector3(3.5, 0.5, -5), 3.6)
			_look(Vector3(0, 3.6, 7.0), Vector3(0, 2.0, -4.0))
		"dragon":
			var d := SpellVfx.dragon_body(StringName(elemento))
			_put(d, Vector3(0.3, 3.0, -4.0))
			d.rotation = Vector3(0.0, 0.9, 0.0)
			var b := SpellVfx.beam(_spec(StringName(elemento), &"rayo", &"ninguno", 5))
			add_child(b)
			var mouth := d.global_position - d.global_basis.z * 3.6 + Vector3(0, 0.6, 0)
			SpellVfx.beam_update(b, mouth, Vector3(-5.0, 0.2, -5.5))
			_dummy(Vector3(-5.0, 0, -5.5))
			_look(Vector3(0, 3.6, 5.5), Vector3(-0.5, 2.3, -4.0))
		"forma":
			_look(Vector3(0, 1.6, 0), Vector3(0, 1.45, -5))
			var me := Node3D.new()
			add_child(me)
			_dummy(Vector3(-0.8, 0, -6))
			SpellVfx.elemental_form(StringName(elemento), me)
		"forma3":
			for i in 6:
				var d := _dummy(Vector3((i % 3 - 1) * 4.2, 0, -(i / 3) * 4.0 - 0.5))
				SpellVfx.elemental_form(ELEMENTS[i], d)
			_look(Vector3(0, 4.0, 5.5), Vector3(0, 1.0, -2.5))
		"tormenta":
			var s := SpellVfx.storm(StringName(elemento), 14.0)
			_put(s, Vector3(0, 0, -5))
			for p: Vector3 in [Vector3(-5, 0, -7), Vector3(3.5, 0, -10), Vector3(1.5, 0, -2)]:
				SpellVfx.storm_strike(StringName(elemento), p)
			_look(Vector3(0, 2.0, 7.0), Vector3(0, 4.5, -5.0))
		"definitiva":
			SpellVfx.ultimate_cast(StringName(elemento), Vector3(0, 0, -5))
			_dummy(Vector3(0, 0, -5))
			_look(Vector3(0, 3.5, 6.0), Vector3(0, 2.5, -5.0))
		"mundo":
			var names := ["comun", "magico", "raro", "legendario", "mitico"]
			for i in 5:
				_put(SpellVfx.rarity_beam(names[i]), Vector3(-5.5 + i * 1.5, 0, -2.0 - i * 0.2))
			SpellVfx.level_up(Vector3(3.0, 0, -2.0))
			SpellVfx.shrine_activate(Vector3(5.0, 0, -8.0), &"hielo")
			var q := MeshInstance3D.new()
			var quad := QuadMesh.new()
			quad.size = Vector2(3.0, 4.0)
			q.mesh = quad
			q.material_override = SpellVfx.portal_material()
			_put(q, Vector3(-2.5, 2.2, -8.0))
			SpellVfx.summon(&"oscuridad", Vector3(1.0, 0, -6.0))
			SpellVfx.blink(Vector3(-5, 0, -7), Vector3(-6, 0, -5), SpellVfx.color_of(&"arcano"))
			SpellVfx.heal_burst(Vector3(0.5, 1.0, 0.5))
			SpellVfx.shield_break(_spec(&"arcano", &"escudo"), Vector3(-1.5, 1.4, -4.0))
			_look(Vector3(0, 3.6, 6.0), Vector3(0, 1.4, -4.0))
	_advance(t)
	print("vfx ", vista, " nodos=", find_children("*", "GeometryInstance3D", true, false).size())


func _advance(seconds: float) -> void:
	var steps := maxi(1, roundi(seconds / STEP))
	for i in steps:
		for m: Dictionary in _movers:
			(m.node as Node3D).position += (m.vel as Vector3) * STEP
		_step(self, STEP)
		_step(_cam, STEP)
	_particles(self, seconds)


func _step(n: Node, dt: float) -> void:
	for c in n.get_children():
		if c is VfxNode and not c.is_queued_for_deletion():
			(c as VfxNode).advance(dt)
		_step(c, dt)


func _particles(n: Node, age: float) -> void:
	for c in n.get_children():
		var a := (c as VfxNode).age if c is VfxNode else age
		if c is GPUParticles3D:
			var p := c as GPUParticles3D
			p.speed_scale = 0.0
			p.use_fixed_seed = true
			p.seed = 1234 + p.get_index()
			p.restart(true)
			p.request_particles_process(maxf(age, 0.03))
		_particles(c, a)
