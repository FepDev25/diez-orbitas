# Cineria y Neotera: prototipos independientes

Ejecutar desde la raíz:

```sh
godot --path animaciones --scene res://scenes/cineria_mvp.tscn
godot --path animaciones --scene res://scenes/neotera_mvp.tscn
godot --headless --path animaciones --script res://tests/validar_cineria_neotera_mvp.gd
godot --headless --path animaciones --script res://tests/recorrido_cineria_neotera.gd
```

Flechas izquierda/derecha mueven, arriba salta, abajo protege brevemente, A dispara, S corre, D interactúa/avanza diálogo y R reinicia. En Cineria, D junto a la mensajera da su testimonio; dos mercenarios se protegen fuera de la apertura dorada. En Neotera, D junto a Omi-4 habilita la primera compuerta; la segunda alterna abierta/cerrada cada dos segundos, la cinta empuja y el dron hace daño por contacto. Derrota al enemigo cuando su barra esté dorada; al llegar al jefe, dispara también durante su apertura dorada. Tras los tres impactos y el diálogo, D junto al jefe resuelve el contrato. No existe guardado.

## Interfaz para integrar

Cada escena es autónoma y no modifica el flujo actual. Instanciar `res://scenes/cineria_mvp.tscn` o `res://scenes/neotera_mvp.tscn`; no requiere argumentos. La raíz emite una sola vez `completed(result: Dictionary)` al interactuar tras el combate. El receptor decide transición y persistencia: la escena no cambia de nivel automáticamente. `result` también queda disponible en la raíz.

- Cineria: `{world: "cineria", caldor_escaped: true, payment_withheld: true, three_cuts_clue: true}`.
- Neotera: `{world: "neotera", vox_captured: true, service_restored: true, biometric_reader: true}`.

El resultado ocurre antes de terminar los últimos diálogos, por lo que el integrador debe esperar si quiere mostrarlos antes de salir. R reinicia la escena y borra el resultado local.

## Limitaciones importantes

Son prototipos, no niveles completos ni aprobados. Dos fondos originales 320×180 y una lámina de seis personajes estáticos 32×48 se dibujaron en Pixelorama: fuentes editables de **una sola capa** `art/cineria_neotera/*.pxo` y PNG en `animaciones/assets/cineria_neotera/`. Los personajes son bocetos V0 sin animaciones ni aprobación artística; no tienen la calidad de los recursos de Ferruna. Los fondos se repiten tres veces.

En Cineria, un hueco de 120 px requiere usar las tres vigas unidireccionales; caer devuelve a Nico al borde y puede quitar salud. Dos mercenarios patrullan dentro de límites y muestran aviso naranja antes del ataque, azul durante protección y dorado en apertura. El ataque de espada es una zona temporal dibujada, no una animación ni hitbox de arma. Neotera tiene cinta, dron con desplazamiento acotado y aviso previo, y puerta temporizada con límite por posición, no física. Vox salta siguiendo una trayectoria que también afecta su zona de contacto y origen de las ráfagas; no tiene animación de exoesqueleto ni colisión física de cuerpo completo. Las colisiones y patrones no alcanzan aún el detalle de Ferruna. No hay torretas, viajes, campaña, persistencia, entrega/pago real, audio ni integración del lector con el final. Se reutilizan la escena y sprites canónicos de Nico sin modificarlos.

La prueba `validar_cineria_neotera_mvp.gd` combina teclado al principio con posiciones y reloj preparados para comprobar estados aislados. Además, **`recorrido_cineria_neotera.gd` completa ambas escenas desde su inicio hasta la resolución exclusivamente mediante eventos de teclado**, sin cambiar posición, salud, reloj ni estados de combate. El conductor observa posición, diálogo y estado para decidir qué teclas pulsar; no es una partida humana. Usa el reloj y la física normales: en Godot 4.7.2 headless, Cineria tardó 21,2 s y Neotera 17,9 s, ambas con tres puntos de vida y el resultado esperado. Cineria habla con la mensajera, vence a ambos mercenarios, sube a las tres vigas y resuelve con Caldor; Neotera activa a Omi-4, atraviesa la compuerta temporizada, vence guardia/dron y resuelve con Vox. El primer intento detectó que el diálogo del jefe detiene el movimiento; el conductor se corrigió para avanzarlo con D.

