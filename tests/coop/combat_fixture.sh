cat > "$stage/bus.gd" <<'GD'
extends Node
signal spell_cast(s,c)
signal basic_released(kind)
signal actor_damaged(target,hit,result)
GD
cat > "$stage/router.gd" <<'GD'
extends Node
var busy:=false
GD
cat > "$stage/session.gd" <<'GD'
extends Node
var character := CharacterState.new()
var player:Player
func player_combatant():return null
GD
cat > "$stage/character.gd" <<'GD'
class_name CharacterState
var hero_class: String
var level:=5
GD
cat > "$stage/formulas.gd" <<'GD'
class_name Formulas
const BASE_MANA=100
const MANA_PER_LEVEL=1
GD
cat > "$stage/player.gd" <<'GD'
class_name Player
extends Node3D
var combatant:=Combatant.new()
func aim_dir()->Vector3:return Vector3.FORWARD
func eye_position()->Vector3:return Vector3.UP
GD
cat > "$stage/hit.gd" <<'GD'
class_name HitInfo
var source:Combatant
var tags: Array[StringName]=[]
var amount:=0.0
GD
cat > "$stage/result.gd" <<'GD'
class_name HitResult
var final:=0.0
GD
cat > "$stage/life.gd" <<'GD'
class_name Combatant
extends Node
var health:=75.0
var dead:=false
func body():return get_parent()
func max_health():return 100.0
func aim_point()->Vector3:return get_parent().global_position+Vector3.UP
func receive(h:HitInfo)->HitResult:
	var r:=HitResult.new()
	r.final=h.amount
	health-=r.final
	return r
GD
cat > "$stage/spec.gd" <<'GD'
class_name SpellSpec
var key:StringName
var basic:=false
var physical:=false
var form:StringName
var element:StringName
var range:=20.0
var cooldown:=1.0
var speed:=18.0
var color:=Color.BLUE
var damage:=11.0
var valid:=true
var cost:=10.0
var radius:=2.0
var technique:=""
func make_hit(_c)->HitInfo:
	var h:=HitInfo.new()
	h.amount=damage
	return h
GD
cat > "$stage/spells.gd" <<'GD'
class_name SpellFactory
class Kit:
	const RESOURCES={"Arcano":"Maná"}
	static func allowed(c,k):return c.level>1 and k in [&"fuego.proyectil.cl_Arcano_0",&"hielo.rayo.cl_Arcano_1",&"fuego.area.cl_Arcano_2"]
static func build(_a,b,_c,_d,_e)->SpellSpec:
	var s:=SpellSpec.new()
	s.form=b
	return s
static func shared_cooldown(_s):return 0.25
GD
cat >>"$stage/project.godot" <<'GD'
GameSession="*res://session.gd"
EventBus="*res://bus.gd"
SceneRouter="*res://router.gd"
GD
cp src/multiplayer/combat.gd "$stage/"
