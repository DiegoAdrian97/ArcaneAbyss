extends RefCounted
## Botín, recetas, modificadores, estratos, regiones y piezas.

## [id, región, min, max, prob, oro_min, oro_max, {item: peso}|{}, [[material, prob, min, max]]]
## Con entradas vacías cae cualquier objeto droppable del nivel.
const LOOT := [
	["valle","valle",1,100,0.12,2,5,{},[["hierba",0.15,1,2],["madera",0.12,1,3]]],
	["marjal","marjal",1,100,0.12,2,5,{},[["hierba",0.3,1,3],["esencia",0.05,1,1]]],
	["cordillera","cordillera",1,100,0.12,3,6,{},[["mineral",0.2,1,3],["fragmento_hielo",0.01,1,1]]],
	["ciudad","ciudad",1,100,0.12,3,7,{},[["mineral",0.1,1,2],["esencia",0.05,1,1]]],
	["abismo","abismo",1,100,0.14,3,7,{},[["esencia",0.1,1,2],["mineral",0.15,1,3]]],
	["arq_bestia","",1,100,0.12,1,5,{"piel_acechador":4,"colmillo_curvo":4,"cuero_botas_0":1,"cuero_manos_0":1,"anillo_cobre":1,"pocion_vida":2},[["hierba",0.1,1,1]]],
	["arq_guardian","",1,100,0.16,3,8,{"placa_guardian":3,"placas_torso_1":1,"placas_cabeza_1":1,"placas_cabeza_2":1,"placas_torso_3":1,"espada_hierro":1,"espada_acero":1,"escudo_hierro":1,"escudo_madera":1},[["mineral",0.35,1,3]]],
	["arq_hechicero","",1,100,0.15,3,7,{"tunica_cabeza_1":1,"tunica_torso_2":1,"tunica_cabeza_3":1,"varita_roble":1,"varita_cristal":1,"grimorio":1,"pocion_mana":2,"anillo_plata":1},[["esencia",0.1,1,1]]],
	["arq_invocador","",1,100,0.15,3,7,{"tunica_torso_1":1,"tunica_torso_3":1,"grimorio":1,"orbe":1,"amuleto_hueso":1,"baston_ceniza":1,"pocion_mana":2},[["esencia",0.12,1,2]]],
	["arq_espectro","",1,100,0.14,2,6,{"velo_espectral":4,"amuleto_plata":1,"anillo_hierro_frio":1,"arco_espectral":1,"tunica_torso_4":1},[["esencia",0.2,1,1]]],
	["arq_esbirro","",1,100,0.08,1,3,{"polvo_oseo":5,"espada_oxidada":1,"escudo_madera":1,"pocion_vida":1},[]],
	["arq_humano","",1,100,0.18,5,12,{"sello_quebrado":2,"espada_hierro":1,"espada_runica":1,"arco_caza":1,"arco_tejo":1,"cuero_torso_1":1,"cuero_torso_3":1,"placas_piernas_2":1,"pocion_vida":2,"pocion_vida_grande":1},[]],
	["elite","",1,100,1.0,4,9,{},[["esencia",0.5,1,2],["fragmento_runa",0.08,1,1]]],
	["jefe_custodio","",1,100,1.0,6,10,{},[["mineral",1.0,4,8],["fragmento_fuego",0.5,1,1]]],
	["jefe_madre_ecos","",1,100,1.0,8,12,{},[["hierba",1.0,6,10],["fragmento_oscuridad",0.6,1,2]]],
	["jefe_coloso","",1,100,1.0,8,12,{},[["mineral",1.0,8,14],["fragmento_gravedad",0.4,1,1],["fragmento_hielo",0.6,1,2]]],
	["jefe_inquisidor","",1,100,1.0,10,16,{},[["esencia",1.0,4,6],["fragmento_fuego",0.5,1,2]]],
	["jefe_archimaga","",1,100,1.0,10,16,{},[["esencia",1.0,4,6],["fragmento_arcano",0.8,1,2]]],
	["jefe_arcanista","",1,100,1.0,14,22,{},[["fragmento_runa",1.0,3,5],["fragmento_arcano",1.0,2,3]]],
	["estrato_1","",1,100,0.14,3,7,{},[["mineral",0.2,1,3],["esencia",0.08,1,1]]],
	["estrato_2","",1,100,0.14,3,8,{},[["hierba",0.3,1,3],["madera",0.2,2,4],["esencia",0.08,1,2]]],
	["estrato_3","",1,100,0.14,4,9,{},[["mineral",0.35,2,4],["fragmento_fuego",0.02,1,1]]],
	["estrato_4","",1,100,0.14,4,9,{},[["esencia",0.15,1,2],["fragmento_hielo",0.02,1,1],["fragmento_gravedad",0.02,1,1]]],
	["estrato_5","",1,100,0.15,5,11,{},[["esencia",0.25,1,3],["fragmento_arcano",0.03,1,1],["fragmento_runa",0.04,1,1]]],
	["cofre_comun","",1,100,1.0,8,20,{},[["madera",0.4,2,5],["mineral",0.4,1,3],["hierba",0.3,1,3]]],
	["cofre_raro","",1,100,1.0,25,50,{},[["esencia",1.0,1,3],["fragmento_runa",0.25,1,1]]],
	["cofre_oculto","",1,100,1.0,30,60,{"anillo_plata":1,"anillo_hierro_frio":1,"anillo_obsidiana":1,"amuleto_plata":1,"amuleto_prisma":1,"orbe":1,"grimorio":1},[["fragmento_runa",0.5,1,2]]],
	["cofre_jefe","",1,100,1.0,60,100,{},[["esencia",1.0,3,6],["fragmento_runa",1.0,1,2]]],
]

