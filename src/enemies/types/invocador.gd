class_name Invocador
extends Enemy
## Objetivo prioritario: canaliza esbirros y se cubre mientras los tiene vivos.

const GUARDED_MULT := 0.6

func _ready() -> void:
	super()
	var label := Label3D.new()
	label.text = "✦"
	label.modulate = Color(0.4, 1.0, 0.5)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.012
	label.position.y = float(get_meta(&"height", 2.0)) + 0.25
	add_child(label)

func filter_hit(hit: HitInfo) -> bool:
	if _alive_summons() > 0 and not hit.tags.has(&"dot"):
		hit.amount *= GUARDED_MULT
	return super(hit)
