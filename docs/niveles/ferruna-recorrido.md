# Ferruna — recorrido, estado y registro de desarrollo

**Estado vigente:** el propietario completó y aprobó como primera versión el vertical Oficina → viaje → Ferruna → regreso y cobro; en esta sesión también valoró positivamente las maniobras de hangar, la orientación de Nico y el tamaño del autómata. La rejilla es 16×16, S1–S4 están conectadas, la perforadora tiene chasis sólido y existen Dorna, captura y recuperación del cargamento. Sigue siendo una versión inicial, no el juego terminado.

**Cómo probar:** `godot --path animaciones` → **Comenzar**. Flechas para moverse, arriba salta y abajo agacha; A dispara, S mantenida corre, D interactúa/avanza diálogos y R reinicia. La nave se maneja con flechas. El progreso es temporal; R en S4 reinicia jefe, captura y cargamento.

**Lectura del documento:** la tabla siguiente resume la ruta vigente. Las secciones 2–17 conservan **registros históricos**, incluidos sus controles, pruebas y pendientes de aquel momento; no son instrucciones actuales. La sección 18 describe el último incremento implementado y probado, valorado positivamente por el propietario. Fuente narrativa: contrato 1 de `History.md`.

## 1. Ruta principal corta

```text
ENTRADA / MINA          ASCENSOR            DEPÓSITO               ARENA
Nico -> saltos ->       panel -> subida ->  vía -> cargamento ->   Brakk/perforadora
apoyo -> panel/puerta   plataformas         autómata               captura y núcleos
     A mineral              A mineral           B industrial            B industrial
```

| Zona | Tamaño de partida | Entrada / salida | Encuentros propuestos | Estado real |
|---|---|---|---|---|
| S1 — entrada/mina | **800×180**, 2,5 viewports de ancho | x80 → compuerta x704 → salida x776 | Dorna cerca de entrada; **un guardia** después del desnivel | Conectada y jugable, con diálogo, guardia y compuerta |
| S2 — ascensor/plataformas | **320×352**, dos alturas de pantalla | Desde S1 → ascensor → rellano hacia depósito | Sin enemigos | **Aprobada por el propietario**, conectada con S1 y S3 |
| S3 — depósito ferroviario | **640×180** | Rellano → pasarela junto a vía → cargamento → antesala | Un autómata, separado del guardia; no oleadas | **Aprobada por el propietario**; conectada con S4 |
| S4 — arena de perforadora | **320×180**, una pantalla sin scroll | Entrada por izquierda; regreso a S3 | Embestida, taladro frontal, recuperación, captura de Brakk | Jefe con chasis sólido y captura no letal; regreso a S3 para recuperar núcleos |

Longitud horizontal indicativa de ~2.080px más la subida del ascensor. **No es un compromiso de tamaño o duración.** Las salas forman el vertical inicial que el propietario completó; el equilibrio y el acabado pueden seguir iterándose.

La segunda acción propuesta del jefe reutiliza taladro/funcionamiento y no autoriza animaciones nuevas automáticamente. Ambos patrones deben mantener a Nico y al componente vulnerable visibles; nada de embestidas iniciadas fuera de pantalla ni sacudidas que tapen señales. La captura sigue siendo no letal, con recuperación del cargamento según `History.md`.

## 2. Sala 01 construida — registro histórico

Escena **`animaciones/scenes/ferruna_sala_01.tscn`**, en el proyecto único. Es una escena guardada con **TileMapLayer editable**, límites físicos, objetos y compuerta; no una ilustración aplanada. Acceso **L** desde la galería. No reemplaza la galería ni la escena técnica T.

```text
x:     0    80        192--240      320--368     432--464    512      672 704--752 776 800
       | entrada     escalón      pasarela     desnivel    apoyo    panel puerta  salida |
suelo:      y144       y128          y112         y160      y144             y144
```

