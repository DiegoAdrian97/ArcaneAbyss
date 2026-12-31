extends RefCounted
## Cada tirada se compone de tipos, espacios en blanco y signos de corrección.
## Las reservas blancas recortan la tinta antes de anunciar y resolver el golpe.
const TINTA := Color("c72e52")
const PAPEL := Color("ffecac")
var actor: Enemy
var ataque: Dictionary
var centro: Vector3
var frente: Vector3
var lateral: Vector3
var golpes := {}
var matriz := {}
var reservas := {}

static func telegraph(e: Enemy, a: Dictionary, to: Vector3, color: Color, w: float) -> Telegraph:
	return Telegraph.spawn(e,&"circle",e.global_position+to.limit_length(a.range),to,0.78,0,color,w)

static func release(e: Enemy, a: Dictionary, locked: Vector3) -> void:
	var imprenta = new()
	imprenta.actor = e
	imprenta.ataque = a
	imprenta.centro = locked
	imprenta.frente = (locked-e.global_position).slide(Vector3.UP).normalized()
	if imprenta.frente.is_zero_approx():
		imprenta.frente = e.facing()
	imprenta.lateral = imprenta.frente.cross(Vector3.UP)
	imprenta._componer()

func _componer() -> void:
	match ataque.id:
		&"ir_diente_de_portada":
			_fila(0,-1,1)
			_tipo(-1,-1)
			_tipo(1,-1)
			_imprimir(0.21)
		&"ir_plaga_de_titulares":
			for i in 3:
				_fila(i-1,-3,3)
				_blanco(i*2-2,i-1)
				_imprimir(0.42+0.32*i)
		&"ir_pasada_fresca":
			_columna(0,-2,1)
			_imprimir(0.22)
			_girar()
			_imprimir(0.56)
		&"ir_segunda_impresion":
			_fila(0,-2,2)
			_columna(-2,-1,1)
			_imprimir(0.4)
			_invertir()
			_blanco(0,0)
			_imprimir(0.92)
		&"ir_patada_de_serifa":
			_columna(0,-1,1)
			_fila(-1,-1,1)
			_imprimir(0.26)
		&"ir_palabra_en_fuga":
			for i in 3:
				_columna(i-1,-1,1)
				_tipo(i,1)
				_imprimir(0.37+i*0.26)
				matriz.clear()
		&"ir_tacha_oblicua":
			_sesgo(1,1)
			_imprimir(0.19)
			_sesgo(-1,1)
			_imprimir(0.46)
		&"ir_margen_prohibido":
			_marco(2)
			_blanco(0,-2)
			_imprimir(0.42)
			_negativo(2)
			_imprimir(1.05)
		&"ir_trazo_partido":
			_fila(0,-2,1)
			_blanco(-1,0)
			_tipo(-1,1)
			_imprimir(0.24)
		&"ir_rubrica_viuda":
			for i in range(-2,3):
				_tipo(i,i%2)
				_tipo(i,1-i)
			_imprimir(0.46)
			_girar()
			_invertir()
			_imprimir(0.89)
		&"ir_caparazon_de_imprenta":
			_relleno(1)
			_blanco(0,1)
			_blanco(0,-1)
			_imprimir(0.36)
		&"ir_caja_volcada":
			for i in range(-2,3):
				for j in range(-2,3):
					if (i+j)%2==0:
						_tipo(i,j)
			_imprimir(0.48)
			_negativo(2)
			_imprimir(1.1)
		&"ir_vara_de_ajuste":
			_columna(0,-2,2)
			_imprimir(0.21)
			_fila(1,-1,1)
			_imprimir(0.5)
		&"ir_fila_de_presos":
			for i in 3:
				_columna(i-2,-2,2)
				_columna(2-i,-2,2)
				_blanco(2-i,i-1)
				_imprimir(0.35+0.32*i)
				matriz.clear()
		&"ir_fallo_invertido":
			_fila(0,0,2)
			_columna(0,-1,1)
			_imprimir(0.24)
			_invertir()
			_blanco(0,0)
			_imprimir(0.58)
		&"ir_edicion_definitiva":
			_relleno(2)
			for i in range(-2,3):
				_blanco(i,i)
			_imprimir(0.61)
			_negativo(2)
			_imprimir(1.08)
			_invertir()
			_imprimir(1.53)
		&"ir_bisagra_de_corte":
			_sesgo(-1,2)
			_imprimir(0.28)
			matriz.clear()
			_fila(0,-2,2)
			_imprimir(0.59)
		&"ir_recorte_de_margen":
			for i in range(3,0,-1):
				_fila(i,-i,i)
				_fila(-i,-i,i)
				_imprimir(1.37-i*0.29)
				matriz.clear()
		&"ir_pico_de_aviso":
			_tipo(0,0)
			_tipo(1,1)
			_tipo(-1,1)
			_imprimir(0.2)
		&"ir_alquiler_de_aire":
			_marco(1)
			_imprimir(0.43)
			_negativo(2)
			_blanco(-2,0)
			_blanco(2,0)
			_imprimir(1.01)
		&"ir_baston_del_pregon":
			_columna(0,-2,0)
			_fila(0,-1,1)
			_imprimir(0.3)
		&"ir_voceo_de_esquina":
			for i in 3:
				_fila(i,-i,i)
				if i == 2:
					_blanco(0,i)
				_imprimir(0.41+i*0.28)
			_girar()
			_imprimir(1.31)
		&"ir_cola_de_errata":
			_tipo(0,0)
			_columna(1,-1,0)
			_tipo(0,-2)
			_imprimir(0.25)
		&"ir_reguero_de_comas":
			for i in range(-1,2):
				_tipo(2*i,1)
				_tipo(2*i,0)
				_tipo(2*i-1,-1)
			_imprimir(0.39)
			_negativo(1)
			_imprimir(0.83)
		&"ir_tentaculo_editorial":
			_columna(0,-2,0)
			_tipo(-1,0)
			_tipo(-1,1)
			_imprimir(0.24)
			_girar()
			_imprimir(0.51)
		&"ir_novela_por_entregas":
			for i in 4:
				_fila(1,-2,1)
				_tipo(-2,0)
				_imprimir(0.45+i*0.34)
				_girar()
		&"ir_filo_de_sobre":
			_fila(0,-1,1)
			_tipo(0,-1)
			_tipo(0,1)
			_imprimir(0.26)
		&"ir_negativa_multiple":
			_sesgo(1,2)
			_sesgo(-1,2)
			_blanco(0,0)
			_imprimir(0.37)
			_negativo(2)
			_imprimir(0.98)
		&"ir_vientre_de_verso":
			_relleno(1)
			for i in [-1,1]:
				_blanco(i,1)
				_blanco(i,-1)
			_imprimir(0.35)
			_negativo(1)
			_imprimir(0.65)
		&"ir_absorcion_de_tinta":
			_relleno(2)
			for i in range(-2,3):
				_blanco(i,0)
			_imprimir(0.56)
			_negativo(2)
			_girar()
			_imprimir(1.04)
		&"ir_hilo_dental":
			_fila(0,-2,2)
			_tipo(-2,1)
			_tipo(2,-1)
			_imprimir(0.29)
		&"ir_tunel_de_costura":
			for i in range(-2,3):
				_tipo(i,i%2)
				_tipo(i,-2+i%2)
			_imprimir(0.45)
			_invertir()
			_girar()
			_blanco(0,0)
			_imprimir(0.86)
		&"ir_pinza_de_plata":
			_columna(-1,-1,1)
			_columna(1,-1,1)
			_tipo(0,0)
			_imprimir(0.23)
		&"ir_retrato_velado":
			_marco(2)
			_tipo(0,0)
			_tipo(-1,1)
			_tipo(1,1)
			_imprimir(0.55)
			_negativo(2)
			_girar()
			_imprimir(1.14)
		&"ir_foco_de_lupa":
			_tipo(0,0)
			_imprimir(0.16)
			_marco(1)
			_imprimir(0.54)
		&"ir_lectura_ardiente":
			for i in range(-2,3):
				_columna(i,-1,1)
				_imprimir(0.86+i*0.21)
				matriz.clear()
		&"ir_pausa_traviesa":
			_tipo(0,0)
			_tipo(0,-1)
			_tipo(-1,-1)
			_imprimir(0.18)
			_invertir()
			_imprimir(0.66)
		&"ir_enumeracion_sin_fin":
			for i in range(-1,2):
				_fila(i*2,-1,2)
				_tipo(-2,i*2+1)
				_imprimir(0.74+i*0.34)
		&"ir_badajo_de_cierre":
			_sesgo(1,1)
			_tipo(1,0)
			_imprimir(0.21)
			_invertir()
			_imprimir(0.43)
		&"ir_hora_de_reparto":
			_tipo(0,0)
			for i in range(1,4):
				_marco(i)
				_blanco(0,-i)
				_imprimir(0.14+i*0.31)
				matriz.clear()

