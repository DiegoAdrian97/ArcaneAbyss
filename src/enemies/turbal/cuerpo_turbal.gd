extends Node3D
## Cuerpos de las criaturas del Turbal Hondo (Pantano de las Almas). Se arman en Godot, pieza por pieza, al instanciar la
## escena: cada especie es una jerarquía de articulaciones con piezas propias y sus animaciones salen de la misma receta.
## Materiales PBR (albedo, normal y ORM de assets/textures/pbr) con tinte de cada especie; geometría y animación compartidas
## entre las criaturas de la misma especie, nunca la pose.

const PBR := "res://assets/textures/pbr/%s_%s.png"
## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia]
const MATERIALES := {
	"momio_piel": ["cuero", "6b4428", 0.78, 2.6, 1.0], "momio_costra": ["barro", "3a2818", 0.95, 1.8, 1.0],
	"cuerda": ["tela", "7d6a45", 0.9, 5.0, 1.0], "estaca": ["madera_viga", "5a4632", 0.85, 3.0, 1.0],
	"caparazon": ["piel_bicho", "2f2a1d", 0.42, 2.2, 1.0], "vientre": ["piel_bicho", "6a5a38", 0.7, 3.0, 1.0],
	"pala": ["hueso", "8f7d5a", 0.55, 3.0, 1.0], "pata": ["piel_bicho", "1f1b14", 0.5, 4.0, 1.0],
	"cera": ["cera", "efdcae", 0.35, 3.0, 1.0], "torax": ["piel_bicho", "2d4a3c", 0.38, 3.0, 1.0],
	"ala": ["membrana", "c2e0d0", 0.25, 1.4, 0.55],
	"sapo_piel": ["piel_bicho", "57663a", 0.6, 2.4, 1.0], "sapo_vientre": ["cuero", "b5a56a", 0.7, 3.0, 1.0],
	"verruga": ["piel_bicho", "7f7a3a", 0.5, 6.0, 1.0],
	"anguila_piel": ["cuero", "26352c", 0.32, 2.2, 1.0], "lodo": ["barro", "2e2418", 0.98, 1.4, 1.0],
	"aleta": ["membrana", "3d4a3a", 0.4, 2.0, 1.0], "diente": ["colmillo", "d9ceb0", 0.4, 6.0, 1.0],
	"junco": ["paja", "7c7f45", 0.82, 3.2, 1.0], "junco_seco": ["paja", "9c8a52", 0.85, 3.6, 1.0],
	"guadana": ["corteza_muerta", "4f5434", 0.7, 3.0, 1.0],
}
## clave -> [color, energía]
const BRILLOS := {"ambar": ["ffb347", 3.2], "llama": ["ff7a1c", 6.0], "ojo_verde": ["b8ff5a", 3.5], "vejiga": ["d6f06a", 1.6],
	"garganta": ["ff4a2a", 2.2], "blanco": ["eaf6ff", 3.0], "esporas": ["9effc8", 2.5]}

@export var especie: StringName

static var _mallas: Dictionary = {} ## clave -> Mesh
static var _mats: Dictionary = {} ## clave -> Material
static var _libros: Dictionary = {} ## especie -> AnimationLibrary
static var _recetas: Dictionary = {} ## especie -> Array de piezas

var _hecho := false
var _rutas: Dictionary = {} ## articulación -> ruta desde la raíz de la escena
var _reposo: Dictionary = {} ## articulación -> Transform3D


func _notification(what: int) -> void:
	if what == NOTIFICATION_SCENE_INSTANTIATED:
		armar()


func _ready() -> void:
	armar()


func armar() -> void:
	if _hecho or especie == &"":
		return
	_hecho = true
	set_meta(&"cuerpo_nuevo", true)
	set_meta(&"cuerpo_regional", true)
	var piezas := receta(especie)
	var nodos: Dictionary = {"": self}
	for pz: Dictionary in piezas:
		var art := Node3D.new()
		art.name = pz.n
		art.position = pz.at
		art.rotation_degrees = pz.rot
		(nodos[pz.p] as Node3D).add_child(art)
		nodos[pz.n] = art
		_rutas[pz.n] = String(pz.n) if pz.p == "" else "%s/%s" % [_rutas[pz.p], pz.n]
		_reposo[pz.n] = art.transform
		if pz.m != "":
			var mi := MeshInstance3D.new()
			mi.name = pz.get("nombre", "%s_malla" % pz.n)
			mi.mesh = _malla(pz.m, pz.s)
			mi.position = pz.off
			mi.rotation_degrees = pz.mrot
			mi.scale = pz.esc
			mi.material_override = _material(pz.mat)
			mi.visible = not pz.get("oculta", false)
			art.add_child(mi)
	var player := get_node_or_null(^"AnimationPlayer") as AnimationPlayer
	if player == null:
		player = AnimationPlayer.new()
		player.name = "AnimationPlayer"
		add_child(player)
	if not player.has_animation_library(&""):
		player.add_animation_library(&"", _libro())
	if player.has_animation(&"idle"):
		player.play(&"idle")


# --- Piezas ---

## Una articulación con su pieza: `m` caja|esfera|capsula|cono|toro|prisma (vacío: solo articulación).
static func _pz(lista: Array, n: String, p: String, at: Vector3, rot := Vector3.ZERO, m := "", s := [], mat := "",
		off := Vector3.ZERO, mrot := Vector3.ZERO, esc := Vector3.ONE, extra := {}) -> void:
	var d := {"n": n, "p": p, "at": at, "rot": rot, "m": m, "s": s, "mat": mat, "off": off, "mrot": mrot, "esc": esc}
	d.merge(extra)
	lista.append(d)


