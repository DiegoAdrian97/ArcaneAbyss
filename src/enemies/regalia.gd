extends RefCounted
## Armaduras ligadas a los huesos en pose de reposo. Una superficie por atuendo.
const ELITE_SCALE := 1.12
const FINISH := "res://src/enemies/regalia.gdshader"
const HUES := {
	"guardian":["293445","d2a159","ff812c"], "espectro":["242038","adc6dc","7cfaff"],
	"esbirro":["32262b","c69965","ff4d29"], "bestia":["31212c","bd7145","ff591d"],
	"humano":["3c1822","c89153","ffa74b"], "invocador":["173533","d69665","a3ffb1"],
	"hechicero":["45142c","e0a34f","ff9648"], "orden":["142439","e3be76","72ccff"],
	"hielo":["203953","a1d4ec","54eaff"], "pantano":["243526","b7a65d","bfff45"],
	"vacio":["301845","b589dc","e056ff"], "nocturno":["101534","8290d4","777aff"],
	"viuda":["260f23","b9928d","ff2156"], "bobinador":["113242","e49257","34ffed"]
}
static var kits := {}
static var finishes := {}
static var alloy: ShaderMaterial
static var patinas: Dictionary = {}
static var grain: ImageTexture
var st := SurfaceTool.new()
var bone := 0
var dark: Color
var gold: Color
var fire: Color
var family: String
var style: String
var id: String
var head: Vector3
var chest: Vector3

static func release() -> void:
	kits.clear()
	finishes.clear()
	patinas.clear()
	alloy = null
	grain = null

static func dress(root: Node3D, d: EnemyDefinition) -> void:
	# los cuerpos nuevos (tools/arte/criaturas) ya vienen vestidos: esto es solo para los viejos
	if d.boss or root.has_meta(&"cuerpo_nuevo"):
		return
	var sk := root.find_child("Skeleton3D",true,false) as Skeleton3D
	if not sk or sk.find_bone("head") < 0 or sk.find_bone("chest") < 0:
		return
	var key := String(d.id)
	if not kits.has(key):
		var maker := new()
		maker.build(sk,d)
	var kit: Array = kits[key]
	for lamp: OmniLight3D in sk.find_children("*","OmniLight3D",true,false):
		lamp.light_color = kit[3]
		lamp.light_energy *= 0.68
	for part: MeshInstance3D in sk.find_children("*","MeshInstance3D",true,false):
		if not part.mesh or not part.skin or String(part.name).ends_with("_piel"):
			continue
		for i in part.mesh.get_surface_count():
			var original := part.get_active_material(i) as StandardMaterial3D
			if not original or not original.albedo_texture or not original.roughness_texture:
				continue
			var slot := "%s/%s/%s"%[key,part.name,i]
			if not finishes.has(slot):
				var mat := original.duplicate() as StandardMaterial3D
				var hue: Color = kit[2]
				var accent: Color = kit[3]
				var strength: float = kit[4]
				var base := mat.albedo_color
				var tint := Color.WHITE.lerp(hue.lightened(0.14),strength)
				mat.albedo_color = Color(base.r*tint.r,base.g*tint.g,base.b*tint.b,base.a)
				mat.normal_scale = 1.14
				mat.roughness = clampf(original.roughness*0.92,0.32,1.0)
				if mat.emission_enabled and mat.emission_texture:
					var species := mat.emission_texture.resource_path.get_file().trim_suffix("_emis.png")
					var path := "res://assets/enemy_masks/%s.res"%species
					if ResourceLoader.exists(path):
						mat.emission_texture = load(path)
						mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
						mat.emission = accent
						mat.emission_energy_multiplier = 2.85
				mat.resource_name = "Regalia_"+slot
				finishes[slot] = mat
			part.set_surface_override_material(i,finishes[slot])
	var detail := MeshInstance3D.new()
	detail.name = "Insignias"
	detail.mesh = kit[0]
	detail.skin = kit[1]
	detail.skeleton = ^".."
	detail.visibility_range_end = 56.0
	detail.visibility_range_end_margin = 5.0
	detail.extra_cull_margin = 0.6
	sk.add_child(detail)

