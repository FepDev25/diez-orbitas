# Diez Órbitas — estado de la campaña jugable

## Ejecución y alcance

`godot --path animaciones` abre el menú. **Comenzar** inicia la apertura en la Tierra, la Oficina y la secuencia de diez contratos; después de Mímesis se regresa a la Oficina y se cierra en una pantalla final. La campaña vive en memoria: cerrar el juego descarta el progreso. **M** silencia o reactiva el audio provisional durante la sesión.

La campaña se ha completado de principio a fin mediante eventos de teclado, tanto a velocidad normal como con FPS fijo, sin preparar posiciones, salud, relojes ni señales. El conductor consulta estados para decidir cuándo actuar; no sustituye una partida ni una valoración humana. Los viajes 2–10 tienen ida propia y regresan mediante la maniobra de hangar, sin viaje de regreso jugable.

| Contrato | Contenido jugable y límites |
|---|---|
| Ferruna | Oficina, viaje, Dorna, mina, ascensor, depósito, perforadora, captura y carga; vertical de referencia aprobado. |
| Helíade | Interruptores, lanzas, pórtico solar, guardianes y coloso; ala opcional de servicio. |
| Nocturna | Luz y sombra, consola y haz móvil, encuentros y Véspera con foco. |
| Cineria | Foso, vigas, muralla elevada, mensajera, mercenarios y confrontación con Caldor; pago retenido. |
| Neotera | Puertas, cinta, dron, consola, Vox y tramo posterior hasta el lector biométrico. |
| Brevía | Persecución de Miro, credencial o panel alternativo, custodio y archivo. |
| Dominio Áureo | Cámaras y alarma, acceso recuperable, guardias, Hadrik y huida de Lía. |
| Tierra Silente | Refugio, metro y torre; coberturas, tramos frágiles, enemigos, Vorrek y suministros. |
| Última Brasa | Estación, desierto y depósito; viento resistible, reserva opcional, enemigos, Krann y carta. |
| Mímesis | Sendero y ruinas, centinelas, sala de reflejos, lector contra Veyr, Iril y publicación de pruebas. El rescate de Rusk se narra. |

Los resultados y pistas se conservan entre contratos durante la sesión. La Oficina recupera la salud entre misiones. R reinicia el nivel actual y conserva los contratos anteriores; en Ferruna S4 también reinicia captura y cargamento. G/Esc no abandona silenciosamente una campaña activa hacia la galería.

## Verificación

- `godot --headless --path animaciones --script res://tests/recorrido_campana_real.gd`: apertura → 1–10 → epílogo → menú, código 0 a velocidad normal. También se ejecutó con `--fixed-fps 60`.
- `godot --headless --fixed-fps 60 --path animaciones --script res://tests/validar_integracion_campana.gd`: 42 comprobaciones, sin fallos; las señales de resolución se simulan en esa prueba aislada.
- Salas de Ferruna: S1 34, S2 28, S3 25 y S4 32 comprobaciones; combate S1 24 y resolución 23, sin fallos. También pasaron viaje de ida y vuelta, aterrizaje, hangar, diálogos, miradas, encuentros, orientación y controles.
- Helíade/Nocturna: 25 comprobaciones de módulo y 8 de extremos, más recorridos de teclado y pruebas de luz, rayo, palanca y ala opcional. Brevía/Dominio: estados, amenaza, persecución, credencial, alarma y recorridos de teclado. Tierra Silente/Última Brasa: estados, cobertura, viento, puente, reserva y recorridos de teclado. Mímesis: 36 comprobaciones de estado, 21 de extremos, lector, reflejos, centinelas y recorrido de teclado.
- La galería pasó la regresión de 43 animaciones, 191 cuadros, 16 objetos y 32 páginas. El audio se comprobó en Godot gráfico; las pruebas headless omiten su reproducción.

Algunas pruebas aisladas preparan posición o tiempo para examinar límites; sus archivos lo indican. Las capturas de inspección artística también pueden preparar posiciones. La prueba integral es la evidencia de continuidad sin esas preparaciones.

## Pendiente de valoración y trabajo

Los fondos, props y sprites de los mundos 2–10 son originales y cuentan con fuentes Pixelorama o generadores reproducibles, según sus README. Se han revisado capturas en Godot, pero **no tienen aprobación artística del propietario**. Varios personajes y animaciones siguen siendo más simples que Nico y Ferruna; el acabado visual y la profundidad de todos los destinos requieren revisión y pueden necesitar trabajo adicional. El audio es provisional, con una sola música compartida y sin mezcla por mundo. No hay guardado persistente, exportación, voces ni regreso espacial jugable para 2–10. El balance, sensación de controles y lectura de algunos encuentros necesitan una partida humana.
