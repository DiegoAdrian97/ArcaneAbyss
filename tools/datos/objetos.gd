extends RefCounted
## Objetos base. base_stats SOLO planas (ItemInstance las escala con el nivel del objeto).

## Multiplicador de estadísticas y nivel requerido por escalón.
const TIERS := [[1, 1.0], [12, 1.1], [25, 1.2], [45, 1.3], [65, 1.4]]

## [id, nombre, categoría, ranura, 2 manos, escalón, {stats}, [weapon_speed, reach, poise, element], descripción, droppable]
const WEAPONS := [
	["espada_oxidada","Espada oxidada","espada","arma_principal",false,0,{"dano_arma":11.0},[1.0,2.2,18,"fisico"],"Todavía corta, si insistís.",true],
	["espada_hierro","Espada de hierro","espada","arma_principal",false,0,{"dano_arma":14.0},[1.0,2.3,22,"fisico"],"Forja honesta de Rescoldo.",true],
	["espada_acero","Espada de acero templado","espada","arma_principal",false,1,{"dano_arma":18.0},[1.0,2.4,24,"fisico"],"Templada en la Forja. Alguien volvió para contarlo.",true],
	["espada_runica","Espada rúnica","espada","arma_principal",false,3,{"dano_arma":17.0,"poder_magico":6.0},[1.05,2.4,22,"arcano"],"Las runas del filo zumban cerca de una fractura.",true],
	["espada_ceniza","Hoja cenicienta","espada","arma_principal",false,2,{"dano_arma":15.0},[1.0,2.4,26,"fuego"],"Sigue tibia.",false],
	["espada_abismo","Filo del Abismo","espada","arma_principal",false,4,{"dano_arma":14.0,"poder_magico":5.0},[1.1,2.6,28,"oscuridad"],"No refleja nada.",false],
	["baston_aprendiz","Bastón de aprendiz","baston","arma_principal",true,0,{"dano_arma":8.0,"poder_magico":8.0},[0.8,30.0,12,"arcano"],"Madera, hierro y bastante fe.",true],
	["baston_glacial","Bastón glacial","baston","arma_principal",true,1,{"dano_arma":9.0,"poder_magico":10.0},[0.8,30.0,12,"hielo"],"La escarcha nunca se le va del todo.",true],
	["baston_ceniza","Bastón de ceniza","baston","arma_principal",true,3,{"dano_arma":10.0,"poder_magico":10.0},[0.8,30.0,14,"fuego"],"Tallado de un árbol que ardió dos veces.",true],
	["baston_vacio","Vara del vacío","baston","arma_principal",true,4,{"dano_arma":10.0,"poder_magico":11.0},[0.8,32.0,14,"gravedad"],"Pesa hacia adentro.",false],
	["varita_roble","Varita de roble","varita","arma_principal",false,0,{"dano_arma":5.0,"poder_magico":5.0},[1.5,24.0,6,"arcano"],"Rápida y sin pretensiones.",true],
	["varita_cristal","Varita de cristal","varita","arma_principal",false,2,{"dano_arma":6.0,"poder_magico":6.0},[1.55,24.0,6,"hielo"],"Cristal de la Cordillera, afinado a mano.",true],
	["varita_tormenta","Varita de tormenta","varita","arma_principal",false,3,{"dano_arma":6.0,"poder_magico":6.5},[1.6,24.0,6,"electricidad"],"Da calambre al guardarla.",true],
	["arco_caza","Arco de caza","arco","arma_principal",true,0,{"dano_arma":18.0},[0.9,40.0,16,"fisico"],"De un cazador que ya no lo necesita.",true],
	["arco_tejo","Arco de tejo","arco","arma_principal",true,2,{"dano_arma":19.0},[0.9,45.0,20,"fisico"],"Tejo curado tres inviernos.",true],
	["arco_espectral","Arco espectral","arco","arma_principal",true,4,{"dano_arma":14.0,"poder_magico":5.0},[0.95,50.0,22,"oscuridad"],"La cuerda no se ve.",true],
	["escudo_madera","Escudo de madera","escudo","arma_secundaria",false,0,{"armadura":2.0,"bloqueo_pct":45.0},[1.0,0.0,30,"fisico"],"Tablas y un aro de hierro.",true],
	["escudo_hierro","Escudo de hierro","escudo","arma_secundaria",false,1,{"armadura":3.0,"bloqueo_pct":55.0},[0.95,0.0,40,"fisico"],"Pesa, que es justamente la idea.",true],
	["escudo_runico","Escudo rúnico","escudo","arma_secundaria",false,3,{"armadura":2.5,"mana_max":6.0,"bloqueo_pct":65.0},[1.0,0.0,35,"arcano"],"Las runas absorben parte del ruido.",true],
	["escudo_custodio","Rodela del Custodio","escudo","arma_secundaria",false,2,{"armadura":3.5,"bloqueo_pct":75.0},[0.95,0.0,50,"fuego"],"Huele a brasero apagado.",false],
	["grimorio","Grimorio de viaje","grimorio","arma_secundaria",false,0,{"poder_magico":4.0,"mana_max":8.0},[1.0,0.0,0,"arcano"],"Márgenes llenos de anotaciones ajenas.",true],
	["orbe","Orbe turbio","grimorio","arma_secundaria",false,2,{"poder_magico":6.0},[1.0,0.0,0,"gravedad"],"Algo se mueve adentro, despacio.",true],
]