## Variante estable entre cargas sin duplicar esqueleto, textura ni malla.
## Las tres pátinas se comparten entre todas las especies, incluso tras ascender a élite.
static func weather(root: Node3D, uid: StringName) -> void:
	if uid == &"" or not alloy:
		return
	var detail := root.find_child("Insignias", true, false) as MeshInstance3D
	if not detail:
		return
	var variant := posmod(hash(uid), 3)
	if variant == 0:
		return
	if not patinas.has(variant):
		var mat := alloy.duplicate() as ShaderMaterial
		mat.set_shader_parameter(&"patina", -1.0 if variant == 1 else 1.0)
		patinas[variant] = mat
	detail.set_surface_override_material(0, patinas[variant])

static func promote(root: Node3D, d: EnemyDefinition) -> void:
	if d.boss:
		return
	if root.has_meta(&"cuerpo_nuevo"): # la élite es más grande y trae piezas propias
		var crown := root.find_child("elite", true, false) as MeshInstance3D
		if crown and not crown.visible:
			crown.visible = true
			root.scale *= ELITE_SCALE
		return
	var detail := root.find_child("Insignias",true,false) as MeshInstance3D
	if not detail:
		return
	var key := String(d.id)+"/elite"
	if not kits.has(key):
		var maker := new()
		maker.build(detail.get_parent() as Skeleton3D,d,true)
	detail.mesh = kits[key][0]

func build(sk: Skeleton3D, d: EnemyDefinition, elite := false) -> void:
	id = String(d.id)
	family = "bestia" if id=="toro_ceniza" else String(d.archetype)
	style = family
	for suffix in ["hielo","pantano","vacio","viuda","nocturno","orden","bobinador"]:
		if id.ends_with(suffix):
			style = suffix
	if id=="guardian_musgo":
		style = "pantano"
	if id=="alabardero_laton":
		style = "orden"
	var colors: Array = HUES[style]
	dark = Color(colors[0])
	gold = Color(colors[1])
	fire = Color(colors[2])
	if not alloy:
		var tree := Engine.get_main_loop() as SceneTree
		if tree and not tree.root.tree_exiting.is_connected(release):
			tree.root.tree_exiting.connect(release,CONNECT_ONE_SHOT)
		var noise := FastNoiseLite.new()
		noise.frequency = 0.09
		noise.fractal_octaves = 4
		var image := noise.get_seamless_image(128,128)
		image.generate_mipmaps()
		grain = ImageTexture.create_from_image(image)
		alloy = ShaderMaterial.new()
		alloy.shader = load(FINISH)
		alloy.set_shader_parameter("grain",grain)
		alloy.set_shader_parameter("normal_tex", MaterialLibrary._pbr("hierro", "normal"))
		alloy.set_shader_parameter("orm_tex", MaterialLibrary._pbr("hierro", "orm"))
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(alloy)
	var skin := Skin.new()
	for joint in ["chest","head"]:
		var idx := sk.find_bone(joint)
		skin.add_bind(idx,sk.get_bone_global_rest(idx).affine_inverse())
	chest = sk.get_bone_global_rest(sk.find_bone("chest")).origin
	head = sk.get_bone_global_rest(sk.find_bone("head")).origin
	match family:
		"guardian": sentinel()
		"bestia": beast()
		"humano","esbirro": soldier()
		_: occult()
	if family not in ["bestia","guardian"]:
		regional_trim()
	field_gear(d)
	if elite:
		crest()
	# Indexar también las piezas de élite. Después de indexar, los
	# vértices nuevos no se referencian desde el índice ya generado.
	st.index()
	kits[id+("/elite" if elite else "")] = [st.commit(),skin,dark,fire,0.56 if style in ["hielo","pantano","vacio","nocturno","viuda"] else 0.22]