static func _malla(kind: String, s: Array) -> Mesh:
	var key := "%s%s" % [kind, s]
	if _mallas.has(key):
		return _mallas[key]
	var m: PrimitiveMesh
	match kind:
		"caja":
			var b := BoxMesh.new()
			b.size = Vector3(s[0], s[1], s[2])
			m = b
		"esfera":
			var e := SphereMesh.new()
			e.radius = s[0]
			e.height = s[1] if s.size() > 1 else s[0] * 2.0
			e.radial_segments = 24
			e.rings = 12
			m = e
		"capsula":
			var c := CapsuleMesh.new()
			c.radius = s[0]
			c.height = maxf(s[1], s[0] * 2.0)
			c.radial_segments = 16
			c.rings = 6
			m = c
		"cono":
			var y := CylinderMesh.new()
			y.bottom_radius = s[0]
			y.top_radius = s[1]
			y.height = s[2]
			y.radial_segments = int(s[3]) if s.size() > 3 else 12
			y.rings = 1
			m = y
		"toro":
			var t := TorusMesh.new()
			t.inner_radius = s[0]
			t.outer_radius = s[1]
			t.rings = 20
			t.ring_segments = 8
			m = t
		_:
			var pr := PrismMesh.new()
			pr.size = Vector3(s[0], s[1], s[2])
			pr.left_to_right = s[3] if s.size() > 3 else 0.5
			m = pr
	_mallas[key] = m
	return m


static func _material(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.resource_name = "turbal_" + key
	if BRILLOS.has(key):
		var b: Array = BRILLOS[key]
		m.albedo_color = Color(String(b[0]))
		m.emission_enabled = true
		m.emission = Color(String(b[0]))
		m.emission_energy_multiplier = b[1]
		m.roughness = 0.4
	else:
		var d: Array = MATERIALES[key]
		m.albedo_color = Color(String(d[1]))
		m.roughness = d[2]
		var albedo := PBR % [d[0], "albedo"]
		if ResourceLoader.exists(albedo):
			m.albedo_texture = load(albedo)
		MaterialLibrary.relieve(m, String(d[0]))
		m.normal_scale = 1.2
		m.uv1_triplanar = true
		m.uv1_triplanar_sharpness = 2.0
		m.uv1_scale = Vector3.ONE * float(d[3])
		if float(d[4]) < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			m.albedo_color.a = d[4]
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.rim_enabled = true
			m.rim = 0.6
	_mats[key] = m
	return m


static func receta(id: StringName) -> Array:
	if not _recetas.has(id):
		var l: Array = []
		match id:
			&"momio_turba": _momio(l)
			&"cavaturba": _escarabajo(l)
			&"libelula_cirio": _libelula(l)
			&"sapo_vejiga": _sapo(l)
			&"anguila_lodo": _anguila(l)
			&"tejedor_juncos": _tejedor(l)
		_recetas[id] = l
	return _recetas[id]


## Ahogado que la turba guardó entero: cuero curtido, la soga todavía al cuello y la estaca con que lo clavaron.
static func _momio(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cadera", "raiz", Vector3(0, 0.95, 0), Vector3.ZERO, "esfera", [0.17, 0.26], "momio_piel", Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(1.3, 1, 0.9))
	_pz(l, "torso", "cadera", Vector3(0, 0.1, 0), Vector3(-20, 0, 4), "capsula", [0.19, 0.64], "momio_piel", Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.15, 1, 0.78))
	_pz(l, "costillas", "torso", Vector3(0, 0.3, -0.12), Vector3(0, 0, 0), "toro", [0.13, 0.17], "momio_costra", Vector3.ZERO, Vector3(90, 0, 0), Vector3(1.1, 1, 0.5))
	_pz(l, "costra_a", "torso", Vector3(0.12, 0.48, 0.1), Vector3(10, 30, 0), "esfera", [0.14, 0.18], "momio_costra", Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 0.8, 1))
	_pz(l, "costra_b", "torso", Vector3(-0.1, 0.18, 0.13), Vector3(0, -20, 10), "esfera", [0.11, 0.16], "momio_costra")
	_pz(l, "estaca", "torso", Vector3(-0.06, 0.36, 0.0), Vector3(-25, 0, -35), "cono", [0.035, 0.012, 1.0, 6], "estaca")
	_pz(l, "cuello", "torso", Vector3(0, 0.6, -0.03), Vector3(-15, 0, 0), "capsula", [0.06, 0.18], "momio_piel", Vector3(0, 0.06, 0))
	_pz(l, "soga", "cuello", Vector3(0, 0.06, 0), Vector3(12, 0, 0), "toro", [0.065, 0.095], "cuerda")
	_pz(l, "soga_cabo", "soga", Vector3(0.02, -0.02, 0.09), Vector3(18, 0, 0), "cono", [0.016, 0.01, 0.42, 6], "cuerda", Vector3(0, -0.21, 0))
	_pz(l, "cabeza", "cuello", Vector3(0, 0.14, 0), Vector3(12, 0, -8), "esfera", [0.12, 0.28], "momio_piel", Vector3(0, 0.1, -0.01), Vector3.ZERO, Vector3(0.9, 1.05, 1))
	_pz(l, "mandibula", "cabeza", Vector3(0, 0.02, -0.06), Vector3(14, 0, 0), "caja", [0.13, 0.05, 0.12], "momio_piel", Vector3(0, -0.02, -0.03))
	_pz(l, "ojo_i", "cabeza", Vector3(-0.045, 0.12, -0.11), Vector3.ZERO, "esfera", [0.018], "ambar")
	_pz(l, "ojo_d", "cabeza", Vector3(0.045, 0.12, -0.11), Vector3.ZERO, "esfera", [0.014], "ambar")
	_pz(l, "corona", "cabeza", Vector3(0, 0.27, 0), Vector3(-8, 0, 0), "toro", [0.11, 0.14], "esporas", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.5, 1), {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "hombro_" + s, "torso", Vector3(0.24 * lado, 0.52, 0), Vector3(8, 0, 12 * lado), "esfera", [0.07], "momio_piel")
		_pz(l, "brazo_" + s, "hombro_" + s, Vector3(0, -0.02, 0), Vector3(10, 0, 6 * lado), "capsula", [0.055, 0.4], "momio_piel", Vector3(0, -0.2, 0))
		_pz(l, "antebrazo_" + s, "brazo_" + s, Vector3(0, -0.4, 0), Vector3(-30, 0, 0), "capsula", [0.045, 0.38], "momio_piel", Vector3(0, -0.19, 0))
		_pz(l, "mano_" + s, "antebrazo_" + s, Vector3(0, -0.38, 0), Vector3(0, 0, 0), "caja", [0.08, 0.13, 0.035], "momio_piel", Vector3(0, -0.07, 0))
		for f in 3:
			_pz(l, "dedo_%s%d" % [s, f], "mano_" + s, Vector3((f - 1) * 0.025, -0.13, 0), Vector3(-15 - f * 6, 0, 0), "cono", [0.011, 0.005, 0.11, 5], "momio_piel", Vector3(0, -0.055, 0))
		_pz(l, "muslo_" + s, "cadera", Vector3(0.1 * lado, -0.02, 0), Vector3(6, 0, 2 * lado), "capsula", [0.075, 0.46], "momio_piel", Vector3(0, -0.23, 0))
		_pz(l, "rodilla_" + s, "muslo_" + s, Vector3(0, -0.46, 0), Vector3(-12, 0, 0), "capsula", [0.06, 0.44], "momio_piel", Vector3(0, -0.22, 0))
		_pz(l, "pie_" + s, "rodilla_" + s, Vector3(0, -0.44, 0), Vector3(6, 0, 0), "caja", [0.09, 0.06, 0.22], "momio_costra", Vector3(0, -0.02, -0.05))


