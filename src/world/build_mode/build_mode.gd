class_name BuildMode
extends Node3D
## Modo construcción en primera persona (tecla `construir`): se camina normal y se apunta.
## Atacar coloca, secundario quita, Q/E cambian pieza, 1 gira, 2 categoría, 3 deshace.

signal changed()

const REACH := 8.0
const CATEGORIES: Array[StringName] = [&"estructura", &"mueble", &"decoracion"]
const BLOCKED := PlayerCommand.ATTACK | PlayerCommand.SKILL_Q | PlayerCommand.SKILL_E | PlayerCommand.ULTIMATE \
	| PlayerCommand.SLOT_1 | PlayerCommand.SLOT_2 | PlayerCommand.SLOT_3 | PlayerCommand.SLOT_4 | CharacterState.BAR_BITS
const ERRORS := {&"fuera": "Fuera de tu parcela", &"ocupado": "No hay lugar", &"sin_apoyo": "Necesita apoyo",
	&"recursos": "No te alcanzan los materiales", &"nivel_oficio": "Te falta nivel de construcción", &"sostiene": "Sostiene otra pieza"}

var active := false
var house: PlayerHouse
var category := 0
var index := 0
var rot := 0
var _ghost: Node3D
var _ghost_material: StandardMaterial3D
var _hud: CanvasLayer
var _pos := Vector3.ZERO
var _error: StringName
var _shown_error: StringName
var _tick := 0

## Why the piece cannot go where it is aimed ("" = it can).
func error_text() -> String:
	return ERRORS.get(_error, "")

func pieces() -> Array:
	return Database.all(&"piece").filter(func(p: BuildPieceDefinition) -> bool: return p.category == CATEGORIES[category])

func piece() -> BuildPieceDefinition:
	var list := pieces()
	return list[posmod(index, list.size())] if not list.is_empty() else null

func _ready() -> void:
	set_physics_process(false)

func _unhandled_input(event: InputEvent) -> void:
	if UiManager.is_open():
		return
	if event.is_action_pressed(&"construir"):
		set_active(not active)
	elif not active:
		return
	elif event.is_action_pressed(&"pausa"):
		set_active(false)
	elif event.is_action_pressed(&"habilidad_q"):
		cycle(-1)
	elif event.is_action_pressed(&"habilidad_e"):
		cycle(1)
	elif event.is_action_pressed(&"rapido_1"):
		rot = (rot + 1) % 4
	elif event.is_action_pressed(&"rapido_2"):
		category = (category + 1) % CATEGORIES.size()
		cycle(-index)
	elif event.is_action_pressed(&"rapido_3"):
		house.undo()
	elif event.is_action_pressed(&"atacar"):
		_report(house.place(piece().id, _pos, rot) if _error == &"" else _error, &"construir_colocar")
	elif event.is_action_pressed(&"secundario"):
		var i := house.piece_at(house.to_local(_aim()))
		if i >= 0:
			_report(house.remove(i), &"construir_quitar")
	else:
		return
	get_viewport().set_input_as_handled()

func cycle(step: int) -> void:
	index += step
	_clear_ghost()
	changed.emit()

func set_active(on: bool) -> void:
	var player := GameSession.player as Player
	if on:
		house = get_tree().get_first_node_in_group(&"casa") as PlayerHouse
		if house == null or player == null or not house.contains(house.to_local(player.global_position)) or GameSession.in_combat:
			Interactable.say("Solo podés construir en tu parcela y fuera de combate.", &"mal")
			return
	active = on
	set_physics_process(on)
	# Se reemplaza a PlayerInput para caminar sin atacar ni lanzar.
	var input := player.get_node_or_null(^"PlayerInput") if player else null
	if input:
		input.set_physics_process(not on)
	_clear_ghost()
	if _hud:
		_hud.queue_free()
		_hud = null
	if on:
		# Not through UiManager: an "open" screen would swallow the build controls.
		_hud = CanvasLayer.new()
		var overlay := (load("res://scenes/ui/construccion.tscn") as PackedScene).instantiate() as Control
		overlay.call(&"setup", {"mode": self})
		_hud.add_child(overlay)
		add_child(_hud)
	changed.emit()

func _report(err: StringName, ok_sound: StringName) -> void:
	if err == &"":
		AudioService.play(ok_sound, _pos + house.global_position)
		EnemyFx.burst(self, house.to_global(_pos), Color(0.8, 0.7, 0.5), 12)
		changed.emit()
	else:
		AudioService.play(&"ui_error")
		Interactable.say(ERRORS.get(err, "No se puede"), &"mal")

func _aim() -> Vector3:
	var player := GameSession.player as Player
	var eye := player.eye_position()
	var q := PhysicsRayQueryParameters3D.create(eye, eye + player.aim_dir() * REACH, 1 | (1 << 9), [player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		var at := eye + player.aim_dir() * 4.0
		return Vector3(at.x, house.global_position.y, at.z)
	return hit.position + hit.normal * 0.02

func _physics_process(delta: float) -> void:
	var player := GameSession.player as Player
	if player == null or not is_instance_valid(house) or GameSession.in_combat:
		set_active(false)
		return
	var input := player.get_node_or_null(^"PlayerInput") as PlayerInput
	if input:
		_tick += 1
		var cmd := input.build_command(delta)
		cmd.tick = _tick
		cmd.buttons &= ~BLOCKED
		player.apply_command(cmd, delta)
	var def := piece()
	if def == null:
		return
	if _ghost == null:
		_ghost = PlayerHouse.visual(def)
		_ghost_material = Props.material(Color(0, 1, 0, 0.4))
		for m: Node in _ghost.find_children("*", "MeshInstance3D", true, false):
			(m as MeshInstance3D).material_override = _ghost_material
		add_child(_ghost)
	_pos = PlayerHouse.snap(def, house.to_local(_aim()), rot)
	_error = house.can_place(def.id, _pos, rot)
	_ghost.global_position = house.to_global(_pos)
	_ghost.rotation.y = rot * PI * 0.5
	_ghost_material.albedo_color = Color(0.2, 1.0, 0.3, 0.4) if _error == &"" else Color(1.0, 0.2, 0.2, 0.4)
	if _error != _shown_error:
		_shown_error = _error
		changed.emit()

static func cost_text(def: BuildPieceDefinition) -> String:
	var parts := PackedStringArray()
	var cost := CraftingService.effective_cost(def.cost, &"construccion")
	for id: StringName in cost:
		parts.append("%d %s" % [cost[id], LootDrop.resource_name(id).to_lower()])
	return ", ".join(parts)

func _clear_ghost() -> void:
	if _ghost:
		_ghost.queue_free()
		_ghost = null
