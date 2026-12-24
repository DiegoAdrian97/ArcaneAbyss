class_name NightSpawner
extends EnemySpawner
## Night-only group: appears at dusk, leaves at dawn (unless it is fighting).


func _ready() -> void:
	super()
	EventBus.hour_changed.connect(func(h: float) -> void:
		if Lantern.is_night(h):
			if alive.is_empty():
				spawn_group.call_deferred()
		else:
			for e: Enemy in alive.duplicate():
				if is_instance_valid(e) and e.state == &"patrulla":
					e.queue_free()
					alive.erase(e))


func spawn_group() -> void:
	if Lantern.is_night(GameSession.world.hour):
		super()
