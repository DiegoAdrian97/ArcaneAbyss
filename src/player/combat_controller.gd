class_name CombatController
extends Node
const CAST_CLIPS := "cast_%s_%s"
const WINDUP := 0.14 ## Preparación de reserva para técnicas sin firma.
## Armas, escudo, hechizos y consumibles del jugador. El daño pasa siempre por Combatant.receive.

const HEAVY_THRESHOLD := 0.2
const HEAVY_FULL := 0.9
const COMBO_MEMORY := 0.55
## windup, active, recovery, mult, stamina
const LIGHT := [[0.13, 0.12, 0.23, 1.0, 7.0], [0.13, 0.12, 0.23, 1.0, 7.0], [0.17, 0.13, 0.34, 1.35, 10.0]]
const HEAVY := [0.08, 0.14, 0.38, 1.6, 18.0]
## Barrido en grados: yaw inicial/final (positivo = izquierda), pitch inicial/final.
const ARCS := [[-55.0, 55.0, 14.0, -12.0], [55.0, -55.0, -8.0, 10.0], [12.0, -12.0, 42.0, -34.0], [-75.0, 75.0, 24.0, -20.0]]
const BOW_DRAW := 0.7
const STAFF_CHARGE := 1.0
const STAFF_TAP := 0.15 ## Por debajo de esta carga es un toque: disparo normal.
const SLOT_BITS := {PlayerCommand.SKILL_Q: &"q", PlayerCommand.SKILL_E: &"e", PlayerCommand.SLOT_1: &"rapido_1",
	PlayerCommand.SLOT_2: &"rapido_2", PlayerCommand.SLOT_3: &"rapido_3", PlayerCommand.SLOT_4: &"rapido_4"}
const MASK_TARGETS := (1 << 2) | (1 << 4)

var action: StringName = &""
var combo: int = 0
var loan: StringName = &"" ## elemento prestado (ElementTable): mientras dura, cualquier ranura lo tira y no cuesta maná
var charge: float = 0.0

var _t := 0.0
var _speed := 1.0
var _buffered := false
var _combo_left := 0.0
var _attack_cd := 0.0
var _hit_ids: Array[int] = []
var _sparked := false
var _chopped := false
var _sweep_p := 0.0
var _swing_dir := Vector3.RIGHT ## hacia dónde va la hoja: ahí salpica
var _damage_mult := 1.0
var _cast_spec: SpellSpec
var _cast_at := 0.0
var _cast_side := "l"
var _charge_bit := 0
var _mana_paid := false ## El tajo en curso ya devolvió maná.
var _drink_uid := ""
var _orb: LightOrb
var _channel_bit := 0
var _channel_clip: StringName
var _basic_power := 1.0
var _equipped := []

@onready var player: Player = get_parent() as Player

func _ready() -> void:
	EventBus.actor_damaged.connect(_on_damaged)
	EventBus.equipment_changed.connect(_on_equipment)

# --- Equipo ---

func item_in(slot: StringName) -> ItemInstance:
	var it: ItemInstance = GameSession.character.equipment.get(slot)
	return it if it and it.definition() and not it.broken() else null

## espada baston varita arco, o "" sin arma.
func weapon_kind() -> StringName:
	var it := item_in(&"arma_principal")
	if it and it.definition().category in [&"daga", &"katana", &"mandoble"]:
		return &"espada" # Misma postura, alcance y cadencia propios del objeto.
	return it.definition().category if it else &""

func has_shield() -> bool:
	var it := item_in(&"arma_secundaria")
	return it != null and it.definition().category == &"escudo"

func weapon_def() -> ItemDefinition:
	var it := item_in(&"arma_principal")
	return it.definition() if it else null

## Cadencia relativa del arma (1 = tiempos base).
func weapon_rate() -> float:
	var d := weapon_def()
	return clampf(d.weapon_speed, 0.5, 2.0) if d and d.weapon_speed > 0.0 else 1.0

## "" = físico.
func weapon_element() -> StringName:
	var d := weapon_def()
	return d.element if d and d.element in SpellFactory.ELEMENTS else &""

func _is_melee() -> bool:
	return weapon_kind() in [&"espada", &""]

func _uses_block() -> bool:
	return has_shield() or _is_melee()

## 0..1 de lo que se está cargando, para el aro de la mira.
func charge_shown() -> float:
	match action:
		&"heavy_charge", &"bow": return charge
		&"staff_charge": return clampf((charge - STAFF_TAP) / (1.0 - STAFF_TAP), 0.0, 1.0)
		&"spell_charge": return player.caster.charge_ratio()
	return 0.0

