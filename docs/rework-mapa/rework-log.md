# Rework del mapa

Una zona por vez: misiones, vecinos, construcciones, historia y criaturas nuevas. Cada zona queda contorneada en rojo en `mapa-rework.png` (se dibuja sobre `mapa-base.png`, vista cenital satelital de 4096×4096 px del mundo entero).

Coordenadas de referencia de zonas.json (1092×1092): `px = (x + 4096) · 1092 / 8192`, `py = (z + 3328) · 1092 / 8192` (x, z en metros del mundo). Los contornos exactos, en mundo y en píxeles, están en `zonas.json`.

### Cartografía satelital - 01/01/2027

- Base generada mediante Map Baker con geometría real.
- Continente de 4096×4096 píxeles.
- 16 regiones y 256 sectores.
- Cada sector representa 512×512 metros.
- zonas.json conserva la referencia de 1092×1092.
- dibujar.py adapta automáticamente los polígonos.
- Coordenada horizontal final = (x + 4096) / 2.
- Coordenada vertical final = (z + 3328) / 2.
- mapa-rework.png es exclusivamente para seguimiento interno.
- El mapa del jugador permanece libre de marcas internas.
- Actualizar las capturas al modificar terreno o construcciones.
- Regenerar el continente al finalizar el rework mundial.

## Avance por región

| región | id | hechas |
|---|---|---|
| Valle de Ceniza | `valle` | 3 de 8 |
| Ciudad de las Agujas | `ciudad` | 3 de 8 |
| Marjal de los Ecos | `marjal` | 3 de 8 |
| Cordillera de Cristal | `cordillera` | 3 de 8 |
| Desierto de Cristal | `desierto_cristal` | 3 de 8 |
| Cumbres Eternas | `cumbres_eternas` | 4 de 8 |
| Pantano de las Almas | `pantano_almas` | 3 de 8 |
| Archipiélago Celestial | `archipielago` | 3 de 8 |
| Tierras Calcinadas | `calcinadas` | 3 de 8 |
| Reino Sumergido | `sumergido` | 3 de 8 |
| Dimensión del Vacío | `dimension_vacio` | 3 de 8 |
| **Total** | | 34 de 88 |

## Fortalezas y ciudad

Una por región, dentro de las 8 de cada una. Estado: libre, en curso o hecha. Reglas en `AGENTS.md`.

| región | formato | nombre | estado | quién |
|---|---|---|---|---|
| Cumbres Eternas | fortaleza de un solo cuerpo contra la montaña | El Contrafuerte | hecha | Claude |
| Tierras Calcinadas | ciudadela vertical alrededor de un cráter | La Corona de Escoria | hecha | Codex |
| Desierto de Cristal | ciudad amurallada | La Andariega | hecha | Claude |
| Reino Sumergido | palacio hundido en ruinas | El Palacio de la Última Pieza | hecha | Claude |
| Archipiélago Celestial | fortaleza en varias islas con puentes | El Alcázar Repartido | hecha | Claude |
| Valle de Ceniza | castillo sobre una loma | El Castillo sin Blasón | hecha | Claude |

## Ciudades nuevas

Reserva del 02/01/2027. De las 54 zonas por completar, ocho quedan destinadas a dos ciudades adicionales y 46 a otros trabajos, incluidas Las Termas del Barro Ajeno. Se mantienen las 88 zonas. Ciudad de las Agujas y La Andariega se conservan. Los nombres y el reparto son propuestas. Cada responsable confirma al iniciar su primer distrito. Mientras tanto, ambos bloques permanecen reservados.

Los intervalos de sectores son inclusivos y corresponden a la cuadrícula del mundo de 256 m. Cada fila ocupa 512 × 512 m. Las coordenadas en metros usan extremo superior excluido. Consultá las reglas de ciudades de `AGENTS.md` antes de empezar.

### Valle de Ceniza · La Ciudad de las Compuertas

Responsable propuesto **Codex**. Sectores X 9–12, Z 10–13. En metros X [−1792, −768), Z [−768, 256). Con las tres zonas hechas quedan siete cupos comprometidos y uno libre.

Una ciudad de canales, talleres y puentes. La desaparición de los obreros que regulaban las compuertas enfrenta a los gremios con el concejo. La decisión sobre el reparto de agua cambia el trabajo y los diálogos en los cuatro barrios.

| Distrito | X | Z | Estado |
|---|---|---|---|
| V1 · Puerta de las Caravanas | 9–10 | 10–11 | Reservado |
| V2 · Plaza del Concejo | 11–12 | 10–11 | Reservado |
| V3 · Talleres del Cauce | 9–10 | 12–13 | Reservado |
| V4 · Barrio de las Esclusas | 11–12 | 12–13 | Reservado |

### Cumbres Eternas · La Ciudad de las Brasas Altas

Responsable propuesto **Claude**. Sectores X 12–15, Z 4–7. En metros X [−1024, 0), Z [−2304, −1280). Con las cuatro zonas hechas quedan comprometidos los ocho cupos de la región.

Una ciudad escalonada con galerías cubiertas, hornos comunales y ascensores de carga. Una falsificación en el registro de combustible deja barrios enteros sin calefacción. La investigación conecta el mercado, los hornos y el archivo con las familias que controlan los pasos de montaña.

| Distrito | X | Z | Estado |
|---|---|---|---|
| C1 · Mercado de los Pasos | 12–13 | 4–5 | Reservado |
| C2 · Archivo de Invierno | 14–15 | 4–5 | Reservado |
| C3 · Hornos Comunales | 12–13 | 6–7 | Reservado |
| C4 · Terrazas del Ascensor | 14–15 | 6–7 | Reservado |

## En curso

Zonas reservadas. Antes de elegir una, leé las reglas en `AGENTS.md` (raíz del repo).

| zona | región | sectores (x, z) | quién | desde (hora de Argentina) |
|---|---|---|---|---|
| Las Termas del Barro Ajeno | Pantano de las Almas | (5, 15), (6, 15), (5, 16), (6, 16) x −2816…−2304, z 512…1024 | Claude | 2026-12-31 14:15 |
| Mapa y senderos (no es una zona) | todas | ver "Reparto" abajo | Claude y Codex | 2026-12-31 13:50 |

### Reparto de "Mapa y senderos"

Pedido de Diego a los dos (31/12): que las construcciones de las zonas hechas se vean en los dos mapas y que haya senderos a pie hasta cada zona. No suma a las 88.

**Actualización del 01/01/2027.** Codex actualizó `dibujar.py` y `mapa-rework.png`. La ciudad se identifica por sus techos dorados y las cinco fortalezas por torres azules. El mapa del juego y el PNG usan los símbolos de `data/hitos_mapa.json` y las coordenadas de `Mundo.FIJOS`. Los símbolos indican ubicación, sin representar la planta ni los caminos. El reparto de abajo queda como referencia histórica.

**Claude** (archivos compartidos; mientras esta fila esté, no los cambies sin avisar acá):

