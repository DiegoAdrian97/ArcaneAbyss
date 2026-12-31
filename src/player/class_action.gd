extends Node
const KIT := preload("res://src/magic/class_kit.gd")
const FORMS := ["Oso","Lobo","Ciervo espiritual","Árbol ancestral","Águila"]
const LESSONS := {
	"Guerrero":["Escuela del acero","Golpeá para generar Furia. Rompé la postura con tres impactos directos o un tambaleo. Ejecutá a menos de 3 m durante los siguientes 3 s.",[0,1,2,0]],
	"Asesino":["Contrato de sangre","Marcá un punto vital a 18 m. Golpeá al marcado para infligir un 25 % extra. Si lo matás en 8 s, recuperás energía y podés volver a marcar.",[0,1,2,4]],
	"Ninja":["Sendero del humo","Anticipá el golpe por menos de 0,65 s. Dejá un doble, retrocedé y aprovechá el sigilo para emboscar.",[0,1,3,1,0]],
	"Arcano":["Prisma inestable","Alterná elementos. Activá Sobrecarga durante 6 s para infligir 45 % más con hechizos a cambio de recibir 30 % más daño.",[0,1,2,3]],
	"Mentalista":["Voluntad dividida","Dominá 6 s a un rival común. Apuntá a otro y repetí la acción para ordenar ataques del dominado. Acercalo al blanco si usa cuerpo a cuerpo.",[0,1,0,2,0]],
	"Druida":["Círculo ancestral","Generá maná al combatir. Elegí una forma antes de cambiar. Oso provoca y resiste, Lobo encadena golpes, Ciervo cura, Árbol protege y Águila permite volar al aire libre.",[0,1,2,3]]
}
var p: Player
var c: Combatant
var label: Label
var ready_at := 0.0
var active_until := 0.0
var chosen := 0
var form := ""
var avatar: Node3D
var pulse := 0.0
var refresh := 0.0
var puppet: Enemy
var order_at := 0.0
var order := 0
var chain := 0 ## player.gd lo reinicia al morir
var marked: Combatant
var was_third := false
var finish_at := 0.0

func _ready() -> void:
	p = get_parent() as Player
	c = p.combatant
	EventBus.actor_damaged.connect(_impact)
	EventBus.spell_cast.connect(_cast)
	var layer := CanvasLayer.new()
	add_child(layer)
	label = UiKit.wrap_label("",UiKit.SMALL,UiKit.BRASS,380)
	label.position = Vector2(26,140)
	label.custom_minimum_size.x = 380
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_color_override("font_outline_color",Color.BLACK)
	label.add_theme_constant_override("outline_size",5)
	layer.add_child(label)

func _target(reach: float, skip: Enemy = null) -> Enemy:
	var best: Enemy
	var score := -INF
	var eye := p.eye_position()
	for unit in MagicUtil.hostiles(c.faction,p.global_position,reach):
		var enemy := unit.body() as Enemy
		if not enemy or enemy == skip or enemy.is_dead():
			continue
		var offset := unit.aim_point()-eye
		var focus := offset
		focus.y -= clampf(offset.y-p.aim_dir().y*offset.length(),-0.55,0.55)
		var facing := p.aim_dir().dot(focus.normalized())
		if offset.length() > reach+0.4 or facing < (0.65 if offset.length()<3 else 0.976):
			continue
		var priority := facing-offset.length()*0.007
		if priority > score and EnemyFx.clear_line(p.get_world_3d(),eye,unit.aim_point()):
			best = enemy
			score = priority
	return best

func _notice(msg: String) -> void:
	EventBus.toast.emit(msg,&"bien")

const FINISH_COOLDOWN := 7.0
## Remate de cada clase: [nombre, gesto de las manos, elemento del estallido].
const FINISHERS := {
	"Guerrero": ["Partecráneos", &"slash_3", &"fisico"], "Asesino": ["Tajo de gracia", &"dual_cut", &"sangre"],
	"Ninja": ["Mil filos", &"slash_2", &"oscuridad"], "Arcano": ["Implosión arcana", &"staff_cast", &"arcano"],
	"Mentalista": ["Aplastamiento mental", &"staff_cast", &"gravedad"], "Druida": ["Abrazo del bosque", &"heavy_release", &"zarza"]}

