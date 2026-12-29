class_name BossKit
extends RefCounted
## Datos de la pelea de cada jefe (escenario, cobertura, fase final, puntos débiles) y la geometría pura.

## cover: [nombre, elemento]. ritual: [aparato, aviso]. pattern: [dibujo, aviso].
## parts: [nombre, posición en (radios, altura, radios), ataque que pierde, color].
const DATA := {
	&"custodio": {"cover": ["Aliento de ceniza", &"fuego"], "ritual": [&"palanca", "¡La pira se enciende! Bajá las palancas."],
		"pattern": [&"wall", "¡Muro de brasas! Buscá el hueco."],
		"parts": [["Brazo del mazo", Vector3(-1.45, 0.52, 0), "barrido", Color(1.0, 0.5, 0.1)], ["Fragua de la espalda", Vector3(0, 0.66, 1.4), "brasas", Color(1.0, 0.25, 0.05)]]},
	&"capitan_ferro": {"cover": ["Salva de la compañía", &"fisico"], "ritual": [&"brasero", "¡Se prende fuego! Volcá los braseros."],
		"pattern": [&"cross", "¡Cruz de acero! Salí de las líneas."],
		"parts": [["Hombrera del escudo", Vector3(-1.5, 0.72, 0), "escudazo", Color(0.8, 0.75, 0.6)], ["Pierna de la carga", Vector3(1.5, 0.3, 0), "carga", Color(0.9, 0.4, 0.2)]]},
	&"coloso_prismatico": {"cover": ["Resonancia", &"arcano"], "ritual": [&"cristal", "¡Un cristal entra en resonancia! Rompelo."],
		"pattern": [&"meteor", "¡Caen esquirlas! No te quedes quieto."],
		"parts": [["Puño de cuarzo", Vector3(-1.45, 0.34, -0.3), "punetazo", Color(0.4, 0.9, 1.0)], ["Lente del prisma", Vector3(0, 0.75, -1.35), "rayo_prisma", Color(0.8, 0.45, 1.0)]]},
	&"coloso_lunar": {"cover": ["Eclipse lunar", &"gravedad"], "ritual": [&"cristal", "¡La luna llama! Rompé los cristales."],
		"pattern": [&"closing", "¡La órbita se cierra! Andá al centro."],
		"parts": [["Puño menguante", Vector3(-1.45, 0.34, -0.3), "punetazo", Color(0.7, 0.8, 1.0)], ["Núcleo lunar", Vector3(0, 0.62, 1.35), "golpe_gravedad", Color(0.55, 0.6, 1.0)]]},
	&"gran_inquisidor": {"cover": ["Juicio de luz", &"arcano"], "ritual": [&"palanca", "¡La campana del juicio! Trabá las palancas."],
		"pattern": [&"cross", "¡Cruz del juramento! Salí de las líneas."],
		"parts": [["Libro de sellos", Vector3(-1.8, 0.55, 0), "sello", Color(1.0, 0.9, 0.5)], ["Brazo de la estocada", Vector3(1.8, 0.62, 0), "estocada", Color(1.0, 0.5, 0.3)]]},
	&"archimaga_selene": {"cover": ["Noche sin fondo", &"oscuridad"], "ritual": [&"cristal", "¡Anclas del vacío! Rompelas."],
		"pattern": [&"closing", "¡El piso se cierra! Andá al centro."],
		"parts": [["Orbe cautivo", Vector3(-1.8, 0.8, 0), "orbes", Color(0.6, 0.35, 1.0)], ["Velo del paso", Vector3(0, 0.6, 1.8), "paso_del_vacio", Color(0.3, 0.2, 0.9)]]},
	&"madre_ecos": {"cover": ["Gran lamento", &"veneno"], "ritual": [&"pilar", "¡Tirale encima los pilares flojos!"],
		"pattern": [&"meteor", "¡Los ecos te siguen! Seguí moviéndote."],
		"parts": [["Saco de bilis", Vector3(-1.4, 0.45, 0), "bilis", Color(0.5, 0.95, 0.3)], ["Garganta del eco", Vector3(0, 0.7, -1.4), "ecos", Color(0.4, 0.95, 0.85)]]},
	&"primer_arcanista": {"cover": ["Palabra final", &"arcano"], "ritual": [&"brasero", "¡Se escribe solo! Apagá los tres signos."],
		"pattern": [&"rings", "¡Ondas de tinta! Cruzalas a tiempo."],
		"parts": [["Mano que escribe", Vector3(-1.7, 0.6, 0), "recitar", Color(1.0, 0.3, 0.75)], ["Página suelta", Vector3(1.7, 0.75, 0), "pulso", Color(1.0, 0.7, 0.9)]]},
	&"devorador_estrellas": {"cover": ["Pulso estelar", &"arcano"], "ritual": [&"cristal", "Rompé el núcleo violeta antes de la descarga."],
		"pattern": [&"rings", "¡Último eclipse! Cruzá las ondas."],
		"parts": [["Garra del hambre", Vector3(-2.0, 0.5, -0.4), "barrido", Color(0.75, 0.4, 1.0)], ["Fauce menor", Vector3(2.0, 0.5, -0.4), "brasas", Color(1.0, 0.35, 0.5)]]},
}
const FALLBACK := &"custodio"
const COVER_WARN := 3.0
const RITUAL_TIME := 9.0
const STRIKE_WARN := 2.0
const COVER_RADIUS := 0.9

