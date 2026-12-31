extends Node3D
## Cuerpos de las criaturas de la Vidriera del Espejismo (Desierto de Cristal). Se arman en Godot, pieza por pieza, al
## instanciar la escena: cada especie es una jerarquía de articulaciones con piezas propias, y sus animaciones salen de la
## misma receta. Materiales PBR (albedo, normal y ORM de assets/textures/pbr) con tinte, rugosidad y metal de cada especie.
## Vidrio, sal, cuarzo y bronce pulido: nada de lo que usan las criaturas del pantano.

const PBR := "res://assets/textures/pbr/%s_%s.png"
## clave -> [juego PBR, tinte, rugosidad, escala de textura, transparencia, metal]
const MATERIALES := {
	"plomo": ["hierro", "3a3d44", 0.45, 4.0, 1.0, 0.85], "vidrio_azul": ["cristal", "3c7fb8", 0.06, 1.6, 0.62, 0.0],
	"vidrio_ambar": ["cristal", "d08f2c", 0.06, 1.6, 0.62, 0.0], "vidrio_rojo": ["cristal", "a8323a", 0.08, 1.6, 0.62, 0.0],
	"vidrio_verde": ["cristal", "3f9a5a", 0.07, 1.6, 0.62, 0.0],
	"sal": ["arena_cristal", "e8e2d4", 0.62, 2.5, 1.0, 0.0], "quitina_sal": ["piel_bicho", "d9cfb8", 0.32, 2.6, 1.0, 0.0],
	"sal_vieja": ["piedra_partida", "a69e8f", 0.72, 2.4, 1.0, 0.0],
	"escama_duna": ["piel_bicho", "b8894a", 0.42, 2.8, 1.0, 0.0], "vientre_duna": ["cuero", "e0c79a", 0.6, 3.0, 1.0, 0.0],
	"cresta_duna": ["arena_cristal", "c79a56", 0.5, 3.0, 1.0, 0.0],
	"pluma_espejo": ["plumas", "c8ccd2", 0.22, 2.2, 1.0, 0.35], "espejo": ["bronce", "e0c48a", 0.12, 2.0, 1.0, 0.95],
	"pico": ["hueso", "d4b070", 0.4, 4.0, 1.0, 0.0],
	"tela_vidriero": ["tela", "7a4a2e", 0.85, 3.0, 1.0, 0.0], "humo_vidrio": ["cristal", "4a4046", 0.3, 1.5, 0.42, 0.0],
	"cana": ["hierro", "2f2c2a", 0.5, 5.0, 1.0, 0.8], "mascara": ["bronce", "8a6a3a", 0.35, 2.0, 1.0, 0.75],
	"ceramica": ["revoque", "a65f36", 0.75, 2.4, 1.0, 0.0], "ceramica_pintada": ["revoque", "2f5a6a", 0.7, 3.0, 1.0, 0.0],
	"caparazon_crab": ["piel_bicho", "7a4a36", 0.48, 2.5, 1.0, 0.0], "pinza": ["colmillo", "c9b08a", 0.38, 3.0, 1.0, 0.0],
	"cuarzo": ["cristal", "d8d2ff", 0.04, 1.4, 0.72, 0.0], "cuarzo_rosa": ["cristal", "e4a8c0", 0.06, 1.4, 0.72, 0.0],
	"basilisco_piel": ["piel_bicho", "5a5868", 0.38, 2.6, 1.0, 0.0], "basilisco_vientre": ["cuero", "8f8a7a", 0.6, 3.0, 1.0, 0.0],
	"diapason": ["bronce", "b08a4a", 0.28, 2.0, 1.0, 0.9], "marmol": ["marmol_aguja", "cfc8bc", 0.35, 2.0, 1.0, 0.0],
}
## clave -> [color, energía]
const BRILLOS := {"ojo_azul": ["7fe8ff", 3.5], "brasa": ["ff8a2a", 5.0], "destello": ["fff2c4", 4.0], "nota": ["ff5fd0", 3.0],
	"mirada": ["9fe8ff", 4.5], "sal_brillo": ["fff8e8", 1.6], "dorado": ["ffd46a", 2.8], "ojo_rojo": ["ff4030", 3.0]}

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
	var piezas := _piezas()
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
			mi.material_override = _pintura(pz.mat)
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


# --- Lo propio de cada barrio: cuerpo_calcinada.gd hereda de acá y cambia solo esto ---

func _piezas() -> Array:
	return receta(especie)

func _pintura(key: String) -> Material:
	return _material(key, BRILLOS, MATERIALES, "vidriera_")

func _andares() -> Dictionary:
	return _ciclos(especie)

func _golpes() -> Dictionary:
	return _poses(especie)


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


static func _material(key: String, brillos: Dictionary, materiales: Dictionary, prefijo: String) -> Material:
	if _mats.has(prefijo + key):
		return _mats[prefijo + key]
	var m := StandardMaterial3D.new()
	m.resource_name = prefijo + key
	if brillos.has(key):
		var b: Array = brillos[key]
		m.albedo_color = Color(String(b[0]))
		m.emission_enabled = true
		m.emission = Color(String(b[0]))
		m.emission_energy_multiplier = b[1]
		m.roughness = 0.4
	else:
		var d: Array = materiales[key]
		m.albedo_color = Color(String(d[1]))
		m.roughness = d[2]
		m.metallic = d[5] if d.size() > 5 else 0.0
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
	_mats[prefijo + key] = m
	return m


static func receta(id: StringName) -> Array:
	if not _recetas.has(id):
		var l: Array = []
		match id:
			&"vitralero": _vitralero(l)
			&"alacran_sal": _alacran(l)
			&"culebra_duna": _culebra(l)
			&"cernicalo_espejo": _cernicalo(l)
			&"soplador_hueco": _soplador(l)
			&"cangrejo_anfora": _cangrejo(l)
			&"diapason_eco": _diapason(l)
			&"basilisco_cuarzo": _basilisco(l)
		_recetas[id] = l
	return _recetas[id]


