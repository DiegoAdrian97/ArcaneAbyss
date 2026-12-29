class_name Firma
extends RefCounted
## Una firma visual por técnica de clase: despacho al archivo de cada clase y piezas de bajo nivel.
## Los archivos de clase exponen funciones estáticas; `null`, `{}` o huella "" = todavía sin firma (se usa lo viejo).

const CLASES := {
	"Guerrero": "res://src/magic/vfx/tecnicas/guerrero.gd", "Asesino": "res://src/magic/vfx/tecnicas/asesino.gd",
	"Ninja": "res://src/magic/vfx/tecnicas/ninja.gd", "Arcano": "res://src/magic/vfx/tecnicas/arcano.gd",
	"Mentalista": "res://src/magic/vfx/tecnicas/mentalista.gd", "Druida": "res://src/magic/vfx/tecnicas/druida.gd"}

## Gesto de Blender (tools/arte/brazos_anim.py) que usa cada técnica, por índice: las que se mueven igual lo comparten.
const GESTOS_CLIP := {
	"Guerrero": ["gue", "tajo pisoton alzar hender torbellino reves embate muralla pomo torbellino arrastre martillo muralla hender picas hender rugido alzar mazazo clavar barrido rugido alzar quebranta reves tajo embate ultima juicio avalancha"],
	"Asesino": ["ase", "corte gemelas robar estocada deguello rasante abanico mordida salpicar canto estocada curva pacto pua misericordia retirada dardo robar nube mordida cruz arrojar robar bajo ascendente tajo_viuda gemelas estocada bajo contrato"],
	"Ninja": ["nin", "shuriken humo voleo oculta sembrar shuriken sellos soplo seda hilo voleo sellos palma estoque red aguja niebla torsion torsion circulo disco ceniza minar danza sembrar voleo luna soplo ejecucion cadenas"],
	"Arcano": ["arc", "orbe arco egida torrente cataclismo orbe enlace barrera haz estallido orbe arco egida torrente cataclismo orbe_zurdo enlace barrera haz estallido orbe_zurdo arco barrera torrente estallido orbe_zurdo enlace firmamento haz supernova"],
	"Mentalista": ["men", "pulso suspender eco blindaje pozo pulso mirada onda espejo aplastar pulso mirada eco blindaje pozo pulso_zurdo suspender onda espejo aplastar pulso_zurdo suspender eco blindaje pozo pulso_zurdo mirada onda espejo cielo"],
	"Druida": ["dru", "semilla brote corteza raiz bramido aguijon brote piel zarzal bramido semilla purificar manto claro llamada aguijon brote piel zarzal garra semilla renacer corteza prado llamada semilla renacer guardian prision furia"],
}

static var _nombres := {}

## Clip de la biblioteca para esa técnica ("" si no tiene firma). La carga es el mismo nombre + "__carga".
static func clip(spec: SpellSpec) -> StringName:
	var i := indice(spec) if spec and GESTOS_CLIP.has(spec.role) and not spec.basic else -1
	if i < 0:
		return &""
	if not _nombres.has(spec.role):
		_nombres[spec.role] = (GESTOS_CLIP[spec.role][1] as String).split(" ")
	return StringName("tec__%s_%s" % [GESTOS_CLIP[spec.role][0], _nombres[spec.role][i]])

static var _mallas := {}
static var _scripts := {}
static var _gestos := {}

## Segundos hasta el contacto y de acompañamiento. El último tramo es visual,
## nunca impone un segundo bloqueo al jugador. No depende de la recarga del equipo.
const TIEMPOS := {
	"slash": Vector2(0.116, 0.235), "quake": Vector2(0.184, 0.344), "guard": Vector2(0.084, 0.27),
	"stun": Vector2(0.165, 0.32), "ring": Vector2(0.15, 0.38),
	"cut": Vector2(0.083, 0.185), "ricochet": Vector2(0.098, 0.205), "fang": Vector2(0.11, 0.24),
	"toxin": Vector2(0.124, 0.238), "execute": Vector2(0.146, 0.28),
	"star": Vector2(0.091, 0.21), "veil": Vector2(0.086, 0.248), "bomb": Vector2(0.115, 0.265),
	"ambush": Vector2(0.098, 0.234), "trap": Vector2(0.148, 0.284),
	"orb": Vector2(0.124, 0.275), "chain": Vector2(0.136, 0.282), "ward": Vector2(0.094, 0.29),
	"stream": Vector2(0.128, 0.32), "nova": Vector2(0.204, 0.402),
	"pulse": Vector2(0.11, 0.24), "mind": Vector2(0.138, 0.306), "echo": Vector2(0.15, 0.315),
	"mindguard": Vector2(0.088, 0.29), "collapse": Vector2(0.186, 0.378),
	"seed": Vector2(0.12, 0.25), "bloom": Vector2(0.111, 0.31), "bark": Vector2(0.094, 0.267),
	"grove": Vector2(0.169, 0.362), "roar": Vector2(0.146, 0.31)
}

