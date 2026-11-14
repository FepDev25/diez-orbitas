# Misiones 6 y 7 — prototipos autónomos

Ejecutar desde la raíz del repositorio:

```sh
godot --path animaciones --scene res://misiones_06_07/brevia.tscn
godot --path animaciones --scene res://misiones_06_07/dominio_aureo.tscn
godot --headless --path animaciones --script res://misiones_06_07/prueba.gd
```

Flechas izquierda/derecha: caminar; arriba: saltar; S: correr; A: disparar; D: hablar/avanzar diálogo/interactuar; R: reiniciar. Esquivar saltando el pulso bajo del jefe. Indicador azul: protegido; dorado: vulnerable. Brevía: puertas temporizadas y custodio; Dominio: cámara, alarma y mariscal.

## Integración

Cada escena es independiente y no recibe estado. Emiten `mission_completed(result: Dictionary)` al ejecutar la interacción final; el resultado también permanece en la propiedad `result`. Brevía: `mission=6`, `completed`, `miro_captured`, `records_returned`. Dominio: `mission=7`, `completed`, `lia_escaped`, `evidence_copied`, `delivery_refused`. Todos los indicadores son booleanos. Ninguna escena cambia automáticamente, guarda progreso, entrega pagos ni conecta el hub; corresponde al integrador escuchar la señal y elegir la transición. R reinicia la escena y su estado local.

## Limitaciones deliberadas

Arte geométrico provisional programático, no fuentes Pixelorama ni diseños aprobados; reutiliza SpriteFrames de Nico sin modificarlos. Recorridos planos sin plataformas físicas, con cámara horizontal. La persecución de Miro está representada por el recorrido hasta el archivo y diálogo, no por un personaje que huye visiblemente. El guardia es estacionario y la alarma lo activa; no hay IA de persecución ni sigilo complejo. El jefe es una silueta provisional con un solo ataque bajo y ventanas de vulnerabilidad; no reproduce todavía un escudo móvil ni ráfagas visuales diferenciadas. Los secundarios se representan mediante diálogo, no sprites. No hay escenas de viaje, guardado ni pruebas de una campaña completa. Estos prototipos no sustituyen la revisión humana ni constituyen arte final.
