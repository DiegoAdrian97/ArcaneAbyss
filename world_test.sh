set -eu
cd "$(dirname "$0")"
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/src/enemies"
cat > "$stage/db.gd" <<'FIXTURE'
extends Node
func get_def(_a,_b): return EnemyDefinition.new()
FIXTURE
cat > "$stage/def.gd" <<'FIXTURE'
class_name EnemyDefinition
extends Resource
var id := &"lobo"
var boss := false
FIXTURE
cat > "$stage/enemy.gd" <<'FIXTURE'
class_name Enemy
extends CharacterBody3D
var def := EnemyDefinition.new()
var uid := &"wolf_01"
var model := Node3D.new()
var anim: AnimationPlayer
var combatant := Life.new()
class Life:
	var dead := false
	var health := 75.0
	func max_health(): return 100.0
func _ready():
	add_child(model)
	add_to_group(&"enemies")
FIXTURE
cat > "$stage/factory.gd" <<'FIXTURE'
class_name EnemyFactory
static func _model(_a,_b)->Node3D: return Node3D.new()
FIXTURE
cat > "$stage/project.godot" <<'FIXTURE'
config_version=5
[autoload]
Database="*res://db.gd"
FIXTURE
cat > "$stage/src/enemies/regalia.gd" <<'FIXTURE'
static func weather(_a,_b): pass
FIXTURE
cat > "$stage/src/enemies/variedad.gd" <<'FIXTURE'
static func vestir(_a,_b): pass
FIXTURE
cat > "$stage/test.gd" <<'FIXTURE'
extends Node
var net := preload("res://party.gd").new()
var view := preload("res://world_view.gd").new()
var player := Node3D.new()
var host := false
var region := "valle"
var wolf := Enemy.new()
var boss := Enemy.new()
var seen := false
var removed := false
var moved := false
func _ready():
	host = OS.get_cmdline_user_args()[0] == "host"
	add_child(net)
	add_child(view)
	view.bind(net)
	add_child(player)
	add_child(wolf)
	boss.def.boss = true
	add_child(boss)
	net.start("127.0.0.1",{"name":"Ana","hero":"ninja","level":3,"gear":[]},host,28483)
	await get_tree().create_timer(0.65).timeout
	if not host:
		net.watch(true)
	await get_tree().create_timer(1.0).timeout
	if host:
		wolf.position.x = 3
		wolf.combatant.health = 42
	await get_tree().create_timer(1.0).timeout
	if host:
		wolf.combatant.dead = true
	await get_tree().create_timer(0.7).timeout
	region = "ciudad"
	await get_tree().create_timer(0.1).timeout
	if not host:
		assert(seen and moved and removed)
		assert(wolf.visible and wolf.process_mode == Node.PROCESS_MODE_INHERIT)
		print("PASS world")
	net.stop()
	get_tree().quit()

func _process(delta):
	if not net.local_id:
		return
	if Engine.get_process_frames()%4 == 0:
		net.send_pose(region,Vector3.ZERO,0.0,1.0,0)
	view.tick(region,player,delta)
	assert(boss.visible)
	if not host and view.replicas.size():
		assert(view.replicas.size() == 1 and not wolf.visible and not wolf.can_process())
		seen = true
		var actor = view.replicas.values()[0]
		if actor.position.x > 2.8 and actor.get_meta("life_label").text == "42%":
			moved = true
	elif not host and moved and view.expires:
		removed = true
FIXTURE
cat > "$stage/test.tscn" <<'FIXTURE'
[gd_scene format=3]
[ext_resource type="Script" path="res://test.gd" id="1"]
[node name="Test" type="Node"]
script = ExtResource("1")
FIXTURE
cp src/multiplayer/party.gd src/multiplayer/world_view.gd "$stage/"
cd "$stage"
godot --headless --editor --quit > import.log 2>&1
for n in host guest; do
  godot --quit-after 360 --headless --max-fps 60 test.tscn -- "$n" > "$n.log" 2>&1 &
  sleep .2
done
wait
head -15 guest.log host.log
grep -q "PASS world" guest.log
! grep -q ERROR *.log