## Escarabajo del tamaño de un carro que corta turba con la pala de la frente y la amasa en bolas.
static func _escarabajo(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cuerpo", "raiz", Vector3(0, 0.62, 0), Vector3.ZERO, "esfera", [0.55, 0.8], "caparazon", Vector3(0, 0.08, 0.12), Vector3.ZERO, Vector3(1.0, 0.85, 1.35))
	_pz(l, "vientre", "cuerpo", Vector3(0, -0.12, 0.08), Vector3.ZERO, "esfera", [0.46, 0.5], "vientre", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.7, 1.4))
	_pz(l, "sutura", "cuerpo", Vector3(0, 0.42, 0.12), Vector3.ZERO, "caja", [0.04, 0.06, 1.25], "pata")
	for i in 3:
		_pz(l, "cresta_%d" % i, "cuerpo", Vector3(0, 0.38 - abs(i - 1) * 0.05, -0.25 + i * 0.36), Vector3(90, 0, 0), "toro", [0.42, 0.47], "pata", Vector3.ZERO, Vector3.ZERO, Vector3(1.05, 1, 0.6))
	_pz(l, "pronoto", "cuerpo", Vector3(0, 0.05, -0.58), Vector3(-12, 0, 0), "esfera", [0.34, 0.42], "caparazon", Vector3.ZERO, Vector3.ZERO, Vector3(1.15, 0.85, 0.8))
	_pz(l, "cabeza", "pronoto", Vector3(0, -0.06, -0.28), Vector3.ZERO, "esfera", [0.2, 0.28], "caparazon", Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 0.85, 1.0))
	_pz(l, "pala", "cabeza", Vector3(0, 0.08, -0.14), Vector3(-30, 0, 0), "caja", [0.46, 0.045, 0.36], "pala", Vector3(0, 0, -0.17))
	_pz(l, "cuerno", "pala", Vector3(0, 0.02, -0.12), Vector3(-55, 0, 0), "cono", [0.05, 0.008, 0.38, 8], "pala", Vector3(0, 0.19, 0))
	_pz(l, "ojo_i", "cabeza", Vector3(-0.15, 0.04, -0.1), Vector3.ZERO, "esfera", [0.035], "ambar")
	_pz(l, "ojo_d", "cabeza", Vector3(0.15, 0.04, -0.1), Vector3.ZERO, "esfera", [0.035], "ambar")
	_pz(l, "esporas", "cuerpo", Vector3(0, 0.46, 0.1), Vector3.ZERO, "toro", [0.3, 0.38], "esporas", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.4, 1.4), {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "mandibula_" + s, "cabeza", Vector3(0.09 * lado, -0.08, -0.16), Vector3(0, -25 * lado, 0), "prisma", [0.05, 0.04, 0.2], "pata", Vector3(0, 0, -0.08), Vector3(90, 0, 0))
		for k in 3:
			var n := "pata_%s%d" % [s, k]
			_pz(l, n, "cuerpo", Vector3(0.42 * lado, -0.12, -0.34 + k * 0.36), Vector3(0, (k - 1) * 22 * lado, -58 * lado), "cono", [0.05, 0.035, 0.46, 8], "pata", Vector3(0, -0.23, 0))
			_pz(l, n + "_b", n, Vector3(0, -0.46, 0), Vector3(0, 0, 52 * lado), "cono", [0.032, 0.012, 0.5, 8], "pata", Vector3(0, -0.25, 0))


