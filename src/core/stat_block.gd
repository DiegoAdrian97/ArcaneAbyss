class_name StatBlock
extends RefCounted
## stat = (base + Σflat) · (1 + Σpct/100) · Πmult. Porcentajes en puntos.
## vel_mov, vel_ataque, vel_lanzamiento y critico_dano son % con base 100/100/100/150.

signal changed

enum { FLAT, PCT, MULT }

var _base: Dictionary[StringName, float] = {}
## stat -> [[source, value, mode]]
var _mods: Dictionary[StringName, Array] = {}
var _flags: Dictionary[StringName, Dictionary] = {}
var _cache: Dictionary[StringName, float] = {}

func set_base(stat: StringName, v: float) -> void:
	_base[stat] = v
	_dirty()

func add_mod(source: StringName, stat: StringName, value: float, mode: int = FLAT) -> void:
	if not _mods.has(stat):
		_mods[stat] = []
	_mods[stat].append([source, value, mode])
	_dirty()

func add_flag(source: StringName, f: StringName) -> void:
	if not _flags.has(f):
		_flags[f] = {}
	_flags[f][source] = true
	_dirty()

func remove_source(source: StringName) -> void:
	for stat: StringName in _mods:
		_mods[stat] = _mods[stat].filter(func(m: Array) -> bool: return m[0] != source)
	for f: StringName in _flags.keys():
		_flags[f].erase(source)
		if _flags[f].is_empty():
			_flags.erase(f)
	_dirty()

func clear() -> void:
	_base.clear()
	_mods.clear()
	_flags.clear()
	_dirty()

func get_stat(stat: StringName) -> float:
	if _cache.has(stat):
		return _cache[stat]
	var flat: float = _base.get(stat, 0.0)
	var pct := 0.0
	var mult := 1.0
	for m: Array in _mods.get(stat, []):
		match m[2]:
			FLAT: flat += m[1]
			PCT: pct += m[1]
			MULT: mult *= m[1]
	var v := flat * (1.0 + pct / 100.0) * mult
	# Aplicar la curva después de equipo y beneficios para que la ficha
	# muestre el mismo porcentaje que entra al depósito cada segundo.
	if stat == &"mana_regen" and has_flag(&"regen_arcana"):
		v = Formulas.arcane_regen(v)
	_cache[stat] = v
	return v

func has_flag(f: StringName) -> bool:
	return _flags.has(f)

func flags() -> Array[StringName]:
	return _flags.keys()

func _dirty() -> void:
	_cache.clear()
	changed.emit()
