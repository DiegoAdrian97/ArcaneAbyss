extends Node3D
## Arena gris de pruebas (GDD 15): piso, escalones, rampas, paredes y 3 muñecos.
## Propiedades para capturas: arma, escudo, clip, clip_t, look_pitch.

const Dummy := preload("res://tests/escenas/arena_dummy.gd")

@export var arma: StringName = &"espada_hierro"
@export var escudo: StringName = &""
## Clip del viewmodel a congelar (vacío = juego normal).
@export var clip: StringName = &""
@export var clip_t: float = 0.0
@export var look_pitch: float = 0.0
## Capturas de la magia en la mano: "elemento" del destello al soltar / del brillo de carga.
@export var destello: StringName = &""
@export var carga: StringName = &""
@export var con_jugador := true

var player: Player
var dummies: Array[Node3D] = []

func _ready() -> void:
	_environment()
	_box(Vector3(40, 1, 40), Vector3(0, -0.5, 0), Color("55524e"))
	for side: Array in [[Vector3(40, 4, 1), Vector3(0, 2, -20)], [Vector3(40, 4, 1), Vector3(0, 2, 20)],
			[Vector3(1, 4, 40), Vector3(-20, 2, 0)], [Vector3(1, 4, 40), Vector3(20, 2, 0)]]:
		_box(side[0], side[1], Color("45474a"))
	# Escalones de 0.25 y un bloque de 0.8 que no se puede subir caminando.
	for i in 5:
		_box(Vector3(3, 0.25 * (i + 1), 0.6), Vector3(-8, 0.125 * (i + 1), -i * 0.6), Color("6f6a63"))
	_box(Vector3(3, 0.8, 2), Vector3(-13, 0.4, 0), Color("6f6a63"))
	for ramp: Array in [[30.0, 8.0], [45.0, 13.0]]:
		var r := _box(Vector3(3, 0.3, 6), Vector3(ramp[1], 1.3, -3), Color("6a5440"))
		r.rotation_degrees.x = ramp[0]
		r.set_meta(&"superficie", &"madera")
	for at: Vector3 in [Vector3(0, 0, -2.2), Vector3(3, 0, -5), Vector3(-3, 0, -9)]:
		var d := Dummy.new()
		d.position = at
		add_child(d)
		dummies.append(d)
	if con_jugador:
		_spawn_player()

func _spawn_player() -> void:
	for pair: Array in [[&"arma_principal", arma], [&"arma_secundaria", escudo]]:
		if pair[1] != &"":
			var item := ItemInstance.new()
			item.uid = "arena_" + pair[1]
			item.base_id = pair[1]
			GameSession.character.equipment[pair[0]] = item
		else:
			GameSession.character.equipment.erase(pair[0])
	player = (load("res://scenes/player/player.tscn") as PackedScene).instantiate()
	add_child(player)
	player.look_pitch = deg_to_rad(look_pitch)
	if clip != &"":
		player.viewmodel.pose.call_deferred(clip, clip_t)
	if destello != &"" or carga != &"":
		_hand_vfx.call_deferred()

func _hand_vfx() -> void:
	for i in 3:
		await get_tree().process_frame
	VfxLib.manual = true
	SpellVfx.root_override = self
	var mouth := player.get_node(^"boca_conjuro") as Node3D
	var spec := SpellFactory.build(carga if carga != &"" else destello, &"proyectil", &"ninguno", player.combatant)
	if carga != &"":
		var glow := SpellVfx.overcharge_glow(spec, player) as VfxNode
		SpellVfx.overcharge_update(glow, 1.0)
		glow.advance(0.3)
	else:
		SpellVfx.muzzle(spec, mouth)
		(get_child(-1) as VfxNode).advance(0.1)

func _environment() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("1b1f2a")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("8a93a8")
	env.environment.ambient_light_energy = 0.7
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment.glow_enabled = true
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)

func _box(size: Vector3, at: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = at
	body.set_meta(&"superficie", &"piedra")
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var m := BoxMesh.new()
	m.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	m.material = mat
	mesh.mesh = m
	body.add_child(mesh)
	add_child(body)
	return body
