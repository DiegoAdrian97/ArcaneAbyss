class_name MundoData
extends Resource
## El mapa entero en crudo (tools/mundo/mundo.py → mundo.gd): relieve cada 4 m, suelos, flora, zonas y agua. De acá salen
## los sectores que se arman alrededor del jugador.

const X0 := -4096.0
const Z0 := -3328.0
const LADO := 8192.0
const PASO := 4 ## metros por muestra
const N := 2048
const BASE_Y := -40.0
const ESCALA := 0.01
const N_AGUA := 1025 ## vértices de agua por lado, cada 8 m
const N_ZONA := 1024
## Lagunas secas (x, z, radio): el fondo sigue, el agua no. La Andariega está cruzando el lecho de esta.
const SECAS: Array[Vector3] = [Vector3(2150, 1450, 100)]
const SENDEROS := "res://data/senderos.json"
## Tramos de sendero por sector: [capa de terreno, desde, hasta] en metros del mundo (tools/mundo/senderos.py). Se pintan
## encima al armar cada sector: el relieve y los suelos de acá quedan como están. Se lee al cargar la clase, antes de los hilos.
static var senderos: Dictionary[Vector2i, Array] = _leer_senderos()

@export var zonas: PackedStringArray
@export var alto: PackedByteArray ## u16: BASE_Y + v * ESCALA
@export var suelo: PackedByteArray ## capa principal * 16 + segunda
@export var mezcla: PackedByteArray ## cuánto de la segunda (255 = mitad)
@export var pasto: PackedByteArray
@export var bosque: PackedByteArray
@export var zona: PackedByteArray ## cada 8 m, índice en `zonas`
@export var agua: PackedByteArray ## u16 como `alto`; 0 = sin agua
## Alto de las cuatro orillas de cada zona hecha a mano (norte, sur, oeste, este), una muestra por metro.
@export var orillas: Dictionary


static func _leer_senderos() -> Dictionary[Vector2i, Array]:
	const MARGEN := 18.0 # lo que un sector mira más allá de su borde para que no se corte el dibujo
	const S := LADO / 32.0
	var out: Dictionary[Vector2i, Array] = {}
	if not FileAccess.file_exists(SENDEROS):
		return out
	for tramo: Array in JSON.parse_string(FileAccess.get_file_as_string(SENDEROS)):
		var v: Array = tramo[1]
		for i in range(0, v.size() - 2, 2):
			var a := Vector2(v[i], v[i + 1])
			var b := Vector2(v[i + 2], v[i + 3])
			var lo := a.min(b) - Vector2(X0 + MARGEN, Z0 + MARGEN)
			var hi := a.max(b) - Vector2(X0 - MARGEN, Z0 - MARGEN)
			for kz in range(floori(lo.y / S), floori(hi.y / S) + 1):
				for kx in range(floori(lo.x / S), floori(hi.x / S) + 1):
					(out.get_or_add(Vector2i(kx, kz), []) as Array).append([int(tramo[0]), a, b])
	return out


func y_de(i: int) -> float:
	return BASE_Y + alto.decode_u16(i * 2) * ESCALA


## Alto aproximado (4 m por muestra), para lo que está lejos o sin armar.
func alto_en(x: float, z: float) -> float:
	var fx := clampf((x - X0 - 0.5) / PASO, 0.0, N - 1.001)
	var fz := clampf((z - Z0 - 0.5) / PASO, 0.0, N - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var i := iz * N + ix
	return lerpf(lerpf(y_de(i), y_de(i + 1), fx - ix), lerpf(y_de(i + N), y_de(i + N + 1), fx - ix), fz - iz)


func zona_en(x: float, z: float) -> StringName:
	var ix := clampi(int((x - X0) / 8.0), 0, N_ZONA - 1)
	var iz := clampi(int((z - Z0) / 8.0), 0, N_ZONA - 1)
	return StringName(zonas[zona[iz * N_ZONA + ix]])


## Nivel del agua en ese punto; -INF si no hay.
func agua_en(x: float, z: float) -> float:
	for q: Vector3 in SECAS:
		if Vector2(x - q.x, z - q.y).length() < q.z:
			return -INF
	var i := clampi(roundi((z - Z0) / 8.0), 0, N_AGUA - 1) * N_AGUA + clampi(roundi((x - X0) / 8.0), 0, N_AGUA - 1)
	var v := agua.decode_u16(i * 2)
	return BASE_Y + v * ESCALA if v > 0 else -INF
