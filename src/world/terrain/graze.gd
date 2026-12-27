class_name Graze
extends SkeletonModifier3D
## Baja el cuello a pastar por encima de la animación.

var down := 0.0 ## 0 cabeza en alto, 1 en el pasto
var _bones: Array[Vector2] = [] ## (hueso, giro)


func _process_modification_with_delta(_delta: float) -> void:
	var s := get_skeleton()
	if s == null or down < 0.01:
		return
	if _bones.is_empty():
		for b: Array in [["neck", 1.15], ["head", 0.35]]:
			_bones.append(Vector2(s.find_bone(b[0]), b[1]))
	for b in _bones:
		var i := int(b.x)
		if i < 0:
			continue
		# Giro sobre el eje transversal del animal, sea cual sea la orientación del hueso.
		var pose := s.get_bone_global_pose(i)
		var turn := Basis(Vector3.RIGHT, -b.y * down)
		pose.basis = turn * pose.basis
		s.set_bone_global_pose(i, pose)