## Ventanal de capilla que se levantó: paños de vidrio de colores en un esqueleto de plomo; la cabeza es un arco ojival.
static func _vitralero(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cadera", "raiz", Vector3(0, 1.05, 0), Vector3.ZERO, "caja", [0.62, 0.16, 0.3], "plomo")
	_pz(l, "torso", "cadera", Vector3(0, 0.08, 0), Vector3(-6, 0, 0), "caja", [0.86, 1.04, 0.1], "plomo", Vector3(0, 0.52, 0))
	var panos := [["vidrio_azul", -0.2, 0.3], ["vidrio_ambar", 0.2, 0.3], ["vidrio_rojo", -0.2, 0.74], ["vidrio_verde", 0.2, 0.74]]
	for i in panos.size():
		var q: Array = panos[i]
		_pz(l, "pano_%d" % i, "torso", Vector3(q[1], q[2], -0.06), Vector3.ZERO, "caja", [0.36, 0.4, 0.04], q[0])
		_pz(l, "pano_atras_%d" % i, "torso", Vector3(q[1], q[2], 0.06), Vector3.ZERO, "caja", [0.36, 0.4, 0.04], panos[(i + 2) % 4][0])
	_pz(l, "cruz_h", "torso", Vector3(0, 0.52, -0.08), Vector3.ZERO, "caja", [0.86, 0.05, 0.05], "plomo")
	_pz(l, "cruz_v", "torso", Vector3(0, 0.52, -0.08), Vector3.ZERO, "caja", [0.05, 1.04, 0.05], "plomo")
	_pz(l, "roseton", "torso", Vector3(0, 0.52, -0.1), Vector3(90, 0, 0), "toro", [0.12, 0.17], "plomo")
	_pz(l, "corazon", "roseton", Vector3.ZERO, Vector3.ZERO, "esfera", [0.1], "dorado")
	_pz(l, "cuello", "torso", Vector3(0, 1.06, 0), Vector3.ZERO, "cono", [0.1, 0.08, 0.12, 6], "plomo")
	_pz(l, "cabeza", "cuello", Vector3(0, 0.12, 0), Vector3(4, 0, 0), "prisma", [0.42, 0.56, 0.1], "vidrio_azul", Vector3(0, 0.28, 0))
	_pz(l, "marco_cabeza", "cabeza", Vector3(0, 0.0, 0), Vector3.ZERO, "prisma", [0.48, 0.62, 0.06], "plomo", Vector3(0, 0.31, 0.04))
	_pz(l, "ojo", "cabeza", Vector3(0, 0.26, -0.07), Vector3.ZERO, "esfera", [0.06], "ojo_azul")
	_pz(l, "aureola", "cabeza", Vector3(0, 0.62, 0), Vector3.ZERO, "toro", [0.16, 0.2], "dorado", Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE, {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "hombro_" + s, "torso", Vector3(0.5 * lado, 0.96, 0), Vector3(0, 0, 10 * lado), "caja", [0.24, 0.2, 0.24], "plomo")
		_pz(l, "brazo_" + s, "hombro_" + s, Vector3(0.04 * lado, -0.1, 0), Vector3(6, 0, 4 * lado), "caja", [0.2, 0.5, 0.08], "vidrio_ambar" if lado < 0.0 else "vidrio_verde", Vector3(0, -0.25, 0))
		_pz(l, "brazo_marco_" + s, "brazo_" + s, Vector3.ZERO, Vector3.ZERO, "caja", [0.24, 0.54, 0.04], "plomo", Vector3(0, -0.25, 0.04))
		_pz(l, "antebrazo_" + s, "brazo_" + s, Vector3(0, -0.52, 0), Vector3(-20, 0, 0), "caja", [0.18, 0.48, 0.08], "vidrio_rojo", Vector3(0, -0.24, 0))
		_pz(l, "mano_" + s, "antebrazo_" + s, Vector3(0, -0.5, 0), Vector3.ZERO, "prisma", [0.3, 0.32, 0.16], "plomo", Vector3(0, -0.14, 0), Vector3(180, 0, 0))
		_pz(l, "muslo_" + s, "cadera", Vector3(0.2 * lado, -0.06, 0), Vector3(4, 0, 2 * lado), "caja", [0.2, 0.52, 0.1], "plomo", Vector3(0, -0.26, 0))
		_pz(l, "muslo_pano_" + s, "muslo_" + s, Vector3(0, -0.26, -0.06), Vector3.ZERO, "caja", [0.15, 0.42, 0.03], "vidrio_azul")
		_pz(l, "rodilla_" + s, "muslo_" + s, Vector3(0, -0.52, 0), Vector3(-6, 0, 0), "caja", [0.18, 0.5, 0.1], "plomo", Vector3(0, -0.25, 0))
		_pz(l, "pie_" + s, "rodilla_" + s, Vector3(0, -0.5, 0), Vector3.ZERO, "caja", [0.24, 0.07, 0.36], "plomo", Vector3(0, 0, -0.06))


## Alacrán del salar: la cola es un rosario de terrones de sal que se va volviendo cristal hasta la punta.
static func _alacran(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cuerpo", "raiz", Vector3(0, 0.42, 0), Vector3.ZERO, "esfera", [0.4, 0.5], "quitina_sal", Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.6, 1.6))
	for i in 4:
		_pz(l, "placa_%d" % i, "cuerpo", Vector3(0, 0.12, -0.36 + i * 0.24), Vector3(90, 0, 0), "toro", [0.28 - i * 0.02, 0.33 - i * 0.02], "sal_vieja", Vector3.ZERO, Vector3.ZERO, Vector3(1.1, 1, 0.55))
	_pz(l, "cabeza", "cuerpo", Vector3(0, 0.0, -0.6), Vector3.ZERO, "esfera", [0.2, 0.22], "quitina_sal", Vector3.ZERO, Vector3.ZERO, Vector3(1.3, 0.7, 1.0))
	for k in 3:
		_pz(l, "ojo_%d" % k, "cabeza", Vector3((k - 1) * 0.06, 0.08, -0.12), Vector3.ZERO, "esfera", [0.022], "ojo_rojo")
	var padre := "cuerpo"
	var curva: Array[float] = [52.0, 34.0, 30.0, 34.0, 40.0]
	for i in 5:
		var n := "cola_%d" % i
		_pz(l, n, padre, Vector3(0, 0.04, 0.62) if i == 0 else Vector3(0, 0.0, 0.24), Vector3(curva[i], 0, 0), "esfera", [0.13 - i * 0.012, 0.3],
			"sal" if i < 3 else "quitina_sal", Vector3(0, 0, 0.1), Vector3(90, 0, 0))
		padre = n
	_pz(l, "vesicula", padre, Vector3(0, 0, 0.22), Vector3(30, 0, 0), "esfera", [0.1, 0.18], "sal_brillo")
	_pz(l, "aguijon", "vesicula", Vector3(0, 0.0, 0.08), Vector3(-80, 0, 0), "cono", [0.04, 0.0, 0.24, 6], "cuarzo", Vector3(0, 0.12, 0))
	for k in 5:
		_pz(l, "terron_%d" % k, "cuerpo", Vector3(sin(k * 1.7) * 0.18, 0.2, -0.3 + k * 0.15), Vector3(sin(k) * 20, k * 40, cos(k) * 20), "cono", [0.05, 0.0, 0.18 + 0.04 * (k % 2), 4], "cuarzo")
	_pz(l, "corona", "cuerpo", Vector3(0, 0.28, 0), Vector3.ZERO, "toro", [0.3, 0.36], "dorado", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.4, 1.4), {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "brazo_" + s, "cuerpo", Vector3(0.22 * lado, -0.02, -0.5), Vector3(0, 30 * lado, 0), "capsula", [0.06, 0.4], "quitina_sal", Vector3(0, 0, -0.18), Vector3(90, 0, 0))
		_pz(l, "antebrazo_" + s, "brazo_" + s, Vector3(0, 0, -0.38), Vector3(0, -55 * lado, 0), "capsula", [0.07, 0.36], "quitina_sal", Vector3(0, 0, -0.16), Vector3(90, 0, 0))
		_pz(l, "pinza_" + s, "antebrazo_" + s, Vector3(0, 0, -0.34), Vector3.ZERO, "esfera", [0.12, 0.3], "sal_vieja", Vector3(0, 0, -0.08), Vector3(90, 0, 0), Vector3(1.0, 1.0, 0.7))
		_pz(l, "dedo_" + s, "pinza_" + s, Vector3(0.05 * lado, 0, -0.2), Vector3(0, 12 * lado, 0), "prisma", [0.05, 0.22, 0.05], "pinza", Vector3(0, 0.1, 0), Vector3(-90, 0, 0))
		_pz(l, "pulgar_" + s, "pinza_" + s, Vector3(-0.05 * lado, 0, -0.2), Vector3(0, -18 * lado, 0), "prisma", [0.04, 0.18, 0.04], "pinza", Vector3(0, 0.08, 0), Vector3(-90, 0, 0))
		for k in 4:
			var n := "pata_%s%d" % [s, k]
			_pz(l, n, "cuerpo", Vector3(0.3 * lado, -0.05, -0.3 + k * 0.2), Vector3(0, (k - 1.5) * 18 * lado, -50 * lado), "cono", [0.035, 0.025, 0.34, 6], "quitina_sal", Vector3(0, -0.17, 0))
			_pz(l, n + "_b", n, Vector3(0, -0.34, 0), Vector3(0, 0, 60 * lado), "cono", [0.025, 0.006, 0.36, 6], "sal_vieja", Vector3(0, -0.18, 0))


## Culebra que nada bajo la arena: arrastra la cola enterrada y levanta una capucha con escamas de cristal.
static func _culebra(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "ancla", "raiz", Vector3(0, 0.18, 0.4))
	var padre := "ancla"
	for i in 6:
		var n := "cola_%d" % i
		_pz(l, n, padre, Vector3(0, 0, 0.0 if i == 0 else 0.42), Vector3(0, 18 * (1 if i % 2 == 0 else -1), 0), "capsula", [0.17 - i * 0.02, 0.5], "escama_duna", Vector3(0, 0, 0.2), Vector3(90, 0, 0))
		_pz(l, "vientre_%d" % i, n, Vector3(0, -0.08, 0.2), Vector3.ZERO, "capsula", [0.12 - i * 0.015, 0.44], "vientre_duna", Vector3.ZERO, Vector3(90, 0, 0), Vector3(1.1, 0.5, 1))
		padre = n
	padre = "ancla"
	for i in 3:
		var n := "cuello_%d" % i
		_pz(l, n, padre, Vector3(0, 0.0 if i == 0 else 0.46, 0), Vector3(-30 + i * 22, 0, 0), "capsula", [0.18 - i * 0.015, 0.54], "escama_duna", Vector3(0, 0.23, 0))
		_pz(l, "cresta_%d" % i, n, Vector3(0, 0.24, 0.15), Vector3(-30, 0, 0), "cono", [0.05, 0.0, 0.2, 4], "cresta_duna", Vector3(0, 0.1, 0))
		padre = n
	_pz(l, "capucha", padre, Vector3(0, 0.38, 0.04), Vector3(-10, 0, 0), "esfera", [0.42, 0.62], "escama_duna", Vector3.ZERO, Vector3.ZERO, Vector3(1.25, 1.0, 0.25))
	_pz(l, "capucha_dentro", "capucha", Vector3(0, -0.02, -0.06), Vector3.ZERO, "esfera", [0.36, 0.5], "vientre_duna", Vector3.ZERO, Vector3.ZERO, Vector3(1.2, 1.0, 0.15))
	for k in 6:
		var a := -1.0 + k * 0.4
		_pz(l, "vidrio_%d" % k, "capucha", Vector3(sin(a) * 0.4, cos(a) * 0.22 + 0.05, -0.08), Vector3(0, 0, -rad_to_deg(a)), "cono", [0.04, 0.0, 0.16, 4], "cuarzo", Vector3(0, 0.08, 0))
	_pz(l, "cabeza", "capucha", Vector3(0, 0.2, -0.12), Vector3(60, 0, 0), "esfera", [0.15, 0.36], "escama_duna", Vector3(0, 0, 0), Vector3.ZERO, Vector3(1.2, 1.0, 0.8))
	_pz(l, "mandibula", "cabeza", Vector3(0, -0.06, -0.08), Vector3(10, 0, 0), "caja", [0.18, 0.04, 0.22], "vientre_duna", Vector3(0, 0, -0.08))
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "ojo_" + s, "cabeza", Vector3(0.1 * lado, 0.07, -0.1), Vector3.ZERO, "esfera", [0.03], "ojo_rojo")
		_pz(l, "colmillo_" + s, "cabeza", Vector3(0.06 * lado, -0.06, -0.16), Vector3(10, 0, 0), "cono", [0.018, 0.0, 0.1, 5], "pinza", Vector3(0, -0.05, 0))
	_pz(l, "diadema", "capucha", Vector3(0, 0.34, 0), Vector3.ZERO, "toro", [0.12, 0.16], "dorado", Vector3.ZERO, Vector3(90, 0, 0), Vector3.ONE, {"nombre": "elite", "oculta": true})


## Cernícalo con plumas de bronce pulido: cada pluma es un espejito que junta el sol.
static func _cernicalo(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cuerpo", "raiz", Vector3(0, 1.55, 0), Vector3(-12, 0, 0), "esfera", [0.22, 0.6], "pluma_espejo", Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 1, 0.85))
	_pz(l, "pecho", "cuerpo", Vector3(0, -0.06, -0.12), Vector3.ZERO, "esfera", [0.18, 0.3], "espejo", Vector3.ZERO, Vector3.ZERO, Vector3(1, 1.1, 0.7))
	_pz(l, "cabeza", "cuerpo", Vector3(0, 0.16, -0.3), Vector3(12, 0, 0), "esfera", [0.13, 0.24], "pluma_espejo")
	_pz(l, "pico", "cabeza", Vector3(0, -0.02, -0.12), Vector3(-100, 0, 0), "cono", [0.04, 0.0, 0.14, 6], "pico", Vector3(0, 0.07, 0))
	_pz(l, "corona", "cabeza", Vector3(0, 0.12, 0.02), Vector3(-20, 0, 0), "cono", [0.05, 0.0, 0.16, 5], "espejo", Vector3(0, 0.08, 0))
	_pz(l, "halo", "cabeza", Vector3(0, 0.2, 0), Vector3.ZERO, "toro", [0.1, 0.14], "destello", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, {"nombre": "elite", "oculta": true})
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "ojo_" + s, "cabeza", Vector3(0.08 * lado, 0.03, -0.06), Vector3.ZERO, "esfera", [0.03], "destello")
		_pz(l, "ala_" + s, "cuerpo", Vector3(0.16 * lado, 0.08, -0.05), Vector3(0, 0, 8 * lado), "caja", [0.4, 0.04, 0.26], "pluma_espejo", Vector3(0.2 * lado, 0, 0))
		_pz(l, "punta_" + s, "ala_" + s, Vector3(0.4 * lado, 0, 0), Vector3(0, 12 * lado, -6 * lado), "caja", [0.36, 0.03, 0.2], "pluma_espejo", Vector3(0.18 * lado, 0, 0.02))
		for k in 5:
			_pz(l, "remera_%s%d" % [s, k], "punta_" + s, Vector3((0.06 + k * 0.07) * lado, 0, 0.1), Vector3(0, (8 + k * 8) * lado, 0), "caja", [0.06, 0.012, 0.3 - k * 0.02], "espejo", Vector3(0, 0, 0.14))
		_pz(l, "pata_" + s, "cuerpo", Vector3(0.07 * lado, -0.18, 0.04), Vector3(30, 0, 0), "cono", [0.025, 0.018, 0.22, 5], "pico", Vector3(0, -0.11, 0))
		for k in 3:
			_pz(l, "garra_%s%d" % [s, k], "pata_" + s, Vector3((k - 1) * 0.03, -0.22, 0), Vector3(-60, (k - 1) * 25, 0), "cono", [0.012, 0.0, 0.08, 4], "pinza", Vector3(0, 0.04, 0))
	for k in 5:
		_pz(l, "cola_%d" % k, "cuerpo", Vector3(0, 0.02, 0.32), Vector3(-8, (k - 2) * 14, 0), "caja", [0.07, 0.015, 0.36], "espejo" if k % 2 == 0 else "pluma_espejo", Vector3(0, 0, 0.17))


## Lo que quedó de un vidriero que se murió soplando: humo de vidrio con forma de hombre, la caña todavía en la boca.
static func _soplador(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "falda", "raiz", Vector3(0, 0.35, 0), Vector3.ZERO, "cono", [0.5, 0.26, 0.9, 12], "tela_vidriero", Vector3(0, 0.45, 0))
	for k in 6:
		var a := TAU * k / 6.0
		_pz(l, "jiron_%d" % k, "falda", Vector3(cos(a) * 0.42, 0.02, sin(a) * 0.42), Vector3(sin(a) * 18, 0, -cos(a) * 18), "cono", [0.12, 0.0, 0.45, 4], "humo_vidrio", Vector3(0, -0.2, 0))
	_pz(l, "torso", "falda", Vector3(0, 0.86, 0), Vector3(-8, 0, 0), "capsula", [0.26, 0.72], "humo_vidrio", Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(1.1, 1, 0.8))
	_pz(l, "delantal", "torso", Vector3(0, 0.25, -0.18), Vector3.ZERO, "caja", [0.36, 0.56, 0.03], "tela_vidriero")
	_pz(l, "cabeza", "torso", Vector3(0, 0.72, -0.02), Vector3(10, 0, 0), "esfera", [0.17, 0.36], "humo_vidrio")
	_pz(l, "mascara", "cabeza", Vector3(0, 0.02, -0.13), Vector3.ZERO, "caja", [0.24, 0.2, 0.04], "mascara")
	_pz(l, "boquilla", "mascara", Vector3(0, -0.06, -0.04), Vector3(-90, 0, 0), "cono", [0.04, 0.03, 0.08, 8], "mascara", Vector3(0, 0.04, 0))
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "ojo_" + s, "mascara", Vector3(0.06 * lado, 0.04, -0.025), Vector3.ZERO, "esfera", [0.025], "brasa")
		_pz(l, "mejilla_" + s, "cabeza", Vector3(0.1 * lado, -0.05, -0.08), Vector3.ZERO, "esfera", [0.07], "humo_vidrio")
		_pz(l, "brazo_" + s, "torso", Vector3(0.28 * lado, 0.52, 0), Vector3(-50, 0, 20 * lado), "capsula", [0.05, 0.42], "humo_vidrio", Vector3(0, -0.2, 0))
		_pz(l, "antebrazo_" + s, "brazo_" + s, Vector3(0, -0.42, 0), Vector3(-40, 0, -30 * lado), "capsula", [0.045, 0.38], "humo_vidrio", Vector3(0, -0.18, 0))
		_pz(l, "mano_" + s, "antebrazo_" + s, Vector3(0, -0.38, 0), Vector3.ZERO, "esfera", [0.05, 0.12], "tela_vidriero")
	_pz(l, "cana", "boquilla", Vector3(0, 0.08, 0), Vector3.ZERO, "cono", [0.018, 0.018, 1.1, 6], "cana", Vector3(0, 0.55, 0))
	_pz(l, "burbuja", "cana", Vector3(0, 1.16, 0), Vector3.ZERO, "esfera", [0.16], "brasa")
	_pz(l, "chispas", "torso", Vector3(0, 0.35, 0), Vector3.ZERO, "toro", [0.3, 0.36], "brasa", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.3, 1), {"nombre": "elite", "oculta": true})


