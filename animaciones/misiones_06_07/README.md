# Misiones 6 y 7 — prototipos autónomos

Ejecutar desde la raíz del repositorio:

```sh
godot --path animaciones --scene res://misiones_06_07/brevia.tscn
godot --path animaciones --scene res://misiones_06_07/dominio_aureo.tscn
godot --headless --path animaciones --script res://misiones_06_07/prueba.gd
godot --headless --path animaciones --script res://misiones_06_07/prueba_amenaza.gd
godot --path animaciones --script res://misiones_06_07/prueba_teclado.gd
```

Flechas izquierda/derecha: caminar; arriba: saltar; S: correr; A: disparar; D: hablar/avanzar diálogo/interactuar; R: reiniciar. Esquivar saltando los disparos bajos del jefe. Indicador azul: protegido; dorado: vulnerable. Brevía: puertas temporizadas y custodio; Dominio: cámaras, alarma, dos guardias y mariscal.

## Auditoría de combate (2026-11-14)

La perforadora de Ferruna limita el daño a posiciones, altura y ventanas concretas. Aquí los jefes antes disparaban solo a la izquierda, pero Nico podía rodearlos y disparar desde detrás o desde cualquier altura. Ahora su arena frontal está delimitada por balizas (x=740…830): no permite rodearlos ni huir del ataque mientras dura el combate. Cada ciclo anuncia, dispara un pulso o una ráfaga y abre la barra dorada a los 2 s; un impacto cierra la ventana. Para acertar hay que apuntar a la derecha desde la arena, estar al alcance (130 px) y con los pies a un máximo de 10 px del suelo. Saltar permite evitar los disparos, pero no dañarlos desde el aire; el trazo terrestre se detiene en el frente del jefe. Al terminar se libera la salida. La persecución de Miro se identifica por su rótulo y Sela explica que hay que seguirlo hasta el custodio; sigue siendo una persecución simplificada, no una IA de escape completa.

`prueba_amenaza.gd` prepara la arena y comprueba con tiempo real que cada jefe daña a un Nico inmóvil tanto en x=740 como en x=830, comprueba los límites mediante teclas y verifica protección, altura, alcance, lado y cierre tras un impacto. `prueba_teclado.gd` recorre desde el inicio hasta las dos resoluciones sin recolocar al jugador y cuenta impactos; usa lectura de estado para orientar las teclas y puede pasar por el punto de control. Última ejecución Godot 4.7.2: ambos extremos restaron salud, invariantes y recorridos pasaron; tres impactos en Brevía y cinco contabilizados en Dominio por un reintento (cada jefe conserva tres de vida). Capturas de ambos jefes revisadas. Balance y sensación aún requieren valoración humana.

Historia contrastada con `History.md`: Miro es un criminal que roba raciones y falsifica registros; Sela tiene nueve años y el archivo se restituye. Lía no es una terrorista demostrada: entrega copias con tres cortes y un identificador compartido, Ena atribuye la orden a Rusk y Nico protege su huida. Las escenas no contienen el viaje; el anfitrión las conecta a la campaña y la Oficina refleja las pistas.

## Integración

Cada escena puede abrirse de manera independiente. En campaña, el anfitrión les pasa `travel_context` con el resultado del viaje; una respuesta opcional añade una línea inicial. Emiten `mission_completed(result: Dictionary)` al ejecutar la interacción final; el resultado también permanece en la propiedad `result`. Brevía: `mission=6`, `completed`, `miro_captured`, `records_returned`. Dominio: `mission=7`, `completed`, `lia_escaped`, `evidence_copied`, `delivery_refused`. Todos los indicadores son booleanos. Ninguna escena cambia automáticamente, guarda progreso, entrega pagos ni conecta el hub; corresponde al integrador escuchar la señal y elegir la transición. R reinicia la escena y su estado local.

## Limitaciones deliberadas

