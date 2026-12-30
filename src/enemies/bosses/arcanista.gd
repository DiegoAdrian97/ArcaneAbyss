class_name BossArcanista
extends Boss
## El Primer Arcanista, cuatro fases: andanadas; tus propias recetas; el anillo que barre; el hechizo que intenta completarse.

const RING_BEAMS := 4

var ring: MeshInstance3D
var recited: Array[StringName] = []
## Ángulo del hueco del anillo: ahí está a salvo el jugador cuando el hechizo se completa.
var gap_angle: float = 0.0

func _ready() -> void:
	super()
	intro_line = "Llegaste, sílaba. Falta poco para terminarme."
	phase_lines = {2: "Todo lo que sabés, lo escribí yo.", 3: "El anillo gira desde antes de tu nombre.", 4: "Ahora… quedate quieto. Que termine."}

func apply_alternate() -> void:
	super()
	display_name = "El Arcanista Sin Final"

func start_fight(c: Combatant) -> void:
	var was := fighting
	super(c)
	if was or not fighting:
		return
	ring = MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := arena_radius * 0.6
	for i in 54:
		# Los últimos 10 segmentos faltan: el hechizo está sin terminar.
		var a0 := TAU * i / 64.0
		var a1 := TAU * (i + 1) / 64.0
		for v: Array in [[a0, r], [a1, r], [a1, r + 0.6], [a0, r], [a1, r + 0.6], [a0, r + 0.6]]:
			st.add_vertex(Vector3(cos(v[0]) * v[1], 0, sin(v[0]) * v[1]))
	var mat := EnemyFx.glow_material(Color(1.0, 0.2, 0.7), 2.0, 0.6)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.mesh = st.commit()
	ring.material_override = mat
	ring.position = home + Vector3.UP * 0.12
	get_parent().add_child(ring)
	keep(ring)

func boss_tick(delta: float) -> void:
	if ring and is_instance_valid(ring):
		ring.rotate_y(delta * 0.25 * phase)

## Recetas del grimorio del jugador, o su chispa si todavía no anotó ninguna.
func recipes() -> Array[StringName]:
	var keys: Array[StringName] = []
	for k: Variant in GameSession.character.grimoire:
		keys.append(StringName(k))
	if keys.is_empty():
		keys.append(&"fuego.proyectil.ninguno")
	return keys

func recite(a: Dictionary) -> void:
	var keys := recipes()
	var key := keys[rng.randi() % keys.size()]
	var parts := String(key).split(".")
	if parts.size() != 3:
		return
	var spec := SpellFactory.build(StringName(parts[0]), StringName(parts[1]), StringName(parts[2]), combatant)
	if not spec.valid or target == null:
		return
	recited.append(key)
	EventBus.subtitle.emit(display_name, "«%s»" % spec.name, 1.8)
	var dmg := attack_damage(a)
	var origin := cast_point()
	var extra := {"statuses": attack_statuses(a)}
	match spec.form:
		&"proyectil":
			var n := 5 if spec.modifier == &"encadenamiento" else 3
			if spec.modifier == &"explosion":
				extra["splash"] = 3.0
			for i in n:
				EnemyProjectile.fire(self, combatant, origin, (target.aim_point() - origin).rotated(Vector3.UP, (i - n / 2) * 0.16), 15.0, dmg, spec.element, extra)
		&"rayo":
			EnemyFx.beam_charge(self, origin, target.aim_point())
			var at := target.aim_point()
			Telegraph.spawn(self, &"line", global_position, at - global_position, arena_radius * 1.5, 1.4, EnemyFx.color(spec.element), 0.8, true)
			get_tree().create_timer(0.8, false, true).timeout.connect(func() -> void:
				if fighting:
					EnemyAttacks.beam(self, {"element": spec.element, "range": arena_radius * 1.5, "radius": 0.8, "damage_mult": a.get("damage_mult", 1.0)}, origin, at))
		&"area":
			keep(Hazard.spawn(self, combatant, EnemyFx.ground_point(get_world_3d(), target.world_position()), {"radius": 3.5, "damage": dmg,
				"element": spec.element, "delay": 0.9, "linger": 3.0 if spec.modifier == &"persistencia" else 0.0}))
		&"escudo":
			combatant.add_shield(combatant.max_health() * 0.05)

## Brazos del anillo: líneas desde el centro que giran entre tanda y tanda.
func ring_sweep(a: Dictionary) -> void:
	var dmg := attack_damage(a)
	var reach := arena_radius
	for wave in 3:
		var base := wave * 0.4 + gap_angle
		var dirs: Array[Vector3] = []
		for i in RING_BEAMS:
			var ang := base + TAU * i / RING_BEAMS
			dirs.append(Vector3(cos(ang), 0, sin(ang)))
		var delay := 0.1 + wave * 1.0
		get_tree().create_timer(delay, false, true).timeout.connect(func() -> void:
			if not fighting:
				return
			for d in dirs:
				Telegraph.spawn(self, &"line", home, d, reach, 1.8, EnemyFx.color(&"arcano"), 0.8, true)
			EnemyFx.sound(self, "aviso_area", home))
		get_tree().create_timer(delay + 0.8, false, true).timeout.connect(func() -> void:
			if not fighting:
				return
			for d in dirs:
				var end := home + d * reach
				EnemyAttacks.beam_visual(self, home + Vector3.UP * 0.6, end + Vector3.UP * 0.6, &"arcano", 0.35)
				for c: Combatant in EnemyAttacks.hostiles(get_tree()):
					var p := c.world_position()
					var closest := Geometry3D.get_closest_point_to_segment(Vector3(p.x, home.y, p.z), home, end)
					if Vector2(p.x - closest.x, p.z - closest.z).length() < 1.1:
						c.receive(HitInfo.make(combatant, dmg, &"arcano", [&"area"])))

func safe_spot() -> Vector3:
	return home + Vector3(cos(gap_angle), 0, sin(gap_angle)) * arena_radius * 0.6

## El anillo se cierra: todo lo que no esté en el hueco recibe el golpe. Después queda exhausto.
func complete_spell(a: Dictionary) -> void:
	gap_angle = rng.randf() * TAU
	var safe := safe_spot()
	var dmg := attack_damage(a)
	var time := 2.4
	Telegraph.spawn(self, &"circle", home, Vector3.FORWARD, arena_radius, 0.0, EnemyFx.color(&"arcano"), time, true)
	Telegraph.spawn(self, &"circle", safe, Vector3.FORWARD, 3.0, 0.0, Color(0.3, 1.0, 0.5), time, true)
	EnemyFx.sound(self, "aviso_fuerte", home)
	get_tree().create_timer(time, false, true).timeout.connect(func() -> void:
		if not fighting:
			return
		EventBus.screen_flash.emit(EnemyFx.color(&"arcano"), 0.6)
		for c: Combatant in EnemyAttacks.hostiles(get_tree()):
			if Vector2(c.world_position().x - safe.x, c.world_position().z - safe.z).length() > 3.0:
				var h := HitInfo.make(combatant, dmg, &"arcano", [&"area"])
				h.dodgeable = false
				c.receive(h)
		open_window(4.0))
