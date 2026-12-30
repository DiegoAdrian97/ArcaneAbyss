extends RefCounted
## La montura de otro jugador: viaja con la postura y se dibuja igual que en su pantalla.

## Lo que se manda: [] sin animal a la vista; montado o suelto: [id, montado, animal, jinete (respecto del animal), clip, momento, ritmo, al galope, gesto, mirada].
static func state(player: Player) -> Array:
	var riding := player.riding
	if riding == null:
		return []
	var up := riding.active()
	var look: MountLook = riding.look if up else (riding.actor.look if is_instance_valid(riding.actor) and riding.actor.visible else null)
	if not is_instance_valid(look) or not look.is_inside_tree() or look.anim == null:
		return []
	# El del modelo y no el del cuerpo: en primera persona el modelo va corrido hacia atrás.
	var seat := look.global_transform.affine_inverse() * player.body.model_transform() if up else Transform3D.IDENTITY
	var clip := String(look.anim.current_animation)
	return [String(look.id if up else riding.actor.id), up, look.global_transform, seat, clip,
		look.anim.current_animation_position if clip != "" else 0.0, look.anim.get_playing_speed(),
		up and player.body.galloping(), String(look.acting()), look.gaze]

static func valid(m: Variant) -> bool:
	if not m is Array:
		return false
	if m.is_empty():
		return true
	if m.size() != 10 or not (m[0] is String and m[1] is bool and m[2] is Transform3D and m[3] is Transform3D and m[4] is String and m[5] is float and m[6] is float and m[7] is bool and m[8] is String and m[9] is float):
		return false
	for xf: Transform3D in [m[2], m[3]]:
		if not xf.is_finite() or not xf.basis.is_equal_approx(xf.basis.orthonormalized()) or xf.basis.determinant() < 0 or xf.origin.length() > 100000:
			return false
	return StringName(m[0]) in Mounts.IDS and m[3].origin.length() < 6.0 and m[4].length() <= 32 and m[8].length() <= 32 \
		and is_finite(m[5]) and is_finite(m[6]) and absf(m[6]) <= 10.0 and is_finite(m[9])

## Pone o saca el animal de `body`. Devuelve true si va montado: entonces el cuerpo lo ubica la montura y no la postura.
static func show(body: PlayerBody, m: Array, delta: float) -> bool:
	var look: MountLook = body.get_meta("mount") if body.has_meta("mount") else null
	if look and (m.is_empty() or String(look.id) != m[0]):
		body.remove_meta("mount")
		look.queue_free()
		look = null
	var up: bool = not m.is_empty() and m[1]
	if body.reins and not up:
		body.reins = false
		body.rotation = Vector3(0, body.rotation.y, 0)
	if m.is_empty():
		return false
	var goal: Transform3D = m[2]
	if not look:
		look = MountLook.make(StringName(m[0]))
		look.top_level = true
		look.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		body.add_child(look) # se va junto con el cuerpo
		look.global_transform = goal
		body.set_meta("mount", look)
	var weight := 1.0 - exp(-18.0 * delta)
	look.global_transform = goal if look.global_position.distance_to(goal.origin) > 6 else look.global_transform.orthonormalized().interpolate_with(goal, weight)
	if look.has(m[4]):
		if look.anim.current_animation != m[4]:
			look.anim.play(m[4], 0.2)
			look.anim.seek(m[5])
		look.anim.speed_scale = m[6]
		var clip := look.anim.get_animation(m[4])
		var drift: float = look.anim.current_animation_position - m[5]
		if clip.loop_mode != Animation.LOOP_NONE: # al dar la vuelta no hay que volver atrás
			drift = wrapf(drift, -clip.length * 0.5, clip.length * 0.5)
		if absf(drift) > 0.2:
			look.anim.seek(m[5])
	look.gaze = m[9]
	var act := StringName(m[8])
	if act != &"":
		look.act(act, 0.2)
	if act != body.get_meta("act", &""):
		body.set_meta("act", act)
		if act in [&"land", &"brake"] and body.is_inside_tree():
			EnemyFx.impact(body, look.global_position + Vector3.UP * 0.1, Vector3.UP, &"tierra", true)
	if not up:
		if body.has_meta("seat"):
			body.remove_meta("seat")
		look.drop_reins()
		return false
	var seat: Transform3D = m[3]
	if body.reins:
		seat = (body.get_meta("seat", seat) as Transform3D).orthonormalized().interpolate_with(seat, weight)
	body.set_meta("seat", seat)
	body.reins = true
	body.global_transform = look.global_transform * seat
	body.ride(look.id, m[7], look.cycle() if look.anim and look.anim.current_animation == "run" else -1.0)
	body.advance(delta)
	look.reins(body.grip(1), body.grip(0))
	return true
