extends "res://tests/test_case.gd"

const Plan := preload("res://src/multiplayer/trade_plan.gd")
const Rescue := preload("res://src/multiplayer/rescue.gd")
const Trade := preload("res://src/multiplayer/trade.gd")

class FakeNet extends Node:
	signal group_request(sender: int,feature: String,action: String,data: Dictionary)
	signal group_update(feature: String,action: String,data: Dictionary)
	signal changed
	const REACH := 70.0
	var local_id := 1
	var members := {1:{"name":"A"},2:{"name":"B"},3:{"name":"C"}}
	var poses := {}
	var pose_time := {}
	var viewers := {2:true,3:true}
	var sent := []
	func tell_group(target: int,feature: String,action: String,data: Dictionary) -> void:
		sent.append([target,feature,action,data.duplicate(true)])
	func ask_group(feature: String,action: String,data: Dictionary) -> void:
		group_request.emit(local_id,feature,action,data)

class RescueStub extends RefCounted:
	var deadlines := {}
	func blocked() -> bool:
		return false

class Owner extends Node:
	var zone := "valle"
	var shared := {"expires":1}
	var rescue := RescueStub.new()

func _owner() -> Node:
	var o := Owner.new()
	_nodes.append(o)
	return o

func _net() -> FakeNet:
	var n := FakeNet.new()
	for id in [1,2,3]:
		n.poses[id] = [1,"valle",Vector3(float(id-1),0,0),0.0,1.0,0]
		n.pose_time[id] = Time.get_ticks_msec()
	_nodes.append(n)
	return n

func _hero() -> Combatant:
	var body := CharacterBody3D.new()
	var c := Combatant.new()
	c.setup(GameSession.stats,1,Combatant.Faction.PLAYER)
	c.name = "Combatant"
	body.add_child(c)
	tree.root.add_child(body)
	_nodes.append(body)
	GameSession.player = body
	return c

func _piece(uid: String) -> Dictionary:
	var it := ItemInstance.new()
	it.uid = uid
	it.base_id = &"daga_hierro"
	it.level = 1
	return it.to_dict()

func test_trade_plan_preserves_items_and_gold() -> void:
	var a := _piece("a")
	var b := _piece("b")
	var inv := [a]
	var result := Plan.build(inv,100,{"items":[a],"gold":25},{"items":[b],"gold":8},40)
	eq(result.gold,83,"oro neto")
	eq(result.inventory,[b],"recibe el objeto exacto")
	eq(inv,[a],"preparar no retira el objeto")
	ok(Plan.build(inv,10,{"items":[a],"gold":25},{"items":[],"gold":0},40).is_empty(),"rechaza oro insuficiente")
	ok(Plan.build(inv,100,{"items":[],"gold":0},{"items":[b],"gold":0},1).is_empty(),"rechaza falta de espacio")
	ok(Plan.build(inv,100,{"items":[],"gold":0},{"items":[a],"gold":0},40).is_empty(),"rechaza UID duplicado")
	ok(not Plan.validate({"items":[a,a],"gold":0}),"rechaza dos veces el mismo objeto")
	ok(not Plan.validate({"items":[],"gold":-1}),"rechaza oro negativo")

func test_revival_range_channel_and_wipe() -> void:
	_hero()
	var n := _net()
	var r := Rescue.new()
	_nodes.append(r)
	r.bind(n,_owner())
	r._request(2,"rescue","down",{})
	ok(r.deadlines.has(2),"registra el derribo")
	r._request(3,"rescue","revive",{"target":2})
	ok(r.attempts.has(3),"inicia a menos de tres metros")
	n.poses[3][2] = Vector3(20,0,0)
	r._process(0.11)
	ok(not r.attempts.has(3),"moverse cancela")
	n.poses[3][2] = Vector3(2,0,0)
	r._request(3,"rescue","revive",{"target":2})
	r.attempts[3].until = 0
	r._process(0.11)
	ok(not r.deadlines.has(2),"reanimar termina el derribo")
	ok(n.sent.any(func(e): return e[0]==2 and e[2]=="revived"),"avisa al reanimado")
	r._request(2,"rescue","down",{})
	r.deadlines[2] = 0
	r._process(0.11)
	ok(n.sent.any(func(e): return e[0]==2 and e[2]=="dead"),"agotamiento de tiempo")
	n.members.erase(3)
	r._request(1,"rescue","down",{})
	r._request(2,"rescue","down",{})
	r._process(0.11)
	ok(r.deadlines.is_empty(),"derrota termina todos los derribos")
	ok(n.sent.any(func(e): return e[2]=="dead" and e[3].get("wipe",false)),"avisa derrota de grupo")

