extends RefCounted
## Los círculos dobles tienen un centro seguro. Cada eco vuelve a apuntar.
var autor: Enemy
var ataque: Dictionary
var golpes := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,1,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var lote = new()
	lote.autor = e
	lote.ataque = a
	lote._observar(e.global_position+(locked-e.global_position).limit_length(a.range))

func _observar(p: Vector3) -> void:
	var o := autor.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = autor.facing()
	var l := f.cross(Vector3.UP)
	var m := o.lerp(p,0.5)
	match ataque.id:
		&"nr_iman":
			_polo(p-l,0.9,0.25)
			_polo(p+l,0.9,0.25)
			_polo(p,0.8,0.55)
		&"nr_surco":
			for i in 6:
				_polo(o.lerp(p,i/5.0)+l*(0.58 if i%2 else -0.58),0.84,0.24+i*0.12)
		&"nr_norte":
			_polo(p+Vector3.FORWARD,1.1,0.26)
			_rayo(p+Vector3.FORWARD,Vector3.BACK)
		&"nr_liebre":
			for i in 4:
				_polo(o.lerp(p,1-pow(0.5,i))+f*(i-1),0.75,0.23+i*0.29)
		&"nr_compas":
			_arco(p,f,1.2,PI,5,0.32)
		&"nr_declinacion":
			for i in 5:
				_rayo(p+l*(i-2),f.rotated(Vector3.UP,i*0.3-0.6))
		&"nr_baba":
			_polo(m,1.25,0.29)
			_eco(p,0.65)
		&"nr_espira":
			for i in 9:
				_polo(p+f.rotated(Vector3.UP,i*1.18)*0.32*i,0.64,0.8-i*0.061)
		&"nr_pelusa":
			_polo(p,1.15,0.45,true)
			_polo(p,0.48,0.22)
		&"nr_negativo":
			_arco(p,l,2.2,TAU,8,0.58)
			_rayo(o,f)
		&"nr_tijera":
			for b in [-1,1]:
				_polo(p+l*b*0.85,1,0.2)
				_rayo(p+l*b*0.85,-l*b)
		&"nr_filo":
			for i in 6:
				_polo(p+(l+f)*(i-2.5)*0.69,0.8,0.22+absf(i-2.5)*0.12)
		&"nr_estela":
			for i in 4:
				_polo(p-f*i*0.94,1.22-i*0.16,0.2+i*0.2)
		&"nr_burbuja":
			_polo(p,2.42,0.7,true)
			_eco(m,0.27)
		&"nr_picado":
			_polo(p,0.86,0.25)
			_arco(p,-f,1.42,2.4,4,0.48)
		&"nr_sombra":
			_polo(p+(p-o).limit_length(2.0),1.6,0.32)
			_eco(p,0.64)
		&"nr_cornada":
			for b in [-1,1]:
				_arco(p,l*b,1.55,1.8,3,0.24)
			_polo(p,0.74,0.46)
		&"nr_corona":
			_arco(p,f,2.6,TAU,10,0.42)
			_polo(p,1.2,0.92)
		&"nr_testarazo":
			_polo(p,1.4,0.26)
			_rayo(p,f)
			_rayo(p,-f)
		&"nr_satelite":
			for i in 7:
				_polo(m+l.rotated(Vector3.UP,i*0.86)*m.distance_to(p),0.94,0.28+i*0.14)
		&"nr_nudo":
			_polo(p,1.1,0.38,true)
			_eco(o,0.78)
		&"nr_hamaca":
			for i in 7:
				_polo(m+l*(i-3)+f*(1.6-0.21*(i-3)*(i-3)),0.88,0.48)
		&"nr_veneno":
			_rayo(o,f)
			_polo(p,0.72,0.75)
		&"nr_regla":
			for i in 5:
				_polo(p+l*(i-2)*1.18,1.2 if i%2==0 else 0.52,0.22+i*0.15,i%2==0)
		&"nr_hervor":
			_polo(o,2.15,0.36,true)
			_polo(p,0.78,0.54)
		&"nr_silbido":
			for i in 3:
				_rayo(o+l*(i-1)*1.7,(p-o-l*(i-1)*1.7).normalized())
		&"nr_erupcion":
			for i in 6:
				_rayo(o,f.rotated(Vector3.UP,i*PI/3))
		&"nr_deshielo":
			for i in 3:
				_polo(p,3.0-i*1.1,0.3+i*0.32,i<2)
		&"nr_cortina":
			for i in 4:
				_polo(m+l*(i-1.5),0.8,0.26+i*0.06)
				_rayo(m+l*(i-1.5),f)
		&"nr_aurora":
			for i in 9:
				_polo(p+l*(i-4)*0.84+f*sin(i*1.5),0.66,0.28+0.08*i)
		&"nr_reloj":
			for i in 4:
				_polo(p+f.rotated(Vector3.UP,i*PI/2)*1.3,0.96,0.23+i*0.25)
		&"nr_canto":
			_polo(o,3.1,0.7,true)
			_eco(p,0.35)
			_rayo(p,-f)
		&"nr_iris":
			_arco(p,-l,1.1,PI,4,0.26)
			_arco(p,l,0.62,PI,4,0.54)
		&"nr_muda":
			for i in 5:
				_polo(o.lerp(p,i*0.25),1.64,0.22+i*0.18,i<4)
		&"nr_mordida":
			for b in [-1,1]:
				_polo(p+f*b,1.15,0.3)
				_rayo(p+f*b,l*b)
		&"nr_doble":
			for b in [-1,1]:
				_rayo(o+l*b*2,(p-o-l*b*2).normalized())
				_polo(p+l*b*2,1.4,0.6)
		&"nr_meridiano":
			for i in 5:
				_polo(p+Vector3.FORWARD*(i-2)*0.98,0.85,0.3+absf(i-2)*0.1)
		&"nr_transitando":
			for i in 6:
				_polo(p+Vector3.RIGHT*(i-3),1.45,0.23+i*0.16,true)
		&"nr_ocaso":
			_polo(m,2.7,0.46,true)
			_polo(p,1.3,0.8)
			_arco(p,f,2.9,PI,6,0.34)
		&"nr_respuesta":
			for i in 3:
				_eco(p,0.4+i*0.62)

