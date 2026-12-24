class_name SpellVfx
extends RefCounted
## Contrato visual de la magia. La simulación SOLO llama acá; acá no se decide daño.
##
## Reglas del contrato:
## - Las funciones que devuelven Node3D NO lo agregan al árbol: lo agrega, mueve y libera quien llama
##   (libera con `release(node)`, que permite desvanecer). Excepciones: status_loop, overcharge_glow,
##   elemental_form y freeze_shell ya quedan como hijos del objetivo.
## - Las funciones void son efectos de un disparo: se cuelgan de `effects_root()` y se liberan solas.
## - `spec.tier` (0..6) escala tamaño, partículas y luz. El radio de juego es el que se pasa, sin escalar.

const COLORS := {
	&"fuego": Color("ff7a1a"), &"hielo": Color("4fe3ff"), &"electricidad": Color("a56bff"),
	&"oscuridad": Color("6a1fb0"), &"arcano": Color("ff2fb3"), &"gravedad": Color("3a3cff"),
	&"fisico": Color("d8d4c8")}

## Nodo donde cuelgan los efectos sueltos. Vacío = grupo "effects_root", escena actual o raíz.
static var root_override: Node

static func color_of(element: StringName) -> Color:
	return COLORS.get(element, Color.WHITE)

static func effects_root() -> Node:
	if is_instance_valid(root_override) and root_override.is_inside_tree():
		return root_override
	var tree := Engine.get_main_loop() as SceneTree
	var n := tree.get_first_node_in_group(&"effects_root")
	if n:
		return n
	return tree.current_scene if tree.current_scene else tree.root

## Libera un nodo persistente, desvaneciendo si puede.
static func release(node: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	if node is VfxNode and node.is_inside_tree():
		(node as VfxNode).release()
	else:
		node.queue_free()

static func _tier(spec: SpellSpec) -> int:
	return clampi(spec.tier if spec else 0, 0, 6)

static func _element(spec: SpellSpec) -> StringName:
	return spec.element if spec else &"fisico"

## Cuelga un efecto de un disparo en `at`.
static func _spawn(n: VfxNode, at: Vector3) -> VfxNode:
	effects_root().add_child(n)
	n.global_position = at
	VfxLib.track(n)
	return n

## Altura del piso bajo `pos` (o NAN si no hay a menos de `reach`).
static func floor_y(pos: Vector3, reach := 2.5) -> float:
	var root := effects_root() as Node3D
	var world: World3D = root.get_world_3d() if root else (Engine.get_main_loop() as SceneTree).root.world_3d
	if world == null:
		return NAN
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3.UP * 0.3, pos + Vector3.DOWN * reach, 1)
	var hit := world.direct_space_state.intersect_ray(q)
	return hit.position.y if hit else NAN

static func _mark(element: StringName, at: Vector3, radius: float, seconds: float) -> void:
	var n := VfxNode.new(seconds)
	n.fade_time = seconds * 0.35
	_spawn(n, at)
	VfxElements.ground_mark(n, element, radius)

# ---------------- Lanzamiento e impacto ----------------

static func muzzle(spec: SpellSpec, parent: Node3D) -> void:
	if not is_instance_valid(parent) or not parent.is_inside_tree():
		return
	var tier := _tier(spec)
	var element := _element(spec)
	var s := 0.09 + 0.025 * tier
	var n := VfxNode.new(0.35)
	n.fade_time = 0.15
	_spawn(n, parent.global_position)
	n.global_basis = parent.global_basis.orthonormalized()
	var f := VfxElements.flare(n, element, s * 3.0, 2.0, 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		f.scale = Vector3.ONE * s * 3.0 * maxf(0.05, 1.0 - age * 5.0))
	var sig := VfxElements.sigil(n, element, s * 1.8, Vector3(0, 0, -s))
	n.tracks.append(func(age: float, _d: float) -> void:
		sig.scale = Vector3.ONE * s * (1.2 + age * 6.0))
	VfxParticles.add(n, &"streaks", element, 0.5 + 0.12 * tier, s * 0.3, 0.5, true, Vector3.ZERO, {"dir": Vector3.FORWARD, "spread": 30.0, "vel": Vector2(1.0, 4.0)})
	n.glow(VfxLib.pal(element)[1], 1.2 + 0.3 * tier, 2.5 + 0.4 * tier, Vector3.ZERO, 0.25)