func move_mult() -> float:
	if player.combatant.blocking:
		return Player.BLOCK_MOVE
	return float({&"heavy_charge": 0.6, &"bow": 0.65, &"staff_charge": 0.7, &"spell_charge": 0.7, &"drink": 0.6}.get(action, 1.0)) if action != &"staff_charge" or charge > STAFF_TAP else 1.0

func _attack_speed() -> float:
	return maxf(0.3, player.combatant.stats.get_stat(&"vel_ataque") / 100.0 * weapon_rate())

func _cast_speed() -> float:
	return maxf(0.3, player.combatant.stats.get_stat(&"vel_lanzamiento") / 100.0)

# --- Tick ---

func update(cmd: PlayerCommand, pressed: int, released: int, delta: float) -> void:
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_combo_left = maxf(0.0, _combo_left - delta)
	# Un arma que se rompe deja de contar: refrescar manos.
	if _equipped != [weapon_kind(), has_shield(), item_in(&"arma_principal"), item_in(&"arma_secundaria")]:
		var first := _equipped.is_empty()
		_equipped = [weapon_kind(), has_shield(), item_in(&"arma_principal"), item_in(&"arma_secundaria")]
		if not first:
			_on_equipment(&"arma_principal")
	if player.combatant.speed_mult() <= 0.0:
		cancel()
		return
	if pressed & PlayerCommand.LIGHT:
		toggle_light()
	if pressed & PlayerCommand.ULTIMATE:
		use_ultimate()
	for bit: int in SLOT_BITS:
		if pressed & bit:
			_use_slot(SLOT_BITS[bit], bit)
	if pressed >> 18 and GameSession.character.can_use_bars():
		for i in 24:
			var bit := 1 << (18 + i)
			if pressed & bit:
				_use_slot(CharacterState.slot_at(i + 6), bit)
	for i in 3:
		if pressed & (PlayerCommand.ITEM_1 << i):
			use_item_slot(i)
	_update_channel(cmd)

	# En forma elemental el ataque principal son las descargas de la forma.
	var origin := _muzzle_origin(0.2)
	if cmd.has(PlayerCommand.ATTACK) and player.caster and _attack_cd <= 0.0 and player.caster.form_attack(origin, _aim_from(origin)):
		_attack_cd = 0.3
		player.viewmodel.play(&"spell_cast_throw", 0.3)
	if player.combatant.stats.has_flag(&"forma_elemental"):
		_advance(cmd, released, delta)
		return
	match weapon_kind():
		&"baston", &"varita":
			_update_caster_weapon(cmd, pressed)
		&"arco":
			_update_bow(cmd, pressed)
		_:
			_update_melee(cmd, pressed)
	_update_block(cmd)
	_advance(cmd, released, delta)

func _update_melee(_cmd: PlayerCommand, pressed: int) -> void:
	if not pressed & PlayerCommand.ATTACK:
		return
	if action == &"":
		_start_swing(combo + 1 if _combo_left > 0.0 else 0)
	elif action in [&"swing", &"heavy"]:
		_buffered = true

func _update_caster_weapon(cmd: PlayerCommand, pressed: int) -> void:
	# Un toque dispara; mantener (cualquiera de los dos botones) carga y al soltar pega más y gasta más.
	var bit := PlayerCommand.ATTACK if cmd.has(PlayerCommand.ATTACK) and _attack_cd <= 0.0 else 0
	if bit == 0 and pressed & PlayerCommand.SECONDARY and not has_shield():
		bit = PlayerCommand.SECONDARY
	if bit != 0 and action == &"":
		action = &"staff_charge"
		_charge_bit = bit
		charge = 0.0
		player.viewmodel.play(&"staff_charge", STAFF_CHARGE / _cast_speed())

func _update_bow(cmd: PlayerCommand, pressed: int) -> void:
	player.head.aim_zoom = 22.0 if cmd.has(PlayerCommand.SECONDARY) else 0.0
	if pressed & PlayerCommand.ATTACK and action == &"" and _attack_cd <= 0.0:
		action = &"bow"
		charge = 0.0
		player.viewmodel.play(&"bow_draw", _draw_time())
		AudioService.play(&"arco_tensar")

func _draw_time() -> float:
	return BOW_DRAW * 0.9 / _attack_speed()

