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

const Art := preload("res://src/magic/vfx/technique_art.gd")
const Flight := preload("res://src/magic/vfx/vfx_flight.gd")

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

## Libera un nodo persistente, desvaneciendo si puede. Sin tipo a propósito: puede llegar uno que ya se borró.
static func release(node: Variant) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion():
		return
	if node is VfxNode and node.is_inside_tree():
		(node as VfxNode).release()
	else:
		node.queue_free()

static func _tier(spec: SpellSpec) -> int:
	return clampi(spec.tier if spec else 0, 0, 6)

static func _element(spec: SpellSpec) -> StringName:
	return Art.palette(spec)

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
	var s := 0.09 + 0.02 * tier
	VfxElements.seed_rng(tier * 13 + 5)
	var n := VfxNode.new(0.35)
	n.fade_time = 0.15
	_spawn(n, parent.global_position)
	n.global_basis = parent.global_basis.orthonormalized()
	# En primera persona la palma no gira: el destello se orienta con la cámara.
	var cam := n.get_viewport().get_camera_3d()
	if cam and parent.name == &"boca_conjuro":
		n.global_basis = cam.global_basis.orthonormalized()
	var shape := Node3D.new()
	n.add_child(shape)
	var f := VfxElements.flare(n, element, s, 2.0)
	n.tracks.append(func(age: float, _d: float) -> void:
		f.scale = Vector3.ONE * s * 1.3 * maxf(0.05, 1.0 - age * 6.0))
	# Forma propia: cuánto crece (de, a) define si estalla o si se traga.
	var grow := Vector2(0.4, 1.4)
	match element:
		&"fuego": # abanico de lenguas hacia adelante y arriba
			for i in 7:
				var a := PI * (i / 6.0) * 1.3 - 0.2
				VfxElements.flame(shape, element, Vector3.ZERO, Vector3(cos(a), sin(a), -0.5), s * 0.45, s * VfxElements.rf(1.6, 2.6), 2.4)
			VfxParticles.add(n, &"embers", element, 0.4 + 0.08 * tier, s * 0.4, 0.6, true)
		&"hielo": # estrella plana de esquirlas
			for i in 8:
				var a := TAU * i / 8.0
				var dir := Vector3(cos(a), sin(a), -0.15)
				VfxElements.shard(shape, dir * s * 0.3, dir, s * 0.2, s * (2.2 if i % 2 == 0 else 1.2))
			VfxParticles.add(n, &"ice_bits", element, 0.35 + 0.06 * tier, s * 0.3, 0.5, true)
			grow = Vector2(0.5, 1.1)
		&"electricidad": # rayos quebrados que se abren
			var rng := RandomNumberGenerator.new()
			VfxElements.bolts(n, element, 1.8, func(age: float) -> Array:
				rng.seed = int(age * 24.0) + 3
				var out: Array = []
				for i in 5:
					var a := TAU * i / 5.0 + rng.randf()
					out.append([Vector3.ZERO, Vector3(cos(a), sin(a), rng.randf_range(-1.2, -0.3)).normalized() * s * rng.randf_range(1.8, 2.8), s * 0.12])
				return out, 24.0, 1)
			VfxParticles.add(n, &"sparks", element, 0.4 + 0.08 * tier, s * 0.2, 0.5, true)
		&"oscuridad": # zarcillos que se cierran sobre la palma
			VfxElements.strands(n, element, 5, s * 0.35, func(i: int, t: float, age: float) -> Vector3:
				var a := TAU * i / 5.0 + t * 2.6 + age * 9.0
				var rad := s * 2.6 * t * maxf(0.15, 1.0 - age * 2.6)
				return Vector3(cos(a) * rad, sin(a) * rad, -s * sin(t * PI)))
			VfxParticles.add(n, &"dark_smoke", element, s * 3.0, s * 1.2, 0.5, true)
		&"arcano": # dos sellos que giran al revés
			for i in 2:
				var sig := VfxElements.sigil(shape, element, s * (1.5 - 0.7 * i), Vector3(0, 0, -s * 1.5 * i))
				VfxElements.spin(n, sig, Vector3.BACK, 5.0 - 11.0 * i)
			VfxParticles.add(n, &"glyphs", element, 0.4 + 0.08 * tier, s * 0.6, 0.6, true)
		&"gravedad": # anillos que se contraen y piedras que caen hacia la mano
			for i in 3:
				var ring := VfxLib.part(shape, &"torus", VfxLib.mat("orb", {&"mode": 2}), element,
					Vector3.ONE * s * (0.8 + 0.6 * i), Vector3(0, 0, -s * 0.7 * i), {&"boost": 1.8})
				ring.rotation.x = PI / 2.0 - 0.25
			for i in 5:
				var a := TAU * i / 5.0
				VfxElements.rock(shape, element, s * 0.18, Vector3(cos(a), sin(a), 0.0) * s * 1.9)
			grow = Vector2(1.5, 0.4)
		_:
			VfxParticles.add(n, &"streaks", element, 0.5, s * 0.3, 0.5, true, Vector3.ZERO, {"dir": Vector3.FORWARD, "spread": 30.0})
	n.tracks.append(func(age: float, _d: float) -> void:
		shape.scale = Vector3.ONE * lerpf(grow.x, grow.y, clampf(age / 0.2, 0.0, 1.0)))
	n.glow(VfxLib.pal(element)[1], 1.2 + 0.3 * tier, 2.5 + 0.4 * tier, Vector3.ZERO, 0.25)

