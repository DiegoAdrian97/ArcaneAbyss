extends "res://tests/test_case.gd"
## Modelos de tools/arte/objetos.py: existen, están dentro de tope, las plantillas no deforman medidas y los clips terminan.

const MADE := ["nido", "muneco", "pedestal", "inscripcion", "atajo_arbol", "atajo_reja", "atajo_puerta", "umbral", "banco_carpintero"]
const TOOLS := ["martillo", "cuchillo", "pluma", "cucharon", "azada", "hacha", "pico", "monedas", "lanza", "cana"]

func test_modelos() -> void:
	for id: String in MADE + TOOLS + ["plataforma_elevador", "palanca_base", "palanca_mango", "campana", "malacate", "diana", "globo"]:
		var mesh := Props.mesh(id)
		var tris := mesh.get_faces().size() / 3
		ok(tris >= 300 and tris <= 5000, "%s: %d triángulos" % [id, tris])
		for i in mesh.get_surface_count():
			ok(mesh.surface_get_material(i) != null, "%s sin material %d" % [id, i])
	for id: String in MADE:
		var n := Props.model(id, Vector3.ONE, Color.WHITE)
		ok(n.get_child_count() == 1 and (n.get_child(0) as MeshInstance3D).mesh == Props.mesh(id), "%s sigue saliendo de cajas" % id)
		n.free()

func test_medidas() -> void:
	var arbol := Props.mesh("atajo_arbol").get_aabb()
	ok(absf(arbol.position.y) < 0.1 and arbol.end.y > 5.7 and arbol.end.y < 6.6, "árbol de 6 m: %s" % arbol)
	var puerta := Props.mesh("atajo_puerta").get_aabb()
	ok(absf(puerta.size.x - 2.4) < 0.05 and absf(puerta.size.y - 2.7) < 0.05, "puerta: %s" % puerta)
	var poste := Props.mesh("maniqui_poste").get_aabb()
	ok(absf(poste.size.y - 1.0) < 0.02, "poste de 1 m")

func test_plantillas() -> void:
	var kit := RegionKit.new()
	for q: Array in [[kit.box(Vector3(2.0, 0.2, 0.05), "madera_viga"), Vector3(2.0, 0.2, 0.05)],
			[kit.box(Vector3(4.0, 3.0, 2.0), "piedra_tallada"), Vector3(4.0, 3.0, 2.0)]]:
		var mi := q[0] as MeshInstance3D
		ok(mi.mesh.get_aabb().size.is_equal_approx(q[1]), "caja %s: %s" % [q[1], mi.mesh.get_aabb().size])
		ok(absf(mi.mesh.get_aabb().position.y) < 0.001, "apoyada en la base")
		var arrays := mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var hacia_adentro := 0
		for i in verts.size():
			if normals[i].dot(verts[i] - Vector3(0, (q[1] as Vector3).y * 0.5, 0)) <= 0.0:
				hacia_adentro += 1
		eq(hacia_adentro, 0, "normales hacia afuera")
		mi.free()
	var tronco := kit.cylinder(0.3, 0.5, 2.0, "madera_viga")
	ok(absf(tronco.mesh.get_aabb().size.y - 2.0) < 0.001, "cilindro de 2 m")
	tronco.free()
	var roca := kit.boulder(Vector3(2, 1, 2), "roca", 7)
	var size := roca.mesh.get_aabb().size
	ok(size.x > 1.4 and size.x < 3.2 and size.y > 0.6 and size.y < 1.6, "peñasco: %s" % size)
	roca.free()

func test_clips() -> void:
	for id: StringName in [&"cofre_tapa", &"puerta", &"reja", &"palanca", &"arbol"]:
		var a := Props.clip(id)
		ok(absf(Props.progress(a, 0.0)) < 0.001, "%s arranca cerrado" % id)
		ok(absf(Props.progress(a, a.length) - 1.0) < 0.001, "%s termina abierto" % id)
	ok(Props.progress(Props.clip(&"cofre_tapa"), 0.58) > 1.08, "la tapa rebota")
	ok(Props.progress(Props.clip(&"cofre_tapa"), 0.25) < 0.01, "la tapa espera a las manos")

func test_fauna() -> void:
	for kind: int in FaunaChica.NAMES.size():
		var tris := FaunaChica._mesh(kind).get_faces().size() / 3
		ok(tris >= 300 and tris <= 1800, "%s: %d" % [FaunaChica.NAMES[kind], tris])
	var arrays := FaunaChica._mesh(FaunaChica.Kind.LIEBRE).surface_get_arrays(0)
	var uv2: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var parts: Dictionary = {}
	for u in uv2:
		parts[int(u.y * 8.0 + 0.5)] = true
	for part: int in [0, 1, 2, 3, 4, 5]:
		ok(parts.has(part), "la liebre tiene la parte %d para animar" % part)
	var bird := Fauna._wings().surface_get_arrays(0)
	var reach := 0.0
	var uv: PackedVector2Array = bird[Mesh.ARRAY_TEX_UV]
	for u in uv:
		reach = maxf(reach, u.x)
	ok(reach > 0.9, "el ave tiene alas marcadas")

func test_jefes_sin_primitivas() -> void:
	for f in DirAccess.get_files_at("res://data/enemy"):
		var def := load("res://data/enemy/" + f.trim_suffix(".remap")) as EnemyDefinition
		ok(EnemyFactory._model_path(def) != "", "%s usaría el modelo de primitivas" % def.id)
