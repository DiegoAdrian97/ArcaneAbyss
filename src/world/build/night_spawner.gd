class_name NightSpawner
extends EnemySpawner
## Night-only group: appears at dusk, leaves at dawn (unless it is fighting).


func _ready() -> void:
	super()
	EventBus.hour_changed.connect(func(h: float) -> void:
		if not Lantern.is_night(h):
			for e: Variant in alive:
				if is_instance_valid(e) and (e as Enemy).state == &"patrulla":
					(e as Enemy).queue_free())


func wanted() -> bool:
	return Lantern.is_night(GameSession.world.hour)
