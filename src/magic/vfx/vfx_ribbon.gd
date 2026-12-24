class_name VfxRibbon
extends MeshInstance3D
## Camera-facing polyline strips (bolts, trails, beams) expanded in the vertex shader.

var _im := ImmediateMesh.new()

func _init(element: StringName = &"fisico", params: Dictionary = {}) -> void:
	mesh = _im
	material_override = VfxLib.mat("ribbon", params)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	VfxLib.paint(self, element)

func clear() -> void:
	_im.clear_surfaces()

## Adds one strip. taper narrows towards the end (0..1); pointy also thins the start.
func add(points: PackedVector3Array, width: float, taper := 0.0, pointy := false) -> void:
	var n := points.size()
	if n < 2:
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var along := 0.0
	for i in n:
		var t := float(i) / (n - 1)
		var dir := points[mini(i + 1, n - 1)] - points[maxi(i - 1, 0)]
		if i > 0:
			along += points[i].distance_to(points[i - 1])
		var w := width * 0.5 * (1.0 - taper * t)
		if pointy:
			w *= clampf(minf(t, 1.0 - t) * 5.0, 0.15, 1.0)
		for side: float in [0.0, 1.0]:
			_im.surface_set_normal(dir.normalized() if dir.length_squared() > 1e-8 else Vector3.FORWARD)
			_im.surface_set_uv(Vector2(side, along))
			_im.surface_set_uv2(Vector2(w, t))
			_im.surface_add_vertex(points[i])
	_im.surface_end()

## Midpoint-displaced polyline for lightning.
static func jagged(from: Vector3, to: Vector3, amp: float, detail: int, rng: RandomNumberGenerator) -> PackedVector3Array:
	var pts := PackedVector3Array([from, to])
	var a := amp
	for d in detail:
		var next := PackedVector3Array()
		for i in pts.size() - 1:
			var m := (pts[i] + pts[i + 1]) * 0.5
			var dir := (pts[i + 1] - pts[i]).normalized()
			var side := dir.cross(Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5)).normalized()
			next.append(pts[i])
			next.append(m + side * a * rng.randf_range(0.35, 1.0))
		next.append(pts[pts.size() - 1])
		pts = next
		a *= 0.52
	return pts
