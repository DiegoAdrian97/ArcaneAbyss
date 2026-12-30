extends Node
## Segundo jugador local. La cámara, la campaña y el botín son del anfitrión.
const PAIRS := [
	["Guerrero","Arcano","Filo de brasas"],
	["Ninja","Mentalista","Espejismo"],
	["Druida","Guerrero","Corteza viva"],
	["Asesino","Arcano","Veneno inflamable"],
	["Mentalista","Arcano","Horizonte de sucesos"],
	["Druida","Ninja","Manto de hojas"]]
var p: Player
var partner: SummonAlly
var pair := -1
var device := -1
var cd := 0.0
var active := 0.0
var window := 0.0
var attack_cd := 0.0
var pulse_cd := 0.0
var coats: Array[Node3D] = []
var doubles: Array[SummonAlly] = []
var cloak_until := -1.0
var former_cloak := 0.0
var flames: GPUParticles3D
var lens: SpellArea
var label: Label

func _ready() -> void:
	p = get_parent() as Player
	EventBus.spell_cast.connect(_cast)
	EventBus.actor_damaged.connect(_hit)
	set_physics_process(false)

func _input(event: InputEvent) -> void:
	if get_tree().paused or UiManager.is_open() or p.dead:
		return
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_START and pair < 0:
			device = event.device
			_cycle()
		elif pair >= 0 and device == event.device:
			match event.button_index:
				JOY_BUTTON_BACK: leave()
				JOY_BUTTON_RIGHT_SHOULDER: _cycle()
				JOY_BUTTON_X: activate()
				_: return
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F8:
				if SettingsService.skill_for(event) != &"":
					return
				if event.shift_pressed:
					leave()
				else:
					_cycle()
			KEY_KP_2:
				if pair >= 0:
					activate()
			_: return
		get_viewport().set_input_as_handled()

func _cycle() -> void:
	if cd > 0 or GameSession.in_combat or p.riding.active():
		EventBus.toast.emit("Cambiá el dúo fuera de combate, a pie y sin enfriamiento.",&"mal")
		return
	for i in PAIRS.size():
		var candidate := (pair+1+i)%PAIRS.size()
		if p.combatant.hero_class in PAIRS[candidate].slice(0,2):
			pair = candidate
			break
	if pair < 0:
		return
	if not is_instance_valid(partner):
		partner = SummonAlly._make(p.combatant,p.global_position,p.combatant.max_health()*0.65,Color("69e9c5"))
		partner.set_physics_process(false)
		partner.set_meta(&"magic_movable",false)
		partner.left = INF
		partner.is_decoy = true
		var hud := CanvasLayer.new()
		partner.add_child(hud)
		label = Label.new()
		hud.add_child(label)
		label.position = Vector2(24,102)
		label.add_theme_color_override("font_color",Color("97f4ce"))
		label.add_theme_constant_override("outline_size",5)
	partner.combatant.hero_class = PAIRS[pair][int(PAIRS[pair][0] == p.combatant.hero_class)]
	set_physics_process(true)
	EventBus.toast.emit("J2 · Mover con stick izquierdo, A atacar, X combinar tras una habilidad de J1. RB cambia clase.",&"bien")

func _cool_blade() -> void:
	if is_instance_valid(flames):
		flames.queue_free()
	flames = null

func leave() -> void:
	_cool_blade()
	for double in doubles:
		if is_instance_valid(double):
			double.queue_free()
	doubles.clear()
	if cloak_until > 0 and is_instance_valid(p) and is_instance_valid(p.combatant):
		var c := p.combatant
		if c.procs.get(&"velo_ninja",-1.0) == cloak_until:
			if former_cloak > c.clock:
				c.procs[&"velo_ninja"] = former_cloak
			else:
				c.procs.erase(&"velo_ninja")
	cloak_until = -1.0
	for coat in coats:
		if is_instance_valid(coat):
			coat.queue_free()
	coats.clear()
	if is_instance_valid(partner) and not partner.is_queued_for_deletion():
		partner.queue_free()
	if is_instance_valid(lens) and not lens.is_queued_for_deletion():
		lens.finish()
	partner = null
	lens = null
	active = 0
	window = 0
	pair = -1
	device = -1
	set_physics_process(cd>0)