- **Entrada x0–160:** espacio seguro para caminar/correr y orientar el sprite antes de un obstáculo.
- **Escalón x192–240:** subida de 16px, con aproximación visible y suelo continuo a ambos lados.
- **Pasarela x320–368:** subida de 32px, cubierta de 8px con apoyos decorativos hasta suelo; distancia suficiente para aterrizar entre saltos. Sólida por ambos lados, como en el TileSet de prueba.
- **Desnivel x432–464:** hueco de 32px de ancho y **solo 16px de profundidad**, con apoyo visible en y160. No pinchos ni daño: se sale saltando. El aviso x400 y el HUD explican que no es un peligro letal.
- **Apoyo seguro x512:** lámpara canónica y punto de recuperación de caídas accidentales. Sin persistencia, autoload ni guardado de partida. El control R reinicia la sala entera; una caída fuera de vista vuelve a este apoyo si se alcanzó, conservando el estado del panel.
- **Tramo seguro x528–656:** un guardia patrulla entre x568 y x640, anuncia y ejecuta estocadas; puede desarmarse de forma no letal.
- **Panel x672 y compuerta x704–752:** E cerca del panel y a altura del suelo cambia ambos estados artísticos y retira la colisión central. No hay inventario, llave ni combate que bloquee esta prueba.
- **Salida x776:** muestra que se recorrió **esta sala**. No carga una escena inexistente, no completa el contrato ni da recompensa. El ascensor sigue pendiente.

### Controles y movimiento provisionales

- A/D o flechas: caminar **64px/s**. Shift: correr **112px/s**.
- Espacio: salto, velocidad inicial **200px/s**, gravedad **500px/s²**, altura aproximada 40px. Sin doble salto; tolerancia al borde de 0,10s y buffer de 0,12s.
- E: activar panel. R: volver a entrada y cerrar la compuerta. Esc/G: volver a galería.
- Cuerpo de prueba **14×40**, apoyado en el anclaje de pies, separado del arma y del margen del PNG 32×48. No es una hurtbox ni determina daño. Sprites canónicos a 1× y reflejo horizontal; fases de salto/aterrizaje conectadas al estado físico.
- **Camera2D real** limitada a x0…800/y0…180, sin suavizado, con 48px de anticipación y posición entera. Fondo A anclado al viewport mediante CanvasLayer; su parallax recibe el desplazamiento real de cámara. Marco en canvas separado sobre mundo y bajo HUD.

El propietario validó el movimiento. Hay una primera prueba de combate descrita abajo; todavía no hay diálogos, plataformas móviles ni transición al ascensor. Los controles definitivos y la resolución final siguen abiertos.

## 3. Construcción, pruebas y evidencias

```bash
godot --path animaciones --scene res://scenes/ferruna_sala_01.tscn
godot --headless --path animaciones --script res://tests/validar_sala_01.gd
```

**33 comprobaciones, cero fallos**. Recorrido completo mediante eventos reales de teclado, sin teletransportar al jugador entre obstáculos: caminar/reflejo, correr, saltos y apoyos a y128/y112/y144/y160, sin doble salto, cámara y parallax, salida del desnivel, bloqueo de puerta, E, salida/reinicio y acceso desde galería. La única inyección de posición de ese test provoca una caída fuera de pantalla para comprobar recuperación al apoyo. Regresiones: 397 de terreno, 2.185 de fondos y banco de 43 animaciones/188 frames/16 objetos/32 páginas sin fallos.

Revisión visual en Godot 4.7.2 con capturas y entradas MCP: salto/reflejo, seguimiento de cámara, estados de puerta/panel, salida y regreso a galería. Las capturas de distribución intermedia usan posiciones de inspección; **no se presentan como prueba del recorrido**, que se verifica aparte con teclado. Logs finales sin errores. [Evidencias](evidencias/sala-01/).

La receta `animaciones/tools/construir_sala_01.gd` genera la escena nativa inicial. **No se ejecuta al jugar ni al pasar tests.** Tras ajustes manuales del mapa, no regenerar sin revisar: sobrescribe solo `scenes/ferruna_sala_01.tscn`.

## 4. Próximo incremento

1. ~~Revisar con el propietario el primer combate y la primera sala.~~ **Aprobada S1 como base.**
2. ~~Construir S2 con ascensor real y conexión con S1.~~ Aprobada por el propietario.
3. ~~Construir depósito S3 y primer autómata.~~ Aprobados por el propietario.
4. ~~Construir arena S4 y primera versión del jefe.~~ Primer diseño aceptado; colisión del chasis pendiente de corrección.
5. ~~Implementar captura y recuperación del cargamento.~~ Resolución terrestre implementada, pendiente de revisión; después integrar hub/viaje y retorno para completar el vertical.

