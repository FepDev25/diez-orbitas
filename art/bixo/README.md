# Bixo — propuesta estática V1

**Estado: pendiente de aprobación visual del propietario.** Diseño original creado con Pixelorama-MCP; sin animaciones, retrato ni integración en Godot todavía.

## Personaje y dirección visual

Según `History.md`, Bixo es el mecánico de origen anfibio de la Oficina: improvisa reparaciones, adora La Cuota 37 y negocia por chatarra. Esta propuesta define su apariencia sin añadir canon sobre su especie o procedencia.

- **32×40 RGBA**, vista lateral hacia la **derecha**; figura compacta, no humana.
- Cabeza anfibia ancha, hocico plano sin nariz humana, ojo ámbar elevado y pliegues laterales.
- Piel verde salvia con sombras teal, pequeñas manchas y garganta clara.
- Mono de trabajo ocre remendado, peto con bolsillo, mangas recogidas y cinturón de herramientas.
- Llave de boca abierta en la mano delantera; mano libre con dedos cortos palmeados.
- Botas de trabajo separadas, con **ambas puntas hacia la derecha**.
- Outline de **1px**, luz superior izquierda, sombreado por grupos y **20 colores opacos**.

La silueta, anatomía y paleta diferencian a Bixo de los humanos del hub y de los enanos de Ferruna. Vestuario y rasgos son propuestas artísticas sujetas a aprobación.

## Archivos

| Archivo | Uso |
|---|---|
| `bixo_static.pxo` | Fuente editable, 1 capa y 1 frame |
| `bixo_static.png` | Export nativo 32×40 con transparencia |
| `bixo_static_12x.png` | Preview nearest 384×480 |

## Revisión y controles técnicos

Revisadas las vistas ampliada y nativa. Se ajustaron las manchas de piel, las puntadas del parche y el borde de la llave. Comprobados tamaño, alfa binario, fuente editable, preview exacto a 12×, separación y orientación de las botas; el contorno de la herramienta permanece dentro del lienzo.

Siguiente paso: aprobación o ajustes del propietario. El retrato y las animaciones quedan pendientes; su futura validación en Godot se hará dentro del proyecto único `animaciones/`.
