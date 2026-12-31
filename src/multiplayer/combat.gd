extends Node3D
## Los pedidos solo aportan técnica y puntería. Daño, alcance y blancos se resuelven aquí.
var net
var native
var view
var pending := []
var shots := []
var budgets := {}
var region := ""
var clock := 0.0

func bind(channel: Node, shared: Node) -> void:
	net = channel
	view = shared
	net.action_requested.connect(_queue)
	net.combat_fx.connect(_fx)
	net.changed.connect(_prune)
	EventBus.spell_cast.connect(_spell)
	EventBus.basic_released.connect(local)
	EventBus.actor_damaged.connect(_damage)

func _prune() -> void:
	for id: int in budgets.keys():
		if not net.members.has(id):
			budgets.erase(id)
	if not net.peer or (net.local_id != 1 and not net.viewing):
		_reset()

func _reset() -> void:
	pending.clear()
	shots.clear()
	for child in get_children():
		child.queue_free()

func _queue(id: int,key: String,dir: Vector3) -> void:
	if pending.size() < 24 and net.in_encounter(id,region):
		pending.append([id,key,dir])

func _spell(spec: SpellSpec,caster: Combatant) -> void:
	if net.local_id and caster == GameSession.player_combatant():
		if native and not spec.basic:
			if net.viewing and view.expires:
				net.request_action("%s|%.4f" % [spec.key,float(spec.get_meta("coop_charge",1.0))],spec.get_meta("coop_direction",(GameSession.player as Player).aim_dir()))
			elif net.local_id == 1:
				local(String(spec.key)) # el hechizo ya salió: falta que los demás vean el gesto
			return
		local("magic" if spec.basic else String(spec.key))

func local(key: String) -> void:
	if not net.local_id or region.is_empty():
		return
	var p := GameSession.player as Player
	if not p or p.combatant.dead:
		return
	if net.local_id == 1 and not net.viewers.is_empty():
		_queue_native(key,p.aim_dir(),p.eye_position())
	elif net.viewing and view.expires:
		net.request_action(key,p.aim_dir())

func _queue_native(key: String,dir: Vector3,origin: Vector3) -> void:
	pending.append([1,key,dir,origin])

func _damage(target: Combatant, hit: HitInfo, result: HitResult) -> void:
	if net.local_id == 1 and not net.viewers.is_empty() and hit.source and (hit.source == GameSession.player_combatant() or hit.source.get("peer_id")) and target.body() is Enemy and result.final > 0:
		var pos := target.aim_point()
		net.effect(int(hit.source.get("peer_id")) if hit.source.get("peer_id") else 1,region,"impact",pos,pos,Color.GOLD,0.22,result.final)

func _physics_process(delta: float) -> void:
	if not net.local_id:
		return
	if region != view.region or SceneRouter.busy:
		_reset()
		region = "" if SceneRouter.busy else view.region
	if region.is_empty() or net.local_id != 1:
		return
	clock += delta
	for entry: Array in pending:
		_launch(entry)
	pending.clear()
	for i in range(shots.size()-1,-1,-1):
		if _step(shots[i],delta):
			shots.remove_at(i)

func _spec(id: int,key: String) -> SpellSpec:
	var data: Dictionary = net.members[id]
	var c := CharacterState.new()
	c.hero_class = data.hero
	c.level = mini(data.level,GameSession.character.level)
	if key in ["light","heavy","arrow","magic"]:
		var s := SpellSpec.new()
		s.basic = true
		s.physical = key != "magic"
		s.form = &"melee" if key in ["light","heavy"] else &"proyectil"
		s.element = &"fisico" if s.physical else &"arcano"
		s.range = 3.0 if s.form == &"melee" else 32.0
		s.cooldown = 0.9 if key == "heavy" else 0.35
		s.speed = 40.0 if key == "arrow" else 23.0
		s.color = Color.WHEAT if s.physical else Color.CYAN
		s.damage = (6.0 + 1.2*c.level) * (1.7 if key == "heavy" else 1.0)
		return s
	if not SpellFactory.Kit.RESOURCES.has(c.hero_class) or not SpellFactory.Kit.allowed(c,StringName(key)):
		return null
	var parts := key.split(".")
	var skill := SpellFactory.build(parts[0],parts[1],parts[2],null,c)
	return skill if skill.valid else null

