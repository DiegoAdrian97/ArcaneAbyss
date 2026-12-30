extends SceneTree
const Party = preload("res://src/multiplayer/party.gd")
var net := Party.new()
var chat := false
var sent := false
var full := false
var hosting := false
var since := 0

func _initialize() -> void:
	_begin.call_deferred()

func _begin() -> void:
	net.name = "TestParty"
	root.add_child(net)
	var who := OS.get_cmdline_user_args()[0]
	hosting = who == "host"
	net.message.connect(func(_id: int, line: String): chat = chat or line == "Hola")
	if net.start("127.0.0.1",{"name":who,"hero":"arcano","level":5,"gear":[]},hosting,28482) != OK:
		quit(2)
	since = Time.get_ticks_msec()

func _process(_delta: float) -> bool:
	if Time.get_ticks_msec() > 15000:
		quit(3)
		return false
	if not net.peer:
		return false
	if Time.get_ticks_msec() - since > 11000:
		print("FAIL ",net.status,net.members,net.poses.size(),chat)
		quit(1)
	if Engine.get_process_frames() % 4 == 0:
		net.send_pose("valle",Vector3(2,0,3),0.5,0.7,1)
	if net.members.size() == 4 and not sent:
		sent = true
		net.say("Hola")
	if net.poses.size() >= (4 if hosting else 3) and chat and not full:
		full = true
		if not hosting:
			_finish()
	if hosting and full and net.members.size() == 1 and net.poses.size() == 1:
		print('PASS host')
		net.stop()
		quit()
	return false

func _finish() -> void:
	await create_timer(1.0).timeout
	net.stop()
	print('PASS client')
	quit()
