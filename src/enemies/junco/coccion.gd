extends RefCounted
## Cada vasija se cuece desde el centro. La ranura clara indica por dónde
## saldrán las esquirlas. Las azules conservan el centro hueco.
enum Tipo { MACIZA, HUECA, POROSA, QUEBRADIZA, MOLDE, HORNO }
var autor: Enemy
var ataque: Dictionary
var golpes := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,1,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var lote = new()
	lote.autor = e
	lote.ataque = a
	lote._cocer(e.global_position+(locked-e.global_position).limit_length(a.range))

func _cocer(p: Vector3) -> void:
	var o := autor.global_position
	var f := (p-o).slide(Vector3.UP).normalized()
	if f.is_zero_approx():
		f = autor.facing()
	var l := f.cross(Vector3.UP)
	var m := o.lerp(p,0.5)
	match ataque.id:
		&"hj_lengua_de_barbotina":
			for i in 4:
				_pieza(p.lerp(o,i*0.28),-f,0.86-i*0.08,0.16+i*0.09)
		&"hj_derrame_de_engobe":
			_pieza(p,f,1.36,0.34,Tipo.MOLDE)
			for i in 5:
				_pieza(p+f*i*0.83+l*sin(i*1.6),l,0.68,0.52+i*0.15)
		&"hj_rasante_de_alfarera":
			_pieza(p,f,0.97,0.19,Tipo.POROSA)
			_pieza(p+f*1.54,-f,0.62,0.43,Tipo.QUEBRADIZA)
		&"hj_pulido_al_vuelo":
			for i in 7:
				var ala := l.rotated(Vector3.UP,i*TAU/7)
				_pieza(p+ala*1.88,ala.cross(Vector3.UP),0.73,0.3+i*0.1,Tipo.POROSA)
		&"hj_vientre_firmado":
			_pieza(p,-l,1.18,0.21,Tipo.MOLDE)
			_pieza(p+l*0.88,f,0.4,0.22)
		&"hj_serie_apocrifa":
			for i in 4:
				var centro := o.lerp(p,1.0-i*0.23)
				_pieza(centro,l if i%2 else -l,1.03,0.32+i*0.22,Tipo.MOLDE)
		&"hj_palanca_de_pozo":
			_pieza(p,-f,1.02,0.16)
			_pieza(o-f*1.37,f,1.04,0.39,Tipo.HORNO)
		&"hj_vuelco_del_cubo":
			_pieza(p,-f,2.46,0.35,Tipo.HUECA)
			for i in 3:
				_pieza(p-f*i*1.48,f,1.17-i*0.21,0.72+i*0.12,Tipo.QUEBRADIZA)
		&"hj_mordida_bivalva":
			for lado: float in [-1,1]:
				_pieza(p+l*lado*0.61,-l*lado,0.91,0.2,Tipo.MOLDE)
		&"hj_camada_en_negativo":
			for i in 3:
				var pata := f.rotated(Vector3.UP,i*TAU/3)
				_pieza(p+pata*1.4,-pata,1.62,0.57,Tipo.HUECA)
		&"hj_pellizco_de_oreja":
			_pieza(p+l*0.34,-l,0.87,0.14,Tipo.POROSA)
			_pieza(p-l*0.79,l,0.77,0.32,Tipo.HORNO)
		&"hj_anforas_gemelas":
			for lado: float in [-1,1]:
				_pieza(p+l*lado*2.24,-l*lado,1.4,0.36,Tipo.QUEBRADIZA)
				_pieza(p+l*lado*0.74,f*lado,0.8,0.81,Tipo.POROSA)
		&"hj_hocico_de_hollin":
			_pieza(m,f,1.55,0.18,Tipo.HORNO)
		&"hj_galerias_de_tiro":
			for i in 5:
				_pieza(p+l*(i-2)*1.37,f if i%2 else -f,0.78,0.36+absi(i-2)*0.13,Tipo.POROSA)
		&"hj_pulgar_del_maestro":
			_pieza(p,l,0.74,0.15,Tipo.QUEBRADIZA)
			_pieza(p,l,1.98,0.58,Tipo.HUECA)
		&"hj_hornada_de_suplentes":
			for c: Combatant in EnemyAttacks.hostiles(autor.get_tree()):
				var pos := c.world_position()
				if pos.distance_to(p)<5:
					_pieza(pos,-f,1.08,0.51,Tipo.MOLDE)
					_pieza(pos.lerp(o,0.44),f,0.88,0.79,Tipo.HORNO)
		&"hj_trote_de_tiesto":
			for i in 5:
				_pieza(o.lerp(p,(i+1)*0.2)+l*(0.33 if i%2 else -0.33),f,0.63,0.12+i*0.077)
		&"hj_romper_filas":
			for i in 4:
				var pie := o.lerp(p,0.4+i*0.2)
				_pieza(pie,l if i<2 else -l,0.94,0.58-i*0.08,Tipo.QUEBRADIZA)
		&"hj_pico_de_carbon":
			_pieza(p,f,0.64,0.13,Tipo.HORNO)
			_pieza(p+f*0.48,-f,0.59,0.38,Tipo.MOLDE)
		&"hj_empollada_de_brasas":
			for i in 5:
				var huevo := f.rotated(Vector3.UP,i*TAU/5)
				_pieza(p+huevo*1.23,-huevo,0.59,0.66+i*0.09,Tipo.HORNO)
			_pieza(p,f,0.91,0.35)
		&"hj_pataleo_de_charca":
			for i in 4:
				var talon := f.rotated(Vector3.UP,i*PI/2)
				_pieza(p+talon*0.58,talon,0.69,0.15+i*0.09,Tipo.POROSA)
		&"hj_ocho_orillas":
			for i in 8:
				var orilla := l.rotated(Vector3.UP,i*PI/4)
				_pieza(p+orilla*(1.32 if i%2 else 2.86),-orilla,1.53,0.37+0.43*(i%2),Tipo.HUECA)
		&"hj_soplete_de_fibra":
			_pieza(p,f,0.88,0.23)
			for i in 3:
				_astilla(o,f.rotated(Vector3.UP,(i-1)*0.34))
		&"hj_ramillete_en_llamas":
			for i in 5:
				var fibra := f.rotated(Vector3.UP,(i-2)*0.56)
				_pieza(p-f*2+fibra*2,fibra,0.71,0.52,Tipo.HORNO)
		&"hj_bigotes_vidriados":
			_pieza(p,-f,0.76,0.13)
			for lado: float in [-1,1]:
				_pieza(m+l*lado*1.04,(f-l*lado).normalized(),0.56,0.24,Tipo.POROSA)
		&"hj_esmalte_cuarteado":
			_pieza(p,l,1.86,0.38,Tipo.QUEBRADIZA)
			for i in 3:
				var grieta := f.rotated(Vector3.UP,i*TAU/3)
				_pieza(p+grieta*2.37,grieta,0.93,0.82,Tipo.QUEBRADIZA)
		&"hj_boca_de_abono":
			_pieza(p,-f,1.69,0.14,Tipo.HUECA)
			_pieza(p,-f,0.92,0.4,Tipo.HORNO)
		&"hj_semillero_dentado":
			for i in 6:
				var semilla := l*(i%3-1)*1.62+f*(i/3.0-0.5)*2.51
				_pieza(p+semilla,f,0.93,0.38+i*0.07,Tipo.MOLDE)
		&"hj_garras_de_colada":
			for i in 3:
				_pieza(p+l*(i-1)*0.77-f*absi(i-1)*0.42,f,0.52,0.19,Tipo.POROSA)
		&"hj_metal_en_picada":
			_pieza(p,f,1.21,0.29,Tipo.HORNO)
			for i in 3:
				_pieza(p+f*(i+1)*1.22,-f,0.69+i*0.49,0.47+i*0.18,Tipo.HUECA)
		&"hj_tope_de_ocarina":
			_pieza(p,-f,1.09,0.19,Tipo.QUEBRADIZA)
			_pieza(o,f,0.69,0.48,Tipo.POROSA)
		&"hj_fuga_de_agujeros":
			for i in 6:
				var nota := f.rotated(Vector3.UP,0.46*(i-2))
				_pieza(p-f*3+nota*3,-nota,0.55,0.31+i*0.12,Tipo.POROSA)
		&"hj_tajo_de_desmolde":
			for i in 5:
				_pieza(p+(l+f*0.33)*(i-2)*0.65,l,0.48,0.14+i*0.04)
		&"hj_zancos_cruzados":
			for lado: float in [-1,1]:
				for i in 3:
					_pieza(p+(f+l*lado)*(i-1)*1.62,-l*lado,0.98,0.55+lado*0.18,Tipo.MOLDE)
		&"hj_asa_de_luz":
			_pieza(p+l,-l,1.43,0.19,Tipo.HUECA)
			_pieza(p-l*0.67,l,0.58,0.41,Tipo.POROSA)
		&"hj_procesion_de_patios":
			for i in 4:
				_pieza(o.lerp(p,0.25*(i+1)),f,1.27,0.28+i*0.25,Tipo.HORNO)
			_pieza(p,-f,2.38,1.32,Tipo.HUECA)
		&"hj_latigo_de_bolsa":
			for i in 5:
				var cola := f.rotated(Vector3.UP,(i-2)*0.58)
				_pieza(m+cola*o.distance_to(m),cola,0.84,0.14+i*0.054)
		&"hj_reflujo_de_aire":
			for i in 4:
				_pieza(p,f,3.81-i*0.96,0.3+i*0.22,Tipo.HUECA if i<3 else Tipo.POROSA)
		&"hj_rama_de_alero":
			_pieza(p+f*0.46,-f,1.18,0.16,Tipo.HORNO)
			for i in 3:
				_pieza(m-l*i*0.72,f,0.45,0.4+i*0.08)
		&"hj_tejado_desarmado":
			for i in 7:
				var teja := p+l*(i-3)*1.14+f*absi(i-3)*0.79
				_pieza(teja,-f,0.68,0.32+absi(i-3)*0.22,Tipo.QUEBRADIZA)

