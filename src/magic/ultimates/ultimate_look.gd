extends RefCounted
## Cómo se ve cada definitiva según la clase del que la lanza. Mallas y materiales propios (no los de las técnicas).
## Sin clase (enemigo de prueba, banco) valen los efectos de siempre: preguntar `tiene(rol)`.

const CLASES: Array[String] = ["Guerrero", "Asesino", "Ninja", "Arcano", "Mentalista", "Druida"]
const ACERO := Color("9aa0a8")
const HIERRO := Color("3c3a38")
const TIERRA := Color("6a5238")
const SANGRE := Color("8c0f14")
const VENENO := Color("58c83a")
const TINTA := Color("0d0c12")
const PAPEL := Color("e9e2cc")
const MENTE := Color("8a7cff")
const CORTEZA := Color("52361c")
const FOLLAJE := Color("4f9a2c")
const AMBAR := Color("ffb02e")

static func tiene(rol: String) -> bool:
	return CLASES.has(rol)

static func _solido() -> ShaderMaterial:
	return VfxLib.mat("firma_definitiva_solido")

static func _luz() -> ShaderMaterial:
	return VfxLib.mat("firma_definitiva_luz")

static func _malla(k: String) -> Mesh:
	return Firma.malla("ult_" + k, _armar.bind(k))

static func _armar(k: String) -> Mesh:
	match k:
		"caja": return BoxMesh.new()
		"punta":
			var c := CylinderMesh.new()
			c.top_radius = 0.0
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 4
			c.rings = 1
			return c
		"poste":
			var c := CylinderMesh.new()
			c.top_radius = 0.35
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 7
			c.rings = 1
			return c
		"roca":
			var s := SphereMesh.new()
			s.radius = 0.5
			s.height = 1.0
			s.radial_segments = 7
			s.rings = 3
			return s
		"aro":
			var t := TorusMesh.new()
			t.inner_radius = 0.9
			t.outer_radius = 1.0
			t.rings = 40
			t.ring_segments = 4
			return t
		_:
			var p := PrismMesh.new()
			p.size = Vector3.ONE
			return p

static func _p(padre: Node3D, k: String, color: Color, pos: Vector3, escala: Vector3, giro := Basis.IDENTITY, luz := false) -> MeshInstance3D:
	return Firma.pieza(padre, _malla(k), _luz() if luz else _solido(), Transform3D(giro * Basis.from_scale(escala), pos), {&"tinte": color})

static func _dir(a: float, y := 0.0) -> Vector3:
	return Vector3(cos(a), y, sin(a))

static func _apunta(eje: Vector3) -> Basis:
	return VfxElements.aim(eje)

static func _suelto(pos: Vector3, vida: float) -> VfxNode:
	return Firma.nuevo(null, pos, vida, vida * 0.4)

## El nodo crece desde `desde` hasta 1 en `dura` segundos, desde su centro.
static func _abre(n: VfxNode, parte: Node3D, dura: float, desde := 0.05) -> void:
	parte.scale = Vector3.ONE * desde
	n.tracks.append(func(age: float, _d: float) -> void:
		var t := clampf(age / dura, 0.0, 1.0)
		parte.scale = Vector3.ONE * lerpf(desde, 1.0, 1.0 - pow(1.0 - t, 3.0)))