## Vulnerable: con la postura rota, casi sin vida, o aturdido y golpeado. A un jefe solo se lo remata quebrado.
static func vulnerable(foe: Combatant) -> bool:
	if foe == null or foe.dead:
		return false
	var broken: bool = foe.clock < foe.procs.get(&"abierto", 0.0)
	if foe.boss:
		return broken
	var ratio := foe.health / maxf(1.0, foe.max_health())
	return broken or ratio <= 0.22 or (ratio <= 0.5 and foe.has_status(&"aturdido"))

static func finish_damage(me: Combatant, foe: Combatant) -> float:
	if foe.boss:
		return minf(foe.max_health() * 0.035, me.max_health() * 0.45)
	if foe.health <= foe.max_health() * 0.22:
		return foe.health * 4.0
	return minf(foe.max_health() * 0.28, me.max_health() * 0.65)

func execute(victim: Enemy) -> void:
	var foe := victim.combatant
	var role := c.hero_class
	var how: Array = FINISHERS.get(role, FINISHERS["Guerrero"])
	var amount := finish_damage(c, foe)
	foe.procs.erase(&"abierto")
	finish_at = c.clock + FINISH_COOLDOWN
	p.body.finisher()
	p.viewmodel.play(how[1], 0.6)
	_finish_fx(role, foe.aim_point(), victim.global_position)
	_notice("Remate · " + String(how[0]))
	var strike := func() -> void:
		if not is_instance_valid(foe) or foe.dead or not is_instance_valid(c):
			return
		var hit := HitInfo.make(c, amount, &"fisico", [&"melee", &"remate"])
		hit.direction = p.aim_dir()
		hit.position = foe.aim_point()
		hit.knockback = 1.0 if role == "Mentalista" else 5.0
		hit.can_crit = false
		hit.blockable = false
		hit.dodgeable = false
		foe.receive(hit)
		MagicUtil.shake(0.3, 0.2)
	match role:
		"Asesino":
			c.restore_mana(c.max_mana() * 0.2)
		"Ninja":
			c.procs[&"velo_ninja"] = c.clock + 1.5
		"Arcano":
			c.restore_mana(c.max_mana() * 0.15)
		"Druida":
			c.heal(c.max_health() * 0.1)
	if role == "Mentalista": # primero lo levanta, después lo estruja
		MindEffect.apply(victim, MindEffect.LEVITATE, c)
		get_tree().create_timer(0.45, false).timeout.connect(strike)
	else:
		strike.call()

