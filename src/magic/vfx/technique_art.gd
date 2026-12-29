extends RefCounted
## Cada fila sigue el orden de ClassKit. Motivo, número de trazos y giro.
const SCORE := {
	"Druida": "thorn2 bloom4 bark5 root3 wave2 bubble3 bloom3 bark7 root6 wave4 thorn4 star6 vine4 bloom7 claw4 thorn1 frost6 thorn8 bubble6 claw3 vine5 bloom8 root4 star8 frost5 thorn9 bloom9 bark9 root8 wave7",
	"Mentalista": "wave3 rise3 ghost2 orbit4 well3 thorn1 eye2 wave5 ghost4 orbit3 wave2 eye4 spiral4 orbit6 well5 shard5 rise4 star6 wave4 ghost6 eye1 rise5 shard7 orbit5 well7 star4 eye6 spiral6 ghost3 well9",
	"Guerrero": "slash1 wave2 guard3 hammer1 spin3 reverse1 surge3 guard5 hammer2 spin5 claw3 wave5 guard6 slash2 thorn6 split2 wave4 rock4 hammer3 thorn8 sweep1 surge5 guard7 split3 spin7 slash3 guard4 guard9 hammer5 rock8",
	"Asesino": "slash1 thorn2 drain2 bubble1 split2 surge1 thorn5 claw2 bubble4 reverse2 thorn1 spin2 drain3 thorn3 hammer1 surge2 thorn4 drain5 bubble6 sweep2 split4 spin4 drain4 thorn6 claw3 slash3 thorn8 drain7 bubble8 split6",
	"Ninja": "star4 mist3 thorn6 slash1 net4 star6 ghost2 star8 sweep2 net2 thorn1 orbit2 wave4 ghost3 net6 spiral2 mist5 wave3 hammer1 spiral4 spin8 mist7 shard8 slash4 net5 thorn8 ghost6 rise6 split3 net8",
	"Arcano": "flame2 bolt3 orbit3 frost1 flame6 orbit2 drain3 frost6 bolt5 star6 frost3 bolt4 mist4 flame4 well3 star3 spiral3 flame7 shard4 frost9 well4 frost5 orbit5 star8 bolt8 shard7 wave5 orbit8 well8 flame9"
}
const PATHS := ["Berserker","Centinela","Destripador","Alquimista oscuro","Sombra","Maestro de ilusiones","Piromante","Criomante","Dominador","Gravitatorio","Curación y Soporte","Tanque"]
static var cache := {}
static var material: StandardMaterial3D

static func palette(s: SpellSpec) -> StringName:
	if not s or s.role == "":
		return s.element if s else &"fisico"
	if s.effect in ["poison","venom"] or s.technique == "toxin":
		return &"veneno"
	if s.effect in ["bleed","wound"]:
		return &"sangre"
	if s.role == "Druida":
		return &"zarza"
	if s.effect in ["illusion","fear","hide"] or s.technique == "echo":
		return &"oscuridad"
	return &"fisico" if s.physical else s.element

static func profile(s: SpellSpec) -> Dictionary:
	if not s or s.basic or not SCORE.has(s.role):
		return {}
	var i := SpellFactory.Kit.index(s.role,s.key)
	if i < 0:
		return {}
	var code := String(SCORE[s.role]).split(" ")[i]
	var family := code.left(-1)
	var rank := clampi(s.tier,0,6)
	var path := PATHS.find(s.path)
	var color: Color = VfxLib.pal(palette(s))[1]
	if palette(s) == &"zarza":
		color = Color("70eb8e")
	if palette(s) == &"sangre":
		color = Color("e62b39")
	return {"id":s.key,"kind":family,"count":int(code.right(1)), "rank":rank, "path":path, "mastery":s.mastery,
		"color":color,"spin":(-1.0 if i%2 else 1.0)*(1.1+0.12*i),"phase":i*0.37+SCORE.keys().find(s.role)*0.52,
		"time":clampf(0.28+s.cooldown*0.014,0.29,0.68)}

