extends Control
## Árbol de técnicas como constelación: lienzo con cámara propia (arrastre, rueda, inercia) y tres ramas
## (tronco común y una por especialización). El dibujo de cada clase va detrás.

signal picked(i: int)

const Kit := preload("res://src/magic/class_kit.gd")
const ZOOM_MIN := 0.5
const ZOOM_MAX := 1.8
## Caja que ocupa un nodo con su nombre: dos cajas nunca se pisan.
const BOX := Vector2(130, 130)
const CATS: Array = [[&"dano", "Daño"], [&"movilidad", "Movilidad"], [&"defensa", "Defensa"], [&"curacion", "Curación"], [&"control", "Control"]]
## Materia de cada clase: color, modo del fondo, frase y dificultad (1 a 3).
const CLASES := {
	"Guerrero": {"color": Color("e0702f"), "modo": 0, "tronco": "Oficio de armas", "frase": "Primero el golpe. Las preguntas, si queda alguien.", "dificultad": 1},
	"Asesino": {"color": Color("9fc43a"), "modo": 1, "tronco": "El contrato", "frase": "Entrás, cobrás y te vas antes de que griten.", "dificultad": 2},
	"Ninja": {"color": Color("b7c6d9"), "modo": 2, "tronco": "Camino velado", "frase": "El que te vio venir se equivocó de sombra.", "dificultad": 3},
	"Arcano": {"color": Color("5f96e8"), "modo": 3, "tronco": "Ciencia de las esferas", "frase": "Cada elemento prepara el que sigue.", "dificultad": 2},
	"Mentalista": {"color": Color("d98aa6"), "modo": 4, "tronco": "La voluntad", "frase": "No hace falta tocarlos. Alcanza con que duden.", "dificultad": 3},
	"Druida": {"color": Color("6fbf78"), "modo": 5, "tronco": "Tronco antiguo", "frase": "La raíz aguanta. Vos también.", "dificultad": 2},
}
## Qué efectos tiran para cada rama.
const PATH_LIKES := {
	"Berserker": ["bleed", "finish", "wound", "push"], "Centinela": ["guard", "heavy", "stun", "slow", "mark", "fear"],
	"Destripador": ["bleed", "wound", "finish", "bounce", "rush"], "Alquimista oscuro": ["poison", "venom", "drain", "mark", "slow"],
	"Sombra": ["hide", "ambush", "finish", "rush"], "Maestro de ilusiones": ["heavy", "mark", "slow", "push", "stun"],
	"Piromante": ["burn", "fuego"], "Criomante": ["hielo", "slow"],
	"Dominador": ["illusion", "stun", "mark"], "Gravitatorio": ["lift", "pull", "push"],
	"Curación y Soporte": ["heal", "vigor", "cleanse", "regen", "rescue", "group"], "Tanque": ["heavy", "thorns", "stun", "push"],
}

var role := ""
var character: CharacterState
var selected := 0
var zoom := 1.0
## Posición en pantalla del origen del lienzo.
var pan := Vector2.ZERO
var highlight: Array = []
var bounds := Rect2()
var data: Dictionary = {}
var world := Control.new()
var _art := Control.new()
var _bg := ColorRect.new()
var _nodes: Array[TechNode] = []
var _match: Array[bool] = []
var _dragging := false
var _speed := Vector2.ZERO
var _goal := Vector2.INF
var _need_center := true
var _time := 0.0
## Técnicas recién desbloqueadas: se encienden una vez.
var _fresh: Array = []
var _fresh_time := 0.0

# --- Datos (estáticos: los usan también las pruebas y la elección de clase) ---

static func color_of(role_name: String) -> Color:
	return CLASES.get(role_name, {}).get("color", UiKit.BRASS)