## Cada remate se ve distinto: onda y chispas, tajos en cruz, filos en abanico, implosión, rocas o raíces.
func _finish_fx(role: String, at: Vector3, feet: Vector3) -> void:
	var how: Array = FINISHERS.get(role, FINISHERS["Guerrero"])
	var n := VfxNode.new(1.2)
	n.name = "Remate"
	n.mine = true
	SpellVfx.effects_root().add_child(n)
	n.global_position = at
	VfxLib.track(n)
	MagicUtil.sfx("impacto_metal" if role in ["Guerrero", "Asesino", "Ninja"] else "lanzar_arcano", at)
	match role:
		"Asesino", "Ninja":
			var count := 2 if role == "Asesino" else 9
			var eye := p.eye_position()
			if Vector2(eye.x - at.x, eye.z - at.z).length_squared() > 0.01:
				n.look_at(eye)
			var blades: Array[MeshInstance3D] = []
			for i in count:
				var blade := VfxLib.part(n, &"ico", VfxLib.mat("orb", {&"mode": 3}), how[2], Vector3(0.9, 0.025, 0.02))
				blade.rotation.z = (PI * 0.5 if role == "Asesino" else TAU / count) * i + PI * 0.25
				blades.append(blade)
			n.tracks.append(func(age: float, _d: float) -> void:
				for i in blades.size():
					blades[i].scale.x = 0.9 * clampf((age - 0.03 * i) * 8.0, 0.05, 1.0))
			VfxParticles.add(n, &"streaks", how[2], 1.2, 0.2, 1.2, true)
			if role == "Ninja":
				VfxParticles.add(n, &"puff", &"oscuridad", 0.8, 0.4, 0.7, true)
		"Arcano":
			VfxParticles.add(n, &"inward", &"arcano", 1.2, 1.2, 1.2)
			var ring := VfxElements.sigil(n, &"arcano", 1.1, Vector3(0, 0.1, 0))
			VfxElements.spin(n, ring, Vector3.UP, 6.0)
			SpellVfx.gear_burst(&"arcano", at, 2.0)
		"Mentalista":
			VfxParticles.add(n, &"orbit_rocks", &"gravedad", 1.2, 1.0, 1.2)
			var warp := VfxLib.part(n, &"sphere", VfxLib.mat("distort", {&"mode": 2}), &"gravedad", Vector3.ONE * 1.4)
			n.tracks.append(func(age: float, _d: float) -> void:
				warp.scale = Vector3.ONE * maxf(0.05, 1.4 - 2.6 * age))
		"Druida":
			var roots: Array[MeshInstance3D] = []
			for i in 7:
				var a := TAU * i / 7.0
				var root := VfxLib.part(n, &"shard", VfxLib.mat("orb", {&"mode": 3}), &"zarza", Vector3(0.09, 0.1, 0.09))
				root.global_position = feet + Vector3(cos(a), 0.0, sin(a)) * 0.6
				root.rotation = Vector3(-sin(a) * 0.45, 0.0, cos(a) * 0.45)
				roots.append(root)
			n.tracks.append(func(age: float, _d: float) -> void:
				for root in roots:
					root.scale.y = 0.1 + 1.5 * clampf(age * 5.0, 0.0, 1.0))
			VfxParticles.add(n, &"hojas", &"zarza", 1.3, 0.5, 1.2, true)
		_:
			SpellVfx.gear_burst(&"fisico", feet + Vector3.UP * 0.2, 2.5)
			VfxParticles.add(n, &"sparks", &"fuego", 1.2, 0.1, 1.4, true)

func cycle() -> void:
	if c.hero_class == "Druida" and form == "":
		chosen = (chosen+1)%FORMS.size()
		_notice("Forma elegida · "+FORMS[chosen])

func use() -> void:
	if p.dead or p.riding.seated() or c.speed_mult() <= 0 or c.benchmark_protected or p.caster.recovery > 0:
		return
	if form != "":
		end_form()
		return
	if is_instance_valid(puppet) and puppet.controlled() and c.clock < active_until:
		command()
		return
	var prey := _target(3.2)
	if prey and vulnerable(prey.combatant) and c.clock >= finish_at:
		execute(prey)
		return
	if c.clock < ready_at:
		_notice("Faltan %d s" % ceili(ready_at-c.clock))
		return
	match c.hero_class:
		"Guerrero":
			_notice("Rompé la postura y acercate")
		"Asesino":
			var victim := _target(18)
			if not victim:
				_notice("Apuntá al enemigo que querés marcar")
				return
			marked = victim.combatant
			marked.procs[&"vital"] = marked.clock+8
			ready_at = c.clock+12
			EnemyFx.burst(p,marked.aim_point(),Color.CRIMSON,12,1.3)
			_notice("Punto vital · "+victim.display_name)
		"Ninja":
			active_until = c.clock+0.65
			c.procs[&"cambio"] = active_until
			ready_at = c.clock+10
			p.viewmodel.play(&"parry",0.4)
		"Arcano":
			active_until = c.clock+6
			c.procs[&"exceso"] = active_until
			ready_at = c.clock+22
			EnemyFx.burst(p,c.aim_point(),Color.MEDIUM_PURPLE,20,2.0)
		"Mentalista":
			var victim := _target(18)
			if not victim or victim.combatant.boss or victim.def.attacks.is_empty() or victim.combatant.clock < victim._mind_ready:
				_notice("Necesitás un enemigo común vulnerable al control")
				return
			puppet = victim
			p.caster._mental_target = puppet.combatant
			puppet.mind_control(false,puppet.global_position)
			puppet._mind_until = puppet.combatant.clock+6
			puppet._mind_ready = puppet._mind_until+5
			order = 0
			active_until = c.clock+6
			ready_at = c.clock+23
			_notice("Dominio · apuntá a otro enemigo y repetí la acción")
		"Druida":
			if chosen == 4 and (not is_instance_valid(World.current) or not World.current.continent or p.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p.eye_position(),p.eye_position()+Vector3.UP*5,1,[p.get_rid()])).size()>0):
				_notice("Necesitás cielo abierto")
				return
			if not c.spend_mana(c.max_mana()*0.15):
				_notice("Necesitás 15 % de maná")
				return
			form = FORMS[chosen]
			active_until = c.clock+(18.0 if chosen == 4 else 12.0)
			ready_at = active_until+5
			was_third = p.head.third_person
			p.head.third_person = true
			avatar = preload("res://src/player/wild_shape.gd").new()
			p.add_child(avatar)
			avatar.call("build",chosen)
			pulse = 0
			_notice(form)