func _exit_tree() -> void:
	leave()

func _cast(s: SpellSpec,c: Combatant) -> void:
	if pair >= 0 and c == p.combatant and not s.basic:
		window = 4.0

func _physics_process(delta: float) -> void:
	cd = maxf(0,cd-delta)
	if pair < 0:
		set_physics_process(cd>0)
		return
	if p.dead or not is_instance_valid(partner) or partner.combatant.dead or p.riding.active() or (device >= 0 and device not in Input.get_connected_joypads()):
		leave()
		return
	window = maxf(0,window-delta)
	active = maxf(0,active-delta)
	if active <= 0 and not coats.is_empty():
		for coat in coats:
			if is_instance_valid(coat):
				coat.queue_free()
		coats.clear()
	if active <= 0 and is_instance_valid(flames):
		_cool_blade()
	pulse_cd -= delta
	attack_cd -= delta
	var state := "%.1f s"%cd if cd>0 else ("¡Combiná! %.1f"%window if window>0 else "Esperando habilidad")
	label.text = "J2 · %s · %d PV  |  %s · %s"%[partner.combatant.hero_class,ceili(partner.combatant.health),PAIRS[pair][2],state]
	if UiManager.is_open():
		return
	var axis := Vector2(float(Input.is_key_pressed(KEY_KP_6))-float(Input.is_key_pressed(KEY_KP_4)),float(Input.is_key_pressed(KEY_KP_5))-float(Input.is_key_pressed(KEY_KP_8)))
	if device >= 0:
		axis = Vector2(Input.get_joy_axis(device,JOY_AXIS_LEFT_X),Input.get_joy_axis(device,JOY_AXIS_LEFT_Y))
	if axis.length()<0.2:
		axis = Vector2.ZERO
	var dir := Vector3(axis.x,0,axis.y).rotated(Vector3.UP,p.look_yaw).limit_length()
	var gap := p.global_position-partner.global_position
	if gap.length()>22:
		partner.global_position = p.global_position
		gap = Vector3.ZERO
	if gap.length()>11:
		dir = gap.normalized()
	partner.velocity = dir*6.5
	partner.velocity.y = clampf(gap.y*5,-5,5)
	partner.move_and_slide()
	if attack_cd <= 0 and (Input.is_key_pressed(KEY_KP_1) or (device>=0 and Input.is_joy_button_pressed(device,JOY_BUTTON_A))):
		var foe := _nearest()
		if foe:
			attack_cd = 0.85
			SpellVfx.chain_arc(null,partner.combatant.aim_point(),foe.aim_point())
			foe.receive(HitInfo.make(partner.combatant,MagicUtil.power(p.combatant)*0.55,&"arcano",[&"invocacion"]))
	if pair == 4 and is_instance_valid(lens) and not lens.is_queued_for_deletion():
		for shot: SpellProjectile in get_tree().get_nodes_in_group(&"spell_projectiles"):
			if shot.caster != p.combatant or shot.global_position.distance_to(lens.global_position)>5:
				continue
			if not EnemyFx.clear_line(p.get_world_3d(),shot.global_position,lens.global_position):
				continue
			lens.mult = minf(1.2,lens.mult+0.2)
			SpellVfx.chain_arc(null,shot.global_position,lens.global_position)
			shot._finish()

func _nearest() -> Combatant:
	var best: Combatant
	var distance := 14.0
	for foe in MagicUtil.hostiles(p.combatant.faction,partner.global_position,14):
		var d := foe.world_position().distance_to(partner.global_position)
		if d < distance and EnemyFx.clear_line(p.get_world_3d(),partner.combatant.aim_point(),foe.aim_point()):
			best = foe
			distance = d
	return best

