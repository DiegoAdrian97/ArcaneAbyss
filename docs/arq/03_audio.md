# 03 · Audio

Todo sintetizado por nosotros (`tools/audio/`, Python + numpy/scipy; música con FluidSynth + soundfont de licencia MIT). SFX: WAV 16-bit 44.1 kHz mono en `assets/audio/sfx/`; ambientes y música: OGG estéreo en loop perfecto en `assets/audio/amb/` y `assets/audio/musica/`. Normalizar pico −3 dBFS; volumen parejo entre familias. Oscuro, orgánico, con cuerpo: capas (transitorio + cuerpo + cola con reverb), nunca un seno pelado.

SFX (`_1.._3/4` = variantes):
`paso_{tierra,piedra,madera,nieve,agua}_1..4 salto aterrizaje esquiva`
`espada_swing_1..3 espada_impacto_1..3 impacto_piedra_1..2 impacto_metal_1..2 bloqueo_1..2 parada_perfecta arco_tensar arco_disparo_1..2 flecha_impacto rotura_arma`
`lanzar_<elem> impacto_<elem>_1..2 bucle_<elem>` para los 6 elementos (timbre propio: rugido / cristal / chasquido / susurro grave invertido / campana armónica / sub-bajo que cae) `escudo_on escudo_golpe escudo_rompe sin_mana enfriamiento_listo`
`congelar romper_hielo trueno_1..3 meteorito_caida meteorito_impacto transformacion dragon_rugido dragon_aleteo tormenta_bucle`
Enemigos (`_idle _alerta _ataque _dolor _muerte`): `acechador guardian hechicero invocador espectro esbirro custodio madre_ecos coloso inquisidor arcanista`
Señales de ataque: `aviso_fuerte aviso_area aviso_proyectil`
`ui_mover ui_aceptar ui_cancelar ui_abrir ui_cerrar ui_equipar ui_error ui_pagina nivel_subida mision_nueva mision_completa mision_paso oro_1..2 recoger recoger_raro botin_legendario botin_mitico fabricar_martillo fabricar_magia desmontar runa_nueva hechizo_descubierto santuario_descanso santuario_activar portal_abrir portal_bucle cofre_abrir puerta_piedra reja_sube palanca romper_urna talar picar construir_colocar construir_quitar reparar pocion corazon_bajo`
Ambientes (≥ 40 s): `bosque_dia bosque_noche aldea pantano montana ciudad cripta abismo caverna lluvia viento tormenta fuego rio forja taberna`
Música (loop; `_explora` y `_combate` misma duración/tempo para fundir capas): `menu aldea valle_{explora,combate} pantano_{explora,combate} montana_{explora,combate} ciudad_{explora,combate} cripta_{explora,combate} abismo_{explora,combate} jefe_custodio jefe jefe_final epilogo` + cortinas `victoria derrota descubrimiento`
Buses: `Master > Musica, Ambiente, SFX (> Mundo 3D, UI), Voces`. Volúmenes independientes. Reverb por zona (exterior/cueva/cripta).
