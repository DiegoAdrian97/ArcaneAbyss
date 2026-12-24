extends RefCounted
## [id, nombre, base, [flags], {stats}, lore, nivel_min, [fuentes]]
const LEGENDARIES := [
	["anillo_invierno","Anillo del Invierno","anillo_cobre",["onda_invierno"],{"dano_hielo_pct":10.0},"Los congelados que mueren liberan una onda helada. «Ella dijo que volvía en primavera.»",1,[]],
	["baston_vacio","Bastón del Vacío","baston_vacio",["leg_proyectiles_atraen"],{"dano_gravedad_pct":10.0},"Tus proyectiles atraen enemigos antes del impacto. «Todo lo que se va, se va hacia acá.»",15,[]],
	["guantes_tormenta","Guantes de la Tormenta","tunica_manos_2",["leg_rayo_extra"],{"dano_electricidad_pct":10.0},"Cada tercer rayo encadena un objetivo más. «El tercero nunca avisa.»",8,[]],
	["diadema_fractal","Diadema partida","tunica_cabeza_3",["leg_proyectil_divide"],{},"Al impactar, tus proyectiles se parten en esquirlas. «Pensaba en tres cosas a la vez. Ninguna buena.»",20,[]],
	["arco_largo_luto","Luto largo","arco_tejo",["leg_perforante"],{"vel_proyectil_pct":20.0},"Tus proyectiles atraviesan dos enemigos más. «Una sola flecha alcanzó para toda la fila.»",12,[]],
	["sortija_usurero","Sortija del usurero","anillo_plata",["leg_proyectil_gratis"],{},"Cada cuarto proyectil no cuesta maná. «Nunca pagó la cuarta ronda.»",10,[]],
	["pacto_brasa","Pacto de la brasa","amuleto_ambar",["leg_fuego_libre"],{"dano_fuego_pct":8.0},"Con poca vida, el fuego es gratis. «Cuando ya no queda casi nada, arde barato.»",14,[]],
	["prisma_erudito","Prisma del erudito","orbe",["leg_rotacion"],{},"Cada elemento distinto seguido suma daño; repetir reinicia. «Se aburría de repetirse.»",22,[]],
	["dos_estaciones","Alianza de dos estaciones","anillo_obsidiana",["leg_fuego_hielo"],{},"Alternar fuego y hielo pega mucho más. «Se casaron igual.»",25,[]],
	["grillete_penitente","Grillete del penitente","placas_manos_2",["leg_cadena_malditos"],{"dano_oscuridad_pct":8.0},"Las cadenas no pierden daño al saltar a malditos. «La culpa también se contagia sin descuento.»",18,[]],
	["yunque_cielo","Yunque caído","placas_torso_3",["leg_explosion_mayor"],{},"Tus explosiones son mucho más grandes. «El herrero miró para arriba demasiado tarde.»",24,[]],
	["campana_doble","Badajo de Santa Ilda","varita_cristal",["leg_nova_gemela"],{},"Tus novas estallan dos veces. «La campana sonaba dos veces por cada muerto.»",16,[]],
	["egida_vigia","Égida del vigía","escudo_runico",["leg_escudo_nova"],{},"Alzar un escudo suelta una nova a tu alrededor. «Gritaba antes de cubrirse.»",18,[]],
	["sandalias_jardinero","Sandalias del jardinero","tunica_botas_2",["leg_zona_errante"],{"duracion_pct":15.0},"Tus zonas persiguen despacio a los enemigos. «Regaba lo que se movía.»",20,[]],
	["hoja_cenicienta","La Última Hoguera","espada_ceniza",["leg_nova_muerte"],{"dano_fuego_pct":8.0},"Al matar, estalla una nova del elemento del golpe. «Alguien tenía que apagarla. Nadie fue.»",10,["custodio"]],
	["ojo_pozo","Ojo del Pozo","amuleto_prisma",["leg_singularidad"],{},"Al matar, abrís una singularidad que junta enemigos. «Desde el fondo, algo te mira de vuelta.»",30,[]],
	["osario_andante","Libro del osario","grimorio",["leg_legion_inestable"],{"poder_invocacion_pct":15.0},"Un ánima más, y todas estallan al morir. «Los nombres están tachados de a uno.»",15,[]],
	["calavera_confesora","Yelmo del confesor","placas_cabeza_2",["leg_anima_critico"],{"critico_prob":4.0},"Tus críticos con hechizos pueden levantar un ánima. «Escuchaba. Después se los quedaba.»",22,[]],
	["lagrima_arcanista","Lágrima del Arcanista","amuleto_plata",["leg_mana_critico"],{"critico_prob":4.0},"Tus críticos devuelven maná. «La única que lloró por el hechizo.»",26,[]],
	["manto_senuelo","Jubón del desertor","cuero_torso_2",["leg_senuelo"],{},"Al esquivar dejás un señuelo que aguanta golpes. «Sigue ahí, esperando el relevo.»",18,[]],
	["botas_ausente","Botas del ausente","cuero_botas_2",["leg_parpadeo"],{"vel_mov":6.0},"La esquiva te lleva mucho más lejos. «Nunca estaba cuando lo buscaban.»",20,[]],
	["huellas_escarcha","Escarpes del viudo","placas_botas_2",["leg_estela_escarcha"],{},"Al moverte dejás escarcha que enfría. «Caminó todo el invierno sin volver a casa.»",16,[]],
	["peto_ermitano","Peto del ermitaño","placas_torso_4",["leg_espinas_quieto"],{"resist_fuego":10.0},"Quieto, te rodea un aura de espinas. «Pidió que lo dejaran en paz.»",28,[]],
	["juramento_anterior","Juramento anterior","amuleto_hueso",["leg_salvar_muerte"],{},"Un golpe letal te salva, te cura y repele. «Prometió no morirse primero.»",25,[]],
	["rodela_custodio","Guardia del Custodio","escudo_custodio",["leg_reflejo_escudo","leg_parada_llama"],{},"Devolvés proyectiles con el escudo, y la parada perfecta suelta una llamarada. «Sigue custodiando nada.»",8,["custodio"]],
	["arco_retorno","Arco del regreso","arco_espectral",["leg_flechas_vuelven"],{},"Tus flechas vuelven como espectro y pegan otra vez. «Todo lo que disparó volvió, menos él.»",30,[]],
	["tizon_caballero","Tizón del último caballero","espada_runica",["leg_tajo_ignio"],{"dano_fuego_pct":8.0},"Cada tercer golpe lanza una ola de fuego. «Juraba tres veces antes de pegar.»",12,[]],
	["pira_contagiosa","Varita del inquisidor","varita_roble",["pira_contagiosa"],{"dano_fuego_pct":10.0},"Los quemados estallan al morir. «Una hoguera nunca le alcanzaba.»",12,[]],
	["sobrecarga_estatica","Aguja de pararrayos","varita_tormenta",["sobrecarga_estatica"],{"critico_prob":5.0},"Los críticos sobre electrizados saltan a otro. «Siempre elegía la torre más alta.»",22,[]],
	["cosecha_sombria","Anillo del sepulturero","anillo_hierro_frio",["cosecha_sombria"],{"dano_oscuridad_pct":8.0},"Matar malditos te cura. «Cobraba por pala y por suspiro.»",14,[]],
	["mano_verdugo","Manos del verdugo","cuero_manos_2",["verdugo"],{},"Mucho más daño contra objetivos casi muertos. «No le gustaba dejar cosas a medias.»",12,[]],
	["replica_hierro","Réplica de hierro","escudo_hierro",["parada_explosiva"],{},"La parada perfecta suelta una onda arcana. «Contestaba cada golpe, y cada insulto.»",10,[]],
	["filo_escriba","Pluma afilada","espada_hierro",["golpe_runico"],{"dano_arcano_pct":8.0},"Tus golpes cuerpo a cuerpo marcan. «Firmaba sobre cada uno.»",6,[]],
	["sudario_avaro","Sudario del avaro","tunica_torso_2",["sifon_escudo","furia_baja_vida"],{},"El escudo te paga en maná, y herido pegás más fuerte. «Ni muerto quiso soltar nada.»",20,[]],
]

