#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/src/multiplayer" "$stage/src/magic/ultimates"
. tests/coop/combat_fixture.sh
cp src/multiplayer/{party,invite,link,rendezvous,native_spells,spell_mirror}.gd "$stage/src/multiplayer/"
cd "$stage"
sed -i '1i config_version=5\n[autoload]\nDatabase="*res://db.gd"' project.godot
echo 'extends Node
func get_def(_a,_b):return ItemInstance.new()' >db.gd
cat >>bus.gd <<'GD'
signal coop_ultimate(c,id,origin,dir)
signal peer_gain(id,hp,mp)
signal coop_visual(s,k,a,b,r)
GD
echo "func own_flag(_a,_b):return false" >>session.gd
sed -i "/^class Kit:/a\\	static func path_for(_c)->String:return \\\"\\\"\\n	static func slug(_p):return _p" spells.gd
echo "class_name Firma
static func impacto(a,b,c):return false" >firma.gd
cat >>character.gd <<'GD'
const EQUIP_SLOTS=[&"torso"]
var equipment: Dictionary={}
var attr: Dictionary={}
var talents: Dictionary={}
var stats_log: Dictionary={}
var combat_path:=""
GD
cat >>spec.gd <<'GD'
var role:=""
var path:=""
var effect:=""
var modifier:StringName
var tier:=0
var mastery:=0
var duration:=0.0
var combo:=""
var catalyst:StringName
var stealth:=0.0
var count:=1
GD
cat >>life.gd <<'GD'
enum Faction {PLAYER}
var peer_id:=0
var peer_character:CharacterState
var hero_class:=""
var level:=1
var mana:=10.0
var stats:=StatBlock.new()
func setup(st,l,f):stats=st;level=l
func max_mana()->float:return 100.0
func world_position()->Vector3:return get_parent().global_position
func heal(n):health+=n
func restore_mana(n):mana+=n
func rebuild_peer():pass
GD
echo 'class_name StatBlock
func get_stat(_k)->float:return 10.0' >stats.gd
echo 'class_name CharacterStats
static func build(_c):return StatBlock.new()' >chars.gd
echo 'class_name SetEffects
extends Node
func refresh():pass' >sets.gd
echo 'class_name DamageSheet
static func basic_spell(_st,d,_k):return d' >damage.gd
echo 'class_name CombatController
const LIGHT=[[1,1,1,1]]
const HEAVY=[1,1,1,1]' >controller.gd
echo 'class_name ItemInstance
var category:=&"arco"
var element:=&"fuego"
var weapon_speed:=1.0
var poise:=1.0
var raw:Dictionary
func definition()->ItemInstance:return self
static func from_dict(row):
	var i:=ItemInstance.new()
	i.raw=row
	return i
func to_dict():return raw' >item.gd
echo 'var caster:SpellCaster' >>player.gd
echo 'var position:Vector3
var direction:Vector3
var knockback:float
var stagger:float
static func make(c,d,e,t):
	var h:=HitInfo.new()
	h.source=c
	h.amount=d
	return h' >>hit.gd
sed -i 's/_d,_e)/_d,_e=null)/' spells.gd
cat > caster.gd <<'GD'
class_name SpellCaster
extends Node
signal ultimate_charge_changed(v)
@onready var combatant:Combatant=get_parent().get_node("Combatant")
var channel:Node
var ult_charge:=0.0
var casts:=0
var ults:=0
func _overcharge()->Dictionary:return {"mult":2.0}
func cast(s,a,b,m)->bool:
	casts+=1
	channel=Node.new()
	add_child(channel)
	return true
func cast_ultimate(a,b,id):ults+=1
func set_aim(a,b):pass
func stop_channel():
	if channel: channel.queue_free()
	channel=null
GD
for kind in SpellArea SpellProjectile; do
echo "class_name $kind
extends Node3D
var spec: SpellSpec
var velocity:Vector3" > "$kind.gd"
done
echo 'static func activar(a,b,c):pass
static func onda(a,b,c,d):pass
static func descarga(a,b,c):pass' >src/magic/ultimates/ultimate_look.gd
echo 'class_name SpellVfx
class Art:
	static func play(a,b,c,d,e):pass
