extends RefCounted
## Cuerpos construidos en la pose de reposo. Se comparte geometría, nunca la pose.
const SURFACES := {"laton":"bronce", "pantano":"piel_bicho", "hielo":"hielo", "vacio":"obsidiana"}
const PALETTES := {
	"laton":["191f29","946433","f6c179","32626b","62fff6"],
	"pantano":["29352b","69753c","d1af76","ed692e","bafc65"],
	"hielo":["162943","46748c","cfecfa","6986bf","6ceaff"],
	"vacio":["1b1027","513453","dbbd93","943456","f376ee"]
}
static var bodies := {}
static var surfaces := {}
var sk: Skeleton3D
var skin := Skin.new()
var st := SurfaceTool.new()
var palette: Array
var family: String
var biome: String
var vertex := 0

static func attach(root: Node3D, id: String) -> void:
	var suffix := id.get_slice("_", id.get_slice_count("_") - 1)
	if not SURFACES.has(suffix) or root.has_meta(&"cuerpo_regional"):
		return
	var family_id := id.trim_suffix("_" + suffix)
	if family_id not in ["guardian","esbirro_oseo","espectro","acechador","invocador","hechicero"]:
		return
	var skeleton := root.find_child("Skeleton3D", true, false) as Skeleton3D
	if not skeleton:
		return
	if not bodies.has(id):
		var maker := new()
		maker.sk = skeleton
		maker.family = family_id
		maker.biome = suffix
		bodies[id] = maker.build()
	for mi in skeleton.find_children("*", "MeshInstance3D", true, false):
		if mi.name != &"elite":
			mi.free()
	var body := MeshInstance3D.new()
	body.name = suffix
	body.mesh = bodies[id][0]
	body.skin = bodies[id][1]
	body.skeleton = ^".."
	body.extra_cull_margin = 0.75
	skeleton.add_child(body)

func build() -> Array:
	palette = PALETTES[biome]
	for i in sk.get_bone_count():
		skin.add_bind(i, sk.get_bone_global_rest(i).affine_inverse())
	if not surfaces.has(biome):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://src/enemies/regional.gdshader")
		for channel in ["albedo","normal","orm"]:
			mat.set_shader_parameter(channel + "_tex", MaterialLibrary._pbr(SURFACES[biome], channel))
		surfaces[biome] = mat
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(surfaces[biome])
	if family == "acechador":
		beast()
	elif family == "espectro" and biome in ["hielo","laton"]:
		glider()
	elif biome == "vacio" and family in ["esbirro_oseo","hechicero","invocador"]:
		fissure()
	else:
		upright()
	var mesh := st.commit()
	mesh.resource_name = family + "_" + biome
	return [mesh, skin]

func pos(joint: String) -> Vector3:
	return sk.get_bone_global_rest(sk.find_bone(joint)).origin

# Perfil elíptico, cerrado y con normales analíticas. El cuarto canal indica bioluminiscencia.
func form(joint: String, a: Vector3, b: Vector3, radius: float, end: float, tone: int, flat := 1.0, rounded := false, sides := 9) -> void:
	var axis := (b-a).normalized()
	if axis.is_zero_approx(): return
	var u := axis.cross(Vector3.FORWARD if absf(axis.z) < 0.9 else Vector3.UP).normalized()
	var v := axis.cross(u)
	var length := a.distance_to(b)
	var rings := 8 if rounded else 4
	var j := sk.find_bone(joint)
	var tint := Color(palette[tone]).srgb_to_linear()
	tint.a = 1.0 if tone == 4 else 0.0
	for k in rings:
		var f := float(k)/(rings-1)
		var t: float = 0.5 - 0.5*cos(f*PI) if rounded else [0.0, 0.035, 0.965, 1.0][k]
		var r := lerpf(radius,end,t) * (sin(f*PI) if rounded else (0.0 if k in [0,3] else 1.0))
		for i in sides+1:
			var angle := TAU*i/sides
			var radial := u*cos(angle) + v*sin(angle)*flat
			var normal := u*cos(angle) + v*sin(angle)/flat
			if rounded:
				normal = normal*sin(PI*f) - axis*cos(PI*f)*radius*2.0/length
			elif k in [0,3]:
				normal = axis * (-1.0 if k == 0 else 1.0)
			else:
				normal += axis * (radius-end)/length
			st.set_normal(normal.normalized())
			st.set_color(tint)
			st.set_uv(Vector2(float(i)/sides, f))
			st.set_bones(PackedInt32Array([j,0,0,0]))
			st.set_weights(PackedFloat32Array([1,0,0,0]))
			st.add_vertex(a.lerp(b,t) + radial*r)
			vertex += 1
			if k == 0 or i == 0: continue
			var q := vertex-1
			var h := q-sides-1
			if k > 1:
				st.add_index(h-1)
				st.add_index(q-1)
				st.add_index(h)
			if k < rings-1:
				st.add_index(h)
				st.add_index(q-1)
				st.add_index(q)