static func _point(kind: String, t: float, a: float, j: int) -> Vector3:
	var r := 0.16+0.84*t
	var z := 0.0
	match kind:
		"slash","reverse","split","claw","sweep","hammer":
			var v := t*2.0-1.0
			var p := Vector3(v,0.48*(1.0-v*v)+j*0.16,0.17*v)
			var tilt := {"slash":-0.52,"reverse":0.72,"hammer":1.57,"sweep":0.05,"claw":-0.93,"split":0.8 if j%2 else -0.8}
			return p.rotated(Vector3.BACK,float(tilt[kind]))
		"bloom","eye","bubble","ghost","bark":
			r = 0.5+0.39*cos(TAU*t)
			a += sin(TAU*t)*(0.65 if kind == "bubble" else 0.35)
			z = sin(PI*t)*(0.55 if kind == "ghost" else 0.17)
			if kind == "bark":
				r = 0.82+0.12*sin(PI*t)
				z = 1.4*t-0.7
		"wave","guard","orbit","spin","mist":
			r = 0.52+0.11*(j%4)+0.16*t
			a += t*(TAU if kind in ["wave","orbit"] else 1.9)
			z = 0.34*sin(a+j) if kind == "orbit" else t*0.4
		"well","spiral","vine","drain","rise","flame":
			a += t*(4.4 if kind in ["well","spiral","drain"] else 1.7)
			z = t*0.95
			if kind == "rise":
				r = 0.7
			if kind == "flame":
				r += 0.13*sin(11*t+j)
		"root","bolt","rock","frost":
			a += (0.21 if kind == "bolt" else 0.105)*sin(floor(t*10)*7.7+j)
			z = t*t*0.53
		"star","net","shard","thorn","surge":
			a += t*(2.4 if kind == "net" else 0.26)
			z = -1.2*t if kind in ["thorn","surge"] else 0.36*sin(t*PI)
			if kind == "star":
				r = 1.0-absf(t-0.5)*1.6
	return Vector3(cos(a)*r,sin(a)*r,z)

static func mesh(p: Dictionary) -> ArrayMesh:
	var key := "%s/%d/%d/%d" % [p.id,p.rank,p.path,int(p.get("mastery",0))]
	if cache.has(key):
		return cache[key]
	if not material:
		material = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.vertex_color_use_as_albedo = true
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		EnemyFx.fade_near(material)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := int(p.count)
	var accents := int(p.rank) + (2 if p.path >= 0 else 0)
	var index := 0
	for j in count+accents:
		var extra := j >= count
		var angle := TAU*j/float(maxi(1,accents if extra else count))
		var kind: String = p.kind
		var col: Color = p.color
		if extra:
			kind = "star"
			if j >= count+int(p.rank):
				kind = "spiral" if int(p.path)%2 == 0 else "guard"
				col = Color.from_hsv(float(p.path)/12.0,0.58,1)
			else:
				col = col.lightened(0.55)
		for k in 17:
			var t := k/16.0
			var pos := _point(kind,t,angle,j)
			var tangent := _point(kind,t+0.002,angle,j)-pos
			var normal := Vector3.BACK.cross(tangent).normalized()
			var width := (0.014 if extra else 0.052)*sin(PI*t)
			for side in [-1,1]:
				st.set_color(Color(col.lightened(0.46) if side == 1 else col,0.84))
				st.add_vertex(pos+normal*width*float(side))
			if k:
				for offset in [-2,-1,0,0,-1,1]:
					st.add_index(index+offset)
			index += 2
	# Maestría: I suma un aro, II una segunda estela en hélice, III una corona de puntas. No es solo tamaño.
	for m in int(p.get("mastery",0)):
		var lanes := 1 if m == 0 else (3 if m == 1 else 8)
		for j in lanes:
			for k in 33:
				var t := k/32.0
				var pos: Vector3
				var normal: Vector3
				var width := 0.02
				match m:
					0:
						pos = Vector3(cos(TAU*t),sin(TAU*t),0.0)*1.18
						normal = pos.normalized()
					1:
						var a := TAU*(t*1.5+j/3.0)
						pos = Vector3(cos(a)*(1.0-t*0.6),sin(a)*(1.0-t*0.6),t*1.8)
						normal = Vector3(cos(a),sin(a),0.0)
						width = 0.035*(1.0-t)
					_:
						var a := TAU*j/8.0
						normal = Vector3(-sin(a),cos(a),0.0)
						pos = Vector3(cos(a),sin(a),0.0)*(1.25+t*0.45)
						width = 0.07*(1.0-t)
				for side in [-1,1]:
					st.set_color(Color((p.color as Color).lightened(0.25*m),0.8))
					st.add_vertex(pos+normal*width*float(side))
				if k:
					for offset in [-2,-1,0,0,-1,1]:
						st.add_index(index+offset)
				index += 2
	var result := st.commit()
	result.surface_set_material(0,material)
	if cache.size() >= 240:
		cache.erase(cache.keys()[0])
	cache[key] = result
	return result

