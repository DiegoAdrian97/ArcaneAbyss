# Créditos

## Audio
- Efectos y ambientes: sintetizados desde cero por el proyecto (`python3 tools/audio/gen.py`); no usan grabaciones de terceros.
- Música: composiciones originales del proyecto, interpretadas con **FluidSynth** (LGPL-2.1, solo como herramienta de render; no se distribuye) y el soundfont **MuseScore_General** (licencia MIT; partes de dominio público / CC0). Basado en FluidR3 © 2000-2002, 2008 Frank Wen; versión mono © 2014-2017 Michael Cowgill; adaptación © 2018-2021 S. Christian Collins. Muestras adicionales: Versilian Studios (CC0). Texto completo: `/usr/share/doc/musescore-general-soundfont/copyright`.

### Licencia MIT del soundfont
Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED.

## Texturas fotográficas (CC0 1.0, dominio público)
La superficie de los juegos de `assets/textures/pbr/` sale de escaneos CC0 combinados con las formas procedurales propias (`python3 tools/arte/texturas/fotos.py`).
- **Poly Haven** (https://polyhaven.com): rock_05, sandstone_cracks, forrest_ground_03, aerial_grass_rock, mossy_rock, bark_brown_02, brown_planks_04.
- **ambientCG** (https://ambientcg.com): Wood027, Fabric026, Metal009, Snow003, Snow004.
- **Cuero**: brown_leather de Poly Haven (Rob Tuytel, CC0), tomado del paquete fitout-assets (`fabric.leather`).

## Captura de movimiento
Las poses del jugador al andar (`assets/anim/pasos.res`) y los gestos de los vecinos salen de la **CMU Graphics Lab Motion Capture Database** (http://mocap.cs.cmu.edu, uso libre; financiada por NSF EIA-0196217), conversión BVH de B. Hahne.
