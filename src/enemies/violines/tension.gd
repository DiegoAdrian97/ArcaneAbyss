extends RefCounted
## La distancia al centro de una cuerda determina su tensión. Al pulsar
## cerca de una clavija el daño es menor. Los puentes dividen la cuerda.
enum Toque { PINZAR, PARTIR, PEGAR, SERRAR, REBOTAR, CLAVAR }
var musico: Enemy
var ficha: Dictionary
var golpes := {}
var pegados := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,0.94,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var instrumento = new()
	instrumento.musico = e
	instrumento.ficha = a
	instrumento._tocar(e.global_position+(locked-e.global_position).limit_length(a.range))

func _tocar(p: Vector3) -> void:
	var o := musico.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = musico.facing()
	var l := f.cross(Vector3.UP)
	var m := o.lerp(p,0.5)
	match ficha.id:
		&"lv_giro_de_rosca":
			for i in 3:
				var radio := l.rotated(Vector3.UP,i*1.12)*(2.3-i*0.53)
				_hilo(p-radio,p+radio,0.16+i*0.21)
		&"lv_afinacion_subterranea":
			for i in 4:
				var n := o.lerp(p,(i+1)*0.25)
				_hilo(n-l*(4-i),n+l*(4-i),0.38+i*0.24,Toque.CLAVAR)
		&"lv_abrazo_de_pez":
			for lado: float in [-1,1]:
				_hilo(o+lado*l*1.7,p,0.22,Toque.PEGAR)
			_hilo(p-l,p+l,0.64,Toque.SERRAR)
		&"lv_barniz_con_escamas":
			for i in 3:
				var a := p+l*(i-1)*1.9
				_hilo(a-f*2,a+f*2,0.36,Toque.PEGAR)
			_hilo(p-l*4-f,p+l*4+f,0.85,Toque.PARTIR)
		&"lv_cincel_oblicuo":
			_hilo(p-l-f,p+l+f,0.18,Toque.PARTIR)
		&"lv_fractura_por_inclusion":
			_hilo(o,p+f,0.38,Toque.CLAVAR)
			for lado: float in [-1,1]:
				_hilo(m,p+lado*l*3,0.67,Toque.PARTIR)
		&"lv_coz_de_patin":
			_hilo(p-l*0.36-f,p-l*0.36+f*1.8,0.27,Toque.REBOTAR)
			_hilo(p+l*0.36-f,p+l*0.36+f*1.8,0.41)
		&"lv_surco_de_fuga":
			for lado: float in [-1,1]:
				_hilo(o+lado*l,p+lado*l+f*3,0.47,Toque.SERRAR)
			_hilo(p-l*1.6,p+l*1.6,0.75,Toque.CLAVAR)
		&"lv_patada_de_arco":
			_hilo(o-l,p+l*0.41,0.16,Toque.SERRAR)
			_hilo(p+l*0.41,o+l,0.48,Toque.PARTIR)
		&"lv_contrapunto_de_grillo":
			for i in 4:
				_hilo(p-l*3+f*(i-1),p+l*3-f*(i-1),0.35+i*0.19)
			for i in 3:
				_hilo(p-f*3+l*(i-1),p+f*3+l*(i-1),0.45+i*0.28,Toque.CLAVAR)
		&"lv_gancho_de_altura":
			_hilo(p+f,p-f,0.29,Toque.CLAVAR)
			_hilo(p-f,p-f+l*1.7,0.48,Toque.REBOTAR)
		&"lv_descenso_sin_freno":
			for i in 4:
				var caida := p+f*(3-i)
				_hilo(caida-l*(i+1),caida+l*(i+1),0.31+i*0.17,Toque.PARTIR if i==3 else Toque.PINZAR)
		&"lv_mazazo_partido":
			_hilo(m,p+f*0.73,0.26,Toque.PARTIR)
			_hilo(p-l*2,p+l*2,0.53,Toque.REBOTAR)
		&"lv_relevo_de_martillos":
			for i in 5:
				var mano := l*(1 if i%2 else -1)
				var clavo := m.lerp(p,i*0.25)
				_hilo(clavo+mano*2.7,clavo,0.39+i*0.2,Toque.CLAVAR)
		&"lv_batuta_de_filo":
			_hilo(p+l*2+f,p,0.16,Toque.PEGAR)
			_hilo(p,p-l*2+f,0.34,Toque.SERRAR)
			_hilo(p-f,p+f,0.52,Toque.PARTIR)
		&"lv_partitura_de_hundimiento":
			for i in 5:
				var r := p+f*(i-2)*1.38
				_hilo(r-l*4,r+l*4,0.4+absf(i-2)*0.24,Toque.PEGAR)
			for lado: float in [-1,1]:
				_hilo(p-f*3+l*lado,p+f*3+l*lado,1.18,Toque.PARTIR)
		&"lv_esquina_de_folio":
			_hilo(o,p,0.17)
			_hilo(p,p+l*2,0.35,Toque.CLAVAR)
			_hilo(p+l*2,o,0.61)
		&"lv_pagina_arrancada":
			for i in 5:
				var punta := l.rotated(Vector3.UP,PI*i/4)*3.6
				_hilo(p-f*1.2,p+punta,0.41+i*0.14,Toque.REBOTAR)
		&"lv_mordisco_de_tapa":
			_hilo(p-f*0.42-l,p-f*0.42+l,0.19,Toque.PEGAR)
			_hilo(p+f*0.42+l,p+f*0.42-l,0.44,Toque.CLAVAR)
		&"lv_siesta_en_astillas":
			for i in 5:
				var astilla := f.rotated(Vector3.UP,i*TAU/5)
				_hilo(p+astilla*0.4,p+astilla*3,0.57,Toque.PARTIR)
		&"lv_costra_de_laca":
			_hilo(p-l*1.55,p+l*1.55,0.2,Toque.PEGAR)
			_hilo(o,p+f*1.6,0.64,Toque.SERRAR)
		&"lv_colada_de_goma":
			for i in 5:
				var derrame := o.lerp(p,(i+1)*0.2)
				_hilo(derrame-l*(i+1)*0.61,derrame+l*(i+1)*0.61,0.34+i*0.19,Toque.PEGAR)
			_hilo(p,o,1.36,Toque.REBOTAR)
		&"lv_pico_de_sastre":
			_hilo(p+f*0.7,p-f*0.7,0.14,Toque.SERRAR)
			_hilo(p-f*0.7,p+l,0.37,Toque.PEGAR)
		&"lv_hurto_al_vuelo":
			_hilo(o,p,0.45,Toque.PEGAR)
			_hilo(p,p+l*3-f,0.69,Toque.REBOTAR)
			_hilo(p+l*3-f,o,1.05,Toque.SERRAR)
		&"lv_enganche_de_voluta":
			_hilo(p-l*1.6,p+f*0.43,0.21,Toque.REBOTAR)
			_hilo(p+f*0.43,p+l,0.41,Toque.CLAVAR)
		&"lv_despeje_del_risco":
			for i in 3:
				var n := p+f*i*1.62
				_hilo(n-l*3,n+l*3,0.37+i*0.31,Toque.REBOTAR if i<2 else Toque.PARTIR)
		&"lv_buche_de_arce":
			_hilo(o,p+f,0.32,Toque.CLAVAR)
			_hilo(p+l*1.31,p-l*1.31,0.62,Toque.PEGAR)
		&"lv_rizo_de_cepillo":
			var previo := p
			for i in 7:
				var sig := p+f.rotated(Vector3.UP,i*1.11)*(1+i*0.46)
				_hilo(previo,sig,0.32+i*0.14,Toque.SERRAR)
				previo = sig
		&"lv_tarugo_punzante":
			_hilo(o-l*0.8,p+f*0.36,0.16,Toque.CLAVAR)
			_hilo(o+l*0.8,p+f*0.36,0.36,Toque.PARTIR)
		&"lv_rastro_de_almas":
			for i in 6:
				var huella := p.lerp(o,i/6.0)+l*(0.53 if i%2 else -0.53)
				_hilo(huella-f*0.72,huella+f*0.72,0.38+i*0.15,Toque.PEGAR if i%2 else Toque.REBOTAR)
		&"lv_corte_de_azogue":
			_hilo(p-l*2,p+l*2,0.18,Toque.SERRAR)
			_hilo(p-f*2,p+f*2,0.51,Toque.SERRAR)
		&"lv_simetria_de_sierra":
			for lado: float in [-1,1]:
				_hilo(o,p+lado*l*3,0.37,Toque.SERRAR)
				_hilo(p+lado*l*3,p+f*2,0.6,Toque.SERRAR)
				_hilo(p+lado*l*3,p-lado*l*2-f,0.92,Toque.PARTIR)
		&"lv_lameton_de_cal":
			_hilo(o,p+f*0.76,0.16,Toque.PEGAR)
			_hilo(p+f*0.76,m,0.37,Toque.REBOTAR)
		&"lv_patron_de_salto":
			for i in 4:
				var salto := p+f*(i-1)*1.5
				if i%2:
					_hilo(salto-l,salto+l,0.34+i*0.26,Toque.CLAVAR)
				else:
					for lado: float in [-1,1]:
						_hilo(salto+lado*l*1.4, salto+lado*l*2.8,0.34+i*0.26)
		&"lv_tenaza_de_pluma":
			for lado: float in [-1,1]:
				_hilo(p+f+lado*l*1.9,p-f*0.35,0.23,Toque.REBOTAR)
		&"lv_mordaza_de_altura":
			for i in 3:
				var brazo := l*(2-i)
				_hilo(p-brazo-f*3,p-brazo+f*3,0.47+i*0.25,Toque.SERRAR)
				if i<2:
					_hilo(p+brazo-f*3,p+brazo+f*3,0.47+i*0.25,Toque.PEGAR)
		&"lv_portazo_de_estuche":
			_hilo(o-l,p+f,0.23,Toque.CLAVAR)
			_hilo(p-l*1.77,p+l*1.77,0.32,Toque.PARTIR)
		&"lv_bisagra_descentrada":
			for i in 5:
				var hoja := f.rotated(Vector3.UP,(i-2)*0.59)
				_hilo(p-f*2,p-f*2+hoja*5,0.38+i*0.17,Toque.PEGAR if i==2 else Toque.SERRAR)
		&"lv_asta_de_arce":
			_hilo(p-l*1.6,p+l*1.6,0.2,Toque.CLAVAR)
			for lado: float in [-1,1]:
				_hilo(p+l*lado,p+l*lado*1.46+f*2.2,0.42,Toque.SERRAR)
		&"lv_cuatro_tensiones":
			var modos := [Toque.PEGAR,Toque.CLAVAR,Toque.SERRAR,Toque.PARTIR]
			for i in 4:
				var llave := l*(i-1.5)
				_hilo(o+llave,p-llave+f*2,0.36+i*0.25,modos[i])

