class_name Lantern
extends Node3D
## Farol que se enciende al anochecer.

var light: OmniLight3D
var _glass: Array = [] ## [mesh instance, surface] of the panes
var _halo: MeshInstance3D

static var _materials: Dictionary = {}

static func is_night(hour: float) -> bool:
	return hour >= 18.0 or hour < 7.0

func _ready() -> void:
	var model := Props.model("farol", Vector3(0.1, 2.4, 0.1), Color(0.15, 0.13, 0.12))
	add_child(model)
	MaterialLibrary.apply(model)
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			var am := mi.mesh as ArrayMesh
			if (mat != null and mat.resource_name == "vidrio_luz") or (am != null and am.surface_get_name(i) == "vidrio_luz"):
				_glass.append([mi, i])
	var at := Vector3(0.66, 2.18, 0) # farol.glb "luz_farol" marker
	light = Props.light(Color(1.0, 0.68, 0.32), 2.2, 9.0, at)
	add_child(light)
	_halo = VfxElements.flare(self, &"fuego", 0.55, 0.7, 0.0, at)
	_halo.visibility_range_end = 90.0
	EventBus.hour_changed.connect(update)
	update(GameSession.world.hour)

func update(hour: float) -> void:
	light.visible = is_night(hour)
	_halo.visible = light.visible
	var glass := _material(light.visible)
	for g: Array in _glass:
		(g[0] as MeshInstance3D).set_surface_override_material(g[1], glass)

## Warm blown glass when lit, dark pane by day. Shared by every lantern.
static func _material(lit: bool) -> Material:
	if not _materials.has(lit):
		var m := Props.material(Color(1.0, 0.62, 0.24) if lit else Color(0.12, 0.1, 0.08), 1.7 if lit else 0.0)
		m.roughness = 0.15
		m.rim_enabled = true
		m.rim = 0.6
		_materials[lit] = m
	return _materials[lit]
