# docs/ — Aprendizajes de *Diez Órbitas*

Documentación técnica acumulada del proyecto. Recoge **qué se probó, qué funcionó, qué falló y cómo se resolvió**, para no repetir errores y para que otro agente/persona pueda reproducir el entorno.

| Documento | Contenido |
|---|---|
| [`fase0-validacion.md`](fase0-validacion.md) | Informe de Fase 0: alcance, experimentos, evidencias y decisión (PASA → CONTINUAR). |
| [`aprendizajes-pixelorama-mcp.md`](aprendizajes-pixelorama-mcp.md) | Pipeline Pixelorama + Pixelorama-MCP: setup, herramientas, flujo de trabajo, patrones de animación, límites y errores resueltos. |
| [`aprendizajes-godot.md`](aprendizajes-godot.md) | Godot 4: creación de proyecto, importación de assets, `AnimatedSprite2D`/`SpriteFrames`, MCP, banco `animaciones/` y errores resueltos. |
| [`aprendizajes-entorno-arch.md`](aprendizajes-entorno-arch.md) | Instalación en Arch Linux: AUR, `yay`, `sudo`, Node/npm, y configuración de MCP en OpenCode v2. |
| [`../animaciones/README.md`](../animaciones/README.md) | Banco Godot único vigente: 43 animaciones y 16 diseños estáticos de Ferruna; controles de revisión, importación y pruebas. |
| [`niveles/nivel-1.md`](niveles/nivel-1.md) | Checklist de Ferruna: estado actual, preparación mínima, animaciones, escenarios, objetos, efectos, UI, audio, implementación y cierre del vertical. **Punto de partida de la próxima sesión.** |
| [`../art/ferruna/objetos/README.md`](../art/ferruna/objetos/README.md) | Diseños iniciales aprobados de objetos de Ferruna: fuentes, estados, muestras de escala, verificación e integración visual; medidas sin fijar. |

## Resumen de una línea
Fase 0 validó que un agente puede **producir pixel art original, editable y animable** con Pixelorama-MCP y **reproducirlo en Godot** — aprobado para continuar al primer vertical.

## Orden de lectura recomendado para continuar
1. [`../AGENTS.md`](../AGENTS.md) — decisiones técnicas, puertas de decisión y reglas de agentes.
2. [`../History.md`](../History.md) — canon narrativo, sin cambios en la revisión de documentación.
3. [`niveles/nivel-1.md`](niveles/nivel-1.md) — estado de Ferruna y siguiente bloque de trabajo.
4. [`../roadmap-personajes.md`](../roadmap-personajes.md) — inventario de personajes y su estado.
5. Documentos de `aprendizajes/` solo cuando toque reproducir el entorno o reutilizar una técnica concreta.