- `docs/rework-mapa/dibujar.py`, `docs/rework-mapa/mapa-base.png`, `docs/rework-mapa/mapa-rework.png` y `assets/regions/continente/mapa.png`: dibujo de los dos mapas. Sumar tu zona a `zonas.json` y redibujar sigue igual.
- `tools/mundo/senderos.py` y `data/senderos.json` (nuevos): trazado de los senderos y de la red que une las zonas.
- `src/world/mundo/mundo_data.gd` y las partes de suelo, flora y caminos de `src/world/mundo/sector.gd`: el sendero dentro del juego. `mundo.gd` y `lugares.gd` siguen libres para las zonas.
- La regla y el formato de datos, en `AGENTS.md`. Se suben apenas estén definidos.
- Huella y entrada de sus zonas: Aldea de barqueros, El Turbal Hondo, La Vidriera del Espejismo, La Costra Negra, Villa Callada, El Mirador de las Lentes, El Contrafuerte, El Castillo sin Blasón, El Palacio de la Última Pieza, El Alcázar Repartido, Punta de Rieles, Los Señuelos, El Hielo Prometido, La Andariega, El Vivero de Huecos, La Kermés de la Última Rifa, Fuego Viejo y Mañana Mejora.

**Codex**:

- Publicadas las huellas y entradas de las 15 zonas de Codex, incluidos Los Hornos de Junco.
- Huella y entrada de sus zonas: La Posta del Eco, El Astillero Inverso, Las Salinas del Llanto, El Teatro de las Sombras, La Huerta del Trueno, El Batán de la Niebla, El Pozo de los Minutos, La Aduana del Olvido, La Corona de Escoria, El Colmenar de las Viudas, La Imprenta del Revés, El Faro de las Ballenas, La Cantera de los Violines y El Lavadero de Nubes.
- Un archivo por zona, `docs/rework-mapa/huellas/<id de zonas.json>.json`, así no chocamos. Si al cerrar esta fila falta alguna, la completa Claude.

El contenido que cambia el juego se sube después de la 0.15.0 (Mañana Mejora).

## Hechas

Las ocho corregidas por Claude llevan al lado el commit de la corrección. Los pisos y los tiempos de golpe de las ocho entraron antes, juntos, en 1b3a579.

| zona | región | fecha | commit | contorno (px, caja) |
|---|---|---|---|---|
| Aldea de barqueros | Pantano de las Almas | 2026-12-31 | 8d6c76d | sector x −2048…−1792, z 256…512 → px 273…307, 478…512 (marcada automáticamente por `dibujar.py`) |
| El Turbal Hondo | Pantano de las Almas | 2026-12-31 | fc79b48 | sector x −2048…−1792, z 1792…2048 → contorno orgánico px 269…309, 680…720 |
| La Vidriera del Espejismo | Desierto de Cristal | 2026-12-31 | 7d944eb | sector x 1792…2048, z 1792…2048 → contorno orgánico px 784…823, 680…717 |
| La Costra Negra | Tierras Calcinadas | 2026-12-31 | bb13614 | sector x 2560…2816, z −1536…−1280 → contorno orgánico px 886…921, 237…275 |
| La Posta del Eco | Valle | 2026-12-31 | b045230 · ampliación ed3d3d0 · corrección 71a7a14 | sector (4, 5), px 138…169, 172…204 |
| Villa Callada | Cumbres Eternas | 2026-12-31 | a654cfb | sector x 256…512, z −1792…−1536 → contorno orgánico px 581…616, 205…238 |
| El Astillero Inverso | Dimensión del Vacío | 2026-12-31 | 6f7575c · corrección 17bc46a | sector (28, 29), px 957…989, 991…1023 |
| Las Salinas del Llanto | Reino Sumergido | 2026-12-31 | 840b22b · corrección 4d2fa13 | sector (1, 27), px 35…68, 922…954 |
| El Teatro de las Sombras | Ciudad de las Agujas | 2026-12-31 | 467b092 · corrección 30bc75c | sector (15, 19), px 513…546, 649…681 |
| La Huerta del Trueno | Archipiélago Celestial | 2026-12-31 | 1927b44 · corrección 5d8511d | sector (15, 28), px 518…545, 959…989 |
| El Batán de la Niebla | Marjal de los Ecos | 2026-12-31 | 15c4cc5 · corrección bb4b6e6 | sector (12, 14), px 410…443, 479…511 |
| El Pozo de los Minutos | Desierto de Cristal | 2026-12-31 | 5121ad0 · corrección 80595d3 | sector (30, 17), px 1025…1058, 582…613 |
| El Mirador de las Lentes | Cordillera de Cristal | 2026-12-31 | 18c969b | bloque (21…22, 14…15), x 1280…1792, z 256…768 → px 715…787, 476…548 |
| La Aduana del Olvido | Dimensión del Vacío | 2026-12-31 | 6de6677 · corrección 04d1fec | sectores (21, 26), (22, 26), (21, 27), (22, 27) x 1280…1792, z 3328…3840, px 717…785, 887…956 |
| El Contrafuerte | Cumbres Eternas | 2026-12-31 | 10c82ff | bloque (7…8, 1…2), x −2304…−1792, z −3072…−2560 → px 239…307, 34…102 |
| El Castillo sin Blasón | Valle de Ceniza | 2026-12-31 | 0052958 | bloque (9…10, 8…9), x −1792…−1280, z −1280…−768 → px 307…375, 273…341 |
| El Palacio de la Última Pieza | Reino Sumergido | 2026-12-31 | 31eda03 | bloque (9…10, 28…29), x −1792…−1280, z 3840…4352 → px 307…375, 956…1024 |
| El Alcázar Repartido | Archipiélago Celestial | 2026-12-31 | 824b38d | bloque (16…17, 25…26), x 0…512, z 3072…3584 → px 546…614, 853…921 |
| Punta de Rieles | Ciudad de las Agujas | 2026-12-31 | 92f5398 | bloque (18…19, 22…23), x 512…1024, z 2304…2816 → px 614…683, 751…819 |
| Los Señuelos | Marjal de los Ecos | 2026-12-31 | 6551c0ee | bloque (10…11, 16…17), x −1536…−1024, z 768…1280 → px 341…410, 546…614 |
| El Hielo Prometido | Cordillera de Cristal | 2026-12-31 | 7db42f2f | bloque (19…20, 16…17), x 768…1280, z 768…1280 → px 648…717, 546…614 |
| La Corona de Escoria | Tierras Calcinadas | 2026-12-31 | ccd8a136 | sectores (29, 1), (30, 1), (29, 2), (30, 2) x 3328…3840, z −3072…−2560, px 990…1058, 34…102 |
| La Andariega | Desierto de Cristal | 2026-12-31 | 489c9f86 · corrección b6ad21d6 | bloque (24…25, 17…18), x 2048…2560, z 1024…1536 → px 819…887, 580…648 |
| El Vivero de Huecos | Dimensión del Vacío | 2026-12-31 | 43503517 | bloque (28…29, 23…24), x 3072…3584, z 2560…3072 → px 956…1024, 785…853 |
| La Kermés de la Última Rifa | Pantano de las Almas | 2026-12-31 | e6239da6 | bloque (1…2, 16…17), x −3840…−3328, z 768…1280 → px 34…102, py 546…614 |
| Fuego Viejo | Tierras Calcinadas | 2026-12-31 | 87ceb582 | bloque (28…29, 11…12), x 3072…3584, z −512…0 → px 956…1024, py 375…444 |
| El Colmenar de las Viudas | Valle de Ceniza | 2026-12-31 | 06981097 | sectores (4, 9), (5, 9), (4, 10), (5, 10) x −3072…−2560, z −1024…−512, px 136…205, 307…375 |
| La Imprenta del Revés | Ciudad de las Agujas | 2026-12-31 | eaa043b5 | sectores (12, 22), (13, 22), (12, 23), (13, 23) x −1024…−512, z 2304…2816, px 410…478, 751…819 |
| El Faro de las Ballenas | Reino Sumergido | 2026-12-31 | e38901e7 | sectores (5, 24), (6, 24), (5, 25), (6, 25) x −2816…−2304, z 2816…3328, px 171…239, 819…887 |
| La Cantera de los Violines | Cordillera de Cristal | 2026-12-31 | 2eade2e4 | sectores (21, 16), (22, 16), (21, 17), (22, 17) x 1280…1792, z 768…1280, px 717…785, 546…614 |
| Mañana Mejora | Cumbres Eternas | 2026-12-31 | 23953330 | bloque (19…20, 2…3), x 768…1280, z −2816…−2304 → px 648…717, 68…137 |
| El Lavadero de Nubes | Archipiélago Celestial | 2026-12-31 | f0d5e096 | sectores (12, 26), (13, 26), (12, 27), (13, 27) x −1024…−512, z 3328…3840, px 410…478, 887…956 |
| Los Hornos de Junco | Marjal de los Ecos | 2026-12-31 | 8177eb3b | sectores (10, 14), (11, 14), (10, 15), (11, 15) x −1536…−1024, z 256…768, px 341…410, 478…546 |
| El Observatorio de la Nieve Roja | Cumbres Eternas | 2027-01-01 | 17c82bde | sectores (13, 1) a (14, 2), x −768…−256, z −3072…−2560, px 444…512, 34…102 |

