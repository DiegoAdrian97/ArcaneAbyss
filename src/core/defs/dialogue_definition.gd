class_name DialogueDefinition
extends Def
## Árbol de diálogo.

## ID del nodo inicial (vacío = el primero).
@export var start: StringName
## [{id, speaker, text, options:[{text, next, conditions:[], effects:[]}]}].
@export var nodes: Array[Dictionary] = []

func node(node_id: StringName = &"") -> Dictionary:
	if node_id == &"":
		node_id = start
	for n: Dictionary in nodes:
		if node_id == &"" or StringName(n.get("id", "")) == node_id:
			return n
	return {}

func def_kind() -> StringName:
	return &"dialogue"
