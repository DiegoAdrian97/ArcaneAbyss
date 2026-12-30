class_name Rotos
## Suelta una pieza partida (tools/arte/roturas.py) como escombros: física simple y tope global (EnemyFx.CHUNKS_MAX).

static var _mats := {}

## Trozos de una clase: [[malla, posición en la pieza]].
static func trozos(clase: StringName) -> Array:
	var libro := Piezas.libro(Piezas.ROTOS)
	var prefijo := String(clase) + "_"
	var out: Array = []
	for nombre: StringName in libro:
		if String(nombre).begins_with(prefijo):
			out.append(libro[nombre])
	return out

static func mate(color: Color, rugoso := 0.9, brillo := 0.0, set_name := "piedra_partida") -> StandardMaterial3D:
	var clave := "%s/%.2f/%.2f/%s" % [color.to_html(), rugoso, brillo, set_name]
	if not _mats.has(clave):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = rugoso
		if brillo > 0.0:
			m.emission_enabled = true
			m.emission = color
			m.emission_energy_multiplier = brillo
		MaterialLibrary.relieve(m, set_name, true)
		_mats[clave] = EnemyFx.fade_near(m)
	return _mats[clave]

## Cuántos entran todavía bajo el tope.
static func lugar(holder: Node) -> int:
	return EnemyFx.CHUNKS_MAX - holder.get_tree().get_node_count_in_group(&"escombros")

static func pedazo(holder: Node, malla: Mesh, exterior: Material, interior: Material, donde: Vector3, base: Basis, escala: float, piso: float, vel: Vector3) -> void:
	var c := EnemyFx.take_cached(holder, &"chunk") as EnemyFx.Chunk
	var nuevo := c == null
	if nuevo:
		c = EnemyFx.Chunk.new()
	c.life = 2.6
	c.mesh = malla
	c.add_to_group(&"escombros")
	for i in malla.get_surface_count():
		c.set_surface_override_material(i, interior if MaterialLibrary._surface_name(malla, i) == &"interior" else exterior)
	c.basis = base.orthonormalized()
	c.scale = Vector3.ONE * escala
	c.floor_y = piso
	c.velocity = vel
	c.spin = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
	if nuevo:
		holder.add_child(c)
	c.global_position = donde
	c.reset_physics_interpolation()

## `xform`: dónde estaba la pieza entera (escala pareja). Devuelve cuántos trozos soltó.
static func soltar(holder: Node, clase: StringName, xform: Transform3D, exterior: Material, interior: Material, piso: float, empuje := Vector3.ZERO) -> int:
	if not holder or not holder.is_inside_tree():
		return 0
	var lista := trozos(clase)
	var n := clampi(lugar(holder), 0, lista.size())
	var escala := xform.basis.x.length()
	for i in n:
		var t: Array = lista[i]
		var donde: Vector3 = xform * (t[1] as Vector3)
		var fuera := (donde - xform.origin).slide(Vector3.UP).normalized()
		pedazo(holder, t[0], exterior, interior, donde, xform.basis, escala, piso + 0.08 * escala,
			empuje + fuera * randf_range(0.8, 2.6) + Vector3.UP * randf_range(0.5, 2.8))
	return n

## Anota en el visual de algo rompible en qué se parte.
static func marcar(visual: Node3D, clase: StringName, exterior: Material, interior: Material, en := Vector3.ZERO, escala := 1.0) -> void:
	visual.set_meta(&"rotura", [clase, exterior, interior, en, escala])

static func romper(visual: Node3D) -> int:
	if not is_instance_valid(visual) or not visual.is_inside_tree() or not visual.has_meta(&"rotura"):
		return 0
	var r: Array = visual.get_meta(&"rotura")
	var piso := visual.global_position.y
	var cuerpo := visual.get_parent() as Node3D
	if cuerpo:
		piso = cuerpo.global_position.y
	var xf := visual.global_transform * Transform3D(Basis.from_scale(Vector3.ONE * float(r[4])), r[3])
	visual.hide()
	return soltar(EnemyFx.root_of(cuerpo if cuerpo else visual), r[0], xf, r[1], r[2], piso)
