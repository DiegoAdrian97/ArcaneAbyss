extends Node
## Confirmación por revisión y decisión persistida antes de aplicar ambos inventarios.
signal changed
const Store := preload("res://src/multiplayer/trade_store.gd")
const Plan := preload("res://src/multiplayer/trade_plan.gd")
const KEY := &"coop_trade_pending"
const LEDGER := "user://coop_trade/decisions.json"
var ledger_path := LEDGER
var authority := ""
var net
var coop
var active := {}
var desk := {}
var decisions := {}
var message := ""
var slot := -1
var counter := 0
var wait := 0.0

func bind(channel: Node, owner_: Node) -> void:
	net = channel
	coop = owner_
	process_mode = PROCESS_MODE_ALWAYS
	net.group_request.connect(_request)
	net.group_update.connect(_update)
	net.changed.connect(_membership)
	decisions = Store.read(ledger_path)

	authority = str(decisions.get("__authority",""))
	if authority.is_empty():
		authority = "%d-%d-%d" % [Time.get_unix_time_from_system(),Time.get_ticks_usec(),randi()]
		decisions["__authority"] = authority
		if Store.write(ledger_path,decisions)!=OK:
			authority = ""

func journal() -> Dictionary:
	if not GameSession.character:
		return {}
	var data: Variant = GameSession.character.stats_log.get(KEY,{})
	return data if data is Dictionary else {}

func locked() -> bool:
	return journal().get("state","") == "prepared"

func _near(a: int,b: int) -> bool:
	if Coop.duel.fighting(a) or Coop.duel.fighting(b) or not net.members.has(a) or not net.members.has(b):
		return false
	if not net.poses.has(a) or not net.poses.has(b):
		return false
	if (a!=1 and Time.get_ticks_msec()-int(net.pose_time.get(a,0))>1500) or (b!=1 and Time.get_ticks_msec()-int(net.pose_time.get(b,0))>1500):
		return false
	var p: Array = net.poses[a]
	var q: Array = net.poses[b]
	return p[1]!="" and p[1]==q[1] and p[4]>0 and q[4]>0 and p[2].distance_to(q[2])<=5 and (a==1 or net.viewers.has(a)) and (b==1 or net.viewers.has(b)) and not coop.rescue.deadlines.has(a) and not coop.rescue.deadlines.has(b)

func invite(target: int) -> void:
	if not locked() and not GameSession.in_combat and not coop.rescue.blocked():
		net.ask_group("trade","invite",{"target":target})

func offer(uids: Array, gold: int) -> void:
	if locked() or active.is_empty() or active.get("phase","")!="offer":
		return
	var rows := []
	for uid: Variant in uids:
		var it: ItemInstance = null
		for item: ItemInstance in GameSession.character.inventory:
			if item.uid==str(uid):
				it = item
		if not it or not _allowed_item(it):
			_note("Ese objeto no se puede intercambiar.")
			return
		rows.append(it.to_dict())
	var value := {"items":rows,"gold":gold}
	if not Plan.validate(value) or gold>GameSession.resource(&"oro"):
		_note("Revisá los objetos y el oro ofrecido.")
		return
	net.ask_group("trade","offer",{"id":active.id,"offer":value})

func confirm() -> void:
	if not active.is_empty() and not locked():
		net.ask_group("trade","confirm",{"id":active.id,"revision":active.revision})

func cancel() -> void:
	if not active.is_empty():
		net.ask_group("trade","cancel",{"id":active.id})

func _allowed_item(it: ItemInstance) -> bool:
	var d := it.definition()
	return d!=null and not it.favorite and not d.tags.has(&"mision") and not d.tags.has(&"ligado") and not d.tags.has(&"no_comerciable")

func _note(text: String) -> void:
	message = text
	EventBus.toast.emit(text,&"info")
	changed.emit()