func _update_block(cmd: PlayerCommand) -> void:
	var recovering: bool = action == &"swing" and _t > float(LIGHT[combo][0]) + float(LIGHT[combo][1])
	var want: bool = cmd.has(PlayerCommand.SECONDARY) and _uses_block() and player.dodge_left <= 0.0 and (action == &"" or recovering)
	if want and recovering:
		action = &""
		player.viewmodel.set_trail(false)
	if want == player.combatant.blocking:
		return
	player.combatant.set_blocking(want)
	if want:
		player.viewmodel.play(&"guard", 0.14)
	elif action == &"":
		player.viewmodel.stop()

func _advance(cmd: PlayerCommand, released: int, delta: float) -> void:
	if action == &"":
		return
	_t += delta * _speed
	match action:
		&"swing", &"heavy":
			_advance_swing(cmd, released)
		&"heavy_charge":
			charge = minf(1.0, charge + delta * _attack_speed() / HEAVY_FULL)
			if not cmd.has(PlayerCommand.ATTACK):
				_start_heavy()
		&"staff_charge":
			charge = minf(1.0, charge + delta * _cast_speed() / STAFF_CHARGE)
			if not cmd.has(_charge_bit):
				action = &""
				_fire_basic(lerpf(1.0, 2.5, clampf((charge - STAFF_TAP) / (1.0 - STAFF_TAP), 0.0, 1.0)))
		&"bow":
			charge = minf(1.0, charge + delta / _draw_time())
			if not cmd.has(PlayerCommand.ATTACK):
				_release_arrow()
		&"spell_charge":
			var from := _muzzle_origin(-0.2)
			player.caster.update_hold(from, _aim_from(from), delta)
			if released & _charge_bit or not cmd.has(_charge_bit):
				_release_spell()
		&"windup":
			if _t >= _cast_at:
				action = &"cast"
				_t = 0.0
				_cast_at = 0.0
				_launch_held()
		&"cast":
			if _cast_spec and _t >= _cast_at:
				_do_cast()
			if _t >= _cast_at + 0.18:
				action = &""
		&"drink":
			if _drink_uid != "" and _t >= 0.45:
				if InventoryService.use(_drink_uid) == &"":
					AudioService.play(&"pocion")
				else:
					EventBus.toast.emit("Ahora no te hace falta.", &"info")
				_drink_uid = ""
			if _t >= 0.7:
				action = &""
		&"equip":
			if _t >= 0.42:
				action = &""

## Abrir un menú suelta lo que se estaba cargando sin dispararlo ni gastarlo, y corta el rayo mantenido.
func drop_charge() -> void:
	if _channel_bit != 0 or action in [&"spell_charge", &"windup", &"staff_charge", &"bow", &"heavy_charge"]:
		cancel()

func cancel() -> void:
	if action in [&"windup", &"cast"] and player.body:
		player.body.cancel_technique()
	_cast_side = "l"
	action = &""
	_buffered = false
	_cast_spec = null
	_drink_uid = ""
	charge = 0.0
	if player.caster:
		player.caster.cancel_hold()
		player.caster.stop_channel()
	_channel_bit = 0
	player.combatant.set_blocking(false)
	player.head.aim_zoom = 0.0
	player.viewmodel.set_trail(false)
	player.viewmodel.stop()

# --- Cuerpo a cuerpo ---

func _start_swing(index: int) -> void:
	combo = index % 3
	var d: Array = LIGHT[combo]
	action = &"swing"
	_t = 0.0
	_buffered = false
	_hit_ids.clear()
	_mana_paid = false
	_sparked = false
	_chopped = false
	_sweep_p = 0.0
	_damage_mult = d[3]
	# Sin resistencia se pega más lento, pero nunca se queda indefenso.
	_speed = _attack_speed() * (1.0 if player.combatant.spend_stamina(d[4]) else 0.65)
	var clip := "punch_%d" if weapon_kind() == &"" else "slash_%d"
	player.viewmodel.play(StringName(clip % (combo + 1)), (d[0] + d[1] + d[2]) / _speed)

func _start_heavy() -> void:
	action = &"heavy"
	_t = 0.0
	_hit_ids.clear()
	_mana_paid = false
	_sparked = false
	_chopped = false
	_sweep_p = 0.0
	_damage_mult = HEAVY[3] + 0.8 * charge
	_speed = _attack_speed() * (1.0 if player.combatant.spend_stamina(HEAVY[4]) else 0.65)
	player.viewmodel.play(&"heavy_release", (HEAVY[0] + HEAVY[1] + HEAVY[2]) / _speed)

