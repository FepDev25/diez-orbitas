# Neotera — propuesta de fondo por planos V2

`generar_neotera.py` genera tres PNG RGBA originales de 1280×180 con Pillow: atmósfera y distrito lejano, naves y tuberías industriales, y cables y brazos automatizados decorativos. Son capas estáticas editables mediante código, no proyectos Pixelorama. `validar_neotera.py` comprueba reproducción exacta, dimensiones, alfa, cobertura de cámara y copias idénticas en Godot.

En `neotera_mvp.tscn` se desplazan respecto a la cámara con factores 0,30 / 0,15 / 0,05, redondeados a píxeles enteros. Los brazos son parte del fondo: no atacan ni tienen colisión. Terreno, personajes, puertas, consola y reglas no cambian; los PNG anteriores permanecen intactos. Se revisaron capturas de entrada, tramo medio y zona del jefe en Godot con posiciones preparadas; no son pruebas de combate. El arte y su legibilidad siguen pendientes de valoración del propietario.