static func categories(role_name: String, i: int) -> Array:
	var skill: Array = Kit.SKILLS[role_name][i]
	var tech := String(Kit.row(role_name, i)[6])
	var effect := String(skill[4])
	var out: Array = []
	var heals: bool = effect in ["heal", "cleanse", "regen", "rescue", "group", "drain"] or tech in ["bloom", "fang"]
	var shields: bool = tech in ["guard", "bark", "ward", "mindguard"] or effect in ["heavy", "thorns"]
	var moves: bool = effect in ["rush", "escape", "hide"] or (role_name == "Ninja" and i in [6, 16])
	if not (tech in ["guard", "bloom", "bark", "ward", "mindguard", "veil"] or effect in ["rush", "escape", "hide"]):
		out.append(&"dano")
	if moves:
		out.append(&"movilidad")
	if shields:
		out.append(&"defensa")
	if heals:
		out.append(&"curacion")
	if effect in ["stun", "slow", "push", "pull", "lift", "illusion", "fear", "mark"] or tech in ["roar", "trap", "collapse"]:
		out.append(&"control")
	return out

## La función que mejor define a la técnica: decide la forma del marco.
static func kind(role_name: String, i: int) -> StringName:
	var cats := categories(role_name, i)
	for c: StringName in [&"curacion", &"movilidad", &"defensa", &"control", &"dano"]:
		if c in cats:
			return c
	return &"dano"

## [tronco, rama A, rama B] con los índices de las 30 técnicas.
static func branches(role_name: String) -> Array:
	var paths: Array = Kit.PATHS[role_name]
	var out: Array = [[], [], []]
	for i in Kit.LEVELS.size():
		var skill: Array = Kit.SKILLS[role_name][i]
		var scores: Array = []
		for p in 2:
			var score := 0
			if i in Kit.GUIDE[paths[p]][2]:
				score += 10
			var likes: Array = PATH_LIKES[paths[p]]
			if String(skill[4]) in likes or String(skill[2]) in likes:
				score += 1
			scores.append(score)
		var best := 0
		if scores[0] > 0 or scores[1] > 0:
			best = 1 if scores[0] > scores[1] else 2
			if scores[0] == scores[1]:
				best = 1 + i % 2
			# Una rama llena deja el resto en el tronco.
			if scores[best - 1] < 10 and out[best].size() >= 10:
				best = 0
		out[best].append(i)
	return out

static func node_size(role_name: String, i: int) -> float:
	for path: String in Kit.PATHS[role_name]:
		if i in Kit.GUIDE[path][2]:
			return 84.0
	if Kit.LEVELS[i] >= 45:
		return 76.0
	return 60.0 if i >= 5 and Kit.LEVELS[i] < 20 else 68.0

## Posiciones (centro) y de qué nodo cuelga cada uno (-1 = la raíz, en el origen).
static func layout(role_name: String) -> Dictionary:
	var pos := PackedVector2Array()
	pos.resize(Kit.LEVELS.size())
	var parent := PackedInt32Array()
	parent.resize(pos.size())
	var branch := PackedInt32Array()
	branch.resize(pos.size())
	var groups := branches(role_name)
	var angles := [-PI / 2.0, PI * 0.94, PI * 0.06]
	for b in 3:
		var list: Array = groups[b]
		var dir := Vector2.from_angle(angles[b])
		var side := dir.orthogonal()
		var lanes := 5 if b == 0 and list.size() > 12 else (4 if b == 0 else 3)
		var step := 34.0 if lanes == 5 else (42.0 if lanes == 4 else 54.0)
		for n in list.size():
			var i: int = list[n]
			var lane := (n % lanes - (lanes - 1) / 2.0) * 136.0
			var wob := Vector2(sin(i * 2.3 + b) * 12.0, cos(i * 1.7) * 10.0)
			pos[i] = dir * (180.0 + n * step) + side * (lane + sin(n * 0.7 + b) * 26.0) + wob
			branch[i] = b
			parent[i] = list[n - lanes] if n >= lanes else (list[0] if n > 0 else -1)
	# Separa las cajas que se pisen, empujando por el eje que menos cuesta.
	for pass_n in 200:
		var moved := false
		for a in pos.size():
			for c in range(a + 1, pos.size()):
				var d := pos[c] - pos[a]
				var over := BOX - d.abs()
				if over.x <= 0.0 or over.y <= 0.0:
					continue
				moved = true
				var push := Vector2((over.x + 1.0) * (1.0 if d.x >= 0 else -1.0), 0) if over.x < over.y else Vector2(0, (over.y + 1.0) * (1.0 if d.y >= 0 else -1.0))
				pos[a] -= push * 0.5
				pos[c] += push * 0.5
			if absf(pos[a].x) < 100.0 and absf(pos[a].y) < 100.0: # el hueco de la raíz
				pos[a] = pos[a].normalized() * 145.0 if pos[a] != Vector2.ZERO else Vector2(0, -145)
				moved = true
		if not moved:
			break
	return {"pos": pos, "parent": parent, "branch": branch}