## Una pieza de cada clase: la que usan la forma, el cortejo del dragón y el techo de la tormenta.
static func emblema(rol: String, color: Color) -> Node3D:
	var e := Node3D.new()
	match rol:
		"Guerrero": # estandarte de guerra
			_p(e, "poste", HIERRO, Vector3.ZERO, Vector3(0.09, 1.7, 0.09))
			_p(e, "caja", SANGRE, Vector3(0.3, 0.45, 0), Vector3(0.55, 0.7, 0.03))
			_p(e, "punta", ACERO, Vector3(0, 0.98, 0), Vector3(0.18, 0.3, 0.18))
		"Asesino": # daga negra con el filo manchado
			_p(e, "punta", TINTA, Vector3(0, 0.4, 0), Vector3(0.16, 1.0, 0.04))
			_p(e, "caja", SANGRE, Vector3(0, -0.12, 0), Vector3(0.34, 0.05, 0.08))
			_p(e, "poste", HIERRO, Vector3(0, -0.3, 0), Vector3(0.08, 0.32, 0.08))
		"Ninja": # sello de papel con su trazo
			_p(e, "caja", PAPEL, Vector3.ZERO, Vector3(0.36, 0.9, 0.012))
			for j in 3:
				_p(e, "caja", TINTA, Vector3(0.02 * j - 0.02, 0.25 - j * 0.24, 0.012), Vector3(0.24, 0.06, 0.004), Basis(Vector3.BACK, 0.35 - j * 0.3))
		"Arcano": # prisma de dos puntas
			_p(e, "punta", color, Vector3(0, 0.3, 0), Vector3(0.42, 0.6, 0.42))
			_p(e, "punta", color.darkened(0.35), Vector3(0, -0.3, 0), Vector3(0.42, 0.6, 0.42), Basis(Vector3.RIGHT, PI))
		"Mentalista": # ojo: dos aros cruzados y la pupila
			_p(e, "aro", MENTE, Vector3.ZERO, Vector3(0.45, 0.45, 0.24), Basis(Vector3.RIGHT, PI / 2.0), true)
			_p(e, "aro", MENTE, Vector3.ZERO, Vector3(0.24, 0.24, 0.45), Basis(Vector3.BACK, PI / 2.0), true)
			_p(e, "roca", TINTA, Vector3.ZERO, Vector3.ONE * 0.2)
		_: # hoja grande con su nervio
			for side: float in [-1.0, 1.0]:
				_p(e, "prisma", FOLLAJE, Vector3(side * 0.16, 0, 0), Vector3(1.0, 0.32, 0.03), Basis(Vector3.BACK, -side * PI / 2.0))
			_p(e, "poste", AMBAR, Vector3.ZERO, Vector3(0.05, 1.1, 0.05))
	return e

