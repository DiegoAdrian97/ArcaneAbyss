extends SceneTree
## Siembra data/*.tres desde las tablas de tools/datos. Correr una vez: tools/gd run -s res://tools/datos/generar.gd
## Los .tres son la fuente de verdad después; volver a correr pisa los cambios hechos en el inspector.

var n := {}

func _initialize() -> void:
	_spells()
	_items()
	_affixes()
	_legendaries()
	_talents()
	_world()
	print(n)
	quit()

func save(kind: String, r: Def) -> void:
	DirAccess.make_dir_recursive_absolute("res://data/" + kind)
	var err := ResourceSaver.save(r, "res://data/%s/%s.tres" % [kind, r.id])
	if err != OK:
		push_error("%s/%s: %d" % [kind, r.id, err])
	n[kind] = n.get(kind, 0) + 1

func _spells() -> void:
	var t: Script = load("res://tools/datos/hechizos.gd")
	var names: Dictionary = t.NAMES
	var over: Dictionary = t.OVERRIDES
	for base: String in names:
		for i in t.MODS.size():
			var d := SpellDefinition.new()
			var key := "%s.%s" % [base, t.MODS[i]]
			var p: PackedStringArray = names[base][i].split("|")
			d.id = StringName(key)
			d.display_name = p[0]
			d.description = p[1]
			for k: String in over.get(key, {}):
				d.set(k, over[key][k])
			save("spell", d)

func table(name: String) -> Dictionary:
	return (load("res://tools/datos/%s.gd" % name) as Script).get_script_constant_map()

func flt(d: Dictionary) -> Dictionary[StringName, float]:
	var out: Dictionary[StringName, float] = {}
	for k: Variant in d:
		out[StringName(k)] = float(d[k])
	return out

func ints(d: Dictionary) -> Dictionary[StringName, int]:
	var out: Dictionary[StringName, int] = {}
	for k: Variant in d:
		out[StringName(k)] = int(d[k])
	return out

