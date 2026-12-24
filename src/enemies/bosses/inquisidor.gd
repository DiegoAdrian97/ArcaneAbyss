class_name BossInquisidor
extends Boss
## Gran Inquisidor Voss: duelista que para tus golpes y sella una escuela por unos segundos.

const PARRY_TIME := 1.6
const SEAL_TIME := 7.0

var parry_left: float = 0.0
var _last_element: StringName = &"fuego"

func _ready() -> void:
	super()
	turn_speed = 7.0
	intro_line = "Entregaste el Sello a manos equivocadas. Qué pena."
	phase_lines = {2: "Conozco tus escuelas. Todas tienen cerrojo.", 3: "Sin ceremonias, entonces."}
	EventBus.spell_cast.connect(func(spec: SpellSpec, caster: Combatant) -> void:
		if caster and caster.faction == Combatant.Faction.PLAYER:
			_last_element = spec.element)

func apply_alternate() -> void:
	super()
	display_name = "Voss, el Juramento Roto"

func boss_tick(delta: float) -> void:
	parry_left -= delta
	if parry_left > -0.5:
		overlay.set_shader_parameter(&"glow_color", Color(1.0, 0.95, 0.7))

func parry_stance(_a: Dictionary) -> void:
	parry_left = PARRY_TIME
	play(&"block")
	EnemyFx.sound(self, "parada_perfecta", global_position)
	EnemyFx.burst(self, combatant.aim_point() + facing() * 0.6, Color(1.0, 0.95, 0.7), 24, 2.0)

## La guardia solo cubre el frente: rodearlo la anula.
func filter_hit(hit: HitInfo) -> bool:
	if parry_left > 0.0 and fighting and _invulnerable <= 0.0 and not hit.tags.has(&"dot") and is_frontal(hit):
		var src: Combatant = hit.source if is_instance_valid(hit.source) else null
		if src and hit.tags.has(&"proyectil"):
			var dir := src.aim_point() - combatant.aim_point()
			EnemyProjectile.fire(self, combatant, combatant.aim_point() + dir.normalized(), dir, 22.0,
				Formulas.enemy_damage(def.base_damage, level), hit.element)
		elif src and hit.tags.has(&"melee"):
			_cooldowns.erase("estocada")
			_global_cd = 0.0
			parry_left = 0.0
		EnemyFx.sound(self, "parada_perfecta", global_position)
		return false
	return super(hit)

## Sella la última escuela que usaste, nunca la única que tenés.
func seal_school(_a: Dictionary) -> void:
	if target == null:
		return
	var known := GameSession.character.runes.filter(func(r: StringName) -> bool: return r in SpellFactory.ELEMENTS)
	if known.size() == 1:
		return
	if SchoolSeals.seal(target, _last_element, SEAL_TIME):
		EventBus.toast.emit("Sellado: %s (%d s)" % [String(_last_element), int(SEAL_TIME)], &"mal")
		EnemyFx.sound(self, "reja_sube", global_position)
		EnemyFx.burst(self, target.aim_point(), EnemyFx.color(_last_element), 36, 3.0)
