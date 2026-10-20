# Nico V2 — diseño aprobado y estado de animaciones

El propietario aprobó el estático como **reemplazo definitivo** del Nico anterior. El nombre final es **V2**; la carpeta `../v4/` solo conserva el nombre de la propuesta durante su elaboración. No cambia el canon: humano normal y competente, cazarecompensas por necesidad económica.

## Recursos actuales

| Pieza | Fuente editable | Exportación | Estado |
|---|---|---|---|
| Estático | `nico_static_v2.pxo` | `nico_static_v2.png`, `nico_static_v2_12x.png` | **Aprobado** |
| Idle | `nico_idle_v2.pxo` | `frames/nico_idle_v2_0000..0003.png`, spritesheet 128×48 | **Aprobado por el propietario** |
| Caminar | `nico_walk_v2.pxo` | `frames/nico_walk_v2_0000..0007.png`, spritesheet 256×48 | **Aprobado por el propietario** |
| Correr | `gameplay/nico_run_v2.pxo` | `gameplay/frames/`, `gameplay/previews/` | **Aprobado en Pixelorama, sin integración Godot** |
| Salto | `gameplay/nico_jump_v2.pxo` | `gameplay/frames/`, `gameplay/previews/` | **Aprobado en Pixelorama, sin integración Godot** |
| Disparo | `gameplay/nico_attack_v2.pxo` | `gameplay/frames/`, `gameplay/previews/` | **Aprobado en Pixelorama, sin integración Godot** |
| Esquiva baja | `gameplay/nico_dodge_v2.pxo` | `gameplay/frames/`, `gameplay/previews/` | **En revisión en Pixelorama, sin integración Godot** |
| Recibir daño | `gameplay/nico_hurt_v2.pxo` | `gameplay/frames/`, `gameplay/previews/` | **Aprobado en Pixelorama, sin integración Godot** |

- Todos los frames son **32×48 RGBA**, sin fondo opaco ni suavizado.
- Idle: **4 frames @6 FPS**, ciclo de respiración `[reposo, inhalación, elevación, inhalación]`; pies y cintura fijos, cabeza estable. Tres poses distintas, con una pose de transición repetida para cerrar el ciclo.
- Caminar: **8 frames @10 FPS**, piernas con flexión de rodilla, apoyos alternos, elevación del pie libre, oscilación vertical de 1px y movimiento leve de la mano libre. El brazo armado conserva su pose respecto al torso.
- **Ambos zapatos apuntan a la derecha**, también en los pasos de transición.
- Suelo: suela de apoyo en `y=46`, outline inferior en `y=47`. Origen del lienzo constante; no recortar los frames por contenido.

## Validación realizada

- Dibujado y editado mediante Pixelorama-MCP; frames y tags `idle` / `walk` guardados en proyectos nativos separados.
- Capturas revisadas del idle y de las fases de contacto, paso y contacto opuesto del caminar, además de hojas de contacto completas.
- Reproducción activada en la línea de tiempo real de Pixelorama a 6/10 FPS. Avance y bucle comprobados mediante su temporizador: idle `0,1,2,3,0`, caminar `0,1,2,3`.
- Comprobaciones de tamaño, alfa binario, paleta original, correspondencia exacta frame/spritesheet, pies inmóviles en idle y suelo estable en caminar.
- **Aprobación artística del propietario recibida** para el estático y ambas animaciones; autorizada la integración en Godot.
- **Integración en Godot completada:** `../../../animaciones/`, con galería y escenas individuales de idle/caminar. Reproducción, bucles, pausa y escala comprobados en Godot 4.7.2 mediante pruebas headless, captura visual y entradas simuladas, sin errores de ejecución.
- **Correr, salto, disparo y daño aprobados visualmente en Pixelorama.** Esquiva baja rediseñada con rodillas adelantadas, pantorrillas recogidas y pies fijos; pendiente de nueva validación. Ninguna de estas cinco animaciones está integrada todavía en Godot; ver [`gameplay/`](gameplay/README.md).

## Revisión

Abrir `nico_idle_v2.pxo` o `nico_walk_v2.pxo` en Pixelorama y pulsar reproducir. Los dos proyectos ya quedan abiertos tras su creación.

`previews/` contiene GIF animados a 6× y hojas de contacto a 4×. El GIF de idle aproxima 6 FPS por la resolución temporal del formato; el `.pxo` conserva exactamente 6 FPS. El fondo gris de las previews no forma parte del sprite.

## Repetibilidad

- `generar_animaciones.gd`: receta para `pixelorama.eval_gdscript`, `run(api, image, project, {mode, index})`; devuelve la imagen de un cel. Su ruta `SOURCE` apunta al estático V2 de este entorno y debe ajustarse si se mueve el repositorio. No es un script de gameplay ni requiere iniciar Godot.
- `verificar_previews.py`: comprueba los PNG exportados y genera únicamente vistas de revisión con Pillow. Desde la raíz: `python art/nico/v2/verificar_previews.py`.

Para revisar en Godot: abrir `../../../animaciones/project.godot` y ejecutar la galería. Ver `../../../animaciones/README.md`.