static func of(id: StringName) -> Dictionary:
	return DATA.get(id, DATA[FALLBACK])

## Mecánicas abiertas en una fase, de la más vieja a la más nueva: cada fase suma una distinta.
static func moves(phase: int) -> Array[StringName]:
	var all: Array[StringName] = [&"ritual", &"cover", &"pattern"]
	return all.slice(0, clampi(phase - 1, 0, 3))

## ¿Hay una cobertura entre el origen y el blanco? (en planta)
static func shadowed(origin: Vector3, at: Vector3, covers: Array, radius: float = COVER_RADIUS) -> bool:
	var a := Vector2(origin.x, origin.z)
	var b := Vector2(at.x, at.z)
	var ab := b - a
	if ab.length_squared() < 0.01:
		return false
	for c: Vector3 in covers:
		var p := Vector2(c.x, c.z)
		var t := (p - a).dot(ab) / ab.length_squared()
		if t > 0.0 and t < 1.0 and p.distance_to(a + ab * t) <= radius:
			return true
	return false

## Golpes de la fase final: [{at: desplazamiento desde el centro de la arena, radius, delay}]. `who`: el jugador, relativo al centro.
static func pattern(kind: StringName, who: Vector3, arena: float, roll: float = 0.0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var reach := minf(arena, 12.0)
	var add := func(at: Vector3, radius: float, delay: float) -> void:
		if Vector2(at.x, at.z).length() <= arena + 0.5:
			out.append({"at": at, "radius": radius, "delay": STRIKE_WARN + delay})
	match kind:
		&"wall": # tres filas que avanzan; queda una columna libre
			var gap := int(roll * 5.0) % 5 - 2
			for row in 3:
				for col in range(-2, 3):
					if col != gap:
						add.call(Vector3(col * reach * 0.3, 0, (row - 1) * reach * 0.45), 1.6, row * 0.9)
		&"cross":
			add.call(who, 1.5, 0.0)
			for i in range(1, 4):
				for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
					add.call(who + dir * i * 2.4, 1.3, i * 0.2)
		&"meteor":
			for i in 6:
				add.call(who + Vector3.RIGHT.rotated(Vector3.UP, i * 2.4 + roll * TAU) * (i % 3) * 1.8, 2.0, i * 0.45)
		&"closing", &"rings": # anillos: de afuera hacia adentro o al revés
			for ring in 3:
				var d := reach * (0.85 - ring * 0.25 if kind == &"closing" else 0.3 + ring * 0.25)
				for i in 8:
					add.call(Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 8.0 + ring * 0.4) * d, 1.4, ring * 1.1)
	return out

# --- Aspecto del escenario (mallas y materiales compartidos) ---

static var _meshes: Dictionary = {}

