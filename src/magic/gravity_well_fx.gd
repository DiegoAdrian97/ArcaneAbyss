class_name GravityWellFx
extends Node3D
## Lo que un pozo de gravedad levanta del piso: piedras y escombros que giran en el aire y al soltarse
## caen y golpean. Hijo del área; el tirón a los enemigos lo hace SpellArea.

const ROCKS := 10
const MAX_WELLS := 3

var area: SpellArea
var _rocks: Array[MeshInstance3D] = []
var _age := 0.0
var _dropped := false

static func dress(a: SpellArea) -> void:
	if a.get_tree().get_nodes_in_group(&"pozos_fx").size() >= MAX_WELLS:
		return
	var w := GravityWellFx.new()
	w.area = a
	w.add_to_group(&"pozos_fx")
	a.add_child(w)
	w._build()

func _build() -> void:
	VfxElements.seed_rng(41)
	var r := maxf(area.radius, 1.5)
	for i in ROCKS:
		var rock := VfxElements.rock(self, &"gravedad", VfxElements.rf(0.08, 0.24), Vector3.ZERO)
		rock.set_meta(&"orbit", Vector3(VfxElements.rf(0.3, 0.95) * r, VfxElements.rf(0.6, 2.4), TAU * i / ROCKS))
		_rocks.append(rock)
	var dust := VfxNode.new()
	dust.mine = true
	add_child(dust)
	VfxParticles.add(dust, &"orbit_rocks", &"gravedad", 0.7, r * 0.6, 1.2, false, Vector3(0, 0.9, 0))
	VfxParticles.add(dust, &"inward", &"gravedad", 1.0, r, 0.8, false, Vector3(0, 0.8, 0), {"flat": 0.4})
	_step(0.0)

func _process(delta: float) -> void:
	_step(delta)

func _step(delta: float) -> void:
	_age += delta
	var rise := smoothstep(0.0, 0.9, _age)
	for rock in _rocks:
		var o: Vector3 = rock.get_meta(&"orbit")
		var a := o.z + _age * (2.6 - o.x * 0.25)
		var d := o.x * (1.0 - 0.35 * rise)
		rock.position = Vector3(cos(a) * d, 0.05 + o.y * rise + 0.12 * sin(_age * 3.0 + o.z), sin(a) * d)
		rock.rotate_x(delta * 3.0)
	for chunk: Node in get_tree().get_nodes_in_group(&"escombros"):
		var c := chunk as Node3D
		if c and c.global_position.distance_to(global_position) < area.well_radius:
			c.set(&"velocity", (global_position + Vector3.UP * 1.8 - c.global_position) * 2.5)

## El pozo se cierra: todo lo levantado se cae y aplasta a quien esté abajo.
func drop() -> void:
	if _dropped or not is_inside_tree():
		return
	_dropped = true
	var fall := VfxNode.new(1.2)
	SpellVfx.effects_root().add_child(fall)
	fall.global_transform = global_transform
	var rocks: Array[MeshInstance3D] = []
	var top: Array[float] = []
	for rock in _rocks:
		rock.reparent(fall)
		rocks.append(rock)
		top.append(rock.position.y)
	_rocks.clear()
	fall.tracks.append(func(age: float, _d: float) -> void:
		for i in rocks.size():
			rocks[i].position.y = maxf(0.05, top[i] - 8.0 * age * age))
	var src := area.caster
	if src and area.spec.damage > 0.0:
		for c: Combatant in MagicUtil.hostiles(area.faction, global_position, area.radius):
			var h := HitInfo.make(src, area.spec.damage * 0.25, &"gravedad", [&"reflejo", &"caida"])
			h.can_crit = false
			h.dodgeable = false
			h.stagger = 30.0
			c.receive(h)
	MagicUtil.sfx("impacto_piedra", global_position)
