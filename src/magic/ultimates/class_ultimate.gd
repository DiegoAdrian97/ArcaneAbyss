extends Ultimate

# Cada pulso se resuelve una vez, incluso si un cuadro abarca varios intervalos.
const KIT := {
	"Guerrero": [&"bastion", "Bastión de hierro", &"electricidad", "Ganás un escudo del 25 % de tu vida máxima. Tres golpes a tu alrededor repelen a los enemigos. El último golpe alcanza más lejos."],
	"Asesino": [&"sentencia", "Sentencia de sangre", &"oscuridad", "Marcás al enemigo más herido en 14 m. Seis cortes se concentran en él. El último es más fuerte si le queda menos del 35 % de vida."],
	"Ninja": [&"mil_sombras", "Danza de las mil sombras", &"oscuridad", "Una sombra golpea a cada enemigo en 12 m, hasta ocho objetivos. Tras un segundo, las sombras repiten el ataque desde donde estés."],
	"Arcano": [&"supernova", "Supernova", &"fuego", "Concentrás tres pulsos sobre el punto elegido y detonás una explosión de 9 m. En la rama Criomante, la supernova es de hielo."],
	"Mentalista": [&"singularidad", "Singularidad", &"gravedad", "Abrís un pozo de 10 m que atrae a los enemigos durante cuatro segundos. El núcleo colapsa e inflige daño en 5 m."],
	"Druida": [&"santuario", "Santuario del bosque", &"arcano", "Plantás un santuario durante seis segundos. Cada segundo recuperás un 5 % de tu vida máxima si seguís dentro y las raíces dañan a los enemigos en 8 m."]
}

var _pulse := 0
var _next := 0.0
var _marked: Combatant
var _power := 1.0

func _begin(origin: Vector3, dir: Vector3) -> void:
	for flag: StringName in [&"def_elemental", &"def_dragon", &"def_tormenta"]:
		if owner_c.stats.has_flag(flag):
			_power += 0.15
	spec.damage *= _power
	if role in ["Arcano", "Mentalista"]:
		global_position = MagicUtil.aim_ground(self, owner_c.world_position(), origin, dir, Formulas.MAX_CAST_RANGE)
		SpellVfx.telegraph(global_position, 9.0 if role == "Arcano" else 10.0, 1.5, spec.color)
	if role == "Guerrero":
		owner_c.add_shield(owner_c.max_health() * 0.25)
	if role == "Druida":
		spec.color = Color("6cce72")
	if role == "Asesino":
		_marked = weakest(owner_c)
	left = 6.5
	_update(0.0)

static func weakest(source: Combatant) -> Combatant:
	var best: Combatant
	for target in MagicUtil.hostiles(source.faction, source.world_position(), 14.0,source):
		if best == null or target.health / target.max_health() < best.health / best.max_health():
			best = target
	return best

func _update(delta: float) -> void:
	_next -= delta
	while _next <= 0.0 and not _over:
		_pulse += 1
		var at := global_position
		match role:
			"Guerrero":
				at = owner_c.world_position()
				var radius := 8.0 if _pulse == 3 else 5.0
				wave(at, radius)
				blast(at, radius, 6.0 if _pulse == 3 else 3.0)
				_next += 0.7
				if _pulse == 3: finish()
			"Asesino":
				if not is_instance_valid(_marked) or _marked.dead:
					finish()
					return
				at = _marked.world_position()
				EventBus.coop_visual.emit(spec,"burst",at,Vector3.ZERO,0.0)
				Look.descarga(role, spec.color, at)
				var execute := _marked.health < _marked.max_health() * 0.35
				strike(_marked, (12.0 if execute else 6.0) if _pulse == 6 else 2.2, at)
				_next += 0.18
				if _pulse == 6: finish()
			"Ninja":
				at = owner_c.world_position()
				wave(at, 12.0)
				for target: Combatant in foes(at, 12.0).slice(0, 8):
					EventBus.coop_visual.emit(spec,"burst",target.world_position(),Vector3.ZERO,0.0)
					Look.descarga(role, spec.color, target.world_position())
					strike(target, 4.5, at)
				_next += 1.0
				if _pulse == 2: finish()
			"Arcano":
				if _pulse == 4:
					wave(at, 9.0)
					blast(at, 9.0, 13.0)
					finish()
				else:
					wave(at, 4.0)
					for target in foes(at, 4.0):
						strike(target, 1.0, at)
					_next += 0.5
			"Mentalista":
				if _pulse == 9:
					wave(at, 5.0)
					blast(at, 5.0, 7.0)
					finish()
				else:
					wave(at, 10.0)
					for target in foes(at, 10.0):
						MagicUtil.pull_to(target, at, 3.0)
						strike(target, 0.65, at)
					_next += 0.5
			"Druida":
				wave(at, 8.0)
				if not owner_c.has_meta("coop_guest") and at.distance_to(owner_c.world_position()) <= 8.0:
					owner_c.heal(owner_c.max_health() * 0.05)
				for ally: Combatant in MagicUtil.allies(owner_c.faction,at,8.0,owner_c):
					if ally != owner_c and (ally.peer_id or (owner_c.peer_id and ally == GameSession.player_combatant())):
						ally.heal(ally.max_health()*0.05)
				for target in foes(at, 8.0):
					strike(target, 1.2, at)
				_next += 1.0
				if _pulse == 6: finish()
			_:
				finish()