## [id, nombre, oficio, nivel, {costo}, insumo, producto, cantidad, rareza, runa, xp, desbloqueo]
const STATIONS := {"herreria": "yunque", "encantamiento": "mesa_encantamiento", "alquimia": "mesa_alquimia", "construccion": "banco_carpintero"}
const RECIPES := [
	["baston_aprendiz","Bastón de aprendiz","herreria",1,{"madera":5,"mineral":3,"esencia":2},"","baston_aprendiz",1,"comun","",30,""],
	["mejora_glacial","Mejora glacial","encantamiento",2,{"esencia":4,"fragmento_hielo":1},"baston_aprendiz","baston_glacial",1,"magico","",60,""],
	["runa_absorcion","Grabar la runa de absorción","encantamiento",2,{"fragmento_runa":5},"","",1,"comun","absorcion",80,""],
	["espada_hierro","Espada de hierro","herreria",1,{"madera":2,"mineral":6},"","espada_hierro",1,"comun","",25,""],
	["espada_runica","Espada rúnica","herreria",4,{"mineral":14,"esencia":8,"fragmento_runa":2},"espada_hierro","espada_runica",1,"raro","",90,""],
	["espada_acero","Espada de acero templado","herreria",3,{"madera":4,"mineral":20,"esencia":3},"espada_hierro","espada_acero",1,"magico","",70,""],
	["escudo_madera","Escudo de madera","herreria",1,{"madera":6,"mineral":1},"","escudo_madera",1,"comun","",20,""],
	["escudo_hierro","Escudo de hierro","herreria",2,{"madera":2,"mineral":10},"escudo_madera","escudo_hierro",1,"comun","",35,"receta_bram"],
	["escudo_runico","Escudo rúnico","herreria",5,{"mineral":12,"esencia":10},"escudo_hierro","escudo_runico",1,"raro","",90,""],
	["arco_caza","Arco de caza","herreria",1,{"madera":8,"mineral":2},"","arco_caza",1,"comun","",25,""],
	["arco_tejo","Arco de tejo","herreria",3,{"madera":20,"esencia":3},"arco_caza","arco_tejo",1,"magico","",60,""],
	["peto_recluta","Peto de recluta","herreria",2,{"mineral":12,"madera":2},"","placas_torso_0",1,"comun","",40,""],
	["peto_guardia","Peto de la guardia","herreria",4,{"mineral":24,"esencia":4},"placas_torso_0","placas_torso_1",1,"magico","",80,""],
	["peto_bastion","Peto de bastión","herreria",7,{"mineral":50,"esencia":14,"fragmento_runa":3},"placas_torso_2","placas_torso_3",1,"raro","",160,""],
	["yelmo_recluta","Yelmo de recluta","herreria",2,{"mineral":8},"","placas_cabeza_0",1,"comun","",30,""],
	["jubon_rastreador","Jubón de rastreador","herreria",1,{"mineral":2,"madera":2,"hierba":4},"","cuero_torso_0",1,"comun","",25,""],
	["jubon_cazador","Jubón de cazador","herreria",3,{"hierba":10,"mineral":6,"esencia":3},"cuero_torso_0","cuero_torso_1",1,"magico","",60,""],
	["botas_rastreador","Botas de rastreador","herreria",1,{"hierba":3,"mineral":1},"","cuero_botas_0",1,"comun","",15,""],
	["tunica_novicio","Túnica de novicio","encantamiento",1,{"hierba":4,"esencia":2},"","tunica_torso_0",1,"comun","",25,""],
	["tunica_estudioso","Túnica de estudioso","encantamiento",3,{"hierba":8,"esencia":8},"tunica_torso_0","tunica_torso_1",1,"magico","",60,""],
	["tunica_arconte","Túnica de arconte","encantamiento",7,{"esencia":30,"fragmento_runa":4},"tunica_torso_2","tunica_torso_3",1,"raro","",160,""],
	["anillo_plata","Anillo de plata","encantamiento",2,{"mineral":6,"esencia":3},"anillo_cobre","anillo_plata",1,"magico","",40,""],
	["anillo_hierro_frio","Anillo de hierro frío","encantamiento",4,{"mineral":8,"esencia":6,"fragmento_hielo":1},"anillo_plata","anillo_hierro_frio",1,"raro","",80,""],
	["amuleto_prisma","Amuleto prismático","encantamiento",8,{"esencia":25,"fragmento_arcano":2,"fragmento_runa":4},"amuleto_plata","amuleto_prisma",1,"raro","",180,""],
	["grimorio","Grimorio de viaje","encantamiento",2,{"madera":4,"esencia":5},"","grimorio",1,"comun","",40,""],
	["varita_cristal","Varita de cristal","encantamiento",4,{"esencia":10,"mineral":4},"varita_roble","varita_cristal",1,"magico","",70,""],
	["varita_tormenta","Varita de tormenta","encantamiento",6,{"esencia":16,"fragmento_electricidad":2},"varita_cristal","varita_tormenta",1,"raro","",130,""],
	["baston_ceniza","Bastón de ceniza","encantamiento",6,{"madera":20,"esencia":18,"fragmento_fuego":2},"baston_glacial","baston_ceniza",1,"raro","",140,""],
	["pocion_vida","Poción de vida","alquimia",1,{"hierba":2},"","pocion_vida",1,"comun","",10,""],
	["pocion_mana","Poción de maná","alquimia",1,{"hierba":2,"mineral":1},"","pocion_mana",1,"comun","",10,""],
	["pocion_resistencia","Tónico de resistencia","alquimia",1,{"hierba":2},"","pocion_resistencia",1,"comun","",10,""],
	["antidoto","Antídoto","alquimia",2,{"hierba":3},"","antidoto",1,"comun","",15,""],
	["pocion_vida_grande","Poción de vida mayor","alquimia",3,{"hierba":6,"esencia":1},"","pocion_vida_grande",1,"comun","",30,""],
	["pocion_mana_grande","Poción de maná mayor","alquimia",3,{"hierba":6,"esencia":1},"","pocion_mana_grande",1,"comun","",30,""],
	["pocion_vida_suprema","Poción de vida suprema","alquimia",7,{"hierba":12,"esencia":4},"","pocion_vida_suprema",1,"comun","",70,""],
	["pocion_resist_fuego","Poción ignífuga","alquimia",2,{"hierba":4,"mineral":2},"","pocion_resist_fuego",1,"comun","",25,""],
	["pocion_resist_hielo","Poción templada","alquimia",2,{"hierba":5},"","pocion_resist_hielo",1,"comun","",25,""],
	["pocion_resist_electricidad","Poción aislante","alquimia",4,{"hierba":5,"mineral":2},"","pocion_resist_electricidad",1,"comun","",35,""],
	["pocion_resist_oscuridad","Poción de vela","alquimia",4,{"hierba":5,"esencia":1},"","pocion_resist_oscuridad",1,"comun","",35,""],
	["elixir_regeneracion","Elixir de regeneración","alquimia",5,{"hierba":10,"esencia":3},"","elixir_regeneracion",1,"comun","",60,"receta_alambique"],
	["elixir_furia","Elixir de furia","alquimia",6,{"hierba":8,"esencia":5},"","elixir_furia",1,"comun","",70,""],
	["elixir_titan","Elixir del coloso","alquimia",8,{"hierba":12,"esencia":8,"fragmento_runa":1},"","elixir_titan",1,"comun","",100,""],
	["tablas","Tablas cepilladas","construccion",1,{"madera":6},"","tablas",2,"comun","",15,""],
	["clavos","Clavos de hierro","construccion",2,{"mineral":4},"","clavos",2,"comun","",20,""],
	["sillar","Sillar labrado","construccion",4,{"mineral":10},"","sillar",2,"comun","",35,""],
	["vidriera","Vidriera de esencia","construccion",7,{"mineral":8,"esencia":4},"","vidriera",1,"comun","",90,""],
]
## Productos de construcción: [id, nombre, valor, descripción]
const GOODS := [
	["tablas","Tablas cepilladas",10,"La Liga siempre compra madera derecha."],
	["clavos","Clavos de hierro",10,"Nunca alcanzan."],
	["sillar","Sillar labrado",25,"Piedra con las cuatro caras de acuerdo."],
	["vidriera","Vidriera de esencia",90,"Brilla de noche, sin permiso."],
]

