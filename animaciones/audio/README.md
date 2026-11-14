# Audio de prueba

`generar_audio.py` sintetiza cuatro archivos WAV PCM mono a 22.050 Hz mediante funciones matemáticas de la biblioteca estándar de Python, sin muestras ni recursos de terceros. Produce una frase instrumental de ocho segundos y tres efectos (interfaz, disparo y daño). Ejecutar `python3 animaciones/audio/generar_audio.py` para reproducirlos.

La música se repite durante la sesión; M pausa o reanuda música y efectos en cualquier escena. El silencio dura solo hasta cerrar el juego. Los efectos de disparo y daño están integrados en Nico compartido, y el de interfaz en el menú y diálogo breve; los módulos que implementan sus propios controles todavía no tienen efectos individuales. La galería también comparte la música. No hay mezcla por escena ni ajustes separados de volumen. En pruebas headless se omite la reproducción para evitar recursos de audio activos al cerrar; la prueba de reproducción necesita Godot gráfico:

`godot --path animaciones --script res://tests/validar_audio.gd`

El resultado es una propuesta provisional y requiere escucha y valoración del propietario; no se ha verificado calidad de mezcla en distintos dispositivos.
