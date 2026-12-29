class_name WeakPoint
extends RefCounted
## Punto débil atacable con vida propia, pegado al cuerpo de un jefe o guardián. No toca el modelo: cuelga de la raíz
## del enemigo por altura y radio, así sigue sirviendo aunque cambie el modelo.

## El daño que recibe pasa al dueño multiplicado.
const EXTRA := 1.5

## `at`: posición local del centro del cristal. `hp`: vida base. Romperlo emite `destroyed`.
static func create(boss: Enemy, at: Vector3, hp: float, color: Color) -> Destructible:
	var v := Node3D.new()
	var gem := BossKit.gem(0.22, 0.65, BossKit.glow(color))
	gem.position.y = 0.45
	v.add_child(gem)
	var halo := BossKit.ring(0.34, BossKit.glow(color))
	halo.position.y = 0.45
	halo.rotation.x = 1.0
	v.add_child(halo)
	var d := Destructible.create(boss, at - Vector3.UP * 0.45, hp, boss.level, 0.45, 0.9, v, false)
	d.remove_from_group(&"enemies") # no es un enemigo: ni radar, ni barra, ni música
	d.combatant.damaged.connect(func(hit: HitInfo, r: HitResult) -> void: forward(boss, hit, r))
	return d

static func forward(boss: Enemy, hit: HitInfo, r: HitResult) -> void:
	if r.final <= 0.0 or boss.is_dead():
		return
	var extra := HitInfo.make(hit.source if is_instance_valid(hit.source) else null, r.final * EXTRA, hit.element, [&"dot", &"punto_debil"])
	extra.can_crit = false
	extra.dodgeable = false
	extra.position = boss.combatant.aim_point()
	boss.combatant.receive(extra)
