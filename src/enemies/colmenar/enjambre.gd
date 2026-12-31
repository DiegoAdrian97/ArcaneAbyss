extends RefCounted
## La miel marca a quien alcanza. Una obrera que encuentra una marca
## libera polen, mientras que una celda vacía puede mandar un explorador.
var dueno: Enemy
var ataque: Dictionary
var picaduras := {}
var marcas := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	if a.kind == &"melee":
		return Telegraph.spawn(e,&"line",e.global_position,to,3.4,1.6,color,w)
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,1.15,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var colonia = new()
	colonia.dueno = e
	colonia.ataque = a
	colonia._vuelo(locked)

func _vuelo(p: Vector3) -> void:
	var o := dueno.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = dueno.facing()
	var l := f.cross(Vector3.UP)
	var m := o.lerp(p,0.5)
	match ataque.id:
		&"cv_duelo_breve":
			_miel(p,1.28,0.19)
			_vuelo_recto(p+l*2,p-l*2,0.52)
		&"cv_polen_de_luto":
			for i in 3:
				_miel(p+l*(i-1)*2,1.26,0.34)
			_ronda(p,2.1,0.7,3,true)
		&"cv_broca_de_boj":
			_vuelo_recto(o,p+f*0.6,0.21)
			_vuelo_recto(p+f*0.6,o,0.53,true)
		&"cv_galeria_dulce":
			for i in 4:
				var a := o.lerp(p,(i+1)*0.25)
				_miel(a,1.05,0.35+i*0.14)
				_aguja(a,l if i%2 else -l,0.65+i*0.14)
		&"cv_tope_de_ambar":
			_vuelo_recto(o-l,p+l,0.23)
			_miel(p+f,1.2,0.51)
		&"cv_estela_de_armario":
			_miel(p,1.6,0.45)
			_seguir(0.58,l)
			_seguir(0.93,-l)
		&"cv_incisivo_de_lino":
			for s in [-1,1]:
				_vuelo_recto(o+l*s,p,0.22)
		&"cv_madriguera_mechada":
			_miel(m,1.38,0.32)
			_miel(p,1.38,0.56)
			_vuelo_recto(p,m,0.91,true)
		&"cv_lagrima_caliente":
			_miel(p,1.12,0.24)
			_aguja(p,-f,0.36)
		&"cv_capilla_de_gotas":
			for i in 5:
				var a := PI*i/4
				_miel(p+(l*cos(a)+f*sin(a))*2.6,1.2,0.34+i*0.13)
			_vuelo_recto(p-l*3,p+l*3,1.04,true)
		&"cv_tijera_de_luz":
			_vuelo_recto(p-l-f,p+l+f,0.2)
			_vuelo_recto(p+l-f,p-l+f,0.39)
		&"cv_despabilado":
			_vuelo_recto(o,p,0.38)
			_ronda(p,2,0.61,4,false)
			_miel(p,1.52,0.98)
		&"cv_saludo_de_celda":
			_miel(p,1.5,0.29)
			_aguja(o,f.rotated(Vector3.UP,0.27),0.46)
			_aguja(o,f.rotated(Vector3.UP,-0.27),0.46)
		&"cv_baile_hexagonal":
			for i in 6:
				var a := f.rotated(Vector3.UP,i*TAU/6)
				var b := f.rotated(Vector3.UP,(i+1)*TAU/6)
				_vuelo_recto(p+a*2.3,p+b*2.3,0.3+i*0.16)
				if i%2 == 0:
					_aguja(p+a*2.3,-a,0.48+i*0.16)
		&"cv_mandato_de_cera":
			_vuelo_recto(o,p,0.2)
			_ronda(p,2.3,0.65,3,true)
		&"cv_cierre_del_panal":
			_ronda(p,3.1,0.39,6,true)
			for i in 3:
				var radio := f.rotated(Vector3.UP,i*TAU/3)*2.2
				_vuelo_recto(p-radio,p+radio,0.73+i*0.17,true)
		&"cv_muda_aguda":
			_miel(p,1.17,0.18)
			_miel(o,1.63,0.39)
			_aguja(o,f,0.64)
		&"cv_promesa_vacia":
			_miel(p,1.82,0.46,true)
			_ronda(m,1.73,0.91,5,false)
		&"cv_pico_nupcial":
			_vuelo_recto(p+f,p-f,0.19)
			_aguja(p-l,l,0.44)
		&"cv_brillos_prestados":
			for s in [-1,1]:
				_ronda(p+l*s*1.75,1.66,0.62,4,s==1)
			_seguir(0.77,f)
		&"cv_rama_de_cuna":
			_vuelo_recto(p-l*2,p+l*2,0.27)
			_miel(m,1.16,0.5)
		&"cv_vuelta_al_olmo":
			_vuelo_recto(o,p+l*2,0.41)
			_vuelo_recto(p+l*2,p-l*2,0.72)
			_vuelo_recto(p-l*2,o,1.05,true)
		&"cv_pua_sin_voz":
			_miel(p,1.34,0.22,true)
			_aguja(m,f,0.39)
		&"cv_grito_guardado":
			_miel(p,1.65,0.36)
			_ronda(p,1.92,0.83,6,false)
			_seguir(0.98,-f)
		&"cv_mordisco_de_tul":
			_vuelo_recto(o,p,0.17)
			_miel(p-l,1.12,0.46,true)
		&"cv_velo_rodante":
			for i in 4:
				var a := p+f*(i-2)*1.48
				_vuelo_recto(a-l*2,a+l*2,0.43+i*0.19,i%2==0)
		&"cv_lengua_de_mosto":
			_miel(p,1.01,0.15)
			_vuelo_recto(p+f,o,0.38,true)
		&"cv_eructo_del_lagar":
			for s in [-1,0,1]:
				_aguja(o,f.rotated(Vector3.UP,s*0.37),0.29)
				_miel(p+l*s*2.4,1.46,0.82,true)
		&"cv_esquina_de_azucar":
			_vuelo_recto(o,p,0.2)
			_vuelo_recto(p,p+l*2,0.47)
		&"cv_cristalizacion":
			for s in [-1,1]:
				_vuelo_recto(p+l*s*2-f*2,p+l*s*2+f*2,0.33)
				_vuelo_recto(p+f*s*2-l*2,p+f*s*2+l*2,0.57)
			_miel(p,1.62,0.88,true)
		&"cv_ala_tiznada":
			_vuelo_recto(p+l*2,p-l,0.2,true)
			_aguja(p-l,-l,0.26)
		&"cv_espiral_del_humo":
			for i in 7:
				var dir := f.rotated(Vector3.UP,i*1.22)
				_aguja(p+dir*(3.6-i*0.5),dir.cross(Vector3.UP),0.36+i*0.12)
			_miel(p,1.32,1.17)
		&"cv_punta_de_bobina":
			_miel(p,1.1,0.18)
			_vuelo_recto(p+f+l,p-f-l,0.48,true)
		&"cv_hebra_amarilla":
			for i in 4:
				var hilo := o.lerp(p,i*0.25)
				_vuelo_recto(hilo+l,hilo-l+f*2,0.4+i*0.14)
			_seguir(0.85,l)
		&"cv_salto_de_corcho":
			_miel(p,1.4,0.28,true)
			_aguja(p+f*2,-f,0.49)
		&"cv_destape_en_cadena":
			for i in 4:
				var a := p+l*(i-1.5)*1.45
				_miel(a,0.92,0.32+i*0.2,true)
				_aguja(a,-f,0.45+i*0.2)
		&"cv_talon_de_brezo":
			_vuelo_recto(p+f*0.8,m,0.21)
			_ronda(o,1.4,0.42,2,false)
		&"cv_carrera_florida":
			_vuelo_recto(o,p-l*2,0.3)
			_miel(p-l*2,1.4,0.54)
			_seguir(0.63,l)
			_seguir(0.9,f)
		&"cv_borde_de_malla":
			_vuelo_recto(p-l*1.5,p+l*1.5,0.24)
			_aguja(p+l*1.5,-l,0.37)
			_aguja(p-l*1.5,l,0.37)
		&"cv_cortina_de_hierro":
			for i in 5:
				_aguja(p+l*(i-2)-f*3,f,0.4)
			_vuelo_recto(p+l*3,p-l*3,1.12,true)