func command() -> void:
	if c.clock < order_at:
		return
	var victim := _target(22,puppet)
	if not victim:
		return
	var a: Dictionary = puppet.def.attacks[order%puppet.def.attacks.size()]
	var gap := puppet.global_position.distance_to(victim.global_position)
	puppet._phantom = victim.global_position
	var reach := float(a.get("range",3.0))
	if gap > reach+0.75 or not EnemyFx.clear_line(p.get_world_3d(),puppet.combatant.aim_point(),victim.combatant.aim_point()):
		_notice("Acercando al dominado")
		return
	order_at = c.clock+1.15
	order += 1
	puppet.play(StringName(a.get("anim","attack_a")))
	var h := EnemyAttacks.make_hit(puppet,a,victim.combatant)
	h.source = c
	h.tags.append(&"dominio")
	EnemyFx.beam_charge(p,puppet.combatant.aim_point(),victim.combatant.aim_point())
	var shape := EnemyAttacks.shape(a)
	if shape in [&"area",&"nova",&"arc",&"cone"]:
		var center := puppet.global_position if shape == &"nova" else victim.global_position
		var radius := clampf(float(a.get("radius",2.0)),1.0,6.0)
		EnemyFx.burst(p,center+Vector3.UP,Color.MEDIUM_PURPLE,18,radius)
		for other in MagicUtil.hostiles(c.faction,center,radius):
			if other != puppet.combatant and other != victim.combatant and EnemyFx.clear_line(p.get_world_3d(),center+Vector3.UP,other.aim_point()):
				var splash := EnemyAttacks.make_hit(puppet,a,other,0.7)
				splash.source = c
				other.receive(splash)
	victim.combatant.receive(h)
	_notice("Dominio · "+str(a.get("id",EnemyAttacks.shape(a))))

