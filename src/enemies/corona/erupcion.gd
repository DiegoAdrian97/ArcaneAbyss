extends RefCounted
## Cada ataque dispone sus propios respiraderos. Un respiradero puede lanzar
## metralla al enfriarse o estallar sólo si el jugador pisa su zona.
var actor: Enemy
var golpe: Dictionary
var impactos := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"cone",e.global_position,to,minf(3.0,a.range),56, color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var evento = new()
	evento.actor = e
	evento.golpe = a
	evento._abrir(locked)

func _abrir(p: Vector3) -> void:
	var o := actor.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = actor.facing()
	var l := f.cross(Vector3.UP)
	var medio := o.lerp(p,0.5)
	match golpe.id:
		&"ce_salto_sismico":
			_boca(o,1.4,0.23)
			_boca(p,1.6,0.55,-f)
		&"ce_repique_enterrado":
			for i in 3:
				_boca(p+f*(i-1)*2,1.22,0.3+i*0.36,l if i%2 else -l)
		&"ce_cizalla_roja":
			for s in [-1,1]:
				_corte(o+l*s*1.6,(f-l*s*0.58).normalized(),4,0.85,0.28)
		&"ce_puesta_termica":
			for i in 3:
				var radio := f.rotated(Vector3.UP,TAU*i/3)
				_boca(p+radio*1.75,1.38,0.68,-radio,true)
			_boca(p,0.95,0.33)
		&"ce_tarascada_porosa":
			_abanico(o,f,3.5,74,0.26)
			_corte(p,-f,2.1,0.72,0.53)
		&"ce_jauria_fosil":
			for s in [-1,1]:
				_corte(p+l*s*3-f*2,(f-l*s*1.5).normalized(),5,1.4,0.48)
			_boca(p+f*2,1.4,0.86,-f)
		&"ce_cuerno_obturador":
			_corte(o,f,4.2,1.5,0.31)
			_boca(o+f*4,1.3,0.49,f,true)
		&"ce_presion_retenida":
			_boca(p,2.3,0.99,f,true)
			for s in [-1,1]:
				_abanico(p+l*s*3,-l*s,2.5,94,0.39)
		&"ce_aspa_amarilla":
			for i in 3:
				_corte(o,f.rotated(Vector3.UP,(i-1)*PI/3),3.8,0.9,0.23+0.16*i)
		&"ce_polvareda_acida":
			for i in 5:
				var aspa := f.rotated(Vector3.UP,TAU*i/5)
				_boca(p+aspa*2,1.45,0.34+0.15*i,aspa.cross(Vector3.UP))
		&"ce_rosca_de_toba":
			_abanico(o,l,2.9,175,0.26)
			_abanico(o,-l,3.4,182,0.54)
		&"ce_rastro_calizo":
			for i in 5:
				_boca(o.lerp(p,(i+1)*0.2),1.21,1.18-i*0.16,f,true)
		&"ce_media_pica":
			_corte(o,f,4.8,0.72,0.23)
			_abanico(o+f*3,-f,2.5,109,0.57)
		&"ce_guardia_de_filo":
			_corte(medio-l*3,l,6,1,0.43)
			_boca(medio,1.95,0.67,f)
			_abanico(p+f,-f,3,60,1)
		&"ce_decreto_de_hierro":
			_abanico(o,f,3.8,134,0.36)
			for s in [-1,1]:
				_boca(p+l*s,0.92,0.72,l*s)
		&"ce_coronacion_fundida":
			for i in 6:
				var r := f.rotated(Vector3.UP,TAU*i/6)
				_boca(p+r*3,1.2,0.42,-r)
			_boca(p,1.8,1.28)
		&"ce_beso_de_fundente":
			_boca(p,1.15,0.22,-f,true)
			_abanico(p,f,2.3,116,0.49)
		&"ce_baile_de_caretas":
			for i in 4:
				var giro := f.rotated(Vector3.UP,PI*i/2)
				_abanico(p+giro*2.5,-giro,3.5,49,0.4+i*0.28)
		&"ce_pinza_de_acero":
			for s in [-1,1]:
				_abanico(p+l*s*1.7,-l*s,2.1,68,0.27)
		&"ce_fila_remachada":
			_corte(o,f,o.distance_to(p)+2,0.9,0.4)
			for i in 4:
				_boca(p-f*i,0.77,0.6+0.15*i,l if i%2 else -l,true)
		&"ce_garfio_febril":
			_corte(o+l*0.5,f,3.5,1.1,0.29)
			_corte(o+f*3+l,-l,3.1,1,0.51)
		&"ce_descarga_suspendida":
			_boca(p,2.55,0.87)
			for s in [-1,1]:
				_boca(p+f*s*3,1.18,0.46,-f*s)
		&"ce_colmillo_gris":
			_abanico(o,f,3.3,39,0.19)
			_boca(medio,1.3,0.56,l,true)
		&"ce_nube_constrictora":
			for i in 6:
				var serpiente := f.rotated(Vector3.UP,TAU*i/4)
				_boca(p+serpiente*(3-i*0.53),1.33,0.32+i*0.17)
		&"ce_hilo_tenso":
			_corte(p+l*2,-l,4,0.73,0.23)
			_corte(p-l*2,(o-p+l*2).normalized(),4,0.84,0.52)
		&"ce_picada_de_papel":
			_corte(p+f*4,-f,6,1.62,0.48)
			_abanico(p-f*2,-f,4.1,105,0.81)
		&"ce_testarazo_dorado":
			_boca(medio,1.3,0.21)
			_boca(p+f,1.55,0.36,f)
		&"ce_desprendimiento_falso":
			for i in 4:
				var borde := p+l*(i-1.5)*1.8
				_boca(borde,1.25,0.48 if i in [0,3] else 1.02,-f,i in [1,2])
		&"ce_espina_de_lapilli":
			_boca(o,1.9,0.31,f)
			_boca(p,0.95,0.59,-f)
		&"ce_nido_explosivo":
			_boca(p,1.8,0.32,l,true)
			for i in 4:
				_boca(p+f.rotated(Vector3.UP,i*PI/2)*2.4,1.35,0.88,f.rotated(Vector3.UP,i*PI/2))
		&"ce_pico_de_yesca":
			_abanico(o+f*3.5,-f,2.6,55,0.3)
			_boca(p,1.05,0.71,f,true)
		&"ce_vuelo_rasante":
			for s in [-1,1]:
				_corte(p+l*s*1.4-f*4,f,8,1.45,0.45)
			_corte(p+f*4,-f,8,1.5,0.94)
		&"ce_cuchara_de_fosa":
			_abanico(p,-f,3.1,89,0.25)
			_boca(p+f,1.4,0.43,-f)
		&"ce_entierro_en_seco":
			for i in 3:
				_corte(p+l*3+f*(i-1)*1.6,-l,6,1.5,0.46+i*0.21)
			_boca(p,2.1,1.24,f,true)
		&"ce_pulso_de_bronce":
			_boca(o,1.8,0.23)
			_abanico(o,f,4,156,0.58)
		&"ce_toque_de_queda":
			for i in 3:
				_boca(p,1.28,0.4+i*0.46,f.rotated(Vector3.UP,i*TAU/3),i==1)
		&"ce_vara_de_lava":
			_corte(o-l,f,3.8,0.9,0.2)
			_corte(o+l,f,3.8,0.9,0.2)
			_corte(o,f,4,1.12,0.45)
		&"ce_bosque_instantaneo":
			for i in 3:
				for s in [-1,1]:
					_boca(p+l*s*(2-i*0.76)+f*(i-1)*1.3,0.96,0.37+i*0.23,l*s,true)
		&"ce_aguijon_de_altura":
			_corte(o+f*4,-f,4,0.95,0.29)
			_boca(o,1.34,0.62,f,true)
		&"ce_corriente_ascendente":
			_boca(medio,2.1,0.3,f)
			_abanico(medio,f,6,58,0.7)
			_boca(p+f*2,1.7,1.08,-f)

