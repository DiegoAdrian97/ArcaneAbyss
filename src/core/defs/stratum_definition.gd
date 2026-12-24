class_name StratumDefinition
extends Def
## Estrato del Abismo.

## Orden 1..5.
@export var index: int = 1
## Bioma (carpeta de scenes/rooms).
@export var biome: StringName
## Nivel base.
@export var base_level: int = 35
## [{id, weight}] enemigos.
@export var enemies: Array[Dictionary] = []
## ID del jefe.
@export var boss: StringName
## Jefes alternativos (fin de juego).
@export var alt_bosses: Array[StringName] = []
## ID de LootTable.
@export var loot_table: StringName
## Recursos recolectables.
@export var resources: Array[StringName] = []
## Prefijo de música.
@export var music: StringName = &"abismo"
## Ambientes.
@export var ambience: Array[StringName] = []
## Salas del camino principal.
@export var main_path: int = 6
## Ramas opcionales.
@export var branches: int = 3
## Color de niebla.
@export var fog_color: Color = Color(0.05, 0.04, 0.07)
## Color de acento.
@export var accent_color: Color = Color(0.6, 0.3, 0.9)

func def_kind() -> StringName:
	return &"stratum"
