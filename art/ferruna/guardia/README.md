# Guardia contratado de Ferruna — paquete de animaciones V1

**Siete propuestas producidas y verificadas técnicamente en Pixelorama, pendientes de aprobación visual del propietario. No integradas en Godot.** El estático aprobado [`../guardia.pxo`](../guardia.pxo) y su PNG permanecen intactos.

## Proyectos de revisión

| Fuente editable | Animación / tag | Frames | FPS | Uso futuro |
|---|---|---:|---:|---|
| `guardia_idle.pxo` | `idle` — reposo | 4 | 6 | Bucle de respiración leve |
| `guardia_walk.pxo` | `walk` — patrulla | 8 | 8 | Bucle con apoyos alternos y lanza vertical |
| `guardia_anticipation.pxo` | `anticipation` — preparación | 3 | 8 | Bajar la lanza y apuntar antes de atacar |
| `guardia_attack.pxo` | `attack` — estocada | 4 | 12 | Avance corto del cuerpo y extensión de la lanza |
| `guardia_recovery.pxo` | `recovery` — recuperación | 3 | 10 | Retirar la lanza y volver a guardia |
| `guardia_hurt.pxo` | `hurt` — recibir daño | 2 | 10 | Reacción breve y retorno al reposo |
| `guardia_defeat.pxo` | `defeat` — propuesta de desarme | 5 | 8 | Descenso a postura arrodillada y lanza en el suelo |

**29 frames** en total. Los FPS son de revisión artística: no fijan aún velocidad, alcance, ventanas de daño o dificultad del enemigo. Preparación, ataque, recuperación, daño y desarme son acciones de una ejecución; sus bucles en Pixelorama sirven para inspeccionarlas, no son comportamiento de IA.

## Escala, anclaje y capas

- Todos los proyectos usan **80×48 RGBA**, fondo transparente y la paleta original de **16 colores opacos**.
- El sprite aprobado de **32×40 no se amplía**: se coloca en `(24,8)` dentro del lienzo común. El espacio adicional permite mostrar la estocada completa sin recortar la punta.
- **Anclaje común: `(40,48)`**; suela de apoyo en `y=46` y outline inferior en `y=47`.
- El reposo inicial coincide exactamente con el PNG aprobado, solo con el margen añadido. El diseño y la escala del guardia no cambian entre acciones.
- **Dos capas por proyecto:** lanza detrás, cuerpo/manos delante. La lanza no se estira al atacar: cambia de orientación y posición.
- Outline oscuro de 1px, luz superior izquierda, sin antialiasing ni colores nuevos.
- Al integrar más adelante, conservar el anclaje y el margen: **no recortar por contenido ni usar el lienzo de 80×48 como hitbox corporal**. El cuerpo y el ataque necesitarán colisiones propias.

## Actuación y transiciones

- Patrulla a paso corto con rodillas articuladas, mano libre oscilante y lanza estable respecto al cuerpo.
- Preparación visible: lanza vertical → diagonal → horizontal, antes de extenderla.
- El último frame de preparación es idéntico al primero del ataque.
- El último frame del ataque es idéntico al primero de recuperación.
- Recuperación y daño terminan exactamente en el reposo aprobado.
- **Desarme no letal propuesto:** suelta la lanza y queda rendido en postura baja, sin sangre. Esta resolución visual está pendiente de aprobación; no añade una regla narrativa ni mecánica al contrato.
- Se corrigieron el apoyo de la lanza al caer y la lectura de la rodilla en las poses de desarme.

No se implementaron desplazamiento en el mundo, IA, hitboxes, salud, señales de daño, sonidos ni lógica de derrota.

## Archivos y revisión

- `.pxo`: fuentes editables, abiertas en pestañas separadas de Pixelorama.
- `frames/`: PNG individuales y spritesheets, con celdas constantes de **80×48**.
- `previews/`: GIF a 6× y hojas de contacto a 3×. El fondo gris solo pertenece a las previews; los recursos son transparentes.
- Los GIF aproximan los tiempos a centésimas; los FPS exactos de revisión son los guardados en cada `.pxo`.
- `previews/guardia_combate_completo.gif`: vista concatenada de preparación → ataque → recuperación, eliminando frames duplicados de enlace. Es una ayuda de revisión, no una octava animación.

Se revisaron capturas ampliadas y todas las hojas de contacto. También se comprobó el avance de cada tag en la línea de tiempo nativa de Pixelorama, con sus frames, FPS y dos capas. La verificación técnica **no sustituye la aprobación artística del propietario**.

## Repetibilidad y comprobaciones

- `generar_animaciones.gd`: receta ejecutada dentro de Pixelorama mediante `eval_gdscript`, params `{mode, index, part: "body" | "weapon"}`. Su ruta `SOURCE` apunta al PNG aprobado de este entorno y debe ajustarse si se mueve el repositorio. No es código del videojuego.
- `verificar_previews.py`: comprueba paleta, alfa binario, tamaño, número de poses, márgenes de la lanza, suelo, correspondencia frame/atlas, retorno al estático y continuidad entre acciones. Solo genera previews desde los exports reales.

Desde la raíz del repositorio:

```bash
python art/ferruna/guardia/verificar_previews.py
```

Siguiente paso: **validación o correcciones del propietario en Pixelorama**. Después, y solo cuando se autorice, incorporar estas animaciones al proyecto único [`animaciones/`](../../../animaciones/README.md). La checklist de Ferruna sigue abierta para revisión/aprobación e integración.
