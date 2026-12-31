class_name Interactable
extends Area3D
## Base de todo lo usable (capa 6). Persistencia por uid en WorldState.

signal used(player: Node)

@export var uid: StringName
@export var prompt: String = "Usar"
@export var enabled: bool = true
## Objetivo para QuestService (interact). Vacío = uid.
@export var quest_id: StringName
## Caja de uso; debe envolver al sólido para que el rayo la toque primero.
@export var use_size: Vector3 = Vector3(1.2, 1.4, 1.2)
var use_sound: StringName = &""
var local := false ## de cada jugador (su montura): de visita se usa acá, no en la partida del anfitrión

func _ready() -> void:
	collision_layer = 1 << 5
	collision_mask = 0
	monitoring = false
	add_to_group(&"interactable")
	if uid == &"":
		uid = auto_uid(self)
	_setup()
	if find_children("*", "CollisionShape3D", false, false).is_empty() and use_size != Vector3.ZERO:
		add_child(Props.shape(use_size, Vector3(0, use_size.y * 0.5, 0)))

## region/nombre@x,z: estable mientras no se mueva el nodo.
static func auto_uid(n: Node3D) -> StringName:
	var at := n.global_position if n.is_inside_tree() else n.position
	return StringName("%s/%s@%d,%d" % [Region.id_of(n), n.name, roundi(at.x), roundi(at.z)])

## Construye visuales y restaura el estado guardado.
func _setup() -> void:
	pass

## false = no pasó nada (bloqueado, ya usado…).
func _use(_player: Node) -> bool:
	return true

func interact(player: Node) -> void:
	if Coop.story.following() and not local:
		if get_parent() is Npc:
			Coop.story.command("open_dialogue",{"npc":String((get_parent() as Npc).npc_id)})
		else:
			Coop.story.command("use",{"uid":String(uid)})
		return
	if not enabled or not _use(player):
		return
	sound(use_sound)
	QuestService.notify(&"interact", quest_id if quest_id != &"" else uid)
	used.emit(player)

func sound(id: StringName) -> void:
	if id != &"":
		AudioService.play(id, global_position if is_inside_tree() else position)

func vfx(color: Color, amount: int = 24, height: float = 0.8) -> void:
	if is_inside_tree():
		EnemyFx.burst(self, global_position + Vector3.UP * height, color, amount)

func is_done() -> bool:
	return GameSession.world.opened.has(uid)

func mark_done(value: Variant = true) -> void:
	GameSession.world.opened[uid] = value

static func say(text: String, kind: StringName = &"info") -> void:
	EventBus.toast.emit(text, kind)

## Sólido + hurtbox + Combatant para lo que se golpea con armas.
func add_hittable(size: Vector3, faction: Combatant.Faction, hp: float) -> Combatant:
	var body := Props.solid(size)
	var st := StatBlock.new()
	st.set_base(&"vida_max", hp)
	var c := Combatant.new()
	c.name = "Combatant"
	c.setup(st, 1, faction)
	body.add_child(c)
	var hurt := Area3D.new()
	hurt.collision_layer = 1 << 4
	hurt.collision_mask = 0
	hurt.monitoring = false
	hurt.set_meta(&"combatant", c)
	hurt.add_child(Props.shape(size, Vector3(0, size.y * 0.5, 0)))
	body.add_child(hurt)
	add_child(body)
	return c
