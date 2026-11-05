# Ferruna — bosquejo del recorrido y primera sala

**Trazado provisional, no nivel completo.** Fuente narrativa: contrato 1 de `History.md`. Rejilla 16×16 aprobada; el propietario aprobó la primera escena S1 como base para continuar. Los controles actuales están en la sección 7; las secciones anteriores registran estados históricos.

## 1. Ruta principal corta

```text
ENTRADA / MINA          ASCENSOR            DEPÓSITO               ARENA
Nico -> saltos ->       panel -> subida ->  vía -> cargamento ->   Brakk/perforadora
apoyo -> panel/puerta   plataformas         autómata               captura y núcleos
     A mineral              A mineral           B industrial            B industrial
```

| Zona | Tamaño de partida | Entrada / salida | Encuentros propuestos | Estado real |
|---|---|---|---|---|
| S1 — entrada/mina | **800×180**, 2,5 viewports de ancho | x80 → compuerta x704 → salida x776 | Ayuda breve de Dorna cerca de entrada; **un guardia** en el tramo seguro después del desnivel | Sala recorrible y primer combate experimental; Dorna pendiente |
| S2 — ascensor/plataformas | ~320×360, dos alturas de pantalla | Desde S1 → panel de ascensor → rellano hacia depósito | Encuentro aislado solo después de probar la plataforma móvil; no combatir sobre un salto ciego | **Solo bosquejo**, sin escena, ascensor ni transición |
| S3 — depósito ferroviario | ~640×180 | Rellano → pasarela junto a vía → cargamento → antesala | Autómata, separado del guardia para presentar su telegráfico; no oleadas | **Solo bosquejo**, fondo B aprobado pero sin mapa ni IA |
| S4 — arena de perforadora | ~320×180, una pantalla sin scroll | Entrada por izquierda; salida/recogida tras resolución | Brakk en perforadora: 1) embestida anunciada; 2) taladro frontal corto sin desplazamiento; recuperación y núcleo expuesto | **Solo bosquejo**, sin boss, hitboxes ni captura funcional |

Longitud horizontal indicativa de ~2.080px más la subida del ascensor. **No es un compromiso de tamaño o duración**: se ajustará al probar combate y ritmo. No construir S2–S4 todavía para llenar casillas. Antes de extender, validar el control con el propietario e incorporar el primer guardia en S1.

La segunda acción propuesta del jefe reutiliza taladro/funcionamiento y no autoriza animaciones nuevas automáticamente. Ambos patrones deben mantener a Nico y al componente vulnerable visibles; nada de embestidas iniciadas fuera de pantalla ni sacudidas que tapen señales. La captura sigue siendo no letal, con recuperación del cargamento según `History.md`.

## 2. Sala 01 construida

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
2. Construir S2: ascensor real, conexión con S1 y salida hacia el depósito; probar primero la plataforma móvil antes de introducir otro encuentro.
3. Montar depósito y arena manteniendo orientación hacia el este, apoyos seguros y retorno sencillo ante un fallo. Validar jefe/captura/cargamento antes de declarar Ferruna terminado.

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