static func next_unlocks(level: int) -> Array:
	for i in Kit.LEVELS.size():
		if Kit.LEVELS[i] > level:
			return range(Kit.LEVELS.size()).filter(func(n: int) -> bool: return Kit.LEVELS[n] == Kit.LEVELS[i])
	return []

# --- Armado ---

func _init(c: CharacterState = null, fresh: Array = []) -> void:
	clip_contents = true
	focus_mode = FOCUS_NONE
	process_mode = Node.PROCESS_MODE_ALWAYS
	size_flags_horizontal = SIZE_EXPAND_FILL
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(640, 380)
	if c:
		build(c, fresh)

func build(c: CharacterState, fresh: Array = []) -> void:
	character = c
	role = c.hero_class
	_fresh = fresh
	data = layout(role)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/ui/constelacion.gdshader")
	mat.set_shader_parameter(&"modo", CLASES[role].modo)
	mat.set_shader_parameter(&"tinte", color_of(role))
	_bg.material = mat
	_bg.mouse_filter = MOUSE_FILTER_IGNORE
	_bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(_bg)
	_art.mouse_filter = MOUSE_FILTER_IGNORE
	_art.draw.connect(_draw_art)
	add_child(_art)
	world.name = "Arbol"
	world.mouse_filter = MOUSE_FILTER_IGNORE
	world.draw.connect(_draw_links)
	add_child(world)
	bounds = Rect2(Vector2.ZERO, Vector2.ZERO)
	var next := next_unlocks(c.level)
	for i in Kit.LEVELS.size():
		var n := TechNode.new()
		n.tree_ = self
		n.i = i
		n.key = Kit.key(role, i)
		n.is_next = i in next
		n.px = node_size(role, i)
		n.name = "h_" + String(n.key).replace(".", "_")
		n.flat = true
		for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled", &"hover_pressed"]:
			n.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		n.size = Vector2(n.px, n.px)
		n.position = data.pos[i] - n.size / 2.0
		n.tooltip_text = "%s · Nivel %d" % [Kit.title(role, i), Kit.LEVELS[i]]
		n.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		n.pressed.connect(pick.bind(i))
		n.focus_entered.connect(func() -> void:
			pick(i)
			reveal(i))
		n.mouse_entered.connect(n.queue_redraw)
		n.mouse_exited.connect(n.queue_redraw)
		var label := UiKit.label(Kit.title(role, i), UiKit.SMALL - 4, UiKit.BONE if Kit.allowed(c, n.key) else UiKit.ASH)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override(&"font_outline_color", UiKit.OBSIDIAN)
		label.add_theme_constant_override(&"outline_size", 8)
		label.add_theme_constant_override(&"line_spacing", -4)
		label.position = Vector2((n.px - 126.0) / 2.0, n.px - 2.0)
		label.size = Vector2(126, 0)
		n.add_child(label)
		world.add_child(n)
		_nodes.append(n)
		_match.append(true)
		bounds = bounds.merge(Rect2(data.pos[i] - BOX / 2.0, BOX))
	bounds = bounds.grow_individual(0, 70, 0, 70)
	_link_focus()
	resized.connect(_apply)

## Flechas: al nodo más cercano en esa dirección.
func _link_focus() -> void:
	var sides := {&"focus_neighbor_left": Vector2.LEFT, &"focus_neighbor_right": Vector2.RIGHT,
		&"focus_neighbor_top": Vector2.UP, &"focus_neighbor_bottom": Vector2.DOWN}
	for n in _nodes:
		for side: StringName in sides:
			var j := neighbor(n.i, sides[side])
			if j >= 0:
				n.set(side, NodePath("../" + String(_nodes[j].name)))

