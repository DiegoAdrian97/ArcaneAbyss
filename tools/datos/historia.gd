extends SceneTree
## Siembra data/{quest,dialogue,npc} desde tools/datos/historia/*.txt.
## tools/gd run -s res://tools/datos/historia.gd — los .tres son la fuente de verdad; volver a correr pisa ediciones a mano.

## Con `-- confines` siembra solo lo de esa subcarpeta, sin tocar lo demás.
## `-- ramas` genera las misiones de especialización y agrega sus opciones a los dlg_instructor_* (base a mano).
var SRC := "res://tools/datos/historia/"
var n := {}

func _initialize() -> void:
	if not OS.get_cmdline_user_args().is_empty():
		SRC += OS.get_cmdline_user_args()[0] + "/"
	_quests()
	_people()
	_notes()
	_ramas()
	print(n)
	quit()

func _save(kind: String, d: Def) -> void:
	DirAccess.make_dir_recursive_absolute("res://data/" + kind)
	var err := ResourceSaver.save(d, "res://data/%s/%s.tres" % [kind, d.id])
	if err != OK:
		push_error("%s/%s: %d" % [kind, d.id, err])
	n[kind] = n.get(kind, 0) + 1

func _lines(file: String) -> Array:
	return Array(FileAccess.get_file_as_string(SRC + file).split("\n")).filter(
		func(l: String) -> bool: return l != "" and not l.begins_with("# @") and not l.begins_with("# R ") and not l.begins_with("# id|") and not l.begins_with("# # "))

func _list(s: String) -> PackedStringArray:
	var out := PackedStringArray()
	for p: String in s.split(";", false):
		out.append(p.strip_edges())
	return out

func _value(s: String) -> Variant:
	return true if s == "" else (int(s) if s.is_valid_int() else s)

func _conditions(s: String) -> Array:
	var out := []
	for t: String in _list(s):
		var neg := t.begins_with("!")
		t = t.trim_prefix("!")
		var head := t.get_slice(":", 0)
		var rest := t.substr(head.length() + 1)
		var id := rest.get_slice("=", 0)
		var has := rest.contains("=")
		var v := rest.substr(id.length() + 1) if has else ""
		var c := {"id": id}
		match head:
			"q": c.merge({"type": "quest_state", "value": v})
			"step": c.merge({"type": "quest_step", "value": v})
			"flag": c.merge({"type": "flag", "value": _value(v)})
			"lv": c = {"type": "level_min", "value": int(id)}
			"rune": c.type = "rune"
			"rep": c.merge({"type": "reputation_min", "value": int(v)})
			"dec": c.merge({"type": "decision", "value": v})
			"res": c.merge({"type": "resource_min", "value": int(v)})
			_: push_error("condición desconocida: " + t)
		if neg:
			c["not"] = true
		out.append(c)
	return out

func _effects(s: String, npc: String = "") -> Array:
	var out := []
	for t: String in _list(s):
		var head := t.get_slice(":", 0)
		var rest := t.substr(head.length() + 1)
		var id := rest.get_slice("=", 0)
		var v := rest.substr(id.length() + 1) if rest.contains("=") else ""
		match head:
			"start": out.append({"type": "quest_start", "id": id})
			"skip": out.append({"type": "quest_skip", "id": id})
			"notify": out.append({"type": "notify", "id": id, "value": "interact"})
			"reach": out.append({"type": "notify", "id": id, "value": "reach"})
			"tut": out.append({"type": "notify", "id": id, "value": "tutorial_action"})
			"choice": out.append({"type": "choice", "id": id, "value": v})
			"flag": out.append({"type": "flag", "id": id, "value": _value(v)})
			"rep": out.append({"type": "reputation", "id": id, "value": int(v)})
			"res": out.append({"type": "resource", "id": id, "value": int(v)})
			"item", "rune": out.append({"type": head, "id": id})
			"rest": out.append({"type": "rest", "id": "posada"})
			"open":
				var e := {"type": "open", "id": id, "value": v}
				if npc != "":
					e["npc"] = npc
				if id == "artesania":
					e["servicios"] = [v]
				if id == "epilogo":
					e["final"] = v
				out.append(e)
			_: push_error("efecto desconocido: " + t)
	return out

func _rewards(s: String) -> Dictionary:
	var out := {}
	for t: String in _list(s):
		var head := t.get_slice(":", 0)
		var rest := t.substr(head.length() + 1)
		var id := rest.get_slice("=", 0)
		var v := rest.substr(id.length() + 1) if rest.contains("=") else ""
		match head:
			"res": out.get_or_add("resources", {})[id] = int(v)
			"rep": out.get_or_add("reputation", {})[id] = int(v)
			"flag": out.get_or_add("flags", {})[id] = _value(v)
			"item": out.get_or_add("items", []).append(id)
			"rune": out.get_or_add("runes", []).append(id)
			_: push_error("recompensa desconocida: " + t)
	return out