## Libélula grande como un perro: la cola es un cirio de cera que gotea encendido.
static func _libelula(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cuerpo", "raiz", Vector3(0, 1.4, 0), Vector3.ZERO, "capsula", [0.15, 0.5], "torax", Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 1, 0.95))
	_pz(l, "cabeza", "cuerpo", Vector3(0, 0.03, -0.32), Vector3.ZERO, "esfera", [0.12, 0.2], "torax")
	_pz(l, "ojo_i", "cabeza", Vector3(-0.09, 0.03, -0.04), Vector3.ZERO, "esfera", [0.085, 0.15], "ojo_verde")
	_pz(l, "ojo_d", "cabeza", Vector3(0.09, 0.03, -0.04), Vector3.ZERO, "esfera", [0.085, 0.15], "ojo_verde")
	_pz(l, "boca", "cabeza", Vector3(0, -0.07, -0.08), Vector3.ZERO, "prisma", [0.08, 0.06, 0.05], "pata", Vector3.ZERO, Vector3(180, 0, 0))
	_pz(l, "cola_0", "cuerpo", Vector3(0, 0, 0.24), Vector3(-6, 0, 0), "capsula", [0.075, 0.4], "cera", Vector3(0, 0, 0.18), Vector3(90, 0, 0))
	_pz(l, "cola_1", "cola_0", Vector3(0, 0, 0.36), Vector3(-6, 0, 0), "capsula", [0.065, 0.38], "cera", Vector3(0, 0, 0.17), Vector3(90, 0, 0))
	_pz(l, "cola_2", "cola_1", Vector3(0, 0, 0.34), Vector3(-8, 0, 0), "capsula", [0.06, 0.34], "cera", Vector3(0, 0, 0.15), Vector3(90, 0, 0))
	_pz(l, "cirio", "cola_2", Vector3(0, 0.02, 0.3), Vector3(-70, 0, 0), "cono", [0.06, 0.05, 0.18, 10], "cera", Vector3(0, 0.09, 0))
	_pz(l, "chorreado", "cirio", Vector3(0.04, 0.05, 0), Vector3(0, 0, 10), "capsula", [0.018, 0.12], "cera")
	_pz(l, "llama", "cirio", Vector3(0, 0.22, 0), Vector3.ZERO, "esfera", [0.045, 0.13], "llama")
	_pz(l, "aura", "cuerpo", Vector3(0, 0.2, 0), Vector3.ZERO, "toro", [0.16, 0.2], "llama", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.3, 1), {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		for k in 2:
			var largo := 0.95 - k * 0.12
			_pz(l, "ala_%s%d" % [s, k], "cuerpo", Vector3(0.07 * lado, 0.11, -0.08 + k * 0.17), Vector3(0, (k * 2 - 1) * 8 * lado, 0), "caja",
				[largo, 0.008, 0.2 - k * 0.02], "ala", Vector3(largo * 0.5 * lado, 0, 0))
		for k in 3:
			_pz(l, "pata_%s%d" % [s, k], "cuerpo", Vector3(0.06 * lado, -0.1, -0.12 + k * 0.1), Vector3(-20 + k * 20, 0, -30 * lado), "cono", [0.012, 0.006, 0.3, 5], "pata", Vector3(0, -0.15, 0))


## Sapo de pozo con la vejiga del cuello llena de gas de turba: lo suelta en burbujas que revientan.
static func _sapo(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cuerpo", "raiz", Vector3(0, 0.58, 0.05), Vector3(-10, 0, 0), "esfera", [0.6, 1.0], "sapo_piel", Vector3.ZERO, Vector3.ZERO, Vector3(1.25, 0.9, 1.15))
	_pz(l, "panza", "cuerpo", Vector3(0, -0.22, -0.1), Vector3.ZERO, "esfera", [0.5, 0.7], "sapo_vientre", Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 0.7, 1.1))
	_pz(l, "cabeza", "cuerpo", Vector3(0, 0.2, -0.5), Vector3(8, 0, 0), "esfera", [0.4, 0.5], "sapo_piel", Vector3.ZERO, Vector3.ZERO, Vector3(1.35, 0.75, 1.0))
	_pz(l, "labio", "cabeza", Vector3(0, -0.08, -0.22), Vector3.ZERO, "toro", [0.36, 0.4], "verruga", Vector3.ZERO, Vector3.ZERO, Vector3(1.3, 0.35, 0.8))
	_pz(l, "vejiga", "cabeza", Vector3(0, -0.24, -0.1), Vector3.ZERO, "esfera", [0.3, 0.52], "vejiga", Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 1, 1))
	_pz(l, "corona", "cabeza", Vector3(0, 0.22, 0.1), Vector3.ZERO, "toro", [0.15, 0.22], "esporas", Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 0.5, 1), {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "ojo_" + s, "cabeza", Vector3(0.2 * lado, 0.2, -0.12), Vector3.ZERO, "esfera", [0.1, 0.18], "sapo_piel")
		_pz(l, "pupila_" + s, "ojo_" + s, Vector3(0.02 * lado, 0.03, -0.07), Vector3.ZERO, "esfera", [0.045, 0.06], "garganta")
		_pz(l, "mano_" + s, "cuerpo", Vector3(0.42 * lado, -0.1, -0.42), Vector3(-15, 0, 18 * lado), "capsula", [0.08, 0.42], "sapo_piel", Vector3(0, -0.2, 0))
		_pz(l, "palma_" + s, "mano_" + s, Vector3(0, -0.42, -0.04), Vector3(15, 0, 0), "caja", [0.2, 0.04, 0.2], "sapo_vientre", Vector3(0, 0, -0.05))
		_pz(l, "anca_" + s, "cuerpo", Vector3(0.55 * lado, -0.18, 0.32), Vector3(0, 0, 20 * lado), "esfera", [0.26, 0.45], "sapo_piel", Vector3.ZERO, Vector3.ZERO, Vector3(0.8, 1, 1.4))
		_pz(l, "pata_" + s, "anca_" + s, Vector3(0.05 * lado, -0.25, -0.1), Vector3(-20, 0, 0), "caja", [0.24, 0.05, 0.4], "sapo_vientre", Vector3(0, 0, -0.12))
	for i in 11:
		var a := i * 2.399
		var r := 0.2 + fmod(i * 0.37, 0.3)
		_pz(l, "verruga_%d" % i, "cuerpo", Vector3(cos(a) * r, 0.42 - r * 0.3, sin(a) * r * 1.2 + 0.1), Vector3.ZERO, "esfera", [0.04 + fmod(i * 0.013, 0.04)], "verruga")


## Anguila que vive enterrada en el lodo y se levanta en S: la boca es un anillo de dientes.
static func _anguila(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "monticulo", "raiz", Vector3(0, 0.05, 0), Vector3.ZERO, "esfera", [0.7, 0.6], "lodo", Vector3.ZERO, Vector3.ZERO, Vector3(1.3, 0.45, 1.3))
	var radios := [0.22, 0.2, 0.18, 0.16, 0.14]
	var giros := [-12.0, 22.0, 20.0, 8.0, -18.0]
	var padre := "monticulo"
	for i in 5:
		var n := "seg_%d" % i
		_pz(l, n, padre, Vector3(0, 0.12 if i == 0 else 0.46, 0), Vector3(giros[i], 0, 0), "capsula", [radios[i], 0.58], "anguila_piel", Vector3(0, 0.25, 0))
		_pz(l, "aleta_%d" % i, n, Vector3(0, 0.25, radios[i] * 0.8), Vector3.ZERO, "caja", [0.02, 0.4, 0.16], "aleta", Vector3(0, 0, 0.06))
		if i < 2:
			_pz(l, "barro_%d" % i, n, Vector3(0.12, 0.1, -0.08), Vector3(0, 0, 0), "esfera", [0.12, 0.16], "lodo")
		padre = n
	_pz(l, "cabeza", padre, Vector3(0, 0.44, 0), Vector3(-62, 0, 0), "esfera", [0.17, 0.42], "anguila_piel", Vector3(0, 0.12, 0))
	_pz(l, "boca", "cabeza", Vector3(0, 0.32, 0), Vector3.ZERO, "toro", [0.1, 0.16], "anguila_piel")
	_pz(l, "garganta", "boca", Vector3(0, -0.02, 0), Vector3.ZERO, "esfera", [0.1, 0.06], "garganta")
	for k in 8:
		var a := TAU * k / 8.0
		_pz(l, "diente_%d" % k, "boca", Vector3(cos(a) * 0.12, 0.01, sin(a) * 0.12), Vector3(0, -rad_to_deg(a), 22), "cono", [0.02, 0.0, 0.08, 5], "diente", Vector3(0, 0.04, 0))
	_pz(l, "ojo_i", "cabeza", Vector3(-0.12, 0.16, -0.08), Vector3.ZERO, "esfera", [0.025], "blanco")
	_pz(l, "ojo_d", "cabeza", Vector3(0.12, 0.16, -0.08), Vector3.ZERO, "esfera", [0.025], "blanco")
	_pz(l, "halo", "cabeza", Vector3(0, 0.0, 0), Vector3.ZERO, "toro", [0.2, 0.25], "garganta", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, {"nombre": "elite", "oculta": true})


## Mantis tejida con juncos: guadañas de tallo seco y una red que tira desde lejos.
static func _tejedor(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cadera", "raiz", Vector3(0, 1.05, 0.1), Vector3.ZERO, "esfera", [0.1, 0.18], "junco")
	_pz(l, "abdomen", "cadera", Vector3(0, -0.02, 0.06), Vector3(68, 0, 0), "capsula", [0.12, 0.8], "junco", Vector3(0, -0.38, 0), Vector3.ZERO, Vector3(1, 1, 0.8))
	for k in 4:
		_pz(l, "nudo_%d" % k, "abdomen", Vector3(0, -0.14 - k * 0.17, 0), Vector3.ZERO, "toro", [0.1 - k * 0.012, 0.13 - k * 0.012], "junco_seco")
	_pz(l, "torso", "cadera", Vector3(0, 0.04, -0.04), Vector3(-24, 0, 0), "cono", [0.07, 0.05, 0.66, 8], "junco", Vector3(0, 0.33, 0))
	for k in 5:
		var a := TAU * k / 5.0
		_pz(l, "hebra_%d" % k, "torso", Vector3(cos(a) * 0.07, 0.33, sin(a) * 0.07), Vector3(sin(a) * 6, 0, cos(a) * 6), "cono", [0.012, 0.008, 0.7, 4], "junco_seco")
	_pz(l, "cabeza", "torso", Vector3(0, 0.68, -0.02), Vector3(30, 0, 0), "prisma", [0.24, 0.2, 0.12], "junco_seco", Vector3(0, -0.04, 0), Vector3(180, 0, 0))
	_pz(l, "ojo_i", "cabeza", Vector3(-0.11, 0.0, -0.02), Vector3.ZERO, "esfera", [0.04, 0.07], "ojo_verde")
	_pz(l, "ojo_d", "cabeza", Vector3(0.11, 0.0, -0.02), Vector3.ZERO, "esfera", [0.04, 0.07], "ojo_verde")
	_pz(l, "penacho", "cabeza", Vector3(0, 0.06, 0.02), Vector3.ZERO, "toro", [0.08, 0.12], "esporas", Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE, {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "antena_" + s, "cabeza", Vector3(0.05 * lado, 0.04, -0.03), Vector3(-40, 0, -20 * lado), "cono", [0.008, 0.003, 0.45, 4], "junco_seco", Vector3(0, 0.22, 0))
		_pz(l, "hombro_" + s, "torso", Vector3(0.07 * lado, 0.52, -0.04), Vector3(-70, 0, 8 * lado), "cono", [0.035, 0.03, 0.42, 6], "guadana", Vector3(0, -0.21, 0))
		_pz(l, "guadana_" + s, "hombro_" + s, Vector3(0, -0.42, 0), Vector3(150, 0, 0), "prisma", [0.05, 0.62, 0.06, 0.15], "guadana", Vector3(0, -0.3, 0))
		for k in 3:
			_pz(l, "pua_%s%d" % [s, k], "guadana_" + s, Vector3(0, -0.12 - k * 0.16, -0.03), Vector3(-60, 0, 0), "cono", [0.012, 0.0, 0.08, 4], "junco_seco", Vector3(0, 0.04, 0))
		for k in 2:
			var n := "pata_%s%d" % [s, k]
			_pz(l, n, "cadera", Vector3(0.06 * lado, -0.02, -0.05 + k * 0.18), Vector3((k * 2 - 1) * 25, 0, -40 * lado), "cono", [0.025, 0.02, 0.6, 6], "junco", Vector3(0, -0.3, 0))
			_pz(l, n + "_b", n, Vector3(0, -0.6, 0), Vector3(0, 0, 35 * lado), "cono", [0.02, 0.006, 0.62, 6], "junco_seco", Vector3(0, -0.31, 0))


# --- Animación ---

## Oscilación por articulación: [articulación, grados (x,y,z), fase 0..1, vueltas por ciclo].
## Posición: [articulación, "p", metros (x,y,z), fase, vueltas]. Escala: [articulación, "e", cuánto, fase, vueltas].
static func _ciclos(id: StringName) -> Dictionary:
	match id:
		&"momio_turba":
			return {
				"idle": [2.6, [["torso", Vector3(4, 3, 2), 0.0, 1], ["cabeza", Vector3(6, 14, 8), 0.2, 1], ["brazo_i", Vector3(4, 0, 3), 0.1, 1], ["brazo_d", Vector3(3, 0, -4), 0.6, 1],
					["mandibula", Vector3(10, 0, 0), 0.0, 3], ["cadera", "p", Vector3(0, 0.02, 0), 0.0, 1]]],
				"walk": [1.5, [["muslo_i", Vector3(28, 0, 0), 0.0, 1], ["muslo_d", Vector3(28, 0, 0), 0.5, 1], ["rodilla_i", Vector3(-22, 0, 0), 0.25, 1], ["rodilla_d", Vector3(-22, 0, 0), 0.75, 1],
					["brazo_i", Vector3(16, 0, 0), 0.5, 1], ["brazo_d", Vector3(16, 0, 0), 0.0, 1], ["torso", Vector3(4, 8, 6), 0.0, 1], ["cabeza", Vector3(8, 0, 10), 0.3, 1],
					["cadera", "p", Vector3(0.05, 0.04, 0), 0.0, 2]]],
				"run": [0.9, [["muslo_i", Vector3(42, 0, 0), 0.0, 1], ["muslo_d", Vector3(42, 0, 0), 0.5, 1], ["rodilla_i", Vector3(-38, 0, 0), 0.25, 1], ["rodilla_d", Vector3(-38, 0, 0), 0.75, 1],
					["brazo_i", Vector3(40, 0, 18), 0.5, 1], ["brazo_d", Vector3(40, 0, -18), 0.0, 1], ["torso", Vector3(8, 10, 4), 0.0, 2], ["cadera", "p", Vector3(0, 0.07, 0), 0.0, 2]]],
			}
		&"cavaturba":
			return {
				"idle": [3.0, [["cuerpo", "p", Vector3(0, 0.025, 0), 0.0, 1], ["cabeza", Vector3(6, 10, 0), 0.0, 1], ["mandibula_i", Vector3(0, 14, 0), 0.0, 2], ["mandibula_d", Vector3(0, -14, 0), 0.0, 2]]],
				"walk": [1.0, _tripode(18.0, 12.0)],
				"run": [0.55, _tripode(30.0, 20.0)],
			}
		&"libelula_cirio":
			var alas := [["ala_i0", Vector3(0, 0, 34), 0.0, 6], ["ala_d0", Vector3(0, 0, -34), 0.0, 6], ["ala_i1", Vector3(0, 0, 30), 0.3, 6], ["ala_d1", Vector3(0, 0, -30), 0.3, 6]]
			return {
				"idle": [1.6, alas + [["cuerpo", "p", Vector3(0.05, 0.12, 0), 0.0, 1], ["cola_0", Vector3(6, 4, 0), 0.0, 1], ["cola_1", Vector3(6, 4, 0), 0.15, 1], ["cola_2", Vector3(8, 6, 0), 0.3, 1],
					["llama", "e", 0.25, 0.0, 4]]],
				"walk": [1.2, alas + [["cuerpo", "p", Vector3(0.12, 0.08, 0), 0.0, 1], ["cuerpo", Vector3(4, 0, 8), 0.0, 1], ["cola_1", Vector3(10, 0, 0), 0.2, 1], ["llama", "e", 0.3, 0.0, 4]]],
				"run": [0.8, alas + [["cuerpo", Vector3(-14, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["cola_0", Vector3(8, 0, 0), 0.0, 1], ["llama", "e", 0.4, 0.0, 4]]],
			}
		&"sapo_vejiga":
			return {
				"idle": [2.2, [["vejiga", "e", 0.35, 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 1], ["cabeza", Vector3(4, 6, 0), 0.0, 1], ["ojo_i", Vector3(0, 10, 0), 0.4, 1], ["ojo_d", Vector3(0, -10, 0), 0.4, 1]]],
				"walk": [1.1, [["anca_i", Vector3(-18, 0, 0), 0.0, 1], ["anca_d", Vector3(-18, 0, 0), 0.5, 1], ["mano_i", Vector3(20, 0, 0), 0.5, 1], ["mano_d", Vector3(20, 0, 0), 0.0, 1],
					["cuerpo", Vector3(4, 6, 5), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.06, 0), 0.0, 2], ["vejiga", "e", 0.15, 0.0, 2]]],
				"run": [0.7, [["anca_i", Vector3(-40, 0, 0), 0.0, 1], ["anca_d", Vector3(-40, 0, 0), 0.0, 1], ["mano_i", Vector3(30, 0, 0), 0.5, 1], ["mano_d", Vector3(30, 0, 0), 0.5, 1],
					["cuerpo", Vector3(-10, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.3, 0), 0.0, 1]]],
			}
		&"anguila_lodo":
			var ondas := []
			for i in 5:
				ondas.append(["seg_%d" % i, Vector3(8, 0, 14), i * 0.12, 1])
			return {
				"idle": [2.4, ondas + [["cabeza", Vector3(10, 16, 0), 0.6, 1], ["boca", "e", 0.12, 0.0, 2]]],
				"walk": [1.4, ondas + [["monticulo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["seg_0", Vector3(0, 0, 10), 0.0, 1], ["cabeza", Vector3(0, 24, 0), 0.5, 1]]],
				"run": [0.8, ondas + [["seg_1", Vector3(14, 0, 22), 0.1, 1], ["seg_3", Vector3(14, 0, 22), 0.4, 1], ["monticulo", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
		&"tejedor_juncos":
			return {
				"idle": [2.8, [["torso", Vector3(5, 6, 3), 0.0, 1], ["cabeza", Vector3(10, 24, 0), 0.25, 1], ["hombro_i", Vector3(6, 0, 0), 0.0, 1], ["hombro_d", Vector3(6, 0, 0), 0.5, 1],
					["antena_i", Vector3(14, 0, 8), 0.0, 2], ["antena_d", Vector3(14, 0, -8), 0.5, 2], ["abdomen", Vector3(6, 0, 0), 0.3, 1]]],
				"walk": [1.3, [["pata_i0", Vector3(24, 0, 0), 0.0, 1], ["pata_d0", Vector3(24, 0, 0), 0.5, 1], ["pata_i1", Vector3(24, 0, 0), 0.5, 1], ["pata_d1", Vector3(24, 0, 0), 0.0, 1],
					["cadera", "p", Vector3(0, 0.04, 0), 0.0, 2], ["torso", Vector3(4, 8, 0), 0.0, 1], ["abdomen", Vector3(8, 0, 6), 0.2, 1]]],
				"run": [0.75, [["pata_i0", Vector3(38, 0, 0), 0.0, 1], ["pata_d0", Vector3(38, 0, 0), 0.5, 1], ["pata_i1", Vector3(38, 0, 0), 0.5, 1], ["pata_d1", Vector3(38, 0, 0), 0.0, 1],
					["torso", Vector3(-14, 0, 0), 0.0, 1], ["cadera", "p", Vector3(0, 0.07, 0), 0.0, 2]]],
			}
	return {}


## Seis patas en dos trípodes alternados.
static func _tripode(amp: float, alza: float) -> Array:
	var out := [["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2], ["cuerpo", Vector3(0, 0, 3), 0.0, 1], ["cabeza", Vector3(0, 8, 0), 0.0, 1]]
	for s: String in ["i", "d"]:
		for k in 3:
			var fase := 0.0 if (k % 2 == 0) == (s == "i") else 0.5
			out.append(["pata_%s%d" % [s, k], Vector3(0, amp, alza * (-1.0 if s == "i" else 1.0)), fase, 1])
	return out


## Golpes, sacudón, muerte, aparición y amenaza: poses clave por tiempo. [t, {articulación: grados | "p:art": metros | "e:art": escala}].
static func _poses(id: StringName) -> Dictionary:
	var hit := "torso"
	var o := {}
	match id:
		&"momio_turba":
			o["attack_a"] = [1.5, [[0.0, {}], [0.7, {"brazo_i": Vector3(-150, 0, -20), "brazo_d": Vector3(-150, 0, 20), "torso": Vector3(14, 0, 0), "mandibula": Vector3(25, 0, 0)}],
				[0.95, {"brazo_i": Vector3(-40, 0, 30), "brazo_d": Vector3(-40, 0, -30), "torso": Vector3(-30, 0, 0)}], [1.5, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.9, {"torso": Vector3(16, 0, 0), "cabeza": Vector3(20, 0, 0), "mandibula": Vector3(5, 0, 0), "e:cabeza": Vector3(1.1, 1.1, 1.1)}],
				[1.1, {"torso": Vector3(-24, 0, 0), "cabeza": Vector3(-28, 0, 0), "mandibula": Vector3(45, 0, 0)}], [1.8, {}]]]
		&"cavaturba":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"pronoto": Vector3(18, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0.15)}], [0.75, {"pronoto": Vector3(-30, 0, 0), "pala": Vector3(-25, 0, 0), "p:cuerpo": Vector3(0, 0.05, -0.35)}], [1.2, {}]]]
			o["attack_b"] = [1.6, [[0.0, {}], [0.8, {"pronoto": Vector3(28, 0, 0), "pala": Vector3(30, 0, 0), "cuerpo": Vector3(8, 0, 0)}], [1.0, {"pronoto": Vector3(-35, 0, 0), "pala": Vector3(-40, 0, 0), "cuerpo": Vector3(-6, 0, 0)}], [1.6, {}]]]
		&"libelula_cirio":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.6, {"cola_0": Vector3(40, 0, 0), "cola_1": Vector3(40, 0, 0), "cola_2": Vector3(30, 0, 0), "e:llama": Vector3(2, 2, 2)}], [0.8, {"cola_0": Vector3(-30, 0, 0), "cola_1": Vector3(-20, 0, 0)}], [1.2, {}]]]
			o["attack_b"] = [1.6, [[0.0, {}], [0.8, {"p:cuerpo": Vector3(0, 0.7, 0.3), "cuerpo": Vector3(20, 0, 0), "e:llama": Vector3(2.4, 2.4, 2.4)}], [1.05, {"p:cuerpo": Vector3(0, -0.5, -0.6), "cuerpo": Vector3(-35, 0, 0)}], [1.6, {}]]]
		&"sapo_vejiga":
			hit = "cuerpo"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"cabeza": Vector3(-25, 0, 0), "e:vejiga": Vector3(1.5, 1.5, 1.5), "cuerpo": Vector3(-8, 0, 0)}], [0.8, {"cabeza": Vector3(15, 0, 0), "e:vejiga": Vector3(0.7, 0.7, 0.7), "p:cuerpo": Vector3(0, -0.1, -0.1)}], [1.3, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.9, {"e:vejiga": Vector3(2.0, 2.0, 2.0), "e:cuerpo": Vector3(1.12, 1.12, 1.12), "cabeza": Vector3(-30, 0, 0)}], [1.15, {"e:vejiga": Vector3(0.6, 0.6, 0.6), "p:cuerpo": Vector3(0, 0.35, 0), "cabeza": Vector3(10, 0, 0)}], [1.8, {}]]]
		&"anguila_lodo":
			hit = "seg_2"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"seg_2": Vector3(30, 0, 0), "seg_3": Vector3(30, 0, 0), "cabeza": Vector3(20, 0, 0)}], [0.75, {"seg_1": Vector3(-30, 0, 0), "seg_2": Vector3(-40, 0, 0), "seg_3": Vector3(-30, 0, 0), "e:boca": Vector3(1.4, 1.4, 1.4)}], [1.2, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.6, {"p:monticulo": Vector3(0, -1.6, 0)}], [1.1, {"p:monticulo": Vector3(0, -1.6, 0)}], [1.35, {"p:monticulo": Vector3(0, 0.2, 0), "cabeza": Vector3(-20, 0, 0)}], [1.8, {}]]]
		&"tejedor_juncos":
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"hombro_i": Vector3(-60, 0, -20), "hombro_d": Vector3(-40, 0, 20), "guadana_i": Vector3(30, 0, 0)}], [0.7, {"hombro_i": Vector3(50, 0, 10), "guadana_i": Vector3(-40, 0, 0), "torso": Vector3(-14, 0, 0)}],
				[0.85, {"hombro_d": Vector3(50, 0, -10), "guadana_d": Vector3(-40, 0, 0)}], [1.2, {}]]]
			o["attack_b"] = [1.7, [[0.0, {}], [0.85, {"torso": Vector3(20, -30, 0), "hombro_d": Vector3(-90, 0, 40), "abdomen": Vector3(-10, 0, 0)}], [1.05, {"torso": Vector3(-18, 30, 0), "hombro_d": Vector3(40, 0, -30)}], [1.7, {}]]]
	o["hit"] = [0.4, [[0.0, {}], [0.1, {hit: Vector3(14, 0, 6)}], [0.4, {}]]]
	o["stagger"] = [0.9, [[0.0, {}], [0.2, {hit: Vector3(22, 0, -10), "p:raiz": Vector3(0, -0.05, 0.1)}], [0.6, {hit: Vector3(10, 0, 8)}], [0.9, {}]]]
	var cae := Vector3(0, -1.3, 0) if id == &"libelula_cirio" else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in [&"cavaturba", &"sapo_vejiga"] else Vector3(-80, 0, 0)
	o["death"] = [1.4, [[0.0, {}], [0.3, {hit: Vector3(18, 0, 10)}], [1.0, {"raiz": echa, "p:raiz": cae}], [1.4, {"raiz": echa, "p:raiz": cae + Vector3(0, -0.12, 0)}]]]
	o["spawn"] = [1.2, [[0.0, {"p:raiz": Vector3(0, -1.8, 0)}], [0.8, {"p:raiz": Vector3(0, 0.08, 0)}], [1.2, {}]]]
	o["taunt"] = [1.6, [[0.0, {}], [0.5, {hit: Vector3(-20, 0, 0)}], [0.8, {hit: Vector3(-25, 12, 0)}], [1.1, {hit: Vector3(-25, -12, 0)}], [1.6, {}]]]
	return o


