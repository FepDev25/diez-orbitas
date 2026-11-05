# Nico V2 — animaciones de gameplay aprobadas e integradas

**Actualización:** la carrera revisada con menor elevación de la pierna trasera fue aprobada e integrada en S1. El proyecto, frames, atlas y receta de carrera corresponden a esta versión; los originales están en el historial de Git.

**Las cinco animaciones aprobadas visualmente por el propietario, incluida la última corrección de rodillas de la esquiva.** Integradas y probadas en el proyecto único [`../../../../animaciones/`](../../../../animaciones/README.md). El estático, idle y caminar aprobados se mantienen intactos.

| Archivo editable | Animación | Frames / FPS | Uso futuro |
|---|---|---|---|
| `nico_run_v2.pxo` | Correr | 8 / 14 | Bucle |
| `nico_jump_v2.pxo` | Salto | 4 / 8 | Poses: impulso, ascenso, caída, aterrizaje |
| `nico_attack_v2.pxo` | Disparo | 5 / 12 | Preparar, apuntar, disparar, recuperar, reposo; una ejecución |
| `nico_dodge_v2.pxo` | Esquiva baja | 6 / 12 | Entrada, descenso, evasión baja, recuperación; una ejecución |
| `nico_hurt_v2.pxo` | Recibir daño | 2 / 10 | Reacción al impacto y recuperación; una ejecución |

- Todos los cels conservan **32×48**, paleta de Nico V2, alfa binario, nearest y pies orientados a la derecha.
- Correr usa zancada mayor, rodillas flexionadas, mano libre oscilante, inclinación leve y dos fases sin apoyo: no es simplemente caminar más rápido.
- Salto separa anticipación, piernas recogidas en ascenso, extensión en caída y flexión al aterrizar. **No incluye el desplazamiento vertical del mundo:** la futura física moverá el personaje y seleccionará cada fase; el bucle de Pixelorama solo sirve para revisarlas.
- Disparo mantiene pies, cuerpo y cabeza estables; mueve brazo/pistola y aplica retroceso. El primer y último frame coinciden con el estático aprobado. **Dos capas editables:** cuerpo y destello; el destello compacto solo aparece en el tercer frame. No hay proyectil, daño ni cadencia implementados. El bucle de preview no implica disparo automático.
- Esquiva revisada como **agachado compacto con flexión natural de ambas rodillas**, no voltereta ni pierna recta estirada atrás: cadera baja, muslos hacia las rodillas adelantadas y pantorrillas recogidas hacia los tobillos. Rótulas, pliegues y superposición de los muslos separan visualmente los tramos de cada pierna. **Las botas permanecen idénticas al estático en los seis frames**, sin deslizarse. Cabeza, torso superior y arma no cambian respecto a la primera propuesta. Termina exactamente en el estático aprobado. No incluye desplazamiento de mundo, invulnerabilidad ni cambio de colisión; esas reglas quedan para gameplay tras validar el arte.
- Daño inclina cabeza/torso hacia atrás y cierra el ojo brevemente; cintura y pies permanecen fijos. El segundo frame recupera exactamente el estático. No incluye sangre, parpadeo de invulnerabilidad, pérdida de salud ni retroceso físico.
- La posición del lienzo es fija, pero los pies se levantan cuando corresponde; la suela de contacto permanece en `y=46` y el outline en `y=47`.
- FPS provisionales de revisión, no reglas de movimiento o combate. No hay todavía control de personaje ni hitboxes.

## Archivos y revisión

Fuentes `.pxo` junto a este README; frames y spritesheets en `frames/`; GIF y hojas de contacto en `previews/`. Los fondos grises de preview no forman parte del sprite. Los GIF aproximan los FPS por las limitaciones temporales del formato; Pixelorama conserva el FPS indicado.

Abrir el `.pxo` correspondiente y pulsar reproducir. El tag identifica la animación. Avance completo y bucle comprobados con el temporizador nativo de Pixelorama; las hojas de contacto permiten inspeccionar todos los frames.

**Las cinco animaciones tienen proyectos separados de Pixelorama.** Correr es un ciclo; salto son estados y las otras tres son acciones de una ejecución. Todas aprobadas por el propietario. En Godot, correr conserva el bucle y las cuatro acciones usan `LOOP_NONE`; el visor las repite después de una pausa de 0,35s, sin imponer ese comportamiento al futuro gameplay.

En la corrección de esquiva se sustituyó el raster de piernas descendente por tramos bidireccionales para dibujar la flexión. La pierna cercana pasa por delante del bajo de la chaqueta, manteniendo la unión del muslo bajo el cinturón; una pasada de contorno mantiene el estilo de 1px. Los cambios quedan en la zona inferior desde `y=33`, con el último frame intacto. Las otras cuatro animaciones aprobadas no se alteraron; la integración en Godot se hizo después de cerrar esta revisión.

**Ajuste localizado posterior, frames 3 y 4 de Pixelorama** (índices 2 y 3): rodillas bajadas de `y=36` a `y=38`; trazos de muslo y pantorrilla reducidos a 3px en esas dos poses. Se conserva la lógica del agachado, pero los pantalones ya no ascienden sobre la cintura ni forman una masa sobre el torso. El color de pantalón empieza en `y=37`; cabeza, arma, apoyos y los otros cuatro frames permanecen idénticos. **Ajuste final aprobado por el propietario.**

## Validación en Godot

Las cinco escenas `nico_run`, `nico_jump`, `nico_attack`, `nico_dodge` y `nico_hurt` se ejecutan por separado y desde la galería paginada de `animaciones/`. Comprobados visualmente los siete ciclos/acciones de Nico y, con pruebas headless, todos los frames, FPS, regiones, anclajes, finalización/bucle y controles. Los spritesheets copiados son idénticos en bytes a los canónicos. Las fuentes `.pxo` no se modificaron durante la integración.

## Repetibilidad

- `generar_gameplay.gd`: receta ejecutada **dentro de Pixelorama** con `eval_gdscript`, params `{mode, index}`. Parte del estático aprobado y reutiliza los helpers de piernas/outline de `../generar_animaciones.gd`. `ROOT` apunta a este entorno y debe ajustarse si se mueve el repositorio.
- `verificar_previews.py`: verifica tamaño, transparencia, paleta, contenido frame/spritesheet, número de poses y fases de apoyo; solo genera previews a partir de los PNG ya exportados. Ejecutar desde la raíz: `python art/nico/v2/gameplay/verificar_previews.py`.