## [id, nombre, texto visible, {stats enemigas}, recompensa, élites, cantidad, gravedad, tiempo, elemento, [flags]]
const MODIFIERS := [
	["resistentes_fuego","Piel de ceniza","Los enemigos resisten 50 % del fuego. Recompensas +25 %.",{"resist_fuego":50.0},1.25,0,1.0,1.0,0.0,"",[]],
	["niebla_arcana","Niebla arcana","La niebla arcana acorta tu visión. Recompensas +20 %.",{},1.2,0,1.0,1.0,0.0,"arcano",["niebla_arcana"]],
	["elites_adicionales","Jerarquía","Tres élites adicionales. Recompensas +35 %.",{},1.35,3,1.0,1.0,0.0,"",[]],
	["recompensas_hielo","Veta de escarcha","Los enemigos resisten 30 % del hielo. Caen más fragmentos de hielo y +15 % de recompensas.",{"resist_hielo":30.0},1.15,0,1.0,1.0,0.0,"hielo",[]],
	["suelo_inestable","Suelo inestable","Partes del piso se derrumban tras avisar. Recompensas +25 %.",{},1.25,0,1.0,1.0,0.0,"",["suelo_inestable"]],
	["enjambre","Enjambre","Un 50 % más de enemigos. Recompensas +30 %.",{},1.3,0,1.5,1.0,0.0,"",[]],
	["gravedad_baja","Gravedad leve","La gravedad es mucho menor, para vos y para ellos. Recompensas +15 %.",{},1.15,0,1.0,0.45,0.0,"gravedad",[]],
	["contrarreloj","Contrarreloj","Tenés 12 minutos para llegar al jefe. Recompensas +50 %.",{},1.5,0,1.0,1.0,720.0,"",["contrarreloj"]],
]

