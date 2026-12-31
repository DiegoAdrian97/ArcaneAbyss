extends RefCounted
## Cada paño se dobla por uno de sus bordes. La raya clara señala el
## doblez. Si alguien pisa la tela, su posición se estampa al otro lado.
enum Acabado { LISO, ESTAMPA, EXPRIMIR, SECAR, HIELO, RAYO }
var autor: Enemy
var ataque: Dictionary
var recibidos := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,1,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var tanda = new()
	tanda.autor = e
	tanda.ataque = a
	tanda._lavar(e.global_position+(locked-e.global_position).limit_length(a.range))

func _lavar(p: Vector3) -> void:
	var o := autor.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = autor.facing()
	var l := f.cross(Vector3.UP)
	var m := o.lerp(p,0.5)
	match ataque.id:
		&"ln_baba_de_sosa":
			_pano(m,f,3.6,1.42,0.16,Acabado.EXPRIMIR)
			_pano(p,-f,1.8,2.3,0.57,Acabado.SECAR)
		&"ln_espiral_de_espuma":
			for i in 6:
				var brazo := l.rotated(Vector3.UP,i*PI/3)
				_pano(p+brazo*i*0.58,brazo.cross(Vector3.UP),2.2,1.84,0.38+i*0.2,Acabado.EXPRIMIR)
		&"ln_sorbo_de_anil":
			_pano(p,-f,2.3,1.4,0.17,Acabado.ESTAMPA)
			_gota(p,-f,0.39,0.2)
		&"ln_bordado_en_picado":
			for i in 5:
				var hilo := l*(1 if i%2 else -1)
				var inicio := p+f*(i-2)*1.4
				_gota(inicio-hilo*3,hilo,0.26+i*0.14,0.29)
			_pano(p,f,7,1.46,1.12,Acabado.ESTAMPA)
		&"ln_salto_de_laton":
			_pano(p,f,2.53,2.53,0.32,Acabado.LISO)
			for dir: Vector3 in [l,-l,-f]:
				_gota(p+dir,dir,0.4)
		&"ln_hervor_de_tacho":
			for i in 3:
				var asa := l.rotated(Vector3.UP,i*PI/3)
				_pano(p,asa,4.7,1.54,0.44+i*0.36,Acabado.SECAR)
			_pano(p,-f,2,2,1.39,Acabado.EXPRIMIR)
		&"ln_pico_de_gancho":
			_pano(p+l*0.42,l,2.56,1.68,0.23,Acabado.ESTAMPA)
			_pano(p+l*1.36,-f,2.8,1.26,0.51,Acabado.EXPRIMIR)
		&"ln_guardarropa_volador":
			for i in 4:
				var percha := p+l*(i-1.5)*1.82
				_pano(percha,f if i%2 else -f,4.6,1.72,0.34+(i%2)*0.45,Acabado.ESTAMPA)
		&"ln_resorte_doble":
			_pano(p-f*0.41,f,1.31,2.49,0.16,Acabado.LISO)
			_pano(p+f*0.41,-f,1.31,2.49,0.33,Acabado.LISO)
		&"ln_cola_de_prendedores":
			for i in 5:
				var pinza := m.lerp(p,i*0.25)+l*sin(i*PI/2)
				_pano(pinza,l,2.21,1.63,0.35+i*0.17,Acabado.RAYO if i%2 else Acabado.LISO)
		&"ln_filo_de_brin":
			for s: float in [-1,1]:
				_pano(p,f.rotated(Vector3.UP,0.72*s),3.33,1.09,0.21,Acabado.ESTAMPA)
		&"ln_patron_de_vendaval":
			_pano(p,f,6,2.8,0.33,Acabado.ESTAMPA)
			for s: float in [-1,1]:
				_pano(p+l*s*2.7+f,-l*s,2.45,1.7,0.61,Acabado.EXPRIMIR)
				_gota(p+l*s*3-f*3,f,0.73)
		&"ln_dentellada_rigida":
			_pano(p,-l,1.8,1.8,0.16,Acabado.SECAR)
			_pano(p+l*0.98,-l,2.8,1.1,0.68,Acabado.ESTAMPA)
		&"ln_huellas_de_cuello":
			for i in 6:
				var paso := o.lerp(p,(i+1)/6.0)+l*(0.47 if i%2 else -0.47)
				_pano(paso,-f,1.9,1.4,0.3+i*0.15,Acabado.SECAR)
		&"ln_punta_al_rojo":
			_pano(m,f,3.77,2.31,0.26,Acabado.SECAR)
			_pano(p+f,-f,2.3,1.29,0.41,Acabado.RAYO)
		&"ln_desfile_sin_arrugas":
			for i in 4:
				var fila := p+f*(i-1)*2.21
				var hueco := l*(1.24 if i%2 else -1.24)
				_pano(fila+hueco*2.2,l,3.0,2.1,0.47+i*0.28,Acabado.SECAR)
				_pano(fila-hueco,-l,3.5,2.1,0.47+i*0.28,Acabado.ESTAMPA)
		&"ln_estrangulador_de_seda":
			_pano(p,l,3.7,1.54,0.23,Acabado.EXPRIMIR)
			_pano(p,f,1.51,1.5,0.63,Acabado.RAYO)
		&"ln_saludo_de_gala":
			_pano(p,f,3.1,2.15,0.44,Acabado.ESTAMPA)
			_pano(o,-f,3.1,2.15,0.44,Acabado.ESTAMPA)
			_pano(m,l,6,1.7,0.91,Acabado.EXPRIMIR)
		&"ln_embestida_de_lana":
			_pano(m,f,3.9,2.08,0.26,Acabado.LISO)
			_pano(p+f*1.6,f,2.37,3.2,0.51,Acabado.EXPRIMIR)
		&"ln_ovillos_de_agua":
			for s: float in [-1,1]:
				for i in 3:
					_gota(p+l*s*(3+i),-l*s,0.23+i*0.28,0.37-i*0.05)
			_pano(p,l,5.6,2,1.31,Acabado.SECAR)
		&"ln_pico_de_broche":
			_pano(p,l,1.8,1.8,0.19,Acabado.RAYO)
			_gota(o+l,(p-o-l).normalized(),0.34)
		&"ln_coleccion_de_destellos":
			for i in 5:
				var brillo := f.rotated(Vector3.UP,TAU*i/5)
				_pano(p+brillo*2.33,-brillo,2.51,1.9,0.54,Acabado.RAYO)
			_pano(p,l,2.1,2.1,1.1,Acabado.HIELO)
		&"ln_punetazo_de_puno":
			_pano(p,f,2.88,1.55,0.2,Acabado.ESTAMPA)
			_pano(p+f*2,l,2.54,1.29,0.59,Acabado.LISO)
		&"ln_remolino_de_bocamangas":
			for i in 4:
				var giro := l.rotated(Vector3.UP,PI*i/2)
				_pano(p+giro*1.33,giro.cross(Vector3.UP),4,1.95,0.4+i*0.23,Acabado.ESTAMPA)
		&"ln_garra_de_mimbre":
			for i in 3:
				_pano(p+l*(i-1)*0.97,f.rotated(Vector3.UP,(i-1)*0.27),2.47,0.74,0.17+i*0.07,Acabado.LISO)
		&"ln_cesto_volcado":
			_pano(p,l,3.2,3.2,0.4,Acabado.EXPRIMIR)
			for i in 5:
				_gota(p+l*1.6,l.rotated(Vector3.UP,(i-2)*0.55),0.66,0.23)
		&"ln_polvo_de_salina":
			_pano(p,-f,2.46,3.67,0.22,Acabado.SECAR)
			for s: float in [-1,1]:
				_gota(p+s*l*1.62,-f,0.65)
		&"ln_desecacion_de_alas":
			for s: float in [-1,1]:
				var eje := f.rotated(Vector3.UP,s*0.71)
				_pano(p+eje,eje,4.21,2.91,0.41,Acabado.SECAR)
				_pano(p-eje*1.71,-eje,2.75,1.8,0.89,Acabado.HIELO)
		&"ln_cepillo_de_nube":
			_pano(p,-l,4.56,1.47,0.24,Acabado.EXPRIMIR)
			_pano(p-l*1.58,f,3.1,1.64,0.49,Acabado.SECAR)
		&"ln_barrido_ascendente":
			for i in 4:
				_pano(p+f*(i-1)*1.74,l,2.1+i,1.71,0.37+i*0.27,Acabado.EXPRIMIR)
		&"ln_fondazo_de_hielo":
			_pano(p,-f,2.38,2.46,0.31,Acabado.HIELO)
		&"ln_costura_rendida":
			for i in 4:
				_pano(p+l*(i-1)*1.47,f,2.52,1.35,0.42+i*0.19,Acabado.HIELO)
		&"ln_aspa_de_vapor":
			_pano(p,l,3.23,1.28,0.14,Acabado.LISO)
			_pano(p,-f,3.23,1.28,0.45,Acabado.EXPRIMIR)
		&"ln_fulgor_de_paletas":
			for i in 6:
				var dir := f.rotated(Vector3.UP,i*PI/3)
				_gota(p+dir*1.1,dir.cross(Vector3.UP),0.35+i*0.11)
			_pano(p,f,3,3,0.95,Acabado.RAYO)
		&"ln_aguja_de_sastre":
			_pano(m,f,3.91,1.11,0.18,Acabado.RAYO)
			_pano(m,-f,3.91,1.11,0.54,Acabado.ESTAMPA)
		&"ln_zurcido_furtivo":
			for i in 5:
				var punto := p+l*(i-2)*1.32
				_pano(punto,f if i%2 else -f,2.21,1.17,0.31+i*0.22,Acabado.ESTAMPA if i%2 else Acabado.RAYO)
		&"ln_borde_de_encaje":
			_pano(p,l,4,1.63,0.18,Acabado.ESTAMPA)
			_pano(p,-l,4,1.63,0.52,Acabado.ESTAMPA)
		&"ln_servicio_de_mesa":
			_pano(p,f,5.13,3.61,0.49,Acabado.LISO)
			for s: float in [-1,1]:
				_pano(p+l*2.68*s,-l*s,2.19,5.31,0.92,Acabado.ESTAMPA)
		&"ln_codo_electrico":
			_pano(p,l,2.41,1.6,0.26,Acabado.RAYO)
			_pano(p+l,-f,2.5,1.5,0.42,Acabado.RAYO)
		&"ln_cambio_de_temporada":
			_pano(p,f,4.21,3.62,0.39,Acabado.HIELO)
			_pano(p,l,5.76,2.1,0.89,Acabado.SECAR)
			_pano(p,-f,6.71,1.53,1.36,Acabado.RAYO)

