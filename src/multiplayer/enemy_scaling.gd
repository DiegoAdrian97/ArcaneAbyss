extends Node
var net
var elapsed := 0.0
func bind(channel: Node) -> void:
	net = channel
func factor() -> float:
	return 1.0+0.5*maxi(0,net.members.size()-1) if net and net.local_id==1 else 1.0
func _process(delta: float) -> void:
	elapsed += delta
	if elapsed<0.5:
		return
	elapsed = 0
	for node in get_tree().get_nodes_in_group(&"enemies"):
		if node is Enemy and node.combatant and not node.combatant.dead:
			apply(node)
func apply(enemy: Enemy) -> void:
	var c := enemy.combatant
	var mult := factor()
	if enemy.get_meta("coop_hp_factor",0.0)==mult and enemy.get_meta("coop_hp_stats",null)==c.stats:
		return
	var ratio := c.health/maxf(1,c.max_health())
	c.stats.remove_source(&"coop_party_hp")
	if mult>1:
		c.stats.add_mod(&"coop_party_hp",&"vida_max",mult,StatBlock.MULT)
	c.health = ratio*c.max_health()
	c.health_changed.emit(c.health,c.max_health())
	enemy.set_meta("coop_hp_factor",mult)
	enemy.set_meta("coop_hp_stats",c.stats)