## Míticos: [id, nombre, base, flag, restricción, {stats}, texto, nivel_min]
const MYTHICS := [
	["corona_inconclusa","Corona inconclusa","tunica_cabeza_4","leg_mit_sobrecarga","sin_amuleto",{},"Tus hechizos pegan mucho más, pero cada uno te cuesta vida. «La sílaba que faltaba era él.» Sin amuleto.",45],
	["orbe_eco","El Eco Eterno","orbe","leg_mit_eco","",{},"Cada hechizo se repite solo, pero recarga más lento. «Lo dijo una vez. Todavía se oye.»",45],
	["corazon_abismo","Corazón del Abismo","anillo_cobre","leg_mit_hambre,furia_baja_vida","un_solo_anillo",{},"Matar abre una singularidad y devuelve maná; todo hechizo cuesta más. «Late cuando tiene hambre.» Un solo anillo.",40],
	["invierno_perpetuo","Invierno Perpetuo","baston_glacial","leg_mit_invierno","sin_arma_secundaria",{"poder_magico":10.0},"Todo hechizo enfría; el fuego pierde la mitad. «No hubo otra primavera.» Sin arma secundaria.",40],
	["coro_sepulcral","Coro sepulcral","grimorio","leg_mit_legion","sin_amuleto",{},"Tres ánimas más y más fuertes; tus hechizos directos pegan menos. «Cantan sin vos.» Sin amuleto.",40],
]