func bulb(j: String, p: Vector3, x: float, y: float, z: float, c: int) -> void:
	form(j,p-Vector3.UP*y,p+Vector3.UP*y,x,x,c,z/x,true,12)

func link(j: String, tip: String, r: float, end: float, c: int) -> void:
	var a := pos(j)
	var b := pos(tip)
	form(j,a.lerp(b,-0.08),a.lerp(b,1.12),r*0.84,end*0.85,c)
	form(j,a.lerp(b,0.04),a.lerp(b,0.43),r*1.07,r*0.96,1 if c==0 else 0)
	form(j,a.lerp(b,0.38),a.lerp(b,0.47),r*1.08,r*1.03,2,1.0,false,8)

func spike(j: String, p: Vector3, dir: Vector3, r: float, color := 2) -> void:
	form(j,p,p+dir,r,0.002,color,0.75,false,6)

func beast() -> void:
	var h := pos("head")
	var c := pos("chest")
	var mud := biome == "pantano"
	var ice := biome == "hielo"
	var w := 0.39 if mud else (0.32 if ice else 0.19)
	link("hips","spine1",w*0.75,w,0)
	link("spine1","chest",w,w,1)
	bulb("chest",c,w,0.38 if ice else 0.25,0.47,1)
	form("chest",c,pos("neck"),w*0.81,0.21,1)
	link("neck","head",0.28,0.22,0)
	bulb("head",h,w,0.18 if mud else 0.27,0.33,1)
	for side in [-1.0,1.0]:
		var s := float(side)
		for leg in ["f","h"]:
			var end: String = leg + ("r" if s>0 else "l")
			form("chest" if leg=="f" else "hips",c if leg=="f" else pos("hips"),pos("upper_"+end),0.19,0.14,0)
			link("upper_"+end,"lower_"+end,w*0.55,0.095,1)
			if leg == "h":
				link("lower_"+end,"hock_"+end,0.11,0.075,0)
				link("hock_"+end,"paw_"+end,0.07,0.09,1)
			else:
				link("lower_"+end,"paw_"+end,0.105,0.085,0)
			var foot: String = "paw_"+end
			bulb(foot,pos(foot),0.115,0.09,0.16,1)
			for i in 3:
				spike(foot,pos(foot)+Vector3((i-1)*0.061,0,-0.08),Vector3(0,-0.055,-0.14),0.04)
		var eye := h+Vector3(s*w*0.64,0.085,-0.205)
		form("head",eye,eye+Vector3(s*0.11,0.08,0.06),0.085,0.047,0)
		bulb("head",eye+Vector3(0,0,-0.02),0.047,0.026,0.04,4)
		spike("head",eye+Vector3(0,0.06,-0.05),Vector3(0.19*s,0.14,0.18),0.072)
		for i in 5:
			var q := c+Vector3(s*w*0.48,0.18-i*0.031,-0.34+i*0.16)
			form("chest",q,q+Vector3(s*0.13,0.19,0.14),0.134,0.041,0 if i%2 else 1)
		if mud:
			for i in 4:
				var p := c+Vector3(0.19*s,0.05,0.16*i-0.32)
				bulb("chest",p,0.245,0.16,0.14,3 if i==0 else 1)
				spike("chest",p,Vector3(s*0.39,0.1,0.21),0.085)
			for i in 5:
				spike("jaw",pos("jaw")+Vector3(s*(0.07+i*0.045),-0.075,-0.27+i*0.025),Vector3(0,0.14,-0.035),0.029)
		elif ice:
			var p := h+Vector3(0.18*s,0.14,0.01)
			for i in 12:
				var a := i*0.39
				var b := a+0.39
				var q := h+Vector3((0.34+0.018*i)*s,0.13+cos(b)*0.31,sin(b)*0.31)
				form("head",p,q,0.14-0.009*i,0.13-0.009*i,2 if i%3 else 3)
				p=q
			for i in 5:
				spike("chest",c+Vector3(0.1*s,0.24,i*0.12-0.24),Vector3(0.09*s,0.36-i*0.044,0.21),0.10)
		else:
			for i in 5:
				spike("chest",c+Vector3(s*0.13,0,i*0.14-0.32),Vector3(s*(0.65-0.08*i),0.33,0.5),0.1,3)
			spike("head",h+Vector3(0.1*s,0.06,-0.2),Vector3(s*0.14,-0.23,-0.55),0.105)
	bulb("jaw",pos("jaw")+Vector3(0,-0.08,-0.11),w*0.88,0.084,0.26,0)
	link("tail1","tail2",0.14,0.1,1)
	link("tail2","tail3",0.1,0.07,0)
	spike("tail3",pos("tail3"),Vector3(0,0.05,0.4),0.11,3)