func _pay(id: int,key: String,s: SpellSpec) -> bool:
	var cap: float = Formulas.BASE_MANA + Formulas.MANA_PER_LEVEL * (mini(net.members[id].level,GameSession.character.level)-1)
	if not budgets.has(id):
		budgets[id] = {"left":float(cap),"time":clock,"ready":{},"global":0.0}
	var b: Dictionary = budgets[id]
	if clock < b.global or clock < b.ready.get(key,0.0):
		return false
	b.left = minf(cap,b.left + (clock-b.time)*cap*0.06)
	b.time = clock
	if s.cost > b.left:
		return false
	b.left -= s.cost
	b.ready[key] = clock + maxf(0.3,s.cooldown)
	b.global = clock + (0.3 if s.basic else maxf(0.2,SpellFactory.shared_cooldown(s)))
	return true

func _wall(a: Vector3,b: Vector3) -> Vector3:
	if a.is_equal_approx(b):
		return b
	var query := PhysicsRayQueryParameters3D.create(a,b,1)
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	return wall.get("position",b)

func _launch(entry: Array) -> void:
	var id: int = entry[0]
	var raw: String = entry[1]
	var key := raw.get_slice("|",0)
	var dir: Vector3 = entry[2]
	var is_host := id == 1
	if not net.members.has(id) or (not is_host and not net.in_encounter(id,region)):
		return
	if self.native and key not in ["light","heavy","arrow","magic"]:
		if is_host or self.native.launch(id,raw,dir):
			var at: Vector3 = entry[3] if is_host else net.poses[id][2]
			net.effect(id,region,"skill:"+key,at,at,Color.WHITE,0.2) # solo el gesto
		return
	var s: SpellSpec = _spec(id,key)
	if self.native and not is_host:
		s = self.native.basic(id,raw)
	if not s or (not is_host and not _pay(id,key,s)):
		return
	var a: Vector3 = entry[3] if is_host else net.poses[id][2] + Vector3.UP*1.5
	var end := _wall(a,a+dir*clampf(s.range,1,40))
	if s.form == &"area" and s.technique not in ["quake","ring","roar"]:
		for node in get_tree().get_nodes_in_group(&"enemies"):
			var e := node as Enemy
			if not e or e.combatant.dead or not e.is_visible_in_tree() or a.is_equal_approx(end):
				continue
			var aim := e.combatant.aim_point()
			var near := Geometry3D.get_closest_point_to_segment(aim,a,end)
			if near.distance_to(aim) < 1.0 and _wall(near,aim).distance_to(aim) < 0.1:
				end = near
	var kind := String(s.form)
	if s.technique in ["quake","ring","roar"] or kind == "escudo":
		end = a
	var duration := clampf(a.distance_to(end)/maxf(8,s.speed),0.05,5.0) if kind == "proyectil" else 0.2
	net.effect(id,region,"basic:"+raw if key in ["light","heavy","arrow","magic"] else kind,a,end,s.color,duration)
	# El jugador anfitrión ya produjo su golpe mediante el controlador normal.
	if is_host or kind == "escudo" or s.damage <= 0:
		return
	shots.append({"id":id,"s":s,"a":a,"b":end,"time":duration,"elapsed":0.0})

func _step(shot: Dictionary,delta: float) -> bool:
	if not net.in_encounter(shot.id,region):
		return true
	var s: SpellSpec = shot.s
	var a: Vector3 = shot.a
	var b: Vector3 = shot.b
	var projectile := s.form == &"proyectil"
	var area := s.form == &"area"
	var last := a.lerp(b,shot.elapsed/shot.time) if projectile else a
	shot.elapsed = minf(shot.time,shot.elapsed+delta)
	var next := a.lerp(b,shot.elapsed/shot.time) if projectile else b
	var targets := []
	var dueling: bool = native != null and Coop.duel.fighting(shot.id)
	# Un enemigo ajeno al duelo no debe consumir el disparo del invitado.
	for n in ([] if dueling else get_tree().get_nodes_in_group(&"enemies")):
		var e := n as Enemy
		if not e or e.combatant.dead or not e.is_visible_in_tree():
			continue
		var point := e.combatant.aim_point()
		var near := next if area or last.is_equal_approx(next) else Geometry3D.get_closest_point_to_segment(point,last,next)
		var radius := clampf(s.radius,1,10) if area else (1.35 if s.form == &"melee" else 0.85)
		if near.distance_to(point) > radius or _wall(near,point).distance_to(point) > 0.1:
			continue
		targets.append([point.distance_squared_to(last),e.combatant,point])
	if dueling:
		var caster: SpellCaster = native.get_caster(shot.id)
		if caster:
			for other: int in Coop.duel.pair:
				if other==shot.id:
					continue
				var t: Combatant = Coop.duel.unit(other)
				if not t or not Coop.duel.allowed(caster.combatant,t):
					continue
				var at := t.aim_point()
				var closest := next if area or last.is_equal_approx(next) else Geometry3D.get_closest_point_to_segment(at,last,next)
				if closest.distance_to(at)<=(clampf(s.radius,1,10) if area else 1.2) and _wall(closest,at).distance_to(at)<0.1:
					targets.append([at.distance_squared_to(last),t,at])
	targets.sort_custom(func(x,y): return x[0] < y[0])
	for i in mini(targets.size(),12 if area else 1):
		var t: Combatant = targets[i][1]
		if not is_instance_valid(t) or t.dead:
			continue
		var hit: HitInfo
		if native:
			hit = native.weapon_hit(shot.id,s,last,targets[i][2])
			if not hit:
				return true
		else:
			hit = s.make_hit(null)
		hit.tags.append(&"cooperativo")
		hit.set_meta("peer_id",shot.id)
		var result := t.receive(hit)
		if not native:
			net.effect(shot.id,region,"impact",targets[i][2],targets[i][2],s.color,0.22,result.final)
	return not projectile or not targets.is_empty() or shot.elapsed >= shot.time