func _request(sender: int,feature: String,action: String,data: Dictionary) -> void:
	if feature!="trade":
		return
	if action=="recover":
		var tx := str(data.get("id",""))
		if str(data.get("authority",""))!=authority or authority.is_empty():
			net.tell_group(sender,"trade","waiting",{})
			return
		if not decisions.has(tx) and (desk.is_empty() or desk.id!=tx) and Store.is_current(ledger_path):
			decisions[tx] = false
			if Store.write(ledger_path,decisions)!=OK:
				decisions.erase(tx)
		if decisions.has(tx):
			net.tell_group(sender,"trade","decision",{"id":tx,"commit":decisions[tx]})
		else:
			net.tell_group(sender,"trade","waiting",{})
		return
	if action=="invite":
		var other := int(data.get("target",0))
		if authority.is_empty() or not desk.is_empty() or other==sender or not _near(sender,other):
			net.tell_group(sender,"trade","error",{"text":"Acercate al compañero. Solo puede haber un intercambio activo."})
			return
		counter += 1
		var tx := "%d-%d-%d" % [Time.get_unix_time_from_system(),Time.get_ticks_usec(),counter]
		desk = {"id":tx,"authority":authority,"a":sender,"b":other,"revision":0,"offers":{sender:{"items":[],"gold":0},other:{"items":[],"gold":0}},"confirmed":{},"ready":{},"phase":"offer","until":Time.get_ticks_msec()+120000}
		_publish()
		return
	if desk.is_empty() or sender not in [desk.a,desk.b] or str(data.get("id",""))!=desk.id:
		return
	if action=="cancel":
		_decide(false)
	elif action=="offer" and desk.phase=="offer":
		var value: Variant = data.get("offer")
		if not value is Dictionary or not Plan.validate(value):
			return
		for row: Dictionary in value.items:
			if not _allowed_item(ItemInstance.from_dict(row)):
				return
		desk.offers[sender] = value
		desk.revision += 1
		desk.confirmed.clear()
		_publish()
	elif action=="confirm" and desk.phase=="offer" and int(data.get("revision",-1))==desk.revision:
		if not _near(desk.a,desk.b):
			_decide(false)
			return
		desk.confirmed[sender] = true
		_publish()
		if desk.confirmed.size()==2:
			desk.phase = "prepare"
			desk.until = Time.get_ticks_msec()+15000
			for id: int in [desk.a,desk.b]:
				var other: int = desk.b if id==desk.a else desk.a
				net.tell_group(id,"trade","prepare",{"id":desk.id,"mine":desk.offers[id],"theirs":desk.offers[other]})
	elif action=="ready" and desk.phase=="prepare":
		desk.ready[sender] = true
		if desk.ready.size()==2:
			_decide(true)
	elif action=="reject":
		_decide(false)

func _publish() -> void:
	for id: int in [desk.a,desk.b]:
		var other: int = desk.b if id==desk.a else desk.a
		net.tell_group(id,"trade","offer",{"id":desk.id,"authority":authority,"peer":other,"mine":desk.offers[id],"theirs":desk.offers[other],"revision":desk.revision,"accepted":desk.confirmed.has(id),"peer_accepted":desk.confirmed.has(other),"phase":desk.phase})

func _decide(commit: bool) -> void:
	if desk.is_empty():
		return
	var tx: String = desk.id
	decisions[tx] = commit
	if Store.write(ledger_path,decisions)!=OK:
		decisions.erase(tx)
		desk.until = Time.get_ticks_msec()+3000
		return
	var recipients := [desk.a,desk.b]
	desk = {}
	for id: int in recipients:
		net.tell_group(id,"trade","decision",{"id":tx,"commit":commit})