## Cangrejo ermitaño que vive en un ánfora de las caravanas enterradas; con la pinza grande revolea las otras.
static func _cangrejo(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "anfora", "raiz", Vector3(0, 0.55, 0.18), Vector3(70, 0, 0), "cono", [0.34, 0.14, 0.9, 12], "ceramica", Vector3(0, 0.0, 0))
	_pz(l, "franja", "anfora", Vector3(0, -0.05, 0), Vector3.ZERO, "cono", [0.33, 0.3, 0.12, 12], "ceramica_pintada")
	_pz(l, "fondo", "anfora", Vector3(0, -0.45, 0), Vector3.ZERO, "esfera", [0.34, 0.3], "ceramica")
	_pz(l, "boca_anfora", "anfora", Vector3(0, 0.46, 0), Vector3.ZERO, "toro", [0.12, 0.17], "ceramica")
	for lado: float in [-1.0, 1.0]:
		_pz(l, "asa_%d" % int(lado), "anfora", Vector3(0.2 * lado, 0.32, 0), Vector3(0, 0, 90), "toro", [0.07, 0.1], "ceramica", Vector3.ZERO, Vector3.ZERO, Vector3(1, 1, 0.4))
	_pz(l, "cuerpo", "raiz", Vector3(0, 0.42, -0.3), Vector3.ZERO, "esfera", [0.24, 0.32], "caparazon_crab", Vector3.ZERO, Vector3.ZERO, Vector3(1.3, 0.8, 1))
	_pz(l, "pinza_grande", "cuerpo", Vector3(0.24, -0.02, -0.16), Vector3(0, 20, 0), "capsula", [0.07, 0.3], "caparazon_crab", Vector3(0, 0, -0.12), Vector3(90, 0, 0))
	_pz(l, "pinza_grande_b", "pinza_grande", Vector3(0, 0, -0.28), Vector3(0, -40, 0), "esfera", [0.17, 0.42], "pinza", Vector3(0, 0, -0.1), Vector3(90, 0, 0), Vector3(0.9, 1, 0.7))
	_pz(l, "dedo_grande", "pinza_grande_b", Vector3(0.04, -0.04, -0.28), Vector3(10, 0, 0), "prisma", [0.08, 0.24, 0.08], "pinza", Vector3(0, 0.1, 0), Vector3(-90, 0, 0))
	_pz(l, "pinza_chica", "cuerpo", Vector3(-0.22, -0.04, -0.16), Vector3(0, -25, 0), "capsula", [0.045, 0.22], "caparazon_crab", Vector3(0, 0, -0.09), Vector3(90, 0, 0))
	_pz(l, "pinza_chica_b", "pinza_chica", Vector3(0, 0, -0.2), Vector3(0, 30, 0), "esfera", [0.07, 0.2], "pinza", Vector3(0, 0, -0.06), Vector3(90, 0, 0))
	_pz(l, "boca", "cuerpo", Vector3(0, -0.04, -0.24), Vector3.ZERO, "caja", [0.14, 0.06, 0.04], "pinza")
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "tallo_" + s, "cuerpo", Vector3(0.07 * lado, 0.16, -0.16), Vector3(-15, 0, 12 * lado), "cono", [0.018, 0.014, 0.2, 5], "caparazon_crab", Vector3(0, 0.1, 0))
		_pz(l, "ojo_" + s, "tallo_" + s, Vector3(0, 0.21, 0), Vector3.ZERO, "esfera", [0.03], "ojo_azul")
		for k in 3:
			var n := "pata_%s%d" % [s, k]
			_pz(l, n, "cuerpo", Vector3(0.22 * lado, -0.06, -0.06 + k * 0.12), Vector3(0, (k - 1) * 22 * lado, -45 * lado), "cono", [0.035, 0.025, 0.3, 6], "caparazon_crab", Vector3(0, -0.15, 0))
			_pz(l, n + "_b", n, Vector3(0, -0.3, 0), Vector3(0, 0, 55 * lado), "cono", [0.025, 0.008, 0.32, 6], "pinza", Vector3(0, -0.16, 0))
	_pz(l, "sello", "anfora", Vector3(0, 0.1, -0.33), Vector3(90, 0, 0), "toro", [0.08, 0.12], "dorado", Vector3.ZERO, Vector3.ZERO, Vector3.ONE, {"nombre": "elite", "oculta": true})


