# La Cuota 37 — animaciones de viaje V1 para revisión

Dos propuestas originales hechas en Pixelorama a partir de `../cuota37_static.png`. **Pendientes de revisión y aprobación visual del propietario; no integradas en Godot.** El estático `.pxo` y PNG aprobados permanecen intactos.

| Archivo editable | Acción | Frames / FPS | Preview |
|---|---|---:|---|
| `cuota37_cruise.pxo` | Motores encendidos / vuelo | 4 / 8 | [Vuelo 6×](previews/cuota37_cruise_6x.gif) |
| `cuota37_boost.pxo` | Impulso de propulsión | 6 / 10 | [Impulso 6×](previews/cuota37_boost_6x.gif) |

Ambos motores tienen estelas teal que varían de longitud independientemente; el inferior conserva mayor longitud. El impulso se propone como una acción de una ejecución y comienza y termina exactamente en el primer frame de vuelo. El casco, su número y la posición de la nave permanecen fijos. No hay inclinación, desplazamiento físico, movimiento de cámara ni reglas de juego implementadas. El GIF repite la animación únicamente para facilitar la revisión.

## Escala y capas

- Celda común **64×32 RGBA**, con el estático aprobado de **48×32** colocado en `(16,0)` sin reescalar. El margen izquierdo acomoda el impulso sin recorte; no representa un casco de 64 píxeles.
- Centro del casco original `(24,16)` → ancla de referencia de la celda `(40,16)`. Cuando se integre en Godot, probar `centered=false` y offset `(-40,-16)` para que la estela no altere el centro de la nave; no usar todo el margen como colisión.
- Tres capas editables por proyecto: **motor superior**, **motor inferior** y **nave**. Paleta original, píxeles nítidos, alfa binario; fuentes de Pixelorama y exports en la misma carpeta.
- Las previews 6× usan un fondo oscuro para facilitar la revisión. El fondo no forma parte del PNG.
- La versión de viaje sigue siendo una representación arcade; la escala física del hangar queda pendiente.

## Verificación

`python art/cuota37/animaciones/verificar_animaciones.py` comprueba dimensiones, atlas, alfa y paleta, variación de ambos motores, conexión a las toberas, margen sin recorte, casco original inalterado y enlaces exactos entre vuelo e impulso. También verifica los GIF exportados y genera previews ampliadas y hojas de contacto. Los dos `.pxo` se reabrieron en Pixelorama y se comprobaron capas, tags, frames y FPS. Una verificación técnica no sustituye la aprobación artística ni una prueba de juego en Godot.

`generar_animaciones.gd` es la receta ejecutada dentro de Pixelorama mediante `eval_gdscript` con `source`, `action`, `part` e `index`; no forma parte del juego. **Impacto:** no producido porque sigue sin decidirse si la nave recibirá daño.
