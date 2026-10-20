# Autómata de carga modificado — animaciones V1 aprobadas e integradas

**Siete animaciones aprobadas explícitamente por el propietario e integradas en Godot el 2026-10-20.** El diseño aprobado [`../automata_carga.pxo`](../automata_carga.pxo), las fuentes `.pxo` y sus PNG permanecen intactos.

## Proyectos de revisión

| Fuente editable | Tag / acción | Frames | FPS | Uso futuro |
|---|---|---:|---:|---|
| `automata_idle.pxo` | `idle` — reposo/funcionamiento | 4 | 6 | Pulso de núcleo y pequeño escaneo del visor |
| `automata_move.pxo` | `move` — desplazamiento | 4 | 10 | Orugas rodando y leve vibración mecánica |
| `automata_anticipation.pxo` | `anticipation` — preparación | 3 | 8 | Recoger el brazo, abrir pinza y cargar el núcleo |
| `automata_attack.pxo` | `attack` — ataque de pinza | 5 | 12 | Extensión, cierre de mordazas y comienzo de retirada |
| `automata_recovery.pxo` | `recovery` — recuperación | 3 | 10 | Retraer el brazo y recuperar la postura original |
| `automata_hurt.pxo` | `hurt` — recibir daño | 2 | 10 | Sacudida breve y variación del núcleo |
| `automata_deactivate.pxo` | `deactivate` — desactivación | 5 | 8 | Fallo, pérdida de energía y brazo caído, sin explosión |

**26 frames** en total. Reposo y desplazamiento son ciclos; las otras cinco son acciones de una ejecución. Sus bucles de revisión en Pixelorama no definen todavía estados de IA, daño, alcance, desplazamiento físico ni reactivación.

## Escala, apoyo y capas

- Celda común **48×40 RGBA**, transparente y sin antialiasing.
- Sprite aprobado **24×32**, colocado en `(12,8)` sin reescalarlo. El margen permite extender la pinza completa.
- **Anclaje `(24,39)`, no `(24,40)`**: el PNG original reserva una fila transparente bajo las orugas. El último píxel de apoyo está en `y=38` y la fila `y=39` permanece vacía en todos los frames.
- Para la futura integración, usar offset `(-24,-39)` con `centered=false`; no recortar los cels ni utilizar todo el lienzo como hitbox corporal.
- Paleta original de **12 colores opacos**, outline oscuro de 1px y luz superior izquierda.
- **Tres capas editables:** orugas/ruedas, chasis/núcleo/visor y brazo/pinza.

## Lectura del movimiento

- Las ruedas cambian de fase y las bandas superior/inferior se desplazan en sentidos opuestos. No se pinta la traslación del enemigo sobre el escenario.
- La pinza tiene dos mordazas articuladas: se abre antes del alcance y después cierra, sin escalar una silueta entera. El antebrazo muestra el tramo telescópico.
- El núcleo aumenta de brillo en la preparación y el ataque, usando únicamente sus tonos originales.
- En la desactivación, el núcleo y el visor pierden todos sus colores de energía teal; quedan reflejos grises, cabeza más baja y brazo relajado. Sin sangre, explosión ni piezas nuevas.
- Se conserva exactamente el enlace entre preparación/ataque y entre ataque/recuperación. Recuperación y daño vuelven al estático aprobado.
- Las filas inferiores de apoyo son idénticas al original en los 26 frames; no hay deriva de escala o suelo.

No se implementaron movimiento de mundo, IA, colisiones, ventanas de ataque, salud, sonidos ni reglas de desactivación.

## Archivos y validación

- `.pxo`: siete proyectos separados, con los tags y FPS de la tabla, abiertos en Pixelorama.
- `frames/`: PNG individuales y spritesheets de celdas constantes de 48×40.
- `previews/`: GIF a 8× y hojas de contacto a 4×. El gris es fondo de revisión, no parte del recurso. Los tiempos GIF se aproximan a centésimas; el `.pxo` conserva los FPS exactos.
- `previews/automata_combate_completo.gif`: preparación → ataque → recuperación concatenados, omitiendo los frames de enlace duplicados; es una ayuda de revisión, no una octava animación.

Capturas ampliadas y todos los frames revisados. Verificados tamaño, alfa binario, paleta, suelo fijo, margen de pinza, poses distintas, correspondencia frame/spritesheet, continuidad y apagado de la energía. En la línea de tiempo nativa de Pixelorama se comprobó el avance completo de los siete tags, sus FPS y tres capas. La verificación técnica no sustituye la aprobación artística del propietario.

## Repetibilidad

- `generar_animaciones.gd`: receta ejecutada **dentro de Pixelorama** con `eval_gdscript`, params `{mode, index, part: "tracks" | "body" | "arm"}`. La ruta `SOURCE` referencia el estático original de este entorno y debe ajustarse si se mueve el repositorio. No es un script del juego.
- `verificar_previews.py`: comprueba los exports reales y genera únicamente previews, sin dibujar sprites.

Desde la raíz:

```bash
python art/ferruna/automata/verificar_previews.py
```

Integrado en el proyecto único [`animaciones/`](../../../animaciones/README.md): `tools/sync_automata.py`, recurso `assets/automata/automata.tres`, siete escenas individuales y páginas 9–12. Verificados exports exactos, atlas, anclaje, FPS, bucles/acciones, pausa, repetición, escala y navegación mediante pruebas headless; cuatro páginas revisadas en capturas e inputs simulados, con logs finales sin errores. La repetición automática pertenece solo al visor; no hay IA ni combate implementados.