func _tipo(x: int, y: int) -> void:
	matriz[Vector2i(x,y)] = true

func _blanco(x: int, y: int) -> void:
	matriz.erase(Vector2i(x,y))
	reservas[Vector2i(x,y)] = true

func _fila(y: int, inicio: int, fin: int) -> void:
	for i in range(inicio,fin+1):
		_tipo(i,y)

func _columna(x: int, inicio: int, fin: int) -> void:
	for i in range(inicio,fin+1):
		_tipo(x,i)

func _sesgo(sentido: int, r: int) -> void:
	for i in range(-r,r+1):
		_tipo(i,i*sentido)

func _marco(r: int) -> void:
	for i in [-r,r]:
		_fila(i,-r,r)
		_columna(i,-r,r)

func _relleno(r: int) -> void:
	for i in range(-r,r+1):
		_fila(i,-r,r)

func _negativo(r: int) -> void:
	var anterior := matriz
	matriz = {}
	_relleno(r)
	for k in anterior:
		if matriz.erase(k):
			reservas[k] = true

func _girar() -> void:
	var nueva := {}
	for k: Vector2i in matriz:
		nueva[Vector2i(-k.y,k.x)] = true
	matriz = nueva

func _invertir() -> void:
	var nueva := {}
	for k: Vector2i in matriz:
		nueva[Vector2i(-k.x,k.y)] = true
	matriz = nueva

