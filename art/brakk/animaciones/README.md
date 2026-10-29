# Brakk y perforadora — paquete V1 para revisión

Propuestas originales producidas en Pixelorama con fuentes `.pxo` y PNG. Tras la revisión del propietario se corrigieron la captura de Brakk y las dos bandas de las orugas; **las versiones modificadas requieren nueva revisión visual**. No hay integración en Godot ni gameplay de jefe. Los diseños estáticos originales permanecen intactos.

| Proyecto | Acción | Celda | Frames / FPS | Uso previsto |
|---|---|---:|---:|---|
| `brakk_idle.pxo` | Reposo | 28×32 | 4 / 6 | Ciclo sutil de reflejos y luz |
| `brakk_talk.pxo` | Conversación | 28×32 | 4 / 6 | Gesto de boca, ciclo de revisión |
| `brakk_capture.pxo` | Rendición | 28×32 | 4 / 6 | Suelta el núcleo y baja el brazo unido a la manga; acción |
| `perforadora_idle.pxo` | Reposo | 96×64 | 4 / 6 | Bandas y estrías en movimiento, ciclo |
| `perforadora_running.pxo` | Funcionamiento | 96×64 | 4 / 8 | Estrías del taladro y banda de oruga, ciclo |
| `perforadora_anticipation.pxo` | Preparación | 96×64 | 4 / 8 | Desplazamiento del chasis y señal ámbar; acción |
| `perforadora_charge.pxo` | Embestida | 96×64 | 4 / 12 | Vibración mecánica y estrías, acción |
| `perforadora_recovery.pxo` | Recuperación | 96×64 | 4 / 8 | Retorno del chasis, acción |
| `perforadora_exposed.pxo` | Núcleo vulnerable | 96×64 | 4 / 6 | Pulso del núcleo trasero, ciclo |
| `perforadora_deactivate.pxo` | Desactivación | 96×64 | 5 / 6 | Núcleo y visor se apagan, acción |

**Lectura y límites:** las dos bandas visibles de la oruga se mueven en sentidos opuestos durante el funcionamiento y los estados animados; en el último frame de desactivación quedan paradas. El desplazamiento real de la embestida no está dibujado y corresponderá al gameplay. El reposo de Brakk no contiene respiración corporal y la animación de conversación solo mueve la boca. Los proyectos tienen **una capa editable por frame**, no piezas mecánicas separadas. El núcleo estaba visible en el diseño original; su pulso es un indicador propuesto de vulnerabilidad, no una regla implementada. El GIF de una acción se repite para inspección y no establece un bucle en el juego.

- `frames/`: PNG individuales y spritesheets exportados desde Pixelorama.
- `previews/`: GIF nativos, GIF ampliados con fondo gris de revisión y hojas de contacto. Los primeros dos reposos también tienen GIF 6×. Los fondos de revisión no forman parte del arte.
- `brakk_idle.gd` y `generar_bloque.gd`: recetas ejecutadas mediante Pixelorama-MCP; no son código de juego. `perforadora_idle.gd` es histórico: el reposo corregido se genera con `generar_bloque.gd`. Las fuentes de imagen se pasan por ruta absoluta en `source`.
- `verificar_bloque.py`: comprueba dimensiones, alfa, atlas, anclaje inferior, movimiento opuesto de las bandas, continuidad del brazo, duración de GIF y transiciones exactas preparación→embestida→recuperación; genera previews 4× a partir de los PNG. La comprobación no sustituye la revisión artística.

En `generar_bloque.gd`, `mode` es `talk`, `capture`, `idle` (perforadora), `running`, `anticipation`, `charge`, `recovery`, `exposed` o `deactivate`; `index` es el frame de la acción. Conservar todos los `.pxo` y PNG aprobados sin reescribirlos al integrar en Godot.