## El Turbal Hondo
Al sur de los barqueros. Los turberos cortan turba para vender en la ciudad; cortaron un bancal más hondo de lo que manda la regla y encontraron a los ahogados que la Hermandad guardaba en la turba para que el pantano se quedara con lo que repetían: cada uno, una sílaba de la frase que el mago no terminó.

- Construcciones: aldea de cinco casas de ladrillo de turba con techo de paja, horno de cera, secaderos y pilas de panes; cortaderos con bancales y tablones; relicario de la Hermandad con estacas de cera, lápidas y sarcófago; nido de cirios, pozo que eructa, zanja y juncal.
- Vecinos: Rosaura (capataza), Hermano Odilón (Hermandad), Clotilde (cerera), Eleuterio (cava pozos), Don Baudilio (turbero viejo).
- Misiones: `tb1_momios`, `tb2_relicario`, `tb3_silabas` (cadena) y `tbs1_cirios`, `tbs2_vejigas`.
- Criaturas nuevas, con cuerpo y ataques propios: momio de turba, cavaturba, libélula cirio, sapo vejiga, anguila de lodo, tejedor de juncos.

## La Vidriera del Espejismo
En el Desierto de Cristal. Los vidrieros funden arena con espejos de sol; la mejor arena sale de los huesos del Titán Sepultado y hace cantar al vidrio. Cuanto más canta, más se mueve el Titán bajo las dunas. Regla de la aldea: "si el cristal canta, no respondas".

- Construcciones: aldea de cinco casas de adobe, pozo, horno de vidrio, crisol rodeado de espejos de sol, estantes de vidrio y tinajas; horno solar de 27 espejos; osario de huesos del titán; aguja de cristal que canta; taller hundido; caravana enterrada.
- Vecinos: Celestina, Abundio, Eusebia, Filomena, Saturnino.
- Misiones: `vd1_espejos`, `vd2_arena`, `vd3_cantora` (cadena) y `vds1_cana`, `vds2_anforas`.
- Criaturas nuevas, con cuerpo y ataques propios: vitralero, alacrán de sal, culebra de duna, cernícalo espejo, soplador hueco, cangrejo ánfora, diapasón de eco, basilisco de cuarzo.

## La Costra Negra
En las Tierras Calcinadas. Los fundidores abren la costra de lava a barreta y cuelan hierro con lo que corre abajo. Debajo está la forja de un herrero enorme que se durmió a mitad de la jornada. Casimiro pinchó tres varas más hondo que su abuelo, dio con el crisol de esa forja y la despertó: los moldes viejos se llenan solos y lo que sale camina. Regla de la aldea: "no se pisa la costra de noche si suena hueca".

- Construcciones: aldea de seis casas de basalto con techo de losas y zunchos, siguiendo la vena; boca de colada con canales, moldes y fuelle; patio de moldes gigantes; Yunque Mayor con el martillo caído; Colada Vieja con canal en escalones y vías; media luna de fuelles muertos; cenizal; escorial con nidos; chimeneas de hollín con altar; Boca del Durmiente.
- Vecinos: Leocadia (moldera), Hermógenes (fuellero), Casimiro (maestro de colada), Ignacia (cenizas y ungüentos), Petrona (cuida el pozo).
- Misiones: `cn1_moldes`, `cn2_fuelles`, `cn3_yunque` (cadena) y `cns1_huevos`, `cns2_velo`.
- Veinte criaturas nuevas, cada una con cuerpo y ataque propios: yunquero, vagoneta hambrienta, crisolero, pulga de ascua, moldero, fuelle vivo, imantado, salamandra de mecha, buitre de ceniza, tenazón, esmeril loco, zorro de tizne, tortuga de costra, carbonizado, araña clavera, medusa de escoria, cigarra de fragua, novia de hollín, ciempiés eslabón, topo de basalto.

## La Posta del Eco
Al noroeste del valle, una prensa copia cartas de los muertos. Alda reconoce la letra de su hermana y Beltrán confiesa que guardó la última carta de su hijo.

- La taberna y el establo forman la posta. Al este está el carro volcado y al noreste la torre del copista.
- Alda ofrece Correo sin dueño (`eco_sacos`). Al devolverle la saca se habilita La última copia (`eco_prensa`) con Beltrán.
- Nereida cierra la cadena en el Tribunal del Porte con El nombre del remitente (`eco_padron`). Cosme rescata a su reina en Una reina sin domicilio (`eco_cera`) y Bruna busca las riendas de su padre en El último silbato (`eco_relevo`).
- La ampliación incorpora tres talleres, el archivo, la imprenta, el apiario, el corral, el camposanto, el pórtico y el tribunal.
- Hay 22 especies con escena y cuerpo propios, incluidos el rastreador y el copista originales. Las 44 impresiones de combate tienen trazos y secuencias propios. El papel en blanco deja espacio para esquivar.

## Villa Callada
En las Cumbres Eternas. Hace cuarenta inviernos el alud tapó la villa vieja la noche en que sonó la campana, y los que quedaron viven encima, hablando con trapos de colores: creen que el ruido lo trajo. El libro del campanero dice otra cosa: a las nueve y diez se abrió la cornisa, a las nueve y once tocó. Baldomero no llamó al alud, avisó, y así se salvaron nueve casas.