La misma prueba se ejecutó también con render OpenGL y completó ambas misiones. Capturas de las arenas al entrar en el combate: [`cineria_jefe_recorrido.png`](evidencias/cineria-neotera/cineria_jefe_recorrido.png) y [`neotera_jefe_recorrido.png`](evidencias/cineria-neotera/neotera_jefe_recorrido.png). No se observaron bloqueos en esa ruta. No prueban todos los ataques o combinaciones: el conductor dispara desde una posición segura, por lo que la dificultad, las hitboxes, el arte y la sensación todavía requieren revisión humana. `tests/captura_cineria_neotera.gd` captura adicionalmente los inicios en `/tmp/opencode/`; esa revisión llevó a mejorar el contraste del diálogo.

### Propuesta visual de Vox

El exoesqueleto propuesto conserva la cara, el anclaje y el tamaño de 32×48 del sprite previo; añade blindaje lateral y un núcleo con pulso de cuatro cuadros a 6 FPS. `art/cineria_neotera/propuestas/crear_vox.py` reproduce el atlas desde el PNG previo sin modificarlo. No hay cambios de colisiones, patrones ni controles. [Captura Godot](evidencias/cineria-neotera/vox_exoesqueleto.png) con posición preparada; propuesta pendiente de valoración artística del propietario, sin fuente Pixelorama nueva.

### Propuesta de entornos

Los fondos integrados son propuestas originales reproducibles con `art/cineria_neotera/propuestas/crear_entornos.py`: ceniza, ruinas y montañas para Cineria; ciudad industrial, tuberías y pasarela lejana para Neotera. Cada PNG opaco mide 320×180 y se repite como los anteriores; no altera plataformas ni colisiones. Los PNG y proyectos Pixelorama anteriores se conservan. [Cineria](evidencias/cineria-neotera/cineria_entorno_v1.png) y [Neotera](evidencias/cineria-neotera/neotera_entorno_v1.png) son capturas Godot con posición preparada, pendientes de valoración artística del propietario.

### Propuesta de elenco de Cineria

La mensajera, los mercenarios y Caldor cuentan con siluetas originales de 32×48 y un gesto de reposo de cuatro cuadros a 6 FPS. El atlas `elenco_cineria_v1.png` se reproduce con `art/cineria_neotera/propuestas/crear_elenco_cineria.py`; conserva pies y anclaje entre cuadros. Es arte generado por código, no fuente Pixelorama; el atlas y proyectos anteriores permanecen intactos. Las [capturas de mensajera y mercenario](evidencias/cineria-neotera/cineria_elenco_v1.png) y [Caldor](evidencias/cineria-neotera/cineria_caldor_v1.png) usan posiciones preparadas. Diseño y movimiento pendientes de aprobación artística; no hay animaciones específicas de ataque ni cambios de combate.

### Estación de seguridad de Neotera

Tras el dron hay una consola y una compuerta física que bloquea el acceso al control central. Omi-4 explica la secuencia; el HUD indica si falta desactivar el dron o pulsar D, y la consola cambia de color al liberarse. La interacción exige proximidad horizontal y vertical. R reinicia la estación, conservando el viaje y las pistas anteriores cuando la escena se juega desde el anfitrión; no hay guardado de campaña. La [captura de la consola](evidencias/cineria-neotera/neotera_consola.png) usa posición y dron preparados.

`validar_consola_neotera.gd` verifica bloqueo y proximidad; `validar_reinicio_neotera.gd` comprueba el reinicio en anfitrión con estado preparado. `recorrido_cineria_neotera.gd` supera la estación y termina ambos mundos con teclado sin preparar posiciones ni adelantar relojes. La estación y su señalización esperan revisión humana.

### Brasero de Cineria en Pixelorama

Se añadió un brasero decorativo de 32×40 en dos lugares de Cineria, detrás de los actores y sin colisión. La fuente `art/cineria_neotera/objetos/brasero_v1.pxo` contiene tres capas editables (pedestal, llama y herrajes); se reabrió en Pixelorama y su PNG reexportado coincidió píxel a píxel con el integrado. Alfa limpio, sin píxeles aislados ni huecos según Pixelorama. [Captura Godot](evidencias/cineria-neotera/cineria_brasero_v1.png) con posición preparada; la calidad artística queda pendiente de aprobación del propietario.

### Refrigerador industrial de Neotera en Pixelorama

Se añadió un refrigerador decorativo de 32×40 detrás de los actores, en dos puntos, sin colisión ni interacción. La fuente `art/cineria_neotera/objetos/refrigerador_v1.pxo` conserva tres capas editables (chasis, tuberías y reflejos); se reabrió y exportó a PNG idéntico al integrado. Pixelorama no detectó huecos ni píxeles aislados. [Captura Godot](evidencias/cineria-neotera/neotera_refrigerador_v1.png) con posición preparada; calidad pendiente de aprobación artística.

