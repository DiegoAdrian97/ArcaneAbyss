class_name SetPower
extends RefCounted
## Lo que hace un conjunto (uno por archivo, `<id>.gd`). Vive mientras haya al menos dos piezas puestas;
## si cambia la cuenta se apaga (`off`) y nace otro.

var fx: SetEffects
var me: Combatant
var n := 0 ## piezas puestas
var _nodes: Array[Node3D] = []
var _buffs: Dictionary[StringName, bool] = {}

# ---------------- Ganchos ----------------

func raw_hit(_target: Combatant, _hit: HitInfo, _r: HitResult) -> void: pass ## cada golpe directo propio
func hit(_target: Combatant, _hit: HitInfo, _r: HitResult) -> void: pass ## igual, pero a lo sumo uno cada GAP por enemigo
func kill(_target: Combatant, _hit: HitInfo) -> void: pass
func hurt(_hit: HitInfo, _r: HitResult) -> void: pass
func cast(_spec: SpellSpec) -> void: pass
func dodge() -> void: pass ## arranca una esquiva
func evaded() -> void: pass ## la esquiva se comió un golpe
func froze(_target: Combatant) -> void: pass
func shield_broke(_amount: float) -> void: pass
func step(_delta: float) -> void: pass
## Cambian números que resuelve el combate.
func boost(_target: Combatant, _hit: HitInfo) -> float: return 1.0
func taken(_hit: HitInfo, amount: float) -> float: return amount
func last_stand() -> bool: return false
func overheal(_amount: float) -> void: pass
func prepare(_spec: SpellSpec) -> void: pass ## justo antes de que salga: es la copia de este lanzamiento
func can_pay_blood() -> bool: return false
func bleed(_cost: float) -> bool: return false ## paga con vida el maná que falta
func pay_blood(spec: SpellSpec, _cost: float) -> SpellSpec: return spec

func off() -> void:
	for node: Node3D in _nodes:
		SpellVfx.release(node)
	_nodes.clear()
	var had := false
	for id: StringName in _buffs:
		had = GameSession.buffs.erase(id) or had
	_buffs.clear()
	if had:
		GameSession.rebuild_stats()

# ---------------- Ayudas ----------------

func power() -> float:
	return fx.power()

func pos() -> Vector3:
	return me.world_position()

## Solo enemigos: ni neutrales ni aliados.
func foes(radius: float, at := Vector3.INF) -> Array[Combatant]:
	return MagicUtil.hostiles(me.faction, pos() if at == Vector3.INF else at, radius)

func strike(target: Combatant, amount: float, element: StringName, statuses: Array = []) -> void:
	if is_instance_valid(target) and not target.dead and target.faction == Combatant.Faction.ENEMY:
		fx.strike(target, amount * (1.0 + me.stats.get_stat(StringName("dano_%s_pct" % element)) / 100.0), element, statuses)

## Repite una parte de un golpe ya resuelto: no vuelve a sumar bonos.
func echo(target: Combatant, amount: float, element: StringName) -> void:
	if is_instance_valid(target) and not target.dead and target.faction == Combatant.Faction.ENEMY:
		fx.strike(target, amount, element, [], [&"reflejo", &"eco"])

func blast(element: StringName, at: Vector3, radius: float, amount: float, statuses: Array = []) -> void:
	fx.later(element, at, radius * (1.0 + me.stats.get_stat(&"radio_area_pct") / 100.0), amount, statuses)

## Estado de daño en el tiempo: `total` repartido en `seconds`.
func over_time(id: StringName, total: float, seconds: float) -> Dictionary:
	return {"id": id, "seconds": seconds, "potency": total / seconds}

func afflict(target: Combatant, id: StringName, total: float, seconds: float) -> void:
	target.apply_status(id, seconds, total / seconds, me)

## Enfría hasta `top` sin pasarse: frena pero no llega a congelar.
func chill(target: Combatant, top: float) -> void:
	var now: float = target.statuses[&"helado"].potency if target.has_status(&"helado") else 0.0
	if now < top and not target.has_status(&"congelado"):
		target.apply_status(&"helado", 2.0, top - now, me)

func cool(key: StringName, seconds: float) -> bool:
	return fx.cool(key, seconds)

## Bono con cartel; se apaga solo al sacarse las piezas.
func buff(id: StringName, stats: Dictionary, seconds: float, label: String, stacks := 0) -> void:
	_buffs[id] = true
	GameSession.add_buff(id, stats, seconds, label, stacks)

func unbuff(id: StringName) -> void:
	if GameSession.buffs.erase(id):
		GameSession.rebuild_stats()

func animas() -> Array:
	return SummonAlly.of(me).filter(func(a: SummonAlly) -> bool: return not a.is_decoy)

# ---------------- Lo que se ve ----------------

## Bicho, esquirla o nube que sigue al jugador: un destello y pocas partículas, sin luz.
func mote(element: StringName, size := 0.14) -> Node3D:
	var m := VfxNode.new()
	VfxElements.flare(m, element, size, 2.2)
	VfxParticles.add(m, &"motes", element, 0.5, size, 0.3)
	return keep(m, pos() + Vector3.UP)

func keep(node: Node3D, at: Vector3) -> Node3D:
	SpellVfx.effects_root().add_child(node)
	node.global_position = at
	_nodes.append(node)
	return node

func drop(node: Node3D) -> void:
	_nodes.erase(node)
	SpellVfx.release(node)

func orbit(nodes: Array, radius: float, height: float, speed: float) -> void:
	for i in nodes.size():
		var a: float = me.clock * speed + TAU * i / nodes.size()
		if is_instance_valid(nodes[i]):
			(nodes[i] as Node3D).global_position = pos() + Vector3(cos(a) * radius, height + sin(a * 2.0) * 0.15, sin(a) * radius)

func arc(element: StringName, from: Vector3, to: Vector3) -> void:
	SpellVfx.chain_arc(fx.look(element), from, to)

## Algo que sale disparado hasta `to` y se apaga (ave, carámbano).
func fly(element: StringName, from: Vector3, to: Vector3, size: float, seconds := 0.45) -> void:
	var m := mote(element, size)
	m.global_position = from
	var t := m.create_tween()
	t.tween_property(m, ^"global_position", to, seconds)
	t.tween_callback(drop.bind(m))

func chance(p: float) -> bool:
	return CombatResolver.rng.randf() < p

## Un ánima al servicio (respeta el tope).
func raise_anima(at: Vector3) -> SummonAlly:
	return SummonAlly.summon(me, at)

## Al irse todo el árbol no hay dónde dibujar la despedida: se borra y listo.
func dismiss(a: Variant) -> void:
	if not is_instance_valid(a):
		return
	if fx.leaving:
		(a as SummonAlly).queue_free()
	else:
		(a as SummonAlly).expire()