func _quests() -> void:
	var all: Array[QuestDefinition] = []
	var q: QuestDefinition
	for l: String in _lines("quests.txt"):
		var f := l.substr(2 if l[1] == " " else 1).split("|")
		match l[0]:
			"@":
				f = l.substr(1).split("|")
				q = QuestDefinition.new()
				q.id = f[0]
				q.display_name = f[1]
				q.act = int(f[2])
				q.main = f[3].contains("main")
				q.auto_start = f[3].contains("auto")
				q.repeatable = f[3].contains("rep")
				q.skippable = f[3].contains("skip")
				q.giver = f[4]
				q.region = f[5]
				q.level = int(f[6])
				for p: String in f[7].split(" ", false):
					q.prerequisites.append(StringName(p))
				all.append(q)
			"-": q.description = l.substr(2)
			"R": q.rewards = _rewards(l.substr(2))
			"S":
				var s := QuestStep.new()
				s.id = f[0]
				s.type = f[1]
				s.target = f[2]
				s.count = int(f[3])
				s.marker = f[4]
				s.text = f[5]
				s.hint = f[6]
				s.effects.assign(_effects(f[7]))
				q.steps.append(s)
			"O":
				q.steps[-1].options.append({"id": f[0], "text": f[1], "rewards": _rewards(f[2]), "effects": _effects(f[3])})
	for d in all:
		# XP según el nivel sugerido: principal 1.5 niveles, secundaria 0.8, contrato 0.4.
		var mult := 1.5 if d.main else (0.4 if d.repeatable else 0.8)
		d.rewards["xp"] = roundi(Formulas.xp_to_next(d.level) * mult)
		_save("quest", d)

func _dialogue(id: String, speaker: String) -> DialogueDefinition:
	var d := DialogueDefinition.new()
	d.id = id
	d.display_name = speaker
	d.start = &"inicio"
	return d

func _people() -> void:
	var npcs: Array[NpcDefinition] = []
	var dialogues: Array[DialogueDefinition] = []
	var npc: NpcDefinition
	var dlg: DialogueDefinition
	for l: String in _lines("npcs.txt"):
		if l.begins_with("@@"):
			var f := l.substr(2).split("|")
			npc = null
			dlg = _dialogue(f[0], f[1])
			dialogues.append(dlg)
			continue
		var body := l.substr(2)
		match l[0]:
			"@":
				var f := l.substr(1).split("|")
				npc = NpcDefinition.new()
				npc.id = f[0]
				npc.display_name = f[1]
				npc.region = f[2]
				npc.faction = f[3]
				npc.scene_path = "res://assets/models/chars/%s.tscn" % f[4]
				npc.dialogue = "dlg_" + f[0]
				npcs.append(npc)
				dlg = _dialogue("dlg_" + f[0], f[1])
				dialogues.append(dlg)
			"%": # cara pelo barba color canas sombrero
				var f := body.split(" ")
				npc.aspecto = {&"cara": StringName(f[0]), &"pelo": StringName("pelo_" + f[1] if f[1] != "-" else ""), &"barba": StringName("barba_" + f[2] if f[2] != "-" else ""),
					&"color": StringName(f[3]), &"canas": float(f[4]), &"sombrero": f[5] == "si"}
			"=":
				var f := body.split(" ")
				npc.routine.append({"hour": int(f[0]), "point": f[1], "anim": f[2]})
			"$":
				var f := body.split("|")
				npc.merchant = f[2] != ""
				npc.stock_size = int(f[0])
				for s: String in f[1].split(" ", false):
					npc.services.append(StringName(s))
				for s: String in f[2].split(" ", false):
					npc.stock.append(StringName(s))
			"~":
				var band := int(l.substr(1).get_slice(" ", 0))
				npc.greetings.get_or_add(band, []).append(l.substr(l.find(" ") + 1))
			"+":
				var f := body.split("|")
				var e := {"conditions": _conditions(f[0]), "lines": [f[3]]}
				if f[1] != "":
					e["hours"] = Array(f[1].split(",")).map(func(h: String) -> int: return int(h))
				if f[2] != "":
					e["weather"] = Array(f[2].split(","))
				npc.greetings.get_or_add("extra", []).append(e)
			"#":
				var f := body.split("|")
				dlg.nodes.append({"id": f[0], "speaker": dlg.display_name, "text": f[1], "options": []})
			">":
				var f := body.split("|")
				(dlg.nodes[-1].options as Array).append({"text": f[0], "next": f[1], "conditions": _conditions(f[2]),
					"effects": _effects(f[3], String(npc.id) if npc else "")})
			_:
				push_error("línea rara: " + l)
	for d in npcs:
		_save("npc", d)
	for d in dialogues:
		_save("dialogue", d)

