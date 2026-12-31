extends Node
## Vista temporal de la campaña anfitriona. Nunca se guarda sobre la campaña del invitado.
signal changed
var environment := {}
var conversation := {}
var conversation_stamp := 0
var displaying := false
var net
var coop
var sheet: CharacterState
var flags := {}
var revision := 0
var stamp := 0
var expires := 0
var elapsed := 0.0
var _followed := false

func bind(channel: Node, owner_: Node) -> void:
	net = channel
	coop = owner_
	net.group_request.connect(_request)
	net.group_update.connect(_receive)
	net.changed.connect(_session)
	EventBus.subtitle.connect(_subtitle)

func following() -> bool:
	return net and net.local_id>1 and net.viewing and coop.shared.expires>0 and sheet!=null and Time.get_ticks_msec()<expires

## La hora y el clima del anfitrión se quedan mientras dure la visita: si un cuadro tarda, el cielo no vuelve al propio.
func under_host_sky() -> bool:
	return net != null and net.local_id>1 and net.viewing and not environment.is_empty()

func _sky(next: Variant) -> void:
	if not next is Dictionary or not next.get("hour") is float or not is_finite(next.hour) or not next.get("day") is int or next.day<1 or not next.get("weather") is String:
		return
	next.hour = clampf(next.hour,0.0,23.999)
	var old := StringName(environment.get("weather",""))
	environment = next
	if StringName(next.get("weather",""))!=old:
		EventBus.weather_changed.emit(StringName(next.get("weather","despejado")))

func _session() -> void:
	if net.local_id==0 or not net.viewing:
		var visited := not environment.is_empty()
		environment.clear()
		if visited and GameSession.world:
			EventBus.weather_changed.emit(GameSession.world.weather)
		_clear()
		if net.local_id==0:
			revision = 0
			stamp = 0
			conversation_stamp = 0

func _clear() -> void:
	if UiManager.current==&"dialogo" and UiManager._screen and (UiManager._screen.get("data") as Dictionary).has("shared_text"):
		UiManager.close()
	conversation.clear()
	if sheet:
		sheet = null
		for node in get_tree().get_nodes_in_group(&"npcs"):
			(node as Npc).update_marker()
		flags.clear()
		QuestPlaces.forget()
		changed.emit()

func _process(delta: float) -> void:
	if net.local_id>1:
		var now := following()
		if now and not _followed: # las marcas pueden haber llegado antes que la vista de su mundo
			changed.emit()
		_followed = now
		if sheet and not now:
			_clear()
		return
	if net.local_id!=1 or coop.zone.is_empty() or not GameSession.character:
		return
	elapsed += delta
	if elapsed<0.3:
		return
	elapsed = 0
	var c := GameSession.character
	var data := {"quests":c.quests,"decisions":c.decisions,"level":c.level,"hero_class":c.hero_class,"combat_path":c.combat_path,"reputation":c.reputation,"resources":c.resources,"runes":c.runes,"flags":GameSession.world.flags}
	var next := hash(data)
	if next!=stamp:
		stamp = next
		revision += 1
	var sky := {"hour":GameSession.world.hour,"day":GameSession.world.day,"weather":String(GameSession.world.weather)}
	for id: int in net.viewers:
		if net.in_encounter(id,coop.zone):
			net.tell_group(id,"story","frame",{"revision":revision,"zone":coop.zone,"data":data,"environment":sky})
		else:
			net.tell_group(id,"story","sky",sky)
	_dialogue_poll()

func _receive(feature: String, action: String,data: Dictionary) -> void:
	if feature!="story" or net.local_id<=1 or not net.viewing:
		return
	if feature=="story" and action=="dialogue_view":
		displaying = true
		conversation = data
		if data.is_empty():
			if UiManager.current==&"dialogo":
				UiManager.close()
		else:
			UiManager.open(&"dialogo",data)
		displaying = false
		return
	if action=="sky":
		_sky(data)
		return
	if feature=="story" and action=="subtitle":
		EventBus.subtitle.emit(str(data.get("speaker","")),str(data.get("text","")),float(data.get("seconds",3.0)))
		return
	if feature!="story" or action!="frame" or net.local_id<=1 or not net.viewing or data.get("zone","")!=coop.zone:
		return
	if not data.get("data") is Dictionary or int(data.get("revision",-1))<revision:
		return
	_sky(data.get("environment"))
	expires = Time.get_ticks_msec()+1800
	if sheet and revision==int(data.revision):
		return
	var d: Dictionary = data.data.duplicate(true)
	flags = d.get("flags",{})
	d.erase("flags")
	sheet = CharacterState.from_dict(d)
	revision = int(data.revision)
	QuestPlaces.forget()
	for node in get_tree().get_nodes_in_group(&"npcs"):
		(node as Npc).update_marker()
	changed.emit()
	if UiManager.current==&"dialogo" and not conversation.is_empty():
		UiManager.open(&"dialogo",conversation)
	for id: StringName in sheet.quests:
		EventBus.quest_updated.emit(id)

func command(action: String,data: Dictionary) -> bool:
	if not following():
		return false
	data = data.duplicate(true)
	data.revision = revision
	net.ask_group("story",action,data)
	return true

func forward_action(type: StringName,target: StringName) -> void:
	if type in [&"talk",&"reach",&"interact"]:
		command("notify",{"type":String(type),"target":String(target)})