## [id, nombre, texto, índice, bioma, nivel, {enemigo: peso}, jefe, [alternativos], [recursos], música, salas, ramas, niebla, acento]
const STRATA := [
	["estrato_1","Galerías de Hueso","Alguien ordenó los huesos. Con esmero.",1,"galerias_hueso",35,{"esbirro_oseo":4,"guardian":2,"espectro":2,"hechicero":1},"custodio",["madre_ecos"],["mineral","esencia"],"abismo",6,3,"3b352c","d9c58a"],
	["estrato_2","Bosque Hondo","Un bosque que nunca vio el sol y no lo extraña.",2,"bosque_hondo",40,{"acechador":4,"invocador":2,"espectro_pantano":2,"hechicero_pantano":1},"madre_ecos",["coloso_prismatico"],["hierba","madera","esencia"],"abismo",7,3,"1c2f28","3fe0c0"],
	["estrato_3","Forja Dormida","La civilización se fue. Los hornos, no.",3,"forja_dormida",45,{"guardian":4,"esbirro_oseo":3,"hechicero":2,"invocador":1},"coloso_prismatico",["custodio"],["mineral","fragmento_fuego"],"abismo",7,3,"2b1a12","ff7a1a"],
	["estrato_4","Ciudad Invertida","Las agujas cuelgan. Nadie preguntó de dónde.",4,"ciudad_invertida",50,{"espectro_hielo":3,"guardian_hielo":2,"adepto_circulo":3,"acechador_hielo":2},"gran_inquisidor",["madre_ecos","coloso_prismatico"],["esencia","fragmento_hielo","fragmento_gravedad"],"abismo",8,4,"1a2440","4fe3ff"],
	["estrato_5","El Vacío","Acá el hechizo se sigue pronunciando.",5,"vacio",55,{"espectro_vacio":3,"guardian_vacio":2,"hechicero_vacio":3,"acechador_vacio":2},"primer_arcanista",["gran_inquisidor","coloso_prismatico"],["esencia","fragmento_arcano","fragmento_runa"],"abismo",8,4,"0c0816","ff2fb3"],
]