`personajes.pxo` es una fuente Pixelorama de una capa con siete diseños originales estáticos; `personajes.png` es idéntico al contenido RGBA de esa capa. `crear_personajes.py` generó el borrador inicial, no una reproducción exacta de la versión guardada. Se reutilizan los SpriteFrames de Nico sin modificarlos; la persecución de Miro usa un movimiento de un píxel programado, no una animación Pixelorama. Destellos de impacto y bloqueo, parpadeo de daño y poses existentes de Nico proporcionan feedback de combate. Los personajes secundarios siguen siendo muy esquemáticos comparados con Nico y ningún diseño nuevo tiene aprobación humana.

Los dos fondos originales 960×180 muestran ciudad y reloj de Brevía o arquitectura de vigilancia del Dominio, con archivos diferenciados. `paisaje_brevia.pxo` tiene una capa editable y sus píxeles RGBA coinciden con `paisaje_brevia.png`. `paisaje_dominio.png` se genera desde `crear_paisajes.py` y **no tiene fuente Pixelorama**: tras advertirse que la sesión Pixelorama es compartida, no se alteró de nuevo para evitar interferir con documentos ajenos. El script genera archivos `*_borrador.png` sin sobrescribir los assets; el de Brevía es el punto de partida, no reproduce exactamente el `.pxo` guardado. Son propuestas de pixel art de trazado programático, todavía sin aprobación. Puertas, plataformas y proyectiles siguen dibujados en Godot.

Hay plataformas físicas unidireccionales y suelo con `CharacterBody2D`. Miro huye hacia el archivo y espera las puertas cerradas, sin ruta alternativa ni animación de caminar. Sela, Lía y el operador son sprites estáticos. El custodio y los dos guardias son básicos; las cámaras disparan una alerta global persistente y los guardias persiguen en rangos acotados. Hadrik muestra un escudo oscilante con protección temporizada y dispara tres proyectiles bajos; no existe física de escudo, ni rutas de alcantarilla/archivo diferenciadas. El viaje se desarrolla en una escena separada conectada por el anfitrión; no hay guardado persistente.

La prueba gráfica `prueba_teclado.gd` inyecta eventos de teclado desde el inicio hasta la resolución de ambos niveles, sin recolocar a Nico, y verifica aterrizar sobre una plataforma; usa el estado de la escena para decidir cuándo pulsar. Captura `/tmp/opencode/mision_0.png`, `mision_1.png`, `jefe_0.png` y `jefe_1.png`: se revisaron en Godot el recorrido y ambos jefes, no cada momento narrativo. En Godot 4.7.2, prueba de estados y ambos recorridos terminaron sin errores. No sustituye una partida humana ni verifica las diez misiones. La prueba gráfica se ejecutó directamente en Godot. Pendiente revisión humana de jugabilidad y arte.

## Personajes V2 propuestos

La galería de personajes usa además `personajes_idle_v1.png`: cuatro cuadros
de reposo a 4 FPS generados desde el atlas V2 por `crear_idle_v1.py`. El torso
se desplaza un píxel y los pies permanecen fijos; es una animación sutil, no
un ciclo de andar o ataque. `validar_idle_v1.py` comprueba las dimensiones, la
variación y el anclaje. La fuente es programática y requiere valoración humana.

`crear_personajes_v2.py` produce exactamente `personajes_v2.png` (siete celdas RGBA de 32×48), usado ahora en ambas escenas. El atlas original y su `.pxo` se conservan sin alterar; **el V2 no tiene fuente Pixelorama**, su fuente editable y reproducible es el script. Contornos escalonados, sombra e iluminación superior izquierda, rostro lateral, botas y accesorios acercan los diseños al lenguaje de Nico. Siguen siendo sprites estáticos, con menos detalle y animación que Nico, pendientes de aprobación del propietario. No cambian colisiones, posiciones, escala ni reglas.

Capturas revisadas directamente en Godot: Brevía con Sela, Nico y Miro y Dominio con Nico y Hadrik; posiciones de inspección preparadas, no partida completa. `prueba.gd` y `prueba_mecanismos.gd` pasan con el atlas nuevo.