func upright() -> void:
	var c := pos("chest")
	var h := pos("head")
	var hip := pos("hips")
	var heavy := family == "guardian"
	var ghost := family == "espectro"
	var small := family == "esbirro_oseo"
	var brood := family == "invocador"
	var mud := biome == "pantano"
	var ice := biome == "hielo"
	var w := 0.52 if heavy else (0.36 if brood else (0.27 if small else 0.23))
	if heavy and ice: w = 0.62
	if heavy and mud: w = 0.43
	if brood and ice: w = 0.31
	var r := 0.19 if heavy else (0.10 if small else 0.083)
	var metal := biome=="laton"
	link("hips","spine",w*0.82,w*0.63,0)
	form("hips",hip-Vector3.UP*0.1,hip+Vector3.UP*0.11,w*0.88,w*0.74,0,0.82)
	if (brood and not ice) or (family=="hechicero" and not mud) or ghost:
		var hem := 0.54 if brood else (0.41 if ghost else 0.34)
		var end := 0.54 if ghost else (0.16 if brood else 0.26)
		for i in 14:
			var ray := Vector3.RIGHT.rotated(Vector3.UP,TAU*i/14.0)
			var base := hip+ray*w*0.59
			var tail := Vector3(hip.x,end+0.067*sin(i*8.0),hip.z)+ray*hem
			form("hips",base+Vector3.UP*0.09,tail,0.081,hem*0.28,0 if i%3 else 1,0.86,false,6)
			spike("hips",tail,Vector3.DOWN*(0.10+0.07*sin(i)),hem*0.2,2 if i%3==0 else 1)
	for i in 3:
		var level := hip+Vector3.UP*(0.055*i)
		form("hips",level,level+Vector3.UP*0.045,w*0.9,w*0.9,2 if i==1 else 0,0.84,false,12)
	link("spine","chest",w*0.68,w,1)
	bulb("chest",c+Vector3.UP*0.08,w,0.42 if heavy else 0.29,w*0.86,1)
	link("chest","head",w*0.64,w*0.47,0)
	bulb("head",h,0.20 if heavy else 0.16,0.21,0.18,0)
	if heavy and ice:
		for i in 5:
			var q := c+Vector3(0,0.32-i*0.12,-0.31)
			form("chest",q,q+Vector3.DOWN*0.14,0.66-i*0.055,0.57-i*0.055,3 if i%2 else 1,0.45,false,6)
	if not metal:
		var jaw := h+Vector3(0,-0.16,-0.18)
		form("head",h+Vector3(0,0.11,-0.1),jaw,0.136,0.063,1,0.79,false,7)
		spike("head",h+Vector3(0,0.08,-0.18),Vector3(0,-0.18,-0.082),0.047,2)
		for i in 5:
			spike("head",jaw+Vector3((i-2)*0.023,0.04,-0.034),Vector3((i-2)*0.009,-0.07-0.02*(i%2),-0.026),0.013,2)
	else:
		form("head",h-Vector3.UP*0.12,h+Vector3.UP*0.17,0.174,0.23,0,0.91,false,8)
	for side in [-1.0,1.0]:
		var s := float(side)
		var suffix := ".r" if s>0 else ".l"
		var hand := "hand"+suffix
		var tip := pos(hand)
		var arm := "upperarm"+suffix
		form("chest",c,pos(arm),w*0.63,r*1.25,1,1.0,true)
		link(arm,"lowerarm"+suffix,r*1.35,r,1)
		link("lowerarm"+suffix,"wrist"+suffix,r,r*1.35,0)
		bulb(hand,tip,r*1.1,r*1.5,r,2 if ice else 1)
		for i in 3:
			spike(hand,tip+Vector3(0,-r*0.55,(i-1)*r*0.56),Vector3(s*0.04,-r*1.8,-0.08),r*0.32)
		if not ghost:
			form("hips",hip,pos("upperleg"+suffix),r*1.35,r*1.42,0)
			link("upperleg"+suffix,"lowerleg"+suffix,r*1.63,r*1.13,0)
			link("lowerleg"+suffix,"foot"+suffix,r*1.28,r,1)
			var foot := "foot"+suffix
			bulb(foot,pos(foot)+Vector3.FORWARD*0.045,r*1.2,0.11,r*1.8,0)
		var eye := h+Vector3(s*0.075,0.04,-0.18)
		bulb("head",eye,0.048,0.021,0.027,4)
		form("head",eye+Vector3(-s*0.045,0.019,-0.018),eye+Vector3(s*0.12,0.11,0.11),0.031,0.08,2 if heavy else 1,0.55)
		spike("head",eye+Vector3(s*0.065,0,0.07),Vector3(s*0.07,-0.18,-0.06),0.058,2)
		for i in 3:
			var q := c+Vector3(0,0.16-i*0.075,-w*0.79)
			var fin := c+Vector3(w*s*0.97,0.23-i*0.081,-w*0.32)
			form("chest",q,fin,r*0.44,r*0.55,2 if i==0 else 0,0.68)
		var elbow := pos("lowerarm"+suffix)
		form("lowerarm"+suffix,elbow,elbow.lerp(tip,0.65),r*1.34,r*1.11,1,0.86,false,7)
		spike("lowerarm"+suffix,elbow,Vector3(s*r*1.55,0.16,0.09),r*0.79,2)
		if heavy:
			for i in 4:
				var edge := hip+Vector3(s*(0.23+0.055*i),0.17-i*0.073,-0.19)
				form("hips",edge,edge+Vector3(s*0.05,-0.13,0.02),0.19,0.14,1 if i%2 else 0,0.81,false,6)
		if mud:
			match family:
				"guardian":
					var p := pos(arm)
					for i in 4:
						var q := p + Vector3(s*(0.28+i*0.09),0.65-i*0.097,0.18*i-0.15)
						form(arm,p,q,0.11,0.04,0)
						spike(arm,q,Vector3(s*0.2,0.22,0),0.058,1)
						spike(arm,q,Vector3(s*0.14,-0.76+0.07*i,0.11),0.052,1)
						bulb(arm,q,0.13,0.09,0.14,1)
				"esbirro_oseo":
					var p := tip+Vector3(s*0.14,0.08,-0.12)
					bulb(hand,p,0.21,0.18,0.23,3)
					for j: int in [-1,1]:
						spike(hand,p+Vector3(0,0.095*j,-0.08),Vector3(0,-0.04*j,-0.35),0.11,3)
					bulb("chest",c+Vector3(0,0.13,0.16),0.45,0.29,0.25,1)
				"espectro":
					for i in 5:
						var p := c+Vector3(s*0.2,0.04,i*0.08-0.15)
						spike("chest",p,Vector3(s*(0.2+i*0.043),-1.08+i*0.08,0.21),0.059,1)
					form(hand,tip,tip+Vector3.DOWN*0.32,0.016,0.014,2)
					bulb(hand,tip+Vector3.DOWN*0.36,0.1,0.16,0.11,4)
				"hechicero":
					for i in 4:
						var q := c+Vector3(s*(0.28+i*0.076),0.71-i*0.11,0.13)
						form("chest",c,q,0.065,0.031,1)
						bulb("chest",q,0.095,0.13,0.095,3)
						bulb("chest",q+Vector3.FORWARD*0.078,0.036,0.047,0.04,4)
				"invocador":
					for i in 4:
						var q := c+Vector3(0.24*s,0.04+i*0.14,0.16)
						bulb("chest",q,0.23,0.13,0.24,3 if i%2 else 2)
						spike("chest",q,Vector3(s*0.22,-0.21,0.21),0.053,4)
		elif ice:
			match family:
				"guardian":
					for i in 4:
						var q := pos(arm)+Vector3(s*0.095*i,0.0,0.12*i-0.12)
						form(arm,q-Vector3.UP*0.34,q+Vector3.UP*(0.61-0.1*i),0.165,0.084,2 if i%2 else 3,0.85,false,5)
					spike(hand,tip,Vector3(0,-0.28,-0.48),0.25,2)
				"esbirro_oseo":
					for i in 5:
						spike("chest",c,Vector3(s*(0.14+i*0.11),0.74-i*0.12,0.23),0.114,2 if i%2 else 3)
					spike(hand,tip,Vector3(0,0,-0.39),0.115,2)
				"hechicero":
					for i in 7:
						var a := (i+0.5)*PI/7
						var q := h+Vector3(s*sin(a)*0.48,cos(a)*0.48,0.085)
						form("head",q,q+Vector3(s*cos(a),-sin(a),0)*0.17,0.062,0.045,2,0.6,false,5)
					bulb(hand,tip+Vector3.FORWARD*0.12,0.104,0.104,0.104,4)
				"invocador":
					var q := h+Vector3(0.49*s,0.46,0.17)
					form("head",h,q,0.105,0.043,2)
					for i in 4:
						spike("head",h.lerp(q,0.35+i*0.19),Vector3(s*0.045,0.24+i*0.06,-0.07),0.063)
					bulb("chest",c+Vector3(0,0.21,0.11),0.44,0.34,0.28,3)
		elif biome == "laton":
			var axle := pos(arm)
			var span := 0.7 if ghost else (0.46 if heavy else 0.29)
			var hub := axle + Vector3(s*span,0.16,0.12)
			form("chest",c,hub,0.11,0.07,2)
			var size := 0.31 if heavy else (0.19 if ghost else 0.22)
			form("chest",hub-Vector3.FORWARD*0.12,hub+Vector3.FORWARD*0.12,size,size,1,1.0,false,12)
			form("chest",hub,hub+Vector3.FORWARD*0.16,size*0.48,size*0.42,4)
			for i in 10:
				var ray := Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/10.0)
				form("chest",hub+ray*size*0.85,hub+ray*size*1.22,0.042,0.039,2,1.0,false,4)
			if heavy:
				form(hand,tip+Vector3.UP*0.21,tip-Vector3.UP*0.23,0.245,0.27,1,1.0,false,8)
				form(hand,tip-Vector3.UP*0.20,tip-Vector3.UP*0.28,0.29,0.29,3)
			elif small:
				for i in 8:
					var ray := Vector3.UP.rotated(Vector3.RIGHT,TAU*i/8.0)
					spike(hand,tip,ray*0.27,0.086)
			elif brood:
				var stack := c+Vector3(s*0.21,0.0,0.15)
				form("chest",stack,stack+Vector3.UP*0.84,0.122,0.083,3)
				for i in 5:
					var q := stack+Vector3.UP*(0.32+i*0.12)
					form("chest",q,q+Vector3.UP*0.039,0.121,0.121,2)
			else:
				spike("chest",hub,Vector3(s*0.51,0.17,0.22),0.12)
		else:
			if ghost:
				for i in 9:
					var a := i*0.29
					var end := c+Vector3(s*(0.42+sin(a)*0.72),cos(a)*0.81,0.13)
					spike("chest",c,end-c,0.099,3)
					spike("chest",end,Vector3(-s*0.14,-0.24,-0.19),0.07,2)
			elif heavy:
				for i in 4:
					var q := pos(arm)+Vector3(0.08*s,i*0.07,0.09*i)
					spike(arm,q,Vector3(s*(0.68-i*0.13),0.26+i*0.16,0.06),0.161,2)
				form(hand,tip,tip+Vector3(0,-0.19,-0.29),0.24,0.29,3,0.84,false,6)

	if ghost:
		for j in ["jb1","jf1","jl1","jr1"]:
			link(j,j.left(2)+"2",0.14,0.085,1)
			var tail: String = j.left(2)+"2"
			spike(tail,pos(tail),Vector3(0,-0.41,0.24),0.1,3)
	if mud and (brood or ghost):
		var size := 0.65 if brood else 0.41
		bulb("head",h+Vector3.UP*0.2,size,0.17,size*0.88,3)
		for i in 12:
			var a := TAU*i/12.0
			bulb("head",h+Vector3(cos(a)*size*0.65,0.32,sin(a)*size*0.57),0.045,0.03,0.041,2)
	if ice and family == "hechicero":
		spike("head",h,Vector3(0,-0.11,-0.41),0.128)
	if biome == "laton":
		form("head",h,h+Vector3.FORWARD*0.23,0.201,0.134,1)
		form("head",h+Vector3.FORWARD*0.22,h+Vector3.FORWARD*0.25,0.097,0.08,4)
	if biome == "vacio" and not small:
		bulb("chest",c+Vector3.FORWARD*w*0.91,0.117,0.15,0.08,4)
		for i in 6:
			spike("head",h,Vector3((i-2.5)*0.13,0.56-absf(i-2.5)*0.09,0.083),0.078,2)

