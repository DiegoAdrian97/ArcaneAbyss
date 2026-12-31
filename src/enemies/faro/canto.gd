extends RefCounted
## Las fuentes de un mismo compás se resuelven juntas. En azul sólo
## lastima el cruce de dos voces. En ámbar ese cruce queda en silencio.
enum Voz { SIMPLE, UNISONO, CONTRAFASE, HUECO, RETORNO, PERSECUCION, FUGA }
var actor: Enemy
var ataque: Dictionary
var impactos := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,1.2,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var sonar = new()
	sonar.actor = e
	sonar.ataque = a
	sonar._cantar(e.global_position+(locked-e.global_position).limit_length(a.range))

func _cantar(p: Vector3) -> void:
	var o := actor.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = actor.facing()
	var l := f.cross(Vector3.UP)
	var m := o.lerp(p,0.5)
	match ataque.id:
		&"fb_repique_de_escamas":
			_compas([p],1.1,0.16,Voz.RETORNO)
			_compas([p+l,p-l],1.4,0.59,Voz.CONTRAFASE)
		&"fb_banco_de_bronce":
			for i in 4:
				var centro := p+f*(i-1)*1.3
				_compas([centro-l,centro+l,centro+f],1.49,0.34+0.21*i,Voz.UNISONO)
		&"fb_pellizco_de_valva":
			for i in 3:
				var borde := l*(1.94-i*0.83)
				_compas([p-borde,p+borde],1.16,0.18+i*0.17,Voz.UNISONO if i==2 else Voz.CONTRAFASE)
		&"fb_marejada_inversa":
			for i in 5:
				var base := p.lerp(o,i*0.25)
				_compas([base-l*1.6,base,base+l*1.6],1.28,0.3+i*0.23,Voz.CONTRAFASE)
		&"fb_soplido_ronco":
			_compas([m,p+f*0.55],1.93,0.19,Voz.UNISONO)
			_compas([p+f*2.1],1.5,0.56,Voz.FUGA)
		&"fb_acorde_de_espuma":
			for i in 3:
				var eje := l.rotated(Vector3.UP,i*PI/3)
				_compas([p-eje*1.8,p+eje*1.8],2.14,0.36+i*0.31,Voz.UNISONO)
		&"fb_nudo_de_cola":
			_compas([p],1.04,0.17)
			_compas([p],2.96,0.61,Voz.HUECO)
		&"fb_cabo_al_agua":
			for i in 4:
				_compas([o.lerp(p,i*0.25)+l*(1 if i%2 else -1)],1.42,0.32+i*0.13,Voz.RETORNO)
			_compas([p],1.4,0.93,Voz.PERSECUCION)
		&"fb_punto_de_luz":
			_compas([p],1.23,0.22,Voz.PERSECUCION)
		&"fb_mensaje_interrumpido":
			for i in [0,1,4]:
				var letra := p+l*(float(i)-1.0)
				_compas([letra,letra+f,letra-f] if i==1 else [letra],1.0,0.29+float(i)*0.24,Voz.SIMPLE if i==1 else Voz.FUGA)
		&"fb_diente_de_proa":
			_compas([p-l,p+l],1.31,0.17,Voz.UNISONO)
			for lado: float in [-1,1]:
				_compas([p+f+l*lado],0.94,0.37,Voz.RETORNO)
		&"fb_astillado_de_quilla":
			for i in 4:
				var eje := f.rotated(Vector3.UP,(i-1.5)*0.63)
				_compas([p+eje*i,p+eje*(i+1)],1.05,0.29+0.17*i,Voz.CONTRAFASE)
		&"fb_bota_de_lastre":
			_compas([p-l*0.42],1.47,0.32)
			_compas([p+l*0.42],2.28,0.74,Voz.HUECO)
			_compas([o],1.3,0.88)
		&"fb_aire_prestado":
			_compas([o,p],2.41,0.44,Voz.CONTRAFASE)
			_compas([m],2.31,0.96,Voz.PERSECUCION)
		&"fb_orden_de_varada":
			_compas([p],1.5,0.22,Voz.FUGA)
			_compas([o+l*2,p,o-l*2],2.47,0.71,Voz.UNISONO)
		&"fb_caceria_de_ecos":
			for i in 3:
				var giro := f.rotated(Vector3.UP,TAU*i/3)
				_compas([p+giro*1.6],2.1,0.37+i*0.25,Voz.PERSECUCION)
		&"fb_mordaza_de_hierro":
			_compas([p-f,p+f],1.53,0.2,Voz.UNISONO)
			_compas([p-f,p+f],1.53,0.55,Voz.CONTRAFASE)
		&"fb_dentadura_suelta":
			for i in 7:
				var arco := l.rotated(Vector3.UP,PI*i/6)
				_compas([p+arco*2.3],0.93,0.36,Voz.FUGA)
			_compas([p],1.7,0.77)
		&"fb_picado_de_auxilio":
			_compas([p],1.29,0.26,Voz.RETORNO)
			_compas([p+f*1.4,p+l*2,p-l*2],1.82,0.68,Voz.UNISONO)
		&"fb_lluvia_de_anillas":
			for i in 3:
				_compas([p+l*(i-1)*2.25],2.53,0.4+i*0.32,Voz.HUECO)
		&"fb_duela_suelta":
			_compas([m,p,p+f],1.05,0.17)
			_compas([p+f*2.2],1.07,0.51,Voz.RETORNO)
		&"fb_correo_a_la_deriva":
			for i in 5:
				_compas([p.lerp(o,i*0.2)+l*sin(i*PI/2)],1.23,0.39+i*0.23,Voz.FUGA)
		&"fb_boton_urticante":
			_compas([p+l*0.47,p-l*0.47,p+f*0.47,p-f*0.47],1.0,0.21,Voz.UNISONO)
		&"fb_jardin_de_solapas":
			for i in 5:
				var petalo := f.rotated(Vector3.UP,TAU*i/5)
				_compas([p+petalo*2.7,p+petalo],1.29,0.39+(i%2)*0.48,Voz.CONTRAFASE)
		&"fb_salto_de_aguja":
			_compas([o,p],1.16,0.24)
			_compas([m],1.21,0.58,Voz.PERSECUCION)
		&"fb_brujula_de_hueso":
			_compas([p+Vector3.FORWARD*2,p],1.65,0.35,Voz.CONTRAFASE)
			_compas([p+Vector3.LEFT*2,p+Vector3.RIGHT*2],2.44,0.74,Voz.UNISONO)
			_compas([p+Vector3.BACK*2],1.5,1.07,Voz.RETORNO)
		&"fb_tiento_de_mar":
			_compas([o-l,p],1.27,0.24)
			_compas([o+l,p],1.27,0.51,Voz.CONTRAFASE)
		&"fb_trenza_salobre":
			for i in 7:
				var cruce := m.lerp(p,i/6.0)
				var hilo := l*cos(i*PI/3)*1.91
				_compas([cruce+hilo,cruce-hilo],1.29,0.34+i*0.15,Voz.UNISONO if i%3 else Voz.SIMPLE)
		&"fb_aleta_negra":
			_compas([p-l*0.8,p+l*1.85],1.56,0.2,Voz.CONTRAFASE)
			_compas([p-l*0.8,p+l*1.85],1.92,0.62,Voz.UNISONO)
		&"fb_cielo_derramado":
			_compas([m,p,p+f*2],2.75,0.47,Voz.UNISONO)
			_compas([p],4.44,1.03,Voz.HUECO)
		&"fb_brazo_ausente":
			_compas([p,p-l*1.8,p+f*1.8,p-f*1.8],1.26,0.2,Voz.CONTRAFASE)
		&"fb_rumbo_incompleto":
			for i in 4:
				var brazo := f.rotated(Vector3.UP,i*TAU/5)
				_compas([p+brazo,p+brazo*3],1.45,0.46,Voz.UNISONO)
			_compas([p],1.31,0.94,Voz.FUGA)
		&"fb_pabilo_frio":
			_compas([p+f*0.47],1.39,0.16,Voz.FUGA)
			_compas([p],0.85,0.66,Voz.PERSECUCION)
		&"fb_vigilia_de_redes":
			for i in 3:
				var nudo := p+f*(i-1)*2
				_compas([nudo,nudo+l*2,nudo-l*2],1.61,0.39+i*0.35,Voz.CONTRAFASE if i!=1 else Voz.RETORNO)
		&"fb_nota_de_vidrio":
			_compas([p-l*0.62,p+l*0.62],1.54,0.21,Voz.UNISONO)
			_compas([p-f*0.62,p+f*0.62],1.54,0.57,Voz.UNISONO)
		&"fb_doble_frecuencia":
			for i in 5:
				var uno := l*sin(i*PI/2)*2
				var dos := f*cos(i*PI/3)*2
				_compas([p+uno,p+dos],1.62,0.41+i*0.22,Voz.UNISONO if i%2 else Voz.CONTRAFASE)
		&"fb_borde_de_nacar":
			_compas([p-f*0.86],1.47,0.17,Voz.PERSECUCION)
			_compas([p+f*0.86],1.47,0.42,Voz.RETORNO)
		&"fb_regata_perlada":
			for i in 4:
				_compas([o.lerp(p,(i+1)*0.25)-l,p.lerp(o,i*0.25)+l],1.51,0.37+i*0.29,Voz.CONTRAFASE)
		&"fb_golpe_de_cana":
			_compas([p+l,p,p-l],1.22,0.24,Voz.UNISONO)
			_compas([p-l*2.45],1.22,0.56,Voz.PERSECUCION)
		&"fb_virada_a_babor":
			for i in 5:
				var curva := p-l*2+l.rotated(Vector3.UP,-PI*i/8)*2
				_compas([curva],1.7,0.32+i*0.21,Voz.HUECO if i%2 else Voz.RETORNO)