- Construcciones: aldea de seis casas de tronco con puerta de manta, mástil de hablar con banderines, telar y muro de nieve a pala; la Villa de Abajo, de la que asoman techos y chimeneas; la campana con bufanda; la punta del alud con el pinar acostado; corral de lana; plaza de los muñecos; pared con cordada; campo de carámbanos; la boca por donde respira la montaña.
- Vecinos: Olegario, Eudosia, Nicanor, Etelvina, Crisanta.
- Misiones: `cu1_umbrales`, `cu2_libro`, `cu3_toque` (cadena) y `cus1_clavos`, `cus2_vellon`.
- Veinte criaturas nuevas, cada una con cuerpo y dos ataques propios: muñeco del alud, trineo astado, abrigo vacío, cabra de cornisa, búho nival, yak de cencerro, liebre sorda, erizo de carámbano, oso de techo, soga perdida, esquiador hondo, campana muda, marmota vigía, gusano de nieve, estufa fría, farol errante, ovillo de agujas, copo errante, ventisquero de manos, cucú helado.

## El Astillero Inverso

Sila borró su nombre del rol para hacerle lugar a su hija. El barco perdió el peso de su capitana y ahora cae hacia el cielo. La tripulación se ata a los bancos mientras busca cómo bajarlo.

- Lidia, Remo y Sila ofrecen El árbol equivocado, Lo que pesa un nombre y Nadie queda en tierra. Nadir pide recuperar el rumbo y Maura liberar el aire que guardó para su hermano.
- Los cinco camarotes rodean el contrapeso. Al norte están la grada, el pozo de las anclas y el puente. A los lados, la casa de los rumbos y la campana seca. Al sur, el patio de velas, el osario y la aduana.
- Veinte especies propias. Cada una tiene dos maniobras con órdenes distintas de disparo desde los aparejos.

## Las Salinas del Llanto

La sal de la primera era sabe a fruta. Darío, para que su hija pudiera llorar, abrió un tercer canal y el altar empezó a quedarse también con las alegrías del pueblo.

- Salma, Darío e Irene siguen el agua desde las eras hasta la vasija del tributo. Milo busca afinar la vajilla de su hermano y Yara quiere recuperar el dedal de su madre.
- Cinco casas de cal, piletones, noria, altar, horno de loza, mercado, escuela, coro de coral y lonja con reloj de sol.
- Veinte cuerpos de nácar, cal, barro y coral. Cuarenta maniobras de combate dibujan los frentes de cristalización antes de romperlos.

## El Teatro de las Sombras

Perla pidió a su sombra que la cubriera una sola noche para visitar a una nena enferma. A la sombra le gustaron tanto los aplausos que se quedó con el papel y encerró a Perla en la luna de cartón.

- Irina investiga la sala vacía, Justo baja la luna y Perla recupera su máscara y su lugar en escena. Polo busca unos zapatos para bailar sentado y Marta necesita el cuarto pulso de un compás.
- Fachada con boleterías, sala de ensayo, platea, camerino, sastrería, patio de tramoya, foso, galería de luces y escenario.
- Veinte títeres con cuerpos propios y cuarenta secuencias de focos. El rojo quema. Dentro del círculo violeta los haces verdes protegen de la sombra.

## La Huerta del Trueno

Tula injertó una nube en un rábano. La tormenta subió por los cables de Siro hasta los silos donde Cora guarda las lluvias de todas las islas.

- Tula, Siro y Cora devuelven el agua a los vecinos. Nela quiere mandar una planta a su hermana y Dante sirve el té del viejo ferrocarril.
- Cinco refugios en la meseta, semilleros, tendido de cobre, graneros, cantero, destilería de rocío, parral, canal elevado y loma de los barriletes.
- Veinte criaturas con órganos propios y cuarenta circuitos de descarga. Los avisos indican el orden en el que la chispa pasa de un borne a otro.

## El Batán de la Niebla

En la majada aparecen trece ovejas cuando sólo hay doce. Adela pierde un día de su vida cada vez que cuenta el rebaño. Los mazos del molino han metido los recuerdos del pueblo en una sola manta.

- Adela, León y Luna investigan el vellón, frenan el batán y sueltan los hilos del telar mayor. Mica quiere teñir una tela del color del nacimiento de su hija. Nico necesita zurcir un bolsillo sin tapar la ventana de su nieto.
- Galpones, majada, mazos hidráulicos, telar mayor, lavadero elevado, casa de los remiendos, tendederos, depósito y patio de lanzaderas.
- Veinte especies de lana, madera y fieltro. Cuarenta tejidos de combate toman muestras del camino del jugador y atacan sus huellas, sus reflejos o sus costados.

## El Pozo de los Minutos

Mora descubre que el pozo cobra un minuto por balde. La cuerda de la Casa de las Leguas y la moneda sin fecha llevan a la balanza de Yago y al rey grabado por Elisa. Con el cristal recuperado se puede devolver el tiempo a las familias o dejar el agua libre hasta las lluvias.

Maite busca una segunda huella en su jarra y Aníbal convierte la calle de toldos en un instrumento que se escucha con los pies. Nueve lugares, cinco vecinos, tres misiones encadenadas y dos secundarias. Veinte criaturas con escenas propias combaten con agujas que cambian de eje, se repliegan o dejan el centro libre.

## El Mirador de las Lentes
En la Cordillera de Cristal, bloque de 2 × 2 sectores. Los talladores pulen lentes desde siempre con una regla: la aurora se mira con los ojos, nunca por vidrio. Ventura talló la Gran Lente para leer la aurora y la aurora escribió caras: lo que la lente mira, se lo queda, y baja de vidrio. Ventura la rompió y se fue al nido de auroras; Socorro la volvió a armar para ver a su hijo Benicio, muerto en la cantera.

- Lugares (a 100–150 m entre sí): aldea de talladores con muela, tendederos de lentes y estante de anteojos; cantera de cuarzo; taller de Ventura; la Gran Lente en la loma; el Ojo, lago helado; galería de los vidrios; pulidero de muelas; nido de auroras con el campamento de Ventura; camposanto claro.
- Vecinos: Genaro (pulidor), Florinda (la del cuaderno), Socorro (armó la lente), Olimpia (pescadora del Ojo), Teodoro (pulidero).
- Misiones: `ml1_copias`, `ml2_cuaderno`, `ml3_velo` (cadena) y `mls1_ojo`, `mls2_muelas`.
- Criaturas nuevas (20), con cuerpo de vidrio y dos destellos propios cada una: copia del tallador, copia del niño, lupa andante, prisma reptante, anteojo largo, polilla de aurora, cuarzo bruto, muela suelta, buril saltarín, reflejo tardío, zorro facetado, ciervo vitral, halo errante, ojo de buey, aurora caída, gota lente, caracol espiral, garza de escarcha, velo pulidor, marco vacío.

## La Aduana del Olvido

Los guardias cobran un recuerdo por cruzar. Dalia, Edgar y Felisa reconstruyen la lista de confiscaciones desde la garita hasta el Tribunal de Nadie. Omar busca una nevada cosida dentro de un abrigo y Rita quiere volver a escuchar cantar a su padre.