## Activación: cada clase abre su definitiva de otra manera.
static func activar(rol: String, color: Color, pos: Vector3) -> VfxNode:
	var piso := Firma.piso(pos, 3.0, 0.1)
	var n := _suelto(piso, 2.2)
	var c := Color("d8d4c8")
	match rol:
		"Guerrero": # grito de guerra: el piso se raja, saltan losas y se clavan estandartes
			c = AMBAR
			for j in 14:
				var a := TAU * j / 14.0 + 0.2 * sin(j * 5.0)
				var largo := 3.5 + 2.0 * absf(sin(j * 2.3))
				_abre(n, _p(n, "caja", TINTA, _dir(a) * largo * 0.5 + Vector3(0, 0.02, 0), Vector3(0.14, 0.02, largo), Basis(Vector3.UP, PI / 2.0 - a)), 0.12)
				var losa := _p(n, "roca", TIERRA, _dir(a) * 2.2, Vector3(0.6, 0.35, 0.5))
				n.tracks.append(func(age: float, _d: float) -> void:
					losa.position.y = maxf(0.0, age * 6.0 - age * age * 9.0))
			for j in 6:
				var b := emblema(rol, color)
				n.add_child(b)
				var p := _dir(TAU * j / 6.0 + 0.5) * 4.0
				n.tracks.append(func(age: float, _d: float) -> void:
					b.position = p + Vector3(0, maxf(0.85, 7.0 - age * 28.0), 0))
			VfxParticles.add(n, &"puff", &"fisico", 2.0, 3.0, 2.0, true)
		"Asesino": # todo se apaga: dagas que giran cerrándose y se abre un corte en el aire
			c = SANGRE
			var aro := Node3D.new()
			n.add_child(aro)
			for j in 16:
				var d := _dir(TAU * j / 16.0)
				var daga := emblema(rol, color)
				aro.add_child(daga)
				daga.basis = _apunta(-d)
				n.tracks.append(func(age: float, delta: float) -> void:
					daga.position = d * maxf(0.9, 6.0 - age * 6.0) + Vector3(0, 0.5 + age * 0.6, 0)
					aro.rotate_y(delta * 0.4))
			var corte := _p(n, "caja", SANGRE, Vector3(0, 3.6, 0), Vector3(0.05, 0.05, 0.05), Basis(Vector3.BACK, 0.7), true)
			n.tracks.append(func(age: float, _d: float) -> void:
				corte.scale = Vector3(maxf(0.05, 9.0 * minf(1.0, age * 5.0)), maxf(0.01, 0.16 - age * 0.09), 0.05))
			VfxParticles.add(n, &"dark_smoke", &"oscuridad", 2.0, 2.5, 1.5, true, Vector3(0, 0.5, 0))
		"Ninja": # cortina de humo y sellos de papel en columna
			c = PAPEL
			for j in 28:
				var sello := emblema(rol, color)
				n.add_child(sello)
				n.tracks.append(func(age: float, _d: float) -> void:
					var a := j * 0.9 + age * 4.0
					sello.position = _dir(a) * (1.6 + j * 0.06) + Vector3(0, maxf(0.0, age * 5.0 - j * 0.12), 0)
					sello.rotation = Vector3(0, -a, sin(age * 9.0 + j) * 0.5))
			for j in 4:
				_abre(n, _p(n, "aro", TINTA, Vector3(0, 0.05 + j * 0.04, 0), Vector3.ONE * (1.5 + j * 1.3)), 0.3 + j * 0.1)
			VfxParticles.add(n, &"smoke", &"fisico", 2.4, 2.0, 2.5, true)
		"Arcano": # tres círculos del elemento apilados y prismas que suben
			c = color
			for j in 3:
				var aro := Node3D.new()
				aro.position.y = 0.05 + j * 1.6
				n.add_child(aro)
				_p(aro, "aro", color, Vector3.ZERO, Vector3.ONE * (4.0 - j), Basis.IDENTITY, true)
				for k in 6 - j:
					_p(aro, "caja", color, Vector3.ZERO, Vector3((8.0 - j * 2.0) * 0.86, 0.02, 0.05), Basis(Vector3.UP, PI * k / (6 - j)), true)
				_abre(n, aro, 0.25 + j * 0.12)
				n.tracks.append(func(_age: float, delta: float) -> void: aro.rotate_y(delta * (1.5 - j)))
			for j in 8:
				var pr := emblema(rol, color)
				n.add_child(pr)
				n.tracks.append(func(age: float, _d: float) -> void:
					pr.position = _dir(TAU * j / 8.0 + age) * 2.8 + Vector3(0, age * 3.5, 0))
		"Mentalista": # el aire se curva: ojo enorme, ondas y piedras que quedan flotando
			c = MENTE
			var ojo := emblema(rol, color)
			ojo.position.y = 4.5
			n.add_child(ojo)
			n.tracks.append(func(age: float, _d: float) -> void:
				ojo.scale = Vector3(3.0, 3.0 * maxf(0.03, sin(minf(age * 2.0, PI / 2.0))), 3.0))
			var lente := VfxLib.part(n, &"sphere", VfxLib.mat("distort", {&"mode": 0}), &"gravedad")
			lente.set_meta(&"own_fade", true)
			n.tracks.append(func(age: float, _d: float) -> void:
				lente.scale = Vector3.ONE * maxf(0.1, 9.0 * (1.0 - age * 1.4))
				lente.set_instance_shader_parameter(&"fade", clampf(1.0 - age * 1.4, 0.0, 1.0)))
			for j in 16:
				var p := _dir(j * 2.4) * (1.5 + 0.25 * j)
				var piedra := _p(n, "roca", HIERRO, p, Vector3.ONE * (0.2 + 0.03 * (j % 4)))
				n.tracks.append(func(age: float, _d: float) -> void:
					piedra.position.y = minf(age * 3.0, 1.0 + 0.12 * j))
		_: # el bosque despierta: troncos que se alzan en ronda y copa de hojas
			c = FOLLAJE
			for j in 10:
				var p := _dir(TAU * j / 10.0) * 4.2
				var tronco := _p(n, "poste", CORTEZA, p, Vector3(0.45, 0.01, 0.45))
				var copa := emblema(rol, color)
				n.add_child(copa)
				n.tracks.append(func(age: float, _d: float) -> void:
					var h := 3.6 * clampf(age * 2.0 - j * 0.05, 0.01, 1.0)
					tronco.scale.y = h
					tronco.position.y = h * 0.5
					copa.position = p + Vector3(0, h, 0)
					copa.scale = Vector3.ONE * clampf(age * 1.6, 0.1, 1.6))
			VfxParticles.add(n, &"hojas", &"zarza", 2.0, 4.0, 3.0, true, Vector3(0, 2.0, 0))
	n.glow(c, 5.0, 14.0, Vector3(0, 2.5, 0), 1.8)
	return n