## Diapasón de bronce que camina en tres patas de mármol: entre las dos puntas flota la nota que está por dar.
static func _diapason(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "base", "raiz", Vector3(0, 0.7, 0), Vector3.ZERO, "esfera", [0.2, 0.26], "marmol")
	for k in 3:
		var a := TAU * k / 3.0
		var n := "pata_%d" % k
		_pz(l, n, "base", Vector3(cos(a) * 0.1, -0.04, sin(a) * 0.1), Vector3(sin(a) * 28, 0, -cos(a) * 28), "cono", [0.06, 0.02, 0.74, 6], "marmol", Vector3(0, -0.37, 0))
	_pz(l, "vastago", "base", Vector3(0, 0.1, 0), Vector3.ZERO, "cono", [0.07, 0.05, 0.6, 10], "diapason", Vector3(0, 0.3, 0))
	_pz(l, "codo", "vastago", Vector3(0, 0.6, 0), Vector3.ZERO, "toro", [0.12, 0.2], "diapason", Vector3.ZERO, Vector3(0, 0, 0), Vector3(1.2, 1, 1))
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "punta_" + s, "codo", Vector3(0.16 * lado, 0.05, 0), Vector3(0, 0, -3 * lado), "caja", [0.07, 1.1, 0.12], "diapason", Vector3(0, 0.55, 0))
		_pz(l, "runa_" + s, "punta_" + s, Vector3(-0.04 * lado, 0.7, 0), Vector3.ZERO, "caja", [0.012, 0.3, 0.06], "nota")
	_pz(l, "nota", "codo", Vector3(0, 0.6, 0), Vector3.ZERO, "esfera", [0.1], "nota")
	_pz(l, "aro", "nota", Vector3.ZERO, Vector3(90, 0, 0), "toro", [0.14, 0.17], "nota")
	for k in 4:
		var a := TAU * k / 4.0
		_pz(l, "astilla_%d" % k, "codo", Vector3(cos(a) * 0.45, 0.35 + k * 0.12, sin(a) * 0.45), Vector3(k * 30, k * 50, 0), "cono", [0.04, 0.0, 0.18, 4], "cuarzo_rosa", Vector3(0, 0.09, 0))
	_pz(l, "orla", "base", Vector3(0, 0.0, 0), Vector3.ZERO, "toro", [0.24, 0.3], "dorado", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.5, 1), {"nombre": "elite", "oculta": true})


