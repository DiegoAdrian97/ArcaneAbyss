extends RefCounted
# No registrar huesos en las capas de daño ni empujar al jugador.
const LIMIT := 4
const PARTS := ["hips","spine","chest","head","upperarm","lowerarm","upperleg","lowerleg","neck","upper_fl","upper_fr","lower_fl","lower_fr","upper_hl","upper_hr","lower_hl","lower_hr"]

static func begin(actor: Enemy, direction: Vector3) -> bool:
	if not actor.is_inside_tree() or not actor.model or actor.def.boss or actor.flying or actor.get_tree().get_node_count_in_group(&"caidas") >= LIMIT:
		return false
	var rigs := actor.model.find_children("*","Skeleton3D",true,false)
	if rigs.is_empty():
		return false
	var sk := rigs[0] as Skeleton3D
	if sk.find_bone("hips") < 0 or not sk.find_children("*","PhysicalBone3D",true,false).is_empty():
		return false
	var sim := PhysicalBoneSimulator3D.new()
	sk.add_child(sim)
	sim.add_to_group(&"caidas")
	var bones: Array[PhysicalBone3D] = []
	for i in sk.get_bone_count():
		var bone := String(sk.get_bone_name(i))
		var key := bone.get_slice(".",0).trim_suffix("_l").trim_suffix("_r")
		if key == "spine1":
			key = "spine"
		if not PARTS.has(key):
			continue
		var body := PhysicalBone3D.new()
		body.collision_layer = 0
		body.collision_mask = 1
		body.mass = 4.0 if key in ["hips","chest","spine"] else 1.3
		body.angular_damp = 3.0
		body.linear_damp = 0.8
		sim.add_child(body)
		body.bone_name = bone
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 0.135 if key in ["hips","head","chest"] else 0.082
		shape.shape = sphere
		body.add_child(shape)
		var children := sk.get_bone_children(i)
		if children.size() == 1:
			var offset := sk.get_bone_rest(children[0]).origin.limit_length(0.48)
			body.body_offset = Transform3D(Basis.IDENTITY,offset*0.44)
		if key != "hips":
			body.joint_type = PhysicalBone3D.JOINT_TYPE_CONE
			body.set("joint_constraints/swing_span",52.0)
			body.set("joint_constraints/twist_span",28.0)
		bones.append(body)
	if bones.size()<5:
		sim.queue_free()
		return false
	if actor.anim:
		actor.anim.active = false
	sim.physical_bones_start_simulation()
	for body in bones:
		body.linear_velocity = direction.normalized()*(3.4 if body.bone_name == "chest" else 1.6)+Vector3.UP*0.7
	return true

