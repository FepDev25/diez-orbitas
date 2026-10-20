# Mara Quill — propuesta estática V1

**Estado: pendiente de aprobación visual del propietario.** Diseño original creado con Pixelorama-MCP. Sin animaciones, retrato ni integración en Godot todavía.

## Personaje y dirección visual

Según `History.md`, Mara es la operadora de contratos de la Oficina: organizada, sarcástica y obsesionada con los formularios. Cree en los procedimientos porque permiten que la agencia pague. Esta pieza propone su apariencia, sin modificar el canon narrativo.

- Humana de **32×48**, vista lateral hacia la **derecha**, postura de trabajo sin armas.
- Pelo castaño cobrizo recogido en un moño; expresión contenida y boca recta.
- Chaqueta verde petróleo, blusa crema, acreditación de empleada y pantalón gris pizarra.
- Tableta con campos de formulario visibles, sostenida con el brazo flexionado; mano libre a la cintura.
- Zapatos bajos, separados y con **ambas puntas hacia la derecha**.
- Outline de **1px**, luz superior izquierda, sombreado por grupos y **23 colores opacos**.

Paleta y silueta diferenciadas de Nico y de Dorna, manteniendo el lenguaje pixel art del conjunto. Vestuario y accesorios son propuestas artísticas sujetas a revisión.

## Archivos

| Archivo | Uso |
|---|---|
| `mara_static.pxo` | Fuente editable, 1 capa y 1 frame |
| `mara_static.png` | Export nativo 32×48 RGBA |
| `mara_static_12x.png` | Preview nearest 384×576 |

## Revisión y controles técnicos

Revisadas las vistas ampliada y nativa. Correcciones: acreditación más legible, detalle del recogido y separación/apoyo de ambos zapatos. Comprobados tamaño constante, alfa binario sin fondo opaco, fuente editable, preview exacto a 12× y orientación de las dos puntas hacia la derecha.

Siguiente paso: aprobación o ajustes del propietario. El retrato 32×32 y las animaciones quedan pendientes; si se producen, su prueba en Godot deberá incorporarse al proyecto único `animaciones/`.
