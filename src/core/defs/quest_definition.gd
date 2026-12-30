class_name QuestDefinition
extends Def
## Misión.

## Acto 1..3 (0 = contrato).
@export var act: int = 1
## Principal.
@export var main: bool = false
## NPC que la da.
@export var giver: StringName
## Región.
@export var region: StringName
## Especialización que la puede tomar ("" = todas).
@export var path: String = ""
## Nivel sugerido.
@export var level: int = 1
## Pasos en orden.
@export var steps: Array[QuestStep] = []
## Recompensa fija {xp, resources:{}, items:[], runes:[], reputation:{}, flags:{}}.
@export var rewards: Dictionary = {}
## Recompensa a elegir [{id, text, rewards}].
@export var reward_choices: Array[Dictionary] = []
## Misiones que deben estar completas.
@export var prerequisites: Array[StringName] = []
## Nivel del personaje desde el que se ofrece (0 = cualquiera).
@export var min_level: int = 0
## Empieza sola al cumplir prerequisitos.
@export var auto_start: bool = false
## Repetible (contratos).
@export var repeatable: bool = false
## Omitible (tutorial).
@export var skippable: bool = false

func def_kind() -> StringName:
	return &"quest"