func neighbor(i: int, dir: Vector2) -> int:
	var best := -1
	var score := INF
	var from: Vector2 = data.pos[i]
	for j in _nodes.size():
		var d: Vector2 = data.pos[j] - from
		var ahead := d.dot(dir)
		if j == i or ahead <= 8.0:
			continue
		var s := ahead + absf(d.dot(dir.orthogonal())) * 2.0
		if s < score:
			score = s
			best = j
	return best

func node_of(i: int) -> Button:
	return _nodes[i]

func pick(i: int) -> void:
	if selected == i:
		return
	selected = i
	for n in _nodes:
		n.queue_redraw()
	picked.emit(i)

## Apaga lo que no coincide con la búsqueda o los filtros; no esconde nada.
func apply_filter(text: String, cats: Array) -> void:
	var needle := _plain(text.strip_edges())
	for n in _nodes:
		var ok := needle == "" or _plain(Kit.title(role, n.i)).contains(needle)
		if ok and not cats.is_empty():
			var mine := categories(role, n.i)
			ok = cats.any(func(c: StringName) -> bool: return c in mine)
		_match[n.i] = ok
		n.modulate.a = 1.0 if ok else 0.18
	world.queue_redraw()

func matches(i: int) -> bool:
	return _match[i]

static func _plain(v: String) -> String:
	return v.to_lower().replace("á", "a").replace("é", "e").replace("í", "i").replace("ó", "o").replace("ú", "u")

# --- Cámara ---

func zoom_at(point: Vector2, factor: float) -> void:
	var z := clampf(zoom * factor, ZOOM_MIN, ZOOM_MAX)
	pan = point - (point - pan) * (z / zoom)
	zoom = z
	_goal = Vector2.INF
	_apply()

func move_by(d: Vector2) -> void:
	pan += d
	_apply()

func center() -> void:
	_need_center = false
	_speed = Vector2.ZERO
	_goal = Vector2.INF
	zoom = clampf(minf(size.x / bounds.size.x, size.y / bounds.size.y), ZOOM_MIN, 1.0)
	pan = size / 2.0 - bounds.get_center() * zoom
	_apply()

## Al entrar: cerca, para leer los nombres, entre la raíz y la técnica elegida.
func start_view() -> void:
	_need_center = false
	zoom = 0.8
	var focus: Vector2 = data.pos[selected] * 0.6
	pan = size / 2.0 - focus * zoom
	_apply()

func set_camera(at: Vector2, z: float) -> void:
	_need_center = false
	pan = at
	zoom = clampf(z, ZOOM_MIN, ZOOM_MAX)
	_apply()

## Trae a la vista el nodo si quedó afuera (teclado).
func reveal(i: int) -> void:
	if size.x < 10.0:
		return
	var at: Vector2 = pan + data.pos[i] * zoom
	if Rect2(Vector2.ZERO, size).grow(-70.0).has_point(at):
		return
	_goal = size / 2.0 - data.pos[i] * zoom

func _apply() -> void:
	if size.x > 10.0:
		# El centro de la vista nunca sale del dibujo: no hay forma de perderse.
		var mid := ((size / 2.0 - pan) / zoom).clamp(bounds.position, bounds.end)
		pan = size / 2.0 - mid * zoom
	for layer: Control in [world, _art]:
		layer.position = pan
		layer.scale = Vector2.ONE * zoom
	if _bg.material:
		(_bg.material as ShaderMaterial).set_shader_parameter(&"camara", get_global_transform() * pan if is_inside_tree() else pan)

func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button:
		if button.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and button.pressed:
			zoom_at(button.position, 1.12 if button.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12)
			accept_event()
		elif button.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE]:
			_dragging = button.pressed
			if button.pressed:
				_speed = Vector2.ZERO
				_goal = Vector2.INF
			accept_event()
	var motion := event as InputEventMouseMotion
	if motion and _dragging:
		move_by(motion.relative)
		_speed = _speed.lerp(motion.velocity, 0.5)
		accept_event()

func _process(delta: float) -> void:
	if size.x < 10.0:
		return
	if _need_center:
		start_view()
	_time += delta
	_fresh_time += delta
	if not _dragging and _speed.length() > 6.0:
		move_by(_speed * delta)
		_speed *= exp(-5.0 * delta)
	if _goal.is_finite():
		pan = pan.lerp(_goal, 1.0 - exp(-10.0 * delta))
		if pan.distance_to(_goal) < 1.0:
			_goal = Vector2.INF
		_apply()
	world.queue_redraw()
	for n in _nodes:
		if n.is_next or n.i == selected or (n.i in _fresh and _fresh_time < 2.6):
			n.queue_redraw()