## Lo que cae en la lluvia. Se agrega y libera quien llama.
static func proyectil(rol: String, color: Color) -> VfxNode:
	var n := Firma.nodo(null)
	var giro := Node3D.new()
	n.add_child(giro)
	var eje := Vector3.UP
	var vel := 3.0
	match rol:
		"Guerrero": # peñasco zunchado en hierro
			_p(giro, "roca", TIERRA, Vector3.ZERO, Vector3(1.8, 1.6, 1.7))
			for j in 3:
				_p(giro, "aro", HIERRO, Vector3.ZERO, Vector3.ONE * 0.9, Basis(Vector3(j == 0, j == 1, j == 2), PI / 2.0))
			eje = Vector3(1, 0, 0.4)
			vel = 6.0
		"Asesino": # racimo de hojas negras de punta
			for j in 7:
				var off := Vector3.ZERO if j == 0 else _dir(j * PI / 3.0) * 0.6
				_p(giro, "punta", TINTA, off + Vector3(0, -0.2 * (j % 3), 0), Vector3(0.28, 2.4, 0.08), Basis(Vector3.BACK, PI))
				_p(giro, "punta", SANGRE, off + Vector3(0, -1.0 - 0.2 * (j % 3), 0), Vector3(0.12, 0.8, 0.1), Basis(Vector3.BACK, PI), true)
			vel = 0.6
		"Ninja": # shuriken gigante
			for j in 4:
				var a := PI * 0.5 * j
				_p(giro, "punta", ACERO, _dir(a) * 0.85, Vector3(0.7, 1.5, 0.12), _apunta(_dir(a)))
			_p(giro, "aro", TINTA, Vector3.ZERO, Vector3.ONE * 0.5)
			vel = 18.0
		"Arcano": # cometa de cristal del elemento
			_p(giro, "punta", color, Vector3(0, 1.0, 0), Vector3(1.0, 2.6, 1.0))
			_p(giro, "punta", color, Vector3(0, -0.6, 0), Vector3(1.0, 0.8, 1.0), Basis(Vector3.RIGHT, PI))
			for j in 5:
				_p(giro, "punta", color.lightened(0.4), _dir(j * 1.26) * 0.7, Vector3(0.25, 0.9, 0.25), _apunta(_dir(j * 1.26, 0.8)), true)
		"Mentalista": # monolito arrancado de ningún lado
			_p(giro, "caja", TINTA, Vector3.ZERO, Vector3(0.9, 2.6, 0.45))
			for j in 3:
				_p(giro, "aro", MENTE, Vector3(0, j * 0.8 - 0.8, 0), Vector3.ONE * (1.2 + 0.2 * j), Basis.IDENTITY, true)
			vel = 1.2
		_: # semilla colosal
			_p(giro, "roca", CORTEZA, Vector3.ZERO, Vector3(1.4, 2.0, 1.4))
			_p(giro, "punta", FOLLAJE, Vector3(0, 1.4, 0), Vector3(0.4, 1.0, 0.4))
			for j in 8:
				_p(giro, "punta", AMBAR, _dir(TAU * j / 8.0) * 0.75, Vector3(0.22, 0.6, 0.22), _apunta(_dir(TAU * j / 8.0)))
	n.tracks.append(func(_age: float, delta: float) -> void: giro.rotate(eje.normalized(), vel * delta))
	n.glow(color if rol == "Arcano" else AMBAR, 1.5, 7.0)
	return n

