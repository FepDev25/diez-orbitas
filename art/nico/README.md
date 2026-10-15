# Nico Varela — versiones guardadas (Fase 0)

Personaje protagonista de *Diez Órbitas*. Todas las piezas tienen **fuente editable de Pixelorama (`.pxo`) + PNG exportado**.

| Pieza | Archivo fuente | Export | Notas |
|---|---|---|---|
| Sprite estático (aprobado V3.1) | `nico_static.pxo` | `nico_static.png` (32×48), `nico_static_12x.png` | Pose de combate lateral, vista derecha |
| Animación idle de combate | `nico_idle.pxo` (4 frames) | `frames/nico_idle_spritesheet.png`, `frames/nico_idle_0000..0003.png` | Respiración sutil, pies fijos, 6 FPS |
| Animación caminar | `nico_walk.pxo` (8 frames) | `frames/nico_walk_spritesheet.png`, `frames/nico_walk_0000..0007.png` | Rodilla + bob + brazo, 10 FPS |

## Godot (`godot/`)
- `idle/nico_idle_frames.tres` — SpriteFrames de Godot 4 (animación `idle`).
- `walk/nico_walk_walk_frames.tres` — SpriteFrames de Godot 4 (animación `walk`).
- Los `.tres` usan **rutas relativas**, así que deben viajar junto a sus PNG en la misma carpeta.

## Diseño
- Identidad: pelo oscuro, chaqueta marrón con cuello de pelo claro, pantalón verde oliva, botas marrones, pistola futurista gris con célula turquesa.
- Tamaño: **32×48**, fondo transparente, outline oscuro de 1px, luz desde arriba-izquierda.

## Estado
Fase 0 **aprobada**. Próximos pasos y detalle en `../../docs/` y en `AGENTS.md` §3.5.