Doce lugares separados por 128 m entre vecinos, cinco misiones y veinte criaturas con escenas propias. Sus cuarenta ataques combinan controles de entrada, salida, permanencia y sentido de cruce. Las marcas ámbar controlan el interior y las violetas vigilan el paso.

## El Contrafuerte
Fortaleza de las Cumbres Eternas, bloque de 2 × 2 sectores en la punta norte. Está construida al revés: no defiende la montaña, la sostiene, y cinco puntales la empujan día y noche. Hace ciento doce inviernos un segundo pelotón, la Contraguardia, entró a la montaña a empujar desde el otro lado y nadie lo relevó. Los dos empujes la están moliendo y por las grietas sale lo que se rompe. Cuando por fin les llega la orden de relevo y los dos lados sueltan a la vez, la montaña se queda parada sola: siempre se había sostenido.

- Lugares (a más de 100 m entre sí): la fortaleza de un solo cuerpo, de espaldas al valle, con adarve transitable, galpones, rancho y la plomada en el patio; la boca de la Contraguardia, con las dos manos de piedra; cantera; potrero de las marmitas; garita vieja; polvorín; la cuña; el caído; el campo de botas.
- Vecinos: Capitana Griselda, Sargento Casto (el del plomo), Leopoldo (ranchero), Ciriaco (recluta), Práxedes (la del archivo).
- Misiones: `co1_puntales`, `co2_santo_y_sena`, `co3_relevo` (cadena) y `cos1_rancho`, `cos2_botas`.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: andamio suelto, arco andante, ariete escarabajo, ballesta zancuda, botas huérfanas, caracol de garita, centinela sin relevo, el que empuja de adentro, estandarte hecho jirones, gallo de diana, gárgola de desagüe, gato mecánico, hombro de cantera, mariscal del pedestal, marmita brava, mula de canto rodado, murciélago de cerrojo, plomada viva, quirquincho de cañón, tambor de órdenes.

## El Castillo sin Blasón
Fortaleza del Valle de Ceniza, bloque de 2 × 2 sectores: un castillo sobre una loma, con planta de escudo, patio y tres casas afuera. A la condesa Urraca le devolvieron de la guerra el escudo sin una marca, y a su hijo Íñigo no. Esa noche mandó a Gertrudis a picar todos los blasones del castillo, y las figuras talladas, sin campo donde estar, bajaron por la escalera y se soltaron por el valle. En la lápida del hijo, Urraca había escrito que ojalá le hubieran dado un escudo vacío. En el patio hay uno dibujado en el piso: al final se elige si queda libre para que entre el que quiera o si se pinta con los oficios de la gente.

- Lugares (a más de 100 m entre sí): el castillo, con adarve transitable, salón, patio y casas de puertas afuera; la liza; la cantería con los escudos picados; la tumba de Íñigo; las tinas de los cinco esmaltes; el yelmo caído; la halconera; el estanque de los cisnes; la encina.
- Vecinos: Condesa Urraca, Fadrique (rey de armas), Gertrudis (cantera), Nuño (caballerizo), Jimena (la de las tinas).
- Misiones: `bl1_sin_campo`, `bl2_el_cincel`, `bl3_un_campo` (cadena, con decisión) y `bls1_cinco_tinas`, `bls2_la_yegua`.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: águila de dos cabezas, árbol arrancado, avestruz de la herradura, bicha coronada, brazo armado, cisne encadenado, creciente volteado, delfín ondeado, grifo tenante, guiverno anudado, jabalí de defensa, león rampante, lis errante, mirleta sembrada, oso del collarín, pantera jironada, sol figurado, torre donjonada, unicornio de barda, yelmo de lambrequines.

## El Palacio de la Última Pieza
Fortaleza del Reino Sumergido, bloque de 2 × 2 sectores: un palacio hundido en ruinas, sin población estable, tomado por los muebles, la vajilla y los bichos del mar. La reina pidió prestado el fondo del mar hasta que terminara el baile, y no lo dejó terminar: los músicos tocaron treinta años, hasta que frenaron todos juntos y el mar les regaló una marea para irse. Ella se quedó y les enseñó a bailar a las sillas. El mar es educado y espera a la altura de los tobillos hace setenta años, porque una fiesta termina cuando se despide el último invitado, y falta Matilde, la hija de la reina. Se entra con invitación, se bailan los tres compases y se firma por ella en el libro de visitas; se elige qué dice ese renglón.

- Lugares: el palacio (rotonda con la cúpula en costillas, sala del trono, torre de las mareas inclinada, ala este y dos brazos de columnas) y, a más de 100 m entre sí, el campamento de los invitados, el embarcadero de gala, el guardarropa de los ausentes, la barca de la orquesta, la calesita ladeada, la colina de las sillas, el laberinto de los novios y las cocinas de la loza.
- Vecinos (acampan afuera): Doña Matilde, Teófilo (afinador), Berta (buza), Eufemia (cocinera), Gaspar (tablero de mareas y remates).
- Misiones: `pu1_invitacion`, `pu2_atriles`, `pu3_ultima_pieza` (cadena, con decisión) y `pus1_cubiertos`, `pus2_aire`.
- Mecánica: resaca. Todo golpe sale y vuelve; la ida turquesa empuja y la vuelta coral pega.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: araña de caireles, armario ballenato, biombo caminante, caballito del trono, cangrejo sopera, chelo espada, copa anémona, globo polvera, lacayo de percha, langosta clavecín, lenguado espejo, medusa miriñaque, morena cortina, morsa mayordomo, nautilo gramófono, pareja de vals, pez abanico, pulpo candelabro, raya alfombra, tortuga mesa.

## El Alcázar Repartido
Fortaleza del Archipiélago Celestial, bloque de 2 × 2 sectores: un castillo partido en cuatro, un cuarto por isla, alrededor de una torre que quedó entera. Cuando murió el padre, los hermanos discutieron cada plato y cada puerta, y el partidor, don Amílcar, cortó todo con tiza y sierra: camas, mesas, campanas, la barca y la isla. La sierra se rindió en la torre, y desde entonces se llama el Indiviso. Renata hace puentes de noche y a cada uno le pone el nombre de una pelea. El testamento salió partido en cuatro renglones, y cada heredero leyó solo el suyo; juntos dicen otra cosa. Al final se borran las cuatro rayas de tiza y se lee entero, en voz alta, en la silla giratoria del padre.

- Lugares: el Indiviso (la torre), el cuarto del norte, el del noreste (vacío), el del sur, la isla del medio, la Medianera, el Montón de los Restos, el aserradero del partidor y la Barca Partida. Puentes: la Olla, Hacete el Dormido, el Portazo y la Cebolla.
- Vecinos: Doña Sabina (norte), Ramiro (sur), Renata (la de los puentes), Don Amílcar (partidor), Lisandro (mensajero).
- Misiones: `rp1_media_palabra`, `rp2_no_cierra` (con decisión), `rp3_la_raya` (cadena) y `rps1_media_cama`, `rps2_acuse`.
- Mecánica: mitad. Todo golpe marca dos puntos separados, en amarillo tiza, y el peligro es lo que queda entre los dos.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: alambrado errante, balanza zancuda, buey de yugo, caballo carretilla, carreta coja, ciempiés de tablones, colchón dividido, escalera huérfana, gallina de inventario, grulla de escritura, guante zurdo, hormiga de mudanza, llave sin puerta, media armadura, metro plegable, mojón caminante, murciélago paraguas, perro tironeado, puerta sin llave, torta repartida.

