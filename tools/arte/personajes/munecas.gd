extends RefCounted
## Último paso de TODA animación humanoide (vecinos, jugador y enemigos): lo llama criaturas/godot_build.gd al guardar cada clip.
## Los clips de KayKit son para muñecos sin antebrazo y quiebran la muñeca 40-60° aun quietos. Acá el brazo se arma desde
## el hombro con el codo abajo, la mano sigue al antebrazo y lo que sostiene conserva su dirección.

const TOPE := deg_to_rad(17.0) ## la muñeca nunca pasa de esto
const BLANDO := deg_to_rad(34.0) ## cuánto tarda en llegar al tope
const GIRO := deg_to_rad(55.0) ## torsión máxima entre antebrazo y mano
const MANGO := deg_to_rad(38.0) ## cuánto puede correrse lo que lleva respecto de la palma
const CODO := 0.8 ## cuánto se acerca el codo a su lugar natural
const PASO := 1.0 / 30.0
## Tirado en el piso o saliendo de la tierra no hay "abajo" para el codo.
const SIN_CODO: Array[StringName] = [&"death", &"spawn"]

static func hueso(skel: Skeleton3D, n: String) -> int:
	var i := skel.find_bone(n)
	return i if i >= 0 else skel.find_bone(n.replace(".", "_"))

## `en_mano`: el arma es parte de la malla de la mano (esqueleto, Custodio): la muñeca cede un poco más para no torcer el golpe.
static func corregir(a: Animation, nombre: StringName, skel: Skeleton3D, en_mano := false) -> void:
	var lados: Array[Dictionary] = []
	for l: String in ["r", "l"]:
		var d := {}
		for h: String in ["upperarm", "lowerarm", "wrist", "hand", "handslot"]:
			d[h] = hueso(skel, "%s.%s" % [h, l])
			if d[h] < 0:
				return
		d["afuera"] = signf(skel.get_bone_global_rest(d.hand).origin.x)
		d["tope"] = deg_to_rad(26.0) if en_mano and l == "r" else TOPE
		lados.append(d)
	var pistas: Dictionary[int, int] = {} ## hueso -> pista de rotación
	var lugares: Dictionary[int, int] = {}
	for t in a.get_track_count():
		var b := skel.find_bone(a.track_get_path(t).get_concatenated_subnames())
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			pistas[b] = t
		elif a.track_get_type(t) == Animation.TYPE_POSITION_3D:
			lugares[b] = t
	var n := maxi(2, roundi(a.length / PASO) + 1)
	var claves: Dictionary[int, Array] = {}
	for d in lados:
		for h: String in ["upperarm", "wrist", "hand", "handslot"]:
			claves[d[h]] = []
	for k in n:
		var at := a.length * k / (n - 1)
		skel.reset_bone_poses()
		for b in pistas:
			skel.set_bone_pose_rotation(b, a.rotation_track_interpolate(pistas[b], at))
		for b in lugares:
			skel.set_bone_pose_position(b, a.position_track_interpolate(lugares[b], at))
		for d in lados:
			_brazo(skel, d, nombre)
			for h: String in ["upperarm", "wrist", "hand", "handslot"]:
				claves[d[h]].append(skel.get_bone_pose_rotation(d[h]))
	for b in claves:
		var ruta := NodePath("%s:%s" % [str(a.track_get_path(pistas.values()[0])).get_slice(":", 0), skel.get_bone_name(b)])
		if pistas.has(b):
			a.remove_track(pistas[b])
			for otro in pistas:
				if pistas[otro] > pistas[b]:
					pistas[otro] -= 1
			pistas.erase(b)
		var t := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(t, ruta)
		for k in n:
			a.rotation_track_insert_key(t, a.length * k / (n - 1), claves[b][k])
	skel.reset_bone_poses()

