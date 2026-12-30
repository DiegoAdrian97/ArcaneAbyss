extends Node
## Dos procesos reales ENet. Los archivos de prueba se escriben bajo build/.
const Party := preload("res://src/multiplayer/party.gd")
const Rescue := preload("res://src/multiplayer/rescue.gd")
const Trade := preload("res://src/multiplayer/trade.gd")

class Owner extends Node:
	var zone := "valle"
	var shared := {"expires":1}
	var rescue: Node

var net := Party.new()
var owner_ := Owner.new()
var rescue := Rescue.new()
var trade := Trade.new()
var hero: Combatant
var host := false
var started := 0
var clock := 0.0
var invited := false
var watched := false
var trade_done := false
var down_once := false
var revived := false
var wipe := false
var requested := false
var sequence := 0
var result := 0
var root: Window:
	get:
		return get_tree().root

func quit(code: int) -> void:
	get_tree().quit(code)

func _ready() -> void:
	_begin.call_deferred()

func _begin() -> void:
	host = OS.get_cmdline_user_args()[0]=="host"
	var who := "host" if host else "guest"
	SaveService.autosave_enabled = true
	SaveService.dir = ProjectSettings.globalize_path("res://build/group_integration/"+who)
	GameSession.new_game(3,who,&"normal")
	GameSession.character.inventory.clear()
	GameSession.character.resources[&"oro"] = 100
	var it := ItemInstance.new()
	it.uid = who
	it.base_id = &"daga_hierro"
	GameSession.character.inventory.append(it)
	var body := CharacterBody3D.new()
	body.position.x = 0 if host else 1
	hero = Combatant.new()
	hero.name = "Combatant"
	hero.setup(GameSession.stats,1,Combatant.Faction.PLAYER)
	body.add_child(hero)
	root.add_child(body)
	GameSession.player = body
	net.name = "TestParty"
	root.add_child(net)
	owner_.rescue = rescue
	root.add_child(owner_)
	root.add_child(rescue)
	rescue.bind(net,owner_)
	trade.ledger_path = "res://build/group_integration/"+who+"/decisions.json"
	root.add_child(trade)
	trade.bind(net,owner_)
	net.message.connect(_message)
	started = Time.get_ticks_msec()
	var err := net.start("127.0.0.1",{"name":who,"hero":"Arcano","level":1,"gear":[]},host,28502)
	if err!=OK:
		_fail("no conecta")

func _fail(reason: String) -> void:
	push_error(reason)
	result = 1
	net.stop()
	GameSession.slot = 0
	quit(1)

func _message(_id: int,line: String) -> void:
	if line=="wipe" and not host:
		wipe = true

func _process(delta: float) -> void:
	if not started:
		return
	if Time.get_ticks_msec()-started>25000:
		_fail("Tiempo agotado: "+str([net.local_id,trade.active,trade.journal(),rescue.states,revived]))
		return
	clock += delta
	if clock<0.12 or not net.local_id:
		return
	clock = 0
	net.send_pose(owner_.zone,GameSession.player.global_position,0.0,hero.health/hero.max_health(),0)
	if not host and not watched and net.members.size()==2:
		net.watch(true)
		watched = true
	if host and not invited and net.viewers.size()==1 and net.poses.size()==2:
		invited = true
		trade.invite(net.viewers.keys()[0])
	if not trade.active.is_empty() and trade.active.phase=="offer":
		if trade.active.mine.items.is_empty():
			trade.offer(["host" if host else "guest"],10 if host else 7)
		elif trade.active.theirs.items.size()==1 and not trade.active.accepted:
			trade.confirm()
	if trade.journal().get("commit",false) and not trade_done:
		trade_done = true
		var wanted := "guest" if host else "host"
		if GameSession.character.inventory.size()!=1 or GameSession.character.inventory[0].uid!=wanted or GameSession.resource(&"oro")!=(97 if host else 103):
			_fail("Intercambio incorrecto")
		else:
			print("PASS ENet trade ",wanted)
	if trade_done and not host and not down_once:
		if rescue.intercept(hero,hero.health+1):
			hero.health = 1
			down_once = true
	if host and trade_done and not requested and net.viewers.size()==1:
		var id: int = net.viewers.keys()[0]
		if rescue.deadlines.has(id):
			requested = true
			rescue.start_revive(id)
	if not host and down_once and not rescue.down and not revived and hero.health>1:
		revived = true
		print("PASS ENet revive")
		net.say("revived")
	if host and requested and rescue.deadlines.is_empty() and not wipe:
		wipe = true
		net.say("wipe")
		if rescue.intercept(hero,hero.health+1):
			hero.health = 1
	if not host and wipe and revived and not rescue.down and not hero.dead:
		rescue.intercept(hero,hero.health+1)
	if wipe and hero.dead:
		if int(GameSession.character.stats_log.get(&"muertes",0))!=1:
			_fail("Penalización de muerte repetida")
			return
		print("PASS ENet wipe")
		started = 0
		_finish.call_deferred()
	return

func _finish() -> void:
	await get_tree().create_timer(0.5).timeout
	net.stop()
	GameSession.slot = 0
	quit(result)
