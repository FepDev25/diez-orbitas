# Aprendizajes — Pixelorama + Pixelorama-MCP

Resumen de cómo se trabajó el arte y qué errores aparecieron.

---

## 1. Setup

- Repo comunitario (MIT): `https://github.com/abidoo22/Pixelorama-MCP`. **No** es oficial de Orama.
- Requisitos: **Node ≥ 18**, **Pixelorama ≥ 1.1.10** (probado con **1.2.3**).
- Servidor MCP:
  ```bash
  git clone https://github.com/abidoo22/Pixelorama-MCP.git
  cd Pixelorama-MCP/mcp-server
  npm install            # si falla por ERESOLVE -> ver §5
  npm run build          # genera dist/index.js
  ```
- **Bridge** (plugin dentro de Pixelorama):
  ```bash
  mkdir -p ~/.local/share/pixelorama/extensions
  cp pixelorama-plugin/PixMcpBridge.pck ~/.local/share/pixelorama/extensions/
  ```
  Luego **Edit → Preferences → Extensions**, habilitar `PixMcpBridge` y **reiniciar Pixelorama**.
- **Verificación real** (imprescindible, no basta con que el MCP aparezca en la lista):
  ```bash
  curl -s http://127.0.0.1:7373/health   # {"status":"ok","server":"pix-mcp-bridge",...,"api_version":9}
  ```
- El plugin declara `supported_api_versions: [6,7,8,9,10]` → compatible con Pixelorama 1.2.x.

## 2. Arquitectura
`Cliente MCP (OpenCode) → servidor Node (dist/index.js, stdio) → HTTP en 127.0.0.1:7373 → plugin dentro de Pixelorama`.

**Pixelorama debe estar ABIERTO** para que el bridge escuche. Sin él, los tools fallan/timeout.

## 3. Herramientas que resultaron clave

| Tool | Para qué |
|---|---|
| `create_canvas{width,height,name,fill_color}` | Lienzo nuevo; `fill_color:"transparent"` para fondo transparente |
| `add_layer`, `set_layer_name`, `clear_cel{layer,frame}` | Capas y limpieza por frame |
| `draw_rect`, `draw_ellipse`, `draw_line`, `draw_polygon`, `draw_pixels`, `draw_pixels_fast` | Dibujo primitivo y por lotes |
| `apply_outline{color,thickness,inside,layer}` | Contorno de silueta (1px) |
| `apply_glow`, `apply_gradient`, `apply_dithering` | Halo, degradado, tramado |
| `add_frame`, `set_fps`, `switch_frame` | Animación |
| `capture_canvas_image{scale,frame}` | **Preview visual** (para revisar) |
| `get_canvas_snapshot` | Datos de píxel (rejilla con índices de color) |
| `export_image`, `export_animation{mode:spritesheet\|frames}`, `export_godot_spriteframes` | Exportación |
| `save_project{path}` | Fuente editable `.pxo` |
| `list_canvases`, `switch_canvas`, `close_canvas` | Multi-pestaña |

## 4. Flujo de trabajo que funcionó (y que se recomienda repetir)

1. **Rejilla de píxeles diseñada en el script**: definir el sprite como *spans* `(y, x0, x1, char)` mapeados a una paleta → construir una matriz 2D → **generar el outline** (píxel transparente adyacente a uno sólido, 4-vecinos) → volcar todo con **`draw_pixels_fast`** (array plano `[x,y,"#hex",...]`).
   - Ventaja: control **por píxel** (nada de elipses "blobby"), y el outline sale uniforme.
2. **Iterar con revisión visual**: tras cada versión, `capture_canvas_image{scale:12}` y/o leer el PNG. Se usó un **subagente multimodal** (`vision-reviewer`) para una segunda opinión objetiva por zona (cabeza, brazos, piernas, arma…). Fue decisivo para mejorar el personaje.
3. **Guardar siempre doble**: `.pxo` (editable) + PNG/spritesheet.
4. Para animar: `add_frame` → dibujar cada frame con `frame:i` → `set_fps` → `export_animation` y `export_godot_spriteframes`.

## 5. Errores encontrados y solución

| Error | Causa | Solución |
|---|---|---|
| `npm error code ERESOLVE` al `npm install` | `@eslint/js@^10` pide `eslint@^10`, pero el repo fija `eslint@^9` (solo **devDependencies**) | `npm install --legacy-peer-deps` (o `--force`). No afecta al runtime ni a `npm run build` |
| `Expected number, received nan` en `apply_outline` / `apply_dithering` | El campo `layer` de esos tools espera **índice numérico**, no el **nombre** de la capa | Pasar `layer: 0` (índice), no `"arbol"` |
| Degradado de cielo con **franja rara** en el borde | `apply_gradient` con coordenadas degeneradas (`x1==x2`) | Pintar el cielo con **bandas** (`draw_rect`) + `apply_dithering` en las transiciones (más predecible) |
| El PNG exportado tenía **fondo opaco** inesperado | Se creó el lienzo sin `fill_color:"transparent"` | `create_canvas{..., fill_color:"transparent"}` → PNG **RGBA** |
| El `.tres` de Godot no cargaba | Usa **rutas relativas** a los PNG | Mantener `.tres` + sus PNG **juntos en la misma carpeta** |
| **Banda/bloque negro opaco hacia el borde derecho del canvas** al dibujar un sprite con outline propio | **Bug del script del agente, NO de Pixelorama**: la pasada de outline mutaba la rejilla *in situ*; un píxel recién marcado como outline cuenta como "sólido" para el vecino derecho → **cascada** que rellena hasta el borde. Aparece siempre a la derecha (orden de escaneo) | **Colectar** los píxeles de outline sobre la rejilla original y aplicarlos **después** (collect-then-apply). Verificar siempre con un diff exacto PNG-vs-rejilla (p. ej. PIL) en vez de confiar solo en `get_canvas_snapshot` |
| `close_canvas` cerró el canvas equivocado | Con `name` del objetivo cerró el **activo** | Antes de cerrar: `switch_canvas` al que se quiere cerrar, luego `close_canvas` sin `name`; verificar con `list_canvases` |

## 6. Límites observados

- **Script vs mano**: excelente para silueta, composición, sombreado por grupos, paletas y export; **costoso** para microdetalles finos (mechones, pliegues). Los detalles pequeños se hacen editando píxeles concretos, no "dibujando a mano".
- **Sin antialiasing manual**: el outline es algorítmico.
- **Animación**: crear frames por código es viable (idle y walk de Nico salieron así), pero cada frame hay que pensarlo; no hay interpolación automática útil para pixel art.
- A 32×48, ciertas zonas (brazos/armas) son un **compromiso** por falta de píxeles.

## 7. Resultado
Pipeline **validado y adoptado** como herramienta de producción de arte del proyecto (ver `fase0-validacion.md`).
