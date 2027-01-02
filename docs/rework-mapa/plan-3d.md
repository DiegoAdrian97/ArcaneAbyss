# Mapa 3D de Arcane Abyss

## Punto de reanudación

[PR #17](https://github.com/DiegoAdrian97/ArcaneAbyss/pull/17) integrada. La primera entrega habilita el relieve en la vista de desarrollo. Se mantiene el mapa 2D en partidas normales hasta completar la niebla y la interacción.

## Checklist de implementación

- [x] A · 1–5. Mundo aislado, datos de altura, malla a cinco resoluciones, vista satelital y cámara. La captura limpia se integra con el generador de E.
- [ ] B · 6–9. Máscaras por personaje, niebla, agua, vista submarina y capas elevadas.
- [ ] C · 10–13. Edificios, vegetación, caminos, puentes e iluminación.
- [ ] D · 14–15. Marcadores, misiones, cooperativo, selección y viaje. Habilitar el cambio de vista al jugador.
- [ ] E · 16–18. Presupuestos, detalle incremental, captura limpia, herramientas de desarrollo.
- [ ] F · 19–21. Pruebas de integración, paquete y reglas de mantenimiento.

Cada casilla registra implementación en esta revisión. Para confirmar integración, revisar la PR y la ejecución de Pruebas del commit de main. Si hay un fallo, corregirlo antes de continuar. No iniciar zonas mientras quede una entrega en curso.

## Comprobaciones que necesitan hardware gráfico

- [ ] Capturar el terreno limpio y contrastar el mapa con el mundo a tres escalas.
- [ ] Recorrer costas, desniveles y límites de niebla en ángulo bajo. Verificar las dos capas y las salas.
- [ ] Probar dos jugadores, cambios de ranura y viajes. Comprobar que ninguna herramienta de prueba se active en la exportación.
- [ ] Medir apertura, memoria, FPS y cierre en GTX 1650 SUPER. Objetivos iniciales de 60 FPS, apertura inferior a 1 s y menos de 500 MB adicionales de RAM y de VRAM.
- [ ] Instalar en un perfil limpio y probar el PCK sin capturas locales.
