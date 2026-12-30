class_name PoseBank
extends Resource
## Cuadros de capturas de movimiento listos para buscar (tools/arte/personajes/pasos.py los arma, pasos.gd los guarda).

@export var bones: PackedStringArray
@export var frames := 0
@export var pose: PackedVector4Array ## frames × huesos, giro local
@export var hips: PackedVector3Array ## corrimiento de la cadera desde el reposo
@export var features: PackedVector4Array ## frames × 6
@export var motion: PackedVector4Array ## velocidad de costado, adelante (-) y de giro; fase del paso (-1 = no camina)
@export var contact: PackedByteArray ## pie apoyado: 1 el izquierdo, 2 el derecho
@export var ends: PackedInt32Array ## dónde termina la toma de cada cuadro
@export var candidates: PackedInt32Array ## cuadros que se pueden elegir, ordenados por grupo
@export var centers: PackedVector4Array ## grupos × 6
@export var radius: PackedFloat32Array
@export var spans: PackedInt32Array ## grupos × 2: principio y final en `candidates`