func _trader(n: FakeNet) -> Node:
	var t := Trade.new()
	t.ledger_path = "res://build/group_trade_%d.json" % Time.get_ticks_usec()
	t.bind(n,_owner())
	_nodes.append(t)
	return t

func test_confirmation_revisions_and_cancel() -> void:
	var n := _net()
	var t := _trader(n)
	t._request(1,"trade","invite",{"target":2})
	var id: String = t.desk.id
	t._request(1,"trade","confirm",{"id":id,"revision":0})
	ok(t.desk.confirmed.has(1),"primera confirmaci�n")
	t._request(2,"trade","offer",{"id":id,"offer":{"items":[],"gold":10}})
	ok(t.desk.confirmed.is_empty(),"cambiar oferta borra las confirmaciones")
	t._request(1,"trade","confirm",{"id":id,"revision":0})
	ok(t.desk.confirmed.is_empty(),"ignora revisi�n vieja")
	t._request(1,"trade","cancel",{"id":id})
	eq(t.decisions[id],false,"cancelaci�n persistida")
	ok(t.desk.is_empty(),"libera el intercambio")

func test_trade_apply_once_and_recover() -> void:
	SaveService.dir = ProjectSettings.globalize_path("res://build/test_group_saves")
	SaveService.autosave_enabled = true
	GameSession.slot = 3
	GameSession.character.resources[&"oro"] = 100
	var n := _net()
	var t := _trader(n)
	var a := ItemInstance.from_dict(_piece("a"))
	var b := _piece("b")
	GameSession.character.inventory = [a]
	t.active = {"id":"test-tx","authority":t.authority,"phase":"offer","mine":{"items":[a.to_dict()],"gold":30},"theirs":{"items":[b],"gold":5}}
	t._prepare({"id":"test-tx","mine":{"items":[a.to_dict()],"gold":30},"theirs":{"items":[b],"gold":5}})
	ok(t.locked(),"preparaci�n persiste y bloquea")
	eq(InventoryService.remove("a"),null,"no puede gastar el objeto reservado")
	GameSession.add_resource(&"oro",7)
	t._decision({"id":"test-tx","commit":true})
	eq(GameSession.resource(&"oro"),82,"conserva el oro ganado mientras esperaba")
	eq(GameSession.character.inventory[0].uid,"b","aplica el intercambio")
	t._decision({"id":"test-tx","commit":true})
	eq(GameSession.resource(&"oro"),82,"repetir la decisi�n no duplica")
	eq(GameSession.character.inventory.size(),1,"un solo objeto")
	GameSession.slot = 0
	SaveService.autosave_enabled = false

func test_prepared_trade_survives_reload_and_abort() -> void:
	SaveService.dir = ProjectSettings.globalize_path("res://build/test_group_saves")
	SaveService.autosave_enabled = true
	GameSession.slot = 3
	var n := _net()
	var t := _trader(n)
	var a := ItemInstance.from_dict(_piece("a"))
	GameSession.character.inventory = [a]
	t.active = {"id":"aborted","authority":t.authority,"phase":"offer","mine":{"items":[a.to_dict()],"gold":0},"theirs":{"items":[],"gold":0}}
	t._prepare({"id":"aborted","mine":{"items":[a.to_dict()],"gold":0},"theirs":{"items":[],"gold":0}})
	ok(t.locked(),"preparado")
	var raw := GameSession.character.to_dict()
	GameSession.character = CharacterState.from_dict(JSON.parse_string(JSON.stringify(raw)))
	ok(t.locked(),"preparaci�n sigue despu�s de cargar")
	t._request(1,"trade","recover",{"id":"aborted","authority":t.authority})
	ok(t.decisions.has("aborted") and t.decisions.aborted==false,"sin commit durable recupera cancelaci�n")
	t._decision({"id":"aborted","commit":false})
	eq(GameSession.character.inventory[0].uid,"a","no pierde su objeto")
	ok(not t.locked(),"desbloquea")
	GameSession.slot = 0
	SaveService.autosave_enabled = false


func test_exchange_screen_preserves_merchant() -> void:
	var merchant := load("res://scenes/ui/comercio.tscn") as PackedScene
	ok(merchant!=null,"comercio de vendedores sigue disponible")
	var scene := load("res://scenes/ui/intercambio.tscn") as PackedScene
	ok(scene!=null,"pantalla de intercambio carga")
	var window := scene.instantiate() as Control
	tree.root.add_child(window)
	ok(window.get("summary") is Label,"muestra la oferta")
	ok((window.get("confirm_button") as Button).disabled,"sin oferta no confirma")
	tree.root.remove_child(window)
	window.free()