func _hilo(a: Vector3, b: Vector3, t: float, modo: int = Toque.PINZAR) -> void:
	var dir := (b-a).slide(Vector3.UP)
	if dir.length()<0.12:
		b = a+Vector3.RIGHT*0.12
		dir = b-a
	var tono := Color("ffbf48") if modo==Toque.PEGAR else Color("de81ff")
	Telegraph.spawn(musico,&"line",a,dir.normalized(),dir.length(),1.48,tono,t,true)
	var reloj := musico.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_pulsar.bind(a,b,modo))

func _pulsar(a: Vector3,b: Vector3,modo: int) -> void:
	if musico.is_dead():
		return
	var d := (b-a).slide(Vector3.UP)
	var lado := d.normalized().cross(Vector3.UP)
	var centro := a.lerp(b,0.5)
	EnemyAttacks.beam_visual(musico,a+Vector3.UP,b+Vector3.UP,ficha.element,0.057)
	var sono := false
	for c: Combatant in EnemyAttacks.hostiles(musico.get_tree()):
		var pos := c.world_position()
		var u := clampf((pos-a).dot(d)/d.length_squared(),0,1)
		var delta := pos-a.lerp(b,u)
		if absf(delta.y)>2.4 or delta.slide(Vector3.UP).length()>0.74:
			continue
		sono = true
		var n := int(golpes.get(c.uid,0))
		if n>=2:
			continue
		var fuerza := 1.12-absf(u-0.5)*0.52
		if modo==Toque.PEGAR:
			pegados[c.uid] = pos
		elif pegados.has(c.uid):
			var origen: Vector3 = pegados[c.uid]
			pegados.erase(c.uid)
			fuerza += minf(origen.distance_to(pos)*0.18,0.51)
		golpes[c.uid] = n+1
		EnemyAttacks.strike(musico,ficha,c,fuerza if n==0 else fuerza*0.56)
	match modo:
		Toque.PARTIR:
			for signo: float in [-1,1]:
				_hilo(centro+lado*signo*0.91,centro+lado*signo*2.65,0.42)
		Toque.SERRAR:
			_hilo(a+lado*0.88,b-lado*0.88,0.29)
		Toque.REBOTAR:
			if not sono:
				_hilo(b,centro+lado*2.4,0.38)
		Toque.CLAVAR:
			if sono:
				_hilo(b-lado*1.4,b+lado*1.4,0.4)
