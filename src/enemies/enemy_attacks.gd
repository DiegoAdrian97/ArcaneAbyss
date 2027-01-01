class_name EnemyAttacks
extends RefCounted
## Ataques dirigidos por datos (EnemyDefinition.attacks). Claves:
## id anim kind(melee|distancia|area|invocacion) shape(arc|lunge|charge|projectile|beam|area|nova|summon|teleport|shield|heal|custom+fn|pantano+fx|turbal+fx|vidriera+fx|calcinada+fx|alud+fx|lente+trazo|contrafuerte+fx|blason+fx|resaca+fx|mitad+fx|via+fx|reclamo+fx|helada+fx|mudanza+fx|siembra+fx|estatuas+fx|quema+fx|pronostico+fx)
## damage_mult windup active recover cooldown range min_range radius arc element statuses stagger knockback
## blockable dodgeable count spread speed splash linger pull weight min_diff pressed(solo si lo presionan).

const TURBAL := preload("res://src/enemies/turbal_attacks.gd")
const VIDRIERA := preload("res://src/enemies/vidriera_attacks.gd")
const ASTILLERO := preload("res://src/enemies/astillero/maniobras.gd")
const SALINAS := preload("res://src/enemies/salinas/mareas.gd")
const TEATRO := preload("res://src/enemies/teatro/focos.gd")
const HUERTA := preload("res://src/enemies/huerta/circuito.gd")
const BATAN := preload("res://src/enemies/batan/recuerdos.gd")
const POZO := preload("res://src/enemies/pozo/minutero.gd")
const LENTES := preload("res://src/enemies/lentes/destellos.gd")
const ADUANA := preload("res://src/enemies/aduana/peaje.gd")
const CORONA := preload("res://src/enemies/corona/erupcion.gd")
const COLMENAR := preload("res://src/enemies/colmenar/enjambre.gd")
const IMPRENTA := preload("res://src/enemies/imprenta/plancha.gd")
const FARO := preload("res://src/enemies/faro/canto.gd")
const VIOLINES := preload("res://src/enemies/violines/tension.gd")
const NUBES := preload("res://src/enemies/nubes/colada.gd")
const CENIT := preload("res://src/enemies/cenit/optica.gd")
const JUNCO := preload("res://src/enemies/junco/coccion.gd")
const POSTAL := preload("res://src/enemies/eco/ataques_postales.gd")
const CALCINADA := preload("res://src/enemies/calcinada_attacks.gd")
const ALUD := preload("res://src/enemies/alud_attacks.gd")
const CONTRAFUERTE := preload("res://src/enemies/contrafuerte_attacks.gd")
const BLASON := preload("res://src/enemies/blason/particiones.gd")
const RESACA := preload("res://src/enemies/ultima_pieza/resaca.gd")
const MITAD := preload("res://src/enemies/reparto/mitad.gd")
const VIA := preload("res://src/enemies/rieles/via.gd")
const RECLAMO := preload("res://src/enemies/senuelos/reclamo.gd")
const HELADA := preload("res://src/enemies/hielo/helada.gd")
const MUDANZA := preload("res://src/enemies/andariega/mudanza.gd")
const SIEMBRA := preload("res://src/enemies/vivero/siembra.gd")
const ESTATUAS := preload("res://src/enemies/kermes/estatuas.gd")
const QUEMA := preload("res://src/enemies/fuego_viejo/quema.gd")
const PRONOSTICO := preload("res://src/enemies/manana/pronostico.gd")
const MIN_STRONG_WINDUP := 0.6
const SUPPORT_SHAPES: Array[StringName] = [&"teleport", &"shield", &"heal"]

static func shape(a: Dictionary) -> StringName:
	return StringName(a.get("shape", "arc"))

## Fuerte = pega duro o cubre espacio: exige aviso de al menos 0,6 s.
static func is_strong(a: Dictionary) -> bool:
	return float(a.get("damage_mult", 1.0)) >= 1.0 or shape(a) in [&"lunge", &"charge", &"area", &"nova", &"beam"]