## 5. Primer combate experimental

- **J:** disparo instantáneo con trazo temporal, alcance 150px, cadencia 0,42s y detección horizontal simplificada; todavía no es un proyectil físico ni comprueba obstáculos. Tres impactos desarman al guardia. No hay bloqueo de la compuerta por combate.
- **K:** esquiva terrestre de 0,32s, desplazamiento 130px/s y protección durante la esquiva; espera de 0,65s entre esquivas. Sin salto durante la esquiva.
- Nico tiene **3 puntos de salud** y 1s de invulnerabilidad tras daño; al agotarse se detiene y **R** reinicia la sala y ambos combatientes. Una caída normal conserva la salud.
- Guardia: patrulla, anticipación 0,55s, estocada 0,34s, recuperación 0,55s, reacción y desarme. El ataque puede hacer como máximo un daño por estocada; la colisión corporal y el margen de la lanza no son hitboxes definitivas.
- Son reglas y controles provisionales, no balance aprobado. Sin autómata, diálogo, ascensor ni contrato completo. Pruebas: `godot --headless --path animaciones --script res://tests/validar_combate_sala_01.gd` (15 comprobaciones); recorrido S1 anterior (33), terreno (397) y fondos (2.185) sin fallos. Entradas J simuladas y captura de inspección en Godot MCP; posiciones de combate inyectadas solo para dicha inspección.

## 6. Revisión de carrera y caída

El propietario aprobó la carrera de Nico con menor elevación de la pierna posterior y la caída no letal de ocho frames del guardia. Ambas reemplazan los recursos canónicos y están integradas en S1 y la galería. El guardia conserva el último frame tras la acción; no se alteraron las reglas del combate ni el movimiento. Pruebas: 16 comprobaciones de combate, 33 de recorrido y regresión de la galería completa; los atlas sincronizados coinciden con los PNG artísticos. Carrera inspeccionada con entradas de movimiento y pose final del guardia forzada para captura; la reproducción completa se verificó en test headless. Falta valoración humana en gameplay.

## 7. Controles de S1 y agachado revisados

- **J** salto, **K** disparo, **L mantenida** agacharse; A/D o flechas mueven, Shift corre, E activa panel, R reinicia y Esc/G vuelve a galería. Espacio ya no salta en S1; sigue siendo el control de la galería y la prueba técnica de terreno.
- Sin dirección, L mantiene a Nico inmóvil en la pose baja; con izquierda/derecha se desplaza a **48px/s** y puede cambiar de orientación. Al soltar L se levanta. La pose se utiliza en suelo, no en el aire. No se dispara ni se inicia salto mientras L está mantenida.
- Se conserva la protección inicial existente de **0,32s** al pulsar L en el suelo, con 0,65s entre activaciones; sostener L no la prolonga. El cuerpo físico sigue siendo 14×40: la pose baja aún no reduce colisiones ni hurtbox. Parámetros provisionales para revisar jugando.
- Pruebas de combate ampliadas (22) y recorrido completo (33) sin fallos; entradas reales simuladas y captura en Godot MCP verifican L inmóvil, L+D, J y K. La galería y el visor técnico conservan sus controles originales.

## 8. S2 — ascensor construido

`animaciones/scenes/ferruna_sala_02.tscn` contiene un TileMapLayer 16×16 editable y un ascensor físico `AnimatableBody2D` con deck visual aprobado de 64×20 y colisión 64×10. Rellano inferior en y320, superior en y144; la plataforma recorre 176px a 48px/s. Son medidas provisionales de esta sala, no reglas globales del nivel.