## [id, nombre, texto, min, max, música, [día], [noche], {enemigo: peso}, {clima: peso}]
const REGIONS := [
	["valle","Valle de Ceniza","Bosque húmedo donde la ceniza cae sin apuro.",1,10,"valle",["bosque_dia","aldea"],["bosque_noche"],{"acechador":5,"esbirro_oseo":3,"guardian":1,"hechicero":1},{"despejado":4,"lluvia":2,"niebla":2,"ceniza":3,"tormenta":1}],
	["marjal","Marjal de los Ecos","Agua quieta, niebla verde y voces que no son tuyas.",12,22,"marjal",["pantano"],["pantano"],{"acechador_pantano":4,"espectro_pantano":3,"invocador_pantano":2,"hechicero_pantano":1},{"niebla":5,"lluvia":3,"despejado":1}],
	["cordillera","Cordillera de Cristal","Nieve, cristal y un cielo que se mueve.",20,32,"cordillera",["montana"],["montana"],{"acechador_hielo":3,"guardian_hielo":3,"espectro_hielo":2,"hechicero_hielo":2},{"despejado":3,"nieve":4,"ventisca":2}],
	["ciudad","Ciudad de las Agujas","Comercio, rezos y engranajes sobre el pozo.",10,35,"ciudad",["ciudad"],["ciudad"],{"guardia_orden":3,"adepto_circulo":3,"acechador":1},{"despejado":3,"lluvia":4,"niebla":2}],
	["abismo","El Abismo","No es un lugar. Es un hechizo todavía lanzándose.",35,100,"abismo",["abismo"],["abismo"],{"espectro_vacio":2,"guardian_vacio":2,"hechicero_vacio":2},{"despejado":1}],
]