func _compas(fuentes: Array, radio: float, demora: float, voz := Voz.SIMPLE) -> void:
	var tinta := Color("ff6458")
	if voz == Voz.UNISONO:
		tinta = Color("56dfff")
	elif voz == Voz.CONTRAFASE:
		tinta = Color("ffa736")
	for punto: Vector3 in fuentes:
		Telegraph.spawn(actor,&"circle",punto,Vector3.FORWARD,radio,0,tinta,demora,true)
		if voz == Voz.HUECO:
			Telegraph.spawn(actor,&"circle",punto,Vector3.FORWARD,radio*0.51,0,Color("66ffbc"),demora,true)
	var reloj := actor.create_tween()
	reloj.tween_interval(demora)
	reloj.tween_callback(_resolver.bind(fuentes,radio,voz,tinta))

func _resolver(fuentes: Array, radio: float, voz: int, tinta: Color) -> void:
	if actor.is_dead():
		return
	for punto: Vector3 in fuentes:
		EnemyFx.burst(actor,punto+Vector3.UP*0.45,tinta,6,2.1)
	var silencio := true
	for c: Combatant in EnemyAttacks.hostiles(actor.get_tree()):
		var pos := c.world_position()
		var notas := 0
		for foco: Vector3 in fuentes:
			var dist := (pos-foco).slide(Vector3.UP).length()
			if absf(pos.y-foco.y)<2.3 and dist<=radio and (voz!=Voz.HUECO or dist>=radio*0.51):
				notas += 1
		if notas==0 or (voz==Voz.UNISONO and notas<2) or (voz==Voz.CONTRAFASE and notas>1):
			continue
		silencio = false
		var n := int(impactos.get(c.uid,0))
		if n>=2:
			continue
		impactos[c.uid] = n+1
		EnemyAttacks.strike(actor,ataque,c,1.0 if n==0 else 0.56)
		if voz==Voz.PERSECUCION:
			_compas([pos],radio*1.21,0.53,Voz.HUECO)
		elif voz==Voz.RETORNO:
			_compas([actor.global_position.lerp(pos,0.5)],1.26,0.47)
	if silencio and voz==Voz.FUGA and is_instance_valid(actor.target):
		var origen: Vector3 = fuentes[0]
		_compas([origen+(actor.target.world_position()-origen).limit_length(2.8)],radio,0.55)