func _pano(p: Vector3, eje: Vector3, largo: float, ancho: float, t: float, modo: int) -> void:
	var color := Color("53cedb") if modo!=Acabado.SECAR else Color("ff754b")
	var inicio := p-eje*largo*0.5
	Telegraph.spawn(autor,&"line",inicio,eje,largo,ancho,color,t,true)
	if modo==Acabado.ESTAMPA:
		var lado := eje.cross(Vector3.UP)
		Telegraph.spawn(autor,&"line",p+eje*largo*0.5-lado*ancho*0.5,lado,ancho,0.21,Color.WHITE,t,true)
	var reloj := autor.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_doblar.bind(p,eje,largo,ancho,modo))

func _doblar(p: Vector3, eje: Vector3, largo: float, ancho: float, modo: int) -> void:
	if autor.is_dead():
		return
	var lado := eje.cross(Vector3.UP)
	var borde := p+eje*largo*0.5
	EnemyFx.burst(autor,p+Vector3.UP*0.5,Color("83fafd"),9,2.66)
	var vacio := true
	for c: Combatant in EnemyAttacks.hostiles(autor.get_tree()):
		var pos := c.world_position()
		var delta := pos-p
		if absf(delta.y)>2.45 or absf(delta.dot(eje))>largo*0.5 or absf(delta.dot(lado))>ancho*0.5:
			continue
		vacio = false
		var n := int(recibidos.get(c.uid,0))
		if n>=2:
			continue
		recibidos[c.uid] = n+1
		EnemyAttacks.strike(autor,ataque,c,1.0 if n==0 else 0.52)
		if modo==Acabado.ESTAMPA:
			var copia := pos+2.0*(borde-pos).dot(eje)*eje
			_pano(copia,lado,2.06,1.64,0.48,Acabado.LISO)
		elif modo==Acabado.RAYO:
			var vecino: Combatant = null
			var cerca := 5.0
			for otro: Combatant in EnemyAttacks.hostiles(autor.get_tree()):
				if otro!=c and pos.distance_to(otro.world_position())<cerca:
					vecino = otro
					cerca = pos.distance_to(otro.world_position())
			if vecino:
				_gota(pos,vecino.world_position()-pos,0.22)
			else:
				_pano(pos,-eje,1.41,1.41,0.57,Acabado.LISO)
	match modo:
		Acabado.EXPRIMIR:
			for s: float in [-1,1]:
				_gota(p+lado*s*ancho*0.5,lado*s,0.13)
		Acabado.SECAR:
			if vacio:
				_pano(p,eje,largo*0.69,ancho*0.69,0.52,Acabado.LISO)
		Acabado.HIELO:
			for s: float in [-1,1]:
				_gota(p+eje*s*largo*0.5,eje*s,0.19,0.31)

func _gota(p: Vector3, dir: Vector3, demora: float, radio := 0.24) -> void:
	var t := autor.create_tween()
	t.tween_interval(demora)
	t.tween_callback(_soltar.bind(p,dir.normalized(),radio))

func _soltar(p: Vector3, dir: Vector3, radio: float) -> void:
	if autor.is_dead() or dir.is_zero_approx():
		return
	EnemyProjectile.fire(autor,autor.combatant,p+Vector3.UP*0.87,dir,6.5,autor.attack_damage(ataque)*0.33,ataque.element,{"radius":radio,"life":0.93})