# La raya y el vigía vuelan. Las aletas y las poleas siguen los huesos de los brazos.
func glider() -> void:
	var c := pos("chest")
	var ice := biome == "hielo"
	if ice:
		bulb("chest",c,0.48,0.21,0.62,1)
		for i in 7:
			var q := c+Vector3(0,0.14,0.14*i-0.4)
			spike("chest",q,Vector3(0,0.23-i*0.018,0.24),0.085,2)
		form("chest",c+Vector3.BACK*0.48,c+Vector3(0,-0.44,1.25),0.16,0.05,3)
		spike("chest",c+Vector3(0,-0.44,1.25),Vector3(0,-0.23,0.54),0.078,4)
	else:
		form("chest",c+Vector3.BACK*0.34,c+Vector3.FORWARD*0.34,0.48,0.4,1,1.0,false,12)
		for i in 4:
			var q := c+Vector3.FORWARD*(0.32+0.055*i)
			form("chest",q,q+Vector3.FORWARD*0.075,0.41-0.074*i,0.39-0.074*i,[2,0,3,4][i])
		for i in 7:
			var q := c+Vector3((i-3)*0.079,-0.31,0)
			form("chest",q,q+Vector3(0,-0.59+0.11*absf(i-3),0.18),0.036,0.006,2)
	for side: float in [-1.0,1.0]:
		var arm := "upperarm.r" if side>0.0 else "upperarm.l"
		var pivot := pos(arm)
		form("chest",c,pivot,0.19,0.13,1)
		if ice:
			var eye := c+Vector3(side*0.17,0.01,-0.55)
			bulb("chest",eye,0.084,0.059,0.093,4)
			spike("chest",eye+Vector3(0,0.07,0.1),Vector3(side*0.31,0.09,-0.41),0.095)
			for i in 14:
				var f := i/13.0
				var q := pivot+Vector3(0,0.02,0.61*f-0.22)
				var end := pivot+Vector3(side*(1.31-f*0.94),0.38-0.61*f,0.23+f*0.72)
				form(arm,q,end,0.126-0.052*f,0.009,2 if i%4==0 else 3,0.58,false,6)
		else:
			var centre := pivot+Vector3(side*0.55,0.05,0)
			form(arm,pivot,centre,0.089,0.054,2)
			for i in 14:
				var a := TAU*i/14.0
				var p := centre + Vector3(cos(a),0,sin(a))*0.47
				var q := centre + Vector3(cos(a+TAU/14.0),0,sin(a+TAU/14.0))*0.47
				form(arm,p,q,0.052,0.052,2 if i%2 else 3)
				if i%2 == 0:
					spike(arm,centre,q-centre,0.062,4)