func _advance_swing(cmd: PlayerCommand, released: int) -> void:
	var heavy := action == &"heavy"
	var d: Array = HEAVY if heavy else LIGHT[combo]
	var windup: float = d[0]
	var active: float = d[1]
	# Mantener durante la anticipación convierte el tajo en ataque pesado.
	if not heavy and _sweep_p == 0.0 and _t >= windup and cmd.has(PlayerCommand.ATTACK) and not released & PlayerCommand.ATTACK and not _buffered:
		if _t < HEAVY_THRESHOLD:
			return
		action = &"heavy_charge"
		charge = 0.0
		player.viewmodel.play(&"heavy_charge", HEAVY_FULL / _attack_speed())
		return
	if _t >= windup and _sweep_p < 1.0:
		if _sweep_p == 0.0:
			EventBus.basic_released.emit("heavy|%.4f" % clampf((_damage_mult-HEAVY[3])/0.8,0,1) if heavy else "light|%d" % combo)
			player.viewmodel.set_trail(true)
			AudioService.play(StringName("espada_swing_%d" % (3 if heavy else combo + 1)))
		var p := clampf((_t - windup) / active, 0.001, 1.0)
		_sweep(ARCS[3 if heavy else combo], _sweep_p, p, heavy)
		_sweep_p = p
		if p >= 1.0:
			player.viewmodel.set_trail(false)
	var end: float = windup + active + d[2]
	if _buffered and _t >= windup + active + 0.07:
		_start_swing(0 if heavy else combo + 1)
	elif _t >= end:
		action = &""
		_combo_left = COMBO_MEMORY

## Muestrea el arco de la hoja entre dos instantes; cada enemigo recibe un solo golpe por tajo.
func _sweep(arc: Array, from_p: float, to_p: float, heavy: bool) -> void:
	var space := player.get_world_3d().direct_space_state
	var eye := player.eye_position()
	var reach_max := weapon_def().reach if weapon_kind() == &"espada" and weapon_def().reach > 0.0 else (2.2 if weapon_kind() == &"espada" else 1.4)
	var reaches: Array = [reach_max * 0.32, reach_max * 0.62, reach_max - 0.2]
	var shape := CapsuleShape3D.new()
	shape.radius = 0.28
	shape.height = 1.1
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = MASK_TARGETS
	query.collide_with_areas = true
	_swing_dir = player.aim_basis() * Vector3(-signf(float(arc[1]) - float(arc[0])), signf(float(arc[3]) - float(arc[2])) * 0.5, 0.0).normalized()
	var span := maf_span(arc) * (to_p - from_p)
	var steps := maxi(1, ceili(span / 7.0))
	for i in steps:
		var p := lerpf(from_p, to_p, float(i + 1) / steps)
		var dir := player.aim_basis() * (Basis.from_euler(Vector3(deg_to_rad(lerpf(arc[2], arc[3], p)),
			deg_to_rad(lerpf(arc[0], arc[1], p)), 0.0)) * Vector3.FORWARD)
		for reach: float in reaches:
			query.transform = Transform3D(Basis.IDENTITY, eye + dir * reach + Vector3.DOWN * 0.35)
			for res: Dictionary in space.intersect_shape(query, 8):
				var target := Player.find_combatant(res.collider)
				if target and target != player.combatant and target.is_alive() and not target.uid in _hit_ids:
					_melee_hit(target, eye + dir * reach, heavy)
		if not _chopped:
			var ray := PhysicsRayQueryParameters3D.create(eye, eye + dir * (float(reaches[-1]) - 0.2), 1, [player.get_rid()])
			var wall := space.intersect_ray(ray)
			# El piso no chispea: solo superficies verticales.
			if not wall.is_empty() and absf((wall.normal as Vector3).y) < 0.7:
				var tree := Vegetation.tree_of(wall)
				if tree.is_empty() and _sparked: # rozar una piedra no gasta el tajo: el árbol que sigue en el arco lo recibe
					continue
				_sparked = true
				if not tree.is_empty():
					_chopped = true
					EnemyFx.impact(player, wall.position, wall.normal, &"madera", heavy)
					((wall.collider as Node).get_parent() as Vegetation).chop(tree, player.global_position)
					player.head.add_recoil(1.2)
					continue
				var kind := EnemyFx.wall_kind(wall.collider as Node)
				EnemyFx.impact(player, wall.position, wall.normal, kind, heavy)
				if kind != &"madera":
					_sparks(wall.position, wall.normal)
					player.viewmodel.clash(0.6)
				AudioService.play(&"impacto_piedra", wall.position)
				player.head.add_recoil(1.2)