func crest() -> void:
	bone = 0
	var radius := 0.57 if family=="guardian" else 0.30
	for side:float in [-1,1]:
		var p := chest+Vector3(side*radius,0.19,0.105)
		for i in 4:
			var v := Vector3(side*(0.08+0.065*i),0.31-0.059*i,0.085)
			plate(p+v,0.082,0.225-i*0.024,0.055,dark,side*(0.065+i*0.021))
			shaft(p,p+v*1.38,0.029,0.008,gold,5)
		seal(p+Vector3(side*0.12,0.115,-0.071),0.076)

# Facetas con bordes biselados. UV.x distingue metal, cuero y piedras luminosas.
func tri(a:Vector3,b:Vector3,c:Vector3,col:Color, relief := false) -> void:
	var n := (b-a).cross(c-a).normalized()
	if n.is_zero_approx():
		return
	for p:Vector3 in [a,c,b]:
		st.set_normal(n)
		st.set_color(col)
		st.set_uv(Vector2(1.0 if col==fire else (0.6 if col==gold else 0.0), 1.0 if relief and p == b else 0.0))
		# Coordenadas en reposo para que el grabado acompañe pecho y cabeza al animar.
		st.set_uv2(Vector2(p.x + 0.43 * p.z, p.y + 0.71 * p.z) * 2.6)
		st.set_bones(PackedInt32Array([bone,0,0,0]))
		st.set_weights(PackedFloat32Array([1,0,0,0]))
		st.add_vertex(p)

func shaft(a:Vector3,b:Vector3,r:float,t:float,col:Color,sides:=7) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.FORWARD if absf(axis.z)<0.94 else Vector3.RIGHT).normalized()
	for i in sides:
		var x := u.rotated(axis,TAU*i/sides)
		var y := u.rotated(axis,TAU*(i+1)/sides)
		tri(a+x*r,a+y*r,b+x*t,col)
		tri(b+x*t,a+y*r,b+y*t,col)
		tri(a,a+y*r,a+x*r,col)
		tri(b,b+x*t,b+y*t,col)

func plate(p:Vector3,w:float,h:float,z:float,col:Color,lean:=0.0) -> void:
	var rim:Array[Vector3]=[]
	for v:Vector2 in [Vector2(0,1),Vector2(-1,0.38),Vector2(-0.82,-0.35),Vector2(0,-1),Vector2(0.82,-0.35),Vector2(1,0.38)]:
		rim.append(p+Vector3(w*v.x+lean*v.y,h*v.y,0))
	for i in 6:
		var a := rim[i]
		var b := rim[(i+1)%6]
		var x := a.lerp(p,0.13)+Vector3.FORWARD*z*0.23
		var y := b.lerp(p,0.13)+Vector3.FORWARD*z*0.23
		tri(a,x,b,gold)
		tri(x,y,b,gold)
		tri(x,p+Vector3.FORWARD*z,y,col,true)
		tri(a,b,p+Vector3.BACK*z*0.4,dark)

func seal(p:Vector3,size:float) -> void:
	plate(p,size,size*1.32,size*0.46,dark)
	plate(p+Vector3.FORWARD*size*0.45,size*0.46,size*0.83,size*0.34,fire)

func arc(p:Vector3,r:float,start:float,end:float,steps:int,width:float) -> void:
	for i in steps:
		var a := lerpf(start,end,float(i)/steps)
		var b := lerpf(start,end,float(i+1)/steps)
		shaft(p+Vector3(sin(a),cos(a),0)*r,p+Vector3(sin(b),cos(b),0)*r,width,width,gold,5)

