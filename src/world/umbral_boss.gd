extends Boss
## Los ataques se anuncian en el terreno y se resuelven con el reloj de Boss.
var pulse := 4.5
var twin: Enemy
var crest: Node3D

func _ready() -> void:
	super()
	intro_line = def.description
	# Una constelación de fragmentos sobre el jefe indica el patrón de su ataque.
	crest = Node3D.new()
	add_child(crest)
	crest.position.y = float(get_meta(&"height",2.0)) + 0.8
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _move_color().lightened(0.25)
	mat.metallic = 0.75
	mat.roughness = 0.28
	mat.emission_enabled = true
	mat.emission = _move_color()
	MaterialLibrary.relieve(mat, "cristal", true)
	var index := preload("res://src/world/umbrales.gd").LORDS.find(def.id)
	var count: int = [5,12,8,4,16,6,9,2][index]
	var shard := Props.drum(0.02,0.13,0.46)
	shard.radial_segments = 4
	shard.material = mat
	for i in count:
		var star := MeshInstance3D.new()
		star.mesh = shard
		var angle := TAU*i/count
		star.position = Vector3.RIGHT.rotated(Vector3.FORWARD,angle)*0.76
		star.rotation.z = -angle + PI/2
		if index == 6:
			star.position = Vector3((i%3-1)*0.46,(floori(i/3.0)-1)*0.46,0)
		if index == 7:
			star.scale = Vector3.ONE*1.9
		crest.add_child(star)

func _move_color() -> Color:
	return EnemyFx.color(def.attacks[0].element)

func _blast(c: Combatant, mult: float) -> void:
	var h := HitInfo.make(combatant,attack_damage({})*mult,def.attacks[0].element,[&"area"])
	h.position = c.aim_point()
	h.blockable = false
	c.receive(h)
	EnemyFx.burst(self,c.aim_point(),_move_color(),20,3.0)

func on_phase(_p: int) -> void:
	pulse = 2.7
	if def.id == &"coleccionista_almas":
		combatant.add_shield(combatant.max_health() * 0.05)

func boss_tick(delta: float) -> void:
	crest.rotation.z += delta*(0.25+phase*0.17)
	if not is_instance_valid(target) or not cast.is_empty() or state == &"aparicion":
		return
	pulse -= delta
	if pulse > 0.0:
		return
	pulse = 10.0 - phase
	var at := target.world_position()
	var axis := (at - global_position).slide(Vector3.UP).normalized()
	var side := axis.cross(Vector3.UP)
	match def.id:
		&"titan_sepultado":
			for i in range(-3,4):
				add_strike(at + axis * i * 3, 2.4, 1.6 + i * 0.18)
		&"guardian_tiempo":
			for i in 3:
				add_strike(at, 3.0 + i, 1.0 + i * 1.4)
		&"corazon_bosque":
			for i in 8:
				add_strike(at + Vector3.RIGHT.rotated(Vector3.UP, i * PI / 4) * 5, 2.15, 1.6)
			add_strike(at, 3.0, 3.1)
		&"reina_reflejos":
			for i in range(-2,3):
				add_strike(at + side * i * 3, 1.8, 1.3 + abs(i) * 0.35)
		&"heraldo_eclipse":
			for i in 12:
				add_strike(global_position + Vector3.RIGHT.rotated(Vector3.UP, i * PI / 6) * 7, 2.4, 1.1 + i * 0.14)
		&"coleccionista_almas":
			for i in 5:
				add_strike(at.lerp(global_position, i * 0.25), 2.6, 1.2 + i * 0.35)
		&"arquitecto_vacio":
			for i in range(-1,2):
				for j in range(-1,2):
					add_strike(at + Vector3(i*5,0,j*5), 2.25, 1.7 + j * 0.3)
		&"gemelos_abismo":
			for i in 6:
				var d := Vector3.RIGHT.rotated(Vector3.UP, i * 0.65) * (i + 1)
				add_strike(at + d, 1.7, 1.2 + i * 0.28)
				add_strike(at - d, 1.7, 1.2 + i * 0.28)
			if not is_instance_valid(twin) or twin.is_dead():
				twin = EnemyFactory.spawn(&"fractura_viva", level, global_position + side * 3, {"parent":get_parent(),"summoned":true})
				twin.display_name = "Gemelo · Eco"
				twin.engage(target)

func cleanup() -> void:
	if is_instance_valid(twin):
		twin.queue_free()
	pulse = 4.5
	super()
