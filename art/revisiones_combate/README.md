# Revisión de animaciones para S1

El propietario validó la sensación del primer combate y aprobó estas revisiones de la carrera de Nico y la caída del guardia. Las versiones aprobadas ya sustituyen los recursos canónicos y están integradas en Godot; esta carpeta conserva las propuestas originales.

## Nico: carrera

- `nico/nico_correr_propuesta.pxo`: 32×48, ocho frames, 14 FPS, una capa. Se redujo la elevación y extensión posterior de la pierna libre en ambas fases del ciclo, conservando la paleta y el torso.
- `nico/preview_4x.gif` y `nico/contacto.png`: vistas para revisión; `nico/nico_correr_spritesheet.png` y los ocho PNG son exportaciones.
- `nico/generar_correr.gd` conserva la receta de la variante, basada en la receta de gameplay existente.

## Guardia: caída

- `guardia/guardia_caida_propuesta.pxo`: 80×48, ocho frames, 8 FPS, dos capas separadas de lanza y cuerpo. Se prolonga el desarme original con tres poses que inclinan al guardia hacia el suelo y cierran el ojo; resolución no letal.
- `guardia/preview_4x.gif` y `guardia/contacto.png`: vistas de revisión; spritesheet y PNG individuales exportados.
- **Limitación visual:** las tres poses añadidas se generaron transformando el cuerpo original, no mediante un redibujado articulado. La caída puede sentirse rígida y el cuerpo se superpone visualmente a la lanza; necesita valoración y posiblemente corrección antes de considerarla natural o integrarla.
- `guardia/caida.gd` y `guardia/cuerpo_base.png` permiten reproducir los tres cels adicionales.

Ambos proyectos se guardaron y reabrieron en Pixelorama; sus spritesheets reexportados coinciden píxel a píxel con los exports. Se verificaron tamaños, ocho frames y transparencia. Los GIF son ayudas visuales; los FPS exactos están en los `.pxo`. Los recursos actualizados se probaron en la galería y S1; la pose final del guardia fue inspeccionada en Godot con frame forzado, además de comprobarse su reproducción completa por test automatizado.