## Cuerpo del proyectil; -Z es el frente.
static func projectile(spec: SpellSpec) -> Node3D:
	var tier := _tier(spec)
	var element := _element(spec)
	var r := 0.07 + 0.03 * tier
	VfxElements.seed_rng(tier * 31 + 7)
	var n := VfxNode.new()
	VfxElements.core(n, element, r, tier)
	VfxElements.travel(n, element, r, 0.45 + 0.16 * tier)
	if tier == 0:
		for p: Node in n.find_children("*", "GPUParticles3D", true, false):
			(p as GPUParticles3D).amount = maxi(1, (p as GPUParticles3D).amount / 3)
	n.glow(VfxLib.pal(element)[1], 0.7 + 0.45 * tier, 2.5 + 0.8 * tier)
	var trail := VfxRibbon.new(element, {&"tail": 1.0, &"core": 0.16, &"flow": 0.2 if element == &"arcano" else 0.6, &"nscale": 0.7})
	trail.top_level = true
	n.add_child(trail)
	var history := PackedVector3Array()
	var max_len := 1.2 + 0.55 * tier
	n.tracks.append(func(_age: float, _d: float) -> void:
		if not n.is_inside_tree():
			return
		var head := n.global_position
		if history.is_empty() or history[0].distance_squared_to(head) > 0.0004:
			history.insert(0, head)
		var total := 0.0
		for i in range(1, history.size()):
			total += history[i - 1].distance_to(history[i])
			if total > max_len or i > 24:
				history.resize(i + 1)
				break
		trail.global_transform = Transform3D.IDENTITY
		trail.clear()
		if history.size() > 1:
			trail.add(history, r * 2.4, 0.9)
			if tier >= 3:
				var side := n.global_basis.x * r * 1.4
				for sgn: float in [-1.0, 1.0]:
					var pts := PackedVector3Array()
					for i in history.size():
						pts.append(history[i] + side * sgn * cos(i * 0.9) + n.global_basis.y * sin(i * 0.9) * r * 1.4 * sgn)
					trail.add(pts, r * 0.5, 0.9))
	return n

static func impact(spec: SpellSpec, pos: Vector3, normal: Vector3 = Vector3.UP) -> void:
	var tier := _tier(spec)
	var element := _element(spec)
	var R := 0.4 + 0.2 * tier
	var n := VfxNode.new(1.4)
	n.fade_time = 0.5
	_spawn(n, pos + normal * R * 0.18)
	VfxElements.burst(n, element, R, tier, false)
	if normal.y > 0.7:
		VfxParticles.floor_collider(n, -R * 0.18, R * 2.0)
		_mark(element, pos, R * 1.1, 3.0 + tier * 0.5)
	if tier >= 4:
		VfxLib.shake(0.05 * tier, 0.15)

static func explosion(spec: SpellSpec, pos: Vector3, radius: float) -> void:
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxNode.new(1.9)
	n.fade_time = 0.7
	_spawn(n, pos)
	# Compresión: el aire se traga hacia el centro antes del destello.
	var pre := VfxElements.flare(n, element, radius * 0.6, 2.5, 0.0)
	pre.set_meta(&"own_fade", true)
	VfxParticles.add(n, &"inward", element, sqrt(radius), radius * 0.8, 0.8, true, Vector3.ZERO, {"life": 0.14, "radial": -30.0})
	var done := [false]
	n.tracks.append(func(age: float, _d: float) -> void:
		if done[0]:
			return
		pre.scale = Vector3.ONE * radius * maxf(0.08, 0.6 - age * 6.0)
		if age < 0.09:
			return
		done[0] = true
		pre.visible = false
		var b := VfxNode.new(1.7)
		b.fade_time = 0.7
		n.add_child(b)
		VfxElements.burst(b, element, radius, tier, true))
	var y := floor_y(pos)
	if not is_nan(y):
		VfxParticles.floor_collider(n, y - pos.y, radius * 2.0)
		_mark(element, Vector3(pos.x, y, pos.z), radius * 0.85, 4.0 + tier)
	VfxLib.shake(0.18 + 0.09 * tier, 0.2 + 0.03 * tier)