## Cuerpo del proyectil; -Z es el frente. Una forma por elemento: VfxFlight.
## Destello de salida propio de la técnica; false = sin firma, va el de siempre.
static func salida(spec: SpellSpec, from: Vector3, dir: Vector3) -> bool:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"salida",from,dir,0.0)
	return Firma.salida(spec, from, dir) != null

static func projectile(spec: SpellSpec) -> Node3D:
	var own := Firma.proyectil(spec)
	if own:
		return own
	var n := Flight.body(spec)
	Art.attach(n,spec,"flight",0.16+0.014*_tier(spec))
	return n

static func impact(spec: SpellSpec, pos: Vector3, normal: Vector3 = Vector3.UP) -> void:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"impact",pos,normal,0.0)
	Wildfire.touch(spec, pos)
	if Firma.impacto(spec, pos, normal):
		return
	var tier := _tier(spec)
	var element := _element(spec)
	var R := 0.4 + 0.2 * tier
	var n := VfxNode.new(1.6)
	n.fade_time = 0.5
	n.mine = spec != null and spec.mine
	_spawn(n, pos)
	if element == &"oscuridad":
		VfxElements.darken(n, maxf(3.0, 2.0 + 0.5 * tier), Vector3(0, 0.6, 0))
	# Solo lo sólido se queda clavado; en el aire o sobre un enemigo no hay dónde.
	var q := PhysicsRayQueryParameters3D.create(pos + normal * 0.2, pos - normal * 0.3, 1)
	var surface := n.get_world_3d().direct_space_state.intersect_ray(q)
	var on_wall := not surface.is_empty()
	if spec and spec.role != "" and not spec.basic:
		Art.residue(n,element,R,normal)
		Art.play(spec,pos+normal*0.045,-normal,"hit",R*0.72)
		if on_wall:
			Art.surface_hit(n,spec,surface)
		elif element in [&"sangre",&"veneno",&"zarza"]:
			VfxParticles.add(n,&"motes",element,0.65,0.17,0.45,true)
	if spec and spec.role != "" and not spec.basic and not on_wall:
		var ground := floor_y(pos, 2.2)
		if not is_nan(ground):
			Art.remains(element, Vector3(pos.x, ground, pos.z), R * 0.8)
	if element in [&"veneno",&"sangre"]:
		VfxElements.cloud(n,element,R*0.65)
	elif element == &"fisico":
		# Acero contra acero: chispas, sin el fogonazo blanco del estallido mágico.
		VfxParticles.add(n,&"sparks",&"fuego",0.9,0.06,0.9,true,Vector3.ZERO,{"dir":normal,"spread":55.0})
	elif not Flight.impact(n, element, R, tier, normal, on_wall):
		var b := VfxNode.new()
		b.position = normal * R * 0.18
		n.add_child(b)
		VfxElements.burst(b, element, R, tier, false)
	if on_wall and absf(surface.normal.y) < 0.7 and surface.collider is StaticBody3D:
		# Proyectar la marca sobre la pared, sin manchar el suelo del otro lado.
		var wall := VfxNode.new(2.6)
		wall.fade_time = 0.95
		_spawn(wall,surface.position)
		wall.global_basis = Basis(Quaternion(Vector3.UP, surface.normal.normalized()))
		wall.scale.y = 0.18
		VfxElements.ground_mark(wall,element,R*0.58)
	elif on_wall and surface.normal.y >= 0.7:
		if element == &"fuego":
			n.get_tree().call_group(&"impact_response",&"singe",surface.position,R*1.2)
		if spec and spec.role != "" and not spec.basic:
			Art.remains(element, pos, R)
		VfxParticles.floor_collider(n, 0.0, R * 2.0)
		_mark(element, pos, R * 1.1, 3.0 + tier * 0.5)
	if tier >= 4:
		VfxLib.shake(0.05 * tier, 0.15)