func _impact(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	if target == c and result.dodged and c.procs.has(&"doble_listo"):
		c.procs.erase(&"doble_listo")
		var decoy := SummonAlly.decoy(c,p.global_position,3.5)
		if decoy.look:
			decoy.look.hide()
		var double := PlayerBody.new()
		decoy.add_child(double)
		double.rotation.y = p.look_yaw
		double.set_look(GameSession.character.look)
		double.dress(GameSession.character.equipment)
		double.stand()
		for foe in MagicUtil.hostiles(c.faction,p.global_position,8).slice(0,5):
			if foe.body() is Enemy and not foe.boss:
				(foe.body() as Enemy).engage(decoy.combatant)
		c.procs[&"velo_ninja"] = c.clock+2.0
		if p.can_dash():
			p.start_dash(Vector2(0,-2.5))
		active_until = 0
		_notice("Sustitución perfecta")
	if hit.source != c or result.final <= 0 or not MagicUtil.hostile(c.faction,target.faction):
		return
	if is_instance_valid(marked) and target == marked and result.killed and target.clock < target.procs.get(&"vital",0.0):
		c.restore_mana(c.max_mana()*0.35)
		ready_at = c.clock
		marked = null
		_notice("Cadena letal · energía recuperada")
	if hit.tags.has(&"dot") or hit.tags.has(&"reflejo") or result.killed:
		return
	if c.hero_class == "Guerrero" and not hit.tags.has(&"remate") and target.body() is Enemy:
		var foe := target.body() as Enemy
		var count: float = target.procs.get(&"postura",0.0) if target.clock < target.procs.get(&"memoria_postura",0) else 0.0
		target.procs[&"postura"] = count+1
		target.procs[&"memoria_postura"] = target.clock+4
		if count >= 2 or foe.state == &"aturdido":
			target.procs[&"postura"] = 0.0
			if not target.boss and foe._stagger_guard <= 0:
				foe._stagger()
			if target.clock >= target.procs.get(&"abierto",0.0):
				_notice("Postura rota · "+SettingsService.binding_label(&"accion_clase"))
			target.procs[&"abierto"] = target.clock+3
	elif form == "Lobo" and (hit.tags.has(&"arma") or (hit.spell and hit.spell.basic)) and c.clock >= c.procs.get(&"colmillo",0):
		c.procs[&"colmillo"] = c.clock+0.55
		target.receive(HitInfo.make(c,result.final*0.38,&"fisico",[&"reflejo"]))

func end_form() -> void:
	if form == "":
		return
	if form == "Águila" and not p.dead:
		c.procs[&"pluma"] = c.clock+8
	form = ""
	c.procs.erase(&"oso")
	p.head.third_person = was_third
	ready_at = c.clock+5
	if is_instance_valid(avatar):
		avatar.queue_free()

var requested := false

func _physics_process(delta: float) -> void:
	if requested:
		requested = false
		if not UiManager.is_open():
			use()
	if form != "":
		if p.dead or p.riding.seated() or c.clock >= active_until or (form == "Águila" and pulse <= 0 and (not is_instance_valid(World.current) or not World.current.continent or p.riding._under_roof())):
			end_form()
		else:
			pulse -= delta
			if pulse <= 0:
				pulse = 1.0
				_aura()
	refresh -= delta
	if refresh <= 0:
		refresh = 0.2
		_hint()

func _aura() -> void:
	if form == "Oso":
		c.procs[&"oso"] = active_until
		for foe in MagicUtil.hostiles(c.faction,p.global_position,7):
			if foe.body() is Enemy and EnemyFx.clear_line(p.get_world_3d(),c.aim_point(),foe.aim_point()):
				(foe.body() as Enemy).engage(c)
	elif form in ["Ciervo espiritual","Árbol ancestral"]:
		for ally in MagicUtil.allies(c.faction,p.global_position,9)+[c]:
			if ally.clock < ally.procs.get(&"pulso_bosque",0):
				continue
			ally.procs[&"pulso_bosque"] = ally.clock+0.85
			if form == "Ciervo espiritual":
				ally.heal(ally.max_health()*0.025)
			else:
				ally.add_shield(maxf(0,ally.max_health()*0.12-ally.shield))
				ally.heal(ally.max_health()*0.012)


func _cast(s: SpellSpec, source: Combatant) -> void:
	if source != c or s.basic or s.role != c.hero_class or not LESSONS.has(s.role) or c.benchmark_protected:
		return
	if GameSession.flag(&"pausa_escuela",false) or not SettingsService.get_value(&"gameplay",&"tutorials"):
		return
	var seq: Array = LESSONS[s.role][2]
	var i := int(GameSession.flag(&"escuela_091",0))
	var idx := KIT.index(s.role,s.key)
	if i < seq.size() and idx == seq[i] and KIT.allowed(GameSession.character,s.key):
		GameSession.set_flag(&"escuela_091",i+1)

## Solo lo que está pasando: forma, ventana activa, marca o recarga. En reposo no hay nada en pantalla.
func _hint() -> void:
	label.hide()
	if p.dead or p.riding.seated() or UiManager.is_open() or c.benchmark_protected or not LESSONS.has(c.hero_class):
		return
	var lines := PackedStringArray()
	var prey := _target(3.2)
	if prey and c.clock >= finish_at and vulnerable(prey.combatant):
		lines.append("Rematar")
	if form != "":
		lines.append("%s · %d s" % [form, ceili(maxf(0.0, active_until-c.clock))])
	elif c.clock < active_until:
		lines.append("Activa · %d s" % ceili(active_until-c.clock))
	elif c.clock < ready_at:
		lines.append("Recarga %d s" % ceili(ready_at-c.clock))
	if is_instance_valid(marked) and not marked.dead and marked.clock < marked.procs.get(&"vital",0.0):
		lines.append("Punto vital · %d s" % ceili(marked.procs[&"vital"]-marked.clock))
	if lines.is_empty():
		return
	label.text = SettingsService.binding_label(&"accion_clase")+" · "+"\n".join(lines)
	label.show()