## Lo que se ve de los otros: el gesto del cuerpo y lo que sale de su arma.
func _fx(who: int,zone: String,kind: String,a: Vector3,b: Vector3,tint: Color,seconds: float,amount: float) -> void:
	if zone != region or not is_inside_tree() or get_child_count() >= 64:
		return
	var body := Coop.actors.get(who) as PlayerBody
	if kind == "impact":
		for trail in get_children():
			if trail.get_meta("shooter",0) == who and trail.global_position.distance_to(a) < 3.0:
				trail.queue_free()
				break
		SpellVfx.spark(a)
		if amount > 0:
			var label := Label3D.new()
			label.text = str(roundi(amount))
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			add_child(label)
			label.global_position = b + Vector3.UP
			label.create_tween().tween_callback(label.queue_free).set_delay(seconds*2.0)
	elif kind.begins_with("skill:") and body and net.members.has(who):
		var parts := kind.substr(6).split(".")
		if parts.size() != 3:
			return
		var c := CharacterState.new()
		c.hero_class = net.members[who].hero
		c.level = net.members[who].level
		var spec := SpellFactory.build(parts[0],parts[1],parts[2],null,c)
		if spec.valid:
			body.technique(spec)
	elif kind.begins_with("basic:"):
		var raw := kind.substr(6)
		var attack := raw.get_slice("|",0)
		var combo := int(raw.get_slice("|",1).to_float()) if attack == "light" else 0
		if body:
			body.swing(attack,combo)
		_weapon_visual(who,attack,combo,a,b,tint,seconds)

func _element_of(who: int) -> StringName:
	for row: Array in net.members.get(who,{}).get("gear",[]):
		if row[0] == "arma_principal":
			var d := Database.get_def(&"item",StringName(row[1])) as ItemDefinition
			if d and d.element in SpellFactory.ELEMENTS:
				return d.element
	return &"fisico"

func _weapon_visual(who: int,attack: String,combo: int,a: Vector3,b: Vector3,tint: Color,seconds: float) -> void:
	if a.distance_squared_to(b) < 0.01:
		return
	var element := _element_of(who)
	var up := Vector3.RIGHT if absf((b-a).normalized().y) > 0.99 else Vector3.UP
	var node: Node3D
	if attack in ["light","heavy"]:
		node = Node3D.new()
		var arc := VfxRibbon.new(element,{&"core":0.2,&"flow":0.6})
		var points := PackedVector3Array()
		var side := -1.0 if combo % 2 else 1.0
		for i in 9:
			var turn := lerpf(-1.1,1.1,i/8.0) * side
			points.append(Vector3(sin(turn),-turn*0.25 - 0.3,-cos(turn))*1.4)
		node.add_child(arc)
		arc.add(points,0.14 if attack == "heavy" else 0.08,0.8,true)
		seconds = 0.16
		AudioService.play(StringName("espada_swing_%d" % (3 if attack == "heavy" else clampi(combo,0,2)+1)),a)
	elif attack == "arrow":
		node = Node3D.new()
		var mesh := ViewmodelMeshes.arrow()
		mesh.rotation.x = -PI/2.0
		node.add_child(mesh)
		AudioService.play(&"arco_disparo",a)
	else:
		var s := SpellSpec.new()
		s.basic = true
		s.form = &"proyectil"
		s.element = element if element != &"fisico" else &"arcano"
		s.color = tint
		node = SpellVfx.projectile(s)
		MagicUtil.sfx("lanzar_%s" % s.element,a)
	add_child(node)
	node.global_position = a
	node.look_at(b,up)
	var tween := node.create_tween()
	if attack in ["light","heavy"]:
		tween.tween_interval(seconds)
	else:
		node.set_meta("shooter",who)
		tween.tween_property(node,"global_position",b,seconds)
	tween.tween_callback(node.queue_free)
