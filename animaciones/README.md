# animaciones — banco único de revisión en Godot

Único proyecto Godot del repositorio. Sustituye al antiguo `godot_test/`, eliminado por petición del propietario. Es un visor de arte animado, **no un prototipo de gameplay**.

## Abrir y reproducir

Importar `animaciones/project.godot` en **Godot 4.7.2** y pulsar **F5**. La galería muestra el idle y caminar de Nico V2 a la vez. Seleccionar una escena individual y pulsar **F6** para verla sola.

- **Espacio:** pausar/reanudar sin reiniciar el frame.
- **Z:** alternar sprites a 1×/2×, manteniendo su apoyo en el suelo.
- Viewport **320×180**, ventana inicial **960×540**, escalado entero y filtro nearest. Los títulos indican frames y FPS; el contador permite ver el avance real.

Desde la raíz del repositorio:

```bash
godot --headless --import --path animaciones
godot --path animaciones
```

## Escenas

| Escena | Contenido |
|---|---|
| `scenes/galeria.tscn` | Inicio; instancia las escenas de animación juntas |
| `scenes/nico_idle.tscn` | Nico V2, idle de 4 frames a 6 FPS en bucle |
| `scenes/nico_walk.tscn` | Nico V2, caminar de 8 frames a 10 FPS en bucle |

Los dos `AnimatedSprite2D` comparten `assets/nico_v2/nico_v2.tres`. Este recurso recorta frames de **32×48** mediante `AtlasTexture` de los spritesheets originales, sin redibujar ni reescalar los PNG.

**Fuente artística canónica:** `../art/nico/v2/`. Los PNG locales son copias de sus spritesheets exportados de Pixelorama. Los `.pxo` no se duplican en el proyecto Godot.

## Añadir nuevas animaciones

1. Crear y validar la animación en Pixelorama con fuente `.pxo` y PNG/spritesheet en `art/`.
2. Copiar el export aprobado a `assets/<personaje>/` e importarlo.
3. Crear o ampliar su `SpriteFrames`, respetando tamaño, FPS y anclaje.
4. Añadir una escena independiente siguiendo las de Nico y, cuando corresponda, incorporarla a la galería.
5. Probar reproducción y aspecto real antes de darla por integrada. **No crear otro `project.godot` por personaje o animación.**

## Pruebas

```bash
godot --headless --path animaciones --script res://tests/validar_animaciones.gd
```

Comprueba las tres escenas, tamaño y número de frames, FPS, reproducción completa, bucles y pausa. Ejecutado sin errores en Godot 4.7.2.

También se revisó visualmente la galería mediante Godot MCP y se probaron entradas reales simuladas: pausa estable, reanudación y escala 1×/2×. Los recursos históricos de Nico anterior permanecen en `art/`, pero no se cargan aquí.