static func ritmo(spec: SpellSpec) -> Vector2:
	var timing: Vector2 = TIEMPOS.get(spec.technique, Vector2(0.14, 0.3))
	if spec.effect in ["rush", "escape", "rescue"]:
		return Vector2(0.075, 0.215)
	var i := indice(spec)
	if i >= 0:
		var base := float(SpellFactory.Kit.row(spec.role, i)[4])
		var cooldown := float(SpellFactory.Kit.SKILLS[spec.role][i][3])
		timing *= clampf(pow(cooldown / base, 0.16), 0.90, 1.15)
	return timing

static func _clase(spec: SpellSpec) -> GDScript:
	if spec == null or spec.basic or not CLASES.has(spec.role):
		return null
	if not _scripts.has(spec.role):
		_scripts[spec.role] = load(CLASES[spec.role]) as GDScript
	return _scripts[spec.role]

static func indice(spec: SpellSpec) -> int:
	return SpellFactory.Kit.index(spec.role, spec.key)

static func _llamar(funcion: StringName, spec: SpellSpec, args: Array = []) -> Variant:
	var c := _clase(spec)
	if c == null:
		return null
	var i := indice(spec)
	if i < 0:
		return null
	return c.callv(funcion, [i, spec] + args)

static func tiene(spec: SpellSpec) -> bool:
	var c := _clase(spec)
	var i := indice(spec) if c else -1
	return i >= 0 and String(c.call(&"huella", i)) != ""

# ---------------- despacho ----------------

static func gesto(spec: SpellSpec) -> Dictionary:
	if spec == null or spec.basic:
		return {}
	if _gestos.has(spec.key):
		return _gestos[spec.key]
	var out: Variant = _llamar(&"gesto", spec)
	if not out is Dictionary or out.is_empty():
		return {}
	# Mantener los fotogramas propios de cada técnica y ubicar el remate
	# exactamente en el instante en que CombatController libera el hechizo.
	var timing := ritmo(spec)
	var contact := timing.x / (timing.x + timing.y)
	var keys: Array = out.golpe
	keys[1][0] = contact * 0.4
	keys[2][0] = contact
	keys[3][0] = lerpf(contact, 1.0, 0.42)
	# No inclinar una espada o soltar el escudo al sostener el canal.
	out.contacto = contact
	_gestos[spec.key] = out
	return out

## Queda como hijo de `ancla` (mano, arma, pie o escudo que de verdad pega). La libera quien llama.
static func carga(spec: SpellSpec, ancla: Node3D) -> VfxNode:
	var n := _llamar(&"carga", spec, [ancla]) as VfxNode
	if n and not n.get_parent():
		ancla.add_child(n)
	return n

static func salida(spec: SpellSpec, desde: Vector3, dir: Vector3) -> VfxNode:
	return _llamar(&"salida", spec, [desde, dir]) as VfxNode

static func proyectil(spec: SpellSpec) -> VfxNode:
	return _llamar(&"proyectil", spec) as VfxNode

static func impacto(spec: SpellSpec, pos: Vector3, normal: Vector3) -> VfxNode:
	return _llamar(&"impacto", spec, [pos, normal]) as VfxNode