## familia -> nombres por escalón, ranura -> [prefijo, escalones]
const FAMILIES := {
	"cuero": {"adj": ["de rastreador","de cazador","de sombra","de acechador","del alba rota"], "stats": {"armadura": 0.55, "resistencia_max": 3.0},
		"desc": "Cuero liviano: deja moverse.", "nouns": {"cabeza":"Capucha","torso":"Jubón","manos":"Guantes","piernas":"Calzas","botas":"Botas"}},
	"placas": {"adj": ["de recluta","de la guardia","del Sello","de bastión","del último rey"], "stats": {"armadura": 0.9},
		"desc": "Hierro que aguanta lo que vos no.", "nouns": {"cabeza":"Yelmo","torso":"Peto","manos":"Guanteletes","piernas":"Grebas","botas":"Escarpes"}},
	"tunica": {"adj": ["de novicio","de estudioso","del Círculo","de arconte","del hechizo inconcluso"], "stats": {"armadura": 0.4, "mana_max": 3.0, "poder_magico": 0.8},
		"desc": "Paño rúnico: guarda más magia que golpes.", "nouns": {"cabeza":"Cofia","torso":"Túnica","manos":"Mitones","piernas":"Calzones","botas":"Sandalias"}},
}
## ranura -> [factor, escalones que existen]
const SLOTS := {"cabeza": [1.0, [0,1,2,3,4]], "torso": [2.0, [0,1,2,3,4]], "manos": [0.8, [0,2,4]], "piernas": [1.4, [0,2,4]], "botas": [0.8, [0,2,4]]}

## [id, nombre, ranura, escalón, {stats}, descripción, droppable]
const JEWELS := [
	["anillo_cobre","Anillo de cobre","anillo",0,{"mana_max":5.0},"Deja el dedo verde.",true],
	["anillo_plata","Anillo de plata","anillo",1,{"mana_max":6.0,"poder_magico":1.0},"Alguien lo empeñó y no volvió.",true],
	["anillo_hierro_frio","Anillo de hierro frío","anillo",2,{"vida_max":7.0},"Frío incluso al sol.",true],
	["anillo_obsidiana","Anillo de obsidiana","anillo",3,{"poder_magico":3.0},"Cortado de la Forja Dormida.",true],
	["amuleto_hueso","Amuleto de hueso","amuleto",0,{"vida_max":4.0},"Una vértebra con un hilo.",true],
	["amuleto_ambar","Amuleto de ámbar","amuleto",1,{"resistencia_max":8.0,"vida_max":5.0},"Con un bicho adentro, muy quieto.",true],
	["amuleto_plata","Medallón de plata","amuleto",2,{"mana_max":10.0},"El retrato está borrado.",true],
	["amuleto_prisma","Amuleto prismático","amuleto",4,{"poder_magico":4.0,"mana_max":6.0},"Cada cara muestra un color distinto de magia.",true],
]