func _libro() -> AnimationLibrary:
	if _libros.has(especie):
		return _libros[especie]
	var lib := AnimationLibrary.new()
	var hechas := {} ## nombre -> [Animation, pistas por articulación]
	var ciclos := _ciclos(especie)
	for nombre: String in ciclos:
		var cache := {}
		hechas[nombre] = [_ciclo(ciclos[nombre][0], ciclos[nombre][1], cache), cache]
	var poses := _poses(especie)
	for nombre: String in poses:
		var cache := {}
		hechas[nombre] = [_clave(poses[nombre][0], poses[nombre][1], cache), cache]
	# Lo que una animación no mueve queda en reposo: si no, al cambiar arrastra la pose de la anterior.
	var todas := {}
	for nombre: String in hechas:
		todas.merge(hechas[nombre][1])
	for nombre: String in hechas:
		var a: Animation = hechas[nombre][0]
		var cache: Dictionary = hechas[nombre][1]
		for art: String in todas:
			if not cache.has(art):
				_poner(a, cache, art, 0.0, Vector3.ZERO, Vector3.ZERO, Vector3.ONE)
		lib.add_animation(StringName(nombre), a)
	_libros[especie] = lib
	return lib


func _pistas(a: Animation, art: String, cache: Dictionary) -> Array:
	if not cache.has(art):
		var r := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(r, NodePath(_rutas[art]))
		var p := a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(p, NodePath(_rutas[art]))
		var e := a.add_track(Animation.TYPE_SCALE_3D)
		a.track_set_path(e, NodePath(_rutas[art]))
		cache[art] = [r, p, e]
	return cache[art]


