class_name ItemDefinition
extends Def
## Objeto base.

## arma_principal arma_secundaria cabeza torso manos piernas botas amuleto anillo; vacío = no equipable.
@export var slot: StringName
## espada baston varita arco escudo armadura joya consumible material.
@export var category: StringName
## Ocupa las dos manos.
@export var two_handed: bool = false
@export_group("Arma")
## Golpes (o disparos) por segundo.
@export var weapon_speed: float = 1.0
## Alcance en metros.
@export var reach: float = 0.0
## Daño de equilibrio (tambaleo) por golpe.
@export var poise: float = 0.0
## Elemento del golpe; vacío = físico.
@export var element: StringName
@export_group("")
## Stats planas al equipar {stat: valor}; las armas usan "dano_arma".
@export var base_stats: Dictionary[StringName, float] = {}
## Nivel requerido.
@export var level_req: int = 1
## Durabilidad máxima (0 = indestructible).
@export var max_durability: int = 100
## Precio de compra; 0 = tabla por nivel y rareza.
@export var value: int = 0
## Apilable hasta max_stack (1 = no apila).
@export var max_stack: int = 1
## Aparece en botín aleatorio.
@export var droppable: bool = true
## Modelo 3D (res://…).
@export_file var model_path: String
## Icono 2D (res://…).
@export_file var icon_path: String
## Colección (conjunto de reliquias) a la que pertenece.
@export var collection: StringName
## Consumibles: {vida, mana, resistencia, status, seconds, potency}.
@export var use_effects: Dictionary = {}
## Etiquetas libres.
@export var tags: Array[StringName] = []

func def_kind() -> StringName:
	return &"item"