## Destello instantáneo de rayo.
static func ray(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxBeam.new(element, 0.045 + 0.022 * tier, tier, 0.3)
	n.fade_time = 0.2
	effects_root().add_child(n)
	VfxLib.track(n)
	n.set_ends(from, to)
	var R := 0.3 + 0.13 * tier
	var hit := VfxNode.new(1.0)
	hit.fade_time = 0.4
	_spawn(hit, to)
	VfxElements.burst(hit, element, R, tier, false)

## Rayo sostenido (canalizado, aliento). Mover con beam_update.
static func beam(spec: SpellSpec) -> Node3D:
	var tier := _tier(spec)
	return VfxBeam.new(_element(spec), 0.06 + 0.022 * tier, tier)

static func beam_update(node: Node3D, from: Vector3, to: Vector3) -> void:
	if is_instance_valid(node) and node is VfxBeam:
		(node as VfxBeam).set_ends(from, to)

## Eslabón que salta de un objetivo a otro.
static func chain_arc(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	var tier := _tier(spec)
	var element: StringName = spec.element if spec else &"oscuridad"
	var n := VfxNode.new(0.45)
	n.fade_time = 0.25
	_spawn(n, from)
	var d := to - from
	var lift := Vector3.UP * minf(d.length() * 0.18, 1.0)
	var w := 0.1 + 0.02 * tier
	if element == &"electricidad":
		VfxElements.bolts(n, element, 1.3, func(_a: float) -> Array:
			return [[Vector3.ZERO, d, w * 1.3], [Vector3.ZERO, d, w * 0.5]], 26.0, 2)
	else:
		VfxElements.strands(n, element, 2, w, func(i: int, t: float, age: float) -> Vector3:
			var wob := sin(t * 14.0 - age * 20.0 + i * PI) * 0.1 * sin(t * PI)
			return d * t + lift * sin(t * PI) + Vector3.UP * wob, {&"core": 0.3, &"flow": 0.25})
	var bead := VfxElements.flare(n, element, w * 2.6, 2.6, 1.0)
	n.tracks.append(func(age: float, _dt: float) -> void:
		var t := clampf(age / 0.2, 0.0, 1.0)
		bead.position = d * t + (lift * sin(t * PI) if element != &"electricidad" else Vector3.ZERO))
	for p: Vector3 in [Vector3.ZERO, d]:
		VfxElements.flare(n, element, w * 2.0, 1.8, 1.0, p)
	VfxParticles.add(n, &"sparks", element, 0.7 + 0.1 * tier, 0.05, 0.6, true, d, {"grav": -4.0, "vel": Vector2(1.0, 4.0)})
	n.glow(VfxLib.pal(element)[1], 1.5 + 0.2 * tier, 4.0, d, 0.4)

## Motas que vuelven del objetivo al lanzador (absorción).
static func drain(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxNode.new(0.75)
	_spawn(n, from)
	var d := to - from
	var side := d.cross(Vector3.UP).normalized()
	var motes: Array[MeshInstance3D] = []
	var count := 7 + tier
	for i in count:
		motes.append(VfxElements.flare(n, element, 0.07 + 0.012 * tier, 2.6, 0.0))
	var path := func(i: int, t: float) -> Vector3:
		var a := i * 2.4
		return d * t + (side * cos(a) + Vector3.UP * (sin(a) * 0.6 + 0.7)) * sin(t * PI) * 0.55
	n.tracks.append(func(age: float, _dt: float) -> void:
		for i in motes.size():
			var t := clampf(age * 2.0 - float(i) / count * 0.5, 0.0, 1.0)
			motes[i].position = path.call(i, t * t)
			motes[i].visible = t > 0.0 and t < 1.0)
	VfxElements.strands(n, element, 3, 0.045, func(i: int, t: float, age: float) -> Vector3:
		return path.call(i * 2, clampf(age * 2.0 - 0.35 + t * 0.35, 0.0, 1.0)), {&"flow": 0.2})

# ---------------- Áreas ----------------

## Vista previa al apuntar. wall_length > 0 = muro (eje X local = largo del muro).
static func preview(spec: SpellSpec, wall_length: float = 0.0) -> Node3D:
	var n := VfxNode.new()
	var element := _element(spec)
	var d := VfxElements.decal(n, 8 if wall_length > 0.0 else 6, element, maxf(spec.radius, 0.5), Vector3.ZERO, {&"grow": 0.0})
	if wall_length > 0.0:
		d.scale = Vector3(wall_length * 0.5, 0.45, 0.45)
	d.set_instance_shader_parameter(&"fade", 0.7)
	return n

## Zona persistente en el suelo, radio spec.radius.
static func area(spec: SpellSpec) -> Node3D:
	var n := VfxNode.new()
	n.fade_time = 0.35
	VfxElements.seed_rng(41)
	VfxElements.zone(n, _element(spec), maxf(spec.radius, 0.5), _tier(spec))
	return n

static func pulse(spec: SpellSpec, pos: Vector3, radius: float) -> void:
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxNode.new(0.9)
	n.fade_time = 0.45
	_spawn(n, pos)
	var ring := VfxElements.decal(n, 9, element, radius, Vector3(0, 0.03, 0))
	var wave := VfxRibbon.new(element, {&"core": 0.2, &"flow": 0.6})
	wave.position.y = 0.12
	n.add_child(wave)
	var circle := PackedVector3Array()
	for i in 49:
		circle.append(Vector3(cos(TAU * i / 48.0), 0, sin(TAU * i / 48.0)))
	wave.add(circle, 0.09 + 0.012 * tier)
	var teeth := Node3D.new()
	n.add_child(teeth)
	var count := clampi(int(radius * 4.0) + tier, 8, 28)
	VfxElements.seed_rng(5)
	for i in count:
		var a := TAU * i / count
		var p := Vector3(cos(a), 0, sin(a))
		var h := (0.35 + 0.09 * tier) * VfxElements.rf(0.7, 1.3)
		match element:
			&"fuego":
				VfxElements.flame(teeth, element, p, Vector3.UP + p * 0.6, h * 0.35, h * 1.5)
			&"hielo":
				VfxElements.shard(teeth, p, Vector3.UP + p * 0.8, h * 0.22, h * 1.2)
			&"gravedad":
				VfxElements.rock(teeth, element, h * 0.22, p + Vector3(0, h * 0.3, 0))
			&"oscuridad":
				VfxElements.flame(teeth, element, p, Vector3.UP - p * 0.4, h * 0.25, h * 1.7)
			_:
				VfxElements.flare(teeth, element, h * 0.5, 2.2, 1.0, p + Vector3(0, 0.2, 0))
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := 1.0 - pow(1.0 - clampf(age / 0.35, 0.0, 1.0), 3.0)
		var r := radius * (0.12 + 0.88 * t)
		ring.scale = Vector3(r, 0.45, r)
		wave.scale = Vector3(r, 1.0, r)
		# Los dientes viajan con el frente sin engordar con el radio.
		for i in teeth.get_child_count():
			var c := teeth.get_child(i) as Node3D
			var a := TAU * i / count
			c.position.x = cos(a) * r
			c.position.z = sin(a) * r)
	n.glow(VfxLib.pal(element)[1], 2.0 + 0.4 * tier, radius * 1.6 + 1.0, Vector3(0, 0.8, 0), 0.7)

## Tramo de muro de `size` (x = largo, y = alto, z = grosor), pivote en la base.
static func wall_segment(spec: SpellSpec, size: Vector3) -> Node3D:
	var n := VfxNode.new()
	VfxElements.seed_rng(17)
	VfxElements.wall(n, _element(spec), size, _tier(spec))
	return n

## Aviso en el suelo de un golpe que cae en `seconds`.
static func telegraph(pos: Vector3, radius: float, seconds: float, color: Color) -> void:
	_telegraph(6, pos, Vector3(radius, 0.6, radius), seconds, color, 0.0)

## Cono con vértice en `pos` hacia `dir`; `half_angle` en radianes.
static func telegraph_cone(pos: Vector3, dir: Vector3, length: float, half_angle: float, seconds: float, color: Color) -> void:
	_telegraph(7, pos, Vector3(length, 0.6, length), seconds, color, atan2(-dir.x, -dir.z), half_angle)

## Línea desde `from` hasta `to` de ancho `width`.
static func telegraph_line(from: Vector3, to: Vector3, width: float, seconds: float, color: Color) -> void:
	var d := to - from
	_telegraph(8, from + d * 0.5, Vector3(width * 0.5, 0.6, maxf(Vector2(d.x, d.z).length() * 0.5, 0.1)), seconds, color, atan2(-d.x, -d.z))

static func _telegraph(mode: int, pos: Vector3, size: Vector3, seconds: float, color: Color, yaw: float, angle := 0.0) -> void:
	var n := VfxNode.new(seconds + 0.1)
	n.fade_time = 0.1
	_spawn(n, pos)
	n.rotation.y = yaw
	var d := VfxElements.decal(n, mode, &"fisico", 1.0, Vector3.ZERO, {&"col_mid": color, &"angle": angle})
	d.scale = size
	n.tracks.append(func(age: float, _dt: float) -> void:
		d.set_instance_shader_parameter(&"grow", clampf(age / seconds, 0.0, 1.0)))

## Lente gravitatoria / singularidad.
static func pull_lens(spec: SpellSpec, radius: float) -> Node3D:
	var n := VfxNode.new()
	VfxElements.seed_rng(23)
	VfxElements.zone(n, &"gravedad", radius, _tier(spec))
	return n

# ---------------- Escudos ----------------

## Escudo centrado en el pecho (el padre es el actor, spec.radius el radio).
static func shield(spec: SpellSpec) -> Node3D:
	VfxElements.seed_rng(3)
	return VfxShield.new(_element(spec), spec.radius, _tier(spec))

static func shield_hit(spec: SpellSpec, pos: Vector3) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var best: VfxShield = null
	var best_d := 3.0
	for s: Node in tree.get_nodes_in_group(&"vfx_shields"):
		var d := absf((s as VfxShield).global_position.distance_to(pos) - (s as VfxShield).radius)
		if d < best_d:
			best_d = d
			best = s
	var at := pos
	if best:
		best.strike(pos)
		at = best.global_position + (pos - best.global_position).normalized() * best.radius
	spark(at, _element(spec), 0.6 + 0.12 * _tier(spec))

## Chispazo de bloqueo o parada.
static func spark(pos: Vector3, element: StringName = &"fisico", size := 1.0) -> void:
	var n := VfxNode.new(0.6)
	_spawn(n, pos)
	var f := VfxElements.flare(n, element, 0.35 * size, 2.2, 1.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		f.scale = Vector3.ONE * size * 0.45 * maxf(0.02, 1.0 - age * 7.0))
	f.set_meta(&"own_fade", true)
	VfxParticles.add(n, &"sparks", element, size, 0.05, 0.6, true)
	n.glow(VfxLib.pal(element)[1], 1.5 * size, 3.0, Vector3.ZERO, 0.2)

## ratio = capacidad restante 0..1.
static func shield_strength(node: Node3D, ratio: float) -> void:
	if is_instance_valid(node) and node is VfxShield:
		(node as VfxShield).strength(ratio)

static func shield_break(spec: SpellSpec, pos: Vector3) -> void:
	VfxWorld.shield_break(_spawn(VfxNode.new(1.3), pos), _element(spec), maxf(spec.radius * 0.75, 1.0))

# ---------------- Estados ----------------

## Efecto continuo de un estado; queda como hijo de `target`.
static func status_loop(id: StringName, target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := VfxNode.new()
	VfxWorld.status(n, id)
	target.add_child(n)
	return n

## Caparazón de hielo sobre un congelado; hijo de `target`.
static func freeze_shell(target: Node3D, height: float = 1.8) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := VfxNode.new()
	VfxWorld.freeze(n, height)
	target.add_child(n)
	return n

static func shatter(pos: Vector3) -> void:
	var n := _spawn(VfxNode.new(1.2), pos)
	VfxElements.burst(n, &"hielo", 1.1, 2, false)
	VfxParticles.add(n, &"ice_bits", &"hielo", 1.8, 0.4, 1.5, true)

static func death(element: StringName, pos: Vector3) -> void:
	VfxWorld.death(_spawn(VfxNode.new(1.8), pos), element)

static func heal_burst(pos: Vector3, color: Color = Color("60e080")) -> void:
	VfxWorld.heal(_spawn(VfxNode.new(1.1), pos), color)

## Desplazamiento instantáneo (teletransporte, salvación).
static func blink(from: Vector3, to: Vector3, color: Color) -> void:
	chain_blink(from, color)
	chain_blink(to, color)

static func chain_blink(at: Vector3, color: Color) -> void:
	VfxWorld.blink(_spawn(VfxNode.new(0.55), at + Vector3.UP), VfxWorld.element_of(color))

## Aura sostenida (espinas, ráfagas de set).
static func aura(color: Color, radius: float) -> Node3D:
	var n := VfxNode.new()
	VfxWorld.aura(n, VfxWorld.element_of(color), radius)
	return n

# ---------------- Sobrecarga, invocaciones y definitivas ----------------

## Brillo de carga en la mano; hijo de `parent`. overcharge_update(node, 0..1).
static func overcharge_glow(spec: SpellSpec, parent: Node3D) -> Node3D:
	if not is_instance_valid(parent):
		return null
	var n := VfxNode.new()
	var tier := _tier(spec)
	VfxElements.seed_rng(2)
	VfxElements.core(n, _element(spec), 0.035 + 0.006 * tier, tier)
	VfxParticles.add(n, &"inward", _element(spec), 0.5, 0.35, 0.7)
	n.glow(VfxLib.pal(_element(spec))[1], 0.6 + 0.1 * tier, 2.5)
	parent.add_child(n)
	return n

static func overcharge_update(node: Node3D, ratio: float) -> void:
	if is_instance_valid(node):
		node.scale = Vector3.ONE * (0.6 + 1.2 * clampf(ratio, 0.0, 1.0))

## Aparición de una invocación.
static func summon(element: StringName, pos: Vector3) -> void:
	VfxWorld.summon(_spawn(VfxNode.new(1.6), pos), element)

## Cuerpo de un ánima aliada (pivote en la base).
static func anima(color: Color) -> Node3D:
	var n := VfxNode.new()
	VfxWorld.anima(n, VfxWorld.element_of(color))
	return n

## Dragón espectral (usado si no existe assets/models/chars/dragon.tscn). Frente = -Z.
static func dragon_body(element: StringName) -> Node3D:
	var n := VfxNode.new()
	VfxWorld.dragon(n, element)
	return n

## Aviso/estallido de activación de una definitiva.
static func ultimate_cast(element: StringName, pos: Vector3) -> void:
	VfxWorld.ultimate_cast(_spawn(VfxNode.new(2.0), pos), element)

static func meteor(spec: SpellSpec) -> Node3D:
	var n := VfxNode.new()
	VfxWorld.meteor(n, _element(spec))
	return n

## Transformación elemental: aura que envuelve al actor; hijo de `target`.
static func elemental_form(element: StringName, target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := VfxNode.new()
	n.fade_time = 0.6
	target.add_child(n)
	VfxWorld.form(n, element, target)
	return n

## Techo de tormenta centrado en el nodo, radio `radius`.
static func storm(element: StringName, radius: float) -> Node3D:
	var n := VfxNode.new()
	n.fade_time = 1.0
	VfxWorld.storm(n, element, radius)
	return n

static func storm_strike(element: StringName, pos: Vector3) -> void:
	VfxWorld.storm_strike(_spawn(VfxNode.new(0.7), pos), element)

# ---------------- Mundo ----------------

## Haz de botín; rarity: comun | magico | raro | legendario | mitico (o 0..4). Lo agrega quien llama.
static func rarity_beam(rarity: Variant) -> Node3D:
	var n := VfxNode.new()
	VfxWorld.loot(n, rarity)
	return n

static func level_up(pos: Vector3) -> void:
	VfxWorld.level_up(_spawn(VfxNode.new(2.2), pos))

static func shrine_activate(pos: Vector3, element: StringName = &"arcano") -> void:
	VfxWorld.shrine(_spawn(VfxNode.new(3.0), pos), element)

## Material compartido para superficies de portal (quad o disco con UV 0..1).
static func portal_material() -> ShaderMaterial:
	return VfxLib.mat("swirl", {&"rim": 1.0, &"twist": 3.5})

## Compila materiales y shaders una vez (durante la carga). `parent` debe estar a la vista de la cámara.
static func warmup(parent: Node3D) -> void:
	var n := VfxNode.new(0.5)
	parent.add_child(n)
	n.scale = Vector3.ONE * 0.02
	var i := 0
	for element: StringName in VfxLib.PALETTE:
		if element == &"fisico":
			continue
		var holder := VfxNode.new()
		holder.position = Vector3((i % 3) - 1, i / 3, 0) * 4.0
		n.add_child(holder)
		VfxElements.core(holder, element, 0.3, 2)
		VfxElements.travel(holder, element, 0.3, 1.0)
		VfxElements.zone(holder, element, 1.0, 2)
		VfxElements.burst(holder, element, 0.5, 3, true)
		VfxLib.part(holder, &"sphere", VfxLib.mat("shield", {&"rune_tex": VfxLib.sigil(element)}), element)
		i += 1
	for kind: StringName in [&"spectral", &"ribbon", &"swirl"]:
		VfxLib.part(n, &"quad", VfxLib.mat(kind), &"arcano")
