# 00 · Reglas para quien toque el repo

- Repo: `/home/claude/abyss` (raíz = proyecto Godot 4.8). Requisitos: `docs/GDD.md` + `docs/idea_original.txt`.
- API EXACTA del motor: `/home/claude/tools/docs48/doc/classes/*.xml` y `/home/claude/tools/docs48/modules/*/doc_classes/*.xml`. Ante la duda, grep ahí. No inventes propiedades.
- GDScript 100 % tipado, tabs, `class_name` en todo script reutilizable. Código en inglés; IDs de contenido y TODO texto visible en español rioplatense (vos). Sin addons, sin red, sin telemetría externa.
- Mínimo código que resuelve todo el pedido. Sin capas "por las dudas". Comentario solo para el porqué. Atajo con límite conocido: `# shortcut: <límite>, <cuándo mejorarlo>`.
- Tocá SOLO tus archivos. ¿Necesitás cambio en un contrato ajeno? No lo edites: anotalo en tu informe en "PEDIDOS".
- Los contratos de `docs/arq/01..04` mandan: nombres, firmas, rutas, señales. Agregar está bien; renombrar no.
- CPU compartida (2 núcleos, 7 GB). Todo proceso pesado (Blender, bakes, gcc largo) va con `flock /tmp/pesado.lock nice -n 5 …`. Godot SIEMPRE por el wrapper `tools/gd` (maneja locks):
  - `tools/gd import` importa assets (exclusivo).
  - `tools/gd run <args>` corre headless (`tools/gd run -s res://tests/run.gd`).
  - `tools/gd shot <escena.tscn> <salida.png> [frames] [WxH]` captura con render real (Forward+ por software, ~1 fps: usá pocos frames).
  - `tools/gd check` parsea todos los scripts y falla si hay errores.
- La CPU es el cuello de botella: mientras iterás corré solo TU prueba (`tools/gd run -s res://tests/run.gd -- magic`), capturas de ≤12 cuadros a 960x540, y previews de Blender ≤48 muestras y ≤1000 px. La batería completa, una vez al final.
- Nada está terminado sin evidencia: test que pasa o captura mirada con Read. Mirá tus capturas con ojo crítico y corregí (máx. 4 vueltas por asset).
- Commits: solo tus rutas (`git add <rutas>`; nunca `-A`), mensaje corto en español, sin Co-Authored-By. Si hay lock de git, reintentá.
- Informe final: máx. 15 líneas en español: hecho / evidencia (rutas) / falta / PEDIDOS. Sin pegar código.
