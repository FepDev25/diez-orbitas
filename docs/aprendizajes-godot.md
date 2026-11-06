# Aprendizajes — Godot 4 (+ Godot MCP)

Cómo se montó el proyecto de prueba y los dos errores que costaron tiempo.

> **Contexto vigente:** `godot_test/` fue sustituido y eliminado; el único proyecto Godot es [`../animaciones/`](../animaciones/README.md), que contiene tanto la galería como el vertical inicial de Ferruna. Este documento conserva aprendizajes y registros **históricos**: cantidades, pendientes y ausencia de gameplay indicadas en cada etapa no describen necesariamente el estado actual. Consultar [`niveles/ferruna-recorrido.md`](niveles/ferruna-recorrido.md) para el estado reciente. Los ejemplos de `godot_test/` documentan la Fase 0, no una carpeta vigente.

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

## 8. Banco único `animaciones/` — Nico V2, guardia y autómata de Ferruna

- `scenes/galeria.tscn` contiene doce páginas con 21 animaciones aprobadas (92 frames). Nico ocupa las cuatro primeras; el guardia, las cuatro siguientes; el autómata, las cuatro últimas. Cada animación también tiene escena independiente.
- `assets/nico_v2/nico_v2.tres` contiene 7 animaciones y 37 frames `AtlasTexture` 32×48, de los spritesheets canónicos de `art/nico/v2/frames/` y `art/nico/v2/gameplay/frames/`.
- `assets/guardia/guardia.tres` contiene 7 animaciones y 29 frames `AtlasTexture` 80×48, de `art/ferruna/guardia/frames/`. El guardia conserva sus 32×40 originales dentro del margen, con offset `(-40,-48)`; Nico sigue usando `(-16,-48)`. Ambos con `centered=false`.
- Viewport 320×180, ventana 960×540, entero y nearest; **Espacio** pausa/reanuda, **Z** alterna 1×/2×, **R** reinicia y **flechas** cambian de página.
- Ciclos de Nico: idle, caminar y correr; ciclos del guardia: idle y patrulla. Las demás acciones usan `LOOP_NONE`; el visor las repite tras 0,35s para revisar, con espera congelada durante la pausa. No convertir esa repetición en una regla del futuro juego.
- `python animaciones/tools/sync_nico_v2.py --check` verifica copias exactas y recurso generado. Sin `--check` sincroniza exports aprobados; reimportar después.
- `python animaciones/tools/sync_guardia.py --check` realiza la misma comprobación para el guardia, con sus celdas de 80×48 y FPS propios.
- Godot MCP comprobado: galería visible, frame counters avanzando, pausa estable y reanudación/escala mediante `simulate_input`; logs finales sin errores.
- Prueba repetible: `godot --headless --path animaciones --script res://tests/validar_animaciones.gd`. Verifica doce páginas, veintiuna escenas individuales, recurso y tamaño de cada personaje, regiones de atlas, anclaje, frames, FPS, ciclos/finalización, pausa de frame y progreso, repetición, escala y navegación mediante eventos de teclado.
- `vista_animacion.gd` exporta `sprite_path`: las escenas de Nico usan su hijo `Nico` y las del guardia, `Guardia`, sin duplicar el controlador del visor.
- Al buscar sprites instanciados dinámicamente, usar `find_children("*", "AnimatedSprite2D", true, false)`: con `owned=true` por defecto, la búsqueda puede omitir los nodos creados en runtime.
- Los nuevos recursos conservan fuente editable en `art/`; futuras pruebas añaden escenas a este proyecto, no otros proyectos independientes.
- **Personajes con celdas de tamaño distinto**: el `.tres` de cada personaje se genera con su propio `sync_*.py`, y cada escena declara su `offset` (`(-16,-48)` para Nico, `(-40,-48)` para el guardia, `(-24,-39)` para el autómata). El anclaje sale del PNG aprobado, no del alto de la celda.
- **Vista previa reutilizable**: `vista_animacion.gd` acepta un `sprite_path` exportado, de modo que las escenas de distintos personajes comparten un único controlador. Solo cambia el nombre del nodo hijo y el `SpriteFrames` que se le asigna.
- El autómata de carga está **aprobado e integrado**: `assets/automata/automata.tres` contiene siete animaciones y 26 frames `AtlasTexture` 48×40. `python animaciones/tools/sync_automata.py --check` comprueba exports exactos y recurso. Anclaje `(-24,-39)` con `centered=false`; reposo/marcha en bucle, otras cinco acciones `LOOP_NONE`. Siete escenas individuales y páginas 9–12 verificadas mediante pruebas headless, capturas e inputs simulados en Godot 4.7.2, sin errores finales.
- Los títulos del autómata usan etiquetas cortas (Marcha, Preparar, Recuperar, Daño, Apagado) para no recortarse en las vistas dobles a 320×180. No cambian los nombres de las animaciones ni el arte aprobado.
- Una tanda de ocho teclas por MCP agotó el timeout en modo oculto, sin errores de Godot; las tandas cortas sí respondieron. Ante timeout, inspeccionar logs y página actual antes de reenviar, porque algunas entradas ya pueden haberse aplicado.