func _arco(p: Vector3, eje: Vector3, r: float, apertura: float, cantidad: int, demora: float) -> void:
	var pasos := cantidad if is_equal_approx(apertura,TAU) else cantidad-1
	for i in cantidad:
		_polo(p+eje.rotated(Vector3.UP,apertura*(float(i)/pasos-0.5))*r,0.79,demora)

func _eco(p: Vector3, demora: float) -> void:
	var reloj := autor.create_tween()
	reloj.tween_interval(demora)
	reloj.tween_callback(_repetir.bind(p))

func _repetir(p: Vector3) -> void:
	if not autor.is_dead():
		var sitio := p
		if autor.target:
			sitio += (autor.target.world_position()-p).limit_length(3.0)
		_polo(sitio,1.25,0.45)

func _rayo(p: Vector3, dir: Vector3) -> void:
	Telegraph.spawn(autor,&"line",p,dir,5.4,0.23,Color("c2edff"),0.35,true)
	var reloj := autor.create_tween()
	reloj.tween_interval(0.35)
	reloj.tween_callback(_disparo.bind(p,dir))

func _disparo(p: Vector3, dir: Vector3) -> void:
	if not autor.is_dead():
		EnemyProjectile.fire(autor,autor.combatant,p+Vector3.UP*0.86,dir,7.2,autor.attack_damage(ataque)*0.4,ataque.element,{"radius":0.23,"life":0.75})

func _polo(p: Vector3, r: float, demora: float, hueco := false) -> void:
	var centro := r*0.52 if hueco else 0.0
	if hueco:
		Telegraph.spawn(autor,&"circle",p,Vector3.FORWARD,centro,0,Color.WHITE,demora,true)
	Telegraph.spawn(autor,&"circle",p,Vector3.FORWARD,r,0,Color("e94255"),demora,true)
	var reloj := autor.create_tween()
	reloj.tween_interval(demora)
	reloj.tween_callback(_pulso.bind(p,r,centro))

func _pulso(p: Vector3, r: float, centro: float) -> void:
	if autor.is_dead():
		return
	EnemyFx.burst(autor,p+Vector3.UP*0.3,Color("ff6382"),6,2.1)
	for c: Combatant in EnemyAttacks.hostiles(autor.get_tree()):
		var delta := c.world_position()-p
		var d := delta.slide(Vector3.UP).length()
		var n := int(golpes.get(c.uid,0))
		if absf(delta.y)<2.35 and d>=centro and d<=r and n<2:
			golpes[c.uid] = n+1
			EnemyAttacks.strike(autor,ataque,c,1.0 if n==0 else 0.36)