## [id, nombre, texto, piezas, bonos {n: {stat: v}}, flags {n: flag}]
const COLLECTIONS := [
	["reliquias_invierno","Reliquias del invierno largo","Lo que quedó de una casa que no volvió a calentarse.",["anillo_invierno","huellas_escarcha","campana_doble"],{2:{"dano_hielo_pct":20.0},3:{"dano_congelados_pct":30.0}},{3:"onda_invierno"}],
	["reliquias_tormenta","Ajuar del cazatormentas","Tres cosas que un hombre usó la noche que quiso hablar con el cielo.",["guantes_tormenta","sobrecarga_estatica","lagrima_arcanista"],{2:{"dano_electricidad_pct":20.0},3:{"critico_dano":30.0}},{3:"leg_mana_critico"}],
	["reliquias_osario","Herencia del sepulturero","Se hereda el oficio, no las ganas.",["osario_andante","calavera_confesora","cosecha_sombria"],{2:{"poder_invocacion_pct":25.0},3:{"dano_malditos_pct":30.0}},{3:"leg_cadena_malditos"}],
	["reliquias_caballero","Panoplia del último caballero","Juró defender algo que ya no está en ningún mapa.",["tizon_caballero","rodela_custodio","peto_ermitano"],{2:{"armadura":30.0,"vida_max":60.0},3:{"dano_arma_pct":30.0}},{3:"golpe_runico"}],
	["reliquias_cazador","Aparejo del desertor","Para irse rápido y no dejar rastro.",["arco_retorno","manto_senuelo","botas_ausente"],{2:{"vel_mov":8.0,"critico_prob":6.0},3:{"dano_arma_pct":25.0}},{3:"leg_perforante"}],
	["reliquias_pozo","Restos del pozo","Algo tiraron. Algo devolvió.",["baston_vacio","ojo_pozo","yunque_cielo"],{2:{"dano_gravedad_pct":20.0},3:{"radio_area_pct":25.0}},{3:"leg_explosion_mayor"}],
	["reliquias_escriba","Escritorio del escriba","Tinta, pluma y un préstamo sin devolver.",["filo_escriba","prisma_erudito","sortija_usurero"],{2:{"mana_max":50.0},3:{"dano_arcano_pct":30.0}},{3:"leg_proyectil_divide"}],
]
