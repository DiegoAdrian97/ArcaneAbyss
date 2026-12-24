# 06 · Ganchos legendarios

Se usan desde `data/legendary/*.tres`: `flags = [&"leg_..."]` (uno o varios). Cada parámetro se puede cambiar con `stats`
usando la clave `<flag>_<param>` (ej. `stats = {&"leg_nova_muerte_radio": 6.0}`); si no está, vale el default.
Todos los números de abajo son los default. "dano" = múltiplo de la potencia base del portador (25 × (1+poder_magico/100)).
No hay flags nuevos sin código: si necesitás otro, pedilo.

## Magia (`src/magic/legendary_hooks.gd`)
| flag | efecto | params |
|---|---|---|
| `leg_rayo_extra` | cada Nº rayo encadena un objetivo más (Guantes de la Tormenta) | cada=3, saltos=1 |
| `leg_proyectiles_atraen` | los proyectiles atraen enemigos antes del impacto (Bastón del Vacío) | radio=4, fuerza=6 |
| `leg_proyectil_divide` | al impactar, el proyectil se parte en esquirlas | n=3, dano=0.35 |
| `leg_perforante` | los proyectiles atraviesan N enemigos más | n=2 |
| `leg_proyectil_gratis` | cada Nº proyectil no cuesta maná | cada=4 |
| `leg_fuego_libre` | con poca vida, el fuego es gratis | vida=35 (%) |
| `leg_rotacion` | +por % de daño por cada elemento distinto seguido (repetir reinicia) | por=8, max=5 |
| `leg_fuego_hielo` | alternar fuego y hielo da +bono % | bono=35 |
| `leg_cadena_malditos` | las cadenas no pierden daño al saltar a malditos | |
| `leg_explosion_mayor` | explosiones más grandes | radio_pct=50 |
| `leg_nova_gemela` | las novas (área+explosión) estallan dos veces | dano=0.5 |
| `leg_escudo_nova` | lanzar un escudo suelta una nova | radio=4, dano=1.2 |
| `leg_zona_errante` | las zonas persiguen lento a los enemigos | vel=1.5 |
| `leg_nova_muerte` | al matar, nova del elemento del golpe | radio=4, dano=0.8, cd=0.5 |
| `leg_singularidad` | al matar, singularidad que atrae | radio=5, fuerza=9, seg=1.5, cd=4 |
| `leg_legion_inestable` | +1 ánima máxima; las ánimas explotan al morir o expirar | extra=1, radio=3.5, dano=1.5 |
| `leg_anima_critico` | los críticos de hechizo pueden invocar un ánima | prob=35, cd=2 |
| `leg_mana_critico` | los críticos devuelven maná | mana=6 |
| `leg_senuelo` | al esquivar dejás un señuelo que aguanta golpes | seg=3, cd=6 |
| `leg_parpadeo` | la esquiva te teletransporta más lejos | m=5, cd=3 |
| `leg_estela_escarcha` | al moverte dejás escarcha que enfría | cada=1.6 (m), seg=2.5 |
| `leg_espinas_quieto` | quieto, un aura de espinas daña alrededor | espera=1.5, radio=3, dano=0.4 |
| `leg_salvar_muerte` | un golpe letal te salva, curás y repelés | vida=30 (%), cd=90 |
| `leg_reflejo_escudo` | con escudo activo, devolvés proyectiles | |
| `leg_parada_llama` | la parada perfecta suelta una llamarada | radio=4.5, dano=2 |
| `leg_flechas_vuelven` | las flechas que impactan vuelven como espectro y pegan de nuevo | dano=1 |
| `leg_tajo_ignio` | cada tercer golpe de espada lanza una ola de fuego | cada=3, dano=1.2 |

## Míticos (con desventaja)
| flag | efecto | desventaja |
|---|---|---|
| `leg_mit_sobrecarga` | hechizos +60 % (`bono`=60) | cada lanzamiento cuesta 5 % de vida máx. (`vida`=5) |
| `leg_mit_eco` | cada hechizo (no escudo) se repite solo | recargas ×1.6 (`recarga`=1.6) |
| `leg_mit_hambre` | matar deja singularidad y devuelve 25 maná (`mana`=25) | hechizos cuestan ×1.6 (`costo`=1.6) |
| `leg_mit_invierno` | todo hechizo enfría (`frio`=30) | el fuego hace −50 % (`fuego`=50) |
| `leg_mit_legion` | +3 ánimas máx. y ánimas +50 % (`extra`=3, `bono`=50) | tus hechizos directos −30 % (`malus`=30) |

## Ya resueltos en `CombatResolver` (usables igual)
`onda_invierno` (Anillo del Invierno) · `pira_contagiosa` · `sobrecarga_estatica` · `cosecha_sombria` · `ultimo_aliento` ·
`furia_baja_vida` · `verdugo` · `sifon_escudo` · `parada_explosiva` · `golpe_runico`