static func maf_span(arc: Array) -> float:
	return Vector2(float(arc[1]) - float(arc[0]), float(arc[3]) - float(arc[2])).length()

func _melee_hit(target: Combatant, at: Vector3, heavy: bool) -> void:
	var eye := player.eye_position()
	var point := target.aim_point()
	var los := PhysicsRayQueryParameters3D.create(eye, point, 1, [player.get_rid()])
	var wall := player.get_world_3d().direct_space_state.intersect_ray(los)
	if not wall.is_empty() and Player.find_combatant(wall.collider) != target:
		return
	_hit_ids.append(target.uid)
	var element := weapon_element()
	var tags: Array[StringName] = [&"arma", &"melee"]
	if heavy:
		tags.append(&"pesado")
	var h := HitInfo.make(player.combatant, player.combatant.stats.get_stat(&"dano_arma") * _damage_mult,
		element if element != &"" else &"fisico", tags)
	h.position = at
	h.direction = (point - eye).slide(Vector3.UP).normalized()
	h.knockback = 7.0 if heavy else 3.0
	h.stagger = (weapon_def().poise if weapon_def() else 12.0) * (2.2 if heavy else 1.0)
	var r := target.receive(h)
	if r.dodged:
		return
	if r.final > 0.0 and not _mana_paid:
		_mana_paid = true
		if player.combatant.hero_class not in ["Guerrero", "Druida"]:
			player.combatant.restore_mana(Formulas.basic_mana_back(player.combatant.max_mana()))
	var enemy := target.body() as Enemy
	var blocked := r.blocked or (enemy != null and enemy.def.tags.has(&"escudo") and enemy.state != &"aturdido" and enemy.is_frontal(h))
	var contact := point - h.direction * 0.3
	# Acero contra acero: escudo, guardia o el arma que el otro está blandiendo.
	var armed := enemy != null and enemy.state == &"ataque" and EnemyFx.surface_of(target) == &"metal"
	if blocked or armed:
		EnemyFx.impact(player, contact, -player.aim_dir(), &"metal", heavy)
		_sparks(contact, -player.aim_dir())
		AudioService.play(&"escudo_golpe" if blocked else &"impacto_metal", contact)
		player.viewmodel.clash()
	elif r.final > 0.0:
		EnemyFx.impact(player, contact, _swing_dir, EnemyFx.surface_of(target), heavy)
	EventBus.hit_stop.emit(impact_ms(heavy))
	EventBus.screen_shake.emit(0.42 if heavy else 0.22, 0.18)
	AudioService.play(&"espada_impacto", at)

## Pausa de impacto (solo la animación): 40 a 90 ms según el peso del arma.
func impact_ms(heavy: bool) -> int:
	var d := weapon_def()
	var weight: float = ViewmodelPoses.WEIGHT.get(d.category, 1.0) if d else 0.6
	return clampi(roundi(35.0 + 16.0 * weight) + (30 if heavy else 0), 40, 90)

static func _sparks(at: Vector3, normal: Vector3) -> void:
	var root := SpellVfx.effects_root()
	var p := EnemyFx.take_cached(root, &"spark_pool") as CPUParticles3D
	if p:
		p.direction = normal
		p.global_position = at + normal * 0.03
		p.restart()
		return
	p = CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 18
	p.lifetime = 0.35
	p.direction = normal
	p.spread = 45.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 6.0
	p.scale_amount_min = 0.4
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.012, 0.012, 0.04)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(4.0, 2.4, 0.9)
	mesh.material = mat
	p.mesh = mesh
	p.particle_flag_align_y = true
	root.add_child(p)
	p.global_position = at + normal * 0.03
	p.emitting = true
	p.finished.connect(EnemyFx.cache.bind(p, &"spark_pool", 12))

# --- Bastón, varita, arco ---

func _muzzle_origin(side: float) -> Vector3:
	return player.eye_position() + player.aim_basis() * Vector3(side, -0.14, -0.55)