func _pieza(p: Vector3, dir: Vector3, r: float, t: float, tipo := Tipo.MACIZA) -> void:
	var color := Color("da6338")
	if tipo == Tipo.HUECA:
		color = Color("37beec")
		Telegraph.spawn(autor,&"circle",p,dir,r*0.54,0,Color.WHITE,t,true)
	elif tipo in [Tipo.POROSA,Tipo.QUEBRADIZA,Tipo.HORNO]:
		Telegraph.spawn(autor,&"line",p,dir,r+0.7,0.16,Color.WHITE,t,true)
	Telegraph.spawn(autor,&"circle",p,dir,r,0,color,t,true)
	var reloj := autor.create_tween()
	reloj.tween_interval(t)
	reloj.tween_callback(_romper.bind(p,dir,r,tipo))

func _romper(p: Vector3, dir: Vector3, r: float, tipo: int) -> void:
	if autor.is_dead():
		return
	EnemyFx.burst(autor,p+Vector3.UP*0.32,Color("fd9848"),6,2.1)
	var pisada := false
	for c: Combatant in EnemyAttacks.hostiles(autor.get_tree()):
		var d := c.world_position()-p
		var distancia := d.slide(Vector3.UP).length()
		if absf(d.y)>2.35 or distancia>r or (tipo==Tipo.HUECA and distancia<r*0.54):
			continue
		pisada = true
		var n := int(golpes.get(c.uid,0))
		if n>=2:
			continue
		golpes[c.uid] = n+1
		EnemyAttacks.strike(autor,ataque,c,1.0 if n==0 else 0.4)
		if tipo==Tipo.MOLDE:
			_pieza(p+d.slide(Vector3.UP)*2,dir,0.68,0.48,Tipo.HUECA)
	if tipo==Tipo.POROSA or (tipo==Tipo.HORNO and not pisada):
		_astilla(p,dir)
	elif tipo==Tipo.QUEBRADIZA:
		for lado: float in [-1,1]:
			_astilla(p,dir.rotated(Vector3.UP,lado*(0.88 if pisada else 0.28)))

func _astilla(p: Vector3, dir: Vector3) -> void:
	EnemyProjectile.fire(autor,autor.combatant,p+Vector3.UP*0.82,dir,5.3,autor.attack_damage(ataque)*0.27,ataque.element,{"radius":0.2,"life":0.74})