## Punta de Rieles
Barrio de la Ciudad de las Agujas, bloque de 2 × 2 sectores: el caserío que creció donde se terminan la tierra y la vía. La Línea Cero pasa todas las noches llena de vecinos que vuelven del trabajo y hace diecinueve años que no frena, porque el reglamento dice que el coche para solo donde hay un nombre, y en el barrio se pelearon por diecinueve. En el plano, la ingeniera había dejado escrito que esa parada la nombran los que bajan. Los pasajeros la gritan todas las noches por la ventana y todos creían que saludaban: se llama Acá. Al final el tranvía frena y bajan el marido de Hortensia, con la bisagra que salió a comprar, y Lucía, la hija de la guardagujas, que sigue teniendo nueve años.

- Lugares: el andén con la plaza y las casas (la punta), la cochera vieja, las agujas, el viaducto sin terminar, la mesa giratoria, la usina, la loma de los nombres tachados, el campo de durmientes, la oficina de la compañía, la Curva del Saludo y el paso a nivel. El tranvía se mueve por la vía y se detiene al terminar la historia.
- Vecinos: Don Remigio (jefe de estación), Doña Hortensia (la que tira viandas), Wenceslao (letrista), Casiana (guardagujas), Pilar (la que cuenta ventanas).
- Misiones: `pr1_ultima_parada`, `pr2_diecinueve_nombres`, `pr3_aca` (cadena, con decisión) y `prs1_ventana`, `prs2_cuaderno`.
- Mecánica: vía. Primero se tienden rieles en el piso, que avisan y no lastiman; después corre un coche por ahí. Donde hay farol verde no pasa nadie.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: banco de espera, bicho bolita de chapa, cachorro de tranvía, carnero de tope, cigüeña trole, durmiente sonámbulo, elefante arenero, grillo del timbre, inspector sin nadie, jirafa de paso a nivel, mantis pantógrafo, mono de los pasamanos, pavo de los boletos, pelícano de equipajes, riel encabritado, rinoceronte quitapiedras, semáforo zancudo, víbora de cambio, yacaré pinza, zorra de manivela.

## Los Señuelos
Pueblo del Marjal de los Ecos, bloque de 2 × 2 sectores. En el pantano el eco contestaba con la voz de los que ya no estaban, desde el lado equivocado, y la gente se iba detrás. Hace cuarenta años, el tallador Zacarías Quiroz hizo un pueblo entero de tabla pintada, con ropa tendida, faroles y risas, para que la cosa llamara ahí, y los de verdad se fueron en bote, de noche y callados. Los de madera no saben que son el señuelo: creen que el pueblo de mentira es el otro, el abandonado de enfrente. Como tienen oreja de palo no siguen ningún eco, y sus faroles llevan cuarenta años devolviendo perdidos. Al final contestan más fuerte que el pantano para traer a Ismael, el nieto de la cocinera a la que Nicasia se parece, y se elige si se lee en la plaza el libro donde Quiroz los anotó o si queda cerrado en el atril.

- Lugares: el pueblo de fachadas con su luna de tabla, el muelle sin pique, los puestos de caza, la Flota de patos de palo, el taller de Quiroz, la Orilla Vieja (el pueblo de verdad), el Monte Contado, el Gran Reclamo, el Descanso de Nadie y la Noche de los Botes.
- Vecinos: Domitila (faroles), Isidro (barbero), Nicasia (fondera), Eustaquio (pescador), Leonor Quiroz (la hija del tallador, de carne y hueso).
- Misiones: `sn1_luz_de_enfrente`, `sn2_cuarenta_anillos`, `sn3_noche_del_reclamo` (cadena, con decisión) y `sns1_una_cana`, `sns2_que_pique_algo`.
- Mecánica: reclamo. Lo pintado de ocre llama la atención y nunca pega; pega donde el piso ondula de verde agua.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: anguila de viruta, bote emboscado, cangrejo cepillo, carpa cuchara, carpincho de tablón, coipo formón, escopeta zancuda, ganso de trapo, garza plana, juncal andante, martín plomada, mosquito barreno, nasa hambrienta, pato señuelo, perro cobrador, rana trompo, reclamo ronco, tortuga tocón, trofeo ofendido, vecino sin pintar.

## El Hielo Prometido
Pueblo de cortadores de hielo de la Cordillera, bloque de 2 × 2 sectores. Hace treinta y un veranos prometieron cien barras por año para los chicos con fiebre del lazareto del bajo. La fiebre terminó hace treinta. Telésforo, el carrero, se enteró por una carta y no se animó a decirlo: vio al pueblo contento de servir para algo, inventó las firmas de los recibos y tiró el hielo en un barranco, donde el frío apretado se puso de pie. En la tranquera acampa hace un mes Bautista, uno de aquellos chicos, que vino a dar las gracias y no se anima a entrar. Al final se elige si la última carga vuelve a la laguna o si se hace helado para los chicos que crecieron.

- Lugares: el pueblo con su muelle de carga, la oficina de tres paredes y el puesto de helados; la Nevera Grande; el Corte; la Tranquera Abierta; el Lazareto del Bajo; el Monte de Aserrín; la Mesa Helada, servida hace diecinueve años; el Termómetro Mayor; la Parada del Carrero y el Barranco de los Cajones.
- Vecinos: Ildefonsa (capataza de corte), Rómulo (remitos), Hipólita (sorbetera), Telésforo (carrero), Bautista (el chico que se curó).
- Misiones: `hp1_cien_barras`, `hp2_el_remito`, `hp3_fiebre_terminada` (cadena, con decisión) y `hps1_mil_doscientos_postres`, `hps2_una_cucharita`.
- Mecánica: helada. El piso se escarcha por turnos y se descongela por turnos; cuando cruje, solo pega lo que sigue blanco. Lo mojado es seguro.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: abejorro granizo, alce serrador, armiño de aserrín, barquillo zancudo, bolsa de fiebre, budín temblón, carro hielero, dama de compresas, flamenco termómetro, foca barril, frasco de tos, glotón granizado, langostino pica, mamut nevera, narval punzón, oso escarchero, pangolín rallador, pingüino sifón, repartidor vacío, sorbetera loca.

## La Corona de Escoria

Una ciudadela sobre un cráter de fundición. La entrada oriental lleva a tres rampas con descansos de ladrillo y hierro. La campana del rescate está 24 metros por encima del patio. Doce lugares se reparten en cuatro sectores, separados por 128 metros entre vecinos.

Violeta identifica la señal de los mineros atrapados, Isaac devuelve el aire a las galerías y Ada abre la puerta del regente. Silvio busca una chapa de entierro e Iris manda estrellas a los pozos. Al rescatar a la cuadrilla cambian las conversaciones de los cinco vecinos.

Veinte especies con escenas, ciclos de movimiento y poses propias. Cuarenta ataques combinan grietas, respiraderos que arrojan metralla, trampas que se activan al pisarlas y golpes dirigidos. Siete especies recorren también el resto de Tierras Calcinadas.

