class_name PlayerCommand
extends RefCounted
## Intención del jugador en un tick. Serializable (bots, repeticiones, red futura).

enum { JUMP = 1, DODGE = 2, SPRINT = 4, ATTACK = 8, SECONDARY = 16, SKILL_Q = 32, SKILL_E = 64,
	ULTIMATE = 128, SLOT_1 = 256, SLOT_2 = 512, SLOT_3 = 1024, SLOT_4 = 2048, INTERACT = 4096, LIGHT = 8192,
	ITEM_1 = 16384, ITEM_2 = 32768, ITEM_3 = 65536, MOUNT = 131072 }

var tick: int = 0
## x = derecha, y = adelante; longitud <= 1.
var move := Vector2.ZERO
var yaw: float = 0.0
var pitch: float = 0.0
## Botones MANTENIDOS; los flancos los calcula Player.
var buttons: int = 0

func has(bit: int) -> bool:
	return buttons & bit != 0

func to_dict() -> Dictionary:
	return {"tick": tick, "move": [move.x, move.y], "yaw": yaw, "pitch": pitch, "buttons": buttons}

static func from_dict(d: Dictionary) -> PlayerCommand:
	var c := PlayerCommand.new()
	c.tick = int(d.get("tick", 0))
	var m: Array = d.get("move", [0.0, 0.0])
	c.move = Vector2(float(m[0]), float(m[1]))
	c.yaw = float(d.get("yaw", 0.0))
	c.pitch = float(d.get("pitch", 0.0))
	c.buttons = int(d.get("buttons", 0))
	return c
