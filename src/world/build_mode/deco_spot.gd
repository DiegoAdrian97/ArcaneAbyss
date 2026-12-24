class_name DecoSpot
extends Interactable
## Lugar de decoración de la casa: cada uso pasa a la próxima decoración que puedas pagar.

var _model: Node3D

func _setup() -> void:
	prompt = "Decorar"
	use_sound = &"construir_colocar"
	use_size = Vector3(0.9, 1.0, 0.9)
	add_child(Props.box(Vector3(0.7, 0.05, 0.7), Color(0.3, 0.25, 0.2), Vector3(0, 0.025, 0)))
	_show()

func current_piece() -> StringName:
	return StringName((GameSession.character.house.get(&"storage", {}) as Dictionary).get(uid, ""))

func _show() -> void:
	if _model:
		_model.queue_free()
		_model = null
	var def := PlayerHouse.definition(current_piece())
	if def:
		_model = PlayerHouse.visual(def)
		_model.scale = Vector3.ONE * 0.8
		add_child(_model)

## Recorre decoraciones; la anterior se devuelve entera. "" = vacío.
func _use(_player: Node) -> bool:
	var ids: Array = [&""]
	for p: BuildPieceDefinition in Database.all(&"piece"):
		if p.category == &"decoracion" and Vector3(p.size).x <= 1.0:
			ids.append(p.id)
	var before := PlayerHouse.definition(current_piece())
	if before:
		for id: StringName in before.cost:
			GameSession.add_resource(id, before.cost[id], true)
	var next: StringName = &""
	for i in range(ids.find(current_piece()) + 1, ids.size()):
		var def := PlayerHouse.definition(ids[i])
		if GameSession.spend_resources(def.cost):
			next = def.id
			break
	var storage: Dictionary = GameSession.character.house.get_or_add(&"storage", {})
	storage[uid] = String(next)
	_show()
	vfx(Color(0.8, 0.7, 0.5), 8, 0.6)
	return true
