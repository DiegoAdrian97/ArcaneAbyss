extends "res://tests/test_case.gd"
## PBR: toda superficie sólida de los modelos del juego sale con relieve y rugosidad; metales y sondas coherentes.

## Superficies que viste el código que instancia el modelo (ropa, jefes, rotos, frascos, anillos, carteles lejanos).
const DRESSED: Array[String] = ["armadura", "brillo", "piel", "ropa", "liquido", "vidrio", "exterior", "interior", "metal", "gema", "bicho"]
## Archivos cuyos StandardMaterial3D son luz, humo, chispa, haz, fantasma o un marcador de lugar.
const EFFECTS: Array[String] = ["mind_effect", "impact_response", "vfx_body", "technique_art", "region_kit", "poi_abismo_frase",
	"poi_abismo_salto", "poi_abismo_puente", "fauna", "room_composer", "light_orb", "combat_resolver", "class_trial", "ambiente_fx",
	"flame_fx", "atmosphere", "enemy_fx", "combat_controller", "waterfall", "props", "material_library", "combat"]


func _solid_ok(m: Material) -> bool:
	if m is ShaderMaterial:
		var s := m as ShaderMaterial
		var shader := s.shader.resource_path.get_file()
		if shader in ["entorno.gdshader", "lava.gdshader", "cristal.gdshader"]:
			return s.get_shader_parameter(&"normal_tex") != null and s.get_shader_parameter(&"orm_tex") != null
		if shader == "follaje.gdshader":
			return bool(s.get_shader_parameter(&"con_relieve"))
		if shader == "pasto.gdshader":
			return s.get_shader_parameter(&"detalle_tex") != null
		return true # agua, llama, grieta
	var b := m as BaseMaterial3D
	return b != null and b.normal_texture != null and b.roughness_texture != null


func _files(dir: String, ext: String, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(ext):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		_files(dir + "/" + d, ext, out)


func test_modelos_con_material() -> void:
	var glbs: Array[String] = []
	for d: String in ["env", "bosses", "rotos", "nat", "fauna"]:
		_files("res://assets/models/" + d, ".glb", glbs)
	var missing := {}
	for path in glbs:
		var n := (load(path) as PackedScene).instantiate()
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count():
				var name := String(MaterialLibrary._surface_name(mi.mesh, i))
				if name.begins_with("imp_") or name in DRESSED:
					continue
				var m := MaterialLibrary.get_material(StringName(name))
				if m == null or not _solid_ok(m):
					missing[name] = path.get_file()
		n.free()
	ok(missing.is_empty(), "sin PBR: %s" % missing)


func test_materiales_por_codigo() -> void:
	var sources: Array[String] = []
	_files("res://src", ".gd", sources)
	var bare: Array[String] = []
	for path in sources:
		var name := path.get_file().get_basename()
		if name in EFFECTS or name.contains("cordillera") or name.begins_with("poi_marjal"):
			continue
		var code := FileAccess.get_file_as_string(path)
		if code.contains("StandardMaterial3D.new()") and not code.contains("MaterialLibrary.relieve("):
			bare.append(name)
	ok(bare.is_empty(), "materiales planos: %s" % [bare])
	ok(_solid_ok(Rotos.mate(Color.RED)), "escombros sin relieve")
	ok(_solid_ok(BossKit.stone()), "piedra de jefe sin relieve")


func test_juegos_nuevos_y_metales() -> void:
	for set_name: String in ["membrana", "colmillo", "pelaje", "plumas", "piel_bicho", "piedra_partida"]:
		for kind: String in ["albedo", "normal", "orm"]:
			ok(ResourceLoader.exists(MaterialLibrary.PBR % [set_name, kind]), "falta %s_%s" % [set_name, kind])
	for metal: String in MaterialLibrary.METALS:
		var m := MaterialLibrary.get_material(StringName(metal)) as ShaderMaterial
		ok((m.get_shader_parameter(&"f0") as Vector3).x >= 0.5, "F0 de %s" % metal)


func test_sondas_por_calidad() -> void:
	ok(int(GfxQuality.PRESETS["bajo"].sondas) == 0 and int(GfxQuality.PRESETS["mac"].sondas) == 0, "bajo y mac sin sondas")
	ok(not bool(GfxQuality.PRESETS["medio"].relieve), "medio sin parallax")
	var zones: Array[Node3D] = []
	for i in 6:
		var zone := Node3D.new()
		tree.root.add_child(zone)
		zone.position.x = i * 4.0
		_nodes.append(zone)
		Sondas.mark(zone, AABB(Vector3(-1, 0, -1), Vector3(2, 3, 2)))
		zones.append(zone)
	var probes := Sondas.new()
	tree.root.add_child(probes)
	_nodes.append(probes)
	probes._choose(Vector3.ZERO, 3)
	eq(probes._queue.size(), 3, "tope de sondas")
	ok(probes._queue.has(zones[0]) and not probes._queue.has(zones[5]), "las más cercanas")