func _poner(a: Animation, cache: Dictionary, art: String, t: float, giro: Vector3, mueve: Vector3, escala: Vector3) -> void:
	if not _rutas.has(art):
		return
	var tr: Array = _pistas(a, art, cache)
	var rest: Transform3D = _reposo[art]
	a.rotation_track_insert_key(tr[0], t, (rest.basis.get_rotation_quaternion() * Quaternion.from_euler(giro * (PI / 180.0))).normalized())
	a.position_track_insert_key(tr[1], t, rest.origin + mueve)
	a.scale_track_insert_key(tr[2], t, escala)


## Ciclo que se repite: cada articulación oscila según su receta.
func _ciclo(dur: float, oscs: Array, cache: Dictionary) -> Animation:
	var a := Animation.new()
	a.length = dur
	a.loop_mode = Animation.LOOP_LINEAR
	var por_art := {}
	for o: Array in oscs:
		(por_art.get_or_add(o[0], []) as Array).append(o)
	var pasos := 16
	for art: String in por_art:
		for i in pasos + 1:
			var t := dur * i / pasos
			var giro := Vector3.ZERO
			var mueve := Vector3.ZERO
			var escala := Vector3.ONE
			for o: Array in por_art[art]:
				if o[1] is String:
					var ang: float = TAU * (float(i) / pasos * float(o[4]) + float(o[3]))
					if o[1] == "p":
						mueve += Vector3(o[2].x * sin(ang), o[2].y * absf(sin(ang)), o[2].z * cos(ang))
					else:
						escala *= 1.0 + float(o[2]) * 0.5 * (1.0 + sin(ang))
				else:
					var ang2: float = TAU * (float(i) / pasos * float(o[3]) + float(o[2]))
					giro += (o[1] as Vector3) * sin(ang2)
			_poner(a, cache, art, t, giro, mueve, escala)
	return a


## Poses clave interpoladas: lo que una pose no nombra vuelve al reposo.
func _clave(dur: float, keys: Array, cache: Dictionary) -> Animation:
	var a := Animation.new()
	a.length = dur
	var arts := {}
	for k: Array in keys:
		for nombre: String in (k[1] as Dictionary):
			arts[nombre.trim_prefix("p:").trim_prefix("e:")] = true
	for art: String in arts:
		for k: Array in keys:
			var d: Dictionary = k[1]
			var giro: Vector3 = d.get(art, Vector3.ZERO)
			var mueve: Vector3 = d.get("p:" + art, Vector3.ZERO)
			var escala: Vector3 = d.get("e:" + art, Vector3.ONE)
			_poner(a, cache, art, minf(float(k[0]), dur), giro, mueve, escala)
	return a