static func attach(n: VfxNode, s: SpellSpec, mode: String, radius: float) -> void:
	var p := profile(s)
	if p.is_empty():
		return
	var art := MeshInstance3D.new()
	art.name = "Trazo"
	art.mesh = mesh(p)
	art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	art.set_meta(&"own_fade",true)
	n.add_child(art)
	if mode == "charge":
		# Preparación visible: la materia del elemento se junta antes de salir.
		VfxParticles.add(n,&"inward",palette(s),0.45,0.28,0.45)
	var duration := float(p.time)
	var looping := mode in ["flight","charge"]
	var inward: bool = p.kind in ["well","drain","eye","ghost"]
	var slash: bool = p.kind in ["slash","reverse","claw","hammer","sweep","split"]
	var scale_base := radius*(1.0+0.04*int(p.rank))
	var animate := func(age: float,_delta: float) -> void:
		var t := clampf(age/duration,0,1)
		if not looping and t >= 1:
			art.visible = false
			return
		var size: float = 0.95+0.1*sin(age*9.0+float(p.phase)) if looping else (1.0-smoothstep(0.64,1,t))*(1.0-0.65*t if inward else 0.22+0.78*sin(t*1.8))
		var angle := float(p.spin)*(age if looping else t)
		if slash:
			angle = 0.55-1.1*t
			art.position.x = (t-0.5)*radius*0.5
		else:
			angle += float(p.phase)
		art.rotation.z = angle
		art.scale = Vector3.ONE*maxf(0.0001,size*scale_base)
	animate.call(0.0,0.0)
	n.tracks.append(animate)

static func surface_hit(n: VfxNode, s: SpellSpec, hit: Dictionary) -> void:
	var thing := hit.get("collider") as Node
	var surface := ""
	var node := thing
	for i in 4:
		if not node:
			break
		surface += String(node.get_meta(&"material",node.name)).to_lower()
		node = node.get_parent()
	var point: Vector3 = hit.position
	if is_instance_valid(World.current) and World.current.level_root is Region and hit.normal.y > 0.6:
		var land := World.current.level_root as Region
		if land.contains(point.x,point.z) and absf(land.height_at(point.x,point.z)-point.y)<0.22:
			surface += String(land.surface_at(point.x,point.z))
	if thing is StaticBody3D and hit.has("shape"):
		var owner_id := (thing as StaticBody3D).shape_find_owner(int(hit.shape))
		var shape_owner := (thing as StaticBody3D).shape_owner_get_owner(owner_id)
		if shape_owner and shape_owner.has_meta(&"tree"):
			surface += "arbol"
	var preset := &"debris"
	var hue := &"fisico"
	if "agua" in surface or "nieve" in surface:
		preset = &"mist"
		hue = &"hielo"
	elif "metal" in surface or "hierro" in surface or "bronce" in surface:
		preset = &"sparks"
		hue = &"fuego"
	elif "madera" in surface or "wood" in surface or "arbol" in surface or "caja" in surface:
		preset = &"streaks"
		hue = &"zarza"
	elif "tierra" in surface or "arena" in surface:
		preset = &"puff"
		hue = &"zarza"
	var debris := VfxParticles.add(n,preset,hue,0.55,0.08,0.45,true,Vector3.ZERO,{"spread":48.0})
	debris.basis = VfxElements.aim(hit.normal)
	if hit.normal.y > 0.7 and "agua" not in surface and palette(s) == &"veneno":
		VfxParticles.add(n,&"motes",&"veneno",0.8,0.45,0.55,true)

