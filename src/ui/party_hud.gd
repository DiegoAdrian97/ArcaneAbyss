extends Control
const Colors := preload("res://src/ui/arbol_tecnicas.gd")
var coop
var timer := 0.0
var cards := []

func bind(owner_: Node) -> void:
	coop = owner_
	mouse_filter = Control.MOUSE_FILTER_STOP
	position = Vector2(24,118)
	custom_minimum_size.x = 310

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		UiManager.open(&"cooperativo")
		accept_event()

func _process(delta: float) -> void:
	if not coop:
		return
	visible = coop.net.local_id!=0 and not UiManager.is_open() and not coop.zone.is_empty()
	if not visible:
		return
	timer += delta
	if timer<0.1:
		return
	timer = 0
	cards.clear()
	var ids: Array = coop.net.members.keys()
	ids.sort()
	for id: int in ids:
		var d: Dictionary = coop.net.members[id]
		var pose: Array = coop.net.poses.get(id,[])
		var hp := float(pose[4]) if pose.size()>4 else 0.0
		var resource := -1.0
		if id==coop.net.local_id:
			var c := GameSession.player_combatant()
			if c:
				hp = c.health/maxf(1,c.max_health())
				resource = c.mana/maxf(1,c.max_mana())
		elif coop.net.local_id==1:
			var c: Combatant = coop.duel.unit(id)
			if c:
				resource = c.mana/maxf(1,c.max_mana())
				hp = c.health/maxf(1,c.max_health())
		if id!=coop.net.local_id and coop.scene.vitals.has(id):
			hp = coop.scene.vitals[id][0]
			resource = coop.scene.vitals[id][1]
		var status := ""
		var red: bool = coop.duel.fighting(id)
		if red:
			status = "DUELO · PvP"
		elif float(coop.rescue.states.get(id,0))>0:
			status = "DERRIBADO · %.0f s" % float(coop.rescue.states[id])
		elif pose.size()>1 and pose[1]!=coop.zone:
			status = "En otra zona"
		elif pose.size()>2 and GameSession.player:
			status = "%d m" % roundi(GameSession.player.global_position.distance_to(pose[2]))
		if id==coop.net.local_id:
			status = "Vos · "+status
		cards.append({"name":str(d.name),"role":str(d.hero),"level":int(d.level),"hp":clampf(hp,0,1),"mp":resource,"status":status,"red":red})
	size = Vector2(310,28+cards.size()*91)
	queue_redraw()

func _draw() -> void:
	if not coop:
		return
	var font := ThemeDB.fallback_font
	var title := UiKit.display()
	draw_string(title,Vector2(4,18),"GRUPO  ·  %d / 4" % cards.size(),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("d9bd85"))
	for i in cards.size():
		var d: Dictionary = cards[i]
		var y := 28.0+i*91
		var accent: Color = Color("ef5757") if d.red else Colors.color_of(d.role)
		var panel := StyleBoxFlat.new()
		panel.bg_color = Color(0.035,0.05,0.075,0.94)
		panel.border_color = accent.darkened(0.48)
		panel.set_border_width_all(1)
		panel.set_corner_radius_all(8)
		panel.shadow_color = Color(0,0,0,0.35)
		panel.shadow_size = 4
		draw_style_box(panel,Rect2(0,y,304,83))
		draw_line(Vector2(8,y+10),Vector2(8,y+70),accent,3,true)
		var center := Vector2(31,y+31)
		draw_circle(center,17,accent.darkened(0.75))
		draw_arc(center,17,0,TAU,24,accent,1.5,true)
		draw_string(title,center+Vector2(-7,7),d.role.substr(0,1),HORIZONTAL_ALIGNMENT_LEFT,-1,21,accent.lightened(0.4))
		draw_string(font,Vector2(58,y+21),d.name.left(18)+"…" if d.name.length()>19 else d.name,HORIZONTAL_ALIGNMENT_LEFT,190,17,accent if d.red else Color("ece5d6"))
		draw_string(font,Vector2(270,y+21),str(d.level),HORIZONTAL_ALIGNMENT_RIGHT,22,14,Color("c8bfa8"))
		var bar := Rect2(58,y+30,230,13)
		draw_rect(bar,Color("17202b"))
		draw_rect(Rect2(bar.position,Vector2(bar.size.x*d.hp,bar.size.y)),Color("d94646") if d.red else Color("419c86"))
		draw_string(font,Vector2(151,y+41),"%d%%" % roundi(d.hp*100),HORIZONTAL_ALIGNMENT_CENTER,40,11,Color.WHITE)
		draw_rect(Rect2(58,y+48,230,4),Color("182337"))
		if d.mp>=0:
			draw_rect(Rect2(58,y+48,230*clampf(d.mp,0,1),4),Color("6f9ed2"))
		draw_string(font,Vector2(58,y+69),d.role+" · "+d.status,HORIZONTAL_ALIGNMENT_LEFT,230,12,Color("a7b2c0"))
