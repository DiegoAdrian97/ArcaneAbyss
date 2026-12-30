class_name Shrine
extends Interactable
## Santuario: activar, descansar (curar, reponer, reaparecen enemigos, guardar, asegurar) y viajar.

const KEY := "santuario:"

@export var shrine_name: String = "Santuario"

var _light: OmniLight3D

func _setup() -> void:
	use_size = Vector3(1.6, 2.0, 1.6)
	add_child(Props.solid(Vector3(0.8, 1.2, 0.8)))
	add_child(Props.model("santuario", Vector3(0.6, 1.3, 0.6), Color(0.45, 0.45, 0.5)))
	_light = Props.light(Color(0.5, 0.75, 1.0), 2.0, 7.0, Vector3(0, 1.7, 0))
	add_child(_light)
	_refresh()

func is_active() -> bool:
	return GameSession.world.shrines.has(uid)

func _refresh() -> void:
	_light.visible = is_active()
	prompt = "Descansar" if is_active() else "Activar santuario"

func _use(player: Node) -> bool:
	if GameSession.in_combat:
		say("No podés descansar en pleno combate.", &"mal")
		return false
	var first := not is_active()
	var pos := global_position if is_inside_tree() else position
	GameSession.set_flag(StringName(KEY + uid), {"nombre": shrine_name, "region": String(Continent.at(pos) if Region.of(self) != null else GameSession.world.region),
		"pos": [pos.x, pos.y, pos.z]})
	var c := GameSession.player_combatant()
	if c:
		c.refill()
	# GameSession asegura recursos, SaveService guarda y los spawners reponen enemigos.
	EventBus.shrine_activated.emit(uid)
	_refresh()
	vfx(Color(0.55, 0.8, 1.0), 40, 1.6)
	use_sound = &"santuario_activar" if first else &"santuario_descanso"
	say("%s activado." % shrine_name if first else "Descansaste. Partida guardada.", &"bien")
	if not first and player and travel_list().size() > 1:
		UiManager.open(&"mapa", {"viaje": travel_list(), "santuario": uid})
	return true

## [{id, nombre, region, pos}] de santuarios activos a los que se puede viajar.
static func travel_list() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id: StringName in GameSession.world.shrines:
		var d: Dictionary = GameSession.flag(StringName(KEY + id), {})
		var inside := id == &"cripta/santuario" or String(id).begins_with("exp") # los de una expedición se van con ella
		if not d.is_empty() and not inside:
			out.append({"id": id, "nombre": String(d.get("nombre", "Santuario")),
				"region": StringName(d.get("region", "")), "pos": JsonUtil.vec3(d.get("pos"))})
	return out
