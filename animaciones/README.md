# animaciones — banco único de revisión en Godot

## Controles y llegada actuales

- **Flechas izquierda/derecha:** desplazamiento terrestre; **arriba:** saltar; **abajo:** agacharse (protección breve al pulsar). **A:** disparar; **S mantenida:** correr; **D:** interactuar y avanzar diálogos; **R:** reiniciar sala. W, E y los controles antiguos J/K/L y Shift ya no se usan en gameplay.
- En el viaje, las **flechas** mueven la nave y R reinicia. En Nocturna A/D eligen cómo responder al SOS y A dispara si se presta ayuda; en los viajes 5–7 D responde opcionalmente a la radio. La salida de la Oficina incluye un despegue automático; Ferruna tiene viaje de regreso jugable y los demás contratos regresan mediante la maniobra de hangar.
- La escena técnica y la galería conservan sus propios controles de revisión. Los apartados históricos inferiores pueden describir versiones anteriores.
- **M** silencia o reactiva el audio durante la sesión. La música y los efectos son provisionales; detalles en [`audio/README.md`](audio/README.md).

Nico conserva la orientación al cambiar de sala. El autómata del depósito se muestra a **1,25×** solo en gameplay; la galería y los archivos artísticos no cambian. La ampliación es visual, por lo que su alcance y reglas de combate siguen iguales. La escala fraccionaria se muestra con filtro nearest y queda pendiente de revisión visual del propietario.

## Entrada y combates revisados

`godot --path animaciones` abre el menú **Comenzar / Galería de arte / Salir**, con flechas y Enter o ratón. Comenzar abre la introducción en la Tierra y después la Oficina; Galería abre el banco de revisión.

En la mina y el depósito, el guardia y el autómata persiguen dentro de su zona y se protegen hasta terminar su ataque. **Barra azul: protegidos; dorada: dispara durante la recuperación.** Esquiva o salta, espera la apertura y repite: cada uno resiste tres impactos. La perforadora admite dos impactos por apertura; después debes esquivar otro ataque y volver al núcleo posterior. Los personajes con diálogo giran hacia Nico al hablarles, usando reflejo horizontal de los sprites existentes.

El propietario indicó que el guardia, el autómata y el menú se sienten mejor. `tests/validar_encuentros.gd` comprueba los dos encuentros con teclado desde posiciones preparadas; `validar_sala_04.gd` y `validar_resolucion_ferruna.gd` prueban el jefe por teclado a través de varias aperturas.

## Revisión de pulido de Ferruna

El propietario aprobó el vertical inicial. La nueva revisión, pendiente de su valoración, amplía la Oficina a **768×180** con cámara y sectores separados; hay que acercarse a Mara, Ena, Rusk, Bixo o la nave para usar **D**. La nave del hangar se muestra a 3× sin cambiar el archivo artístico ni su escala en vuelo. Los diseños editables de Oficina y restos orbitales están en `../art/oficina/` y `../art/espacio/`.

El viaje usa siete restos a **145px/s**; conserva tres impactos y reinicio. En tierra, los disparos ya no atraviesan paredes ni compuertas y el jefe muestra un destello al ser alcanzado. Tras pulsar D junto a Brakk, avanza su diálogo con D para ver la rendición y el campo visual de contención. El agachado todavía no reduce el cuerpo físico.

## Vertical inicial de Ferruna — revisión integral

Desde la raíz: `godot --path animaciones`. Elige **Comenzar** para recorrer la apertura y llegar a la Oficina; desde la galería también puedes pulsar **H**. Para entrar directamente: `godot --path animaciones --scene res://scenes/oficina.tscn`.

1. **D** junto a Mara acepta el contrato. Recorre la Oficina y usa **D** junto a la nave, a la derecha.
2. En el viaje, **las flechas** mueven la nave; evita los restos. Tres golpes reinician el viaje; **R** también lo reinicia. Tras la ida se reproduce el aterrizaje.
3. En Ferruna habla con Dorna mediante **D**, cruza mina, ascensor y depósito, desactiva la perforadora, captura a Brakk con **D** y recoge el cargamento con **D**. El chasis ahora es sólido: salta para alcanzar el núcleo por detrás.
4. Regresa por el ascensor, habla con Dorna y completa el viaje de regreso. Habla con Mara para ver el pago y el cargo del banco.

