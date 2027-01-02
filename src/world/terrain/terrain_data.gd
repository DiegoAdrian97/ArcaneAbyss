class_name TerrainData
extends Resource
## Baked heightfield of one region (1 sample/m, centred on the origin). Written by region_builder.gd.

@export var size: int = 513
@export var heights: PackedFloat32Array
@export var shade: PackedByteArray ## vegetation shade / AO
@export var grass: PackedByteArray ## grass density
@export var surface: PackedByteArray ## 0 tierra 1 piedra 2 madera 3 nieve 4 agua
@export var tint: PackedByteArray ## RGB ground colour * 0.5 under grass
@export var control_a: Texture2D
@export var control_b: Texture2D
@export var layers: PackedInt32Array
## Solo en los sectores del mundo abierto (mundo/sector.gd): trozos que no van (ahí hay una zona hecha a mano), relieve con
## agujeros para la física, qué rectángulo cubren los mapas de control y la capa de las paredes.
var holes: PackedByteArray
var solid: PackedFloat32Array
var control_rect := Rect2()
var cliff := 5
var cliff_blend: Texture2D
var extra_layers := PackedInt32Array()
var extra_controls: Array[Texture2D] = []
@export var meshes: Array[ArrayMesh] ## la de media distancia de cada sector; la de cerca la arma Terrain al acercarse


func height_at(x: float, z: float) -> float:
	var half := (size - 1) * 0.5
	var fx := clampf(x + half, 0.0, size - 1.001)
	var fz := clampf(z + half, 0.0, size - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var i := iz * size + ix
	var tx := fx - ix
	var tz := fz - iz
	return lerpf(lerpf(heights[i], heights[i + 1], tx), lerpf(heights[i + size], heights[i + size + 1], tx), tz)


func normal_at(x: float, z: float) -> Vector3:
	return Vector3(height_at(x - 1.0, z) - height_at(x + 1.0, z), 2.0, height_at(x, z - 1.0) - height_at(x, z + 1.0)).normalized()


func index_at(x: float, z: float) -> int:
	var half := (size - 1) / 2
	return clampi(roundi(z) + half, 0, size - 1) * size + clampi(roundi(x) + half, 0, size - 1)