static func stone() -> StandardMaterial3D:
	if not _meshes.has(&"piedra"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.27, 0.25, 0.24)
		m.roughness = 0.95
		_meshes[&"piedra"] = m
	return _meshes[&"piedra"]

static func glow(color: Color) -> StandardMaterial3D:
	var key := "glow" + color.to_html()
	if not _meshes.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color.darkened(0.45)
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 2.2
		m.roughness = 0.3
		_meshes[key] = m
	return _meshes[key]

## Cilindro facetado (con top 0 es un cuerno o una punta).
static func taper(bottom: float, top: float, height: float, material: Material, sides: int = 7) -> MeshInstance3D:
	var key := "t%.3f/%.3f/%.3f/%d/%d" % [bottom, top, height, sides, material.get_instance_id()]
	if not _meshes.has(key):
		var m := CylinderMesh.new()
		m.bottom_radius = bottom
		m.top_radius = top
		m.height = height
		m.radial_segments = sides
		m.rings = 1
		m.material = material
		_meshes[key] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[key]
	return mi

static func ring(radius: float, material: Material) -> MeshInstance3D:
	var key := "r%.2f/%d" % [radius, material.get_instance_id()]
	if not _meshes.has(key):
		var m := TorusMesh.new()
		m.inner_radius = radius - 0.03
		m.outer_radius = radius + 0.03
		m.rings = 16
		m.ring_segments = 5
		m.material = material
		_meshes[key] = m
	var mi := MeshInstance3D.new()
	mi.mesh = _meshes[key]
	return mi

## Cristal: dos puntas unidas por la base.
static func gem(radius: float, height: float, material: Material) -> Node3D:
	var n := Node3D.new()
	for side: float in [1.0, -1.0]:
		var half := taper(radius, 0.0, height * 0.5, material, 6)
		half.position.y = side * height * 0.25
		half.rotation.z = 0.0 if side > 0.0 else PI
		n.add_child(half)
	return n

static func _at(parent: Node3D, child: Node3D, pos: Vector3, turn := Vector3.ZERO) -> void:
	child.position = pos
	child.rotation = turn
	parent.add_child(child)

static func cover() -> Node3D:
	var n := Node3D.new()
	_at(n, taper(0.95, 0.6, 2.4, stone()), Vector3(0, 1.2, 0))
	_at(n, taper(0.5, 0.0, 0.8, stone(), 5), Vector3(0.18, 2.7, 0.1), Vector3(0, 0, -0.2))
	_at(n, taper(0.4, 0.25, 0.9, stone(), 5), Vector3(-0.7, 0.45, 0.2), Vector3(0, 0, 0.35))
	return n

static func device(kind: StringName, color: Color) -> Node3D:
	var n := Node3D.new()
	match kind:
		&"palanca":
			_at(n, taper(0.55, 0.45, 0.35, stone()), Vector3(0, 0.18, 0))
			_at(n, taper(0.07, 0.07, 1.4, stone()), Vector3(0.25, 0.85, 0), Vector3(0, 0, -0.45))
			_at(n, gem(0.2, 0.4, glow(color)), Vector3(0.55, 1.5, 0))
		&"brasero":
			_at(n, taper(0.18, 0.35, 0.9, stone()), Vector3(0, 0.45, 0))
			_at(n, taper(0.35, 0.65, 0.45, stone()), Vector3(0, 1.1, 0))
			_at(n, taper(0.42, 0.0, 1.0, glow(color), 6), Vector3(0, 1.8, 0))
		&"pilar":
			_at(n, taper(0.55, 0.45, 3.6, stone()), Vector3(0, 1.8, 0), Vector3(0, 0, 0.08))
			_at(n, taper(0.7, 0.6, 0.4, stone()), Vector3(-0.15, 3.7, 0))
			_at(n, gem(0.16, 0.7, glow(color)), Vector3(0, 1.2, -0.55))
		_:
			_at(n, taper(0.6, 0.35, 0.5, stone()), Vector3(0, 0.25, 0))
			_at(n, gem(0.45, 1.7, glow(color)), Vector3(0, 1.35, 0))
	return n
