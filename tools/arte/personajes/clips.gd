extends RefCounted
## Paso final de las animaciones de un humanoide, antes de guardar su biblioteca: lo llaman los generadores y reanimar.gd.

const Munecas := preload("res://tools/arte/personajes/munecas.gd")
const Andar := preload("res://tools/arte/personajes/andar.gd")
const EN_MANO := ["custodio", "esbirro_oseo"] ## el arma es parte de la malla de la mano
## Cuerpo -> capturas (mocap.py) para esperar, esperar b, charlar y trabajar.
const GENTE := {
	"anciana_ysra": ["espera_vieja", "espera_vieja", "charla_c", "corta"], "erudito": ["espera_vieja", "espera", "charla", "corta"],
	"sacerdote_orden": ["espera", "espera_vieja", "charla_c", "corta"], "herrero_bram": ["espera_fuerte", "espera_b", "charla", "martillo"],
	"guardia": ["espera_fuerte", "espera_fuerte", "charla_b", "corta"], "mercader_tobias": ["espera_b", "espera", "charla_b", "corta"],
	"aldeano": ["espera", "espera_b", "charla", "corta"], "tabernera_lio": ["espera_mujer", "espera", "charla_b", "corta"],
	"exploradora_nara": ["espera_b", "espera_mujer", "charla", "corta"], "aldeana": ["espera_mujer", "espera", "charla_b", "corta"],
	"maga_circulo": ["espera_mujer", "espera_vieja", "charla_c", "corta"], "ingeniera_liga": ["espera", "espera_b", "charla", "corta"],
}
## Cuánto de la postura original del torso y la cabeza se conserva: algunas capturas son caricaturas a propósito.
const CALMA := {"espera_vieja": 0.42, "espera": 0.4, "espera_fuerte": 0.85}
const ASIENTO := 0.5 ## alto de la silla del kit
const APOYO := {"guardia": "r", "anciana_ysra": "r"} ## lanza o bastón: va parado mientras camina
const PASO_VECINO := 1.6 ## m/s de Npc.WALK
## Montado: medio lomo del animal a la altura del pie, cuánto cuelga el pie bajo la cadera y cuánto va adelante.
const MONTURAS := {"caballo": [0.33, 0.70, 0.18], "buey": [0.60, 0.50, 0.26], "pantera": [0.30, 0.62, 0.14], "grifo": [0.38, 0.62, 0.16]}

static func terminar(id: String, lib: AnimationLibrary, skel: Skeleton3D) -> bool:
	if Munecas.hueso(skel, "handslot.r") < 0:
		return false
	if not lib.has_meta(&"munecas"):
		for c in lib.get_animation_list():
			var a := lib.get_animation(c)
			Munecas.corregir(a, c, skel, id in EN_MANO)
			a.optimize()
		lib.set_meta(&"munecas", true)
	if not GENTE.has(id) and id != "jugador" and lib.has_animation(&"idle") and not lib.has_meta(&"calma"):
		_estirar(lib.get_animation(&"idle"), 1.7) # en guardia, sin rebotar
		lib.set_meta(&"calma", true)
	if lib.has_animation(&"talk") or id == "jugador":
		_andar(id, lib, skel)
	return true

static func _andar(id: String, lib: AnimationLibrary, skel: Skeleton3D) -> void:
	var quieto := lib.get_animation(&"idle")
	skel.set_meta(&"ruta", str(quieto.track_get_path(0)).get_slice(":", 0))
	# Cómo queda lo que lleva en la mano estando quieto: respecto de la palma, y en el mundo.
	skel.reset_bone_poses()
	for t in quieto.get_track_count():
		if quieto.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			skel.set_bone_pose_rotation(skel.find_bone(quieto.track_get_path(t).get_concatenated_subnames()), quieto.rotation_track_interpolate(t, 0.0))
	var mango := {}
	var parado := {}
	for l: String in ["l", "r"]:
		var mano := Munecas._pose(skel, Munecas.hueso(skel, "hand." + l)).basis.orthonormalized()
		parado[l] = Munecas._pose(skel, Munecas.hueso(skel, "handslot." + l)).basis.orthonormalized()
		mango[l] = mano.inverse() * (parado[l] as Basis)
	skel.set_meta(&"mango", mango)
	skel.set_meta(&"parado", parado)
	skel.reset_bone_poses()
	var andar := Andar.new(skel)
	if id == "jugador":
		_poner(lib, &"walk", andar.camina(1.0))
		_poner(lib, &"run", andar.corre(0.7))
		_poner(lib, &"jump", andar.salta())
		for m: String in MONTURAS:
			_poner(lib, StringName("montado_" + m), andar.monta(MONTURAS[m][0], MONTURAS[m][1], MONTURAS[m][2]))
			_poner(lib, StringName("galope_" + m), andar.monta(MONTURAS[m][0], MONTURAS[m][1], MONTURAS[m][2], 1.0, 0.6))
		if lib.has_animation(&"montado"):
			lib.remove_animation(&"montado")
		_poner(lib, &"idle", andar.captura("espera_fuerte", "", 0.0, 0.0, 0.7))
	else:
		var lado: String = APOYO.get(id, "")
		_poner(lib, &"walk", andar.camina(Andar.CAMINA * andar.escala() / PASO_VECINO, lado))
		if GENTE.has(id):
			var g: Array = GENTE[id]
			_poner(lib, &"idle", andar.captura(g[0], lado, 0.0, 0.05, CALMA.get(g[0], 1.0)))
			_poner(lib, &"idle_b", andar.captura(g[1], lado, 0.0, 0.05, CALMA.get(g[1], 1.0)))
			_poner(lib, &"talk", andar.captura(g[2], lado, 0.0, 0.04))
			_poner(lib, &"work", andar.captura(g[3], lado, 0.0, 0.0))
			_poner(lib, &"sit", andar.captura("sentado", lado, ASIENTO, 0.0))
			_poner(lib, &"afraid", andar.captura("susto"))
	for m: StringName in [&"ruta", &"mango", &"parado"]:
		skel.remove_meta(m)

static func _poner(lib: AnimationLibrary, nombre: StringName, a: Animation) -> void:
	if lib.has_animation(nombre):
		lib.remove_animation(nombre)
	a.optimize()
	lib.add_animation(nombre, a)

## La misma animación, más lenta.
static func _estirar(a: Animation, k: float) -> void:
	a.length *= k
	for t in a.get_track_count():
		for i in range(a.track_get_key_count(t) - 1, -1, -1):
			a.track_set_key_time(t, i, a.track_get_key_time(t, i) * k)