static func play(s: SpellSpec, pos: Vector3, direction: Vector3, mode: String, radius: float) -> void:
	if Firma.tiene(s):
		return
	if not s or s.role == "" or s.basic:
		return
	var n := VfxNode.new(0.72)
	SpellVfx.effects_root().add_child(n)
	n.global_position = pos
	if direction.length_squared() > 0.001:
		var d := direction.normalized()
		n.global_basis = Basis.looking_at(d,Vector3.RIGHT if absf(d.y)>0.98 else Vector3.UP)
	VfxLib.track(n)
	attach(n,s,mode,radius)
	if mode == "cast":
		stamp(s,pos,0.3)
		var feet := SpellVfx.floor_y(pos, 3.0)
		if not is_nan(feet):
			stamp(s,Vector3(pos.x,feet+0.06,pos.z) - direction.slide(Vector3.UP).normalized()*0.6,1.1,true)
	if mode == "hit" and s.mastery >= 2: # impacto extra: un segundo anillo un instante después
		var echo := VfxNode.new(0.9)
		echo.mine = s.mine
		SpellVfx.effects_root().add_child(echo)
		echo.global_position = pos
		var ring := MeshInstance3D.new()
		ring.mesh = mesh(profile(s))
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		echo.add_child(ring)
		VfxLib.track(echo)
		echo.tracks.append(func(age: float,_dt: float) -> void:
			ring.visible = age > 0.22
			ring.scale = Vector3.ONE*radius*(0.6+1.8*maxf(0.0,age-0.22))
			ring.rotation = Vector3(PI*0.5,age*5.0,0.0))
	if mode == "zone" and s.role == "Druida":
		VfxParticles.add(n,&"debris",&"zarza",0.5,radius*0.7,0.7,true)
	if palette(s) == &"zarza" and mode in ["zone","hit","cast"]:
		var zone := mode == "zone"
		if zone:
			n.life = 2.4
		var spread := radius * 0.8 if zone else 0.2
		var amount := 1.0 if mode != "cast" else 0.4
		VfxParticles.add(n,&"hojas",&"zarza",1.0,spread,amount,true,Vector3.ZERO)
		VfxParticles.add(n,&"esporas",&"zarza",1.0,spread,amount,true)
		if mode != "cast":
			VfxParticles.add(n,&"flores",&"flor",1.0,spread,amount,true,Vector3.ZERO)
	if mode == "hit" and palette(s) == &"fuego" and VfxLib.particle_factor() >= 0.65:
		var heat := VfxLib.part(n,&"sphere",VfxLib.mat("distort",{&"mode":2}),&"fuego",Vector3.ONE*radius)
		heat.set_instance_shader_parameter(&"power",0.45)
	if mode == "hit" and s.effect in ["illusion","fear"]:
		for side in [-1,1]:
			var phantom := VfxLib.part(n,&"sphere",VfxLib.mat("distort",{&"mode":1}),&"oscuridad",Vector3(0.28,0.72,0.28))
			var sign_x := float(side)
			n.tracks.append(func(age: float,_dt: float) -> void:
				phantom.position.x = sign_x*(0.21+0.75*age)
				phantom.position.y = 0.09*sin(age*7.0)
				phantom.rotation.z = sign_x*age*0.3)

static var seals := {}

## Sello de la especialización: polígono propio (lados) y estrella interior (salto), en el color de la rama.
static func seal_shape(path: int) -> Vector2i:
	return Vector2i(3+path%6, 1 if path < 6 else 2)

