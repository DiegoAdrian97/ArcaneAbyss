extends Node3D
## Vista para capturas: una sala suelta (sala=id) o la cripta entera (mirar=rol|plantilla). Imprime costo.

@export var sala := ""
@export var semilla := 3
@export var mirar := "entrada"
## Desde qué boca mirar.
@export var boca := 0
@export var enemigos := false

var builder: DungeonBuilder
var _frames := 0

func _ready() -> void:
	GameSession.new_game(9, "Captura", &"normal")
	var cam := Camera3D.new()
	cam.fov = 80.0
	cam.near = 0.1
	if sala != "":
		_room(cam)
	else:
		_dungeon(cam)

func _room(cam: Camera3D) -> void:
	var atm := (load(DungeonBuilder.ATMOSPHERE) as PackedScene).instantiate() as Atmosphere
	atm.avanzar_hora = false
	add_child(atm)
	atm.set_region(&"cripta")
	var room := RoomCatalog.scene(StringName(sala)).instantiate() as RoomTemplate
	add_child(room)
	var s := room.sockets()[boca]
	var used: Array = range(room.sockets().size())
	var from := s.position
	var inward: Vector2i = -DungeonGenerator.DIRS[s.dir]
	from += Vector3(inward.x, 0, inward.y) * 0.9 + Vector3(0, 1.65, 0)
	var centre := Vector3(room.size.x * 2.0, from.y - 0.35, room.size.y * 2.0)
	add_child(cam)
	cam.look_at_from_position(from, centre)
	cam.make_current()
	room.assemble(used)

func _dungeon(cam: Camera3D) -> void:
	builder = DungeonBuilder.new()
	builder.threaded = false
	add_child(builder)
	add_child(cam)
	cam.make_current()
	builder.build({&"seed": semilla})
	for r: Dictionary in builder.layout.rooms:
		if String(r.template) == mirar:
			var room := builder.rooms[r.id]
			var entry := 0
			for l: Dictionary in builder.layout.links:
				if l.b == r.id:
					entry = l.sb
			var at := builder.socket_transform(r.id, entry)
			var from := at * Vector3(0, 1.65, 0.9)
			var centre := room.transform * Vector3(room.size.x * 2.0 / 1.0, 0, room.size.y * 2.0)
			centre.y = from.y - 0.35
			cam.look_at_from_position(from, centre)
			builder._enter_room(r.id)
			if enemigos and builder.encounters.has(r.id):
				(builder.encounters[r.id] as DungeonEncounter).activate(self)

func _process(_delta: float) -> void:
	_frames += 1
	if _frames == 8:
		print("costo %s: draws=%d tris=%d luces_obj=%d" % [sala if sala != "" else mirar,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)])
