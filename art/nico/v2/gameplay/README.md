# Nico V2 — animaciones de gameplay en revisión

**Correr, salto, disparo y daño aprobados visualmente por el propietario. Esquiva baja pendiente de rediseño y validación.** Solo Pixelorama por ahora: no exportar este lote al proyecto `animaciones/` durante el ajuste. El estático, idle y caminar aprobados se mantienen intactos.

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
- Esquiva propuesta como **evasión baja hacia delante**, no voltereta: baja el centro de gravedad, recoge el torso, estira una pierna atrás y conserva el arma al frente. La cabeza mantiene sus proporciones; el torso se pliega. Termina exactamente en el estático aprobado. No incluye desplazamiento de mundo, invulnerabilidad ni cambio de colisión; esas reglas quedan para gameplay tras validar el arte.
- Daño inclina cabeza/torso hacia atrás y cierra el ojo brevemente; cintura y pies permanecen fijos. El segundo frame recupera exactamente el estático. No incluye sangre, parpadeo de invulnerabilidad, pérdida de salud ni retroceso físico.
- La posición del lienzo es fija, pero los pies se levantan cuando corresponde; la suela de contacto permanece en `y=46` y el outline en `y=47`.
- FPS provisionales de revisión, no reglas de movimiento o combate. No hay todavía control de personaje ni hitboxes.

## Archivos y revisión

Fuentes `.pxo` junto a este README; frames y spritesheets en `frames/`; GIF y hojas de contacto en `previews/`. Los fondos grises de preview no forman parte del sprite. Los GIF aproximan los FPS por las limitaciones temporales del formato; Pixelorama conserva el FPS indicado.

Abrir el `.pxo` correspondiente y pulsar reproducir. El tag identifica la animación. Avance completo y bucle comprobados con el temporizador nativo de Pixelorama; las hojas de contacto permiten inspeccionar todos los frames.

**Las cinco animaciones quedan abiertas en pestañas separadas de Pixelorama.** Correr es un ciclo; salto son estados y las otras tres son acciones de una ejecución. Los bucles de revisión no fijan el comportamiento futuro en Godot. Correr, salto, disparo y daño ya están aprobados; falta validar el rediseño de piernas de la esquiva.

## Repetibilidad

- `generar_gameplay.gd`: receta ejecutada **dentro de Pixelorama** con `eval_gdscript`, params `{mode, index}`. Parte del estático aprobado y reutiliza los helpers de piernas/outline de `../generar_animaciones.gd`. `ROOT` apunta a este entorno y debe ajustarse si se mueve el repositorio.
- `verificar_previews.py`: verifica tamaño, transparencia, paleta, contenido frame/spritesheet, número de poses y fases de apoyo; solo genera previews a partir de los PNG ya exportados. Ejecutar desde la raíz: `python art/nico/v2/gameplay/verificar_previews.py`.
