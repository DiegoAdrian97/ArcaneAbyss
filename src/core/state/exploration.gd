extends RefCounted
## Máscara de 4 m, independiente de las texturas y de los sectores instanciados.
## Cuatro celdas consecutivas por byte, desde el par de bits menos significativo.
const SIDE := 2048
const STRIDE := SIDE >> 2
const BYTES := SIDE * STRIDE
const ORIGIN := Vector2(-4096, -3328)
const LAND := Rect2(ORIGIN, Vector2(8192, 8192))
# La cola comprimida conserva los contadores. Si se mueven los biomas,
# reconstruirlos una vez desde la máscara, sin perder ninguna visita.
const META := 8 + 256 + 16 + 256 * 4
const SEEN := 1
const VISITED := 2
const SHARE := 80.0

var bits := PackedByteArray()
var revision := 0
var visited := 0
var regions := PackedInt32Array()
var _detail := PackedByteArray()
var _regional := PackedByteArray()
var _last: Dictionary = {}
var _saved := ""
var _indexed := true
var _zone_hash := 0
var _totals := PackedInt32Array()


static func radius(mounted: bool, flying: bool, lookout: bool) -> int:
	if flying:
		return 180
	if lookout:
		return 350
	return 120 if mounted else 100


static func nearby(a: Vector3, b: Vector3, sky: float) -> bool:
	return (a.y > sky) == (b.y > sky) and a.distance_squared_to(b) <= SHARE * SHARE


func state(p: Vector2) -> int:
	if bits.is_empty() or not LAND.has_point(p):
		return 0
	var q := Vector2i((p - ORIGIN) / 4.0)
	return (bits[q.y * STRIDE + (q.x >> 2)] >> ((q.x & 3) * 2)) & 3


func detail_at(x: int, z: int, fine: bool) -> bool:
	if _detail.is_empty():
		return false
	return _detail[z * 16 + x] != 0 if fine else _regional[z * 4 + x] != 0


func _count_cell(x: int, z: int, zones: PackedByteArray) -> void:
	visited += 1
	_detail[(z >> 7) * 16 + (x >> 7)] = 1
	_regional[(z >> 9) * 4 + (x >> 9)] = 1
	if not zones.is_empty():
		regions[zones[(z >> 1) * 1024 + (x >> 1)]] += 1


func index_map(zones: PackedByteArray) -> void:
	if bits.is_empty():
		bits.resize(BYTES)
		_detail.resize(256)
		_regional.resize(16)
		regions.resize(256)
		_zone_hash = hash(zones)
	if _indexed:
		return
	_indexed = true
	var current := hash(zones)
	if current == _zone_hash:
		return
	_zone_hash = current
	_saved = ""
	visited = 0
	regions.fill(0)
	_detail.fill(0)
	_regional.fill(0)
	for i in bits.size():
		var b := bits[i]
		if not (b & 170):
			continue
		for j in 4:
			if ((b >> (j * 2)) & 3) == VISITED:
				_count_cell((i % STRIDE) * 4 + j, i >> 9, zones)


## Solo recorrer las medias lunas nuevas de cada disco. Un salto nunca descubre
## el trayecto intermedio. El progreso solo puede aumentar.
func reveal(p: Vector2, meters: int, zones: PackedByteArray, source := 0, bounds := LAND) -> void:
	if not bounds.has_point(p) or not LAND.has_point(p):
		return
	var at := Vector2i((p - ORIGIN) / 4.0)
	var prev: Vector3i = _last.get(source, Vector3i(-4096, -4096, 0))
	if prev == Vector3i(at.x, at.y, meters):
		return
	index_map(zones)
	_last[source] = Vector3i(at.x, at.y, meters)
	var lo := Vector2i((bounds.position - ORIGIN) / 4.0).max(Vector2i.ZERO)
	var hi := Vector2i((bounds.end - ORIGIN) / 4.0).min(Vector2i(SIDE, SIDE))
	var before := revision
	for level in [SEEN, VISITED]:
		var extra := 250 if level == SEEN else 0
		var r := (meters + extra) / 4.0
		var old := (prev.z + extra) / 4.0 if prev.z > 0 else 0.0
		for z in range(maxi(lo.y, at.y - floori(r)), mini(hi.y, at.y + floori(r) + 1)):
			var dz := z - at.y
			var span := floori(sqrt(r * r - dz * dz))
			var left := maxi(lo.x, at.x - span)
			var right := mini(hi.x, at.x + span + 1)
			var dy := z - prev.y
			var overlap := floori(sqrt(old * old - dy * dy)) if absi(dy) <= old else -1
			var x := left
			while x < right:
				if absi(x - prev.x) <= overlap:
					x = prev.x + overlap + 1
					continue
				var offset := z * STRIDE + (x >> 2)
				var shift := (x & 3) * 2
				var b := bits[offset]
				if ((b >> shift) & 3) < level:
					bits[offset] = (b & ~(3 << shift)) | (level << shift)
					if level == VISITED:
						_count_cell(x, z, zones)
					revision = before + 1
				x += 1
	if revision != before:
		_saved = ""


func percent(total := SIDE * SIDE) -> float:
	return 100.0 * visited / maxi(1, total)


func region_percent(id: StringName, d: MundoData) -> float:
	if d == null or regions.is_empty():
		return 0.0
	var i := d.zonas.find(String(id))
	if i < 0:
		return 0.0
	if _totals.is_empty():
		for j in d.zonas.size():
			_totals.append(d.zona.count(j) * 4)
	return 100.0 * regions[i] / maxi(1, _totals[i])


func encode() -> String:
	if _saved.is_empty() and not bits.is_empty():
		var payload := bits.duplicate()
		payload.resize(BYTES + 8)
		payload.encode_u32(BYTES, _zone_hash)
		payload.encode_u32(BYTES + 4, visited)
		payload.append_array(_detail)
		payload.append_array(_regional)
		payload.append_array(regions.to_byte_array())
		_saved = Marshalls.raw_to_base64(payload.compress(FileAccess.COMPRESSION_ZSTD))
	return _saved


func restore(value: Variant) -> void:
	if not value is String or value.is_empty() or value.length() > 1500000:
		return
	var raw := Marshalls.base64_to_raw(value)
	if raw.is_empty():
		return
	var decoded := raw.decompress(BYTES + META, FileAccess.COMPRESSION_ZSTD)
	# Primera versión de la niebla: únicamente la máscara, sin contadores.
	if decoded.size() == BYTES:
		bits = decoded
		_detail.resize(256)
		_regional.resize(16)
		regions.resize(256)
		_zone_hash = -1
		_indexed = false
		revision += 1
		return
	if decoded.size() != BYTES + META or decoded.decode_u32(BYTES + 4) > SIDE * SIDE:
		return
	bits = decoded.slice(0, BYTES)
	_zone_hash = decoded.decode_u32(BYTES)
	visited = decoded.decode_u32(BYTES + 4)
	_detail = decoded.slice(BYTES + 8, BYTES + 264)
	_regional = decoded.slice(BYTES + 264, BYTES + 280)
	regions = decoded.slice(BYTES + 280).to_int32_array()
	_saved = value
	_indexed = false
	revision += 1