## El equipo de campaña se entiende también de espaldas. Las piezas se sueldan
## a la malla de la especie, sin nodos, colisiones ni luces adicionales.
func field_gear(d: EnemyDefinition) -> void:
	bone = 0
	match family:
		"humano", "esbirro":
			var ranged := false
			for attack: Dictionary in d.attacks:
				if attack.get("kind") == &"distancia" and attack.get("element", &"fisico") == &"fisico":
					ranged = true
					break
			if ranged:
				_quiver()
			elif d.tags.has(&"escudo") or style == "orden":
				# Gorjal escalonado y una hombrera reforzada del lado del escudo.
				for j in 3:
					plate(chest + Vector3(-0.27 - j*0.014, 0.21 - j*0.086, 0.032), 0.114, 0.137, 0.08, dark, -0.045)
				for side: float in [-1.0, 1.0]:
					var hinge := chest + Vector3(side*0.16, 0.22, -0.14)
					shaft(hinge, chest + Vector3(0, 0.09, -0.206), 0.033, 0.022, gold, 6)
				plate(chest + Vector3(0, 0.14, 0.185), 0.15, 0.262, 0.036, dark)
			else:
				# Bandolera de cuero con cierre y tres remaches.
				var start := chest + Vector3(-0.18, 0.265, -0.144)
				var end := chest + Vector3(0.135, -0.142, -0.159)
				shaft(start, end, 0.037, 0.033, dark, 6)
				for j in 3:
					var rivet := start.lerp(end, 0.58 + j*0.125) + Vector3.FORWARD*0.035
					plate(rivet, 0.014, 0.017, 0.009, gold)
			if family == "esbirro":
				for side: float in [-1.0, 1.0]:
					for j in 3:
						var rib := chest + Vector3(side*0.15, 0.09 - j*0.068, -0.115)
						shaft(rib, rib + Vector3(-side*0.113, -0.076, -0.069), 0.028, 0.004, gold, 5)
		"guardian":
			# Branquias de fundición debajo del núcleo. Se conserva el punto débil posterior.
			for side: float in [-1.0, 1.0]:
				for j in 3:
					var slot := chest + Vector3(side*(0.28 - j*0.036), 0.068 - j*0.092, -0.363)
					plate(slot, 0.112, 0.076, 0.048, dark, side*0.052)
					plate(slot + Vector3.FORWARD*0.047, 0.069, 0.016, 0.012, fire, side*0.019)
		"bestia":
			# Gorguera de escamas alternadas, dejando libre la mandíbula.
			for side: float in [-1.0, 1.0]:
				for j in 4:
					var base := chest + Vector3(side*(0.131 + j*0.023), 0.17 - j*0.063, -0.107 + j*0.028)
					plate(base, 0.066, 0.155 - j*0.012, 0.048, dark, -side*0.082)
		"espectro":
			# Dos medias lunas apuntadas, con nervio luminoso.
			for side: float in [-1.0, 1.0]:
				var hook := chest + Vector3(side*0.17, 0.20, 0.131)
				var bend := hook + Vector3(side*0.22, -0.29, 0.16)
				var tip := hook + Vector3(side*0.073, -0.72, 0.21)
				shaft(hook, bend, 0.071, 0.041, gold, 5)
				shaft(bend, tip, 0.042, 0.0, gold, 5)
				shaft(bend + Vector3.FORWARD*0.043, tip, 0.018, 0.0, fire, 4)
		"invocador":
			for i in 5:
				_streamer(i - 2)
		"hechicero":
			# Astrolabio de nuca con órbitas quebradas y piedra central.
			var hub := chest + Vector3(0, 0.15, 0.255)
			for side: float in [-1.0, 1.0]:
				arc(hub, 0.193, 0.12*side, 2.85*side, 9, 0.009)
				shaft(hub, hub + Vector3(side*0.193, 0, 0), 0.012, 0.008, gold, 4)
			shaft(hub + Vector3.FORWARD*0.14, hub + Vector3.BACK*0.052, 0.048, 0.059, dark, 6)
			shaft(hub + Vector3.BACK*0.05, hub + Vector3.BACK*0.118, 0.054, 0.0, fire, 6)

func _quiver() -> void:
	var base := chest + Vector3(-0.123, -0.135, 0.188)
	var lip := chest + Vector3(0.205, 0.314, 0.206)
	var axis := (lip - base).normalized()
	shaft(base, lip, 0.056, 0.085, dark, 8)
	shaft(lip - axis*0.038, lip, 0.089, 0.091, gold, 8)
	shaft(base, base + axis*0.037, 0.063, 0.063, gold, 8)
	for i in 4:
		var offset := Vector3(0.027, -0.019, 0.0).rotated(axis, i * PI * 0.5)
		var nock := lip + offset*1.36 + axis*(0.215 + i*0.021)
		shaft(lip + offset, nock, 0.008, 0.006, gold, 4)
		plate(nock - axis*0.056, 0.018, 0.054, 0.009, dark, 0.035)