func _prepare(data: Dictionary) -> void:
	var tx := str(data.get("id",""))
	if locked():
		if journal().id==tx:
			net.ask_group("trade","ready",{"id":tx})
		return
	if active.get("id","")!=tx or GameSession.in_combat or coop.rescue.blocked() or GameSession.slot<=0 or data.get("mine",{})!=active.get("mine",{}) or data.get("theirs",{})!=active.get("theirs",{}):
		net.ask_group("trade","reject",{"id":tx})
		return
	var inventory := []
	var owned := {}
	var c := GameSession.character
	for it: ItemInstance in c.inventory:
		inventory.append(it.to_dict())
	for it: ItemInstance in c.stash:
		owned[it.uid] = true
	for it: ItemInstance in c.equipment.values():
		owned[it.uid] = true
	for row: Dictionary in data.theirs.items:
		if owned.has(row.uid) or not _allowed_item(ItemInstance.from_dict(row)):
			net.ask_group("trade","reject",{"id":tx})
			return
	var plan := Plan.build(inventory,GameSession.resource(&"oro"),data.mine,data.theirs,CharacterState.INVENTORY_SIZE)
	if plan.is_empty():
		_note("No hay espacio o cambió el contenido del inventario.")
		net.ask_group("trade","reject",{"id":tx})
		return
	c.stats_log[KEY] = {"state":"prepared","id":tx,"after":plan,"coordinator":active.authority,"gold_before":GameSession.resource(&"oro")}
	if SaveService.save(GameSession.slot)!=OK:
		c.stats_log.erase(KEY)
		net.ask_group("trade","reject",{"id":tx})
		return
	active.phase = "prepare"
	net.ask_group("trade","ready",{"id":tx})
	changed.emit()

func _decision(data: Dictionary) -> void:
	var j := journal()
	var tx := str(data.get("id",""))
	if j.get("id","")!=tx:
		if active.get("id","")==tx:
			active.clear()
			_note("Intercambio cancelado.")
		return
	if j.get("state","")!="prepared":
		return
	var c := GameSession.character
	var before_inventory := c.inventory.duplicate()
	var before_gold := GameSession.resource(&"oro")
	var before_unsecured := c.unsecured.duplicate(true)
	if data.get("commit")==true:
		var incoming: Array[ItemInstance] = []
		for row: Dictionary in j.after.inventory:
			incoming.append(ItemInstance.from_dict(row))
		c.inventory = incoming
		c.resources[&"oro"] = maxi(0,before_gold+int(j.after.gold)-int(j.gold_before))
		if c.unsecured.has(&"oro"):
			c.unsecured[&"oro"] = mini(c.unsecured[&"oro"],int(c.resources[&"oro"]))
	c.stats_log[KEY] = {"state":"done","id":tx,"commit":data.get("commit")==true}
	if SaveService.save(GameSession.slot)!=OK:
		c.inventory = before_inventory
		c.resources[&"oro"] = before_gold
		c.unsecured = before_unsecured
		c.stats_log[KEY] = j
		_note("No se pudo guardar. El intercambio sigue pendiente de recuperación.")
		return
	active.clear()
	EventBus.inventory_changed.emit()
	EventBus.resource_changed.emit(&"oro",GameSession.resource(&"oro"),GameSession.resource(&"oro")-before_gold)
	_note("Intercambio completado." if data.get("commit")==true else "Intercambio cancelado. Conservás tus objetos y tu oro.")

func _update(feature: String,action: String,data: Dictionary) -> void:
	if feature!="trade":
		return
	match action:
		"offer":
			if not locked():
				active = data
		"prepare": _prepare(data)
		"decision": _decision(data)
		"error": _note(str(data.get("text","No se pudo intercambiar.")))
		"waiting": message = "Pendiente de recuperar. Volvé a conectarte con el anfitrión original."
	changed.emit()

func _membership() -> void:
	if net.local_id==1 and not desk.is_empty() and (not net.members.has(desk.a) or not net.members.has(desk.b)):
		_decide(false)
	if not net.local_id:
		active.clear()
		changed.emit()

func _process(delta: float) -> void:
	if slot!=GameSession.slot:
		slot = GameSession.slot
		active.clear()
	wait += delta
	if wait<1:
		return
	wait = 0
	if net.local_id==1 and not desk.is_empty():
		if Time.get_ticks_msec()>=desk.until or not _near(desk.a,desk.b):
			_decide(false)
	if locked() and net.local_id:
		net.ask_group("trade","recover",{"id":journal().id,"authority":journal().get("coordinator","")})