## La Andariega
La ciudad amurallada del Desierto de Cristal, bloque de 2 × 2 sectores. Hace 211 años que se muda: cada noche, cada vecino saca un ladrillo de la muralla de atrás y lo pone en la de adelante, camino del mar que prometió la fundadora, Amaranta Vara. Al abrir la zanja de adelante encuentran un cimiento con sus propias puertas: caminan en círculo y están por llegar a su primera plaza. Melitón, el del cordel, lo sabía, como su padre y su abuelo. El ladrillo de la fundadora explica por qué: no había mar, había un pozo y dos familias a punto de matarse, y les dio algo que cargar. Al final se elige si la ciudad se queda o si endereza el cordel hasta el mar de verdad.

- Lugares: la ciudad, con la Puerta de Mañana en obra, el Barrio de Adelante, la plaza del Carretel, el Barrio de Atrás a medio desarmar y la Puerta de Ayer; la Primera Plaza; el Rastro; los Quietos (cementerio); Calle Larga 14, la casa que no se mudó; el Mar de Mentira, con olas de tabla y faro; la Loma de los Trastos; el Barrial; el Horno Viejo y el Tendido de estacas.
- Vecinos: Doña Eduviges (alarifa mayor), Melitón (el del cordel), Tránsito (cuadrilla de atrás), Quiteria (la que no vino), Rosendo (ladrillero).
- Misiones: `an1_cinco_ladrillos`, `an2_un_dedo`, `an3_la_vuelta_entera` (cadena, con decisión) y `ans1_calle_larga_14`, `ans2_sin_escuadra`.
- La ciudad está en el lecho de una laguna seca (`MundoData.SECAS`).
- Mecánica: mudanza. La marca de tiza camina por el piso y no lastima; pega solo donde se detiene y se pone color ladrillo.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: batea revuelta, cal viva, Capataz Primero, cardón maceta, dromedario azotea, fenec teja, fuente cansada, hiena del escombro, hormiguero rodillo, hornero nido, jerbo balde, lombriz de desagüe, mecedora dejada, muro rezagado, peón de arena, saltamontes escuadra, suricata nivel, termita viga, tero estaca, zaranda hambrienta.

## El Vivero de Huecos
Vivero de la Dimensión del Vacío, bloque de 2 × 2 sectores. Todos los huecos del mundo (el pozo, el ojal, el ojo de la cerradura) nacen acá de semilla y se venden con su borde puesto. Bernarda plantó uno sin borde, la falta de la hija que se le fue, y ya se tragó medio invernadero. Cada vecino trae su remedio para taparlo y ninguno sirve: a un hueco no se lo tapa, se le pone borde. Al final se elige qué se cuelga en el brocal, un balde o una silla vacía.

- Lugares: el vivero, con la Regadera, las casas maceta y el Semillero; los Almácigos; el Invernadero Grande, inclinado hacia el Hoyo; el Huerto de Cerraduras; la Ojalera, con el sobretodo del gigante; el Hoyo sin Borde; los Brocales; los Tapones; la Compostera; el Cañaveral de Flautas.
- Vecinos: Bernarda, Jovita, Evelio, Ovidio y Pancracio.
- Misiones: `hv1_semilla_de_nada`, `hv2_un_remedio_cada_uno`, `hv3_el_brocal` (cadena, con decisión) y `hvs1_tres_en_linea`, `hvs2_una_nota_menos`.
- Mecánica: siembra. La semilla verde no lastima y se apaga si se la pisa a tiempo; la que nadie pisa se abre en un hueco violeta.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: almaciguera inquieta, bejín hinchado, bicho canuto, brocal errante, carpintero taladro, chancha alcancía, floripondio ronco, Hortelana Mayor, horma ratonera, jardinero sin cara, lamprea flotante, manzana agusanada, migala tapadera, nepente goloso, perforadora mordedora, picaflor sacabocado, quena enroscada, remolino de podas, tucán podador, vizcacha cuevera.

## La Kermés de la Última Rifa
Kermés del Pantano de las Almas, bloque de 2 × 2 sectores. Vino por una noche y se quedó sesenta años en el barro: nadie se va sin saber si ganó la rifa, y el sorteo se posterga siempre porque Ubaldo, el rifero, vendió los números sin tener premio. La caja con moño está vacía, y con tanta gente mirándola aprendió a morder. Al final se elige qué se canta: todos los números o ninguno. La calesita para y cada uno puede irse.

- Lugares: la Boletería, los Carromatos, la Calesita (gira hasta el sorteo), el Tiro al Pato, la Vuelta al Mundo, la Carpa Mayor, la Pista de Autitos, el Tren Fantasma, el Sapo y la torre de fuerza, el Depósito de Premios.
- Vecinos: Fausto, Ubaldo, Mirta, Herculano y Edelmira.
- Misiones: `kr1_hoy_se_sortea`, `kr2_una_caja_con_monio`, `kr3_la_ultima_rifa` (cadena, con decisión) y `krs1_huelga_de_patos`, `krs2_no_nos_bajen`.
- Mecánica: las estatuas. En la marca azul se salva el que se queda quieto, en la naranja el que se mueve, y la rosada pega siempre.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: autito chocador, caballito desbocado, cabezudo bailón, campanazo del forzudo, cartel asomado, copo pegajoso, globo rencoroso, guirnalda viva, gusano loco, mono platillero, pato de hojalata, payaso de resorte, peluche remendado, pez de bolsita, pochoclera furiosa, Premio Mayor, pulpo de sillas, ruleta tramposa, sapo tejero, zancudo de feria.

## Fuego Viejo
Pueblo cuartel de las Tierras Calcinadas, bloque de 2 × 2 sectores. Villa Retama se quemó hace cuarenta y un años y no murió nadie. Los vecinos fundaron un cuartel de bomberos que sale todas las noches a las 3:10 a apagar nada, y cada uno de los cinco cree en secreto que el incendio fue culpa suya. Fue un rayo sobre el tala. La última casa sigue ardiendo porque nadie firmó que el fuego se había extinguido; al final se decide cómo se lo dicen al pueblo y se toca la campana.

- Lugares: el Cuartel, la Villa Vieja, la Plaza de los Hidrantes, el Secadero de Mangueras, el Campo de los Baldes, el Archivo de las Noches, la Torre de Práctica, el Tala Partido, la Última Casa, el Polvorín del Alto.
- Vecinos: Obdulia, Eladio, Aparicio, Candela y Fulgencio.
- Misiones: `fv1_sin_novedad`, `fv2_los_cinco_focos`, `fv3_fuego_extinguido` (cadena, con decisión) y `fvs1_arroz_con_leche`, `fvs2_una_sola_canita`.
- Mecánica: la quema. Lo que ya se quemó no se quema dos veces: la primera marca, anaranjada, deja ceniza gris; la segunda, roja, arde en todos lados menos ahí.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: autobomba desbocada, brasero zancudo, cadena de baldes, caldera rinoceronte, cañita voladora, Casa Retama, casco ermitaño, cortina encendida, dálmata de hollín, fosforera rápida, hidrante guardián, manguera suelta, matafuegos hormiguero, olla rebalsada, pájaro hacha, palmatoria insomne, pava silbadora, plancha de brasas, sirena de manivela, toscano olvidado.