static func _brazo(skel: Skeleton3D, d: Dictionary, nombre: StringName) -> void:
	var hombro := _pose(skel, d.upperarm)
	var codo := _pose(skel, d.lowerarm)
	var mano := _pose(skel, d.hand)
	var agarre := _pose(skel, d.handslot)
	# 1. El codo gira alrededor de la línea hombro-mano (la mano no se mueve) hasta quedar abajo, un poco atrás y afuera.
	var eje := (mano.origin - hombro.origin).normalized()
	var ahora := (codo.origin - hombro.origin).slide(eje)
	var meta := Vector3(0.45 * float(d.afuera), -1.0, 0.55).slide(eje)
	if ahora.length() > 0.012 and meta.length() > 0.05 and nombre not in SIN_CODO:
		var w := CODO * smoothstep(0.05, 0.35, meta.length()) * smoothstep(0.012, 0.05, ahora.length()) * (1.0 - smoothstep(0.2, 0.7, eje.y))
		var giro := Basis(eje, ahora.signed_angle_to(meta, eje) * w)
		_girar(skel, d.upperarm, giro * hombro.basis)
	# 2. La mano sigue al antebrazo.
	codo = _pose(skel, d.lowerarm)
	var ante := (mano.origin - codo.origin).normalized()
	var palma := (agarre.origin - mano.origin).normalized()
	var quiebre := palma.angle_to(ante)
	var nueva := mano.basis.orthonormalized()
	if quiebre > 0.001:
		var deja := float(d.tope) * tanh(quiebre / BLANDO)
		nueva = Basis(palma.cross(ante).normalized(), quiebre - deja) * nueva
	# 3. Ni se retuerce: la torsión respecto del antebrazo también tiene límite, y la reparte la muñeca.
	var delta_ante := codo.basis.orthonormalized() * skel.get_bone_global_rest(d.lowerarm).basis.orthonormalized().inverse()
	var delta_mano := nueva * skel.get_bone_global_rest(d.hand).basis.orthonormalized().inverse()
	var rel := (delta_mano * delta_ante.inverse()).get_rotation_quaternion()
	var tuerce := 2.0 * atan2(Vector3(rel.x, rel.y, rel.z).dot(ante), rel.w)
	tuerce = wrapf(tuerce, -PI, PI)
	if absf(tuerce) > GIRO:
		nueva = Basis(ante, signf(tuerce) * GIRO - tuerce) * nueva
		delta_mano = nueva * skel.get_bone_global_rest(d.hand).basis.orthonormalized().inverse()
	var medio := Basis(delta_ante.get_rotation_quaternion().slerp(delta_mano.get_rotation_quaternion(), 0.5))
	_girar(skel, d.wrist, medio * skel.get_bone_global_rest(d.wrist).basis.orthonormalized())
	_girar(skel, d.hand, nueva)
	# 4. Lo que lleva apunta como antes: la mano se acomoda sobre el mango.
	var sigue := (nueva * mano.basis.orthonormalized().inverse() * agarre.basis.orthonormalized()).get_rotation_quaternion()
	var antes := agarre.basis.get_rotation_quaternion()
	var corre := sigue.angle_to(antes)
	_girar(skel, d.handslot, Basis(sigue.slerp(antes, minf(1.0, MANGO / maxf(corre, 0.001)))))

## Orientación global de un hueso -> su pose.
static func _girar(skel: Skeleton3D, b: int, global: Basis) -> void:
	var padre := _pose(skel, skel.get_bone_parent(b)).basis.orthonormalized()
	skel.set_bone_pose_rotation(b, (padre.inverse() * global.orthonormalized()).get_rotation_quaternion())

## A mano: el esqueleto no recalcula sus globales si no está en un árbol andando (así corren los generadores).
static func _pose(skel: Skeleton3D, b: int) -> Transform3D:
	var g := skel.get_bone_pose(b)
	var p := skel.get_bone_parent(b)
	while p >= 0:
		g = skel.get_bone_pose(p) * g
		p = skel.get_bone_parent(p)
	return g
