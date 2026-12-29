extends Node3D
## El paso a la Ciudad. Si la muralla de riscos de la Ciudad ya tiene su desfiladero, se pasa caminando y la
## empalizada con portal sobra; si no, se vuelve por el portal.

const NEIGHBOUR := "res://assets/regions/ciudad/altura.res"
const GORGE := Vector2(-543, 14) ## en metros de la Ciudad


static func open_gorge(height: float) -> bool:
	return height < 19.0


func _ready() -> void:
	var data := load(NEIGHBOUR) as TerrainData
	if data != null and open_gorge(data.height_at(GORGE.x, GORGE.y)):
		var closed := get_node_or_null(^"Barricada_vuelta")
		if closed != null:
			closed.queue_free()