static func windup(a: Dictionary) -> float:
	var w := float(a.get("windup", 0.7))
	return maxf(w, MIN_STRONG_WINDUP) if is_strong(a) else w

static func pool(a: Dictionary) -> StringName:
	return &"melee" if StringName(a.get("kind", "melee")) == &"melee" else &"distancia"

static func warning_sound(a: Dictionary) -> String:
	if shape(a) in [&"area", &"nova", &"summon"]:
		return "aviso_area"
	if shape(a) in [&"projectile", &"beam"]:
		return "aviso_proyectil"
	return "aviso_fuerte"

## Jugador y aliados vivos.
static func hostiles(tree: SceneTree) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for group: StringName in [&"player", &"allies"]:
		for n: Node in tree.get_nodes_in_group(group):
			var c := n.get_node_or_null(^"Combatant") as Combatant
			if c and c.is_alive():
				out.append(c)
	return out

static func make_hit(e: Enemy, a: Dictionary, c: Combatant, mult: float = 1.0) -> HitInfo:
	var h := HitInfo.make(e.combatant, e.attack_damage(a) * mult, StringName(a.get("element", "fisico")), [&"melee"])
	h.statuses.assign(e.attack_statuses(a))
	h.position = c.aim_point()
	h.direction = (c.world_position() - e.global_position).normalized()
	h.knockback = float(a.get("knockback", 2.0))
	h.stagger = float(a.get("stagger", 0.0))
	h.blockable = a.get("blockable", true)
	h.dodgeable = a.get("dodgeable", true)
	return h

static func strike(e: Enemy, a: Dictionary, c: Combatant, mult: float = 1.0) -> HitResult:
	if SpellArea.between(e.global_position, c.world_position(), shape(a) == &"beam"):
		var no := HitResult.new()
		no.blocked = true
		return no
	var r := c.receive(make_hit(e, a, c, mult))
	e.on_dealt(r, c, a)
	return r

## Golpe en arco delante del enemigo.
static func arc(e: Enemy, a: Dictionary) -> void:
	var reach := float(a.get("range", 2.0))
	var half := deg_to_rad(float(a.get("arc", 100.0))) * 0.5
	for c: Combatant in hostiles(e.get_tree()):
		var d := c.world_position() - e.global_position
		var flat := Vector3(d.x, 0.0, d.z)
		if flat.length() <= reach + 0.4 and absf(d.y) < 2.5 and (flat.length() < 0.5 or e.facing().angle_to(flat.normalized()) <= half):
			strike(e, a, c)

