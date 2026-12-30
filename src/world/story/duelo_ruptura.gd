class_name DueloRuptura
extends Node3D
## La pelea de m9 (07_ids_mundo, regla 7): la otra casa espera en la arena mientras el paso `rival` está activo.
## Habla una vez y pelea; si te vas o cargás la partida, vuelve a estar.

const QUEST := &"m9_ruptura"
const RIVALS := {&"selene": [&"archimaga_selene", &"selene_ruptura"], &"voss": [&"gran_inquisidor", &"voss_ruptura"]}
const NEAR := 15.0
const FAR := 90.0

var foe: Enemy
var _left := 0.0
var _said := false


## A quién le toca hoy ("" = nadie).
static func rival() -> StringName:
	var step := QuestService.current_step(QUEST)
	if step == null or step.id != &"rival":
		return &""
	var who := StringName(GameSession.flag(&"m9_rival", ""))
	return who if RIVALS.has(who) else &""


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = 0.25
	var who := rival()
	_absent(who)
	var p := GameSession.player as Node3D
	if who == &"" or not is_instance_valid(p) or UiManager.is_open():
		return
	var away := p.global_position.distance_to(global_position)
	if is_instance_valid(foe):
		if away > FAR and not foe.is_dead():
			foe.queue_free()
		return
	if away > NEAR:
		return
	if not _said:
		_said = true
		EventBus.dialogue_requested.emit(&"", RIVALS[who][1])
		return # pelea al cerrar el diálogo
	foe = EnemyFactory.spawn(RIVALS[who][0], maxi(30, GameSession.character.level), global_position + Vector3.UP * 0.2, {"arena_radius": 15.0})


## El vecino no puede estar en la plaza y en la arena a la vez.
func _absent(who: StringName) -> void:
	for n: Node in get_tree().get_nodes_in_group(&"npcs"):
		var npc := n as Npc
		if npc and RIVALS.has(npc.npc_id):
			var here := npc.npc_id != who
			if npc.visible != here:
				npc.visible = here
				npc.talk_area.enabled = here