## Notas y pistas: diálogos de un nodo, así la pantalla de diálogo las muestra sin UI nueva.
func _notes() -> void:
	for l: String in _lines("notas.txt"):
		var f := l.split("|")
		var d := _dialogue(f[0], f[3])
		d.description = "%s/%s" % [f[1], f[2]]
		d.nodes.append({"id": "inicio", "speaker": f[3], "text": f[4], "options": [
			{"text": "Cerrar", "next": "", "conditions": [], "effects": [{"type": "flag", "id": "leida_" + f[0], "value": true}]}]})
		_save("dialogue", d)

## Nivel, oro y esencia de la 1.ª, 2.ª y 3.ª de cada rama.
const RAMA_TIERS := [[20, 500, 6], [26, 650, 8], [32, 900, 12]]

## @Rama|instructor, =título, - diario, S paso, D opción|oferta|sí|no, F opción|cierre|respuesta|respuesta.
func _ramas() -> void:
	if not FileAccess.file_exists(SRC + "ramas.txt"):
		return
	var kit: GDScript = load("res://src/magic/class_kit.gd")
	var dialogues := {}
	var path := ""
	var giver := ""
	var tier := 0
	var q: QuestDefinition
	for l: String in _lines("ramas.txt"):
		var body := l.substr(2)
		var f := body.split("|")
		match l[0]:
			"@":
				path = l.substr(1).get_slice("|", 0)
				giver = l.get_slice("|", 1)
				tier = 0
				if not dialogues.has(giver):
					dialogues[giver] = _clean_instructor(giver)
			"=":
				var t: Array = RAMA_TIERS[tier]
				q = QuestDefinition.new()
				q.id = "r_%s_%d" % [kit.slug(path), tier + 1]
				q.display_name = l.substr(1)
				q.path = path
				q.act = 2
				q.giver = giver
				q.region = &"valle"
				q.level = t[0]
				q.min_level = t[0]
				if tier > 0:
					q.prerequisites.append(StringName("r_%s_%d" % [kit.slug(path), tier]))
				q.rewards = {"xp": roundi(Formulas.xp_to_next(t[0]) * 0.8), "resources": {"oro": t[1], "esencia": t[2]}}
				if tier == 2:
					q.rewards["items"] = ["conjunto"]
					q.rewards["flags"] = {"maestria_" + kit.slug(path): true}
				tier += 1
			"-":
				q.description = body
				if tier == 3:
					var flow: Array = kit.FLOW[path]
					q.description += " Premio de maestría: el bono de tu secuencia de %s pasa de %d %% a %d %% de %s." % [path, flow[1], roundi(flow[1] * 1.5), flow[2]]
			"S":
				var s := QuestStep.new()
				s.id = f[0]
				s.type = f[1]
				s.target = f[2]
				s.count = int(f[3])
				s.marker = f[4]
				s.text = f[5]
				s.hint = f[6]
				q.steps.append(s)
			"D":
				_offer(dialogues[giver], q.id, f[0], {"type": "can_start", "id": String(q.id)}, f[1], [
					[f[2], [{"type": "quest_start", "id": String(q.id)}]], [f[3], []]])
			"F":
				var end := QuestStep.new()
				end.id = &"volver"
				end.type = &"interact"
				end.target = StringName("charla_" + q.id)
				end.marker = giver
				end.text = "Volvé con " + (dialogues[giver] as DialogueDefinition).display_name
				q.steps.append(end)
				var done := [{"type": "notify", "id": String(end.target), "value": "interact"}]
				_offer(dialogues[giver], q.id + "_fin", f[0], {"type": "quest_step", "id": String(q.id), "value": "volver"}, f[1], [
					[f[2], done], [f[3], done]])
				_save("quest", q)
	for d: DialogueDefinition in dialogues.values():
		_save("dialogue", d)

## El diálogo del instructor sin lo que agregó una corrida anterior.
func _clean_instructor(giver: String) -> DialogueDefinition:
	var d: DialogueDefinition = load("res://data/dialogue/dlg_%s.tres" % giver)
	d.nodes.assign(d.nodes.filter(func(node: Dictionary) -> bool: return not String(node.id).begins_with("r_")))
	d.nodes[0].options = (d.nodes[0].options as Array).filter(func(o: Dictionary) -> bool: return not String(o.next).begins_with("r_"))
	return d

## Opción en el saludo (antes de despedirse) y el nodo al que lleva: replies = [[texto, efectos]].
func _offer(d: DialogueDefinition, node: String, option: String, condition: Dictionary, text: String, replies: Array) -> void:
	var first: Array = d.nodes[0].options
	first.insert(first.size() - 1, {"text": option, "next": node, "conditions": [condition], "effects": []})
	d.nodes.append({"id": node, "speaker": d.display_name, "text": text, "options": replies.map(
		func(r: Array) -> Dictionary: return {"text": r[0], "next": "", "conditions": [], "effects": r[1]})})
