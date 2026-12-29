@tool
class_name Waterfall
extends Node3D
## Salto de agua: dos láminas que caen en parábola desde el borde (-Z local = corriente abajo), espuma al pie,
## bruma y su estruendo. El origen está en el pie, a ras del agua de abajo.

@export var height := 8.0
@export var half := 2.0 ## medio ancho de la lámina
@export var reach := 1.6 ## cuánto se separa de la pared al llegar abajo

const ROWS := 14
const COLS := 10


func _ready() -> void:
	if not Engine.is_editor_hint() and height >= 10 and half >= 2.3 and Region.id_of(self) == &"valle":
		reach = 6.4
		_grotto()
	_sheet(0.0, 1.0, 1.0, 0.0)
	_sheet(-0.35, 0.86, 0.8, 0.37)
	_mist()
	if Engine.is_editor_hint() or DisplayServer.get_name() == "headless":
		return
	var voice := AudioService.loop(&"cascada", self) as AudioStreamPlayer3D
	if voice != null:
		voice.unit_size = 5.0 + height * 0.7
		voice.max_distance = 55.0 + height * 5.0
		voice.position = Vector3(0, height * 0.25, -reach)


## Punto de la lámina a la fracción `t` de la caída.
func at(t: float, out: float = 0.0) -> Vector3:
	return Vector3(0, height * (1.0 - t * t) + 0.02 - t * 0.3, 0.7 - (reach + 0.7 + out) * t)


func _sheet(out: float, width: float, density: float, shift: float) -> void:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()
	var seconds := sqrt(2.0 * height / 9.8)
	for r in ROWS + 1:
		var t := float(r) / ROWS
		var p := at(t, out)
		var d := at(minf(t + 0.03, 1.03), out) - at(t - 0.03, out)
		var normal := Vector3(0, d.z, -d.y).normalized() * -1.0
		for c in COLS + 1:
			var s := float(c) / COLS * 2.0 - 1.0
			# El agua se abre al caer y los flancos van un poco por detrás.
			v.append(Vector3(s * half * width * (1.0 + t * 0.12), p.y, p.z + s * s * 0.35 * t))
			n.append(normal)
			uv.append(Vector2(s * half * width, t * seconds * 3.0))
			col.append(Color(1.0 - absf(s), t, 0.0))
			if r > 0 and c > 0:
				var a := (r - 1) * (COLS + 1) + c - 1
				idx.append_array(PackedInt32Array([a, a + 1, a + COLS + 1, a + 1, a + COLS + 2, a + COLS + 1]))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mat := MaterialLibrary.shader_material("cascada")
	mat.set_shader_parameter(&"densidad", density)
	mat.set_shader_parameter(&"desfase", shift)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 380.0
	add_child(mi)


func _mist() -> void:
	var fall := at(1.0)
	for kind: Array in [[int(clampf(half * height * 0.9, 10.0, 34.0)), 2.6, 1.2 + height * 0.16, 0.16, 0.9, 110.0], [int(clampf(half * 7.0, 8.0, 26.0)), 0.75, 0.42, 0.5, 2.6, 60.0]]:
		var p := GPUParticles3D.new()
		p.amount = kind[0]
		p.lifetime = kind[1]
		p.preprocess = kind[1]
		p.visibility_range_end = kind[5]
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		p.visibility_aabb = AABB(Vector3(-half - 4, -2, -8), Vector3(half * 2 + 8, 9 + height * 0.4, 14))
		var pm := ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pm.emission_box_extents = Vector3(half * 0.95, 0.1, 0.5)
		pm.direction = Vector3(0, 1, -0.5)
		pm.spread = 38.0
		pm.initial_velocity_min = float(kind[4]) * 0.6
		pm.initial_velocity_max = float(kind[4]) * (1.0 + height * 0.05)
		pm.gravity = Vector3(0, -0.15, -0.3) if float(kind[1]) > 1.0 else Vector3(0, -7.0, 0)
		pm.scale_min = 0.6
		pm.scale_max = 1.3
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
		var ramp := GradientTexture1D.new()
		ramp.gradient = fade
		pm.color_ramp = ramp
		p.process_material = pm
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.8))
		g.set_color(1, Color(1, 1, 1, 0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		t.width = 32
		t.height = 32
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = t
		m.albedo_color = Color(0.7, 0.77, 0.8, kind[3])
		m.roughness = 1.0
		m.proximity_fade_enabled = true
		m.proximity_fade_distance = 0.6
		var q := QuadMesh.new()
		q.size = Vector2.ONE * float(kind[2])
		q.material = m
		p.draw_pass_1 = q
		p.position = Vector3(0, 0.15, fall.z)
		add_child(p)

## Molde de tools/arte/abismo.py estirado a la medida, con UV en metros.
func _stone(template: String, scale_by: Vector3, stone: String, at: Vector3, turn := Vector3.ZERO) -> MeshInstance3D:
	var v := Props.mesh(template).get_faces().duplicate()
	for i in v.size():
		v[i] *= scale_by
	var mi := MeshInstance3D.new()
	mi.mesh = RegionKit.new()._commit(v, stone)
	mi.position = at
	mi.rotation = turn
	return mi

func _rock(size: Vector3, base: Vector3, stone := "roca") -> void:
	var block := Props.solid(size)
	block.position = base
	block.add_child(_stone("plantilla_roca", size, stone, Vector3.ZERO))
	add_child(block)

func _grotto() -> void:
	# La boca queda delante del talud, cubierta por el salto.
	_rock(Vector3(5.0,1.65,5.25),Vector3(0,-1.5,-2.85),"piedra_rustica")
	for i in 7:
		_rock(Vector3(2.45,1.48-i*0.18,0.55),Vector3(0,-1.5,-5.74-i*0.54),"piedra_rustica")
	for side in [-1,1]:
		_rock(Vector3(1.2,3.8,5.0),Vector3(side*2.14,0,-2.72))
		for i in 5:
			add_child(_stone("plantilla_penasco_%d" % (i % 3), Vector3(1.1, 2.3, 1.1), "roca", Vector3(side*2.4,1.45,-0.6-i*0.99), Vector3(0.1,i*0.7,0.1)))
	_rock(Vector3(5.6,1.15,5.0),Vector3(0,3.1,-2.5))
	for i in 9:
		add_child(_stone("plantilla_estalactita", Vector3(0.3, 0.35+0.12*(i%4), 0.3), "roca", Vector3(i*0.54-2.16,3.0,-4.7), Vector3(0, i*1.3, 0)))
	var treasure := Chest.new()
	treasure.uid = StringName("valle/gruta_%d_%d"%[roundi(position.x),roundi(position.z)])
	treasure.tier = "oculto"
	treasure.level = maxi(9,GameSession.character.level) if GameSession.character else 9
	treasure.position = Vector3(0,0.15,-1.55)
	treasure.rotation.y = PI
	add_child(treasure)
	add_child(Props.light(Color("63c6cb"),1.6,4.8,Vector3(0,2.4,-2.4)))