## El rayo mantenido sale de la palma que se ve, salvo pegado a una pared (saldría del otro lado).
func _palm_origin() -> Vector3:
	var eye := player.eye_position()
	var palm := _muzzle_origin(0.0) if _cast_side == "pie" else player.viewmodel.palm(_cast_side) + player.aim_dir() * 0.06
	var q := PhysicsRayQueryParameters3D.create(eye, palm, 1, [player.get_rid()])
	return palm if player.get_world_3d().direct_space_state.intersect_ray(q).is_empty() else eye

## Dirección desde la mano hacia lo que marca la retícula.
func _aim_from(origin: Vector3) -> Vector3:
	var eye := player.eye_position()
	var far := eye + player.aim_dir() * 40.0
	var q := PhysicsRayQueryParameters3D.create(eye, far, 1 | MASK_TARGETS, [player.get_rid()])
	q.collide_with_areas = true
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	var point: Vector3 = far if hit.is_empty() else hit.position
	return (point - origin).normalized() if point.distance_to(eye) > 1.5 else player.aim_dir()

func _fire_basic(power: float) -> void:
	if player.caster == null:
		return
	var element := weapon_element()
	var spec := SpellFactory.build(element if element != &"" else &"arcano", &"proyectil", &"ninguno", player.combatant)
	if not spec.valid or player.caster.cooldown_left(spec.key) > 0.0 or player.caster.recovery > 0.0:
		return
	var wand := weapon_kind() == &"varita"
	spec.damage = DamageSheet.basic_spell(player.combatant.stats, spec.damage, weapon_kind())
	spec.cost = 0.0
	spec.basic = true
	spec.refund = Formulas.basic_mana_back(100.0, weapon_kind())
	spec.cooldown = 0.35 if wand else (Database.get_def(&"rune", &"proyectil") as RuneDefinition).cooldown * (1.0 - clampf(player.combatant.stats.get_stat(&"reduccion_enfriamiento") / 100.0, 0.0, 0.6))
	if power >= 2.4:
		spec.tier += 1
	spec.cooldown /= _attack_speed()
	_attack_cd = spec.cooldown
	action = &"cast"
	_t = 0.0
	_speed = 1.0
	_cast_spec = spec
	_cast_at = 0.06
	_basic_power = power
	player.viewmodel.play(&"wand_flick" if wand else &"staff_cast", clampf(_attack_cd, 0.24, 0.45))

## Lanza lo preparado: ataque básico del arma o hechizo de ranura.
func _do_cast() -> void:
	var spec := _cast_spec
	var power := _basic_power
	_cast_spec = null
	_basic_power = 0.0
	var origin := _palm_origin() if spec.role != "" and not spec.basic else _muzzle_origin(0.2 if power > 0.0 else -0.2)
	var dir := _aim_from(origin)
	if player.caster.cast(spec, origin, dir, maxf(1.0, power)):
		player.head.add_recoil(clampf(spec.damage * maxf(1.0, power) / 30.0, 0.6, 2.5))
		QuestService.notify(&"tutorial_action", &"lanzar")
	elif player.body:
		player.body.cancel_technique()

func _release_arrow() -> void:
	action = &""
	var draw := charge
	charge = 0.0
	if draw < 0.2:
		player.viewmodel.stop()
		return
	_attack_cd = 0.3
	player.viewmodel.play(&"bow_release", 0.35)
	AudioService.play(&"arco_disparo")
	var full := draw >= 0.999
	var tired := not player.combatant.spend_stamina(8.0)
	var holder := SpellVfx.effects_root()
	EventBus.basic_released.emit("arrow|%.4f" % draw)
	var arrow := ArrowProjectile.take(holder)
	arrow.source = player.combatant
	arrow.damage = player.combatant.stats.get_stat(&"dano_arma") * lerpf(0.35, 1.2 if full else 1.0, draw) * (0.7 if tired else 1.0)
	var element := weapon_element()
	arrow.element = element if element != &"" else &"fisico"
	var it := item_in(&"arma_principal")
	if full and (&"perforante" in it.definition().tags or player.combatant.stats.has_flag(&"flecha_perforante")):
		arrow.pierce = 2
	arrow.exclude = [player.get_rid()]
	var origin := player.eye_position() + player.aim_basis() * Vector3(0.05, -0.08, -0.4)
	arrow.velocity = _aim_from(origin) * lerpf(18.0, 55.0, draw)
	arrow.position = origin
	holder.add_child(arrow)
	arrow.reset_physics_interpolation()
	player.head.add_recoil(1.5 * draw)

# --- Hechizos y accesos rápidos ---