func sn(a: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for v: Variant in a:
		out.append(StringName(v))
	return out

func dicts(a: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(a)
	return out

func weighted(d: Dictionary, key: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for k: String in d:
		out.append({key: k, "weight": float(d[k])})
	return out

func make(cls: Variant, id: String, name: String, desc: String = "") -> Def:
	var d: Def = cls.new()
	d.id = StringName(id)
	d.display_name = name
	d.description = desc
	return d

func item(id: String, name: String, category: String, slot: String, desc: String) -> ItemDefinition:
	var d := make(ItemDefinition, id, name, desc) as ItemDefinition
	d.category = StringName(category)
	d.slot = StringName(slot)
	d.icon_path = "res://assets/textures/iconos/%s.png" % id
	return d

func _items() -> void:
	var t := table("objetos")
	var tiers: Array = t.TIERS
	for w: Array in t.WEAPONS:
		var d := item(w[0], w[1], w[2], w[3], w[8])
		d.two_handed = w[4]
		d.level_req = tiers[w[5]][0]
		d.base_stats = flt(w[6])
		d.droppable = w[9]
		# ItemDefinition no tiene campos de arma: van como metadata editable en el inspector.
		d.set_meta(&"arma", {"velocidad": float(w[7][0]), "alcance": float(w[7][1]), "equilibrio": float(w[7][2]), "elemento": w[7][3]})
		d.model_path = "res://assets/models/armas/%s.glb" % ("grimorio_mano" if w[0] == "grimorio" else w[0])
		save("item", d)
	for fam: String in t.FAMILIES:
		var f: Dictionary = t.FAMILIES[fam]
		for slot: String in t.SLOTS:
			var spec: Array = t.SLOTS[slot]
			for tier: int in spec[1]:
				var d := item("%s_%s_%d" % [fam, slot, tier], "%s %s" % [f.nouns[slot], f.adj[tier]], "armadura", slot, f.desc)
				d.level_req = tiers[tier][0]
				var stats := {}
				for k: String in f.stats:
					stats[k] = snappedf(f.stats[k] * spec[0] * tiers[tier][1], 0.1)
				d.base_stats = flt(stats)
				d.tags = sn([fam])
				save("item", d)
	for a: Array in [["capucha_viajero","Capucha de viajero","cabeza",{"armadura":1.0},"Huele a camino."],
			["tunica_gastada","Túnica gastada","torso",{"armadura":2.0},"La remendó Ysra. Dos veces."]]:
		var d := item(a[0], a[1], "armadura", a[2], a[4])
		d.base_stats = flt(a[3])
		save("item", d)
	for j: Array in t.JEWELS:
		var d := item(j[0], j[1], "joya", j[2], j[5])
		d.level_req = tiers[j[3]][0]
		d.base_stats = flt(j[4])
		d.max_durability = 0
		d.droppable = j[6]
		save("item", d)
	for c: Array in t.CONSUMABLES:
		var d := item(c[0], c[1], "consumible", "", c[4])
		d.value = c[2]
		d.use_effects = c[3]
		d.max_durability = 0
		d.max_stack = 10
		d.droppable = false
		save("item", d)
	for m: Array in t.MATERIALS + table("mundo").GOODS:
		var d := item(m[0], m[1], "material", "", m[3])
		d.value = m[2]
		d.max_durability = 0
		d.max_stack = 50
		d.droppable = false
		save("item", d)
	for q: Array in t.QUEST_ITEMS:
		var d := item(q[0], q[1], "material", "", q[2])
		d.max_durability = 0
		d.droppable = false
		d.tags = sn(["mision"])
		save("item", d)

func _affixes() -> void:
	var t := table("afijos")
	for a: Array in t.AFFIXES:
		var d := make(AffixDefinition, a[0], a[1]) as AffixDefinition
		d.stat = StringName(a[2])
		d.min_value = a[3]
		d.max_value = a[4]
		d.per_level = a[5]
		d.slots = sn(t.GROUPS[a[6]])
		d.weight = a[7]
		d.min_level = a[8]
		save("affix", d)

func _legendaries() -> void:
	var t := table("legendarios")
	for l: Array in t.LEGENDARIES:
		var d := make(LegendaryDefinition, l[0], l[1], l[5]) as LegendaryDefinition
		d.item_base = StringName(l[2])
		d.flags = sn(l[3])
		d.stats = flt(l[4])
		d.min_level = l[6]
		d.sources = sn(l[7])
		save("legendary", d)
	for l: Array in t.MYTHICS:
		var d := make(LegendaryDefinition, l[0], l[1], l[6]) as LegendaryDefinition
		d.item_base = StringName(l[2])
		d.flags = sn(Array(String(l[3]).split(",")))
		d.restriction = StringName(l[4])
		d.stats = flt(l[5])
		d.min_level = l[7]
		d.mythic = true
		save("legendary", d)
	for c: Array in t.COLLECTIONS:
		var d := make(CollectionDefinition, c[0], c[1], c[2]) as CollectionDefinition
		d.pieces = sn(c[3])
		d.bonuses = c[4]
		d.flag_bonuses = c[5]
		save("collection", d)

func _talents() -> void:
	var t := table("talentos")
	for school: String in t.TREES:
		for r: Array in t.TREES[school]:
			var d := make(TalentDefinition, "%s_%s" % [school, r[0]], r[1], r[8]) as TalentDefinition
			d.school = StringName(school)
			d.tier = r[2]
			d.max_rank = r[3]
			d.exclusive_group = StringName(r[4])
			if r[5] != "":
				d.requires = sn(["%s_%s" % [school, r[5]]])
			d.stats_per_rank = flt(r[6])
			d.flags = sn(r[7])
			d.icon_path = "res://assets/textures/iconos/talento_%s.png" % d.id
			save("talent", d)

func _world() -> void:
	var t := table("mundo")
	for l: Array in t.LOOT:
		var d := LootTable.new()
		d.id = StringName(l[0])
		d.display_name = String(l[0]).capitalize()
		d.region = StringName(l[1])
		d.min_level = l[2]
		d.max_level = l[3]
		d.drop_chance = l[4]
		d.gold_min = l[5]
		d.gold_max = l[6]
		d.entries = weighted(l[7], "item")
		for m: Array in l[8]:
			d.materials.append({"id": m[0], "chance": m[1], "min": m[2], "max": m[3]})
		save("loot", d)
	for r: Array in t.RECIPES:
		var d := make(RecipeDefinition, r[0], r[1]) as RecipeDefinition
		d.profession = StringName(r[2])
		d.level_req = r[3]
		d.cost = ints(r[4])
		d.input_item = StringName(r[5])
		d.output_item = StringName(r[6])
		d.output_count = r[7]
		d.output_rarity = StringName(r[8])
		d.output_rune = StringName(r[9])
		d.xp = r[10]
		d.unlock_flag = StringName(r[11])
		d.station = StringName(t.STATIONS[r[2]])
		save("recipe", d)
	for m: Array in t.MODIFIERS:
		var d := make(ExpeditionModifierDefinition, m[0], m[1], m[2]) as ExpeditionModifierDefinition
		d.enemy_stats = flt(m[3])
		d.reward_mult = m[4]
		d.extra_elites = m[5]
		d.enemy_count_mult = m[6]
		d.gravity_mult = m[7]
		d.time_limit = m[8]
		d.reward_element = StringName(m[9])
		d.flags = sn(m[10])
		save("modifier", d)
	for s: Array in t.STRATA:
		var d := make(StratumDefinition, s[0], s[1], s[2]) as StratumDefinition
		d.index = s[3]
		d.biome = StringName(s[4])
		d.base_level = s[5]
		d.enemies = weighted(s[6], "id")
		d.boss = StringName(s[7])
		d.alt_bosses = sn(s[8])
		d.loot_table = StringName(s[0])
		d.resources = sn(s[9])
		d.music = StringName(s[10])
		d.ambience = sn(["abismo", "caverna"])
		d.main_path = s[11]
		d.branches = s[12]
		d.fog_color = Color(s[13])
		d.accent_color = Color(s[14])
		save("stratum", d)
	for r: Array in t.REGIONS:
		var d := make(RegionDefinition, r[0], r[1], r[2]) as RegionDefinition
		d.level_min = r[3]
		d.level_max = r[4]
		d.music = StringName(r[5])
		d.ambience_day = sn(r[6])
		d.ambience_night = sn(r[7])
		d.enemies = weighted(r[8], "id")
		d.weather = r[9]
		d.scene_path = "res://scenes/regions/%s.tscn" % r[0]
		save("region", d)
	for p: Array in t.PIECES:
		var d := make(BuildPieceDefinition, p[0], p[1]) as BuildPieceDefinition
		d.category = StringName(p[2])
		d.size = Vector3i(p[3][0], p[3][1], p[3][2])
		d.cost = ints(p[4])
		d.needs_support = p[5]
		d.level_req = p[6]
		var model: String = p[7] if p[7] != "" else "pieza_" + p[0]
		d.scene_path = "res://assets/models/env/aldea/%s.glb" % model
		save("piece", d)