## Lagarto de las agujas: la espalda le cristalizó en cuarzo y los ojos guardan el sol que miró.
static func _basilisco(l: Array) -> void:
	_pz(l, "raiz", "", Vector3.ZERO)
	_pz(l, "cuerpo", "raiz", Vector3(0, 0.48, 0), Vector3.ZERO, "capsula", [0.24, 1.0], "basilisco_piel", Vector3.ZERO, Vector3(90, 0, 0), Vector3(1.1, 0.85, 1))
	_pz(l, "vientre", "cuerpo", Vector3(0, -0.1, 0), Vector3.ZERO, "capsula", [0.2, 0.9], "basilisco_vientre", Vector3.ZERO, Vector3(90, 0, 0), Vector3(1, 0.6, 1))
	_pz(l, "cuello", "cuerpo", Vector3(0, 0.06, -0.46), Vector3(-18, 0, 0), "capsula", [0.13, 0.36], "basilisco_piel", Vector3(0, 0, -0.14), Vector3(90, 0, 0))
	_pz(l, "cabeza", "cuello", Vector3(0, 0.02, -0.3), Vector3(18, 0, 0), "caja", [0.22, 0.14, 0.34], "basilisco_piel", Vector3(0, 0, -0.1))
	_pz(l, "mandibula", "cabeza", Vector3(0, -0.07, -0.02), Vector3(6, 0, 0), "caja", [0.2, 0.05, 0.3], "basilisco_vientre", Vector3(0, 0, -0.1))
	for lado: float in [-1.0, 1.0]:
		var s := "i" if lado < 0.0 else "d"
		_pz(l, "ojo_" + s, "cabeza", Vector3(0.1 * lado, 0.05, -0.12), Vector3.ZERO, "esfera", [0.045, 0.07], "mirada")
		_pz(l, "cuerno_" + s, "cabeza", Vector3(0.08 * lado, 0.08, 0.04), Vector3(60, 0, -15 * lado), "cono", [0.03, 0.0, 0.22, 5], "cuarzo", Vector3(0, 0.11, 0))
		for k in 2:
			var n := "pata_%s%d" % [s, k]
			_pz(l, n, "cuerpo", Vector3(0.22 * lado, -0.05, -0.3 + k * 0.6), Vector3(0, 0, -70 * lado), "capsula", [0.06, 0.3], "basilisco_piel", Vector3(0, -0.14, 0))
			_pz(l, n + "_b", n, Vector3(0, -0.28, 0), Vector3(0, 0, 70 * lado), "capsula", [0.05, 0.28], "basilisco_piel", Vector3(0, -0.13, 0))
			_pz(l, n + "_mano", n + "_b", Vector3(0, -0.28, -0.04), Vector3.ZERO, "caja", [0.14, 0.03, 0.16], "basilisco_vientre")
	var padre := "cuerpo"
	for i in 4:
		var n := "cola_%d" % i
		_pz(l, n, padre, Vector3(0, -0.02, 0.5) if i == 0 else Vector3(0, 0, 0.32), Vector3(4, 0, 0), "capsula", [0.15 - i * 0.03, 0.4], "basilisco_piel", Vector3(0, 0, 0.16), Vector3(90, 0, 0))
		padre = n
	for k in 9:
		var z := -0.36 + k * 0.1
		var alto := 0.2 + 0.18 * sin(k * 0.6)
		_pz(l, "cuarzo_%d" % k, "cuerpo", Vector3(sin(k * 2.3) * 0.08, 0.18, z), Vector3(sin(k * 1.3) * 18, k * 37, cos(k * 1.7) * 18), "cono", [0.06, 0.0, alto, 6],
			"cuarzo" if k % 3 else "cuarzo_rosa", Vector3(0, alto * 0.5, 0))
	_pz(l, "aura", "cuerpo", Vector3(0, 0.24, 0), Vector3.ZERO, "toro", [0.3, 0.36], "mirada", Vector3.ZERO, Vector3.ZERO, Vector3(1, 0.3, 2.2), {"nombre": "elite", "oculta": true})


