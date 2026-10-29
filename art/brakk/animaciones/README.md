# Brakk y perforadora — primeras pruebas de reposo

Dos **borradores**, sin aprobación artística ni integración en Godot. Conservan intactos los diseños estáticos aprobados en `art/brakk/`.

| Proyecto editable | Celda | Frames / FPS | Prueba |
|---|---:|---:|---|
| `brakk_idle.pxo` | 28×32 | 4 / 6 | Reflejo de barba y pequeño pulso luminoso. Pies y silueta fijos. |
| `perforadora_idle.pxo` | 96×64 | 4 / 6 | Reflejo en banda superior de oruga y pulso del núcleo. Apoyo fijo. |

Estos ciclos son **muy sutiles**: no incluyen respiración corporal, giro del taladro, motores animados ni desplazamiento de la perforadora. No sustituyen los estados de combate y aún no se ha establecido que basten para el personaje o jefe.

- `frames/`: exportaciones PNG y spritesheets desde Pixelorama. El primer frame coincide exactamente con cada PNG estático aprobado.
- `previews/`: GIF exportado por Pixelorama y copia ampliada 6× para facilitar la revisión; no corresponde a escala jugable.
- `*.gd`: recetas ejecutadas mediante `eval_gdscript` en Pixelorama; pasar `source` con la ruta absoluta al PNG original y `phase` con el índice de fase. No son código de gameplay.

Verificados dimensiones constantes, primer frame idéntico al original, ausencia de movimiento en las cuatro filas inferiores y diferencias reales en cada frame. Revisados los frames en Pixelorama. Las variaciones son solo propuestas y requieren revisión artística del propietario; todavía faltan conversación, captura, animaciones de taladro y los estados de embestida, recuperación, vulnerabilidad y desactivación.