## Fondos V2 propuestos

Sobre los panoramas editables se dibujan dos planos atmosféricos transparentes
con desplazamientos enteros ligados a la cámara. `crear_planos_v1.py` genera
los PNG y `validar_planos_v1.py` comprueba reproducción, tamaño y transparencia;
`prueba_parallax.gd` verifica el movimiento en Godot. Son propuestas visuales
programáticas, pendientes de valoración humana.

`crear_paisajes_v2.py` toma los PNG originales y añade detalles de iluminación en el reloj, puestos y archivo de Brevía, y guías, conductos y cajones en Dominio. Los originales y `.pxo` permanecen intactos; los V2 son PNG generados por script, sin nueva fuente Pixelorama. Mantienen 960×180 y la transparencia de origen; el script y los PNG originales son necesarios para reproducirlos. `validar_paisajes_v2.py` comprueba reproducción exacta, dimensiones y alfa. Capturas de ambas escenas inspeccionadas en Godot con posiciones preparadas; los fondos y el acabado siguen pendientes de aprobación humana. Sin cambios de geometría ni mecánicas.

## Persecución de Miro revisada

Al acercarse Nico, Miro huye de forma independiente hacia el archivo. Respeta las dos puertas temporizadas y muestra «ESPERA» mientras una le bloquea; cuando se abre prosigue aunque Nico se detenga. No hay fallo por perderlo: sin credencial se abre el acceso mediante un panel, y la confrontación y el resultado conservan sus reglas. Es una huida sencilla en línea recta, sin rutas alternativas ni colisión corporal con Miro, pendiente de evaluación humana. `prueba_mecanismos.gd` comprueba activación, espera y reanudación con tiempo y posiciones preparados.

## Credencial y acceso al archivo

Durante la huida, Nico puede acercarse a Miro y pulsar D para recuperar su credencial. Con ella el acceso al archivo queda abierto. Si Miro se aleja, la misión sigue siendo resoluble: el panel junto al acceso se activa con D y tarda 2,5 s en abrirlo. El HUD anuncia la opción cercana y la espera; no hay cronómetro de fracaso ni pérdida de progreso. El custodio y la captura final conservan sus reglas. `prueba_credencial_teclado.gd` obtiene la credencial desde el inicio con teclado; `prueba_persecucion.gd` prepara posiciones para comprobar también el panel. `prueba_teclado.gd` completa ambas misiones usando la alternativa del panel. El equilibrio y la claridad necesitan valoración humana.

## Disparos contra guardias de Dominio

Las cámaras siguen activando la alarma y la persecución; Hadrik conserva sus ventanas de escudo y ráfaga. Los disparos contra ambos guardias solo impactan si el trazo cruza su altura y queda dentro de los 130 px visibles: antes podían hacer daño desde plataformas muy por encima o más allá del rayo. `prueba_guardias_dominio.gd` verifica ambos guardias, altura y alcance con posiciones preparadas. La sensación del encuentro sigue pendiente de valoración humana.

## Infiltración de Dominio

Los dos conos de cámara se encienden y apagan por ciclos. Si Nico cruza ambos durante sus pausas, llega al archivo sin bloqueo adicional. Si lo detectan, la alarma activa a los guardias y cierra el acceso: D junto a la consola inicia una apertura de 2,5 s. La apertura no desactiva la persecución y no hay fracaso ni pérdida de campaña. Hadrik, Lía y la resolución conservan sus reglas.

`prueba_infiltracion_teclado.gd` parte de la entrada y cruza ambos conos sin preparar tiempos ni posiciones, esperando las pausas. `prueba_alarma_acceso.gd` prepara posiciones y alarma para comprobar la consola y que la guardia siga alertada. `prueba_teclado.gd` recorre ambas misiones y usa la consola cuando se activa la alarma. La claridad, el ritmo y el balance siguen pendientes de valoración humana.