## Golpe en el piso de la lluvia (`R` = radio real).
static func impacto(rol: String, color: Color, pos: Vector3, R: float) -> VfxNode:
	var n := _suelto(Firma.piso(pos, 3.0, 0.4), 1.6)
	match rol:
		"Guerrero":
			for j in 12:
				var a := TAU * j / 12.0
				var losa := _p(n, "prisma", TIERRA, _dir(a) * R * 0.55, Vector3(0.9, 0.6, 0.4), Basis(Vector3.UP, -a))
				n.tracks.append(func(age: float, _d: float) -> void:
					losa.position = _dir(a) * R * (0.55 + age * 0.45) + Vector3(0, maxf(0.0, age * 7.0 - age * age * 11.0), 0))
			VfxParticles.add(n, &"debris", &"fisico", 2.0, R * 0.3, 1.5, true)
		"Asesino":
			for j in 6:
				var p := _dir(j * 2.4) * R * (0.2 + 0.12 * j)
				_p(n, "punta", TINTA, p + Vector3(0, 0.5, 0), Vector3(0.2, 1.5, 0.06), Basis(Vector3.BACK, PI + 0.3 * sin(j)))
				_abre(n, _p(n, "roca", SANGRE, p, Vector3(1.1, 0.05, 1.1)), 0.35)
			VfxParticles.add(n, &"gotas", &"sangre", 2.0, R * 0.4, 1.5, true, Vector3(0, 0.6, 0))
		"Ninja":
			for j in 9:
				var a := j * 2.4
				var largo := R * (0.45 + 0.55 * absf(sin(j * 1.9)))
				_abre(n, _p(n, "punta", TINTA, _dir(a) * largo * 0.5 + Vector3(0, 0.04, 0), Vector3(0.5, largo, 0.05), _apunta(_dir(a))), 0.1)
			VfxParticles.add(n, &"puff", &"fisico", 1.6, R * 0.3, 1.2, true)
		"Arcano":
			for j in 8:
				var a := TAU * j / 8.0
				_abre(n, _p(n, "punta", color, _dir(a) * R * 0.5 + Vector3(0, 0.7, 0), Vector3(0.4, 1.6 + (j % 2), 0.4), _apunta(_dir(a, 1.6))), 0.12)
			var sello := Node3D.new()
			n.add_child(sello)
			_p(sello, "aro", color, Vector3(0, 0.05, 0), Vector3.ONE * R, Basis.IDENTITY, true)
			_p(sello, "aro", color, Vector3(0, 0.05, 0), Vector3.ONE * R * 0.6, Basis.IDENTITY, true)
			_abre(n, sello, 0.2)
		"Mentalista":
			for j in 3:
				var aro := _p(n, "aro", MENTE, Vector3(0, 0.1 + j * 0.5, 0), Vector3.ONE * R, Basis.IDENTITY, true)
				n.tracks.append(func(age: float, _d: float) -> void:
					aro.scale = Vector3.ONE * maxf(0.05, R * (1.0 - age * (1.0 + j * 0.3))))
			_p(n, "caja", TINTA, Vector3(0, 0.6, 0), Vector3(0.9, 2.2, 0.45), Basis(Vector3.BACK, 0.15))
		_:
			for j in 11:
				var a := TAU * j / 11.0
				_abre(n, _p(n, "punta", CORTEZA, _dir(a) * R * 0.45 + Vector3(0, 0.6, 0), Vector3(0.45, 2.0 + 0.8 * (j % 3), 0.45), _apunta(_dir(a, 1.3))), 0.18)
				var h := emblema(rol, color)
				n.add_child(h)
				h.position = _dir(a + 0.3) * R * 0.85 + Vector3(0, 0.3, 0)
				_abre(n, h, 0.45)
			VfxParticles.add(n, &"hojas", &"zarza", 1.6, R * 0.5, 1.2, true)
	n.glow(color, 2.5, R * 2.0, Vector3(0, 1.0, 0), 0.5)
	return n