- S1 conduce automáticamente a S2 al cruzar su salida abierta. Desde la entrada inferior de S2, caminar a la izquierda vuelve a S1; se conservan salud, compuerta y salud/posición del guardia (si estaba desarmado permanece en pose final). Es estado temporal entre salas, **sin guardado de campaña**. Al regresar a S2 se reinicia la posición del ascensor.
- Subirse a la plataforma y pulsar **E** la mueve hacia el otro piso. Si está en el otro piso, **E** cerca del panel de ese rellano la llama; ignora órdenes mientras se mueve. Los paneles encendidos indican el piso donde está parada.
- Nico puede caminar y saltar sobre la plataforma en movimiento. Una caída fuera de la vista vuelve al apoyo inferior conservando salud; **R** reinicia S2 con salud completa. El rellano superior termina en una salida de prueba: S3 no existe ni se completa el contrato. No hay enemigos en esta sala.
- Cámara vertical limitada y redondeada; se reutiliza el fondo A en pantalla sin inventar un nuevo arte. S2 permite disparar con K aunque todavía no haya objetivos. La sensación del ascensor y su velocidad esperan revisión del propietario.
- Pruebas Godot 4.7.2: **28 comprobaciones de S2**, incluido transporte arriba/abajo, salto, reaterrizaje, llamadas desde ambos pisos, reinicio en movimiento, caída, ida/vuelta y salud; **34 de S1**, recorrido completo por teclado hasta S2 y regreso; **22 de combate** y regresión de las 43 animaciones sin fallos. Para preparar las pruebas de llamada se posicionó el objetivo del ascensor por código; el abordaje, viaje y transición se probaron con teclado. Capturas e inputs MCP reales: [entrada](evidencias/sala-02/entrada.png) y [rellano](evidencias/sala-02/rellano.png).
- Prueba directa: `godot --path animaciones --scene res://scenes/ferruna_sala_02.tscn`; test: `godot --headless --path animaciones --script res://tests/validar_sala_02.gd`. La receta `animaciones/tools/construir_sala_02.gd` sobrescribe solo la escena S2 al ejecutarse; revisar antes cambios manuales.

## 9. S3 — depósito ferroviario construido

El propietario aprobó S2 y su ascensor. La salida superior de S2 carga `animaciones/scenes/ferruna_sala_03.tscn`; caminar a la izquierda desde S3 vuelve al rellano superior, con ascensor arriba. La sala tiene **640×180**, `TileMapLayer` editable, raíles decorativos sin colisión, escalón de 16px, pasarela de 32px y fondo industrial B. Reutiliza los objetos aprobados; no hay arte nuevo.

- Un **autómata de carga** patrulla x404–476, anuncia su ataque de pinza, ataca y recupera; puede recibir tres disparos y desactivarse. Celda 48×40 y offset `(-24,-39)`, sin confundir el margen con el cuerpo. Ataque experimental de alcance 34px, anticipación 0,55s y recuperación 0,55s; valores sujetos a revisión de gameplay.
- **E** cerca del cargamento permite examinarlo; no lo recoge ni completa el contrato. El extremo derecho es una antesala de prueba: no carga una S4 inexistente ni captura a Brakk. Sin diálogos de Dorna ni jefe funcional.
- La salud, guardia y estado del autómata se conservan al ir y volver por S1–S2–S3 mediante estado temporal; no es un guardado de campaña. R reinicia la sala actual y su encuentro. S2 al regresar desde S3 coloca a Nico y el ascensor en el rellano superior; al regresar desde S1 el ascensor comienza abajo.
- **23 comprobaciones S3**, recorrido completo de obstáculos por teclado, disparos, daño, desactivación, cargamento, límites y transiciones; **28 S2, 34 S1 y 22 combate** sin fallos. Se inyectaron posiciones para pruebas aisladas de ataque, inspección visual y el ciclo adicional de estado entre tres salas; no se presentan como recorrido completo. Capturas en Godot MCP: [entrada](evidencias/sala-03/entrada.png) y [encuentro](evidencias/sala-03/encuentro.png). Entradas K simuladas confirmaron impactos; pruebas headless verifican la desactivación completa.
- Abrir directamente: `godot --path animaciones --scene res://scenes/ferruna_sala_03.tscn`. Prueba: `godot --headless --path animaciones --script res://tests/validar_sala_03.gd`. La receta `animaciones/tools/construir_sala_03.gd` sobrescribe solo S3; revisar antes de regenerar. La escena y el combate requieren revisión humana.

## 10. S4 — arena y combate experimental

`animaciones/scenes/ferruna_sala_04.tscn` es una arena de **320×180**, una pantalla sin scroll, con terreno 16×16 editable, raíles decorativos y fondo B. Se entra por la salida derecha de S3 y se puede regresar por la izquierda. El arte y las animaciones de perforadora aprobados se reutilizan sin modificaciones; anclaje `(-48,-63)`, `centered=false`.

