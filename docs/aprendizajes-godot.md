# Aprendizajes — Godot 4 (+ Godot MCP)

Cómo se montó el proyecto de prueba y los dos errores que costaron tiempo.

> **Estado actual (2026-10-19):** `godot_test/` fue sustituido y eliminado. El único proyecto vigente es [`../animaciones/`](../animaciones/README.md), con galería y escenas individuales para Nico V2. Los ejemplos de `godot_test/` que siguen documentan la Fase 0 histórica, no una carpeta vigente.

---

## 1. Entorno
- **Godot 4.7.2.stable** (Arch), en `/usr/bin/godot` (`GODOT_PATH`).
- **Godot MCP** (`npx -y godot-mcp-runtime`): gestión de proyecto, edición de escenas headless, runtime (screenshot/input/script), perfilado, config.

## 2. Proyecto mínimo creado a mano
`project.godot` (lo mínimo para arrancar):
```ini
config_version=5

[application]
config/name="nico_idle_test"
run/main_scene="res://scenes/main.tscn"
config/features=PackedStringArray("4.4")

[display]
window/size/viewport_width=640
window/size/viewport_height=360

[rendering]
renderer/rendering_method="gl_compatibility"
textures/canvas_textures/default_texture_filter=0   ; nearest
```
Estructura resultante:
```
godot_test/
├── project.godot
├── scenes/main.tscn          (Node2D root → ColorRect BG + AnimatedSprite2D Nico)
├── scripts/nico.gd
└── assets/nico/ , assets/nico_walk/   (.tres + PNG + .import)
```

## 3. ⚠️ ERROR CRÍTICO 1 — los PNG deben IMPORTARSE

**Síntoma:** al ejecutar el proyecto recién copiado, en stderr:
```
ERROR: No loader found for resource: res://assets/nico/nico_idle_0000.png (expected type: Texture2D)
ERROR: res://assets/nico/nico_idle_frames.tres:13 - Parse Error: [ext_resource] referenced non-existent resource ...
```
El `AnimatedSprite2D` no dibujaba nada (solo se veía el fondo).

**Causa:** Godot **no usa los PNG directamente**: los importa a `.godot/imported/*.ctex` y crea un `.png.import` por archivo. Al copiar assets a mano (o generar un `.tres` externo) **no existe la importación**, y `load()` de la textura falla.

**Solución:**
```bash
godot --headless --import --path godot_test
# crea los .png.import y los .ctex; a partir de ahí el .tres carga
```
(En el editor, basta con abrirlo una vez. **Regla:** cualquier `.tres`/PNG nuevo hay que reimportarlo.)

## 4. ⚠️ ERROR 2 — asignar `sprite_frames` por ruta de texto no funcionó

**Síntoma:** `add_node{nodeType:"AnimatedSprite2D", properties:{"sprite_frames":"res://assets/nico/nico_idle_frames.tres","autoplay":"idle"}}` devolvía éxito, pero el SpriteFrames quedaba **vacío** y no animaba.

**Causa:** pasar una propiedad de tipo *recurso* como string por el MCP no la resuelve a un `ExtResource` real en el `.tscn`.

**Solución (script):** adjuntar un `scripts/nico.gd`:
```gdscript
extends AnimatedSprite2D

func _ready() -> void:
	sprite_frames = load("res://assets/nico/nico_idle_frames.tres")
	play("idle")
```
En el editor "de verdad", lo natural es **arrastrar el `.tres`** a la propiedad *Sprite Frames* del `AnimatedSprite2D`.

## 5. Verificar que la animación corre (runtime)
Con el proyecto en marcha (`run_project`), se comprueba por script:
```gdscript
extends RefCounted

func execute(scene_tree: SceneTree) -> Variant:
	var n = scene_tree.current_scene.get_node("Nico")
	return {"frame": n.frame, "playing": n.is_playing(),
	        "count": n.sprite_frames.get_frame_count("walk"),
	        "speed": n.sprite_frames.get_animation_speed("walk")}
```
Muestreando varias veces se ve **avanzar** el frame (p. ej. `[1,2,2,3,3]`), confirmando que reproduce.

## 6. Flujo de prueba con el MCP de Godot
1. `check_project{projectPath}` — versión de Godot y estado.
2. `create_scene{scenePath, rootNodeType:"Node2D"}`, `add_node{...}` — escena.
3. **importar** los assets (shell: `godot --headless --import`).
4. `run_project{projectPath, scene}` — arranca y deja el bridge listo.
5. `take_screenshot{responseMode:"full"|"preview"|"path_only"}` — captura.
6. `run_script{script}` — inspección/changes en runtime.
7. `get_debug_output{}` — logs y errores.
8. `stop_project{projectPath}` — cierra.

Notas:
- El nodo raíz creado por `create_scene` se llama `root` → rutas tipo `root/Nico`.
- `run_project{background:true}` oculta la ventana pero mantiene screenshots/input; `false` la muestra.
- El `.tres` exportado por Pixelorama-MCP usa **rutas relativas**: `.tres` y PNG viajan juntos.

## 7. Resultado
`AnimatedSprite2D` + `SpriteFrames` reproduciendo **`idle`** (4 frames @6 FPS) y **`walk`** (8 frames @10 FPS) sobre fondo oscuro, a 4× de escala, sin errores de runtime.

## 8. Banco único `animaciones/` — Nico V2

- `scenes/galeria.tscn` contiene cuatro páginas con siete animaciones aprobadas: idle/caminar, correr/salto, disparo/esquiva y daño. Cada una también tiene escena independiente.
- `assets/nico_v2/nico_v2.tres` contiene 7 animaciones y 37 frames `AtlasTexture` 32×48, de los spritesheets canónicos de `art/nico/v2/frames/` y `art/nico/v2/gameplay/frames/`.
- Viewport 320×180, ventana 960×540, entero y nearest; **Espacio** pausa/reanuda, **Z** alterna 1×/2×, **R** reinicia y **flechas** cambian de página.
- Ciclos: idle, caminar y correr. Las cuatro acciones usan `LOOP_NONE`; el visor las repite tras 0,35s para revisar, con espera congelada durante la pausa. No convertir esa repetición en una regla del futuro juego.
- `python animaciones/tools/sync_nico_v2.py --check` verifica copias exactas y recurso generado. Sin `--check` sincroniza exports aprobados; reimportar después.
- Godot MCP comprobado: galería visible, frame counters avanzando, pausa estable y reanudación/escala mediante `simulate_input`; logs finales sin errores.
- Prueba repetible: `godot --headless --path animaciones --script res://tests/validar_animaciones.gd`. Verifica cuatro páginas, siete escenas individuales, regiones de atlas, anclaje, frames, FPS, ciclos/finalización, pausa de frame y progreso, repetición, escala y navegación mediante eventos de teclado.
- Al buscar sprites instanciados dinámicamente, usar `find_children("*", "AnimatedSprite2D", true, false)`: con `owned=true` por defecto, la búsqueda puede omitir los nodos creados en runtime.
- Los nuevos recursos conservan fuente editable en `art/`; futuras pruebas añaden escenas a este proyecto, no otros proyectos independientes.
