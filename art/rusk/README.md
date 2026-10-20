# Director Damián Rusk / Veyr — propuesta dual estática V1

**Estado: ambas variantes estáticas V1 aprobadas visualmente por el propietario (2026-10-20), incluido el ajuste de ceja de Veyr.** Diseño original producido con Pixelorama-MCP; sin animaciones, retratos ni integración en Godot todavía.

## Papel narrativo y límites

Según `History.md`, el director visible es cordial y calculador. **Desde antes de la primera misión, quien aparece en la Oficina es Veyr imitando a Rusk**; el director auténtico sigue vivo y su situación se revela al final.

Esta pieza define la apariencia compartida del director. **No diseña la forma verdadera de Veyr**, no adelanta su revelación y no modifica las reglas del cambiaformas ni el canon. La referencia de Rusk auténtico es su apariencia de director, no una escena de cautiverio o rescate.

## Dirección visual

- Humano de **32×48 RGBA**, lateral hacia la **derecha**.
- Cabello canoso peinado hacia atrás, entradas y perfil maduro.
- Traje civil azul, camisa crema, corbata cobre, pañuelo y pequeño pin geométrico sin símbolos reales ni insignias militares.
- Postura erguida y mano adelantada en gesto de ofrecimiento: autoridad de oficina, no jefe militar ni monstruo evidente.
- Zapatos separados y con **ambas puntas hacia la derecha**.
- Outline de **1px**, luz superior izquierda y **24 colores opacos** en ambas variantes.

### Diferencia deliberadamente mínima

- **Rusk auténtico:** ligera elevación de la comisura, gesto algo más cordial.
- **Veyr imitando a Rusk:** sonrisa más contenida y horizontal, con **ceja ligeramente fruncida e inclinada hacia el ojo**, ajustada por petición del propietario sin exagerar el gesto malicioso.
- Cambian **cinco píxeles** respecto al auténtico: ceja en `(17,7)`, `(18,7)` y `(18,8)`; sonrisa en `(21,12)` y `(21,13)`, en coordenadas de lienzo desde cero. El cambio inicial solo afectaba a la sonrisa; la ceja es la revisión actual.
- Silueta, alfa, cuerpo, traje y pose **idénticos píxel a píxel**.
- La expresión de Veyr está en una **capa separada** sobre una copia exacta de Rusk. Ocultarla devuelve el rostro base.

Esta diferencia es una **prueba artística de expresión**, no un rasgo biológico permanente ni una pista obligatoria para el jugador. No hay ojos luminosos, símbolos de villano ni una transformación visible. Si se aprueba, las animaciones corporales podrán compartirse; los matices de actuación y diálogo seguirán siendo esenciales.

## Archivos

| Archivo | Uso |
|---|---|
| `rusk_static.pxo` | Rusk auténtico, fuente editable de 1 capa y 1 frame |
| `rusk_static.png`, `rusk_static_12x.png` | Export nativo 32×48 y preview 384×576 |
| `veyr_rusk_static.pxo` | Veyr bajo apariencia de Rusk: base idéntica + capa de expresión, 1 frame |
| `veyr_rusk_static.png`, `veyr_rusk_static_12x.png` | Export nativo 32×48 y preview 384×576; referencia para el director del hub inicial |
| `rusk_veyr_comparacion_8x.png` | Comparativa de revisión con etiquetas y fondo gris; no es un recurso del juego |

## Revisión realizada

Capturas ampliadas y comparativa revisadas. Se ajustó el tono de la sonrisa base para evitar que pareciera un bigote gris y, después, se inclinó levemente la ceja de Veyr a petición del propietario. Verificados: tamaños, alfa binario, fuentes editables, previews nearest exactos a 12×, separación y orientación de los zapatos; el diff confirma únicamente los cinco píxeles previstos de expresión. El PNG del Rusk auténtico permanece idéntico al del commit anterior.

Diseño estático cerrado con la ceja levemente fruncida de Veyr. Retratos y animaciones pendientes; su futura validación en Godot se añadirá al proyecto único `animaciones/`.