static func seal(path: int) -> ArrayMesh:
	if seals.has(path):
		return seals[path]
	var shape := seal_shape(path)
	var color := Color.from_hsv(path/12.0,0.7,1.0)
	var lines: Array[PackedVector2Array] = []
	var ring := PackedVector2Array()
	for i in 33:
		ring.append(Vector2.from_angle(TAU*i/32.0))
	lines.append(ring)
	for i in shape.x:
		var a := TAU*i/shape.x
		lines.append(PackedVector2Array([Vector2.from_angle(a)*0.82,Vector2.from_angle(a+TAU*shape.y/shape.x)*0.82]))
		if path >= 6:
			lines.append(PackedVector2Array([Vector2.from_angle(a),Vector2.from_angle(a)*1.25]))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line in lines:
		for i in line.size()-1:
			var n := (line[i+1]-line[i]).orthogonal().normalized()*0.035
			for p: Vector2 in [line[i]+n,line[i+1]+n,line[i]-n,line[i]-n,line[i+1]+n,line[i+1]-n]:
				st.set_color(Color(color,0.8))
				st.add_vertex(Vector3(p.x,p.y,0.0))
	var result := st.commit()
	if not material:
		mesh({"id":"","rank":0,"path":-1,"count":0,"kind":"star","color":color})
	result.surface_set_material(0,material)
	seals[path] = result
	return result

static func stamp(s: SpellSpec, at: Vector3, size: float, flat := false) -> VfxNode:
	if Firma.tiene(s):
		return null
	var path := PATHS.find(s.path)
	if path < 0:
		return null
	var n := VfxNode.new(0.75)
	n.name = "Sello"
	n.mine = s.mine
	SpellVfx.effects_root().add_child(n)
	n.global_position = at
	var mi := MeshInstance3D.new()
	mi.mesh = seal(path)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var cam := n.get_viewport().get_camera_3d()
	if flat:
		mi.rotation.x = -PI*0.5
	elif cam:
		n.global_basis = cam.global_basis
	VfxLib.track(n)
	n.tracks.append(func(age: float,_dt: float) -> void:
		mi.scale = Vector3.ONE*size*minf(1.0,0.35+age*5.0)*(1.0-smoothstep(0.55,0.75,age))
		mi.rotation.z = age*2.2*(1.0 if path%2 == 0 else -1.0))
	return n

const RESIDUE := preload("res://assets/shaders/vfx/residue.gdshader")
const FAMILIES := [&"fuego",&"hielo",&"electricidad",&"veneno",&"gravedad",&"oscuridad",&"zarza",&"sangre"]
static var batches := {}
static var finishes := {}

static func residue(n: VfxNode, element: StringName, radius: float, normal: Vector3) -> void:
	var family := FAMILIES.find(element)
	var density := VfxLib.particle_factor()
	if family < 0 or density <= 0:
		return
	var count := clampi(roundi(14*density),6,24)
	if not batches.has(count):
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = VfxLib.mesh(&"ico")
		batch.instance_count = count
		for i in count:
			batch.set_instance_transform(i,Transform3D.IDENTITY)
		batch.custom_aabb = AABB(Vector3.ONE*-3,Vector3.ONE*6)
		batches[count] = batch
	if not finishes.has(element):
		var finish := ShaderMaterial.new()
		finish.shader = RESIDUE
		finish.set_shader_parameter(&"family",family)
		finish.set_shader_parameter(&"mid",VfxLib.pal(element)[1])
		finish.set_shader_parameter(&"core",VfxLib.pal(element)[0])
		finishes[element] = finish
	var bits := MultiMeshInstance3D.new()
	bits.multimesh = batches[count]
	bits.material_override = finishes[element]
	bits.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if element in [&"sangre",&"zarza",&"electricidad",&"hielo"] and normal.length_squared()>0.001:
		var axis := normal.normalized()
		bits.basis = Basis.looking_at(-axis,Vector3.RIGHT if absf(axis.y)>0.98 else Vector3.UP)
	bits.scale = Vector3.ONE*clampf(radius,0.4,2.8)
	n.add_child(bits)
	var duration := 0.32 if element == &"electricidad" else 0.86
	n.tracks.append(func(age: float,_delta: float) -> void:
		if bits.visible:
			bits.visible = age < duration
			bits.set_instance_shader_parameter(&"elapsed",age/duration))

