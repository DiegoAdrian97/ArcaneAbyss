extends Node3D
# Siluetas espirituales articuladas. El controlador del jugador conserva su cápsula.
var limbs: Array[Node3D] = []
var kind := 0
var time := 0.0
var phase := 0.0
var animal: MountLook
var torso := Node3D.new()
var fur := StandardMaterial3D.new()
var light := StandardMaterial3D.new()

func part(parent: Node3D, pos: Vector3, size: Vector3, bright := false, angle := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var shape := SphereMesh.new()
	shape.radial_segments = 10
	shape.rings = 5
	m.mesh = shape
	m.material_override = light if bright else fur
	m.position = pos
	m.rotation.z = angle
	m.scale = size
	parent.add_child(m)
	return m

func build(index: int) -> void:
	kind = index
	fur.albedo_color = Color(["70432b","465675","aabf98","593c2a","3e405a"][index])
	light.albedo_color = Color(["f8b353","62dcff","bcffad","6caf42","ffdc84"][index])
	light.emission_enabled = true
	light.emission = light.albedo_color
	light.emission_energy_multiplier = 0.55
	MaterialLibrary.relieve(fur, "pelaje", true)
	MaterialLibrary.relieve(light, "pelaje", true)
	add_child(torso)
	if kind in [1,2]:
		animal = MountLook.make(&"ciervo" if kind == 2 else &"acechador")
		if animal.anim:
			torso.add_child(animal)
			animal.gait(0,0)
			var aura := StandardMaterial3D.new()
			aura.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			aura.albedo_color = Color(light.albedo_color,0.13)
			aura.emission_enabled = true
			aura.emission = light.albedo_color
			aura.emission_energy_multiplier = 0.25
			for mesh: MeshInstance3D in animal.find_children("*","MeshInstance3D",true,false):
				mesh.material_overlay = aura
			return
		animal.free()
		animal = null
	if kind == 3:
		part(torso,Vector3.UP*0.94,Vector3(0.58,1.95,0.53))
		for i in 7:
			var offset := Vector3(0.55,0,0).rotated(Vector3.UP,TAU*i/7.0)
			part(torso,offset*0.65+Vector3.UP*0.12,Vector3(0.72,0.24,0.22)).rotation.y = TAU*i/7.0
			part(torso,offset+Vector3.UP*(1.6+i%2*0.25),Vector3(0.96,0.78,0.9),true)
		part(torso,Vector3.UP*2.1,Vector3(1.25,0.83,1.25),true)
		return
	var bird := kind == 4
	var bear := kind == 0
	var h := 0.86 if bear else 0.73
	var width := 0.86 if bear else 0.5
	part(torso,Vector3.UP*h,Vector3(width,width*1.1,1.55))
	var head := Vector3(0,h+0.27,-0.67)
	part(torso,head,Vector3.ONE*(0.55 if bear else 0.39))
	part(torso,head+Vector3(0,-0.055,-0.24),Vector3(0.27,0.2,0.41),bird)
	for side in [-1.0,1.0]:
		part(torso,head+Vector3(0.12*side,0.04,-0.175 if not bear else -0.25),Vector3.ONE*0.068,true)
		if not bird:
			part(torso,head+Vector3(side*0.15,0.2,0),Vector3(0.13,0.15 if bear else 0.32,0.12),false,-side*0.3)
		if kind == 2:
			for j in 3:
				part(torso,head+Vector3(side*(0.17+j*0.11),0.39,0),Vector3(0.045,0.65-j*0.07,0.055),true,-side*(0.12+j*0.24))
		for front in range(1 if bird else 2):
			var joint := Node3D.new()
			torso.add_child(joint)
			limbs.append(joint)
			joint.position = Vector3(side*width*0.32,h,0.0 if bird else (front-0.5)*0.94)
			if bird:
				for i in 6:
					part(joint,Vector3(side*(0.42+i*0.12),0,i*0.11-0.26),Vector3(1.14,0.09,0.22),i==5,-side*0.09)
			else:
				part(joint,Vector3.DOWN*h*0.45,Vector3(width*0.32,h,width*0.36))
				part(joint,Vector3(0,-h+0.1,-0.06),Vector3(width*0.36,0.19,0.29),true)
	if kind == 1:
		part(torso,Vector3(0,h,0.93),Vector3(0.2,0.26,0.86)).rotation.x = 0.4

func _process(delta: float) -> void:
	var p := get_parent() as Player
	visible = not p.body.first_person and not p.dead
	rotation.y = p.look_yaw-p.rotation.y
	time += delta
	var pace := Vector2(p.velocity.x,p.velocity.z).length()
	if animal:
		animal.gait(pace,delta)
		return
	phase += delta*pace*2.7
	torso.position.y = sin(time*3)*0.014 + (0.33 if kind == 4 else 0.0)
	torso.rotation.z = sin(time*2)*0.045 if kind == 3 else 0.0
	for i in limbs.size():
		if kind == 4:
			limbs[i].rotation.z = (1 if i else -1)*sin(time*8)*0.59
		else:
			limbs[i].rotation.x = (1 if i in [0,3] else -1)*sin(phase)*minf(0.62,pace*0.15)

