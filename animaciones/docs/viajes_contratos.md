# Viajes independientes de contratos 2–10

`res://scenes/viajes_contratos.tscn` es una escena autocontenida y no afecta `viaje_ferruna.tscn`. Reutiliza las animaciones de La Cuota 37 y el atlas de restos existente. Los nueve planetas y cuatro siluetas espaciales son pixel art original, todavía pendiente de aprobación humana. Se editan mediante `tools/generar_arte_viajes.py` (requiere Pillow), que genera `assets/viajes_contratos/planetas.png` y `encuentros.png`; son fuentes programáticas, **no proyectos Pixelorama ni capas editables**. El fondo de estrellas y nebulosa se dibuja en Godot.

## Integración

Instanciar y establecer `contrato` (entero 2–10) **antes de añadir al árbol**. Conectar la señal antes de iniciar; la escena no cambia automáticamente de escena ni escribe estado global:

```gdscript
var viaje = preload("res://scenes/viajes_contratos.tscn").instantiate()
viaje.contrato = 3
viaje.viaje_terminado.connect(_al_terminar_viaje)
add_child(viaje)

func _al_terminar_viaje(contrato: int, resultado: Dictionary) -> void:
    # Retirar la escena y decidir el siguiente destino desde la campaña.
    print(contrato, resultado)
```

El resultado contiene `casco` (1–3), `sos` (`"ayudar"`, `"seguir"` para contrato 3; `"ninguna"` en los demás), `incidente_atendido` (respuesta opcional de los viajes 5–7) e `incidente_resultado` (resultado concreto o `"sin_respuesta"`). Se emite una sola vez. El anfitrión conserva su propio estado y decide qué hacer con el resultado; el SOS no modifica el final principal. No hay viaje de regreso en esta escena. `R` reinicia vuelo, casco y elección; quedarse sin casco también reinicia. Flechas mueven como en Ferruna.

## Variantes

- 2: sirena y deriva vertical oscilante, contrarrestable con flechas, con obstáculos y ondas visuales; 3: SOS, A para ayudar o D para seguir, combate opcional con A y proyectiles enemigos; 4: emboscada y aviso de Ena; 5: anuncio de embargo; 6: diálogo sobre deuda y tiempo; 7: orden de prioridad sospechosa; 8: chatarra y llamadas; 9: asteroides y señal débil; 10: aviso clandestino con voz copiada e interceptores.
- Duración básica 14 segundos. En 3 la elección detiene el reloj y, al ayudar, el vuelo continúa hasta despejar los tres piratas, incluso si ya han transcurrido los 14 segundos. En 5–7 no hay peligros. No hay audio de sirena ni actuación de voz; los mensajes son texto. Los encuentros de 4 y 10 son evasión, no combate.
- En 5–7, D permite responder al anuncio bancario, a Bixo o a la señal interceptada. Es opcional y no detiene el vuelo; el resultado registra si se respondió.
- Balance, legibilidad y gráficos requieren revisión humana; los mensajes son propuestas coherentes con `History.md`, no cambios de canon.

Pruebas: `godot --headless --path animaciones --script res://tests/validar_viajes_contratos.gd` (46 comprobaciones). `godot --path animaciones --script res://tests/revisar_viajes_tiempo_real.gd` recorre los nueve viajes y ambas opciones del SOS con eventos de teclado y reloj real, sin preparar posiciones ni reloj; guarda capturas locales en `/tmp/opencode/viajes_revision/`. La revisión visual local cubrió SOS, sirena, piratas, emboscada, Brevía, Dominio Áureo, Tierra Silente y Mímesis. La ayuda automática escoge una ruta segura y dispara a cada pirata; no sustituye la valoración humana del balance ni demuestra una campaña completa.

### Respuestas opcionales en viajes 5–7

D es opcional y el reloj no espera una decisión. En Neotera cambia a control manual y aumenta la velocidad de desplazamiento de 90 a 110 px/s durante ese viaje (`control_manual`); en Brevía registra el envío de un aviso de llegada (`aviso_enviado`); en Dominio Áureo registra la señal interceptada sin identificar su origen (`senal_registrada`). No responder devuelve `sin_respuesta`. Estos hechos se guardan en `incidente_resultado` dentro del resultado temporal de viaje, además de conservar `incidente_atendido`, `sos` y `casco`; el aviso añade una respuesta de Sela al llegar a Brevía y la señal añade una línea de Ena al llegar al Dominio. Sin responder, o al ejecutar escenas aisladas, se conserva el diálogo inicial anterior. R restaura nave, elección y viaje. `godot --headless --fixed-fps 240 --path animaciones --script res://tests/validar_incidentes_05_07.gd` prueba respuesta, omisión, resultado y reinicio; `res://tests/captura_incidentes_05_07.gd` produce muestras en `/tmp/opencode/`.

`godot --headless --fixed-fps 240 --path animaciones --script res://tests/validar_contexto_viaje_06_07.gd` comprueba ambos resultados mediante viajes reales, omisión y reinicio; `recorrido_campana_real.gd` elige ambas respuestas desde la apertura y verifica las líneas sin preparar el estado.
