extends Node3D
## Modelos lejanos sin cargar escenas, scripts, interiores ni colisiones.
const POSES := "res://data/atlas_poses.json"
var detail := ShaderMaterial.new()
var records: Array[Dictionary] = []
var active: Dictionary = {}
var queue: Array[Dictionary] = []
var dataset: MundoData
var explored: Callable
var last := Vector3.INF
var budget := 0
var trees := CylinderMesh.new()
var brick := BoxMesh.new()


func configure(data: MundoData, origins: Dictionary, roads: Array, known: Callable) -> void:
	dataset = data
	explored = known
	detail.shader = preload("res://assets/shaders/atlas_detail.gdshader")
	trees.radial_segments = 5
	trees.rings = 0
	trees.top_radius = 0.06
	trees.bottom_radius = 0.5
	trees.height = 1.0
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58,-32,0)
	sun.light_energy = 1.6
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.58,0.63,0.72)
	env.environment.ambient_light_energy = 0.65
	add_child(env)
	var poses: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(POSES))
	for id: String in poses:
		if not origins.has(id):
			continue
		var origin: Vector3 = origins[id]
		for key: String in poses[id]:
			var path := "res://assets/regions/lejanos/%s_%s.res" % [id,key]
			if not ResourceLoader.exists(path):
				continue
			var v: Array = poses[id][key]
			var basis := Basis(Vector3(v[0],v[3],v[6]),Vector3(v[1],v[4],v[7]),Vector3(v[2],v[5],v[8]))
			var at := origin + Vector3(v[9],v[10],v[11])
			records.append({"path":path,"transform":Transform3D(basis,at),"pos":Vector2(at.x,at.z)})
	if not roads.is_empty():
		_paths(roads)


func _paths(roads: Array) -> void:
	var parts: Array[Transform3D] = []
	var colors: Array[Color] = []
	for road: Array in roads:
		var points: Array = road[1]
		for i in range(1,points.size()):
			var a := Vector2(points[i-1][0],points[i-1][1])
			var b := Vector2(points[i][0],points[i][1])
			var n := maxi(1,ceili(a.distance_to(b)/10.0))
			for j in n:
				var p := a.lerp(b,float(j)/n)
				var q := a.lerp(b,float(j+1)/n)
				var u := Vector3(p.x,dataset.alto_en(p.x,p.y),p.y)
				var v := Vector3(q.x,dataset.alto_en(q.x,q.y),q.y)
				var mid := (u+v)*0.5
				if p.is_equal_approx(q):
					continue
				var water := dataset.agua_en(mid.x,mid.z)
				var bridge := water > mid.y
				if bridge:
					u.y = maxf(u.y,water+0.8)
					v.y = maxf(v.y,water+0.8)
				var t := Transform3D(Basis.looking_at(v-u), (u+v)*0.5 + Vector3.UP*0.32)
				parts.append(t.scaled_local(Vector3(3.6,0.35,u.distance_to(v)+0.3)))
				colors.append(Color("866446") if bridge else Color("c1aa85"))
	_batch(brick,parts,colors,self)


func _batch(mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color], parent: Node) -> void:
	if transforms.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i,transforms[i])
		mm.set_instance_color(i,colors[i].srgb_to_linear())
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = detail
	node.extra_cull_margin = 500.0
	parent.add_child(node)


func _forest(k: Vector2i, parent: Node3D) -> void:
	var items: Array[Transform3D] = []
	var colors: Array[Color] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(k)
	for j in 16:
		for i in 16:
			var x := k.x*64 + i*4 + rng.randi_range(0,3)
			var z := k.y*64 + j*4 + rng.randi_range(0,3)
			var idx := z*2048+x
			var roll := rng.randf()
			var h := rng.randf_range(6.0,14.0)
			if roll >= dataset.bosque[idx]/255.0 or (dataset.suelo[idx] >> 4) in [2,7]:
				continue
			var pos := Vector3(x*4-4094,dataset.y_de(idx),z*4-3326)
			if pos.y < dataset.agua_en(pos.x,pos.z):
				continue
			pos.y += h*0.45
			items.append(Transform3D(Basis.from_scale(Vector3(h*0.65,h,h*0.65)),pos))
			var cold := dataset.zona_en(pos.x,pos.z) in [&"cordillera",&"cumbres_eternas"]
			colors.append(Color("92ad9c") if cold else Color("466443").lerp(Color("809449"),roll))
	_batch(trees,items,colors,parent)


func update_view(center: Vector2, width: float, sky: bool) -> void:
	var stamp := Vector3(floorf(center.x/64),floorf(center.y/64),floorf(width/100))
	if stamp == last:
		return
	last = stamp
	var keep := {}
	queue.clear()
	if width < 3600:
		var reach := width*0.75+450
		for record in records:
			if center.distance_to(record.pos) < reach and explored.call(record.pos):
				keep[record.path] = true
				if not active.has(record.path):
					queue.append(record)
		if not sky and width < 1700:
			var cell := Vector2i(((center+Vector2(4096,3328))/256).floor())
			for z in range(maxi(0,cell.y-3), mini(32,cell.y+4)):
				for x in range(maxi(0,cell.x-3), mini(32,cell.x+4)):
					var k := Vector2i(x,z)
					var pos := Vector2(k)*256+Vector2(-3968,-3200)
					if not explored.call(pos):
						continue
					keep[k] = true
					if not active.has(k):
						queue.append({"path":k,"pos":pos})
	for key: Variant in active.keys():
		if not keep.has(key):
			var old: Node3D = active[key]
			budget -= int(old.get_meta(&"cost",0))
			old.queue_free()
			active.erase(key)
	queue.sort_custom(func(a: Dictionary,b: Dictionary)->bool: return center.distance_squared_to(a.pos)<center.distance_squared_to(b.pos))


func _process(_delta: float) -> void:
	if queue.is_empty():
		return
	var record := queue.pop_front() as Dictionary
	var key: Variant = record.path
	var group := Node3D.new()
	active[key] = group
	add_child(group)
	if key is Vector2i:
		_forest(key, group)
		return
	var resource := load(key) as Resource
	if not resource:
		return
	var start := budget
	for cell: Dictionary in resource.get("celdas"):
		var mesh := cell.malla as ArrayMesh
		var cost := mesh.surface_get_array_len(0)
		if budget + cost > 450000:
			continue
		var part := MeshInstance3D.new()
		part.mesh = mesh
		part.transform = record.transform * Transform3D(Basis.IDENTITY,cell.centro)
		part.material_override = detail
		part.extra_cull_margin = 500.0
		group.add_child(part)
		budget += cost
	group.set_meta(&"cost",budget-start)
