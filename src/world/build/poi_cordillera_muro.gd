extends Node3D
## Muro de hielo que tapa un paso. Se abre con un flag del mundo, o cuando la misión ya pasó cierto paso.

const MODELO := "res://assets/regions/cordillera/barrera.glb"

@export var flag: StringName
@export var mision: StringName
@export var paso: StringName
@export var aviso := "El hielo cierra el paso."

var _muro: Node3D


func _ready() -> void:
	_muro = (load(MODELO) as PackedScene).instantiate() as Node3D
	MaterialLibrary.apply(_muro)
	add_child(_muro)
	var cerca := Area3D.new()
	cerca.collision_layer = 0
	cerca.collision_mask = 1 << 1
	cerca.add_child(Props.shape(Vector3(14, 4, 7), Vector3(0, 2, 0)))
	cerca.body_entered.connect(func(b: Node3D) -> void:
		if b is Player and _muro.visible:
			EventBus.toast.emit(aviso, &"info"))
	add_child(cerca)
	for s: Signal in [EventBus.quest_started, EventBus.quest_updated, EventBus.quest_completed]:
		s.connect(func(_id: StringName) -> void: refrescar.call_deferred())
	refrescar()


func abierto() -> bool:
	if flag != &"":
		return bool(GameSession.flag(flag, false))
	var estado := QuestService.state(mision)
	if estado == &"completada" or estado == &"eleccion":
		return true
	if estado != &"activa":
		return false
	var pasos: Array = (Database.get_def(&"quest", mision) as QuestDefinition).steps
	for i in pasos.size():
		if (pasos[i] as QuestStep).id == paso:
			return int(GameSession.character.quests[mision][&"step"]) > i
	return false


func refrescar() -> void:
	var libre := abierto()
	_muro.visible = not libre
	for c: CollisionShape3D in _muro.find_children("*", "CollisionShape3D", true, false):
		c.set_deferred(&"disabled", libre)