func fissure() -> void:
	var c := pos("chest")
	var small := family=="esbirro_oseo"
	var brood := family=="invocador"
	if small:
		for side: float in [-1.0,1.0]:
			var suffix := ".r" if side>0.0 else ".l"
			link("upperleg"+suffix,"lowerleg"+suffix,0.128,0.062,0)
			link("lowerleg"+suffix,"foot"+suffix,0.085,0.055,2)
			spike("foot"+suffix,pos("foot"+suffix),Vector3(0,-0.055,-0.26),0.093)
		link("hips","spine",0.22,0.12,1)
		link("spine","chest",0.15,0.2,0)
		bulb("chest",c,0.27,0.21,0.23,1)
		for i in 5:
			var q := c+Vector3((i-2)*0.095,0.06,-0.09)
			var tip := q+Vector3((i-2)*0.11,0.51-absf(i-2)*0.105,-0.03)
			form("chest",q,tip,0.082,0.047,2)
			spike("chest",tip,Vector3(0,-0.07,-0.19),0.055,3)
		bulb("chest",c+Vector3.FORWARD*0.224,0.092,0.083,0.057,4)
	else:
		var radius := 0.66 if brood else 0.44
		bulb("chest",c,radius*0.63,radius*0.73,radius*0.61,0)
		for i in 14:
			var a := TAU*i/14
			var ray := Vector3(cos(a),sin(a),0)
			var q := c+ray*radius
			if brood:
				form("chest",c,q,0.095,0.041,2)
				bulb("chest",q,0.104,0.109,0.105,3)
				bulb("chest",q+Vector3.FORWARD*0.094,0.045,0.039,0.03,4)
			else:
				var next := Vector3(cos(a+TAU/14),sin(a+TAU/14),0)
				form("chest",q,c+next*radius,0.098,0.046,2)
				spike("chest",q,ray*(0.21 if i%2 else 0.44),0.091,1)
			if i%2==0:
				spike("hips",pos("hips")+ray*0.09,Vector3(ray.x*0.35,-0.71,ray.y*0.36),0.095,3)
		bulb("chest",c+Vector3.FORWARD*radius*0.46,0.21,0.165,0.11,2)
		bulb("chest",c+Vector3.FORWARD*(radius*0.46+0.088),0.052,0.151,0.05,4)
	for side: float in [-1.0,1.0]:
		var suffix := ".r" if side>0.0 else ".l"
		var hand := "hand"+suffix
		var tip := pos(hand)
		form("chest",c,pos("upperarm"+suffix),0.12,0.08,1)
		link("upperarm"+suffix,"lowerarm"+suffix,0.092,0.066,0)
		link("lowerarm"+suffix,hand,0.078,0.088,3)
		if small:
			var pole := tip+Vector3(side*0.18,0.38,0)
			form(hand,tip-Vector3.UP*0.23,pole,0.039,0.03,2)
			spike(hand,pole,Vector3(0,0.1,-0.64),0.11,3)
		else:
			bulb(hand,tip,0.115,0.097,0.113,4)
