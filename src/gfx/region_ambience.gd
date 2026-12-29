class_name RegionAmbience
extends Resource
## Mood of one region or Abyss stratum (data/region_ambiente/<id>.tres).

@export var id: StringName
@export var interior := false
@export_group("Sol y luna")
@export var sol_color := Color(1.0, 0.89, 0.72)
@export var sol_ocaso := Color(1.0, 0.47, 0.2)
@export var sol_energia := 1.7
@export_range(0.2, 1.0) var sol_alto := 0.82 ## cuánto sube el sol: bajo = sombras largas
@export var luna_color := Color(0.5, 0.64, 1.0)
@export var luna_energia := 0.42
@export_group("Cielo")
@export var cenit_dia := Color(0.25, 0.36, 0.5)
@export var horizonte_dia := Color(0.67, 0.72, 0.76)
@export var cenit_noche := Color(0.012, 0.018, 0.05)
@export var horizonte_noche := Color(0.06, 0.08, 0.15)
@export var horizonte_ocaso := Color(0.85, 0.38, 0.2)
@export var medio_ocaso := Color(0.62, 0.32, 0.45)
@export_range(0.0, 1.0) var nubes := 0.45
@export_range(0.0, 1.0) var aurora := 0.0
@export_range(0.0, 2.0) var fractura := 1.0
@export_group("Luz ambiente")
@export var ambiente_dia := Color(0.45, 0.52, 0.66)
@export var ambiente_noche := Color(0.16, 0.21, 0.38)
@export var ambiente_energia := 0.75
@export_group("Niebla")
@export var niebla_color := Color(0.42, 0.47, 0.55)
@export var niebla_densidad := 0.006
@export var niebla_altura := 0.0
@export var niebla_altura_densidad := 0.08
@export var volumetrica := 0.018
@export var volumetrica_albedo := Color(0.75, 0.78, 0.85)
@export var volumetrica_emision := Color(0.0, 0.0, 0.0)
@export_group("Color")
@export var exposicion := 1.0
@export var saturacion := 0.98
@export var contraste := 1.01
@export var color_region := Color(0.5, 0.5, 0.5)
@export_group("Superficie")
@export_range(0.0, 1.0) var musgo := 0.0
@export_range(0.0, 1.0) var nieve := 0.0
@export_range(0.0, 1.0) var ceniza := 0.0
@export_range(0.0, 1.0) var humedad := 0.0
@export var viento := 0.5
@export_group("Partículas y clima")
@export var motas_color := Color(1.0, 0.85, 0.6, 0.6)
@export var motas := 0.3
@export_range(0.0, 1.0) var ceniza_aire := 0.0 ## ceniza que cae siempre, haga el clima que haga
@export var motas_suben := false
@export var clima: StringName = &"despejado"
