class_name HitInfo
extends RefCounted
## Un golpe antes de resolverse.
var event_id: int = 0
var source: Combatant
var target: Combatant
var amount: float = 0.0
## "fisico" o elemento.
var element: StringName = &"fisico"
## "arma" y "melee" activan bonos de arma y espinas; "dot"/"reflejo" no encadenan efectos.
var tags: Array[StringName] = []
var can_crit: bool = true
var position: Vector3
## Dirección de viaje del golpe (atacante -> objetivo).
var direction: Vector3
var knockback: float = 0.0
var stagger: float = 0.0
## [{id, seconds, potency}].
var statuses: Array[Dictionary] = []
var blockable: bool = true
var dodgeable: bool = true
var spell: SpellSpec
## En daño en el tiempo: clave del hechizo que puso el estado.
var origin_spell: StringName

static func make(src: Combatant, amt: float, elem: StringName = &"fisico", hit_tags: Array[StringName] = []) -> HitInfo:
	var h := HitInfo.new()
	h.source = src
	h.amount = amt
	h.element = elem
	h.tags = hit_tags
	return h