## Lo que queda en el piso después del golpe, propio de cada elemento. Sin luces nuevas.
static func remains(element: StringName, at: Vector3, radius: float) -> VfxNode:
	if not FAMILIES.has(element) or VfxLib.particle_factor() <= 0.0:
		return null
	var n := VfxNode.new(2.6)
	n.fade_time = 0.8
	n.name = "Restos"
	SpellVfx.effects_root().add_child(n)
	n.global_position = at
	VfxLib.track(n)
	var r := clampf(radius, 0.4, 2.4)
	VfxElements.seed_rng(int(at.x * 17.0 + at.z * 5.0))
	match element:
		&"fuego": # brasas, humo y aire que tiembla
			VfxParticles.add(n,&"embers",element,0.8,r*0.6,0.8,false,Vector3(0,0.1,0),{"flat":0.1})
			VfxParticles.add(n,&"smoke",element,r*0.45,r*0.4,0.5,false,Vector3(0,0.35,0),{"flat":0.15,"alpha":0.45})
			VfxLib.part(n,&"sphere",VfxLib.mat("distort",{&"mode":2}),element,Vector3(r*0.7,0.9,r*0.7),Vector3(0,0.45,0)).set_instance_shader_parameter(&"power",0.35)
		&"hielo": # la escarcha crece y después se rompe
			var frost := Node3D.new()
			n.add_child(frost)
			for i in 11:
				var a := i*2.39996
				var p := Vector3(cos(a),0,sin(a))*r*VfxElements.rf(0.25,0.95)
				var shard := VfxElements.shard(frost,p,Vector3.UP+p*0.5,VfxElements.rf(0.05,0.1),VfxElements.rf(0.18,0.5))
				VfxElements.extrude(n,shard,VfxElements.rf(0.0,0.35),0.5)
			var broken := [false]
			n.tracks.append(func(age: float,_dt: float) -> void:
				if age < 1.7 or broken[0]:
					return
				broken[0] = true
				frost.visible = false
				VfxParticles.add(n,&"ice_bits",element,0.8,r*0.6,1.0,true,Vector3(0,0.15,0)))
		&"electricidad": # arcos que corren por el piso y un destello
			var rng := RandomNumberGenerator.new()
			rng.seed = 7
			var arcs := VfxElements.bolts(n,element,1.6,func(age: float) -> Array:
				var out: Array = []
				if age < 1.4:
					for i in 4:
						var a := rng.randf()*TAU
						var b := a+rng.randf_range(1.0,2.6)
						out.append([Vector3(cos(a),0.0,sin(a))*r*rng.randf_range(0.1,0.9)+Vector3(0,0.06,0),
							Vector3(cos(b),0.0,sin(b))*r*rng.randf_range(0.3,1.0)+Vector3(0,0.09,0),0.05])
				return out,14.0,1)
			arcs.set_instance_shader_parameter(&"boost",2.6)
			var flash := VfxElements.flare(n,element,r*0.5,2.4,1.0,Vector3(0,0.25,0))
			flash.set_meta(&"own_fade",true)
			n.tracks.append(func(age: float,_dt: float) -> void: flash.scale = Vector3.ONE*r*0.5*maxf(0.001,1.0-age*5.0))
		&"veneno": # corrosión, nube y burbujas que hinchan y revientan
			var stain := VfxElements.decal(n,0,element,r*0.85)
			stain.set_instance_shader_parameter(&"heat",0.8)
			VfxParticles.add(n,&"mist",element,r*0.45,r*0.5,0.6,false,Vector3(0,0.2,0),{"flat":0.2,"cols":["gas","gas","gas"],"alpha":0.4})
			var bubbles: Array[MeshInstance3D] = []
			for i in 10:
				var a := i*2.39996
				bubbles.append(VfxElements.orb(n,element,0.05,1.4,Vector3(cos(a),0,sin(a))*r*VfxElements.rf(0.15,0.85)))
			n.tracks.append(func(age: float,_dt: float) -> void:
				for i in bubbles.size():
					var t := fposmod(age*1.3+i*0.31,1.0)
					bubbles[i].scale = Vector3.ONE*(0.015+0.07*t*t)
					bubbles[i].position.y = 0.02+0.14*t)
		&"gravedad": # piedras suspendidas alrededor de una lente
			var lens := VfxLib.part(n,&"sphere",VfxLib.mat("distort",{&"mode":1}),element,Vector3.ONE*minf(r*0.45,0.8),Vector3(0,0.7,0))
			var rocks: Array[MeshInstance3D] = []
			for i in 14:
				var a := i*2.39996
				rocks.append(VfxElements.rock(n,element,VfxElements.rf(0.025,0.08),Vector3(cos(a),0,sin(a))*r*VfxElements.rf(0.2,0.95),1.0))
			n.tracks.append(func(age: float,_dt: float) -> void:
				lens.scale = Vector3.ONE*minf(r*0.45,0.8)*(1.0-0.5*smoothstep(1.8,2.6,age))
				for i in rocks.size():
					var fall := smoothstep(2.0,2.4,age)
					rocks[i].position.y = minf(1.0,age*(0.5+0.09*(i%6)))*(1.0-fall)+0.04*sin(age*3.0+i))
		&"oscuridad": # la sombra se traga lo que la rodea
			var ink := VfxElements.decal(n,3,element,r)
			var hole := VfxElements.orb(n,element,r*0.25,2.0,Vector3(0,0.3,0))
			n.tracks.append(func(age: float,_dt: float) -> void:
				ink.set_instance_shader_parameter(&"grow",clampf(age*3.0,0.0,1.0)*(1.0-smoothstep(1.7,2.6,age)))
				hole.scale = Vector3.ONE*r*(0.25+0.04*sin(age*9.0))*(1.0-smoothstep(1.4,2.2,age)))
			VfxParticles.add(n,&"dark_smoke",element,r*0.6,r*0.8,0.8,false,Vector3(0,0.3,0),{"flat":0.4})
		&"zarza": # raíces que suben, hojas, esporas y flores
			var ends: Array[Vector3] = []
			for i in 7:
				var a := i*2.39996
				ends.append(Vector3(cos(a),VfxElements.rf(0.2,0.55),sin(a))*Vector3(r*0.8,1.0,r*0.8))
			VfxElements.strands(n,element,ends.size(),0.07,func(i: int,t: float,age: float) -> Vector3:
				var up := clampf(age*2.0-i*0.06,0.05,1.0)
				var e := ends[i]
				return Vector3(e.x*t*up,e.y*sin(t*PI*0.75)*up*1.4,e.z*t*up),{&"flow":0.2,&"core":0.4})
			for i in ends.size():
				var bloom := VfxElements.flare(n,&"arcano" if i%2 else &"fuego",0.07,1.6,1.0,ends[i]*Vector3(1.0,0.9,1.0))
				n.tracks.append(func(age: float,_dt: float) -> void: bloom.scale = Vector3.ONE*0.09*clampf(age*2.0-0.8,0.001,1.0))
			VfxParticles.add(n,&"debris",element,0.35,r*0.4,0.6,true,Vector3(0,0.2,0),{"cols":["gas","gas","gas"],"grav":-4.0})
			VfxParticles.add(n,&"motes",element,0.7,r*0.7,0.8,false,Vector3(0,0.2,0),{"flat":0.2})
		&"sangre": # tajos abiertos en el piso y gotas que siguen el corte
			var cuts := VfxRibbon.new(element,{&"core":0.3,&"flow":0.1})
			n.add_child(cuts)
			for i in 3:
				var off := Vector3((i-1)*r*0.28,0.04,0)
				cuts.add(PackedVector3Array([off+Vector3(-r*0.35,0,r*0.5),off,off+Vector3(r*0.35,0,-r*0.5)]),0.07,0.0,true)
			VfxParticles.add(n,&"sparks",element,0.8,0.08,1.2,true,Vector3(0,0.2,0),{"add":false,"boost":1.0,"dir":Vector3(0.7,0.5,-0.7),"spread":22.0,"cols":["mid","mid","dark"]})
	return n