# --- Animación ---

## Oscilación por articulación: [articulación, grados (x,y,z), fase 0..1, vueltas por ciclo].
## Posición: [articulación, "p", metros (x,y,z), fase, vueltas]. Escala: [articulación, "e", cuánto, fase, vueltas].
static func _ciclos(id: StringName) -> Dictionary:
	match id:
		&"vitralero":
			return {
				"idle": [3.0, [["torso", Vector3(3, 4, 2), 0.0, 1], ["cabeza", Vector3(4, 12, 6), 0.3, 1], ["hombro_i", Vector3(5, 0, 4), 0.0, 1], ["hombro_d", Vector3(5, 0, -4), 0.5, 1],
					["corazon", "e", 0.2, 0.0, 2], ["cadera", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [1.6, [["muslo_i", Vector3(24, 0, 0), 0.0, 1], ["muslo_d", Vector3(24, 0, 0), 0.5, 1], ["rodilla_i", Vector3(-20, 0, 0), 0.25, 1], ["rodilla_d", Vector3(-20, 0, 0), 0.75, 1],
					["hombro_i", Vector3(14, 0, 0), 0.5, 1], ["hombro_d", Vector3(14, 0, 0), 0.0, 1], ["torso", Vector3(2, 6, 4), 0.0, 1], ["cadera", "p", Vector3(0.03, 0.03, 0), 0.0, 2]]],
				"run": [1.0, [["muslo_i", Vector3(36, 0, 0), 0.0, 1], ["muslo_d", Vector3(36, 0, 0), 0.5, 1], ["rodilla_i", Vector3(-32, 0, 0), 0.25, 1], ["rodilla_d", Vector3(-32, 0, 0), 0.75, 1],
					["hombro_i", Vector3(30, 0, 10), 0.5, 1], ["hombro_d", Vector3(30, 0, -10), 0.0, 1], ["torso", Vector3(-6, 8, 3), 0.0, 2], ["cadera", "p", Vector3(0, 0.05, 0), 0.0, 2]]],
			}
		&"alacran_sal":
			var cola := []
			for i in 5:
				cola.append(["cola_%d" % i, Vector3(6, 6, 0), i * 0.1, 1])
			return {
				"idle": [2.8, cola + [["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1], ["pinza_i", Vector3(0, 10, 0), 0.0, 1], ["pinza_d", Vector3(0, -10, 0), 0.4, 1], ["vesicula", "e", 0.15, 0.0, 2]]],
				"walk": [1.0, cola + _patas8(16.0, 10.0)],
				"run": [0.55, cola + _patas8(26.0, 18.0)],
			}
		&"culebra_duna":
			var ondas := []
			for i in 6:
				ondas.append(["cola_%d" % i, Vector3(0, 16, 4), i * 0.13, 1])
			return {
				"idle": [2.6, ondas + [["cuello_0", Vector3(4, 8, 0), 0.0, 1], ["cuello_1", Vector3(5, 10, 0), 0.15, 1], ["capucha", "e", 0.08, 0.0, 1], ["mandibula", Vector3(8, 0, 0), 0.0, 3]]],
				"walk": [1.3, ondas + [["cuello_0", Vector3(6, 14, 0), 0.0, 1], ["ancla", "p", Vector3(0.06, 0.0, 0), 0.0, 1], ["cabeza", Vector3(0, 10, 0), 0.5, 1]]],
				"run": [0.75, ondas + [["cola_1", Vector3(0, 26, 0), 0.1, 1], ["cola_3", Vector3(0, 26, 0), 0.4, 1], ["cuello_0", Vector3(-12, 0, 0), 0.0, 1], ["ancla", "p", Vector3(0.1, 0.02, 0), 0.0, 2]]],
			}
		&"cernicalo_espejo":
			return {
				"idle": [1.4, [["ala_i", Vector3(0, 0, 30), 0.0, 2], ["ala_d", Vector3(0, 0, -30), 0.0, 2], ["punta_i", Vector3(0, 0, 18), 0.1, 2], ["punta_d", Vector3(0, 0, -18), 0.1, 2],
					["cuerpo", "p", Vector3(0, 0.08, 0), 0.0, 1], ["cabeza", Vector3(6, 20, 0), 0.3, 1]]],
				"walk": [1.0, [["ala_i", Vector3(0, 0, 36), 0.0, 2], ["ala_d", Vector3(0, 0, -36), 0.0, 2], ["punta_i", Vector3(0, 0, 22), 0.1, 2], ["punta_d", Vector3(0, 0, -22), 0.1, 2],
					["cuerpo", Vector3(-6, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0.06, 0.1, 0), 0.0, 1]]],
				"run": [0.7, [["ala_i", Vector3(0, 0, 44), 0.0, 2], ["ala_d", Vector3(0, 0, -44), 0.0, 2], ["punta_i", Vector3(0, 0, 28), 0.1, 2], ["punta_d", Vector3(0, 0, -28), 0.1, 2],
					["cuerpo", Vector3(-18, 0, 0), 0.0, 1], ["cola_2", Vector3(10, 0, 0), 0.0, 1]]],
			}
		&"soplador_hueco":
			var jirones := []
			for k in 6:
				jirones.append(["jiron_%d" % k, Vector3(12, 0, 8), k / 6.0, 1])
			return {
				"idle": [2.4, jirones + [["torso", "p", Vector3(0, 0.06, 0), 0.0, 1], ["cabeza", Vector3(6, 10, 4), 0.2, 1], ["burbuja", "e", 0.3, 0.0, 1], ["brazo_i", Vector3(4, 0, 0), 0.0, 1], ["brazo_d", Vector3(4, 0, 0), 0.5, 1]]],
				"walk": [1.4, jirones + [["falda", "p", Vector3(0.04, 0.08, 0), 0.0, 1], ["torso", Vector3(6, 4, 6), 0.0, 1], ["burbuja", "e", 0.2, 0.0, 2]]],
				"run": [0.9, jirones + [["falda", Vector3(-12, 0, 0), 0.0, 1], ["falda", "p", Vector3(0, 0.12, 0), 0.0, 2], ["torso", Vector3(-10, 0, 0), 0.0, 1]]],
			}
		&"cangrejo_anfora":
			var patas := []
			for s: String in ["i", "d"]:
				for k in 3:
					patas.append(["pata_%s%d" % [s, k], Vector3(0, 16, 12 * (-1.0 if s == "i" else 1.0)), (0.0 if (k % 2 == 0) == (s == "i") else 0.5), 1])
			return {
				"idle": [2.6, [["anfora", Vector3(3, 0, 3), 0.0, 1], ["tallo_i", Vector3(10, 0, 6), 0.0, 1], ["tallo_d", Vector3(10, 0, -6), 0.5, 1], ["pinza_chica_b", Vector3(0, 16, 0), 0.0, 2],
					["cuerpo", "p", Vector3(0, 0.015, 0), 0.0, 1]]],
				"walk": [1.0, patas + [["anfora", Vector3(0, 0, 6), 0.0, 1], ["cuerpo", "p", Vector3(0.03, 0.02, 0), 0.0, 2]]],
				"run": [0.6, patas + [["anfora", Vector3(0, 0, 10), 0.0, 2], ["pinza_grande", Vector3(10, 0, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.04, 0), 0.0, 2]]],
			}
		&"diapason_eco":
			return {
				"idle": [1.8, [["punta_i", Vector3(0, 0, 3), 0.0, 6], ["punta_d", Vector3(0, 0, -3), 0.0, 6], ["nota", "e", 0.3, 0.0, 2], ["vastago", Vector3(2, 6, 2), 0.0, 1],
					["base", "p", Vector3(0, 0.03, 0), 0.0, 1]]],
				"walk": [1.2, [["pata_0", Vector3(20, 0, 0), 0.0, 1], ["pata_1", Vector3(20, 0, 0), 0.33, 1], ["pata_2", Vector3(20, 0, 0), 0.66, 1], ["base", "p", Vector3(0, 0.05, 0), 0.0, 3],
					["vastago", Vector3(5, 0, 5), 0.0, 1], ["nota", "e", 0.2, 0.0, 3]]],
				"run": [0.75, [["pata_0", Vector3(32, 0, 0), 0.0, 1], ["pata_1", Vector3(32, 0, 0), 0.33, 1], ["pata_2", Vector3(32, 0, 0), 0.66, 1], ["base", "p", Vector3(0, 0.08, 0), 0.0, 3],
					["vastago", Vector3(-10, 0, 0), 0.0, 1]]],
			}
		&"basilisco_cuarzo":
			var cola := []
			for i in 4:
				cola.append(["cola_%d" % i, Vector3(0, 12, 0), i * 0.12, 1])
			return {
				"idle": [3.2, cola + [["cuerpo", "p", Vector3(0, 0.012, 0), 0.0, 1], ["cuello", Vector3(4, 14, 0), 0.0, 1], ["cabeza", Vector3(6, 0, 0), 0.4, 1], ["mandibula", Vector3(6, 0, 0), 0.0, 4]]],
				"walk": [1.2, cola + [["pata_i0", Vector3(0, 30, 0), 0.0, 1], ["pata_d1", Vector3(0, -30, 0), 0.0, 1], ["pata_d0", Vector3(0, -30, 0), 0.5, 1], ["pata_i1", Vector3(0, 30, 0), 0.5, 1],
					["cuerpo", Vector3(0, 10, 0), 0.0, 1]]],
				"run": [0.65, cola + [["pata_i0", Vector3(0, 44, 0), 0.0, 1], ["pata_d1", Vector3(0, -44, 0), 0.0, 1], ["pata_d0", Vector3(0, -44, 0), 0.5, 1], ["pata_i1", Vector3(0, 44, 0), 0.5, 1],
					["cuerpo", Vector3(0, 16, 0), 0.0, 1], ["cuerpo", "p", Vector3(0, 0.03, 0), 0.0, 2]]],
			}
	return {}


## Ocho patas: dos tetrápodos alternados.
static func _patas8(amp: float, alza: float) -> Array:
	var out := [["cuerpo", "p", Vector3(0, 0.02, 0), 0.0, 2], ["cuerpo", Vector3(0, 3, 2), 0.0, 1]]
	for s: String in ["i", "d"]:
		for k in 4:
			var fase := 0.0 if (k % 2 == 0) == (s == "i") else 0.5
			out.append(["pata_%s%d" % [s, k], Vector3(0, amp, alza * (-1.0 if s == "i" else 1.0)), fase, 1])
	return out


## Golpes, sacudón, muerte, aparición y amenaza: poses clave por tiempo. [t, {articulación: grados | "p:art": metros | "e:art": escala}].
static func _poses(id: StringName) -> Dictionary:
	var hit := "torso"
	var o := {}
	match id:
		&"vitralero":
			o["attack_a"] = [1.4, [[0.0, {}], [0.6, {"hombro_d": Vector3(-150, 0, -10), "torso": Vector3(-10, -20, 0), "e:corazon": Vector3(1.6, 1.6, 1.6)}],
				[0.8, {"hombro_d": Vector3(-60, 0, 10), "torso": Vector3(14, 20, 0)}], [1.4, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.9, {"hombro_i": Vector3(-90, 0, -40), "hombro_d": Vector3(-90, 0, 40), "torso": Vector3(-14, 0, 0), "e:corazon": Vector3(2.0, 2.0, 2.0)}],
				[1.15, {"hombro_i": Vector3(-20, 0, 60), "hombro_d": Vector3(-20, 0, -60), "torso": Vector3(10, 0, 0)}], [1.8, {}]]]
		&"alacran_sal":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"cola_2": Vector3(-30, 0, 0), "cola_3": Vector3(-30, 0, 0), "vesicula": Vector3(-20, 0, 0)}],
				[0.72, {"cola_1": Vector3(40, 0, 0), "cola_2": Vector3(40, 0, 0), "cola_4": Vector3(30, 0, 0)}], [1.2, {}]]]
			o["attack_b"] = [1.7, [[0.0, {}], [0.85, {"brazo_i": Vector3(0, -40, 0), "brazo_d": Vector3(0, 40, 0), "p:cuerpo": Vector3(0, -0.08, 0), "e:vesicula": Vector3(1.5, 1.5, 1.5)}],
				[1.05, {"brazo_i": Vector3(0, 30, 0), "brazo_d": Vector3(0, -30, 0), "p:cuerpo": Vector3(0, 0.1, 0)}], [1.7, {}]]]
		&"culebra_duna":
			hit = "cuello_1"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"cuello_0": Vector3(-20, 0, 0), "cuello_1": Vector3(-25, 0, 0), "e:capucha": Vector3(1.3, 1.3, 1.3)}],
				[0.72, {"cuello_0": Vector3(35, 0, 0), "cuello_1": Vector3(30, 0, 0), "mandibula": Vector3(40, 0, 0)}], [1.2, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.7, {"p:ancla": Vector3(0, -0.9, 0), "cuello_0": Vector3(30, 0, 0)}], [1.1, {"p:ancla": Vector3(0, -0.9, 0), "ancla": Vector3(0, 180, 0)}],
				[1.35, {"p:ancla": Vector3(0, 0.1, 0), "e:capucha": Vector3(1.4, 1.4, 1.4)}], [1.8, {}]]]
		&"cernicalo_espejo":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"ala_i": Vector3(0, 0, -40), "ala_d": Vector3(0, 0, 40), "p:cuerpo": Vector3(0, 0.3, 0.3)}],
				[0.75, {"cuerpo": Vector3(40, 0, 0), "p:cuerpo": Vector3(0, -0.5, -0.8), "ala_i": Vector3(0, 0, 50), "ala_d": Vector3(0, 0, -50)}], [1.2, {}]]]
			o["attack_b"] = [1.7, [[0.0, {}], [0.85, {"ala_i": Vector3(0, -50, 20), "ala_d": Vector3(0, 50, -20), "cuerpo": Vector3(-30, 0, 0), "e:pecho": Vector3(1.4, 1.4, 1.4)}],
				[1.1, {"ala_i": Vector3(0, 30, 50), "ala_d": Vector3(0, -30, -50)}], [1.7, {}]]]
		&"soplador_hueco":
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"torso": Vector3(-16, 0, 0), "e:burbuja": Vector3(1.8, 1.8, 1.8)}], [0.8, {"torso": Vector3(18, 0, 0), "e:burbuja": Vector3(0.5, 0.5, 0.5)}], [1.3, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.9, {"torso": Vector3(-24, 0, 0), "cabeza": Vector3(-20, 0, 0), "e:burbuja": Vector3(2.6, 2.6, 2.6), "e:torso": Vector3(1.15, 1.15, 1.15)}],
				[1.2, {"torso": Vector3(10, 0, 0), "e:burbuja": Vector3(0.3, 0.3, 0.3)}], [1.9, {}]]]
		&"cangrejo_anfora":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"pinza_grande": Vector3(0, 40, 0), "pinza_grande_b": Vector3(0, 30, 0), "dedo_grande": Vector3(-30, 0, 0)}],
				[0.72, {"pinza_grande": Vector3(0, -40, 0), "pinza_grande_b": Vector3(0, -30, 0), "dedo_grande": Vector3(10, 0, 0)}], [1.2, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.85, {"pinza_grande": Vector3(-70, 0, 0), "anfora": Vector3(-20, 0, 0), "p:cuerpo": Vector3(0, -0.06, 0.1)}],
				[1.1, {"pinza_grande": Vector3(60, 0, 0), "anfora": Vector3(10, 0, 0)}], [1.8, {}]]]
		&"diapason_eco":
			hit = "vastago"
			o["attack_a"] = [1.3, [[0.0, {}], [0.6, {"vastago": Vector3(-20, 0, 0), "punta_i": Vector3(0, 0, 10), "punta_d": Vector3(0, 0, -10)}],
				[0.75, {"vastago": Vector3(25, 0, 0), "punta_i": Vector3(0, 0, -6), "punta_d": Vector3(0, 0, 6), "e:nota": Vector3(2.0, 2.0, 2.0)}], [1.3, {}]]]
			o["attack_b"] = [1.8, [[0.0, {}], [0.5, {"e:nota": Vector3(1.6, 1.6, 1.6), "codo": Vector3(0, 40, 0)}], [1.0, {"e:nota": Vector3(1.8, 1.8, 1.8), "codo": Vector3(0, 120, 0)}],
				[1.4, {"e:nota": Vector3(2.2, 2.2, 2.2), "codo": Vector3(0, 240, 0)}], [1.8, {}]]]
		&"basilisco_cuarzo":
			hit = "cuerpo"
			o["attack_a"] = [1.2, [[0.0, {}], [0.55, {"cuello": Vector3(-20, 0, 0), "cabeza": Vector3(-20, 0, 0)}], [0.72, {"cuello": Vector3(25, 0, 0), "mandibula": Vector3(35, 0, 0), "p:cuerpo": Vector3(0, 0, -0.25)}], [1.2, {}]]]
			o["attack_b"] = [1.9, [[0.0, {}], [0.9, {"cuello": Vector3(-30, -40, 0), "cabeza": Vector3(-10, 0, 0), "e:ojo_i": Vector3(1.6, 1.6, 1.6), "e:ojo_d": Vector3(1.6, 1.6, 1.6)}],
				[1.3, {"cuello": Vector3(-30, 40, 0)}], [1.9, {}]]]
	var cae := Vector3(0, -1.4, 0) if id == &"cernicalo_espejo" else Vector3(0, -0.15, 0)
	var echa := Vector3(0, 0, 80) if id in [&"alacran_sal", &"cangrejo_anfora", &"basilisco_cuarzo"] else Vector3(-80, 0, 0)
	return _comunes(o, hit, cae, echa)


