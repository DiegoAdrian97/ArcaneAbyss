extends SceneTree
## Donde dos zonas hechas a mano se tocan, el suelo de una entra en el de la otra a lo largo de ANCHO metros.
##   godot --headless --path . -s res://tools/mundo/suelos.gd     (después de region_builder, antes de mundo.gd)

const ANCHO := 95.0
## [zona que cambia, vecina que manda en el borde, lado de la primera: normal hacia afuera]
const UNIONES := [["cordillera", "ciudad", Vector2(-1, 0)], ["marjal", "ciudad", Vector2(1, 0)], ["ciudad", "valle", Vector2(0, -1)]]
## La cordillera tenía capas repetidas: esos lugares pasan a pasto, roca y bosque para poder mezclarse.
const FRIAS := {"antes": [8, 8, 2, 9, 8, 10, 9, 14], "ahora": [8, 1, 2, 9, 5, 10, 0, 14], "a": [0, 0, 2, 3, 0, 5, 3, 7]}
const PARECIDA := {3: 0, 4: 5, 7: 2, 11: 1}

func _initialize() -> void:
	await process_frame
	var noise := FastNoiseLite.new()
	noise.frequency = 0.02
	noise.fractal_octaves = 3
	for u: Array in UNIONES:
		var path := "res://assets/regions/%s/altura.res" % u[0]
		var t: Resource = load(path)
		if t.has_meta(&"suelo_cosido"):
			print(u[0], " ya estaba")
			continue
		var other: Resource = load("res://assets/regions/%s/altura.res" % u[1])
		var mine := _weights(t)
		var theirs := _weights(other)
		var n: int = t.size
		if Array(t.layers) == FRIAS.antes:
			for i in n * n:
				var old := mine.slice(i * 8, i * 8 + 8)
				for k in 8:
					mine[i * 8 + k] = 0.0
				for k in 8:
					mine[i * 8 + int(FRIAS.a[k])] += old[k]
			t.layers = PackedInt32Array(FRIAS.ahora)
		var a := _def(u[0])
		var b := _def(u[1])
		var out: Vector2 = u[2]
		var half := (n - 1) / 2
		var bh: int = (other.size - 1) / 2
		for depth in ceili(ANCHO * 1.6):
			for along in range(-half, half + 1):
				var p := out * (half - depth) + Vector2(absf(out.y), absf(out.x)) * along
				var w := p + a
				var q := (w + out * depth - b) # el punto del borde, visto desde la vecina
				var over := maxf(absf(q.x), absf(q.y)) - bh # más allá de donde la vecina llega, se apaga
				if over > 60.0:
					continue
				var d := depth * (1.0 + noise.get_noise_2d(w.x, w.y) * 1.1)
				var k := (1.0 - smoothstep(0.0, ANCHO, d)) * (1.0 - smoothstep(0.0, 60.0, over))
				if k <= 0.0:
					continue
				var i := (int(p.y) + half) * n + int(p.x) + half
				var road := mine[i * 8 + 2]
				k *= 1.0 - road
				# Mirando un poco hacia los costados: así el borde no se estira en rayas.
				var spread := mini(depth / 3, 24)
				var sum := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0])
				var grass := 0.0
				var tint := Vector3.ZERO
				for s: int in [-2, -1, 0, 1, 2]:
					var r := q + Vector2(absf(out.y), absf(out.x)) * s * spread * 0.5
					var j := clampi(roundi(r.y) + bh, 0, 2 * bh) * (2 * bh + 1) + clampi(roundi(r.x) + bh, 0, 2 * bh)
					for c in 8:
						var layer: int = other.layers[c]
						var at: int = t.layers.find(layer)
						if at < 0:
							at = t.layers.find(PARECIDA.get(layer, 0))
						sum[at] += theirs[j * 8 + c] * 0.2
					grass += other.grass[j] * 0.2
					tint += Vector3(other.tint[j * 3], other.tint[j * 3 + 1], other.tint[j * 3 + 2]) * 0.2
				for c in 8:
					mine[i * 8 + c] = lerpf(mine[i * 8 + c], sum[c], k)
				t.grass[i] = roundi(lerpf(t.grass[i], grass, k)) if t.surface[i] != 4 else 0
				for c in 3:
					t.tint[i * 3 + c] = clampi(roundi(lerpf(t.tint[i * 3 + c], tint[c], k)), 0, 255)
		_store(t, mine)
		t.set_meta(&"suelo_cosido", true)
		print(u[0], " ", ResourceSaver.save(t, path, ResourceSaver.FLAG_COMPRESS))
	quit()

func _def(id: String) -> Vector2:
	var o: Vector3 = load("res://data/region/%s.tres" % id).origin
	return Vector2(o.x, o.z)

func _weights(t: Resource) -> PackedFloat32Array:
	var a: PackedByteArray = t.control_a.get_image().get_data()
	var b: PackedByteArray = t.control_b.get_image().get_data()
	var out := PackedFloat32Array()
	out.resize(a.size() * 2)
	for i in a.size() / 4:
		for c in 4:
			out[i * 8 + c] = a[i * 4 + c] / 255.0
			out[i * 8 + 4 + c] = b[i * 4 + c] / 255.0
	return out

func _store(t: Resource, w: PackedFloat32Array) -> void:
	var n: int = t.size
	var maps: Array[PackedByteArray] = [PackedByteArray(), PackedByteArray()]
	for m in 2:
		maps[m].resize(n * n * 4)
		for i in n * n:
			for c in 4:
				maps[m][i * 4 + c] = clampi(roundi(w[i * 8 + m * 4 + c] * 255.0), 0, 255)
	t.control_a = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, maps[0]))
	t.control_b = ImageTexture.create_from_image(Image.create_from_data(n, n, false, Image.FORMAT_RGBA8, maps[1]))