- La máquina alterna **embestida anunciada** y **taladro frontal estacionario**, con anticipación de 0,9s, recuperación de 0,5s y núcleo expuesto 2,8s después de cada ataque. Embestida 112px/s, limitada a x100–220; taladro alcanza hasta 61px delante. Los dos ataques hacen como máximo un daño por acción y pueden evitarse mediante movimiento, salto o la protección breve de L. Los tiempos son provisionales.
- El núcleo tiene **5 puntos**. Solo recibe disparos K durante la ventana expuesta, desde el **lado trasero** y a la altura del núcleo; no atraviesan el chasis. Indicador en el HUD y recuadro amarillo sobre el núcleo. La máquina se desactiva al perderlos; aún no hay captura ni final de contrato.
- **Limitación deliberada del prototipo:** la máquina no es un obstáculo físico sólido; Nico puede pasar a través de su chasis para llegar al lado posterior. Solo los ataques activos aplican daño. El disparo es instantáneo, como en S1/S3; no es proyectil físico. Balance, límites y lectura visual esperan revisión humana.
- R reinicia el combate y la salud de Nico en S4. Al volver a S3 y reentrar se conserva temporalmente la salud del jugador y del jefe; un jefe desactivado permanece apagado. Los patrones se reinician al entrar: no hay persistencia de campaña.
- **29 comprobaciones de S4**: patrones, daño único, dirección/altura/alcance del núcleo, derrota y reintento, combate completo por teclado sin teletransportar al jugador, y transiciones/estado; **23 S3, 28 S2, 34 S1, 22 combate S1** y regresión de 43 animaciones sin fallos. Algunas pruebas aisladas de daño, transición e inspección usaron posiciones preparadas. Capturas MCP: [arena](evidencias/sala-04/arena.png) y [núcleo para inspección](evidencias/sala-04/nucleo_inspeccion.png); la segunda usa ventana y posiciones forzadas. Un disparo K real simulado redujo salud del núcleo.
- Prueba directa: `godot --path animaciones --scene res://scenes/ferruna_sala_04.tscn`; test: `godot --headless --path animaciones --script res://tests/validar_sala_04.gd`. La receta `tools/construir_sala_04.gd` sobrescribe S4: revisar cambios manuales antes de regenerar.

## 11. Captura y resolución terrestre

El propietario aceptó S4 como primer diseño y aplazó corregir la colisión del chasis. Al finalizar la animación de desactivación de la perforadora, Brakk aparece junto a ella. **E** cerca de él reproduce su animación aprobada de rendición y registra la captura no letal. El HUD indica regresar al depósito.

En S3, **E** cerca del cargamento solo lo recupera después de desactivar la máquina y capturar a Brakk; el cargamento desaparece y se marca `contract_complete`. Antes de capturarlo, E únicamente permite examinarlo. El mensaje de contrato resuelto refleja estos dos objetivos terrestres; **todavía no existe salida a la Oficina, pago, deuda ni transición de misión**.

Los flags de captura, cargamento y resolución se conservan en el mismo estado temporal entre S1–S4; no se guardan al cerrar el juego ni se ha añadido un autoload. El retorno a S4 mantiene la posición/orientación de la máquina apagada y la pose de Brakk. **R en S4 reinicia el jefe y borra los tres flags**; R en S3 reinicia su encuentro conservando el estado del contrato. Salir a galería no equivale a regresar a la Oficina.

`godot --headless --path animaciones --script res://tests/validar_resolucion_ferruna.gd`: **20 comprobaciones sin fallos**. El test prepara el acceso inicial en S3, y después juega con teclado combate, captura, retorno y recogida; las pruebas adicionales de propagación entre S1–S4 preparan posiciones. Regresión: S4 29, S3 23, S2 28, S1 34, combate S1 22; sync de Brakk y perforadora sin diferencias. Capturas en Godot MCP: [Brakk tras desactivación](evidencias/resolucion/brakk.png) y [captura](evidencias/resolucion/captura.png); el estado inicial de ambas se preparó para inspección visual y E se simuló realmente. Las fuentes de arte permanecen intactas.

**Pendientes:** revisión humana de esta secuencia, colisión del chasis, Dorna/diálogos, hub, viaje y ciclo Oficina → Ferruna → regreso/pago. No declarar completado el vertical.

## 12. Cierre de sesión — próxima revisión del propietario