## Lo que hacen todas igual: recibir, tambalear, caer, aparecer y provocar.
static func _comunes(o: Dictionary, hit: String, cae: Vector3, echa: Vector3) -> Dictionary:
	o["hit"] = [0.4, [[0.0, {}], [0.1, {hit: Vector3(14, 0, 6)}], [0.4, {}]]]
	o["stagger"] = [0.9, [[0.0, {}], [0.2, {hit: Vector3(22, 0, -10), "p:raiz": Vector3(0, -0.05, 0.1)}], [0.6, {hit: Vector3(10, 0, 8)}], [0.9, {}]]]
	o["death"] = [1.4, [[0.0, {}], [0.3, {hit: Vector3(18, 0, 10)}], [1.0, {"raiz": echa, "p:raiz": cae}], [1.4, {"raiz": echa, "p:raiz": cae + Vector3(0, -0.12, 0)}]]]
	o["spawn"] = [1.2, [[0.0, {"p:raiz": Vector3(0, -1.8, 0)}], [0.8, {"p:raiz": Vector3(0, 0.08, 0)}], [1.2, {}]]]
	o["taunt"] = [1.6, [[0.0, {}], [0.5, {hit: Vector3(-20, 0, 0)}], [0.8, {hit: Vector3(-25, 12, 0)}], [1.1, {hit: Vector3(-25, -12, 0)}], [1.6, {}]]]
	return o


func _libro() -> AnimationLibrary:
	if _libros.has(especie):
		return _libros[especie]
	var lib := AnimationLibrary.new()
	var hechas := {} ## nombre -> [Animation, pistas por articulación]
	var ciclos := _andares()
	for nombre: String in ciclos:
		var cache := {}
		hechas[nombre] = [_ciclo(ciclos[nombre][0], ciclos[nombre][1], cache), cache]
	var poses := _golpes()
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
