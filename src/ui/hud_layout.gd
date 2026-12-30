class_name HudLayout
extends RefCounted
## Bloques del HUD que se pueden mover y escalar. Se guarda el corrimiento como fracción de la pantalla,
## así sirve en cualquier resolución y escala de interfaz.
## anchor: punto de la pantalla del que cuelga el bloque. rect: lugar original, relativo a ese punto.

const EXTRA := [&"barra_2", &"barra_3", &"barra_4", &"barra_5"]
const BLOCKS := {
	&"barra_2": {"name": "B2", "anchor": Vector2(0, 0.5), "rect": Rect2(12, -244, 62, 432)},
	&"barra_3": {"name": "B3", "anchor": Vector2(0, 0.5), "rect": Rect2(80, -244, 62, 432)},
	&"barra_4": {"name": "B4", "anchor": Vector2(1, 0.5), "rect": Rect2(-142, -244, 62, 432)},
	&"barra_5": {"name": "B5", "anchor": Vector2(1, 0.5), "rect": Rect2(-74, -244, 62, 432)},
	&"vitales": {"name": "Vida y recurso", "anchor": Vector2(0, 1), "rect": Rect2(44, -310, 500, 266)},
	&"tecnicas": {"name": "Técnicas", "anchor": Vector2(0.5, 1), "rect": Rect2(-300, -130, 680, 100)},
	&"radar": {"name": "Radar", "anchor": Vector2(1, 1), "rect": Rect2(-280, -280, 250, 250)},
	&"mision": {"name": "Misión", "anchor": Vector2(1, 0.5), "rect": Rect2(-572, -110, 400, 180)},
	&"brujula": {"name": "Brújula", "anchor": Vector2(0.5, 0), "rect": Rect2(-380, 18, 760, 76)},
}
const MIN_SCALE := 0.6
const MAX_SCALE := 1.6

## {offset: Vector2, scale: float}; un valor roto en el cfg vuelve al original.
static func saved(id: StringName) -> Dictionary:
	var all: Dictionary = SettingsService.get_value(&"gameplay", &"hud_layout")
	var v: Variant = all.get(String(id))
	var out := {"offset": Vector2.ZERO, "scale": 1.0}
	if v is Dictionary:
		var at: Variant = v.get("offset")
		if at is Vector2 and (at as Vector2).is_finite():
			out.offset = (at as Vector2).clamp(-Vector2.ONE, Vector2.ONE)
		var s: Variant = v.get("scale")
		if s is float and is_finite(s):
			out.scale = clampf(s, MIN_SCALE, MAX_SCALE)
	return out

static func store(id: StringName, offset: Vector2, scale_: float) -> void:
	var all: Dictionary = (SettingsService.get_value(&"gameplay", &"hud_layout") as Dictionary).duplicate(true)
	all[String(id)] = {"offset": offset, "scale": clampf(scale_, MIN_SCALE, MAX_SCALE), "horizontal": horizontal(id)}
	SettingsService.set_value(&"gameplay", &"hud_layout", all)

static func horizontal(id: StringName) -> bool:
	var all: Dictionary = SettingsService.get_value(&"gameplay", &"hud_layout")
	var v: Variant = all.get(String(id))
	return v is Dictionary and v.get("horizontal", false) == true

static func rotate_bar(id: StringName, screen: Vector2) -> void:
	var all: Dictionary = SettingsService.get_value(&"gameplay", &"hud_layout").duplicate(true)
	var state := saved(id)
	var center := rect(id, screen, inside(id,screen,state.offset,state.scale),state.scale).get_center()
	state["horizontal"] = not horizontal(id)
	state.offset = (center - (BLOCKS[id].anchor as Vector2) * screen - (BLOCKS[id].rect as Rect2).get_center() * state.scale) / screen
	all[String(id)] = state
	SettingsService.set_value(&"gameplay", &"hud_layout", all)

static func reset() -> void:
	SettingsService.set_value(&"gameplay", &"hud_layout", {})

## Dónde queda el bloque en una pantalla de ese tamaño.
static func rect(id: StringName, screen: Vector2, offset: Vector2, scale_: float) -> Rect2:
	var b: Dictionary = BLOCKS[id]
	var r: Rect2 = b.rect
	if id in EXTRA and horizontal(id):
		r = Rect2(r.get_center() - Vector2(204, 36), Vector2(408, 72))
	return Rect2((b.anchor as Vector2) * screen + r.position * scale_ + offset * screen, r.size * scale_)

## Corrimiento que deja el bloque entero dentro de la pantalla.
static func inside(id: StringName, screen: Vector2, offset: Vector2, scale_: float) -> Vector2:
	var r := rect(id, screen, offset, scale_)
	var fixed := r.position.clamp(Vector2.ZERO, (screen - r.size).max(Vector2.ZERO))
	return offset + (fixed - r.position) / screen

## `holder` ocupa toda la pantalla y adentro el bloque está en su lugar original.
static func apply(holder: Control, id: StringName, screen: Vector2) -> void:
	if screen.x <= 0.0 or screen.y <= 0.0:
		return
	var s := saved(id)
	holder.size = screen
	holder.pivot_offset = (BLOCKS[id].anchor as Vector2) * screen
	holder.scale = Vector2.ONE * float(s.scale)
	holder.position = inside(id, screen, s.offset, s.scale) * screen