func _boca(p: Vector3, r: float, t: float, salida := Vector3.ZERO, mina := false) -> void:
	_programar(&"circle",p,Vector3.FORWARD,r,0,t,salida,mina)

func _corte(p: Vector3, f: Vector3, largo: float, ancho: float, t: float) -> void:
	_programar(&"line",p,f,largo,ancho,t)

func _abanico(p: Vector3, f: Vector3, r: float, arco: float, t: float) -> void:
	_programar(&"cone",p,f,r,arco,t)

func _programar(forma: StringName, p: Vector3, f: Vector3, r: float, extra: float, t: float, salida := Vector3.ZERO, mina := false) -> void:
	var color := Color("c3fb45") if mina else EnemyFx.color(golpe.element)
	Telegraph.spawn(actor,forma,p,f,r,extra,color,t,true)
	var reloj := actor.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_estallar.bind(forma,p,f,r,extra,salida,mina))

func _estallar(forma: StringName, p: Vector3, f: Vector3, r: float, extra: float, salida: Vector3, mina: bool) -> void:
	if actor.is_dead():
		return
	var tocado := false
	for c: Combatant in EnemyAttacks.hostiles(actor.get_tree()):
		var v := c.world_position()-p
		if absf(v.y)>2.7:
			continue
		v.y = 0
		var alcance := v.length() <= r
		if forma == &"line":
			alcance = v.dot(f)>=0 and v.dot(f)<=r and absf(v.dot(f.cross(Vector3.UP))) <= extra/2
		elif forma == &"cone":
			alcance = alcance and v.normalized().dot(f) >= cos(deg_to_rad(extra/2))
		if alcance and int(impactos.get(c.uid,0)) < 2:
			tocado = true
			impactos[c.uid] = int(impactos.get(c.uid,0))+1
			EnemyAttacks.strike(actor,golpe,c)
	if mina and not tocado:
		return
	var origen := p+Vector3.UP*0.78
	EnemyFx.burst(actor,origen,EnemyFx.color(golpe.element),17,3.7)
	if not salida.is_zero_approx():
		EnemyProjectile.fire(actor,actor.combatant,origen,salida,8.5,actor.attack_damage(golpe)*0.38,golpe.element,{"life":0.9})