Controles terrestres: flechas para moverse/saltar/agacharse, S para correr, A para disparar, D para interactuar y R para reiniciar; D o Enter avanzan diálogos. Esc/G vuelve a la galería desde una escena abierta para revisión aislada; durante una campaña activa muestra un aviso y conserva el progreso. El progreso solo se conserva durante la sesión; R en S4 reinicia también la captura y el cargamento. El nuevo arte de Oficina y espacio permanece pendiente de valoración como definitivo.

Pruebas adicionales: `res://tests/validar_dorna.gd`, `validar_viaje_ferruna.gd` y `validar_vertical_ferruna.gd` (este último prepara posiciones y tiempos de transición). Detalles y limitaciones en [`ferruna-recorrido.md`](../docs/niveles/ferruna-recorrido.md#13-vertical-inicial-para-revisión-integral).

Único proyecto Godot del repositorio. Sustituye al antiguo `godot_test/`, eliminado por petición del propietario. Conserva el banco de arte y el primer vertical de Ferruna; sus apartados de implementación inicial son históricos.

## Abrir y reproducir

Importar `animaciones/project.godot` en **Godot 4.7.2** y pulsar **F5**; el menú permite abrir la galería. Esta contiene **43 animaciones y 16 diseños estáticos aprobados**, repartidos en 32 páginas. Seleccionar una escena individual y pulsar **F6** para verla sola.

- **Espacio:** pausar/reanudar sin reiniciar el frame.
- **Z:** alternar sprites a 1×/2×, manteniendo su apoyo en el suelo.
- **Izquierda/derecha:** cambiar de página, con vuelta al principio/final.
- **R:** repetir desde el primer frame; si está en pausa, permanece pausado.
- Viewport **320×180**, ventana inicial **960×540**, escalado entero y filtro nearest. Los títulos indican frames y FPS; el contador permite ver el avance real.
- La perforadora comienza a **1×** para que el sprite de 96×64 no tape los títulos. A 2× se ocultan los rótulos de detalle para evitar solaparlos; sigue visible el número de página y de frame.
- Las páginas de objetos son estáticas: se navegan con flechas, pero **Espacio, Z y R no tienen función** en ellas. Las escalas de presentación no fijan medidas de gameplay.
- **T:** abrir la prueba técnica de terreno Ferruna 16×16; **G** regresa a la galería. Es una escena adicional, no una página nueva ni el controlador jugable de Nico.
- **L:** abrir la primera sala de recorrido con Nico; **Esc/G** regresa. En la sala: flechas para moverse/saltar/agacharse, S correr, A disparar, D panel, R reiniciar. Abajo con dirección desplaza agachado; sin dirección permanece quieto.

Desde la raíz del repositorio:

```bash
godot --headless --import --path animaciones
godot --path animaciones
```

## Escenas

| Escena | Contenido |
|---|---|
| `scenes/galeria.tscn` | Inicio; páginas 1–4 Nico, 5–8 guardia, 9–12 autómata, 13–14 Brakk, 15–21 perforadora, 22–26 NPC, 27 nave y 28–32 objetos |
| `scenes/nico_idle.tscn` | Nico V2, idle de 4 frames a 6 FPS en bucle |
| `scenes/nico_walk.tscn` | Nico V2, caminar de 8 frames a 10 FPS en bucle |
| `scenes/nico_run.tscn` | Correr, 8 frames a 14 FPS en bucle |
| `scenes/nico_jump.tscn` | Salto, 4 poses a 8 FPS; acción sin bucle de recurso |
| `scenes/nico_attack.tscn` | Disparo y destello, 5 frames a 12 FPS; acción sin bucle de recurso |
| `scenes/nico_dodge.tscn` | Esquiva baja aprobada, con rodillas corregidas, 6 frames a 12 FPS; acción sin bucle de recurso |
| `scenes/nico_hurt.tscn` | Recibir daño, 2 frames a 10 FPS; acción sin bucle de recurso |
| `scenes/guardia_idle.tscn` | Guardia: idle, 4 frames a 6 FPS, bucle |
| `scenes/guardia_walk.tscn` | Guardia: patrulla, 8 frames a 8 FPS, bucle |
| `scenes/guardia_anticipation.tscn` | Guardia: preparación de lanza, 3 frames a 8 FPS, acción |
| `scenes/guardia_attack.tscn` | Guardia: estocada, 4 frames a 12 FPS, acción |
| `scenes/guardia_recovery.tscn` | Guardia: recuperación, 3 frames a 10 FPS, acción |
| `scenes/guardia_hurt.tscn` | Guardia: daño, 2 frames a 10 FPS, acción |
| `scenes/guardia_defeat.tscn` | Guardia: desarme y caída aprobados, 8 frames a 8 FPS, acción |
| `scenes/automata_idle.tscn` | Reposo, 4 frames a 6 FPS, bucle |
| `scenes/automata_move.tscn` | Desplazamiento, 4 frames a 10 FPS, bucle |
| `scenes/automata_anticipation.tscn` | Preparación, 3 frames a 8 FPS, acción |
| `scenes/automata_attack.tscn` | Pinza, 5 frames a 12 FPS, acción |
| `scenes/automata_recovery.tscn` | Recuperación, 3 frames a 10 FPS, acción |
| `scenes/automata_hurt.tscn` | Daño, 2 frames a 10 FPS, acción |
| `scenes/automata_deactivate.tscn` | Desactivación, 5 frames a 8 FPS, acción |
| `scenes/brakk_idle.tscn` | Brakk: reposo, 4 frames a 6 FPS, bucle |
| `scenes/brakk_talk.tscn` | Brakk: conversación, 4 frames a 6 FPS, bucle |
| `scenes/brakk_capture.tscn` | Brakk: rendición corregida, 4 frames a 6 FPS, acción |
| `scenes/perforadora_idle.tscn` | Perforadora: reposo, 4 frames a 6 FPS, bucle |
| `scenes/perforadora_running.tscn` | Perforadora: funcionamiento, 4 frames a 8 FPS, bucle |
| `scenes/perforadora_anticipation.tscn` | Perforadora: preparación, 4 frames a 8 FPS, acción |
| `scenes/perforadora_charge.tscn` | Perforadora: embestida, 4 frames a 12 FPS, acción |
| `scenes/perforadora_recovery.tscn` | Perforadora: recuperación, 4 frames a 8 FPS, acción |
| `scenes/perforadora_exposed.tscn` | Perforadora: núcleo vulnerable, 4 frames a 6 FPS, bucle |
| `scenes/perforadora_deactivate.tscn` | Perforadora: desactivación, 5 frames a 6 FPS, acción |
| `scenes/dorna_idle.tscn` / `dorna_gesture.tscn` | Dorna: reposo y tablilla |
| `scenes/mara_idle.tscn` / `mara_gesture.tscn` | Mara: reposo y formularios |
| `scenes/bixo_idle.tscn` / `bixo_gesture.tscn` | Bixo: reposo y herramienta |
| `scenes/ena_idle.tscn` / `ena_gesture.tscn` | Ena: reposo y receptor |
| `scenes/veyr_rusk_idle.tscn` / `veyr_rusk_gesture.tscn` | Veyr como Rusk: reposo y ofrecimiento |
| `scenes/cuota37_cruise.tscn` | La Cuota 37: vuelo, 4 frames a 8 FPS, bucle |
| `scenes/cuota37_boost.tscn` | La Cuota 37: impulso, 6 frames a 10 FPS, acción |
| `scenes/objetos_ferruna_1.tscn` | Núcleo, cargamento y caja; muestra estática |
| `scenes/objetos_ferruna_2.tscn` | Compuerta cerrada/abierta; muestra estática |
| `scenes/objetos_ferruna_3.tscn` | Panel y acceso inactivos/activos; muestra estática |
| `scenes/objetos_ferruna_4.tscn` | Plataforma, lámpara, señal e indicador; muestra estática |
| `scenes/objetos_ferruna_5.tscn` | Tubería, codo, unión y ejemplo de empalme; muestra estática |
| `scenes/terreno_ferruna.tscn` | Terreno 16×16 aprobado: composición con TileMapLayer, catálogo de 64 tiles y sonda física |
| `scenes/ferruna_sala_01.tscn` | Primera sala de mina: 800px, plataformas, cámara, compuerta y primer combate experimental |
| `scenes/ferruna_sala_02.tscn` | Ascensor de mina, dos rellanos y conexiones a S1 y S3 |
| `scenes/ferruna_sala_03.tscn` | Depósito ferroviario, un autómata y cargamento examinable; conexión con S4 |
| `scenes/ferruna_sala_04.tscn` | Arena de prueba de Brakk: perforadora con dos ataques y núcleo vulnerable |
| `scenes/nico_sala.tscn` | Cuerpo y controlador provisional de recorrido, reutiliza el SpriteFrames canónico |

Cada personaje comparte su `SpriteFrames` entre sus escenas. **43 animaciones y 191 frames** mediante `AtlasTexture`, sin redibujar ni reescalar los PNG:

| Personaje | Recurso | Frames | Celda | Offset, `centered=false` |
|---|---|---:|---|---|
| Nico V2 | `assets/nico_v2/nico_v2.tres` | 37 | 32×48 | `(-16,-48)` |
| Guardia | `assets/guardia/guardia.tres` | 32 | 80×48 | `(-40,-48)` |
| Autómata | `assets/automata/automata.tres` | 26 | 48×40 | `(-24,-39)` |
| Brakk | `assets/brakk/brakk.tres` | 12 | 28×32 | `(-14,-32)` |
| Perforadora | `assets/perforadora/perforadora.tres` | 29 | 96×64 | `(-48,-63)` |
| Dorna | `assets/dorna/dorna.tres` | 9 | 28×32 | `(-14,-32)` |
| Mara | `assets/mara/mara.tres` | 9 | 32×48 | `(-16,-48)` |
| Bixo | `assets/bixo/bixo.tres` | 9 | 32×40 | `(-16,-40)` |
| Ena | `assets/ena/ena.tres` | 9 | 32×48 | `(-16,-48)` |
| Veyr como Rusk | `assets/veyr_rusk/veyr_rusk.tres` | 9 | 32×48 | `(-16,-48)` |
| La Cuota 37 | `assets/cuota37/cuota37.tres` | 10 | 64×32 | `(-40,-16)` |

El guardia conserva el sprite original de **32×40**, situado en `(24,8)` dentro de su celda; el margen acomoda la lanza. **No recortar ese margen ni interpretarlo como hitbox corporal.** Ambos personajes usan la misma escala visual del visor, sin agrandar al guardia para llenar el lienzo.

El autómata conserva su sprite 24×32 en `(12,8)` y una fila transparente bajo las orugas: el anclaje es `(24,39)`, no el alto de celda. Tampoco usar su margen como hitbox.

La perforadora reserva la fila `y=63` transparente; su apoyo real es `y=62` y su anclaje `(48,63)`. El tamaño de celda no es una hitbox. El banco usa las versiones corregidas de las bandas de las orugas y la rendición de Brakk.

La Cuota 37 conserva su casco original de 48×32 en `(16,0)` dentro de una celda de 64×32. El anclaje `(40,16)` corresponde al centro del casco, no al centro de la celda; el margen es para las estelas, no una hitbox. La vista espacial no muestra línea de suelo.

Páginas: 1 idle/caminar de Nico; 2 correr/salto; 3 disparo/esquiva; 4 daño; **5 idle/patrulla del guardia; 6 preparación/estocada; 7 recuperación/daño; 8 desarme; 9 reposo/marcha del autómata; 10 preparación/pinza; 11 recuperación/daño; 12 desactivación**.

**13** reposo/conversación de Brakk; **14** rendición; **15–21** reposo, funcionamiento, preparación, embestida, recuperación, núcleo y desactivación de la perforadora. Cada animación de la máquina tiene página propia para conservar espacio visible.

**22–26:** Dorna, Mara, Bixo, Ena y Veyr como Rusk, una página por personaje con reposo de 4 frames a 6 FPS en bucle y gesto de 5 frames a 8 FPS sin bucle. La etiqueta visible «Rusk» representa a Veyr con su apariencia, no una animación del director auténtico.

**27:** vuelo e impulso de La Cuota 37. No se produjo animación de impacto por decisión del propietario.

**28–32:** los 16 PNG aprobados de objetos de Ferruna. No hay interacciones, colisiones ni medidas finales; la galería es un catálogo visual, no una escena de nivel.

Los ciclos de locomoción/reposo usan `LOOP_LINEAR`. Las acciones conservan `LOOP_NONE`; **solo el visor** las repite tras una pausa de 0,35s para facilitar la revisión. Espacio también congela esa espera. El desarme se repite únicamente para inspeccionarlo, no implica que el enemigo se reactive en gameplay. No hay física de salto, desplazamiento, IA, hitboxes, proyectiles ni salud implementados.

**Fuentes artísticas canónicas:** `../art/nico/v2/`, `../art/ferruna/guardia/`, `../art/ferruna/automata/`, `../art/brakk/animaciones/`, `../art/npc_ferruna_hub/`, `../art/cuota37/animaciones/` y `../art/ferruna/objetos/`. Los PNG locales son copias exactas de sus exports de Pixelorama; los `.pxo` no se duplican en el proyecto Godot.

Los scripts de sincronización copian los exports aprobados y generan cada `.tres`, conservando frames, FPS y bucles. Desde la raíz:

```bash
python animaciones/tools/sync_nico_v2.py --check
python animaciones/tools/sync_guardia.py --check
python animaciones/tools/sync_automata.py --check
python animaciones/tools/sync_brakk.py --check
python animaciones/tools/sync_npc_ferruna_hub.py --check
python animaciones/tools/sync_cuota37.py --check
python animaciones/tools/sync_objetos_ferruna.py --check
python animaciones/tools/sync_terreno_ferruna.py --check
python animaciones/tools/sync_fondos_ferruna.py --check
```

Sin `--check`, sincroniza los exports; usarlo únicamente después de aprobar cambios artísticos y reimportar luego en Godot.

**Autómata incorporado tras aprobación del propietario:** sus ciclos de reposo/marcha usan `LOOP_LINEAR`; las otras cinco acciones, `LOOP_NONE`. La desactivación se repite solo para revisión, no implica reactivación del enemigo.

## Añadir nuevas animaciones

1. Crear y validar la animación en Pixelorama con fuente `.pxo` y PNG/spritesheet en `art/`.
2. Copiar el export aprobado a `assets/<personaje>/` e importarlo.
3. Crear o ampliar su `SpriteFrames`, respetando tamaño, FPS y anclaje.
4. Añadir una escena independiente siguiendo las de Nico y, cuando corresponda, incorporarla a la galería.
5. Probar reproducción y aspecto real antes de darla por integrada. **No crear otro `project.godot` por personaje o animación.**

## Pruebas

```bash
godot --headless --path animaciones --script res://tests/validar_animaciones.gd
```

Comprueba las 32 páginas, las 43 escenas de animación y cinco estáticas: recursos, tamaños originales de PNG, anclajes, frames, atlas, FPS, bucles y acciones, controles y navegación; además verifica que el catálogo no incluya colisiones. Los tamaños comprobados describen los PNG, no son medidas de juego. Ejecutado sin errores en Godot 4.7.2.

También se revisaron visualmente las páginas de Nico y las cuatro del guardia mediante Godot MCP, incluida la extensión máxima de la lanza y el desarme. Controles probados con entradas reales simuladas, sin errores en los logs. Los recursos históricos de Nico anterior permanecen en `art/`, pero no se cargan aquí.
Las cuatro páginas del autómata también se revisaron mediante capturas de Godot MCP, con pruebas de navegación, pausa, repetición y escala; logs finales sin errores.
Brakk y la perforadora: reproducción y controles verificados en las diez escenas y nueve páginas por pruebas headless; capturas de rendición y preparación, escalas y controles simulados por Godot MCP sin errores finales.
Las cinco páginas de Dorna y el hub se revisaron mediante capturas y entradas simuladas; los diez exports son copias exactas de los aprobados.
La página de La Cuota 37 y sus dos escenas se verificaron con pruebas headless, captura de Godot MCP y entradas simuladas. No implementan la nave jugable.
Las cinco páginas de objetos se revisaron visualmente con Godot MCP y entradas de navegación; las pruebas verifican las 16 texturas y sus estados sin implementar lógica de interacción.

## Terreno Ferruna 16×16 — prueba técnica

El propietario eligió y autorizó integrar el conjunto A de `art/ferruna/terreno/`. El atlas local es una copia exacta del PNG de Pixelorama y `ferruna_16.tres` contiene sus 64 celdas con polígonos explícitos. La alternativa de 32×32 **no se carga**. Las 32 páginas de la galería y sus pruebas permanecen intactas; este banco incluye ahora, aparte, colisiones de terreno de prueba, no gameplay de personajes.

Ejecutar **T desde la galería** o:

```bash
godot --path animaciones --scene res://scenes/terreno_ferruna.tscn
```

- **Tab:** composición / catálogo numerado de los 64 tiles.
- **C:** mostrar/ocultar los polígonos de colisión reales.
- **D:** alternar **mina A / depósito B** con sus fondos aprobados y raíles sobre el mismo suelo.
- **P:** activar/pausar parallax de prueba; apagado por defecto. **F:** alternar marco. **B:** fondo aprobado/neutro.
- **N:** revisar siete grupos de poses de Nico/guardia/autómata; no ejecuta ataques ni cambia reglas de gameplay.
- **Flechas:** mover la sonda teal de 8×12; **Espacio:** salto de prueba; **R:** reiniciar.
- **G:** volver a la galería.

Nico, guardia y autómata se muestran con animaciones/anclajes canónicos y escala 1×. **No se controlan ni tienen hitboxes.** Las plataformas son estáticas; la sonda sirve para detectar huecos, atascos y superficies desalineadas, no para validar la sensación de control del protagonista.

Colisiones: roca y base/foso 16×16; pasarelas 16×8; cubiertas del elevador 16×10. Paredes, raíles, soportes y mecanismos sin colisiones. Las plataformas son sólidas por ambos lados; las reglas de atravesado y movimiento se decidirán con el gameplay. La decoración se compone en una capa sin colisiones. Los raíles se desplazan 4px hacia arriba para alinear su línea de rodadura con el suelo; las vigas se colocan bajo la cubierta de 8px sin huecos.

```bash
python animaciones/tools/sync_terreno_ferruna.py
godot --headless --import --path animaciones
python animaciones/tools/sync_terreno_ferruna.py --check
godot --headless --path animaciones --script res://tests/validar_terreno_ferruna.gd
```

Resultado: **397 comprobaciones, cero fallos**, además de la regresión de animaciones. Comprueba 64 celdas y polígonos, raycasts, empalmes de cubierta, ausencia de colisión en el margen transparente, caída y recorrido de un cuerpo, techo de la pasarela, anclajes y entradas. Revisión de capturas e inputs por MCP en Godot 4.7.2 completada. [Evidencias iniciales de terreno con fondo neutro](../docs/niveles/evidencias/terreno-ferruna/). La escena incorpora ahora los fondos aprobados siguientes; todavía no es un nivel listo.

## Fondos por capas — A mina / B depósito

Fuentes originales en `art/ferruna/fondos/`, diez PNG 640×180 copiados exactamente a `assets/ferruna_fondos/`. `scripts/fondo_ferruna.gd` crea cinco planos **Parallax2D**, con sprites sin centrar a 1×, nearest y repetición horizontal de 640px. No se importa un composite aplanado. Atmósfera, caverna, industria y cristales se dibujan detrás del terreno; el marco va encima de actores y debajo del HUD.

Movimiento técnico de ida/vuelta: factores 0 / 0,125 / 0,25 / luz según soporte / 0,5. Cristales A acompañan a la caverna, lámparas B a la industria. Desplazamientos cuantizados a píxeles nativos. Se aplican a `scroll_offset` con `ignore_camera_scroll=true` y `scroll_scale=Vector2.ONE`: **no hay Camera2D ni seguimiento jugable** en este banco. P está inicialmente desactivado y puede pausarse sin reiniciar; R reinicia también el encuadre. Marco y fondo se pueden ocultar de forma independiente. El catálogo no muestra fondos por encima de sus tiles.

```bash
python animaciones/tools/sync_fondos_ferruna.py
godot --headless --import --path animaciones
python animaciones/tools/sync_fondos_ferruna.py --check
godot --headless --path animaciones --script res://tests/validar_fondos_ferruna.gd
```

**2.185 comprobaciones sin fallos**: cinco planos por variante, tamaño/orden/alfa, ausencia de física, marco libre, repetición, offsets enteros positivos/negativos, anclaje de luz/soporte, frames de las 21 animaciones de referencia, controles y conservación del terreno. La regresión de las 32 páginas del banco también pasa.

Se revisaron catorce capturas, siete poses representativas de Nico/guardia/autómata por zona, a 320×180 ampliado entero 3×. Las poses ancladas no equivalen a jugar sus acciones. La vuelta común de parallax a offsets 0/5120 produjo **el mismo viewport píxel a píxel**, con referencias congeladas; unión y movimiento también revisados visualmente. [Composición A/B, empalme y contraste](../docs/niveles/evidencias/fondos-ferruna/). Fuentes artísticas y reglas físicas del terreno intactas. Esta escena técnica no implementa gameplay de personajes; la primera sala descrita debajo sí conecta movimiento e interacción, todavía sin IA, combate ni ascensor móvil.

## Primera sala de recorrido — L desde la galería

> **Registro histórico de la primera versión:** los controles, alcances y pendientes de esta sección fueron superados; consulta los controles actuales al principio.

**Actualización:** combate experimental con un guardia, descrito en [`ferruna-recorrido.md`](../docs/niveles/ferruna-recorrido.md). J salta, K dispara y mantener L agacha; con dirección se desplaza agachado. Tres puntos de salud y R reintenta. Las notas de implementación inicial que siguen son históricas en lo referente a controles y ausencia de combate.

**Excepción al banco visual anterior:** `scenes/ferruna_sala_01.tscn` sí tiene movimiento de Nico y una interacción funcional. La escena técnica T sigue siendo independiente y conserva su sonda. La galería mantiene sus 32 páginas.

```bash
godot --path animaciones --scene res://scenes/ferruna_sala_01.tscn
godot --headless --path animaciones --script res://tests/validar_sala_01.gd
```

- **A/D o flechas:** caminar 64px/s; **Shift:** correr 112px/s; **Espacio:** salto (200px/s inicial, gravedad 500px/s²). Valores de prueba; no controles definitivos.
- **E:** activar el panel al alcance, cambiar sus estados y abrir la compuerta. **R:** reinicio completo desde entrada con puerta cerrada. **Esc/G:** galería.
- Terreno nativo guardado en TileMapLayer 16×16: escalón de 16px, pasarela a 32px y desnivel no letal de 16px. No plataformas móviles aún.
- Cuerpo provisional 14×40 anclado a pies, separado del arma; sprite original 32×48 a 1×, reflejo, ciclos de locomoción y fases de salto/aterrizaje. Sin doble salto; coyote/buffer de 0,10/0,12s. No hurtbox, disparo, esquiva ni salud.
- **Camera2D real**, limitada a la sala de 800×180, redondeada y sin suavizado. El fondo A se monta en CanvasLayer y recibe el avance real de cámara, reutilizando el componente de fondos; marco separado bajo HUD. El visor T continúa sin cámara de gameplay.
- Apoyo de recuperación x512 tras el desnivel; caída fuera de pantalla vuelve al apoyo sin inventar un sistema de muerte. El final de sala **no** completa un contrato ni carga el ascensor pendiente.

**33 comprobaciones sin fallos**, con recorrido completo por teclado (único teletransporte: inyección explícita de caída para probar recuperación). Incluye reflejo, carrera, salto sin doble salto, plataformas, desnivel, cámara/parallax, colisión de compuerta, E, salida y reinicio. Regresiones del banco, terreno y fondos intactas. Capturas e inputs MCP reales revisados en Godot 4.7.2, logs finales sin errores. [Evidencias](../docs/niveles/evidencias/sala-01/) y [bosquejo de las cuatro zonas](../docs/niveles/ferruna-recorrido.md).

`tools/construir_sala_01.gd` es la receta del trazado inicial; **no se ejecuta durante juego/tests** y regenerarla sobrescribe únicamente esa escena. Revisar cualquier edición manual del mapa antes de usarla. Fuentes artísticas sin cambios. No hay aún guardia funcional, combate, Dorna/diálogos, ascensor, depósito ni arena construidos. Antes de ampliar el recorrido: revisión humana del control y primer guardia en esta sala.

## Registro histórico de las salas S2–S4

> Los apartados siguientes conservan el estado y los controles registrados en cada etapa; están superados. Para jugar, usa «Controles y llegada actuales» y «Vertical inicial de Ferruna» al principio de este documento.

## S2 — ascensor de Ferruna

Desde la compuerta abierta de S1, avanzar a la derecha carga S2; desde la entrada inferior de S2, ir a la izquierda vuelve a S1. Salud, compuerta y estado del guardia se conservan entre salas durante la prueba. **E** sobre el ascensor lo mueve al otro rellano; E junto a un panel llama la plataforma si está en el otro piso. **R** reinicia S2; Esc/G vuelve a la galería. El extremo superior conecta con el depósito S3.

```bash
godot --path animaciones --scene res://scenes/ferruna_sala_02.tscn
godot --headless --path animaciones --script res://tests/validar_sala_02.gd
```

**28 comprobaciones de S2, 34 de S1 y 22 de combate sin fallos**, más regresión de la galería. Ver [recorrido, detalles y evidencias](../docs/niveles/ferruna-recorrido.md). La receta `tools/construir_sala_02.gd` sobrescribe la escena S2 si se ejecuta; no regenerar sin revisar ediciones manuales. S2 está aprobada por el propietario; el jefe aún no está implementado.

## S3 — depósito ferroviario

El propietario aprobó S2. Su salida superior conecta ahora con S3 y desde S3 se puede regresar por la izquierda; salud y estado de guardia/autómata se conservan durante el recorrido. En el depósito hay un autómata de pinza y un cargamento que puede examinarse con **E**. La salida derecha es una antesala de prueba: no completa el contrato ni carga al jefe.

```bash
godot --path animaciones --scene res://scenes/ferruna_sala_03.tscn
godot --headless --path animaciones --script res://tests/validar_sala_03.gd
```

23 comprobaciones de S3, 28 de S2, 34 de S1 y 22 de combate. La receta `tools/construir_sala_03.gd` sobrescribe S3 si se ejecuta; revisar cualquier edición manual antes. [Detalles y evidencias](../docs/niveles/ferruna-recorrido.md). S3 aprobada por el propietario.

## S4 — arena y combate de Brakk

La salida derecha de S3 carga S4; desde el extremo izquierdo de S4 puede regresarse. Esquivar los avisos de embestida/taladro y disparar con K al núcleo **desde detrás** durante la ventana marcada. Tras desactivar la máquina, E cerca de Brakk lo captura; volver al cargamento en S3 y pulsar E recupera los núcleos y marca el contrato terrestre como resuelto. R en S4 reinicia el jefe y borra la resolución. El chasis todavía no bloquea físicamente a Nico; no hay regreso a la Oficina ni pago implementados.

```bash
godot --path animaciones --scene res://scenes/ferruna_sala_04.tscn
godot --headless --path animaciones --script res://tests/validar_sala_04.gd
```

29 comprobaciones de S4 y regresiones de salas anteriores. La receta `tools/construir_sala_04.gd` sobrescribe S4. [Reglas, limitaciones y evidencias](../docs/niveles/ferruna-recorrido.md). Falta revisión humana del combate.

Resolución terrestre: `godot --headless --path animaciones --script res://tests/validar_resolucion_ferruna.gd` — 20 comprobaciones. [Detalles y evidencias](../docs/niveles/ferruna-recorrido.md#11-captura-y-resolución-terrestre).

**Próxima sesión:** el propietario revisará y validará primero esta versión, desde el combate de S4 hasta la captura y recuperación del cargamento en S3. Ver [guía de revisión](../docs/niveles/ferruna-recorrido.md#12-cierre-de-sesión--próxima-revisión-del-propietario). La colisión del chasis sigue pendiente; no hay retorno a la Oficina ni pago implementados.