## Cada descarga de la tormenta.
static func descarga(rol: String, color: Color, pos: Vector3) -> VfxNode:
	var n := _suelto(Firma.piso(pos, 3.0, 0.1), 0.6)
	match rol:
		"Guerrero": # un mandoble que cae y queda clavado
			var espada := Node3D.new()
			n.add_child(espada)
			_p(espada, "caja", ACERO, Vector3(0, 1.1, 0), Vector3(0.22, 1.8, 0.05))
			_p(espada, "punta", ACERO, Vector3(0, 0.05, 0), Vector3(0.3, 0.3, 0.07), Basis(Vector3.BACK, PI))
			_p(espada, "caja", HIERRO, Vector3(0, 2.05, 0), Vector3(0.7, 0.12, 0.12))
			_p(espada, "poste", TIERRA, Vector3(0, 2.4, 0), Vector3(0.12, 0.6, 0.12))
			n.tracks.append(func(age: float, _d: float) -> void:
				espada.position.y = maxf(-0.3, 8.0 - age * 60.0))
			_abre(n, _p(n, "aro", TIERRA, Vector3(0, 0.05, 0), Vector3.ONE * 1.6), 0.3)
		"Asesino": # tajo en cruz
			for side: float in [-1.0, 1.0]:
				var tajo := _p(n, "punta", SANGRE, Vector3(0, 1.0, 0), Vector3(0.08, 2.6, 0.02), Basis(Vector3.BACK, side * 0.9), true)
				n.tracks.append(func(age: float, _d: float) -> void:
					tajo.scale.x = maxf(0.005, 0.2 - age * 0.5))
		"Ninja": # tres kunais que se clavan
			for j in 3:
				var p := _dir(j * 2.1) * 0.6
				var kunai := Node3D.new()
				n.add_child(kunai)
				_p(kunai, "punta", ACERO, Vector3(0, 0.25, 0), Vector3(0.16, 0.6, 0.05), Basis(Vector3.BACK, PI))
				_p(kunai, "aro", TINTA, Vector3(0, 0.75, 0), Vector3.ONE * 0.12, Basis(Vector3.RIGHT, PI / 2.0))
				_p(kunai, "caja", PAPEL, Vector3(0.14, 0.62, 0), Vector3(0.14, 0.34, 0.01))
				n.tracks.append(func(age: float, _d: float) -> void:
					kunai.position = p + Vector3(0, maxf(0.0, 7.0 - age * 55.0 - j), 0))
		"Arcano": # columna quebrada del elemento
			var y := 0.0
			var x := Vector3.ZERO
			for j in 6:
				var next := Vector3(sin(j * 7.3 + pos.x) * 0.5, 0, cos(j * 5.1 + pos.z) * 0.5)
				var a := x + Vector3(0, y, 0)
				var b := next + Vector3(0, y + 1.6, 0)
				_p(n, "poste", color, (a + b) * 0.5, Vector3(0.2, a.distance_to(b), 0.2), _apunta(b - a), true)
				x = next
				y += 1.6
		"Mentalista": # un punto que traga hacia adentro
			var bola := _p(n, "roca", TINTA, Vector3(0, 1.1, 0), Vector3.ONE * 1.2)
			var aro := _p(n, "aro", MENTE, Vector3(0, 1.1, 0), Vector3.ONE * 2.0, Basis(Vector3.RIGHT, 1.2), true)
			n.tracks.append(func(age: float, _d: float) -> void:
				bola.scale = Vector3.ONE * maxf(0.02, 1.2 - age * 2.6)
				aro.scale = Vector3.ONE * maxf(0.05, 2.0 - age * 4.0))
		_: # una púa de raíz que sale del suelo
			for j in 3:
				var pua := _p(n, "punta", CORTEZA, _dir(j * 2.1) * 0.35, Vector3(0.3, 0.01, 0.3), _apunta(_dir(j * 2.1, 3.0)))
				var base := pua.basis
				n.tracks.append(func(age: float, _d: float) -> void:
					var h := maxf(0.01, (2.4 - j * 0.5) * clampf(age * 9.0, 0.0, 1.0))
					pua.basis = base * Basis.from_scale(Vector3(1, h / 0.01, 1))
					pua.position.y = h * 0.4)
	n.glow(color, 1.4, 5.0, Vector3(0, 1.2, 0), 0.4)
	return n