func activate() -> void:
	if pair < 0 or cd>0 or window<=0 or not is_instance_valid(partner):
		return
	var c := p.combatant
	var center := partner.global_position
	var foe := _nearest()
	if foe and pair in [1,4]:
		center = foe.world_position()
	window = 0
	cd = 18.0
	active = 6.0
	pulse_cd = 0
	var spec := SpellSpec.new()
	spec.element = [&"fuego",&"oscuridad",&"zarza",&"veneno",&"gravedad",&"zarza"][pair]
	spec.damage = MagicUtil.power(c)
	spec.tier = 2
	SpellVfx.gear_burst(spec.element,center,1.7)
	match pair:
		0:
			var grip := partner.look
			if c.hero_class == "Guerrero" and not p.viewmodel.arms.is_empty():
				grip = p.viewmodel.arms[0].hand
			flames = VfxParticles.add(grip,&"flames",&"fuego",0.45,0.08,0.55,false,Vector3.UP*0.28)
		1:
			doubles.clear()
			for side in [-1,1]:
				var copy := SummonAlly.decoy(c,partner.global_position,4)
				doubles.append(copy)
				var body := PlayerBody.new()
				copy.add_child(body)
				body.set_look(GameSession.character.look)
				body.dress(GameSession.character.equipment)
				copy.look.hide()
				copy.velocity = Vector3.RIGHT*side*2
				copy.move_and_collide(Vector3.RIGHT*side)
				for victim in MagicUtil.hostiles(c.faction,center,5):
					if victim.body() is Enemy:
						(victim.body() as Enemy).mind_control(false,copy.global_position)
		2:
			for unit: Node3D in [p,partner]:
				var aura := SpellVfx.aura(Color("6db93e"),0.8)
				unit.add_child(aura)
				coats.append(aura)
		4:
			lens = SpellArea.singularity(c,spec,center,5.0,7.0,5.0,0.15)
		5:
			former_cloak = float(c.procs.get(&"velo_ninja",0.0))
			cloak_until = maxf(c.clock+6.0,former_cloak)
			for ally: Combatant in [c,partner.combatant]:
				ally.procs[&"velo_ninja"] = maxf(ally.clock+6.0,ally.procs.get(&"velo_ninja",0.0))
				SpellVfx.gear_burst(&"zarza",ally.world_position(),1.4)
	EventBus.toast.emit(PAIRS[pair][2],&"bien")

func _hit(victim: Combatant,h: HitInfo,result: HitResult) -> void:
	if pair < 0 or active<=0 or result.final<=0 or not is_instance_valid(partner) or h.tags.has(&"reflejo") or not is_instance_valid(h.source):
		return
	var c := p.combatant
	if pair == 2 and victim in [c,partner.combatant] and h.source.faction != c.faction:
		h.source.receive(HitInfo.make(c,result.final*0.35,&"fisico",[&"reflejo"]))
		return
	if h.tags.has(&"dot"):
		return
	if pair not in [0,3] or h.source not in [c,partner.combatant] or victim.faction == c.faction or pulse_cd>0:
		return
	pulse_cd = 1.0
	var center := victim.world_position()
	SpellVfx.gear_burst(&"fuego",center,2.7)
	for foe in MagicUtil.hostiles(c.faction,center,3.5):
		if not EnemyFx.clear_line(p.get_world_3d(),center+Vector3.UP,foe.aim_point()):
			continue
		var strike := HitInfo.make(c,MagicUtil.power(c)*0.36,&"fuego",[&"reflejo"])
		if pair == 3:
			strike.statuses.append({"id":&"envenenado","seconds":4.0,"potency":MagicUtil.power(c)*0.14})
		else:
			strike.statuses.append({"id":&"quemado","seconds":2.0,"potency":MagicUtil.power(c)*0.12})
		foe.receive(strike)
