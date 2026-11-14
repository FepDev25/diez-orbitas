# Cineria — propuesta de fondo por planos V2

`generar_cineria.py` genera tres PNG RGBA originales de 1280×180 con Pillow: atmósfera y cumbres, arquitectura y arcos erosionados, y estandartes y escombros. Son capas estáticas editables mediante código, no proyectos Pixelorama. `validar_cineria.py` comprueba reproducción exacta, dimensiones, alfa y copias idénticas en Godot.

En `cineria_mvp.tscn` se desplazan respecto a la cámara con factores 0,30 / 0,15 / 0,05, redondeados a píxeles enteros. El terreno, las vigas, personajes y reglas no cambian; los PNG anteriores permanecen intactos. Se inspeccionaron capturas de entrada, tramo medio y arena en Godot con posiciones preparadas, no como prueba de combate. Esta propuesta requiere valoración artística y de legibilidad del propietario; no es una aprobación de calidad final.