func dialogue(npc: StringName,dialogue_id: StringName,node_id: StringName,option: Dictionary) -> void:
	command("dialogue",{"npc":String(npc),"dialogue":String(dialogue_id),"node":String(node_id),"option":option})

func _near(sender: int,at: Vector3,radius := 6.0) -> bool:
	return net.in_encounter(sender,coop.zone) and net.poses[sender][2].distance_to(at)<=radius

func _request(sender: int,feature: String,action: String,data: Dictionary) -> void:
	if feature!="story" or not net.in_encounter(sender,coop.zone) or int(data.get("revision",-1))!=revision:
		return
	if action=="close_dialogue":
		if UiManager.current==&"dialogo":
			UiManager.close()
			_dialogue_poll()
		return
	elif action=="use":
		var uid := StringName(str(data.get("uid","")))
		for node in get_tree().get_nodes_in_group(&"interactable"):
			if node is Interactable and node.uid==uid and node.enabled and node.is_visible_in_tree() and _near(sender,node.global_position):
				node.interact(Coop.native.actors.get(sender,GameSession.player))
				return
	elif action=="open_dialogue":
		var who := StringName(str(data.get("npc","")))
		for n in get_tree().get_nodes_in_group(&"npcs"):
			if n is Npc and n.npc_id==who and _near(sender,n.global_position):
				n.talk(GameSession.player)
				return
	elif action=="dialogue":
		var npc_id := StringName(str(data.get("npc","")))
		var npc: Npc
		for n in get_tree().get_nodes_in_group(&"npcs"):
			if n is Npc and n.npc_id==npc_id and n.is_visible_in_tree() and _near(sender,n.global_position):
				npc = n
				break
		if not npc or npc.def.dialogue!=StringName(str(data.get("dialogue",""))):
			return
		var def := Database.get_def(&"dialogue",npc.def.dialogue) as DialogueDefinition
		if not def:
			return
		var current_panel: Node = UiManager._screen
		if UiManager.current!=&"dialogo" or not is_instance_valid(current_panel):
			return
		var node: Dictionary = current_panel.get("_node")
		if str(node.get("id",""))!=str(data.get("node","")):
			return
		for option: Dictionary in node.get("options",[]):
			if option==data.get("option",{}) and QuestService.check_conditions(option.get("conditions",[])):
				npc.play(&"talk")
				var panel: Node = UiManager._screen
				if UiManager.current==&"dialogo" and panel.get("_npc")==npc_id and (panel.get("_node") as Dictionary).get("id","")==node.get("id",""):
					panel.call("pick",option)
					_dialogue_poll()
				break
	elif action=="notify":
		var type := StringName(str(data.get("type","")))
		var target := StringName(str(data.get("target","")))
		if type not in [&"talk",&"reach",&"interact"]:
			return
		if type==&"talk":
			for n in get_tree().get_nodes_in_group(&"npcs"):
				if n is Npc and n.npc_id==target and n.is_visible_in_tree() and _near(sender,n.global_position):
					n.play(&"talk")
					QuestService.notify(type,target)
					return
		else:
			for id: StringName in QuestService.active_quests():
				var step := QuestService.current_step(id)
				if not step or step.type!=type or step.target!=target:
					continue
				var place := QuestPlaces.of_step(step)
				if not place.is_empty() and _near(sender,(place.node as Node3D).global_position,8.0):
					if type==&"interact":
						var obj := place.node as Interactable
						if obj:
							obj.interact(Coop.native.actors.get(sender,GameSession.player))
					else:
						QuestService.notify(type,target)
					return
	elif action in ["start","choose","claim"]:
		var id := StringName(str(data.get("id","")))
		var place := QuestPlaces.turn_in(id) if action!="start" else QuestPlaces.find((Database.get_def(&"quest",id) as QuestDefinition).giver) if Database.get_def(&"quest",id) else {}
		if place.is_empty() or not _near(sender,(place.node as Node3D).global_position):
			return
		match action:
			"start": QuestService.start(id)
			"choose": QuestService.choose(id,StringName(str(data.get("option",""))))
			"claim": QuestService.claim_reward(id,StringName(str(data.get("option",""))))
	elapsed = 1

func _dialogue_poll() -> void:
	var data := {}
	if UiManager.current==&"dialogo" and is_instance_valid(UiManager._screen):
		var panel: Node = UiManager._screen
		var def: DialogueDefinition = panel.get("_def")
		var node: Dictionary = panel.get("_node")
		var label: Label = panel.get("_text")
		if def and label:
			data = {"npc":String(panel.get("_npc")),"dialogue":String(def.id),"node":String(node.get("id","")),"shared_text":label.text,"shared_node":node.duplicate(true)}
	var next := hash(data)
	if next==conversation_stamp:
		return
	conversation_stamp = next
	conversation = data
	for id: int in net.viewers:
		if net.in_encounter(id,coop.zone):
			net.tell_group(id,"story","dialogue_view",data)

func _subtitle(speaker: String,text: String,seconds: float) -> void:
	if net.local_id==1:
		for id: int in net.viewers:
			if net.in_encounter(id,coop.zone):
				net.tell_group(id,"story","subtitle",{"speaker":speaker,"text":text,"seconds":seconds})
