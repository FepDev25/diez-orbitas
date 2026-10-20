# Ena Sol — propuesta estática V1

**Estado: pendiente de aprobación visual del propietario.** Diseño original creado con Pixelorama-MCP; sin animaciones, retrato ni integración en Godot todavía.

## Personaje y dirección visual

Según `History.md`, Ena es la analista de comunicaciones de la Oficina: tranquila, observadora y capaz de reconocer patrones de señales y silencios. Será la primera aliada que sospecha del director. Esta pieza propone su apariencia sin modificar el canon narrativo.

- Humana de **32×48 RGBA**, vista lateral hacia la **derecha**.
- Pelo corto oscuro con reflejos gris violáceo; perfil sereno y postura de escucha.
- Auricular de una oreja con diadema clara e indicador teal; una mano apoyada en el auricular.
- Chaqueta ciruela desaturada, camiseta teal, pantalón azul pizarra y zapatos grises bajos.
- Receptor compacto sostenido a la cintura, con una pequeña forma de onda en pantalla, no formularios.
- Zapatos separados y con **ambas puntas hacia la derecha**.
- Outline de **1px**, luz superior izquierda, sombreado por grupos y **24 colores opacos**.

Pelo, vestuario, accesorios y pose la diferencian de Mara: escuchar y leer señales, frente a tramitar contratos. Son propuestas artísticas sujetas a aprobación.

## Archivos

| Archivo | Uso |
|---|---|
| `ena_static.pxo` | Fuente editable, 1 capa y 1 frame |
| `ena_static.png` | Export nativo 32×48 con transparencia |
| `ena_static_12x.png` | Preview nearest 384×576 |

## Revisión y controles técnicos

Revisadas las vistas ampliada y nativa. Se amplió la pantalla y se ajustó su forma de onda para distinguirla de un icono de cruz. Comprobados tamaño, alfa binario sin fondo opaco, fuente editable, preview exacto a 12×, margen derecho y separación/orientación de ambos zapatos.

Siguiente paso: aprobación o ajustes del propietario. Retrato y animaciones pendientes; su futura prueba en Godot se incorporará al proyecto único `animaciones/`.
