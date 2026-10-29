# La Cuota 37 — propuesta estática V1

**Estado: estático V1 aprobado visualmente por el propietario (2026-10-20).** Diseño original producido con Pixelorama-MCP. Existen propuestas de animación de vuelo e impulso [pendientes de aprobación](animaciones/README.md); no están integradas en Godot.

## Identidad

Según `History.md`, es el carguero ligero de Nico, remendado con piezas de distintos sistemas. El 37 corresponde a sus cuotas vencidas cuando la compró. Esta propuesta conserva ese concepto sin añadir canon narrativo.

- Vista lateral hacia la **derecha**, **48×32 RGBA**.
- Morro corto y cabina teal adelantada; fuselaje de carga ancho, no silueta de caza militar.
- Dos motores traseros desiguales, con pequeñas salidas teal; sin estela animada todavía.
- Casco crema y gris, placa terracota reparada, refuerzos ocre y compartimento inferior de carga.
- **37** pintado en la compuerta lateral; antena corta y fijaciones visibles.
- Outline oscuro de **1px**, luz superior izquierda, sombreado por grupos y **14 colores opacos**.

## Archivos

| Archivo | Uso |
|---|---|
| `cuota37_static.pxo` | Fuente editable, 1 capa y 1 frame |
| `cuota37_static.png` | Export nativo 48×32 con transparencia |
| `cuota37_static_12x.png` | Preview nearest 576×384, sin modificar la escala del recurso |

## Escala y revisión

El tamaño 48×32 corresponde a la **representación del viaje arcade**. No representa la escala física de la nave frente al Nico de 32×48. La futura vista del hangar debe resolver su tamaño por separado, conservando la identidad aprobada.

Se revisaron las vistas nativa y ampliada y se hizo una corrección de rejilla de motor y reparación de chapa. Verificados: dimensiones, alfa binario, margen transparente sin recortes, fuente `.pxo` y correspondencia exacta entre PNG nativo y preview 12×.

Pendiente: revisar las propuestas de motores y, tras su aprobación, probarlas en el proyecto único `animaciones/`; escala de hangar por resolver.