static func heal_burst(a):pass
static func spark(a):pass
static func salida(a,b,c):pass
static func impact(a,b,c):pass
static func explosion(a,b,c):pass
static func ray(a,b,c):pass
static var chains:=0
static func chain_arc(a,b,c):chains+=1
static func drain(a,b,c):pass
static func pulse(a,b,c):pass
static func beam_update(a,b,c):pass
static func projectile(a):return Node3D.new()
static func beam(a):return Node3D.new()
static func area(a):return Node3D.new()' >vfx.gd
cat >test.gd <<'GD'
extends Node
var region:="valle"
var expires:=1
var net:=preload("res://src/multiplayer/party.gd").new()
var runtime:=preload("res://src/multiplayer/native_spells.gd").new()
var host:=false
var ack:=false
func _ready():
	host=OS.get_cmdline_user_args()[0]=="host"
	add_child(net)
	add_child(runtime)
	runtime.bind(net,self)
	net.action_requested.connect(runtime.launch)
	net.restored.connect(func(h,m,_c):ack=ack or (h==7 and m==9))
	net.start("127.0.0.1",{"name":"Ana","hero":"Arcano","level":5,"gear":[]},host,28484)
	await get_tree().create_timer(0.7).timeout
	if not host:
		net.watch(true)
		var item={"uid":"x","base_id":"t","rarity":"raro","legendary_id":"","enchant":"sol","level":5,"upgrade":2,"durability":94,"count":1,"rerolls":0,"affixes":[{"id":"crit","value":7.5}]}
		var d={"role":"Arcano","level":5,"items":{"torso":item},"path":"Criomante","attr":{"voluntad":5},"talents":{"fire":2},"legacy":1,"renown":22,"mana":45.0,"charge":1.0}
		net.equip(d)
		await get_tree().create_timer(0.4).timeout
		net.request_action("fuego.proyectil.cl_Arcano_0|1.1",Vector3.FORWARD)
		await get_tree().create_timer(0.2).timeout
		net.aim(Vector3.ZERO)
		net.request_action("ult:supernova",Vector3.FORWARD)
	await get_tree().create_timer(1.3 if host else 0.8).timeout
	if host:
		assert(runtime.actors.size()==1)
		var id:int=runtime.actors.keys()[0]
		var c:=runtime.get_caster(id)
		assert(c.casts==1 and c.ults==1 and c.channel==null)
		var sheet:=c.combatant.peer_character
		assert(sheet.attr.voluntad==5 and sheet.talents.fire==2 and sheet.combat_path=="Criomante")
		assert(sheet.equipment.torso.raw.affixes[0].value==7.5 and sheet.equipment.torso.raw.enchant=="sol")
		var spec:=SpellSpec.new()
		spec.set_meta("source_peer",1)
		EventBus.coop_visual.emit(spec,"chain_arc",Vector3.ZERO,Vector3.RIGHT,0.0)
		EventBus.peer_gain.emit(id,7.0,9.0)
		print("PASS native routing")
		await get_tree().create_timer(0.65).timeout
	else:
		assert(ack and SpellVfx.chains==1)
		print("PASS recovery")
	net.stop()
	get_tree().quit()
func _process(_dt):
	if net.local_id and Engine.get_process_frames()%4==0:
		net.send_pose(region,Vector3.ZERO,0.0,0.75,0)
GD
printf '[gd_scene format=3]\n[ext_resource type="Script" path="res://test.gd" id="1"]\n[node name="Test" type="Node"]\nscript = ExtResource("1")\n' >test.tscn
godot --headless --editor --quit >import.log 2>&1
for n in host guest;do
 godot --quit-after 250 --headless --max-fps 60 test.tscn -- "$n" > "$n.log" 2>&1 &
 sleep .2
done
wait
head -15 host.log guest.log
grep -q 'PASS native' host.log
grep -q 'PASS recovery' guest.log
! grep -q ERROR *.log
