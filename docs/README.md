# docs/ — Estado y aprendizajes de *Diez Órbitas*

Documentación técnica acumulada del proyecto. Recoge **qué se probó, qué funcionó, qué falló y cómo se resolvió**, para no repetir errores y para que otro agente/persona pueda reproducir el entorno.

## Estado actual

El primer vertical de Ferruna está construido y fue completado y validado como versión inicial por el propietario. En esta sesión también valoró positivamente las últimas maniobras del hangar, la conservación de orientación y el tamaño del autómata. La campaña enlaza diez contratos en prototipo y dispone de música y efectos provisionales; el juego y el acabado final no están terminados. El audio requiere valoración de escucha, y guardado de campaña y exportación siguen pendientes.

Ejecutar `godot --path animaciones` y elegir **Comenzar**. En juego: **flechas** para moverse, arriba para saltar y abajo para agacharse; **A** dispara, **S** mantenida corre, **D** interactúa/avanza diálogos y **R** reinicia la sala. La nave se controla con flechas y M silencia o reactiva el audio. El estado del contrato solo dura la sesión; **R en S4 reinicia también la captura y el cargamento**.

Los documentos de evolución conservan decisiones y pruebas de distintas etapas. Sus cifras, controles y pendientes antiguos son **históricos**; para el estado vigente consultar los resúmenes iniciales, la última sección de [`niveles/ferruna-recorrido.md`](niveles/ferruna-recorrido.md) y [`../AGENTS.md`](../AGENTS.md).

| Documento | Contenido |
|---|---|
| [`fase0-validacion.md`](fase0-validacion.md) | Informe de Fase 0: alcance, experimentos, evidencias y decisión (PASA → CONTINUAR). |
| [`aprendizajes-pixelorama-mcp.md`](aprendizajes-pixelorama-mcp.md) | Pipeline Pixelorama + Pixelorama-MCP: setup, herramientas, flujo de trabajo, patrones de animación, límites y errores resueltos. |
| [`aprendizajes-godot.md`](aprendizajes-godot.md) | Godot 4: creación de proyecto, importación de assets, `AnimatedSprite2D`/`SpriteFrames`, MCP, banco `animaciones/` y errores resueltos. |
| [`aprendizajes-entorno-arch.md`](aprendizajes-entorno-arch.md) | Instalación en Arch Linux: AUR, `yay`, `sudo`, Node/npm, y configuración de MCP en OpenCode v2. |
| [`../animaciones/README.md`](../animaciones/README.md) | Proyecto Godot único: ejecución, controles actuales, vertical y banco de 43 animaciones y 16 diseños estáticos. |
| [`niveles/nivel-1.md`](niveles/nivel-1.md) | Resumen y pendientes actuales del vertical, seguidos del checklist y registros históricos de producción. |
| [`niveles/ferruna-recorrido.md`](niveles/ferruna-recorrido.md) | Ruta S1–S4, evidencia de pruebas y evolución de combate, controles, viajes y hangar. |
| [`../art/ferruna/objetos/README.md`](../art/ferruna/objetos/README.md) | Diseños iniciales aprobados de objetos de Ferruna: fuentes, estados, muestras de escala, verificación e integración visual; medidas sin fijar. |

## Resumen de una línea
Fase 0 validó que un agente puede **producir pixel art original, editable y animable** con Pixelorama-MCP y **reproducirlo en Godot** — aprobado para continuar al primer vertical.

## Orden de lectura recomendado para continuar
1. [`../History.md`](../History.md) — fuente narrativa y distinción entre canon y propuestas.
2. [`../AGENTS.md`](../AGENTS.md) — decisiones técnicas, estado registrado y reglas de agentes.
3. [`niveles/nivel-1.md`](niveles/nivel-1.md) y [`niveles/ferruna-recorrido.md`](niveles/ferruna-recorrido.md) — estado y pruebas de Ferruna.
4. [`../animaciones/README.md`](../animaciones/README.md) — ejecución y controles del proyecto vigente.
5. Documentos `aprendizajes-*.md` cuando toque reproducir el entorno o reutilizar una técnica; sus registros de sesión son históricos.