# --- Dibujo ---

func _curve(a: Vector2, b: Vector2, bend: float) -> PackedVector2Array:
	var mid := (a + b) / 2.0 + (b - a).orthogonal() * bend
	var out := PackedVector2Array()
	for k in 19:
		var t := k / 18.0
		out.append(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
	return out

func _draw_links() -> void:
	var color := color_of(role)
	for i in _nodes.size():
		var from: int = data.parent[i]
		var a: Vector2 = data.pos[from] if from >= 0 else Vector2.ZERO
		var line := _curve(a, data.pos[i], 0.14 if i % 2 else -0.14)
		var lit := Kit.allowed(character, _nodes[i].key)
		var alpha := 1.0 if _match[i] and (from < 0 or _match[from]) else 0.2
		if not lit:
			world.draw_polyline(line, Color(UiKit.BRASS_DIM, 0.6 * alpha), 2.0, true)
			continue
		world.draw_polyline(line, Color(color, 0.16 * alpha), 9.0, true)
		world.draw_polyline(line, Color(color.lerp(UiKit.BRASS, 0.5), 0.85 * alpha), 2.5, true)
		# La luz corre hacia afuera.
		var t := fposmod(_time * 0.45 + i * 0.137, 1.0) * (line.size() - 1)
		var at := line[int(t)].lerp(line[mini(int(t) + 1, line.size() - 1)], fposmod(t, 1.0))
		world.draw_circle(at, 7.0, Color(color, 0.25 * alpha))
		world.draw_circle(at, 3.0, Color(UiKit.BONE, alpha))
	for k in range(1, highlight.size()):
		var line := _curve(data.pos[highlight[k - 1]], data.pos[highlight[k]], 0.22)
		world.draw_polyline(line, Color(UiKit.BONE, 0.2), 12.0, true)
		for s in range(0, line.size() - 1, 2):
			world.draw_line(line[s], line[s + 1], UiKit.BONE, 3.0, true)
		var t := fposmod(_time * 0.8, 1.0) * (line.size() - 1)
		world.draw_circle(line[int(t)], 6.0, color.lightened(0.4))
	# Raíz y nombre de cada rama.
	UiGlyphs.diamond(world, Vector2.ZERO, 44, UiKit.OBSIDIAN)
	UiGlyphs.diamond(world, Vector2.ZERO, 44, color, false)
	UiGlyphs.diamond(world, Vector2.ZERO, 30, Color(color, 0.25))
	_text(Vector2(0, 9), role, UiKit.H3, UiKit.BONE, 300)
	var names: Array = [CLASES[role].tronco] + Kit.PATHS[role]
	var at: Array = []
	for b in 3:
		var area := Rect2()
		for i in _nodes.size():
			if data.branch[i] == b:
				area = Rect2(data.pos[i], Vector2.ZERO) if area == Rect2() else area.expand(data.pos[i])
		at.append(Vector2(area.get_center().x, area.position.y - 74 if b == 0 else area.end.y + 122))
	for b in 3:
		var active: bool = b > 0 and Kit.path_for(character) == names[b]
		_text(at[b], String(names[b]) + ("  (activa)" if active else ""), UiKit.H2, color.lightened(0.35) if active or b == 0 else UiKit.BRASS, 560)
		if b > 0:
			_text(at[b] + Vector2(0, 30), String(Kit.GUIDE[names[b]][0]), UiKit.SMALL, UiKit.ASH, 560)

func _text(at: Vector2, text: String, size_px: int, color: Color, width: float) -> void:
	var f := UiKit.display()
	var p := at - Vector2(width / 2.0, 0)
	world.draw_string_outline(f, p, text, HORIZONTAL_ALIGNMENT_CENTER, width, UiKit.fs(size_px), 10, UiKit.OBSIDIAN)
	world.draw_string(f, p, text, HORIZONTAL_ALIGNMENT_CENTER, width, UiKit.fs(size_px), color)

## Ilustración de la clase, en trazos, detrás de los nodos. Se dibuja una sola vez.
func _draw_art() -> void:
	var c := color_of(role)
	var ink := Color(c, 0.13)
	var bold := Color(c, 0.22)
	var ci := _art
	var line := func(pts: Array, color: Color, w: float) -> void:
		ci.draw_polyline(PackedVector2Array(pts), color, w, true)
	match role:
		"Guerrero": # la forja y el yunque
			var anvil := [Vector2(-330, 170), Vector2(170, 170), Vector2(360, 215), Vector2(170, 250), Vector2(90, 262), Vector2(60, 390),
				Vector2(170, 430), Vector2(180, 500), Vector2(-200, 500), Vector2(-190, 430), Vector2(-80, 390), Vector2(-110, 262),
				Vector2(-260, 250), Vector2(-330, 170)]
			ci.draw_colored_polygon(PackedVector2Array(anvil.slice(0, anvil.size() - 1)), Color(c, 0.07))
			line.call(anvil, bold, 6.0)
			ci.draw_arc(Vector2(0, 120), 620, PI * 1.08, PI * 1.92, 64, ink, 26.0, true)
			ci.draw_arc(Vector2(0, 120), 700, PI * 1.1, PI * 1.9, 64, ink, 6.0, true)
			for k in 13:
				var a := PI * 1.1 + PI * 0.8 * k / 12.0
				line.call([Vector2(0, 120) + Vector2.from_angle(a) * 620, Vector2(0, 120) + Vector2.from_angle(a) * 700], ink, 5.0)
			line.call([Vector2(40, -40), Vector2(250, -250)], bold, 18.0)
			line.call([Vector2(200, -320), Vector2(330, -190), Vector2(290, -150), Vector2(160, -280), Vector2(200, -320)], bold, 7.0)
			for k in 26:
				var p := Vector2(sin(k * 7.3) * 260.0 * (k / 26.0 + 0.3), 150 - fposmod(k * 67.0, 420.0))
				UiGlyphs.diamond(ci, p, 3.0 + k % 4, Color(c, 0.3))
		"Asesino": # el callejón, la luna y el veneno
			ci.draw_circle(Vector2(250, -390), 190, Color(c, 0.08))
			ci.draw_circle(Vector2(320, -430), 170, Color(0.04, 0.045, 0.055, 0.95))
			ci.draw_arc(Vector2(250, -390), 190, 0, TAU, 64, ink, 3.0, true)
			for side: float in [-1.0, 1.0]:
				var x := 640.0 * side
				line.call([Vector2(x, 520), Vector2(x, -520), Vector2(x - 190 * side, -430), Vector2(x - 190 * side, 520)], bold, 6.0)
				line.call([Vector2(x - 190 * side, -330), Vector2(x - 330 * side, -270), Vector2(x - 330 * side, 520)], ink, 5.0)
				for k in 6:
					ci.draw_rect(Rect2(x - 130 * side - 26, -330 + k * 135, 52, 74), ink, false, 4.0)
			for k in 4:
				line.call([Vector2(-260 + k * 40, 520 - k * 70), Vector2(260 - k * 40, 520 - k * 70)], ink, 4.0)
			for d: Array in [[-300, -250, 26], [-220, -120, 16], [380, 60, 20], [-420, 200, 14], [160, 330, 18]]:
				UiGlyphs.motif(ci, &"gota", Vector2(d[0], d[1]), d[2] * 2.0, bold, 4.0)
		"Ninja": # bambú y luna de tinta
			ci.draw_circle(Vector2(-160, -300), 210, Color(c, 0.07))
			ci.draw_arc(Vector2(-160, -300), 236, -PI * 0.1, PI * 1.7, 80, ink, 18.0, true)
			for k in 9:
				var x := -760.0 + k * 62.0 if k < 5 else 450.0 + (k - 5) * 90.0
				var lean := sin(k * 2.1) * 60.0
				var w := 10.0 + (k * 7 % 12)
				for s in 7:
					var y := 540.0 - s * 170.0
					line.call([Vector2(x + lean * s / 7.0, y), Vector2(x + lean * (s + 1) / 7.0, y - 158)], bold if k % 2 else ink, w)
					line.call([Vector2(x + lean * s / 7.0 - w, y + 4), Vector2(x + lean * s / 7.0 + w, y + 4)], bold, 4.0)
					if (s + k) % 3 == 0:
						var at := Vector2(x + lean * s / 7.0, y)
						for leaf in 3:
							var tip := at + Vector2.from_angle(-0.9 + leaf * 0.5 + (PI if k > 4 else 0.0)) * (110.0 - leaf * 18.0)
							ci.draw_colored_polygon(PackedVector2Array([at, at.lerp(tip, 0.45) + Vector2(0, -12), tip, at.lerp(tip, 0.45) + Vector2(0, 8)]), ink)
		"Arcano": # planetario de anillos y runas
			for ring: Array in [[170, 0.0, 1.0], [320, 0.35, 0.55], [470, -0.5, 0.7], [620, 0.12, 0.85]]:
				ci.draw_set_transform(Vector2.ZERO, ring[1], Vector2(1.0, ring[2]))
				ci.draw_arc(Vector2.ZERO, ring[0], 0, TAU, 96, ink, 4.0, true)
				ci.draw_arc(Vector2.ZERO, ring[0] + 14, 0, TAU, 96, Color(c, 0.07), 2.0, true)
				ci.draw_circle(Vector2.from_angle(ring[1] * 7.0) * ring[0], 20, bold)
				ci.draw_set_transform(Vector2.ZERO)
			var runes: Array = UiGlyphs.RUNES.keys()
			for k in runes.size():
				UiGlyphs.rune(ci, runes[k], Vector2.from_angle(TAU * k / runes.size()) * 540.0, 30, bold, 4.0)
		"Mentalista": # el ojo y sus ondas
			var eye := PackedVector2Array()
			for k in 49:
				var t := k / 48.0
				eye.append(Vector2(lerpf(-430, 430, t), -sin(t * PI) * 210.0))
			for k in range(48, -1, -1):
				var t := k / 48.0
				eye.append(Vector2(lerpf(-430, 430, t), sin(t * PI) * 210.0))
			ci.draw_polyline(eye, bold, 8.0, true)
			ci.draw_arc(Vector2.ZERO, 175, 0, TAU, 72, bold, 6.0, true)
			ci.draw_circle(Vector2.ZERO, 90, Color(c, 0.09))
			for k in 40:
				var a := TAU * k / 40.0
				line.call([Vector2.from_angle(a) * 100, Vector2.from_angle(a) * 165], ink, 3.0)
			for k in 4:
				for side: float in [0.0, PI]:
					ci.draw_arc(Vector2.ZERO, 500 + k * 90, side - 0.55, side + 0.55, 40, Color(c, 0.16 - k * 0.03), 5.0, true)
		"Druida": # el árbol y sus raíces
			_limb(Vector2(0, 40), -PI / 2.0, 190.0, 34.0, 5, bold)
			_limb(Vector2(0, 40), PI / 2.0, 150.0, 30.0, 4, ink)
			for side: float in [-1.0, 1.0]:
				_limb(Vector2(10 * side, 60), PI / 2.0 - 1.1 * side, 170.0, 16.0, 3, ink)
			ci.draw_arc(Vector2(0, -300), 330, 0, TAU, 72, Color(c, 0.06), 70.0, true)

func _limb(from: Vector2, angle: float, length: float, width: float, depth: int, color: Color) -> void:
	var to := from + Vector2.from_angle(angle) * length
	_art.draw_line(from, to, color, width, true)
	if depth > 0:
		for s: float in [-0.55, 0.45]:
			_limb(to, angle + s + sin(depth * 3.1 + angle * 5.0) * 0.18, length * 0.76, width * 0.6, depth - 1, color)

class TechNode:
	extends Button
	var tree_: Control
	var i := 0
	var key: StringName
	var px := 64.0
	var is_next := false

	func frame(kind_: StringName, c: Vector2, r: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		match kind_:
			&"dano": # puntas
				for k in 16:
					out.append(c + Vector2.from_angle(TAU * k / 16.0 - PI / 2) * r * (1.08 if k % 2 == 0 else 0.87))
			&"control": # hexágono
				for k in 6:
					out.append(c + Vector2.from_angle(TAU * k / 6.0) * r)
			&"defensa": # blasón
				for p: Vector2 in [Vector2(-0.92, -0.85), Vector2(0, -1.02), Vector2(0.92, -0.85), Vector2(0.86, 0.3), Vector2(0, 1.08), Vector2(-0.86, 0.3)]:
					out.append(c + p * r)
			&"movilidad": # rombo
				for p: Vector2 in [Vector2(0, -1.12), Vector2(1.12, 0), Vector2(0, 1.12), Vector2(-1.12, 0)]:
					out.append(c + p * r)
			_: # cuatro pétalos
				for k in 40:
					var a := TAU * k / 40.0
					out.append(c + Vector2.from_angle(a) * r * (0.92 + 0.16 * absf(cos(a * 2.0))))
		return out

	func _draw() -> void:
		var c := size / 2.0
		var r := px / 2.0
		var who: CharacterState = tree_.character
		var open := Kit.allowed(who, key)
		var color: Color = tree_.color_of(tree_.role)
		var slot: Variant = who.loadout.find_key(key)
		var kind_: StringName = tree_.kind(tree_.role, i)
		var shape := frame(kind_, c, r - 2)
		var closed := shape.duplicate()
		closed.append(closed[0])
		var t: float = tree_._time
		if is_next:
			for k in 3:
				draw_circle(c, r + 6 + k * 7 + sin(t * 2.6) * 4.0, Color(color, 0.11 - k * 0.028))
		var fill := Color("17181f")
		if slot != null:
			fill = color.darkened(0.55)
		elif open:
			fill = color.darkened(0.8)
		draw_colored_polygon(shape, fill)
		var ink := UiKit.BONE if slot != null else (UiKit.BRASS.lightened(0.15) if open else Color(UiKit.ASH, 0.35))
		draw_polyline(closed, ink, 3.5 if slot != null else 2.2, true)
		if px >= 80.0: # las centrales de cada rama llevan doble marco
			var outer := frame(kind_, c, r + 5)
			outer.append(outer[0])
			draw_polyline(outer, Color(color if open else UiKit.BRASS_DIM, 0.8), 1.5, true)
		var glyph := color.lightened(0.55) if open else Color(UiKit.ASH, 0.33)
		UiGlyphs.technique(self, tree_.role, i, c, r * 0.6, glyph)
		if i == tree_.selected or is_hovered() or has_focus():
			draw_arc(c, r + 11, t * 1.4, t * 1.4 + PI * 1.55, 48, UiKit.BONE, 2.5, true)
		var tag := ""
		if slot != null:
			tag = UiKit.key_label(StringName({&"q": "habilidad_q", &"e": "habilidad_e", &"definitiva": "definitiva"}.get(slot, String(slot))))
		elif not open:
			tag = str(Kit.LEVELS[i])
		if tag != "":
			var badge := c + Vector2(r, -r) * 0.78
			draw_circle(badge, 13, UiKit.BONE if slot != null else UiKit.OBSIDIAN)
			draw_arc(badge, 13, 0, TAU, 28, ink, 1.5, true)
			draw_string(UiKit.bold(), badge + Vector2(-14, 5), tag, HORIZONTAL_ALIGNMENT_CENTER, 28, 14, UiKit.OBSIDIAN if slot != null else UiKit.ASH)
		var age: float = tree_._fresh_time
		if i in tree_._fresh and age < 2.6:
			var k := age / 2.6
			draw_circle(c, r * (1.0 + k * 1.6), Color(color.lightened(0.5), (1.0 - k) * 0.45))
			draw_arc(c, r * (1.0 + k * 2.4), 0, TAU, 48, Color(UiKit.BONE, 1.0 - k), 3.0, true)
			for ray in 10:
				var d := Vector2.from_angle(TAU * ray / 10.0 + k)
				draw_line(c + d * r * (1.1 + k), c + d * r * (1.5 + k * 1.6), Color(color.lightened(0.6), 1.0 - k), 2.5, true)

	func _get_drag_data(_at: Vector2) -> Variant:
		if not Kit.allowed(tree_.character, key):
			return null
		var ghost := UiIcon.spell(key, 72.0)
		set_drag_preview(ghost)
		return {"tech": key}