func _ronda(p: Vector3, r: float, t: float, cantidad: int, entra: bool) -> void:
	for i in cantidad:
		var v := Vector3.FORWARD.rotated(Vector3.UP,TAU*i/cantidad)
		_aguja(p+v*r,-v if entra else v,t)

func _aguja(p: Vector3, dir: Vector3, t: float) -> void:
	Telegraph.spawn(dueno,&"line",p,dir,3.7,0.38,Color("fff5a0"),t,true)
	var reloj := dueno.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_soltar.bind(p,dir))

func _soltar(p: Vector3, dir: Vector3) -> void:
	if dueno.is_dead():
		return
	EnemyProjectile.fire(dueno,dueno.combatant,p+Vector3.UP*0.8,dir,6.2,dueno.attack_damage(ataque)*0.34,ataque.element,{"life":0.62})

func _seguir(t: float, dir: Vector3) -> void:
	var reloj := dueno.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_rastrear.bind(dir))

func _rastrear(dir: Vector3) -> void:
	if not dueno.is_dead() and is_instance_valid(dueno.target):
		var p := dueno.target.world_position()
		_vuelo_recto(p-dir*2,p+dir*2,0.42,true)

func _miel(p: Vector3, r: float, t: float, vacia := false) -> void:
	Telegraph.spawn(dueno,&"circle",p,Vector3.FORWARD,r,0,Color("f8a627"),t,true)
	var reloj := dueno.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_picar.bind(p,p,r,true,vacia))

func _vuelo_recto(a: Vector3, b: Vector3, t: float, polen := false) -> void:
	var dir := (b-a).slide(Vector3.UP)
	if dir.length() < 0.2:
		_miel(a,0.86,t)
		return
	Telegraph.spawn(dueno,&"line",a,dir.normalized(),dir.length(),1.6,Color("e699ee") if polen else Color("ffecac"),t,true)
	var reloj := dueno.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_picar.bind(a,b,0.8,false,polen))

func _picar(a: Vector3, b: Vector3, radio: float, miel: bool, especial: bool) -> void:
	if dueno.is_dead():
		return
	var encontrado := false
	EnemyAttacks.beam_visual(dueno,a+Vector3.UP,b+Vector3.UP*1.12,ataque.element,0.046)
	for c: Combatant in EnemyAttacks.hostiles(dueno.get_tree()):
		var p := c.world_position()
		var cerca := a if miel else Geometry3D.get_closest_point_to_segment(p,a,b)
		if absf(p.y-cerca.y)>2.3 or (p-cerca).slide(Vector3.UP).length()>radio:
			continue
		encontrado = true
		if int(picaduras.get(c.uid,0))>=2:
			continue
		var factor := 1.0
		if miel:
			marcas[c.uid] = true
		elif especial and marcas.erase(c.uid):
			factor = 1.36
			EnemyFx.burst(dueno,p+Vector3.UP,Color("ffdf4a"),21,3.1)
		EnemyAttacks.strike(dueno,ataque,c,factor)
		picaduras[c.uid] = int(picaduras.get(c.uid,0))+1
	if miel and especial and not encontrado:
		_soltar(a,dueno.facing())
