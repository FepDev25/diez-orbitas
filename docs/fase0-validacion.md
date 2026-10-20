# Fase 0 — Validación del pipeline artístico (COMPLETADA)

**Fecha:** 2026-10-15
**Decisión:** **PASA → CONTINUAR**
**Ámbito:** comprobar si un agente (OpenCode + MCP) puede producir **pixel art original, editable y animable**, y reproducirlo en Godot, antes de construir el juego.

---

## 1. Pregunta de la fase

> ¿Puede un agente controlar Pixelorama de verdad (no solo generar prompts), producir un prop y un personaje legibles a escala de juego, conservar la silueta en una animación breve reproducible en Godot, y hacerlo de forma repetible con fuentes editables?

## 2. Qué se produjo (evidencias)

Todas las piezas tienen **fuente editable de Pixelorama (`.pxo`) + PNG exportado**.

| Pieza | Lienzo | Resultado |
|---|---|---|
| Escena "árbol en el llano" | 160×90 | cielo, llano, árbol con follaje, sombras |
| Escena "panda descansando" | 160×90 | nubes, sol con halo, panda, bambú, sombras de contacto |
| Prop de Ferruna — cristal | 16×16 RGBA | cristal teal facetado sobre zócalo bronce, **transparencia limpia** |
| Personaje **Nico Varela** (estático) | 32×48 | aprobado como **V3.1** |
| Nico — **idle** de combate | 32×48, 4 frames @6 FPS | respiración sutil, pies fijos |
| Nico — **caminar** | 32×48, 8 frames @10 FPS | flexión de rodilla, bob del cuerpo, brazo firme |

- **Reproducción en Godot 4.7.2** verificada con `AnimatedSprite2D` + `SpriteFrames` (`.tres`): las animaciones `idle` y `walk` corren en bucle y **los frames avanzan** (comprobado en runtime leyendo `AnimatedSprite2D.frame`).
- Recursos originales de Fase 0 en `art/nico/`; experimentos en `art/fase0/`; proyecto de prueba original en `godot_test/`. **Actualización posterior:** ese proyecto fue sustituido y eliminado; los recursos canónicos actuales son Nico V2 en `art/nico/v2/` y el único banco de pruebas Godot es `animaciones/` (ver AGENTS.md §3.6).

## 3. Criterios de aceptación (§3.3 de AGENTS.md) — resultado

| Criterio | ¿Cumple? | Nota |
|---|---|---|
| El MCP controla Pixelorama de verdad | **Sí** | Dibujo por píxel, capas, paletas, gradientes/glow/dither, animación, export |
| Prop y personaje legibles a escala de juego | **Sí** | Cristal 16×16 y Nico 32×48 legibles a 1× |
| El personaje conserva silueta/proporciones en animación reproducible en Godot | **Sí** | idle y walk corren en Godot sin retoque manual |
| Proceso repetible con **fuentes editables + recursos exportados** | **Sí** | Todo genera `.pxo` + PNG/spritesheet |
| **Aprobación explícita del propietario** | **Sí** | Aprobado para continuar |

## 4. Cómo reproducirlo

1. **Pixelorama** abierto con el bridge activo (`curl http://127.0.0.1:7373/health` → `{"status":"ok",...}`).
2. MCP **`pixelorama`** conectado en OpenCode.
3. Abrir/copiar un `.pxo` de `art/` o generar uno nuevo con `create_canvas`.
4. Exportar: `export_image`, `export_animation` (spritesheet/frames), `export_godot_spriteframes` (`.tres`).
5. **Godot**: copiar `.tres` + PNG juntos al proyecto, **importar** (`godot --headless --import --path .`), asignar el `SpriteFrames` a un `AnimatedSprite2D`, `run_project`.

Detalle de herramientas, flujo y errores: ver `aprendizajes-pixelorama-mcp.md`, `aprendizajes-godot.md`, `aprendizajes-entorno-arch.md`.

## 5. Limitaciones conocidas (honestas)

- **Dibujo por script**: preciso para silueta, composición y sombreado, pero **costoso para microdetalles finos** (mechones, pliegues). Cada iteración requiere **revisión visual** (humana o subagente multimodal) porque el agente no "ve" el PNG sin pedirlo.
- **Brazos/armas a 32×48**: lo más difícil; al compartir material con la chaqueta, cuesta que se lean como extremidades articuladas. Se ha mejorado con contraste de bordes y outline, pero es un compromiso.
- **Outline algorítmico** de 1px (expansión 4-vecinos): limpio y uniforme, pero sin antialiasing manual en diagonales.
- **Paleta de Nico alta (~23 colores)**: se puede recortar a ~16 si hace falta.
- La animación de **correr** aún no existe; solo idle y walk.

## 6. Recomendación

**CONTINUAR** con el primer vertical (AGENTS.md §5), empezando por movimiento/combate en una sala corta de Ferruna usando los sprites ya validados, y con la producción de arte apoyada en Pixelorama-MCP de forma iterativa con revisión visual.