func _streamer(i: int) -> void:
	var hook := chest + Vector3(i*0.082, 0.242, 0.15)
	var fold := hook + Vector3(i*0.046, -0.257, 0.114)
	var tip := fold + Vector3(i*0.04, -0.446 + absf(i)*0.087, 0.103)
	var edge := Vector3.RIGHT*0.045
	tri(hook - edge, hook + edge, fold - edge, dark)
	tri(fold - edge, hook + edge, fold + edge, dark)
	tri(fold - edge, fold + edge, tip, dark)
	shaft(fold - edge, tip, 0.008, 0.002, gold, 4)
	plate(fold + Vector3.BACK*0.012, 0.033, 0.069, 0.015, gold)

func regional_trim() -> void:
	bone = 0
	for s:float in [-1,1]:
		var p := chest+Vector3(s*0.25,0.21,-0.15)
		match style:
			"hielo":
				for i in 3:
					var base := p+Vector3(s*0.044*i,-0.025*i,0)
					shaft(base,base+Vector3(s*0.038,-0.31+0.056*i,0.03),0.039,0,gold,5)
			"pantano":
				for i in 3:
					var bend := p+Vector3(s*(0.06+i*0.035),0.14+i*0.073,0.06*i)
					shaft(p,bend,0.023,0.012,dark)
					shaft(bend,bend+Vector3(s*0.088,0.038,-0.062),0.016,0,gold)
			"vacio":
				for i in 3:
					var shard := p+Vector3(s*(0.09+i*0.082),0.18-i*0.058,0.08)
					plate(shard,0.042,0.13-i*0.021,0.032,dark,s*0.063)
					plate(shard+Vector3.FORWARD*0.032,0.014,0.049,0.014,fire,s*0.024)

func sentinel() -> void:
	seal(chest+Vector3(0,0.15,-0.39),0.18)
	for side:float in [-1,1]:
		for i in 3:
			var p := chest+Vector3(side*(0.58+0.094*i),0.39-i*0.08,-0.205)
			plate(p,0.19,0.21,0.095,dark,side*0.075)
			var tip := p+Vector3(side*(0.12+0.062*i),0.46-i*0.07,0.16)
			if style=="pantano":
				tip += Vector3(0,0.13,0)
				shaft(p,tip,0.057,0.012,gold)
				shaft(p.lerp(tip,0.72),tip+Vector3(side*0.15,-0.06,0),0.035,0,dark)
			else:
				shaft(p,tip,0.10,0,dark if style!="hielo" else gold,5)
				shaft(p+Vector3.FORWARD*0.06,tip,0.032,0,fire,4)
		for i in 3:
			plate(chest+Vector3(side*(0.23+i*0.065),0.19+0.085*i,-0.31),0.055,0.18,0.04,gold,side*0.093)
	if id=="guardian_primero":
		arc(chest+Vector3(0,0.4,0.18),0.57,-1.65,1.65,24,0.022)