## struck: chocó con algo. Si estalló en el aire, solo toca el piso cuando lo tiene pegado.
static func explosion(spec: SpellSpec, pos: Vector3, radius: float, struck := true) -> void:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"explosion",pos,Vector3.ZERO,radius)
	Wildfire.touch(spec, pos)
	if Firma.estallido(spec, pos, radius):
		return
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxNode.new(1.9)
	n.fade_time = 0.7
	n.mine = spec != null and spec.mine
	_spawn(n, pos)
	if element == &"oscuridad":
		VfxElements.darken(n, maxf(3.0, 2.0 + 0.5 * tier), Vector3(0, 0.6, 0))
	var y := floor_y(pos, MagicUtil.FALL_HIT if struck else MagicUtil.FALL_AIR)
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
		if spec and spec.role != "" and not spec.basic:
			Art.residue(b,element,radius,Vector3.UP)
			Art.attach(b,spec,"hit",minf(radius,3.0))
		if is_nan(y):
			VfxElements.burst(b, element, radius * 0.8, tier, true)
		else:
			b.get_tree().call_group(&"impact_response", &"blast", Vector3(pos.x,y,pos.z),radius,element)
			VfxField.boom(b, element, radius, tier, y - pos.y))
	if not is_nan(y):
		if spec and spec.role != "" and not spec.basic:
			Art.remains(element, Vector3(pos.x, y, pos.z), radius)
		VfxParticles.floor_collider(n, y - pos.y, radius * 2.0)
		_mark(element, Vector3(pos.x, y, pos.z), radius * 0.85, 4.0 + tier)
	VfxLib.shake(0.18 + 0.09 * tier, 0.2 + 0.03 * tier)

## Estallido de un efecto de equipo. Los elementos tienen el suyo; veneno, sangre y zarzas, una nube de su color.
static func gear_burst(element: StringName, pos: Vector3, radius: float) -> void:
	if SpellFactory.ELEMENTS.has(element):
		var s := SpellSpec.new()
		s.element = element
		s.form = &"area"
		s.tier = 1
		explosion(s, pos, radius)
		return
	var n := VfxNode.new(1.6)
	n.fade_time = 0.8
	_spawn(n, pos)
	VfxElements.seed_rng(int(pos.x * 13.0 + pos.z * 7.0))
	VfxElements.cloud(n, element, radius)
	VfxLib.shake(0.12, 0.15)

## Destello instantáneo de rayo.
static func ray(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"ray",from,to,0.0)
	if Firma.rayo(spec, from, to):
		return
	var tier := _tier(spec)
	var element := _element(spec)
	var modifier: StringName = spec.modifier if spec else &"ninguno"
	# El hielo necesita tiempo para brotar y quebrarse; la carga, para latir.
	var seconds := 0.45 if element == &"hielo" or modifier == &"explosion" else 0.3
	var n := VfxBeam.new(element, 0.045 + 0.022 * tier, tier, seconds, modifier)
	n.fade_time = 0.12
	effects_root().add_child(n)
	VfxLib.track(n)
	n.set_ends(from, to)
	var hit := VfxNode.new(1.0)
	hit.fade_time = 0.4
	_spawn(hit, to)
	VfxElements.burst(hit, element, 0.24 + 0.1 * tier, tier, false)

## Rayo sostenido (canalizado, aliento). Mover con beam_update.
static func beam(spec: SpellSpec) -> Node3D:
	var own := Firma.haz(spec)
	if own:
		return own
	var tier := _tier(spec)
	return VfxBeam.new(_element(spec), 0.06 + 0.022 * tier, tier, 0.0, spec.modifier if spec else &"ninguno")

static func beam_update(node: Variant, from: Vector3, to: Vector3) -> void:
	if is_instance_valid(node) and node is VfxBeam:
		(node as VfxBeam).set_ends(from, to)
	elif is_instance_valid(node) and (node as Node).has_meta(&"extremos"):
		((node as Node).get_meta(&"extremos") as Callable).call(from, to)