## Ejecuta el instante de impacto. lunge/charge siguen en Enemy mientras dura "active".
static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var elem := StringName(a.get("element", "fisico"))
	var origin := e.cast_point()
	match shape(a):
		&"arc":
			arc(e, a)
		&"pantano":
			PantanoAttacks.release(e, a, locked)
		&"turbal":
			TURBAL.release(e, a, locked)
		&"vidriera":
			VIDRIERA.release(e, a, locked)
		&"aparejo":
			ASTILLERO.release(e, a, locked)
		&"marea":
			SALINAS.release(e, a, locked)
		&"foco":
			TEATRO.release(e, a, locked)
		&"circuito":
			HUERTA.release(e, a, locked)
		&"recuerdo":
			BATAN.release(e, a, locked)
		&"minutero":
			POZO.release(e, a, locked)
		&"lente":
			LENTES.release(e, a, locked)
		&"peaje":
			ADUANA.release(e, a, locked)
		&"erupcion":
			CORONA.release(e, a, locked)
		&"enjambre":
			COLMENAR.release(e, a, locked)
		&"tipografia":
			IMPRENTA.release(e, a, locked)
		&"sonar":
			FARO.release(e, a, locked)
		&"cordaje":
			VIOLINES.release(e, a, locked)
		&"colada":
			NUBES.release(e, a, locked)
		&"cenit":
			CENIT.release(e, a, locked)
		&"coccion":
			JUNCO.release(e, a, locked)
		&"postal":
			POSTAL.release(e, a, locked)
		&"calcinada":
			CALCINADA.release(e, a, locked)
		&"alud":
			ALUD.release(e, a, locked)
		&"contrafuerte":
			CONTRAFUERTE.release(e, a, locked)
		&"blason":
			BLASON.release(e, a, locked)
		&"resaca":
			RESACA.release(e, a, locked)
		&"mitad":
			MITAD.release(e, a, locked)
		&"via":
			VIA.release(e, a, locked)
		&"reclamo":
			RECLAMO.release(e, a, locked)
		&"helada":
			HELADA.release(e, a, locked)
		&"mudanza":
			MUDANZA.release(e, a, locked)
		&"siembra":
			SIEMBRA.release(e, a, locked)
		&"estatuas":
			ESTATUAS.release(e, a, locked)
		&"quema":
			QUEMA.release(e, a, locked)
		&"pronostico":
			PRONOSTICO.release(e, a, locked)
		&"projectile":
			var n := int(a.get("count", 1))
			var aim := locked + Vector3.UP * 1.0
			for i in n:
				var off := deg_to_rad(float(a.get("spread", 9.0))) * (i - (n - 1) * 0.5)
				EnemyProjectile.fire(e, e.combatant, origin, (aim - origin).rotated(Vector3.UP, off),
					float(a.get("speed", 14.0)), e.attack_damage(a), elem,
					{"statuses": e.attack_statuses(a), "splash": float(a.get("splash", 0.0)), "homing": float(a.get("homing", 0.0)), "arrow": a.get("flecha", false)})
		&"beam":
			beam(e, a, origin, locked + Vector3.UP)
		&"area", &"nova":
			var at := e.global_position if shape(a) == &"nova" else locked
			Hazard.spawn(e, e.combatant, at, {"radius": float(a.get("radius", 3.0)), "damage": e.attack_damage(a),
				"element": elem, "statuses": e.attack_statuses(a), "delay": 0.0, "linger": float(a.get("linger", 0.0)),
				"pull": float(a.get("pull", 0.0)), "knockback": float(a.get("knockback", 3.0))})
		&"summon":
			e.summon(a)
		&"teleport":
			e.blink(float(a.get("range", 10.0)))
		&"shield":
			e.combatant.add_shield(e.combatant.max_health() * float(a.get("amount", 0.25)))
			EnemyFx.burst(e, e.combatant.aim_point(), EnemyFx.color(elem), 20, 2.0)
		&"custom":
			e.call(StringName(a.fn), a)
		&"heal":
			e.combatant.heal(e.combatant.max_health() * float(a.get("amount", 0.15)))
			EnemyFx.burst(e, e.combatant.aim_point(), Color(0.4, 1.0, 0.4), 20, 2.0)

## Rayo instantáneo por el tramo origen → punto fijado.
static func beam(e: Enemy, a: Dictionary, from: Vector3, to: Vector3) -> void:
	var end := from + (to - from).normalized() * float(a.get("range", 18.0))
	var width := float(a.get("radius", 0.7))
	beam_visual(e, from, end, StringName(a.get("element", "arcano")), width * 0.35)
	for c: Combatant in hostiles(e.get_tree()):
		if Geometry3D.get_closest_point_to_segment(c.aim_point(), from, end).distance_to(c.aim_point()) <= width:
			strike(e, a, c)

static func beam_visual(ctx: Node, from: Vector3, to: Vector3, elem: StringName, r: float) -> void:
	var len_ := from.distance_to(to)
	if len_ < 0.1:
		return
	Coop.show("rayo", [from, to, String(elem), r])
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = len_
	cm.material = EnemyFx.glow_material(EnemyFx.color(elem), 5.0, 0.75)
	mi.mesh = cm
	var y := (to - from) / len_
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	mi.transform = Transform3D(Basis(x, y, x.cross(y)), (from + to) * 0.5)
	EnemyFx.root_of(ctx).add_child(mi)
	ctx.get_tree().create_timer(0.25, false, true).timeout.connect(mi.queue_free)