func soldier() -> void:
	var undead := family=="esbirro"
	var guard := style=="orden"
	var heavy := guard or id=="bruto_camino"
	var depth := 0.15 if not heavy else 0.19
	for side:float in [-1,1]:
		var layers := 3 if heavy or side>0 else 1
		for i in layers:
			var p := chest+Vector3(side*(0.193+i*0.043),0.27-i*0.051,-depth*0.68-0.012*i)
			plate(p,0.115,0.119,0.065,dark,side*0.045)
			if undead or guard:
				shaft(p,p+Vector3(side*0.09,0.205-i*0.042,0.063),0.046,0,gold,5)
		for i in 6:
			var t := i/5.0
			var p := chest+Vector3(side*(0.035+0.17*t),0.065+t*t*0.21,-depth-0.014)
			shaft(p,p+Vector3(side*0.033,0.012+t*0.07,0),0.013,0.013,gold,5)
	seal(chest+Vector3(0,0.045,-depth-0.027),0.073)
	if guard or undead or id=="bobinador":
		bone = 1
		for side:float in [-1,1]:
			var p := head+Vector3(side*0.115,0.095,0)
			if id=="bobinador":
				arc(p,0.096,0,TAU,14,0.013)
			else:
				plate(p,0.036,0.14,0.045,gold,side*0.043)
				shaft(p,p+Vector3(side*0.095,0.235,0.11),0.048,0,dark,5)
	else:
		shaft(chest+Vector3(0,0.235,0),chest+Vector3(0,0.33,0),0.179,0.145,dark,14)
		if id in ["bandolero","bandolera","bruto_camino"]:
			bone = 1
			for i in 3:
				var p := head+Vector3(0,0.018+i*0.023,-0.028)
				shaft(p,p+Vector3.UP*0.035,0.123+i*0.004,0.119+i*0.004,dark,14)
			plate(head+Vector3(0,0.038,-0.151),0.036,0.049,0.014,gold)

func beast() -> void:
	var cat := id=="fiera_monte"
	var bull := id=="toro_ceniza"
	for i in 6:
		var p := chest+Vector3(0,0.19 if not bull else 0.31,i*0.099)
		var tip := p+Vector3(0,(0.36-0.04*i)*(0.65 if cat else 1.0),0.19)
		shaft(p,tip,0.087,0,dark,5)
		shaft(p.lerp(tip,0.53),tip+Vector3.UP*0.023,0.041,0,gold,5)
	bone = 1
	for side:float in [-1,1]:
		var p := head+Vector3(side*0.127,0.05,-0.033)
		plate(p,0.081,0.14,0.058,dark,side*0.041)
		var elbow := p+Vector3(side*0.161,0.12,0.12)
		shaft(p,elbow,0.074,0.048,gold)
		shaft(elbow,elbow+Vector3(side*0.064,0.18,0.16),0.052,0,dark)
		if style=="pantano" or id=="acechador_colmillo":
			shaft(elbow,elbow+Vector3(side*0.13,0.12,-0.11),0.042,0,gold)
	seal(head+Vector3(0,0.128,-0.133),0.079)

func occult() -> void:
	var ghost := family=="espectro"
	var summoner := family=="invocador"
	var widow := id=="invocador_viuda"
	var hub := head+Vector3(0,0.116,0.33)
	var r := 0.49 if ghost else (0.53 if summoner else 0.41)
	for side:float in [-1,1]:
		arc(hub,r,side*0.13,side*2.22,19,0.012)
		arc(hub,r-0.042,side*0.63,side*1.96,14,0.006)
		for i in 5:
			var a := side*(0.24+i*0.443)
			var v := Vector3(sin(a),cos(a),0)
			var p := hub+v*r
			plate(p,0.035,0.068,0.024,fire)
			if widow:
				var bend := p+v*0.23
				shaft(p,bend,0.038,0.024,gold)
				shaft(bend,bend+Vector3(side*0.07,-0.28,-0.22),0.026,0,dark)
			elif not ghost:
				shaft(p-v*0.046,p+v*(0.145 if i%2==0 else 0.065),0.045,0,gold,5)
		for i in 3:
			var p := chest+Vector3(side*(0.155+i*0.068),0.21-i*0.037,-0.165)
			plate(p,0.076,0.146,0.052,dark,side*0.068)
			shaft(p,p+Vector3(side*0.112,0.21,0.13),0.041,0,gold)
		if id=="espectro_campanero":
			shaft(hub+Vector3(side*r,0,0),hub+Vector3(side*r,-0.412,0),0.008,0.008,gold)
			shaft(hub+Vector3(side*r,-0.4,0),hub+Vector3(side*r,-0.52,0),0.035,0.088,gold)
	seal(chest+Vector3(0,0.055,-0.234),0.098)
	seal(hub+Vector3.UP*r,0.081)