func _punto(k: Vector2i) -> Vector3:
	return centro+(lateral*k.x+frente*k.y)*1.32

func _imprimir(t: float) -> void:
	var aviso := minf(0.33,t)
	var reloj := actor.create_tween()
	reloj.tween_interval(t-aviso)
	var tinta := matriz.duplicate()
	reloj.tween_callback(_mostrar.bind(tinta,reservas.duplicate(),aviso))
	reservas.clear()
	reloj.tween_interval(aviso)
	reloj.tween_callback(_sellar.bind(tinta))

func _mostrar(tinta: Dictionary, blanco: Dictionary, t: float) -> void:
	if actor.is_dead():
		return
	for k: Vector2i in blanco:
		if not tinta.has(k):
			EnemyFx.burst(actor,_punto(k)+Vector3.UP*0.09,PAPEL,5,0.62)
	# Agrupar las letras contiguas para emitir una sola señal por renglón.
	for k: Vector2i in tinta:
		if tinta.has(k-Vector2i.RIGHT):
			continue
		var n := 1
		while tinta.has(k+Vector2i.RIGHT*n):
			n += 1
		Telegraph.spawn(actor,&"line",_punto(k)-lateral*0.66,lateral,n*1.32,1.32,TINTA,t,true)

func _sellar(tinta: Dictionary) -> void:
	if actor.is_dead():
		return
	for k: Vector2i in tinta:
		EnemyFx.burst(actor,_punto(k)+Vector3.UP*0.14,TINTA,5,1.9)
	for c: Combatant in EnemyAttacks.hostiles(actor.get_tree()):
		var v := c.world_position()-centro
		var casilla := Vector2i(roundi(v.dot(lateral)/1.32),roundi(v.dot(frente)/1.32))
		if absf(v.y)<2.5 and tinta.has(casilla) and int(golpes.get(c.uid,0))<2:
			golpes[c.uid] = int(golpes.get(c.uid,0))+1
			EnemyAttacks.strike(actor,ataque,c)
