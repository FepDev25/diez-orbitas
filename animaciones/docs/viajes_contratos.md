# Viajes independientes de contratos 2–10

`res://scenes/viajes_contratos.tscn` es una escena autocontenida, aún **no conectada a la campaña** y sin afectar `viaje_ferruna.tscn`. Reutiliza las animaciones de La Cuota 37 y el atlas de restos existente; los planetas, naves hostiles y chatarra son gráficos geométricos provisionales dibujados en Godot, no arte Pixelorama aprobado.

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

El resultado contiene `casco` (1–3) y `sos` (`"ayudar"`, `"seguir"` para contrato 3; `"ninguna"` en los demás). Se emite una sola vez. El anfitrión conserva su propio estado y decide qué hacer con el resultado; el SOS no modifica el final principal. No hay viaje de regreso en esta escena. `R` reinicia vuelo, casco y elección; quedarse sin casco también reinicia. Flechas mueven como en Ferruna.

## Variantes

- 2: sirena y deriva vertical suave con obstáculos; 3: SOS, A para ayudar o D para seguir, combate opcional con A y proyectiles enemigos; 4: emboscada y aviso de Ena; 5: anuncio de embargo; 6: diálogo sobre deuda y tiempo; 7: orden de prioridad sospechosa; 8: chatarra y llamadas; 9: asteroides y señal débil; 10: aviso con voz alterada e interceptores.
- Duración básica 14 segundos. En 3 la elección detiene el reloj y, al ayudar, el vuelo continúa hasta despejar los tres piratas, incluso si ya han transcurrido los 14 segundos. En 5–7 no hay peligros. No hay audio de sirena ni actuación de voz; los mensajes son texto. Los encuentros de 4 y 10 son evasión, no combate.
- Balance, legibilidad y gráficos requieren revisión humana; los mensajes son propuestas coherentes con `History.md`, no cambios de canon.

Pruebas: `godot --headless --path animaciones --script res://tests/validar_viajes_contratos.gd`. No sustituye una partida visual ni integra los niveles 2–10.
