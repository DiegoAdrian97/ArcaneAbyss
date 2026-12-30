class_name Region
extends Node3D
## Root of scenes/regions/<id>.tscn: entries, height queries, shared materials and region-wide rules.

@export var region_id: StringName = &"valle"
@export var hora := -1.0 ## captures: forces the hour (-1 = leave as is)
@export var clima: StringName = &"" ## captures: forces the weather

var half := 256.0 ## medio lado, de su definición
var piecemeal := false ## se arma de a pedazos (Continent): `settle` se llama al terminar
static var fresh := false ## tools/mundo/fundir.gd: medir de nuevo en vez de usar lo horneado
const Asiento := preload("res://src/world/build/asiento.gd")
var _wading := false
var _tick := 0.0
var _tiles: Array[Dictionary]


func _enter_tree() -> void:
	half = half_of(region_id)
	# The baked navmesh uses bigger voxels than the engine default.
	var map := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(map, 0.4)
	NavigationServer3D.map_set_cell_height(map, 0.2)
	if _tiles.is_empty():
		_tiles = NavTiles.survey(self)
	NavTiles.publish(_tiles)


## Lo pesado (mallas del terreno, árboles) se puede armar en un hilo, antes de entrar al árbol.
func prepare() -> void:
	(get_node(^"Terrain") as Terrain).build()
	(get_node(^"Vegetation") as Vegetation).build()
	_tiles = NavTiles.survey(self)


static func half_of(id: StringName) -> float:
	var def := Database.get_def(&"region", id) as RegionDefinition
	return def.half if def else 256.0


## Sin tocar el árbol: se puede llamar desde un hilo.
func mark_smoke() -> void:
	for n: Node in find_children("Humo*", "GPUParticles3D", true, false):
		n.add_to_group(AmbienteFx.HUMO)


## La región a la que pertenece un nodo; null en una mazmorra.
static func of(node: Node) -> Region:
	while node != null and not node is Region:
		node = node.get_parent()
	return node as Region


static func id_of(node: Node) -> StringName:
	var r := of(node)
	return r.region_id if r != null else GameSession.world.region


func contains(x: float, z: float) -> bool:
	return absf(x - position.x) <= half and absf(z - position.z) <= half


func _ready() -> void:
	if not piecemeal:
		MaterialLibrary.apply(self)
		settle()


# Dos fachadas angostas dentro del lote existente. Se conserva el perímetro físico
# para no invadir veredas, accesos a comercios ni rutas de los peatones.
static func split_lots(blocks: Node) -> void:
	if blocks == null or blocks.has_meta(&"pareadas"):
		return
	blocks.set_meta(&"pareadas", true)
	var prototype := (load("res://assets/models/env/ciudad/edificio_d.glb") as PackedScene).instantiate()
	var source := prototype.find_child("edificio_d", true, false) as MeshInstance3D
	if source == null:
		source = prototype as MeshInstance3D
	if source == null:
		source = prototype.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	for lot: Node3D in blocks.get_children():
		if String(lot.name).begins_with("Interior"):
			_furnish(lot)
			continue
		var wide := String(lot.name).begins_with("edificio_c")
		if not wide and not String(lot.name).begins_with("edificio_b"):
			continue
		var seed_lot := hash(lot.name)
		if seed_lot % 3 == 0 or (not wide and seed_lot % 2 == 0):
			continue
		var old := lot.find_children("*", "MeshInstance3D", true, false)
		if lot is MeshInstance3D:
			old.append(lot)
		for mesh: MeshInstance3D in old:
			mesh.mesh = null
		for side: int in [-1, 1]:
			var house := MeshInstance3D.new()
			house.name = "PareadaA" if side < 0 else "PareadaB"
			house.mesh = source.mesh
			house.position.x = side * (2.55 if wide else 2.28)
			house.scale = Vector3(0.765 if wide else 0.684, 0.94 if (side == 1) == (seed_lot % 2 == 0) else 1.01, 1.11 if wide else 1.0)
			lot.add_child(house)
			MaterialLibrary.apply(house, &"pizarra_verde" if side == 1 and seed_lot % 3 == 1 else lot.get_meta(&"techo", &"pizarra_azul"))
	prototype.free()

## Humo al viento y objetos apoyados en el piso (con su sombra de contacto). Sin esperas: Continent junta
## las piezas en lotes apenas termina `settle`, y después ya no hay objetos sueltos que mover.
func _ground_props() -> void:
	var found := Apoyo.review(self, true)
	set_meta(&"apoyados", found.apoyos)
	set_meta(&"corregidos", found.mal)


