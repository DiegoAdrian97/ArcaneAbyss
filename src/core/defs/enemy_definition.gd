class_name EnemyDefinition
extends Def
## Enemigo o jefe. Valores a nivel 1; el escalado está en Formulas.

## bestia guardian hechicero invocador espectro esbirro humano jefe.
@export var archetype: StringName
## Vida a nivel 1.
@export var base_hp: float = 60.0
## Daño a nivel 1.
@export var base_damage: float = 10.0
## XP a nivel 1.
@export var base_xp: float = 20.0
## Armadura.
@export var armor: float = 0.0
## {elemento: puntos %} (negativo = debilidad; nunca inmune).
@export var resists: Dictionary[StringName, float] = {}
## Jefe (control ×0.35, 3 botines).
@export var boss: bool = false
## Puede aparecer como élite.
@export var elite_allowed: bool = true
## Escena del modelo.
@export_file("*.tscn") var scene_path: String
## Animación lógica -> nombre en el AnimationPlayer.
@export var anim_map: Dictionary[StringName, StringName] = {}
## Para vestir un cuerpo prestado: {clips: de quién son las animaciones, tinte: Color, caras: [ids de Rostro], barbas, pelos, sombrero, arma: modelo de assets/models/armas}.
@export var atuendo: Dictionary = {}
## Escala del modelo.
@export var model_scale: float = 1.0
## Velocidad de patrulla (m/s).
@export var move_speed: float = 2.0
## Velocidad de persecución.
@export var run_speed: float = 4.5
## Alcance de visión (m).
@export var sight_range: float = 18.0
## Ángulo de visión (grados).
@export var sight_angle: float = 120.0
## Alcance de oído (m).
@export var hearing_range: float = 10.0
## Distancia preferida de ataque.
@export var attack_range: float = 2.0
## [{id, anim, kind: melee|distancia|area|invocacion, damage_mult, windup, recover, cooldown, range, radius, element, statuses, stagger, knockback, blockable, dodgeable}].
@export var attacks: Array[Dictionary] = []
## Fracción de vida bajo la cual se retira (0 = nunca).
@export var retreat_hp: float = 0.0
## Daño acumulado que lo hace tambalear.
@export var poise: float = 30.0
## Umbrales de fase (fracción de vida), ej. [0.65, 0.30].
@export var phases: Array[float] = []
## IDs que puede invocar.
@export var summons: Array[StringName] = []
## ID de LootTable (vacío = según región).
@export var loot_table: StringName
## Etiquetas (humano, pantano, hielo, vacio…).
@export var tags: Array[StringName] = []

func def_kind() -> StringName:
	return &"enemy"

## Las variantes regionales conservan sus propias afinidades.
func affinities() -> Dictionary:
	var values := resists.duplicate()
	if not boss:
		match archetype:
			&"bestia":
				values.merge({&"hielo":10.0,&"fuego":-10.0})
			&"guardian":
				values.merge({&"fuego":15.0,&"electricidad":-15.0})
			&"esbirro":
				values.merge({&"oscuridad":20.0,&"gravedad":-15.0})
			&"espectro":
				values.merge({&"oscuridad":25.0,&"arcano":-15.0})
	return values
