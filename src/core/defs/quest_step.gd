class_name QuestStep
extends Resource
## Un objetivo de misión.

## ID dentro de la misión.
@export var id: StringName
## Texto del diario.
@export var text: String
## talk reach kill collect interact cast craft equip tutorial_action boss choice skill (formato en QuestService).
@export var type: StringName
## ID objetivo (npc, región/poi, enemigo/arquetipo/tag, recurso/objeto, hechizo/elemento…). Vacío o any = cualquiera.
@export var target: StringName
## Cantidad.
@export var count: int = 1
## type=choice: [{id, text, rewards, effects}].
@export var options: Array[Dictionary] = []
## Efectos al completar el paso (formato QuestService.apply_effects).
@export var effects: Array[Dictionary] = []
## Pista de tutorial o ayuda.
@export var hint: String
## POI/NPC a marcar en mapa y brújula.
@export var marker: StringName