func settle() -> void:
	if not piecemeal:
		mark_smoke()
	if region_id == &"ciudad":
		split_lots(find_child("BarriosAgujas", true, false))
	if fresh or not Asiento.put(self):
		_ground_props()
		Fachadas.vestir(self)
	add_to_group(SombraContacto.GROUP)
	get_viewport().use_occlusion_culling = true
	if hora >= 0.0:
		GameSession.world.hour = hora
		EventBus.hour_changed.emit(hora)
	if clima != &"":
		GameSession.world.weather = clima
	var atmosphere: Array[Node] = []
	if not piecemeal:
		atmosphere = find_children("*", "Atmosphere", true, false)
	if not atmosphere.is_empty():
		var a := atmosphere[0] as Atmosphere
		if hora >= 0.0:
			a.hora = hora
			a.avanzar_hora = false
		if clima != &"":
			a.set_weather(clima, 0.0)
	# The art model's door is a loose leaf: leave it open.
	if region_id != &"valle":
		return
	var house := find_child("casa_ysra", true, false)
	var door := house.find_child("puerta", true, false) as Node3D if house != null else null
	if door != null:
		door.rotation.y -= 1.9
	var glyphs := find_child("GlifosErmita", true, false)
	if glyphs != null:
		glyphs.connect(&"solved", func() -> void:
			GameSession.unlock_rune(&"arcano")
			GameSession.unlock_rune(&"escudo"))


func entry(id: StringName) -> Transform3D:
	var marker := get_node_or_null(NodePath("Entradas/" + id)) as Node3D
	if marker == null:
		marker = get_node(^"Entradas/inicio") as Node3D
	return marker.global_transform if marker.is_inside_tree() else marker.transform


## En metros del mundo, no de la región.
func height_at(x: float, z: float) -> float:
	return (get_node(^"Terrain") as Terrain).height_at(x - position.x, z - position.z) + position.y


func normal_at(x: float, z: float) -> Vector3:
	return (get_node(^"Terrain") as Terrain).normal_at(x - position.x, z - position.z)


func surface_at(x: float, z: float) -> StringName:
	return (get_node(^"Terrain") as Terrain).surface_at(x - position.x, z - position.z)


## Shallow water slows the player down.
func _physics_process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.2
	var p := GameSession.player as Node3D
	if not is_instance_valid(p):
		return
	var at := p.global_position
	var wet := contains(at.x, at.z) and surface_at(at.x, at.z) == &"agua" and at.y < height_at(at.x, at.z) + 0.3
	if wet and p is Player:
		var river := get_node_or_null(^"Agua/Rumor") as RiverVoice
		(p as Player).current_drift = river.current_at(at) * 1.2 if river else Vector3.ZERO
	elif _wading and p is Player:
		(p as Player).current_drift = Vector3.ZERO
	if wet == _wading:
		return
	_wading = wet
	if wet:
		GameSession.stats.add_mod(&"agua_somera", &"vel_mov", -30.0, StatBlock.PCT)
	else:
		GameSession.stats.remove_source(&"agua_somera")


func _exit_tree() -> void:
	NavTiles.forget(self)
	if _wading:
		GameSession.stats.remove_source(&"agua_somera")

static func _furnish(lot: Node3D) -> void:
	var index := ["InteriorHospedaje","InteriorAlquimia","InteriorArchivo","InteriorTaller"].find(String(lot.name))
	if index < 0:
		return
	var title: String = ["Refugio del Norte","Botica de los Ecos","Archivo del Valle","Taller de la Liga"][index]
	var sign := Props.label(title,Color("f6db94"),Vector3(0,2.75,-4.7))
	sign.visibility_range_end = 24.0
	lot.add_child(sign)
	var rug := Props.box(Vector3(2.2,0.025,4.6),Color(["863932","25655d","36466a","745032"][index]),Vector3(0,0.083,0.7))
	lot.add_child(rug)
	var light := Props.light(Color("ffca83"),2.1,6,Vector3(0,2.95,0))
	light.distance_fade_enabled = true
	light.distance_fade_begin = 16
	light.distance_fade_length = 8
	lot.add_child(light)
	for side in [-1,1]:
		var item: Interactable
		if index == 0:
			item = Bed.new() if side<0 else Stash.new()
		elif index == 2:
			var page := Inscription.new()
			page.title = "El rastro del bosque" if side<0 else "Las marcas del cazador"
			page.text = "Desde la Arboleda de las Ofrendas caminá al oeste. Buscá un altar entre los árboles. Volvé de noche para encontrar a la Voz." if side<0 else "Las leyendas se cazan al alcanzar nivel 100. Buscá al Colmillo de día en el bosque y al Custodio de Bronce fuera de las murallas de las Agujas."
			item = page
		else:
			var bench := CraftStation.new()
			bench.kind = ("mesa_alquimia" if side<0 else "mesa_encantamiento") if index == 1 else ("forja" if side<0 else "banco_carpintero")
			item = bench
		item.position = Vector3(2.35*side,0.08,1.75)
		item.uid = StringName("ciudad/%s/%d"%[lot.name,side])
		lot.add_child(item)
