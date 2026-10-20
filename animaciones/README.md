# animaciones — banco único de revisión en Godot

Único proyecto Godot del repositorio. Sustituye al antiguo `godot_test/`, eliminado por petición del propietario. Es un visor de arte animado, **no un prototipo de gameplay**.

## Abrir y reproducir

Importar `animaciones/project.godot` en **Godot 4.7.2** y pulsar **F5**. La galería contiene las **siete animaciones aprobadas de Nico V2**, repartidas en cuatro páginas. Seleccionar una escena individual y pulsar **F6** para verla sola.

- **Espacio:** pausar/reanudar sin reiniciar el frame.
- **Z:** alternar sprites a 1×/2×, manteniendo su apoyo en el suelo.
- **Izquierda/derecha:** cambiar de página, con vuelta al principio/final.
- **R:** repetir desde el primer frame; si está en pausa, permanece pausado.
- Viewport **320×180**, ventana inicial **960×540**, escalado entero y filtro nearest. Los títulos indican frames y FPS; el contador permite ver el avance real.

Desde la raíz del repositorio:

```bash
godot --headless --import --path animaciones
godot --path animaciones
```

## Escenas

| Escena | Contenido |
|---|---|
| `scenes/galeria.tscn` | Inicio; páginas: idle/caminar, correr/salto, disparo/esquiva y daño |
| `scenes/nico_idle.tscn` | Nico V2, idle de 4 frames a 6 FPS en bucle |
| `scenes/nico_walk.tscn` | Nico V2, caminar de 8 frames a 10 FPS en bucle |
| `scenes/nico_run.tscn` | Correr, 8 frames a 14 FPS en bucle |
| `scenes/nico_jump.tscn` | Salto, 4 poses a 8 FPS; acción sin bucle de recurso |
| `scenes/nico_attack.tscn` | Disparo y destello, 5 frames a 12 FPS; acción sin bucle de recurso |
| `scenes/nico_dodge.tscn` | Esquiva baja aprobada, con rodillas corregidas, 6 frames a 12 FPS; acción sin bucle de recurso |
| `scenes/nico_hurt.tscn` | Recibir daño, 2 frames a 10 FPS; acción sin bucle de recurso |

Los `AnimatedSprite2D` comparten `assets/nico_v2/nico_v2.tres`: **7 animaciones y 37 frames** de **32×48** mediante `AtlasTexture`, sin redibujar ni reescalar los PNG. Todas usan el anclaje `(-16,-48)` con `centered=false`.

Idle, caminar y correr son ciclos. Salto, disparo, esquiva y daño conservan `LOOP_NONE`; **solo el visor** las repite tras una pausa de 0,35s para facilitar la revisión. Espacio también congela esa espera. No se implementan física de salto, desplazamiento, hitboxes, proyectiles ni salud: este proyecto sigue siendo un banco visual.

**Fuente artística canónica:** `../art/nico/v2/`. Los PNG locales son copias de sus spritesheets exportados de Pixelorama. Los `.pxo` no se duplican en el proyecto Godot.

`tools/sync_nico_v2.py` copia los siete spritesheets aprobados desde `art/` y genera el recurso `.tres`, conservando sus frames, FPS y modos de bucle. Desde la raíz:

```bash
python animaciones/tools/sync_nico_v2.py --check
```

Sin `--check`, sincroniza los exports; usarlo únicamente después de aprobar cambios artísticos y reimportar luego en Godot.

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

Comprueba las cuatro páginas y las siete escenas individuales: contenido, tamaño y número de frames, regiones del atlas, FPS, anclaje, bucles frente a acciones, pausa de frame/progreso y de la repetición automática, reanudación, escala, repetición manual y navegación. Ejecutado sin errores en Godot 4.7.2.

También se revisaron visualmente las cuatro páginas mediante Godot MCP y se probaron entradas reales simuladas, sin errores en los logs. Los recursos históricos de Nico anterior permanecen en `art/`, pero no se cargan aquí.