func _use_slot(slot: StringName, bit: int) -> void:
	if action in [&"spell_charge", &"windup", &"drink", &"equip", &"cast"]:
		return
	if slot == &"e" and not player.combatant.stats.has_flag(&"ranura_e"):
		return
	if slot.begins_with("rapido") and not player.combatant.stats.has_flag(&"ranuras_rapidas"):
		return
	var id := StringName(GameSession.character.loadout.get(slot, &""))
	if loan != &"":
		id = SpellFactory.make_key(loan, &"proyectil")
	if id == &"":
		return
	if not "." in id:
		_drink(id)
		return
	if player.caster == null:
		return
	var parts := id.split(".")
	if parts.size() != 3 or (loan == &"" and SpellFactory.validate(parts[0], parts[1], parts[2], GameSession.character) != &""):
		EventBus.toast.emit("No tenés las runas de ese hechizo", &"mal")
		return
	var spec := SpellFactory.build(parts[0], parts[1], parts[2], player.combatant)
	if loan != &"":
		spec.cost = 0.0
		spec.cooldown = 0.4
	var reason := player.caster.can_cast(spec)
	if reason == &"sin_mana":
		AudioService.play(&"sin_mana")
		EventBus.toast.emit("Sin " + String(SpellFactory.Kit.RESOURCES.get(player.combatant.hero_class, "Maná")).to_lower(), &"mal")
	if reason != &"":
		return
	cancel()
	_t = 0.0
	_speed = _cast_speed()
	_cast_side = Firma.gesto(spec).get("lado", "l")
	_basic_power = 0.0
	_charge_bit = bit
	# Todo hechizo se puede mantener para cargarlo, salvo el escudo (tiene que salir ya) y el rayo sostenido.
	if spec.dash == Vector2.ZERO and spec.form != &"escudo" and not (spec.form == &"rayo" and spec.modifier == &"persistencia"):
		player.caster.begin_hold(spec)
		action = &"spell_charge"
		player.viewmodel.play(ViewmodelPoses.gesture(spec, true), 0.8 / _speed)
		return
	_cast_spec = spec
	if spec.form == &"rayo" and spec.modifier == &"persistencia":
		_channel_bit = bit
		_channel_clip = ViewmodelPoses.gesture(spec)
	_begin_cast(0.12)

func _begin_cast(at: float) -> void:
	action = &"cast"
	_t = 0.0
	_play_technique(_cast_spec, at)

func _play_technique(spec: SpellSpec, fallback: float) -> void:
	var own := Firma.gesto(spec)
	var timing := Firma.ritmo(spec) if not own.is_empty() else Vector2(fallback, 0.3)
	_cast_at = timing.x
	var duration := (timing.x + timing.y) / _speed
	player.viewmodel.play(ViewmodelPoses.gesture(spec), duration)
	if player.body and not own.is_empty():
		player.body.prepare_technique(spec, duration, has_shield())

## La sobrecarga (daño) la aplica SpellCaster; acá se la hace ver más grande.
func _release_spell() -> void:
	var spec := player.caster.holding
	action = &""
	if spec == null:
		player.viewmodel.stop()
		return
	var mult := player.caster.overcharge_mult()
	spec.radius *= 1.0 + (mult - 1.0) * 0.5
	if mult >= 1.45:
		spec.tier += 1 if mult < 2.0 else 2
		EventBus.screen_shake.emit(0.3 if mult < 2.0 else 0.55, 0.25)
	# Las técnicas de clase toman envión antes de salir: se ve el gesto y recién después el hechizo.
	if spec.role != "" and not spec.basic:
		action = &"windup"
		_t = 0.0
		_play_technique(spec, WINDUP)
		SpellVfx.Art.stamp(spec, player.eye_position() + player.aim_dir() * 0.9 + Vector3.DOWN * 0.15, 0.18)
		return
	action = &"cast"
	_t = 0.0
	_cast_at = 0.0
	player.viewmodel.play(ViewmodelPoses.gesture(spec), 0.3 / _speed)
	_launch_held()

func _launch_held() -> void:
	var mult := player.caster.overcharge_mult()
	var spec := player.caster.holding
	var from := _palm_origin() if spec and spec.role != "" and not spec.basic else _muzzle_origin(-0.2)
	if player.caster.release(from, _aim_from(from)):
		player.head.add_recoil(1.5 * mult)
		QuestService.notify(&"tutorial_action", &"lanzar")
	elif player.body:
		player.body.cancel_technique()