## Eslabón que salta de un objetivo a otro.
static func chain_arc(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"chain_arc",from,to,0.0)
	if spec and spec.role == "Arcano" and Firma.rayo(spec, from, to):
		return
	if spec and spec.role == "Asesino" and Firma.tiene(spec):
		Firma.impacto(spec, to, (from - to).normalized())
		return
	var tier := _tier(spec)
	var element: StringName = spec.element if spec else &"oscuridad"
	var n := VfxNode.new(0.45)
	n.fade_time = 0.15
	_spawn(n, from)
	var d := to - from
	VfxBeam.Forms.chain(n, element, d, tier)
	for p: Vector3 in [Vector3.ZERO, d]:
		VfxElements.flare(n, element, 0.14 + 0.03 * tier, 1.8, 1.0, p)
	VfxParticles.add(n, &"sparks", element, 0.7 + 0.1 * tier, 0.05, 0.6, true, d, {"grav": -4.0, "vel": Vector2(1.0, 4.0)})
	n.glow(VfxLib.pal(element)[1], 1.5 + 0.2 * tier, 4.0, d, 0.4)

## Motas que vuelven del objetivo al lanzador (absorción). Cada elemento devuelve su propia materia.
static func drain(spec: SpellSpec, from: Vector3, to: Vector3) -> void:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"drain",from,to,0.0)
	if spec and spec.role == "Asesino" and Firma.tiene(spec): # su firma ya dibuja el hilo de sangre
		return
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxNode.new(0.75)
	_spawn(n, from)
	var d := to - from
	var side := d.cross(Vector3.UP).normalized()
	var motes: Array[Node3D] = []
	var count := 7 + tier
	var r := 0.07 + 0.012 * tier
	VfxElements.seed_rng(13)
	for i in count:
		var mote := Node3D.new()
		n.add_child(mote)
		match element:
			&"fuego": VfxElements.flame(mote, element, Vector3.ZERO, -d, r * 0.8, r * 3.5)
			&"hielo": VfxElements.shard(mote, Vector3.ZERO, d, r * 0.5, r * 2.8)
			&"oscuridad": VfxElements.orb(mote, element, r)
			&"arcano": VfxElements.sigil(mote, element, r * 1.4)
			&"gravedad": VfxElements.rock(mote, element, r * 0.9, Vector3.ZERO)
			_: VfxElements.flare(mote, element, r * 1.6, 2.6, 1.0)
		motes.append(mote)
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
	var own := Firma.zona(spec)
	if own:
		return own
	var n := VfxNode.new()
	n.fade_time = 0.35
	VfxElements.seed_rng(41)
	VfxField.zone(n, _element(spec), spec.modifier if spec else &"ninguno", maxf(spec.radius, 0.5), _tier(spec), spec.tick if spec else 1.0)
	return n

static func pulse(spec: SpellSpec, pos: Vector3, radius: float) -> void:
	if spec and spec.has_meta("source_peer"):
		EventBus.coop_visual.emit(spec,"pulse",pos,Vector3.ZERO,radius)
	Wildfire.touch(spec, pos)
	if Firma.pulso(spec, pos, radius):
		return
	var tier := _tier(spec)
	var element := _element(spec)
	var n := VfxNode.new(0.9)
	n.fade_time = 0.45
	n.mine = spec != null and spec.mine
	_spawn(n, pos)
	if element == &"oscuridad":
		VfxElements.darken(n, maxf(3.0, 2.0 + 0.5 * tier), Vector3(0, 0.6, 0))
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
			&"electricidad":
				var zap := VfxRibbon.new(element, {&"core": 0.25, &"flow": 0.1})
				teeth.add_child(zap)
				zap.add(PackedVector3Array([Vector3.ZERO, Vector3(0.12, h * 0.5, -0.08), Vector3(-0.1, h, 0.07), Vector3(0.06, h * 1.6, 0)]), 0.08, 0.7)
				zap.position = p
			_:
				var prism := VfxLib.part(teeth, &"shard", VfxLib.mat("orb", {&"mode": 3}), element, Vector3(h * 0.16, h * 1.3, h * 0.16), p)
				prism.rotation.y = a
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
	var own := Firma.zona(spec)
	if own:
		return own
	var n := VfxNode.new()
	n.fade_time = 0.35
	VfxElements.seed_rng(23)
	VfxField._ring(n, &"gravedad", radius, 0.09, 0.06)
	VfxField.black_hole(n, n, radius, _tier(spec))
	n.glow(VfxLib.pal(&"gravedad")[1], 1.6 + 0.4 * _tier(spec), radius * 2.0 + 1.0, Vector3(0, 1.2, 0))
	return n