## [id, nombre, valor, use_effects, descripción]
const CONSUMABLES := [
	["pocion_vida","Poción de vida",15,{"vida":50.0},"Sabe a óxido. Funciona."],
	["pocion_vida_grande","Poción de vida mayor",45,{"vida":220.0},"El mismo sabor, más cantidad."],
	["pocion_vida_suprema","Poción de vida suprema",120,{"vida":700.0},"Espesa como la culpa."],
	["pocion_mana","Poción de maná",15,{"mana":50.0},"Burbujea sola."],
	["pocion_mana_grande","Poción de maná mayor",45,{"mana":150.0},"Deja la lengua dormida."],
	["pocion_resistencia","Tónico de resistencia",12,{"resistencia":60.0},"Amargo, como levantarse temprano."],
	["antidoto","Antídoto",18,{"cura_estado":"envenenado"},"Hierbas del Marjal contra el propio Marjal."],
	["pocion_resist_fuego","Poción ignífuga",30,{"stats":{"resist_fuego":30.0},"seconds":300.0},"Para acercarse a los braseros."],
	["pocion_resist_hielo","Poción templada",30,{"stats":{"resist_hielo":30.0},"seconds":300.0},"Calienta desde el estómago."],
	["pocion_resist_electricidad","Poción aislante",30,{"stats":{"resist_electricidad":30.0},"seconds":300.0},"Gomosa. No preguntes."],
	["pocion_resist_oscuridad","Poción de vela",30,{"stats":{"resist_oscuridad":30.0},"seconds":300.0},"Un poco de luz en el cuerpo."],
	["elixir_furia","Elixir de furia",90,{"status":"fortalecido","seconds":30.0},"Treinta segundos de sentirte invencible."],
	["elixir_regeneracion","Elixir de regeneración",70,{"status":"regeneracion","seconds":15.0,"potency":12.0},"Las heridas se aburren y se cierran."],
	["elixir_titan","Elixir del coloso",150,{"stats":{"armadura":60.0,"vida_max":150.0},"seconds":180.0},"Los huesos pesan distinto."],
]

## [id, nombre, valor, descripción]
const MATERIALS := [
	["piel_acechador","Piel de acechador",6,"Todavía huele a bosque."],
	["colmillo_curvo","Colmillo curvo",5,"Tobías los compra por docena."],
	["polvo_oseo","Polvo óseo",4,"Quedó de alguien con paciencia."],
	["placa_guardian","Placa de guardián",14,"Piedra trabajada por manos que no conocemos."],
	["velo_espectral","Velo espectral",18,"No se deja doblar."],
	["sello_quebrado","Sello roto",22,"La cera es del Sello. La grieta, no."],
]

## [id, nombre, descripción]
const QUEST_ITEMS := [
	["herramientas_bram","Herramientas de Bram","Un martillo, unas tenazas y mucho orgullo."],
	["muestra_abismo","Muestra del Abismo","El frasco vibra."],
	["ofrenda_invierno","Fardo de invierno","Leña y víveres para quien no puede juntarlos."],
	["diario_expedicion","Diario de la expedición","La letra empeora página a página."],
	["pieza_alambique","Serpentín del alambique","Cobre torcido con un propósito."],
	["voz_embotellada","Voz embotellada","Si acercás el oído, pregunta por alguien."],
	["cristal_eco","Cristal de eco","Repite lo último que escuchó."],
	["pieza_ascensor","Engranaje del ascensor","La Liga lo busca hace un mes."],
	["fragmento_sello_1","Fragmento del Sello I","Media palabra de una orden antigua."],
	["fragmento_sello_2","Fragmento del Sello II","La otra media. Casi."],
]
