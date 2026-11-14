# Misiones 6 y 7 — prototipos autónomos

Ejecutar desde la raíz del repositorio:

```sh
godot --path animaciones --scene res://misiones_06_07/brevia.tscn
godot --path animaciones --scene res://misiones_06_07/dominio_aureo.tscn
godot --headless --path animaciones --script res://misiones_06_07/prueba.gd
godot --path animaciones --script res://misiones_06_07/prueba_teclado.gd
```

Flechas izquierda/derecha: caminar; arriba: saltar; S: correr; A: disparar; D: hablar/avanzar diálogo/interactuar; R: reiniciar. Esquivar saltando los disparos bajos del jefe. Indicador azul: protegido; dorado: vulnerable. Brevía: puertas temporizadas y custodio; Dominio: cámaras, alarma, dos guardias y mariscal.

## Integración

Cada escena es independiente y no recibe estado. Emiten `mission_completed(result: Dictionary)` al ejecutar la interacción final; el resultado también permanece en la propiedad `result`. Brevía: `mission=6`, `completed`, `miro_captured`, `records_returned`. Dominio: `mission=7`, `completed`, `lia_escaped`, `evidence_copied`, `delivery_refused`. Todos los indicadores son booleanos. Ninguna escena cambia automáticamente, guarda progreso, entrega pagos ni conecta el hub; corresponde al integrador escuchar la señal y elegir la transición. R reinicia la escena y su estado local.

## Limitaciones deliberadas

`personajes.pxo` es una fuente Pixelorama de una capa con siete diseños originales estáticos; `personajes.png` es idéntico al contenido RGBA de esa capa. `crear_personajes.py` generó el borrador inicial, no una reproducción exacta de la versión guardada. Se reutilizan los SpriteFrames de Nico sin modificarlos. **El fondo, puertas, proyectiles y plataformas siguen siendo geometría provisional**; los personajes son muy esquemáticos comparados con Nico y ningún diseño nuevo tiene aprobación humana. No constituye todavía la identidad visual solicitada.

Hay plataformas físicas unidireccionales y suelo con `CharacterBody2D`. La huida visible de Miro es una aproximación que sigue al jugador, sin ruta de IA ni animación. Sela, Lía y el operador son sprites estáticos. El custodio y los dos guardias son básicos; las cámaras disparan una alerta global persistente y los guardias persiguen en rangos acotados. Hadrik muestra un escudo oscilante con protección temporizada y dispara tres proyectiles bajos; no existe física de escudo, ni rutas de alcantarilla/archivo diferenciadas. No hay escenas de viaje ni guardado. La resolución es un estado local y diálogo, no integración de campaña.

La prueba gráfica `prueba_teclado.gd` inyecta eventos de teclado desde el inicio hasta la resolución de ambos niveles, sin recolocar a Nico, y verifica aterrizar sobre una plataforma; usa el estado de la escena para decidir cuándo pulsar. Captura `/tmp/opencode/mision_0.png` y `mision_1.png`: se revisaron visualmente, muestran el recorrido pero no cada jefe ni cada momento narrativo. No sustituye una partida humana ni verifica las diez misiones. En esta ejecución el intento de usar Godot MCP quedó sin confirmar; la prueba gráfica se ejecutó directamente en Godot. Pendiente revisión y aprobación humana de jugabilidad y arte.