func _update_channel(cmd: PlayerCommand) -> void:
	if _channel_bit == 0 or player.caster == null:
		return
	# Un toque corto suelta la tecla antes de que salga el rayo: se corta recién cuando salió.
	var coming := action == &"cast" and _cast_spec != null
	var ray := player.caster.channel
	var live := is_instance_valid(ray) and not ray.is_queued_for_deletion()
	if coming or (live and cmd.has(_channel_bit)):
		var from := _palm_origin()
		player.caster.set_aim(from, _aim_from(from))
		player.viewmodel.hold_cast(_channel_clip)
	else:
		player.caster.stop_channel()
		player.viewmodel.hold_cast(&"")
		_channel_bit = 0

## Consumible asignado a la tecla i (0..2).
func use_item_slot(i: int) -> void:
	if action in [&"spell_charge", &"windup", &"drink", &"equip", &"cast"]:
		return
	var id: StringName = GameSession.character.consumables[i]
	var d := Database.get_def(&"item", id) as ItemDefinition
	if d == null:
		EventBus.toast.emit("Ese lugar está vacío. Elegí qué va ahí desde el inventario (%s)." % SettingsService.binding_label(&"inventario"), &"info")
	elif InventoryService.count_of(id) <= 0:
		EventBus.toast.emit("No te queda %s." % d.display_name.to_lower(), &"mal")
	else:
		_drink(id)

func _drink(id: StringName) -> void:
	for it: ItemInstance in GameSession.character.inventory:
		if it.base_id == id or it.uid == id:
			if it.definition() == null or it.definition().use_effects.is_empty():
				return
			cancel()
			action = &"drink"
			_t = 0.0
			_speed = 1.0
			_drink_uid = it.uid
			player.viewmodel.play(&"drink", 0.7)
			return

func use_ultimate() -> void:
	if player.caster == null or action != &"":
		return
	if player.caster.cast_ultimate(player.eye_position(), player.aim_dir()):
		player.viewmodel.play(&"ultimate", 0.9)
	elif player.caster.can_ultimate() == &"sin_objetivo":
		EventBus.toast.emit("Acercate a un enemigo para usar Sentencia de sangre.", &"info")

func toggle_light() -> void:
	if is_instance_valid(_orb):
		_orb.queue_free()
		_orb = null
		return
	_orb = LightOrb.new()
	_orb.owner_player = player
	player.add_child(_orb)

# --- Reacciones ---

func _on_damaged(target: Combatant, hit: HitInfo, r: HitResult) -> void:
	var me := player.combatant
	if target != me or r.dodged:
		return
	if r.parried:
		var meet := player.eye_position() + player.aim_dir() * 0.8 + Vector3.DOWN * 0.15
		_sparks(meet, -player.aim_dir())
		AudioService.play(&"impacto_metal", meet)
		QuestService.notify(&"tutorial_action", &"bloquear")
		player.viewmodel.play(&"parry", 0.35)
		AudioService.play(&"parada_perfecta")
		EventBus.hit_stop.emit(90)
		EventBus.screen_shake.emit(0.3, 0.15)
		EventBus.screen_flash.emit(Color(1.0, 0.92, 0.7), 0.25)
		if hit.spell and is_instance_valid(hit.source) and hit.source.is_alive():
			var back := HitInfo.make(me, hit.amount, hit.element, [&"reflejo"])
			back.can_crit = false
			back.blockable = false
			hit.source.receive.call_deferred(back)
		return
	if hit.tags.has(&"dot"):
		return
	if r.blocked:
		QuestService.notify(&"tutorial_action", &"bloquear")
		player.viewmodel.flinch(0.6)
		player.viewmodel.clash(1.4 if hit.knockback >= 5.0 or hit.stagger >= 20.0 else 0.8)
		EnemyFx.impact(player, player.eye_position() + player.aim_dir() * 0.85 + Vector3.DOWN * 0.15, player.aim_dir(), &"metal")
		AudioService.play(&"bloqueo")
		EventBus.screen_shake.emit(0.25, 0.15)
	elif r.final > 0.0:
		player.viewmodel.flinch(1.0)
		EventBus.screen_shake.emit(clampf(r.final / me.max_health() * 3.0, 0.25, 0.8), 0.3)

func _on_equipment(slot: StringName) -> void:
	if not slot.begins_with("arma"):
		return
	cancel()
	action = &"equip"
	_t = 0.0
	_speed = 1.0
	player.viewmodel.swap_weapons()
