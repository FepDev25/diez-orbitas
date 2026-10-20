# Nico Varela — V2 definitiva

Personaje protagonista de *Diez Órbitas*. **El propietario aprobó Nico V2 como reemplazo definitivo del diseño anterior**, después de corregir ambos zapatos para apuntar a la derecha. La fuente de verdad actual es **[`v2/`](v2/README.md)**.

## Versión actual

| Pieza | Fuente en `v2/` | Estado |
|---|---|---|
| Estático 32×48 | `nico_static_v2.pxo` + PNG y preview 12× | **Aprobado**, reemplazo definitivo |
| Idle, 4 frames @6 FPS | `nico_idle_v2.pxo` + `frames/` | **Aprobado por el propietario** en Pixelorama |
| Caminar, 8 frames @10 FPS | `nico_walk_v2.pxo` + `frames/` | **Aprobado por el propietario** en Pixelorama |

Los GIF y hojas de contacto de `v2/previews/` y `v2/gameplay/previews/` permiten revisar las animaciones. **Las siete animaciones de V2 están aprobadas e integradas en [`../../animaciones/`](../../animaciones/README.md)**: idle, caminar, correr, salto, disparo, esquiva y daño, con galería paginada y escenas individuales.

**Animaciones de [`v2/gameplay/`](v2/gameplay/README.md) aprobadas**, incluida la esquiva con rodillas corregidas y pies fijos. Fuentes editables preservadas; spritesheets exportados al proyecto Godot y reproducción comprobada sin errores.

## Histórico conservado — no usar para nueva producción

Los archivos antiguos se conservan sin sobrescribirlos para no perder fuentes ni evidencia de la Fase 0.

| Pieza | Archivo fuente | Export | Notas |
|---|---|---|---|
| Sprite estático (aprobado V3.1) | `nico_static.pxo` | `nico_static.png` (32×48), `nico_static_12x.png` | Pose de combate lateral, vista derecha |
| Animación idle de combate | `nico_idle.pxo` (4 frames) | `frames/nico_idle_spritesheet.png`, `frames/nico_idle_0000..0003.png` | Respiración sutil, pies fijos, 6 FPS |
| Animación caminar | `nico_walk.pxo` (8 frames) | `frames/nico_walk_spritesheet.png`, `frames/nico_walk_0000..0007.png` | Rodilla + bob + brazo, 10 FPS |
| Propuesta estática llamada V4 durante la iteración | `v4/nico_static_v4.pxo` | `v4/nico_static_v4.png` (32×48), `v4/nico_static_v4_12x.png` | Con los pies corregidos, promovida a **V2** por petición del propietario. Usar `v2/`, no esta carpeta de propuesta |

## Godot (`godot/`) — versión anterior
- `idle/nico_idle_frames.tres` — SpriteFrames de Godot 4 (animación `idle`).
- `walk/nico_walk_walk_frames.tres` — SpriteFrames de Godot 4 (animación `walk`).
- Los `.tres` usan **rutas relativas**, así que deben viajar junto a sus PNG en la misma carpeta.
- Estos recursos corresponden al Nico anterior y se conservan como histórico, no como proyecto ejecutable. `godot_test/` fue eliminado; el único proyecto vigente es `../../animaciones/` con Nico V2.

## Diseño
- Identidad: pelo oscuro, chaqueta marrón con cuello de pelo claro, pantalón verde oliva, botas marrones, pistola futurista gris con célula turquesa.
- Tamaño: **32×48**, fondo transparente, outline oscuro de 1px, luz desde arriba-izquierda.

## Diseño V2
Chaqueta de cuero con solapas de pelo claro, camiseta gris azulada, pantalón oliva, botas de trabajo orientadas a la derecha, pelo oscuro y barba corta; pistola gris con célula teal y brazo flexionado. Mantiene 32×48, transparencia y outline de 1px con luz superior izquierda.
