class_name Firma
extends RefCounted
## Una firma visual por técnica de clase: despacho al archivo de cada clase y piezas de bajo nivel.
## Los archivos de clase exponen funciones estáticas; `null`, `{}` o huella "" = todavía sin firma (se usa lo viejo).

const CLASES := {
	"Guerrero": "res://src/magic/vfx/tecnicas/guerrero.gd", "Asesino": "res://src/magic/vfx/tecnicas/asesino.gd",
	"Ninja": "res://src/magic/vfx/tecnicas/ninja.gd", "Arcano": "res://src/magic/vfx/tecnicas/arcano.gd",
	"Mentalista": "res://src/magic/vfx/tecnicas/mentalista.gd", "Druida": "res://src/magic/vfx/tecnicas/druida.gd"}

static var _mallas := {}

static func _clase(spec: SpellSpec) -> GDScript:
	if spec == null or spec.basic or not CLASES.has(spec.role):
		return null
	return load(CLASES[spec.role]) as GDScript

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
	var out: Variant = _llamar(&"gesto", spec)
	return out if out is Dictionary else {}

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