### Omi-4 y dron: revisión V1

`animaciones/tools/dibujar_omi_dron.py` (Pillow) genera dos spritesheets originales de 4 celdas de 32×48: Omi-4 con visor y luz de estado a 4 FPS; dron aéreo con rotor y óptica a 6 FPS. Las celdas comparten anclaje inferior; el movimiento es sutil. Son propuestas editables mediante el script, sin fuente Pixelorama ni aprobación artística. El atlas V0 y su `.pxo` se conservan; el otro enemigo de suelo sigue usando V0. No se cambiaron alcance, salud ni colisiones. `tests/captura_omi_dron.gd` prepara posiciones para inspección visual; no es un recorrido jugable.

### Cineria — fondo V2 por planos

Tres capas originales de cielo/cumbres, fortaleza erosionada y estandartes/escombros añaden profundidad con desplazamientos enteros vinculados a la cámara. Fuentes y pruebas en [`art/cineria_neotera/fondos_v2/`](../../art/cineria_neotera/fondos_v2/README.md); fondos anteriores y geometría conservados. Capturas en Godot inspeccionadas con posiciones preparadas. La propuesta no tiene fuente Pixelorama ni aprobación artística y sigue pendiente de valoración humana.

### Neotera — fondo V2 por planos

Tres capas originales de distrito, naves industriales y cableado/brazos decorativos añaden profundidad con desplazamiento entero vinculado a cámara. Fuentes y comprobaciones en [`art/cineria_neotera/fondos_neotera_v2/`](../../art/cineria_neotera/fondos_neotera_v2/README.md); fondos anteriores y geometría conservados. Capturas Godot de tres posiciones preparadas revisadas. La propuesta no tiene fuentes Pixelorama ni aprobación artística; brazos de fondo no son enemigos ni obstáculos.

### Cineria — viga inestable

La viga central agrietada avisa al permanecer sobre ella: tras 0,6 s cambia de color y el HUD indica saltar; a 1,2 s cede y se recompone 2,5 s después. Saltar o abandonar la viga antes de caer reinicia su esfuerzo. Una caída usa la recuperación de apoyo y daño ya existentes, sin modificar a Caldor ni el resultado. La mecánica y su ritmo necesitan valoración humana.

`godot --headless --fixed-fps 60 --path animaciones --script res://tests/validar_viga_cineria.gd` prepara a Nico sobre la viga y verifica aviso, caída, reposición y recuperación. El recorrido por teclado de `tests/recorrido_cineria_neotera.gd` atraviesa las plataformas sin preparación en tiempo real; el recorrido de campaña también cruzó Cineria sin preparar posiciones. La captura del aviso se tomó con posición preparada.

### Cineria — acceso elevado de muralla

Tras el cruce de vigas, dos plataformas nuevas conducen a una palanca elevada: D a su altura abre el paso al patio de Caldor. El HUD indica el objetivo; la sección está sobre suelo sólido, de modo que fallar el salto devuelve a Nico al mismo tramo y permite reintentar. El estado de la palanca dura hasta reiniciar el nivel. No modifica los recursos existentes, el combate final ni Ferruna; su acabado visual y sensación requieren valoración humana.

`tests/validar_muralla_cineria.gd` prepara posiciones y verifica bloqueo físico, imposibilidad de activar desde el suelo y apertura desde la plataforma. Los recorridos `tests/recorrido_cineria_neotera.gd` y `tests/recorrido_campana_real.gd` suben y usan la palanca mediante teclado sin recolocar a Nico; el primero usa tiempo real. Captura de la zona tomada con posición preparada.

### Neotera — captura y tramo de control

Tras derrotar el exoesqueleto, D cerca de Vox confirma su detención y abre el paso. Un tramo adicional de 320 px conduce al control central: una cinta empuja hacia atrás y un pulso de suelo pasa por reposo, aviso dorado y fase roja dañina que puede saltarse o esperarse. D junto al control restaura el servicio y recupera el lector; no se puede completar antes de detener a Vox. Las reglas de Caldor y los recursos anteriores se conservan.

`tests/validar_tramo_neotera.gd` prepara posiciones para verificar barrera, orden y proximidad, pulso en suelo y salto. `tests/validar_reinicio_neotera.gd` comprueba con R desde el anfitrión que se reinicia Neotera sin borrar el resultado previo de Cineria. Los recorridos con teclado de `tests/recorrido_cineria_neotera.gd` (tiempo real) y `tests/recorrido_campana_real.gd` completan el tramo sin preparar posiciones. La apariencia y el equilibrio del tramo siguen pendientes de valoración humana; no hay animación propia de captura.