## Onda que arrasa (tormenta y aura de la forma). Nace en el nodo y llega al radio real.
static func onda(rol: String, color: Color, pos: Vector3, R: float) -> VfxNode:
	var grande := R > 6.0
	var n := _suelto(Firma.piso(pos, 4.0, 0.1), 0.6 if grande else 0.4)
	var cant := 24 if grande else 8
	for j in cant:
		var a := TAU * j / cant
		var pieza := emblema(rol, color)
		n.add_child(pieza)
		pieza.scale = Vector3.ONE * (1.0 if grande else 0.3)
		# Cada clase barre distinto: rodando, de punta, girando, subiendo, en doble sentido o zigzag.
		var k := CLASES.find(rol)
		n.tracks.append(func(age: float, _d: float) -> void:
			var t := clampf(age / (0.45 if grande else 0.3), 0.0, 1.0)
			var ang := a + (t * (2.0 if j % 2 else -2.0) if k == 4 else (t * 1.6 if k == 3 else 0.0))
			var alto: float = [0.5, 0.2, 0.9, t * 2.5, 1.0, 0.3 + absf(sin(t * 9.0 + j)) * 0.6][k]
			pieza.position = _dir(ang) * R * t + Vector3(0, alto, 0)
			pieza.basis = (_apunta(_dir(ang)) if k == 1 else Basis(Vector3.UP, -ang + (age * 14.0 if k == 2 else 0.0))).scaled(Vector3.ONE * (1.0 if grande else 0.3)))
	_abre(n, _p(n, "aro", color if rol == "Arcano" else [TIERRA, SANGRE, TINTA, color, MENTE, FOLLAJE][CLASES.find(rol)], Vector3(0, 0.08, 0), Vector3.ONE * R, Basis.IDENTITY, rol in ["Arcano", "Mentalista"]), 0.3)
	return n

## Techo de la tormenta: los emblemas de la clase girando en tres ronda altas.
static func techo(rol: String, color: Color, R: float) -> VfxNode:
	var n := Firma.nodo(null, 1.0)
	for ronda in 3:
		var aro := Node3D.new()
		aro.position.y = 9.0 + ronda * 1.4
		n.add_child(aro)
		var cant := 14 - ronda * 4
		for j in cant:
			var e := emblema(rol, color)
			aro.add_child(e)
			var d := _dir(TAU * j / cant)
			e.position = d * R * (0.75 - ronda * 0.24)
			e.basis = (Basis(Vector3.BACK, PI) * Basis(Vector3.UP, atan2(d.x, d.z))).scaled(Vector3.ONE * 1.7)
		var v := 0.25 + 0.2 * ronda * (-1.0 if ronda == 1 else 1.0)
		n.tracks.append(func(_age: float, delta: float) -> void: aro.rotate_y(v * delta))
		_abre(n, aro, 0.6)
	return n

## Forma: la comitiva a la espalda y a los pies (nunca delante de la vista). Hija del cuerpo.
static func forma(rol: String, color: Color) -> VfxNode:
	var n := Firma.nodo(null, 0.6)
	var alas := Node3D.new()
	n.add_child(alas)
	for side: float in [-1.0, 1.0]:
		for j in 4:
			var e := emblema(rol, color)
			alas.add_child(e)
			var base := Vector3(side * (0.55 + 0.32 * j), 1.35 + [0.2, 0.0, -0.1][mini(j, 2)] - 0.08 * j, 0.55 + 0.08 * j)
			e.position = base
			var inclina := -side * (0.35 + 0.3 * j)
			e.basis = Basis(Vector3.BACK, inclina).scaled(Vector3.ONE * (0.75 - 0.08 * j))
			n.tracks.append(func(age: float, _d: float) -> void:
				e.position = base + Vector3(0, sin(age * 3.0 + j * 0.8) * 0.07, 0))
	_p(n, "aro", color if rol == "Arcano" else [AMBAR, SANGRE, PAPEL, color, MENTE, FOLLAJE][CLASES.find(rol)], Vector3(0, 0.05, 0), Vector3.ONE * 1.5, Basis.IDENTITY, true)
	n.tracks.append(func(_age: float, _d: float) -> void:
		if not n.is_inside_tree():
			return
		var cam := n.get_viewport().get_camera_3d()
		if cam:
			var f := -cam.global_basis.z
			alas.global_rotation.y = atan2(-f.x, -f.z))
	n.glow(color, 2.0, 8.0, Vector3(0, 1.4, 0.5))
	return n

## Cortejo del dragón: los emblemas de la clase orbitando su lomo.
static func cortejo(rol: String, color: Color) -> VfxNode:
	var n := Firma.nodo(null, 0.6)
	var aro := Node3D.new()
	n.add_child(aro)
	for j in 6:
		var e := emblema(rol, color)
		aro.add_child(e)
		e.position = _dir(TAU * j / 6.0) * 2.6 + Vector3(0, 0.8 + 0.4 * sin(j * 2.0), 0)
	n.tracks.append(func(_age: float, delta: float) -> void: aro.rotate_y(1.3 * delta))
	return n