static func estallido(spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	return _llamar(&"estallido", spec, [pos, radio]) as VfxNode

static func zona(spec: SpellSpec) -> VfxNode:
	return _llamar(&"zona", spec) as VfxNode

static func pulso(spec: SpellSpec, pos: Vector3, radio: float) -> VfxNode:
	return _llamar(&"pulso", spec, [pos, radio]) as VfxNode

static func escudo(spec: SpellSpec) -> VfxNode:
	return _llamar(&"escudo", spec) as VfxNode

static func golpe_escudo(spec: SpellSpec, pos: Vector3) -> VfxNode:
	return _llamar(&"golpe_escudo", spec, [pos]) as VfxNode

static func rotura(spec: SpellSpec, pos: Vector3) -> VfxNode:
	return _llamar(&"rotura", spec, [pos]) as VfxNode

static func rayo(spec: SpellSpec, desde: Vector3, hasta: Vector3) -> VfxNode:
	return _llamar(&"rayo", spec, [desde, hasta]) as VfxNode

## Rayo sostenido. El nodo lleva la meta "extremos": Callable(desde, hasta).
static func haz(spec: SpellSpec) -> VfxNode:
	return _llamar(&"haz", spec) as VfxNode

## Durante la carga: compila los materiales de la clase.
static func precalentar(spec: SpellSpec, parent: Node3D) -> void:
	var c := _clase(spec)
	if c == null:
		return
	for m: Material in c.call(&"materiales"):
		VfxLib.part(parent, &"quad", m)

# ---------------- piezas de bajo nivel ----------------

## Efecto de un disparo colgado del mundo en `pos`, que se libera solo a los `vida` segundos.
static func nuevo(spec: SpellSpec, pos: Vector3, vida: float, desvanece := 0.25) -> VfxNode:
	var n := VfxNode.new(vida)
	n.fade_time = minf(desvanece, vida)
	n.mine = spec != null and spec.mine
	SpellVfx.effects_root().add_child(n)
	n.global_position = pos
	VfxLib.track(n)
	return n

## Nodo persistente (zona, escudo, proyectil, carga): lo agrega y libera quien llama.
static func nodo(spec: SpellSpec, desvanece := 0.3) -> VfxNode:
	var n := VfxNode.new()
	n.fade_time = desvanece
	n.mine = spec != null and spec.mine
	return n

## Para un gancho que en esta técnica no tiene que dibujar nada (y tampoco caer en lo viejo).
static func nada(spec: SpellSpec, pos: Vector3) -> VfxNode:
	return nuevo(spec, pos, 0.05, 0.01)

## Malla armada una sola vez y compartida.
static func malla(clave: String, armar: Callable) -> Mesh:
	if not _mallas.has(clave):
		_mallas[clave] = armar.call()
	return _mallas[clave]

## `params` = uniforms de instancia.
static func pieza(parent: Node3D, mesh: Mesh, material: Material, xform := Transform3D.IDENTITY, params := {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.transform = xform
	for k: StringName in params:
		mi.set_instance_shader_parameter(k, params[k])
	parent.add_child(mi)
	return mi

## Punto del piso bajo `pos`; si no hay piso cerca, `pos` bajado `caida`.
static func piso(pos: Vector3, alcance := 3.0, caida := 1.4) -> Vector3:
	var y := SpellVfx.floor_y(pos, alcance)
	return Vector3(pos.x, pos.y - caida if is_nan(y) else y, pos.z)

## Base con -Z mirando a `dir`, sin inclinación.
static func rumbo(dir: Vector3) -> Basis:
	var f := Vector3(dir.x, 0.0, dir.z)
	return Basis.looking_at(f.normalized()) if f.length_squared() > 0.0001 else Basis.IDENTITY

## 0..1 de sobrecarga de un nodo de carga.
static func carga_de(n: Node) -> float:
	return float(n.get_meta(&"carga", 0.0))

## Gesto de una técnica. Coordenadas de la mano DERECHA (se espejan solas para "l" y "escudo"):
## prep/remate/sigue = [posición, rotación en grados]; lado: "r", "l", "ambas", "pie", "escudo".
## cuerpo = giro del torso en tercera persona (radianes).
static func armar_gesto(lado: String, prep: Array, remate: Array, sigue: Array, cuerpo := Vector3.ZERO, dedos: StringName = &"agarre") -> Dictionary:
	var vuelta := [1.0, "inout", null, null]
	return {"lado": lado, "cuerpo": cuerpo,
		"carga": [[0.0, "out", null, null], [1.0, "out", prep[0], prep[1], dedos]],
		"golpe": [[0.0, "out", null, null], [0.14, "inout", prep[0], prep[1], dedos], [0.36, "out", remate[0], remate[1], dedos],
			[0.66, "inout", sigue[0], sigue[1], dedos], vuelta]}

static func espejar(keys: Array) -> Array:
	return keys.map(func(k: Array) -> Array:
		var out := k.duplicate()
		if out[2] != null:
			out[2] = (out[2] as Vector3) * Vector3(-1, 1, 1)
		if out[3] != null:
			out[3] = (out[3] as Vector3) * Vector3(1, -1, -1)
		return out)
