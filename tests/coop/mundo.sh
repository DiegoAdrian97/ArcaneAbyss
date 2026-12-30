#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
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
var combatant := Combatant.new()
class Life:
	var dead := false
	var health := 75.0
	func max_health(): return 100.0
func _ready():
	add_child(model)
	add_child(combatant)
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
var battle:=preload("res://combat.gd").new()
var impacts:=0
var host := false
var region := "valle"
var wolf := Enemy.new()
var boss := Enemy.new()
var behind := Enemy.new()
var seen := false
var removed := false
var moved := false
func _ready():
	host = OS.get_cmdline_user_args()[0] == "host"
	add_child(net)
	add_child(view)
	view.bind(net)
	add_child(battle)
	battle.bind(net,view)
	net.combat_fx.connect(func(_id,_z,k,_a,_b,_c,_t,_v):
		if k=="impact": impacts+=1)
	wolf.position.z=-4
	if host:
		add_child(behind)
		behind.position.x=5
		var wall:=StaticBody3D.new()
		var collider:=CollisionShape3D.new()
		collider.shape=BoxShape3D.new()
		collider.shape.size=Vector3(0.25,4,3)
		wall.add_child(collider)
		add_child(wall)
		wall.position=Vector3(2,1,0)
	else:
		behind.model.free()
		behind.combatant.free()
		behind.free()
	add_child(player)
	add_child(wolf)
	boss.def.boss = true
	add_child(boss)
	net.start("127.0.0.1",{"name":"Ana","hero":"Arcano","level":3,"gear":[]},host,28483)
	await get_tree().create_timer(0.65).timeout
	if not host:
		net.watch(true)
		await get_tree().create_timer(0.22).timeout
		net.request_action("fuego.proyectil.cl_Arcano_0",Vector3.FORWARD)
		await get_tree().create_timer(0.11).timeout
		net._action.rpc_id(1,1,"fuego.proyectil.cl_Arcano_0",Vector3.FORWARD)
		net.request_action("fuego.proyectil.cl_Arcano_0",Vector3.FORWARD)
		await get_tree().create_timer(0.12).timeout
		net.request_action("invalid",Vector3.FORWARD)
		await get_tree().create_timer(0.12).timeout
		net.request_action("magic",Vector3(0,0,-200))
		await get_tree().create_timer(0.12).timeout
		net.request_action("arrow",Vector3.RIGHT)
	await get_tree().create_timer(1.45 if host else 0.65).timeout
	if host:
		assert(behind.combatant.health==75)
		print("PASS wall")
		assert(wolf.combatant.health == 64 and impacts==1)
		print("PASS projectile")
		wolf.position.z = -2
	else:
		net.request_action("hielo.rayo.cl_Arcano_1",Vector3.FORWARD)
		await get_tree().create_timer(0.42).timeout
		net.request_action("fuego.area.cl_Arcano_2",Vector3.FORWARD)
		await get_tree().create_timer(0.42).timeout
		net.request_action("light",Vector3.FORWARD)
	await get_tree().create_timer(1.45 if host else 0.61).timeout
	if host:
		assert(impacts==4 and is_equal_approx(wolf.combatant.health,32.4))
		print("PASS ray area melee")
		wolf.position.z = -4
		wolf.position.x = 3
		wolf.combatant.health = 42
	await get_tree().create_timer(1.0).timeout
	if host:
		behind.combatant.dead = true
		wolf.combatant.dead = true
	await get_tree().create_timer(0.7).timeout
	region = "ciudad"
	await get_tree().create_timer(0.1).timeout
	if not host:
		assert(seen and moved and removed and impacts==4 and wolf.combatant.health==75)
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
		assert(view.replicas.size() == 2 and not wolf.visible and not wolf.can_process())
		seen = true
		var actor = view.replicas.values().filter(func(n): return n.position.z < -1)[0]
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
mkdir -p "$stage/src/multiplayer"; cp src/multiplayer/{invite,link,rendezvous}.gd "$stage/src/multiplayer/"
cp src/multiplayer/party.gd src/multiplayer/world_view.gd "$stage/"
. tests/coop/combat_fixture.sh
cd "$stage"
godot --headless --editor --quit > import.log 2>&1
for n in host guest; do
  godot --quit-after 500 --headless --max-fps 60 test.tscn -- "$n" > "$n.log" 2>&1 &
  sleep .2
done
wait
head -15 guest.log host.log
grep -q "PASS ray area melee" host.log
grep -q "PASS projectile" host.log
grep -q "PASS world" guest.log
! grep -q ERROR *.log
