class_name ArrowProjectile
extends Node3D
## Flecha balística: rayo por tick, con perforación opcional.

const GRAVITY := 12.0
const MASK := 1 | (1 << 2) | (1 << 4)
const LIFE := 8.0
## Flechas guardadas para reusar.
const IDLE := 24

var velocity := Vector3.ZERO
## Si ya se borró, null: en la versión instalada tocar algo borrado cierra el juego.
var source: Combatant:
	get:
		return source if is_instance_valid(source) else null
var damage: float = 10.0
var element: StringName = &"fisico"
var pierce: int = 0
var exclude: Array[RID] = []

var _age := 0.0
var _stuck := false
var _paid := false
var _hit: Array[Combatant] = []

## Una flecha como nueva (reciclada si hay); quien la pide la cuelga de `holder`.
static func take(holder: Node) -> ArrowProjectile:
	var a := Pool.take(holder, &"flecha") as ArrowProjectile
	return a if a else ArrowProjectile.new()

func _recycle() -> void:
	source = null
	velocity = Vector3.ZERO
	damage = 10.0
	element = &"fisico"
	pierce = 0
	exclude = []
	_age = 0.0
	_stuck = false
	_paid = false
	_hit.clear()
	transform = Transform3D.IDENTITY
	request_ready() # vuelve a orientarse al entrar
	Pool.give(get_parent(), &"flecha", self, IDLE)

func _ready() -> void:
	if get_child_count() == 0:
		var mesh := ViewmodelMeshes.arrow()
		mesh.rotation.x = -PI / 2.0
		add_child(mesh)
	_orient()

func _physics_process(delta: float) -> void:
	_age += delta
	if _age > LIFE:
		_recycle()
		return
	if _stuck:
		return
	velocity.y -= GRAVITY * delta
	var from := global_position
	var to := from + velocity * delta
	while true:
		var q := PhysicsRayQueryParameters3D.create(from, to, MASK, exclude)
		q.collide_with_areas = true
		var res := get_world_3d().direct_space_state.intersect_ray(q)
		if res.is_empty():
			break
		var c := Player.find_combatant(res.collider)
		if c == null:
			global_position = res.position
			_stuck = true
			_age = LIFE - 4.0
			CombatController._sparks(res.position, res.normal)
			EventBus.noise_made.emit(res.position, 8.0, self)
			return
		exclude.append(res.rid)
		if c in _hit or not c.is_alive() or c == source:
			continue
		_hit.append(c)
		_damage(c, res.position)
		CombatController._sparks(res.position, res.normal)
		if pierce <= 0:
			_recycle()
			return
		pierce -= 1
	global_position = to
	_orient()

func _damage(c: Combatant, at: Vector3) -> void:
	var h := HitInfo.make(source if is_instance_valid(source) else null, damage, element, [&"arma", &"proyectil", &"flecha"])
	h.position = at
	h.direction = velocity.normalized()
	h.knockback = 3.0
	h.stagger = 20.0
	var r := c.receive(h)
	if r.final > 0.0 and h.source and not _paid:
		_paid = true
		source.restore_mana(Formulas.basic_mana_back(source.max_mana()))

func _orient() -> void:
	if velocity.length_squared() > 0.01 and absf(velocity.normalized().y) < 0.999:
		look_at(global_position + velocity, Vector3.UP)