## [id, nombre, categoría, [x,y,z], {costo}, apoyo, nivel, modelo]
const PIECES := [
	["piso_madera","Piso de madera","estructura",[2,1,2],{"madera":4},false,1,""],
	["piso_piedra","Piso de piedra","estructura",[2,1,2],{"mineral":4},false,2,""],
	["pared_madera","Pared de madera","estructura",[2,3,1],{"madera":6},true,1,""],
	["pared_piedra","Pared de piedra","estructura",[2,3,1],{"mineral":8},true,3,""],
	["pared_ventana","Pared con ventana","estructura",[2,3,1],{"madera":7,"mineral":1},true,2,""],
	["pared_puerta","Vano con puerta","estructura",[2,3,1],{"madera":8,"mineral":2},true,2,""],
	["techo_paja","Techo de paja","estructura",[2,1,2],{"madera":3,"hierba":4},true,1,""],
	["techo_teja","Techo de tejas","estructura",[2,1,2],{"madera":3,"mineral":5},true,4,""],
	["escalera_madera","Escalera","estructura",[1,3,3],{"madera":10},true,3,""],
	["columna","Columna","estructura",[1,3,1],{"mineral":5},true,3,""],
	["cerca","Cerca","estructura",[2,1,1],{"madera":3},true,1,"cerca"],
	["cerca_puerta","Tranquera","estructura",[2,1,1],{"madera":4,"mineral":1},true,1,"cerca_puerta"],
	["mesa","Mesa","mueble",[2,1,1],{"madera":5},true,1,"mesa"],
	["silla","Silla","mueble",[1,1,1],{"madera":2},true,1,"silla"],
	["cama","Cama","mueble",[1,1,2],{"madera":8,"hierba":6},true,2,"cama"],
	["estanteria","Estantería","mueble",[2,2,1],{"madera":8},true,2,"estanteria"],
	["baul","Baúl","mueble",[1,1,1],{"madera":6,"mineral":3},true,1,"baul"],
	["banco_hechizos","Banco de hechizos","mueble",[2,1,1],{"madera":10,"mineral":4,"esencia":5},true,3,"banco_hechizos"],
	["mesa_alquimia","Mesa de alquimia","mueble",[2,1,1],{"madera":10,"mineral":4,"esencia":2},true,2,"mesa_alquimia"],
	["mesa_encantamiento","Mesa de encantamiento","mueble",[2,1,1],{"madera":8,"mineral":8,"esencia":6},true,4,"mesa_encantamiento"],
	["yunque","Yunque","mueble",[1,1,1],{"mineral":14},true,2,"yunque"],
	["forja","Forja","mueble",[2,2,2],{"mineral":20,"madera":6},true,3,"forja"],
	["farol","Farol","decoracion",[1,3,1],{"madera":2,"mineral":3},true,1,"farol"],
	["fogata","Fogata","decoracion",[1,1,1],{"madera":6},true,1,"fogata"],
	["barril","Barril","decoracion",[1,1,1],{"madera":4,"mineral":1},true,1,"barril"],
	["caja","Cajón","decoracion",[1,1,1],{"madera":3},true,1,"caja"],
	["heno","Fardo de heno","decoracion",[1,1,1],{"hierba":5},true,1,"heno"],
	["lena","Leñera","decoracion",[2,1,1],{"madera":8},true,1,"lena"],
	["herramientas","Panel de herramientas","decoracion",[2,1,1],{"madera":3,"mineral":4},true,2,"herramientas"],
	["pozo","Pozo","decoracion",[2,2,2],{"mineral":20,"madera":6},true,4,"pozo"],
	["estandarte","Estandarte","decoracion",[1,3,1],{"madera":2,"hierba":4,"esencia":1},true,3,""],
]