La próxima sesión **empieza con el propietario jugando y validando esta versión**, en particular la captura de Brakk y la recuperación de los núcleos. No se consideran aprobadas solo por las pruebas automatizadas. Esperar sus comentarios antes de continuar con sistemas nuevos.

Para una revisión directa:

```bash
godot --path animaciones --scene res://scenes/ferruna_sala_04.tscn
```

1. Esquivar los patrones y disparar con K al núcleo expuesto desde atrás hasta desactivar la máquina.
2. Esperar a que aparezca Brakk y pulsar **E** cerca para capturarlo.
3. Regresar por la izquierda a S3 y pulsar **E** junto al cargamento para recuperar los núcleos y ver el mensaje de contrato terrestre resuelto.
4. Revisar claridad y ritmo de la secuencia, animación, interacción y conservación del estado. Para revisar el recorrido completo, abrir `godot --path animaciones`, entrar a S1 con **L** desde la galería y avanzar hasta S4.

**Limitaciones conocidas:** la perforadora no bloquea físicamente a Nico; el propietario pidió dejar esa corrección para después. R en S4 reinicia el jefe y borra la captura y resolución. El progreso no se guarda al cerrar el juego. El retorno a la Oficina, pago/deuda, Dorna, diálogos, hub y viaje aún no existen.

## 13. Vertical inicial para revisión integral

El propietario aceptó la resolución terrestre como primera versión y autorizó completar los siguientes incrementos sin revisiones intermedias. **La nueva versión está pendiente de su revisión integral.** Las secciones anteriores describen estados históricos.

- Chasis de perforadora sólido de 48×24, separado del margen del atlas; Nico debe saltarlo para disparar al núcleo posterior. La colisión no inflige daño por contacto pasivo. S4: **30 comprobaciones**, combate completo por teclado con salto; resolución terrestre: **20**, incluyendo captura y recogida después de preparar el acceso inicial a S3.
- Dorna espera en la entrada de S1. E abre el diálogo y E/Enter avanza; bloquea el movimiento hasta cerrar. Después de capturar a Brakk y recuperar los núcleos, regresar mediante el ascensor a S1 y hablar con ella inicia el retorno. Dorna explica el panel y el objetivo, pero no bloquea el acceso.
- Oficina mínima: Mara acepta el contrato y paga al regreso; Bixo, Ena y el director tienen líneas de presentación. El escenario es geometría provisional, no un fondo de arte aprobado. Se utilizan sprites aprobados sin modificarlos. Pago narrativo: 1.000 créditos, cargo bancario de 970; sin sistema económico ni persistencia.
- Viaje de 14 segundos, casco de tres puntos y cinco obstáculos; flechas/WASD mueven, R reinicia, agotamiento del casco reinicia automáticamente. Mismo tramo de regreso. Estrellas y restos son formas provisionales; no se generó animación de daño de la nave. La prueba de viaje (5 comprobaciones) reproduce los 14 segundos sin adelantar el reloj, con posición inicial preparada en la ruta segura.
- **H desde la galería** o `godot --path animaciones --scene res://scenes/oficina.tscn`. El contrato aceptado y resuelto pasa por el estado temporal ya usado entre salas; no sobrevive al cierre. Tras completar, hablar con Mara registra el pago una sola vez.
- `validar_vertical_ferruna.gd`: **10 comprobaciones**, prepara posiciones y adelanta el reloj de viaje para probar transiciones, aceptación, regreso y pago; no equivale a una partida íntegra sin preparación. S1 34, S2 28, S3 23, combate S1 22, S4 30, resolución 20 y banco completos sin fallos. Revisión MCP: capturas de Oficina/viaje y entradas simuladas; última ejecución sin errores.
- Pendiente: valoración integral del propietario, pulido de combate y presentación de Brakk capturado, arte de entorno del hub y viaje, audio, persistencia y exportación. El vertical es una primera versión, no un producto terminado.

## 14. Pulido inicial tras aprobación del vertical

El propietario completó y aprobó el vertical inicial. Se implementó este bloque para su nueva revisión:

- Oficina de **768×180** con cámara real y distancias de interacción: mostrador, comunicaciones y hangar; NPC repartidos. Fondo propio en Pixelorama de tres capas, `art/oficina/oficina_ogrc.pxo` y PNG, integrado sin modificar sprites canónicos. El propietario aún debe valorar la dirección artística.
- Cuatro restos minerales 24×24, atlas `art/espacio/restos_orbitales.pxo` con tres capas y PNG. Reemplazan los círculos; siete obstáculos a **145px/s** (antes cinco a 65px/s) durante 14s. El límite superior sigue permitiendo evitarlos. Tres golpes o R reinician el viaje.
- Raycast del disparo contra cuerpos de terreno en las cuatro salas; el rayo visible termina en la misma pared y no daña al enemigo a través de ella. La perforadora responde con destello; su recuperación sube de 0,5 a 0,65s para dar tiempo a reaccionar. Conserva ventana de núcleo 2,8s y cinco impactos. Movimiento, salud, cadencia y protección de Nico sin cambios; al agacharse el cuerpo sigue sin reducirse.
- La captura incluye dos líneas de rendición, animación reproducida al terminar el diálogo, indicador persistente de detenido y un campo visual de contención. `art/brakk/animaciones/baliza_captura.pxo` y PNG son nuevos y editables; los recursos aprobados de Brakk permanecen intactos. No hay escolta o cinemática extensa.
- Ambos `.pxo` reabiertos en Pixelorama: tres capas cada uno y PNG reexportados idénticos a los originales y copias de Godot. Pruebas: S1 34, S2 28, S3 23, S4 30, combate S1 23 (incluye pared interpuesta), resolución 23, Oficina 5, viaje 6 y vertical 10, cero fallos. Oficina recorrida con teclado; vuelo completo con posición inicial segura preparada; transiciones del vertical preparadas. La captura visual MCP usó posición y derrota preparadas; los tests de combate/recogida usan teclado tras preparar entrada a S3.
- El resultado completo queda pendiente de la revisión del propietario; audio, persistencia, exportación y ajustes adicionales de sensación siguen abiertos.

## 15. Miradas y combates revisados

El propietario probó la revisión y pidió mejorar orientación y desafío. **Pendiente de su valoración:**

- Al hablar, los cuatro NPC de la Oficina, Dorna y Brakk miran hacia Nico, y Nico hacia ellos. Se usa el reflejo nativo de sus sprites aprobados, sin duplicar ni redibujar assets.
- Guardia: detecta dentro de 130px, persigue a 30px/s dentro de su tramo, prepara y avanza en la estocada, y abre una recuperación de 1,15s. Autómata: detección 140px, persecución 38px/s, avance de pinza y recuperación de 1,25s. Solo reciben daño durante recuperación y se protegen tras un impacto. Barras azul/dorada indican protección/apertura, y el HUD explica la regla. Ataques dañan solo en la parte central de su acción para que el salto pueda esquivarlos; cada enemigo resiste tres impactos.
- Jefe: máximo dos impactos por exposición, después el marcador cambia a azul. Su vida de cinco exige al menos tres aperturas; sigue siendo necesario disparar desde atrás y esquivar ambos patrones. Se conserva R para reiniciar.
- Menú inicial `scenes/entrada.tscn`: Comenzar, Galería y Salir; flechas/Enter y ratón. No añade intro de historia ni elimina el banco de arte.
- Pruebas: S1 34, S2 28, S3 24, S4 32, combate S1 24, resolución 23, encuentros 22, vertical 10, miradas 10 y entrada sin fallos; banco de 43 animaciones/191 frames. Los encuentros guardia/autómata parten de posiciones preparadas y después usan teclado; el jefe se completa con teclado sin recolocar en S4; resolución prepara acceso inicial S3. La prueba del vertical prepara transiciones. Capturas MCP del menú y guardia; posición del guardia preparada para inspección. No se ha presentado una partida completa sin preparación.

## 16. Controles y llegada a Ferruna

El propietario valoró positivamente guardia, autómata y menú, y pidió este bloque nuevo, aún pendiente de su revisión:

- **Flechas** mueven a Nico y la nave; **W** salta, **S** agacha/protege brevemente, **A** dispara, **D mantenida** corre y **E** interactúa. R reinicia. D se eligió para la carrera al quedar sin asignar; J/K/L y Shift ya no controlan a Nico. La galería/sonda conservan sus atajos históricos.
- Fondo orbital con nebulosa y Ferruna (`art/espacio/orbita_ferruna.pxo`, 640×180, tres capas) y escenario de aterrizaje (`aterrizaje_ferruna.pxo`, 320×180, tres capas). Ambos reabiertos en Pixelorama, exportados idénticos y copiados a Godot. Arte de producción propuesto, pendiente de evaluación humana.
- El viaje de ida carga una secuencia de 5s: la nave aprobada avanza, desciende y muestra polvo; tras tocar la plataforma se cambia al estático sin estelas y se funde a S1. El movimiento está animado en Godot; **no** es una nueva animación editable de la nave. Se conserva el estado del contrato; el retorno sigue directo a Oficina.
- Conversaciones reescritas con voces más diferenciadas de Mara, Bixo, Ena, Rusk, Dorna, Brakk y Nico; se mantienen objetivos y cifras del contrato. Las líneas caben en el cuadro y se corrigió un error de dibujo al cerrar diálogos rápidamente.
- Controles 6, salas 34/28/24/32, encuentros 22, resolución 23, viaje 8, aterrizaje 5, transiciones vertical 11, diálogos 62, miradas 10 y menú sin fallos. Aterrizaje completo sin adelantar reloj; vuelo completo con ruta segura preparada; transiciones del vertical preparadas. Los tests de salas históricos traducen constantes antiguas a eventos nuevos mediante `tests/controles_prueba.gd`; los controles se prueban directamente en `validar_controles_nuevos.gd`. Capturas MCP de descenso, espacio y diálogo real. No se ha probado una partida completa de principio a fin sin preparación.

## 17. Controles y regreso actualizados

- El mapa de §16 es histórico: ahora **flechas** desplazan, arriba salta y abajo agacha; **A** dispara, **S** mantenida corre y **D** sustituye a E para interactuar y avanzar diálogos. Enter aún avanza diálogos y R reinicia. El vuelo sigue usando flechas. La galería y la sonda técnica mantienen sus controles propios.
- La nave en la Oficina se escala a 3× sin modificar el sprite aprobado; vuelo y aterrizaje siguen a 1×. En la vuelta, la nave mira a la izquierda y los obstáculos avanzan de izquierda a derecha, con anclaje corregido por el margen del spritesheet; la ida no cambia. El número 37 se ve invertido por el reflejo horizontal del sprite original.
- Pruebas: controles 11, S1 34, S2 28, S3 24, S4 32, encuentros 22, resolución 23, diálogos 62, miradas 10, Oficina 6, ida 9, regreso 8, aterrizaje 6 y vertical 11 sin fallos. Los viajes completos usaron una ruta segura preparada; el test de transiciones y los encuentros usan preparaciones documentadas. MCP revisó visualmente hangar y regreso. Pendiente valoración del propietario.

## 18. Maniobras del hangar, orientación y autómata

El propietario revisó estos cambios y comunicó que quedaron bien. Esto es una valoración positiva del incremento, no una declaración de acabado final.

- Antes del viaje de ida se muestra un **despegue de cinco segundos** desde el hangar; al concluir el vuelo de regreso se muestra su **aterrizaje de cinco segundos**, seguido de un fundido a la Oficina. Son secuencias automáticas animadas en Godot con sprites aprobados, sin nuevos `.pxo`. La nave aparcada usa su estático sin estelas; la maniobra reutiliza vuelo y polvo. Se conservan el contrato y la resolución.
- Cada cambio de sala entre S1–S4 conserva si Nico miraba a izquierda o derecha. La prueba cubre los seis sentidos de transición con eventos de teclado tras preparar la posición de cada salida.
- El autómata se muestra a **1,25×** en el depósito, sobre el mismo anclaje y sin modificar sus sprites ni los alcances del combate. No cambia su escala en el banco. El tamaño fraccionario con nearest puede generar píxeles desiguales.
- Pruebas: hangar 8, orientación 12, controles 11, S1 34, S2 28, S3 25, S4 32, resolución 23, encuentros 22, vertical 13, ida 9, regreso 9, aterrizaje de Ferruna 6 y Oficina 7, cero fallos. Las dos maniobras se ejecutan completas sin adelantar reloj; la prueba vertical prepara transiciones y la de orientación prepara salidas. Capturas MCP de despegue, llegada y autómata; la posición del autómata se preparó para inspección.