# ---------------- Escudos ----------------

## Escudo centrado en el pecho (el padre es el actor, spec.radius el radio).
static func shield(spec: SpellSpec) -> Node3D:
	var own := Firma.escudo(spec)
	if own:
		return own
	VfxElements.seed_rng(3)
	return VfxShield.new(_element(spec), spec.radius, _tier(spec), spec.modifier)

static func shield_hit(spec: SpellSpec, pos: Vector3) -> void:
	if Firma.golpe_escudo(spec, pos):
		return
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
static func shield_strength(node: Variant, ratio: float) -> void:
	if is_instance_valid(node) and node is VfxShield:
		(node as VfxShield).strength(ratio)
	elif is_instance_valid(node) and (node as Node).has_meta(&"fuerza"):
		((node as Node).get_meta(&"fuerza") as Callable).call(ratio)

static func shield_break(spec: SpellSpec, pos: Vector3) -> void:
	if Firma.rotura(spec, pos):
		return
	VfxField.shield_break(_spawn(VfxNode.new(1.3), pos), _element(spec), maxf(spec.radius * 0.75, 1.0))

# ---------------- Estados ----------------

## Efecto continuo de un estado; queda como hijo de `target`.
static func status_loop(id: StringName, target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := VfxNode.new()
	var body := VfxBody.of(target)
	body.hold(id, true)
	VfxWorld.status(n, id, body)
	target.add_child(n)
	return n

## Se fue el estado: la piel se limpia de a poco.
static func status_end(id: StringName, target: Node3D) -> void:
	if is_instance_valid(target) and target.has_node(^"estado_cuerpo"):
		VfxBody.of(target).hold(id, false)

## Un hechizo le pegó: la piel lo acusa con su elemento.
static func body_hit(element: StringName, target: Node3D) -> void:
	if is_instance_valid(target) and target.is_inside_tree():
		VfxBody.of(target).strike(element)

## Caparazón de hielo sobre un congelado; hijo de `target`.
static func freeze_shell(target: Node3D) -> Node3D:
	if not is_instance_valid(target):
		return null
	var n := VfxNode.new()
	var body := VfxBody.of(target)
	body.hold(&"congelado", true)
	VfxWorld.freeze(n, body.height)
	target.add_child(n)
	return n

static func shatter(pos: Vector3) -> void:
	var n := _spawn(VfxNode.new(1.2), pos)
	VfxElements.burst(n, &"hielo", 1.1, 2, false)
	VfxParticles.add(n, &"ice_bits", &"hielo", 1.8, 0.4, 1.5, true)
	# El caparazón se parte en lajas de verdad.
	var ice := EnemyFx.fade_near(EnemyFx.glow_material(Color(0.6, 0.85, 1.0), 1.0, 0.6))
	var core := EnemyFx.fade_near(EnemyFx.glow_material(Color(0.8, 0.95, 1.0), 1.6, 0.8))
	var base := floor_y(pos, 3.0)
	Rotos.soltar(n.get_parent(), &"hielo", Transform3D(Basis.from_scale(Vector3.ONE * 0.6), pos), ice, core,
		pos.y - 1.2 if is_nan(base) else base)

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
	# Un golpe de arma no junta un orbe en la palma (el físico lo dibujaba blanco, pegado a la cámara).
	if not is_instance_valid(parent) or (spec.role != "" and spec.physical):
		return null
	var n := VfxNode.new()
	var tier := _tier(spec)
	var element := _element(spec)
	var r := 0.035 + 0.005 * tier
	VfxElements.seed_rng(2)
	match element:
		&"fuego": # llama que sube de la palma
			for i in 5:
				var x := (i - 2) * r * 0.6
				VfxElements.flame(n, element, Vector3(x, 0, 0), Vector3(x * 4.0, 1, 0), r * 0.6, r * (3.6 - absf(i - 2) * 0.8), 2.2)
			VfxParticles.add(n, &"embers", element, 0.3, r, 0.4)
		&"hielo": # racimo de cristales que crece
			for i in 9:
				var a := TAU * i / 9.0
				var dir := Vector3(cos(a), sin(a), VfxElements.rf(-0.5, 0.5))
				VfxElements.shard(n, dir * r * 0.3, dir, r * 0.3, r * VfxElements.rf(1.3, 2.6))
			VfxParticles.add(n, &"glints", element, 0.4, r * 2.0, 0.6)
		&"electricidad": # arcos que saltan entre los dedos
			var rng := RandomNumberGenerator.new()
			VfxElements.bolts(n, element, 2.0, func(age: float) -> Array:
				rng.seed = int(age * 18.0) + 9
				var out: Array = []
				for i in 4:
					var a := rng.randf() * TAU
					var b := a + rng.randf_range(1.6, 3.6)
					out.append([Vector3(cos(a), sin(a), 0.0) * r * 1.8, Vector3(cos(b), sin(b), 0.0) * r * 2.4, r * 0.22])
				return out, 18.0, 1)
			VfxParticles.add(n, &"sparks", element, 0.3, r, 0.3, false, Vector3.ZERO, {"explosive": 0.0, "vel": Vector2(0.4, 1.2), "life": 0.3})
		&"oscuridad": # humo negro con dedos que se retuercen
			VfxElements.strands(n, element, 4, r * 0.6, func(i: int, t: float, age: float) -> Vector3:
				var a := TAU * i / 4.0 + t * 2.2 - age * 4.0
				var rad := r * (0.4 + 2.0 * sin(t * PI * 0.8))
				return Vector3(cos(a) * rad, r * (t * 3.2 - 0.6), sin(a) * rad))
			VfxParticles.add(n, &"dark_smoke", element, r * 5.0, r * 2.0, 0.6)
		&"arcano": # sellos girando
			for i in 2:
				var sig := VfxElements.sigil(n, element, r * (2.4 - i), Vector3(0, r * 1.6 * i, 0))
				VfxElements.spin(n, sig, Vector3.BACK, 2.5 - 6.0 * i)
			VfxParticles.add(n, &"glyphs", element, 0.3, r, 0.5)
		&"gravedad": # piedras en órbita alrededor de un punto negro
			VfxElements.orb(n, element, r * 0.7, 1.6)
			var belt := Node3D.new()
			n.add_child(belt)
			for i in 6:
				var a := TAU * i / 6.0
				VfxElements.rock(belt, element, r * VfxElements.rf(0.25, 0.5), Vector3(cos(a), 0.0, sin(a)) * r * 2.4, 1.4)
			belt.rotation = Vector3(0.45, 0, 0.25)
			VfxElements.spin(n, belt, belt.basis.y, 4.0)
			VfxParticles.add(n, &"inward", element, 0.4, r * 4.0, 0.5)
		_:
			VfxElements.core(n, element, r, tier)
	n.glow(VfxLib.pal(element)[1], 0.6 + 0.1 * tier, 2.5)
	parent.add_child(n)
	var mouth := parent.get_node_or_null(^"boca_conjuro") as Node3D
	if mouth:
		# Va pegado a la palma (la mano se mueve mientras carga); 12: después del viewmodel.
		n.process_priority = 12
		n.tracks.append(func(_age: float, _d: float) -> void:
			if not is_instance_valid(mouth) or not mouth.is_inside_tree():
				return
			var k := n.scale
			var cam := n.get_viewport().get_camera_3d()
			if cam:
				n.global_basis = cam.global_basis.orthonormalized()
			n.scale = k
			n.global_position = mouth.global_position + Vector3.UP * r)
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
	VfxLib.warmup_combat(parent)
	Art.residue(n,&"fuego",0.45,Vector3.UP)
	# Dibujar durante la carga los materiales reales de la barra equipada.
	var character := GameSession.character
	if character and character.hero_class != "":
		var seen := {}
		for key: StringName in character.loadout.values():
			var parts := String(key).split(".")
			if parts.size() != 3 or seen.has(key) or not parts[2].begins_with("cl_"):
				continue
			seen[key] = true
			var spell := SpellFactory.build(parts[0],parts[1],parts[2],GameSession.player_combatant())
			if Firma.tiene(spell):
				Firma.precalentar(spell, n)
			else:
				Art.attach(n,spell,"charge",0.3)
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
	for kind: StringName in [&"spectral", &"ribbon", &"swirl", &"distort", &"wing", &"crystal", &"orb"]:
		VfxLib.part(n, &"quad", VfxLib.mat(kind), &"arcano")