## 9. Pendientes de aquella sesión — histórico

- Autómata cerrado: aprobación e integración completadas; no quedan animaciones de ese paquete por incorporar.
- Elegir la **rejilla de tiles** de Ferruna y producir el conjunto mínimo de terreno, fondo por capas y un objeto de interacción, antes de construir la primera sala jugable.
- Decidir la resolución interna definitiva y el mapeo de teclas.

## 10. Brakk y perforadora — integración aprobada

- `tools/sync_brakk.py` sincroniza tres spritesheets de Brakk y siete de la perforadora; `--check` comprueba la copia exacta de los exports corregidos y los recursos generados. Brakk usa celda 28×32 y offset `(-14,-32)`; la perforadora, 96×64 y `(-48,-63)`, ya que la última fila del PNG es transparente. Ambos con `centered=false`.
- Galería: páginas 13–14 de Brakk y 15–21 de la perforadora; cada animación de la máquina tiene su propia página. Banco completo: 31 animaciones, 133 frames, 21 páginas y 31 escenas individuales.
- La máquina se muestra a 1× inicialmente. A 2×, el visor oculta título y FPS para que no se superpongan a su silueta; mantiene el contador y encabezado de página. Los controles siguen alternando la escala sin desplazar el apoyo.
- Pruebas headless de las 31 escenas y 21 páginas; capturas reales de la rendición corregida y preparación de la perforadora, con pausa, reinicio, escala y navegación mediante MCP. Logs finales sin errores.

## 11. Dorna y elenco del hub — integración aprobada

- `tools/sync_npc_ferruna_hub.py --check` compara diez spritesheets y cinco recursos `SpriteFrames` contra `art/npc_ferruna_hub/`; reutiliza el generador `spriteframes` de `sync_brakk.py`. Reposos `LOOP_LINEAR`, gestos `LOOP_NONE` y repetición exclusivamente en el visor.
- Dorna usa offset `(-14,-32)`, Bixo `(-16,-40)` y Mara/Ena/Veyr como Rusk `(-16,-48)`, todos `centered=false`. Veyr como Rusk no es el Rusk auténtico; solo se integró la versión aprobada.
- Páginas 22–26 y diez escenas individuales; banco total 41 animaciones, 178 frames y 26 páginas. Pruebas headless de todas las escenas y páginas; revisión visual de los cinco NPC, navegación, pausa, escala y reinicio con MCP, sin errores finales.
- No ejecutar la prueba headless en paralelo con `run_project`: el bridge MCP modifica temporalmente el autoload del proyecto y la prueba puede cargarlo también. Ejecutar la prueba después de `stop_project` evita advertencias ajenas al juego.

## 12. La Cuota 37 — integración aprobada

- `tools/sync_cuota37.py --check` compara los dos spritesheets y su recurso `SpriteFrames` con `art/cuota37/animaciones/`. Vuelo (4f/8 FPS) usa `LOOP_LINEAR`; impulso (6f/10 FPS), `LOOP_NONE` y repetición solo en el visor.
- Celda 64×32 con casco original 48×32 en `(16,0)`: `centered=false`, offset `(-40,-16)` para conservar el centro del casco, no el centro del margen de estela. La vista espacial usa `mostrar_suelo=false` en el controlador compartido.
- Página 27 y dos escenas individuales; banco completo de 43 animaciones, 188 frames y 27 páginas. Pruebas headless, captura y controles simulados con Godot MCP sin errores finales. Por decisión del propietario, impacto/daño no se produce por ahora; no hay viaje jugable.

## 13. Objetos de Ferruna — diseños iniciales

- `tools/sync_objetos_ferruna.py --check` compara los 16 PNG locales con `art/ferruna/objetos/frames/`. Cinco escenas estáticas y páginas 28–32 muestran núcleo/cargamento/caja, compuertas, paneles/accesos, plataforma/lámpara/señal/indicador y tuberías. `Sprite2D` y coordenadas pertenecen solo al visor.
- La galería contiene ahora 32 páginas: 43 animaciones y 16 PNG estáticos. Los controles de pausa/escala/repetición no aplican a estas páginas; la navegación con flechas sí.
- Probados importación, texturas, ausencia de colisiones, cinco escenas individuales y navegación por pruebas headless; revisión de las cinco páginas mediante capturas e inputs en Godot MCP sin errores finales. Las medidas de juego y la rejilla de tiles continúan abiertas.