## El Colmenar de las Viudas

La miel repite las voces de quienes faltan. Selma investiga los cajones del luto, Elvira captura una voz en la cerería y Nora pide abrir la celda de la Madre Opérculo. Liberar el coro cambia las conversaciones de los cinco vecinos. Flavio busca dos alianzas y Delia intenta recuperar una carcajada.

Doce lugares a 128 metros entre vecinos, desde la prensa y los ahumadores hasta el tendal de velos. Veinte especies con escenas, movimientos y gestos propios y cuarenta ataques. Los vuelos de polen pueden consumir las marcas de miel y algunas celdas sueltan un explorador si nadie las pisa. Siete especies recorren el Valle de Ceniza.

## La Imprenta del Revés

Olga vende el diario de mañana y encuentra su propia detención en la portada. Teo recupera una coma de plomo y Úrsula invierte la plancha para que la fe de erratas llegue a tiempo. Abdón reconoce una casa demolida en los avisos y Odila busca el capítulo que explica de dónde salió el loro.

Doce lugares a 128 metros entre vecinos, con rotativas, puestos de venta, secaderos y dos torres. Cinco vecinos con rutinas y conversaciones que cambian al liberar la portada. Veinte criaturas con escenas y movimientos propios. Sus cuarenta ataques componen líneas de tinta, reservan blancos y giran o invierten el dibujo de la plancha entre golpes. Siete especies aparecen también en la región.

## El Faro de las Ballenas

En el Reino Sumergido una boya imita a una ballena para atraer a sus crías al varadero. Sira reconoce la falsa llamada porque nunca toma aire. Mateo tiene que admitir quién hizo el nudo. Noemí dispone de aceite para guiar un solo paso antes del amanecer. La torre conserva la elección entre tres destellos azules para la cría y luz ámbar fija para el barco.

- La cadena de tres misiones recorre la escucha, el afinador, la mesa de derrotas, la cordelería, la boya, el varadero y el almacén. Raúl busca la última carta de su padre y Ema recupera un botón que señala su casa.
- Doce lugares en cuatro sectores. Veinte especies con escena, movimientos y dos ataques propios por criatura. Las ondas azules hieren en el cruce y las ámbar se anulan entre sí.

## La Cantera de los Violines

En la Cordillera de Cristal, la montaña copia el primer violín de Amalia hasta en los agujeros de carcoma. Roque descubre que los jornaleros del segundo turno son músicos muertos. Hilda sigue sosteniendo el arco para evitar que la orquesta tenga que tocar otra noche. Al final se puede escribir una pausa que les permita volver por voluntad propia o una doble barra que termine la obra.

- Tres misiones encadenadas y dos secundarias. Óscar busca el color del barniz de su padre y Basilia recupera un dedal hecho a medida.
- Doce lugares, entre ellos el frente de extracción, los secaderos, el torno, la prensa, el puente de cuerdas y el foso del Maestro Tallón.
- Veinte criaturas con escenas propias y cuarenta ataques. Las cuerdas golpean con más fuerza en el centro. Las de resina pueden aumentar el daño del segundo golpe según lo que se estire la unión.

## Mañana Mejora
Pueblo de altura de las Cumbres Eternas, bloque de 2 × 2 sectores. La Oficina del Tiempo publica todos los días el mismo parte, «mañana mejora», y el temporal obedece: hace veintitrés años que está clavado en el mismo sitio. Aquel día Lázaro subió con un globo sonda y avisó con la lámpara que no mejoraba; Primitivo recibió la señal, leyó en voz alta lo contrario y nadie salió a buscarlo. El pueblo vive con todo listo para cuando aclare. Al final se decide quién firma el parte de hoy, y ese ya no miente.

- Lugares: la Oficina del Tiempo, la Calle de Mañana, la Terraza de los Instrumentos, la Fiesta de las Seis, la Parada de Mañana, la Casilla del Globo, la Búsqueda que No Salió, el Ojo del Temporal, el Bosque de Pararrayos, los Molinos de Mañana.
- Vecinos: Abril, Primitivo, Nieves, Bonifacio y Serena.
- Misiones: `mm1_buen_tiempo`, `mm2_la_busqueda`, `mm3_el_parte_de_hoy` (cadena, con decisión) y `mms1_treinta_y_nueve_sombrillas`, `mms2_para_cuando_aclare`.
- Mecánica: el pronóstico. Cada golpe avisa con un frente cálido, naranja, y uno frío, azul. Solos no hacen nada: el golpe cae donde se pisan.
- Criaturas nuevas (20), con cuerpo, movimiento y dos ataques propios cada una: altavoz pregonero, anemómetro brincón, barrilito fiel, buzón lleno, carpa desarmada, casilla de persianas, ciempiés pararrayos, cocodrilo acordeón, globo sonda, manga hambrienta, osa estufa, oveja cúmulo, paraguas dado vuelta, pavo almanaque, rana de frasco, reposera mordelona, saltamontes de esquí, temporal clavado (jefe), tero pluviómetro, topo sinfín.

## El Lavadero de Nubes

El palacio pidió cien camisas sin una nube. Gastón entendió que hacían falta cien días despejados. Lila encuentra la firma de la corte en un pañuelo descolorido y Enriqueta sabe cómo rescatar la tormenta que el Planchador Real dejó dentro de un bolsillo. Se puede llenar las cisternas o mandar la lluvia a las huertas. Rodolfo busca los tréboles del mantel de su boda y Melina intenta jubilar una camisa de pescador.

- Tres misiones encadenadas y dos secundarias entre doce lugares. Una pasarela con manteles une el probador del rayo con el tendal de la otra orilla.
- Veinte especies con modelos, movimientos y dos ataques por criatura. La raya blanca en la tela señala el doblez que refleja la posición de quien la pisa.
- La huella incluye los galpones, las calderas, las bateas, la pasarela y el acceso sur.

## Los Hornos de Junco

Magda descubre una huella de su infancia dentro de una jarra recién cocida. Héctor y Gilda ayudan a seguir los moldes desde la barranca hasta el Horno de las Copias. Al final se puede devolver la última cara al río o dejarla en la puerta. Domingo busca el duodécimo pollito y Ximena prepara un farol que su hermano pueda reconocer por el olor.

Doce lugares en cuatro sectores. Veinte especies con escenas y movimientos propios, dos ataques por especie. Las piezas huecas dejan un centro seguro, las porosas lanzan esquirlas y las quebradizas se abren de distinta manera si alguien las pisa. La huella incluye las casas, los hornos, los brocales, dos calles y el acceso sur.

### El Observatorio de la Nieve Roja

Elva encuentra polvo de cobre dentro de un cajón cerrado. Sixto sabe de dónde salió y la guardiana Ilda todavía recuerda la clave para contestar la última señal de su hermana. Edmundo quiere rescatar una cuerda de las tejedoras y Silvina busca al primer huésped que se anime a usar la taza de su padre.

Doce lugares, cinco misiones y veinte especies con cuarenta ataques. En los círculos dobles el centro queda a salvo. El telescopio señala el observatorio en ambos mapas.
