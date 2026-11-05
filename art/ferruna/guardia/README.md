# Guardia contratado de Ferruna — paquete de animaciones V1

**Actualización:** el propietario aprobó la caída revisada de 8 frames, integrada en Godot y S1. Sustituye el desarme de 5 frames descrito históricamente abajo; el paquete suma 32 frames. Fuentes y pruebas en `art/revisiones_combate/` y `docs/niveles/ferruna-recorrido.md`.

**Las siete animaciones V1 están aprobadas visualmente por el propietario e integradas/probadas en Godot 4.7.2.** El estático aprobado [`../guardia.pxo`](../guardia.pxo), los `.pxo` y los PNG artísticos permanecen intactos.

## Proyectos aprobados

| Fuente editable | Animación / tag | Frames | FPS | Uso futuro |
|---|---|---:|---:|---|
| `guardia_idle.pxo` | `idle` — reposo | 4 | 6 | Bucle de respiración leve |
| `guardia_walk.pxo` | `walk` — patrulla | 8 | 8 | Bucle con apoyos alternos y lanza vertical |
| `guardia_anticipation.pxo` | `anticipation` — preparación | 3 | 8 | Bajar la lanza y apuntar antes de atacar |
| `guardia_attack.pxo` | `attack` — estocada | 4 | 12 | Avance corto del cuerpo y extensión de la lanza |
| `guardia_recovery.pxo` | `recovery` — recuperación | 3 | 10 | Retirar la lanza y volver a guardia |
| `guardia_hurt.pxo` | `hurt` — recibir daño | 2 | 10 | Reacción breve y retorno al reposo |
| `guardia_defeat.pxo` | `defeat` — caída aprobada | 8 | 8 | Desarme y caída al suelo, ojo cerrado |

**32 frames** en total. Los FPS son de revisión artística: no fijan aún velocidad, alcance, ventanas de daño o dificultad del enemigo. Preparación, ataque, recuperación, daño y desarme son acciones de una ejecución; sus bucles en Pixelorama sirven para inspeccionarlas, no son comportamiento de IA.

## Escala, anclaje y capas

- Todos los proyectos usan **80×48 RGBA**, fondo transparente y la paleta original de **16 colores opacos**.
- El sprite aprobado de **32×40 no se amplía**: se coloca en `(24,8)` dentro del lienzo común. El espacio adicional permite mostrar la estocada completa sin recortar la punta.
- **Anclaje común: `(40,48)`**; suela de apoyo en `y=46` y outline inferior en `y=47`.
- El reposo inicial coincide exactamente con el PNG aprobado, solo con el margen añadido. El diseño y la escala del guardia no cambian entre acciones.
- **Dos capas por proyecto:** lanza detrás, cuerpo/manos delante. La lanza no se estira al atacar: cambia de orientación y posición.
- Outline oscuro de 1px, luz superior izquierda, sin antialiasing ni colores nuevos.
- En Godot se conserva el margen mediante celdas `AtlasTexture` de 80×48 y offset `(-40,-48)`, con `centered=false`. **No recortar por contenido ni usar ese lienzo como hitbox corporal.** El cuerpo y el ataque necesitarán colisiones propias al implementar gameplay.

## Actuación y transiciones

- Patrulla a paso corto con rodillas articuladas, mano libre oscilante y lanza estable respecto al cuerpo.
- Preparación visible: lanza vertical → diagonal → horizontal, antes de extenderla.
- El último frame de preparación es idéntico al primero del ataque.
- El último frame del ataque es idéntico al primero de recuperación.
- Recuperación y daño terminan exactamente en el reposo aprobado.
- **Desarme no letal aprobado:** suelta la lanza y cae al suelo con el ojo cerrado, sin sangre.
- Se corrigieron el apoyo de la lanza al caer y la lectura de la rodilla en las poses de desarme.

No se implementaron desplazamiento en el mundo, IA, hitboxes, salud, señales de daño, sonidos ni lógica de derrota.

## Archivos y revisión

- `.pxo`: fuentes editables, abiertas en pestañas separadas de Pixelorama.
- `frames/`: PNG individuales y spritesheets, con celdas constantes de **80×48**.
- `previews/`: GIF a 6× y hojas de contacto a 3×. El fondo gris solo pertenece a las previews; los recursos son transparentes.
- Los GIF aproximan los tiempos a centésimas; los FPS exactos de revisión son los guardados en cada `.pxo`.
- `previews/guardia_combate_completo.gif`: vista concatenada de preparación → ataque → recuperación, eliminando frames duplicados de enlace. Es una ayuda de revisión, no una octava animación.

Se revisaron capturas ampliadas y todas las hojas de contacto. También se comprobó el avance de cada tag en la línea de tiempo nativa de Pixelorama, con sus frames, FPS y dos capas. La verificación técnica **no sustituye la aprobación artística del propietario**.

**Aprobación artística recibida para las siete animaciones.** En el proyecto único `animaciones/` hay escenas individuales `guardia_idle`, `guardia_walk`, `guardia_anticipation`, `guardia_attack`, `guardia_recovery`, `guardia_hurt` y `guardia_defeat`, además de las páginas 5–8 de la galería. Los PNG usados son copias idénticas a estos exports; cuerpo y lanza siguen editables por separado en los `.pxo`.

Idle/patrulla son bucles de recurso. Las otras acciones usan `LOOP_NONE`; el visor las repite después de 0,35s solo para revisarlas. Verificados en Godot tamaño, anclaje, atlas, FPS, recorrido de frames, finalización, pausa, repetición, escala y navegación; revisadas las cuatro páginas y la estocada máxima sin recortes, sin errores de ejecución.

## Repetibilidad y comprobaciones

- `generar_animaciones.gd`: receta original ejecutada dentro de Pixelorama mediante `eval_gdscript`, params `{mode, index, part: "body" | "weapon"}`. Para los tres últimos cuadros de caída revisada se utiliza además `art/revisiones_combate/guardia/caida.gd`; la receta original sola genera el desarme anterior de cinco cuadros. No es código del videojuego.
- `verificar_previews.py`: comprueba paleta, alfa binario, tamaño, número de poses, márgenes de la lanza, suelo, correspondencia frame/atlas, retorno al estático y continuidad entre acciones. Solo genera previews desde los exports reales.

Desde la raíz del repositorio:

```bash
python art/ferruna/guardia/verificar_previews.py
```

Revisión en Godot: abrir [`animaciones/project.godot`](../../../animaciones/project.godot), pulsar F5 y navegar a las páginas 5–8 con las flechas. Ver [controles y pruebas del visor](../../../animaciones/README.md). La producción, aprobación e integración de este paquete quedan cerradas en la checklist de Ferruna; la IA y el combate funcional siguen pendientes.
