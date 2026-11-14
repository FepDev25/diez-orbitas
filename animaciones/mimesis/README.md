# Mímesis — escena autónoma en desarrollo

Entrada: `godot --path animaciones --scene res://mimesis/mimesis.tscn`. No altera la escena principal ni el estado global. También se puede instanciar como `PackedScene`: supone que Nico trae el lector de Neotera y conoce las pistas anteriores; no comprueba progreso previo.

Controles: flechas izquierda/derecha, arriba salto, S correr, A disparar, D interactuar/avanzar (Enter también avanza), R reiniciar toda la escena. Derrota al mercenario y al guardián y avanza a la derecha. En el santuario la línea ámbar anuncia el alcance y la zona roja indica el ataque: esquiva y dispara durante recuperación. A media vida, usa D cerca de Veyr para identificarlo y termina el combate. Habla con Iril y activa el archivo con D; avanza el epílogo.

Salida: señal `finalizado(resultado: Dictionary)` tras cerrar el último diálogo, una sola vez, con `contract_complete`, `veyr_detained`, `evidence_published` y `rusk_rescued` a `true`. La escena permanece en pantalla final; el integrador decide transición y persistencia. No modifica el estado compartido ni guarda partida. R usa `reload_current_scene`: si se integra como hija habrá que sustituir ese reinicio o instanciarla como escena principal.

## Arte y pruebas

`crear_arte.py` es la fuente editable y reproducible, con Pillow, de las tres ilustraciones PNG y del sprite estático original de Iril. Son imágenes planas, **no proyectos Pixelorama ni capas editables separadas**, y requieren valoración artística. Los demás personajes usan recursos existentes: guardia/autómata de Ferruna para los dos encuentros y Rusk/Mara/Bixo/Ena para Veyr. La Oficina reutiliza su fondo anterior.

- `godot --headless --path animaciones --script res://mimesis/test_mimesis.gd`: comprobaciones de estados con posiciones/tiempos preparados.
- `godot --path animaciones --script res://mimesis/test_teclado.gd`: partida desde entrada a epílogo mediante eventos de teclado, sin modificar posiciones ni adelantar el reloj. En entorno gráfico guarda capturas de inicio, santuario e Iril en `/tmp/opencode/`. También funciona con `--headless`, sin capturas. La prueba dispara desde distancia segura: no demuestra esquiva ni equilibrio.

**Pendiente:** la revisión visual muestra composiciones e Iril estático todavía simples; no son calidad Ferruna ni cuentan con aprobación del propietario. Faltan ilustraciones Pixelorama por capas y animaciones originales de Iril, mercenarios, guardianes y forma propia de Veyr. El combate es sencillo y admite disparar desde fuera de alcance; falta pulido de IA, plataformas, variedad y una prueba humana de sensación. El rescate de Rusk es narrado, no jugable; no hay viaje/interceptores, voces, audio ni guardado. El epílogo usa diálogos sobre la Oficina, no escenifica el embarque. No se afirma campaña ni nivel final terminados.
