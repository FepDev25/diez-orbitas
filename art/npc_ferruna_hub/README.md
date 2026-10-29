# Dorna y elenco del hub — paquete V1 aprobado e integrado

Diez animaciones originales producidas en Pixelorama a partir de los diseños estáticos aprobados. **Aprobadas por el propietario e integradas en `animaciones/`**, páginas 22–26 y diez escenas individuales. No modifican los diseños estáticos ni implementan NPC, diálogos o interacciones.

| Personaje | Celda | Reposo | Gesto propuesto |
|---|---|---|---|
| Dorna | 28×32 | [GIF 6×](dorna/previews/dorna_idle_6x.gif) | [Revisar tablilla](dorna/previews/dorna_gesture_6x.gif) |
| Mara | 32×48 | [GIF 6×](mara/previews/mara_idle_6x.gif) | [Revisar formulario](mara/previews/mara_gesture_6x.gif) |
| Bixo | 32×40 | [GIF 6×](bixo/previews/bixo_idle_6x.gif) | [Mover herramienta](bixo/previews/bixo_gesture_6x.gif) |
| Ena | 32×48 | [GIF 6×](ena/previews/ena_idle_6x.gif) | [Consultar receptor](ena/previews/ena_gesture_6x.gif) |
| Veyr como Rusk | 32×48 | [GIF 6×](veyr_rusk/previews/veyr_rusk_idle_6x.gif) | [Gesto de ofrecimiento](veyr_rusk/previews/veyr_rusk_gesture_6x.gif) |

**Reposo:** 4 frames a 6 FPS; ciclo sutil de 1 px del cuerpo, con pies fijos. **Gesto:** 5 frames a 8 FPS, con movimiento de 1–2 px de tablilla, herramienta, receptor o mano; vuelve al primer frame exacto. Los GIF repiten el gesto para revisarlo, no establecen reglas de gameplay. El movimiento es pequeño y no pretende ser una animación de caminar ni una acción física completa.

Cada proyecto `.pxo` tiene tres capas editables: `Apoyo`, `Cuerpo` y `Gesto` (la separación por rectángulo incluye parte del extremo del brazo). Las imágenes no se ampliaron: las previews con fondo gris son solo para inspección. Primer frame idéntico al estático aprobado; el frame final de cada gesto también coincide. `frames/` conserva PNG individuales y spritesheets; `previews/` incluye GIF nativos, GIF 6× y hojas de contacto.

**Identidad del director:** se usa únicamente `art/rusk/veyr_rusk_static.png`, la apariencia de Veyr bajo el rostro de Rusk. La cara viene compuesta en la capa `Cuerpo`; no se ha producido ni integrado una animación alternativa del Rusk auténtico. No se ha diseñado la forma verdadera de Veyr.

## Verificación

Desde la raíz, `python art/npc_ferruna_hub/verificar_animaciones.py` comprueba tamaños, primera pose, enlace del gesto con reposo, alfa binario, paleta, atlas, apoyo y que cada frame forme una sola silueta conectada. También verifica frames/duración de los GIF exportados por Pixelorama y regenera previews. Se reabrieron los diez `.pxo` en Pixelorama y se comprobaron capas, tags, frames y FPS.

`python animaciones/tools/sync_npc_ferruna_hub.py --check` compara las diez copias y los cinco recursos Godot con los exports aprobados. El banco completo de 41 animaciones pasó las pruebas headless en Godot 4.7.2; las cinco páginas nuevas se revisaron con capturas, navegación y controles simulados, sin errores finales. Los reposos usan `LOOP_LINEAR`; los gestos, `LOOP_NONE`, y se repiten únicamente en el visor.

`generar_animaciones.gd` es la receta ejecutada dentro de Pixelorama mediante `eval_gdscript`, con parámetros `source` (ruta absoluta del PNG), `actor`, `action`, `part` e `index`; no es código del juego. La verificación técnica no sustituye una revisión visual, especialmente de las uniones entre brazos y objetos.
