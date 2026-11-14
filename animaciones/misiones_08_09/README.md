# Misiones 8 y 9 — prototipos ampliados independientes

```sh
godot --path animaciones --scene res://misiones_08_09/tierra_silente.tscn
godot --path animaciones --scene res://misiones_08_09/ultima_brasa.tscn
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/prueba.gd
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/mecanicas.gd
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/auditoria.gd
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/teclado.gd
python animaciones/misiones_08_09/probar_arte_v2.py
```

Flechas: mover/saltar/agachar; S: correr; A: disparar; D: hablar/interactuar y avanzar; R: reiniciar. Ada/Tera dan contexto y una pista. Las coberturas bloquean movimiento y disparos; se pueden saltar. Hay dos adversarios que patrullan, persiguen, anuncian y atacan, con dos impactos cada uno. Al entrar en la arena, una barrera limita la retirada hasta la victoria. El jefe alterna embestida y barrido completo de suelo: amarillo anuncia, rojo indica ataque. **Evitar el contacto** (saltar el barrido) para abrir una pieza dorada: cada patrón abre una pieza distinta, con máximo un impacto por apertura. El contacto también bloquea la apertura si Nico tiene invulnerabilidad o protección activa. Tras romper ambas, D cerca del vehículo señalado captura; D junto a la caja marcada recupera suministros. Ambas interacciones exigen proximidad horizontal y vertical. En Tierra, la pasarela marcada cae tras pisarla y la caída resta salud y restaura el apoyo; en Brasa hay ráfagas periódicas.

## Interfaz para integración

Instanciar cualquiera de las escenas antes de añadirla al árbol; conectar `mission_completed(result: Dictionary)`. Emite **una sola vez**, al recuperar suministros después de capturar:

```
{mission: 8 o 9, complete: true, criminal_captured: true,
 supplies_restored: true, mimesis_chart: false en 8 / true en 9}
```

No cambia de escena ni accede a campaña o guardado; el integrador decide cómo conservar el resultado y salir. La señal se emite al comenzar el diálogo final, no al terminarlo; para no ocultarlo esperar a que `dialogo` quede vacío. R reinicia la escena completa; no se transfiere salud ni orientación. El anfitrión de campaña ya conecta estas señales y espera al cierre del diálogo antes de regresar a Oficina.

## Arte y revisión

`atlas.pxo` y `fondos.pxo` son fuentes históricas editables de **una capa**, conservadas sin cambios. Los activos actuales son `enemigos_v2.png`, `jefes_v2.png` y `fondos_v2.png`, originales y reproducibles con `dibujar_personajes_v2.py` y `dibujar_fondos_v2.py` (Python + Pillow; el segundo parte de `fondos.png`). Los scripts son la fuente editable: los PNG V2 **no tienen proyectos `.pxo` por capas**. Nico reutiliza la escena y arte aprobados. Los atlas contienen ocho celdas por mundo: patrulla, aviso, ataque, recuperación/daño y derrota, con anclaje común; Godot selecciona poses por estado y añade destello, estelas y marcas de peligro. Los fondos incorporan autopista rota, tecnología ocupante, estación averiada, vidrios y depósito de oxígeno. Se revisaron capturas de enemigos y de aviso, embestida y apertura de jefes mediante `captura_presentacion.gd` y `captura_jefes.gd`; posiciones/fases preparadas, no capturas del recorrido completo. No se tocó la sesión Pixelorama compartida. El arte y las escenas no están aprobados por el propietario.

## Pruebas y límites

Godot 4.7.2: `prueba.gd` comprueba testigos, blindaje, una pieza por apertura, proximidad horizontal/vertical y orden captura/recogida/señal con posiciones y fases preparadas. `mecanicas.gd` comprueba caída/restitución del puente, viento y persecución, con posiciones preparadas. `auditoria.gd` comprueba con raycasts reales que una cobertura corta el disparo y que al despejarla alcanza; además prueba seis posiciones de suelo en el barrido, salto y bloqueo de apertura incluso con invulnerabilidad. `teclado.gd` envía eventos de teclado desde el inicio hasta la resolución en ambos mundos, sin recolocaciones ni alterar salud o tiempos; usa `--fixed-fps`, salta dos ataques y rompe las dos piezas en ciclos distintos. `probar_arte_v2.py` verifica reproducción idéntica de PNG, dimensiones, transparencia y variedad de poses. La ruta no visita los diálogos opcionales y no sustituye la evaluación humana de sensación y balance. Las capturas preparan posiciones y fases. Las pruebas y capturas se ejecutaron directamente con Godot.

**Pendientes:** las zonas son contiguas en un único mapa corto, no escenas separadas ni niveles terminados. Las plataformas/coberturas son simples; el puente frágil es un único tramo. Hay un único arquetipo de IA por mundo, sin navegación física de plataformas ni colisiones de enemigo con coberturas; el dron comparte ataque corto con el saqueador. Los dos jefes comparten reglas y tiempos, y su chasis no es una colisión física sólida; el ataque usa comprobación geométrica. Las secuencias son propuestas de pocos fotogramas y sus fuentes son scripts, no proyectos Pixelorama animados; algunos movimientos son sutiles. La captura y restitución no tienen animaciones de personajes. Los viajes de ida y el regreso por hangar los gestiona el anfitrión; no hay viaje de vuelta jugable para estos contratos ni persistencia. La carta es una bandera incidental, no un objeto físico. Escenas, dificultad, arte y diálogos necesitan revisión humana.

### Testigos: revisión visual

Ada y Tera usan `testigos_v2.png`, dos celdas transparentes de 24×40 con pies en y=39, generadas con `python3 animaciones/misiones_08_09/dibujar_testigos.py` (Pillow). La ropa, iluminación y accesorios diferencian a ambas; posición e interacción permanecen iguales. El atlas previo y su fuente `.pxo` se conservan intactos: estos sprites son una propuesta estática generada por código, sin fuentes Pixelorama ni aprobación artística. `godot --path animaciones --fixed-fps 60 --script res://misiones_08_09/captura_testigos.gd` cierra la introducción con eventos de teclado y guarda capturas junto a Nico en `/tmp/opencode/`.

Los testigos usan además `testigos_idle.png`, cuatro celdas por personaje a 4 FPS generadas por `dibujar_testigos_idle.py` desde el estático. El ciclo es una variación muy sutil de la luz del pecho que sugiere respiración; contorno, pies, brazos y cabeza permanecen fijos. Se pausa con el reloj de la misión durante diálogos. Las capturas de `captura_testigos.gd` recogen las cuatro fases en `/tmp/opencode/`; aún requieren valoración humana y no son animaciones `.pxo`.

### Contacto y cobertura

Los ataques próximos de dron y saqueador comprueban los sólidos entre el enemigo y Nico: si una cobertura los separa, no causan daño y aparece `CUBIERTO` con una marca en el punto de contacto. El ataque abierto sigue causando daño; la cobertura ya bloqueaba disparos de Nico. Los barridos de jefe conservan sus reglas propias y no se bloquean con esta comprobación. `prueba_cobertura.gd` prepara ambos lados y contacto libre en cada mundo; `captura_cobertura.gd` prepara posiciones solo para inspeccionar el indicador. El recorrido `teclado.gd` completa ambos mundos sin preparar posición. El derrumbe y las ráfagas mantienen sus reglas existentes y siguen sujetos a revisión humana.

### Resistencia a la ráfaga

Durante el viento de Última Brasa, mantener abajo con Nico apoyado reduce el desplazamiento ambiental de 25 a 5 px/s; en el aire sigue siendo de 25 px/s. Tera lo explica y el HUD lo recuerda durante la ráfaga. No hay medidor de supervivencia ni cambios al resultado narrativo. `prueba_viento.gd` prepara posición y reloj y usa entradas reales para contrastar estar de pie, agachado y en el aire; `captura_viento.gd` prepara posición y reloj para inspección visual. El recorrido autónomo de ambos mundos también pasa sin preparar posiciones.

### Planos atmosféricos V1

Dos atlas originales transparentes (`parallax_lejos_v1.png`, `parallax_medio_v1.png`) añaden bandas de atmósfera y siluetas lejanas diferenciadas para cada mundo. `dibujar_parallax.py` los genera con Pillow; se dibujan sin colisión sobre el fondo existente, limitados al cielo y sin reemplazar los recursos ni la geometría previos. Los planos siguen la cámara a 15 % y 35 % de su desplazamiento visual, con posiciones enteras. `prueba_parallax.py` verifica reproducción, tamaño y transparencia; `prueba_parallax.gd` comprueba velocidades y límites. `captura_parallax.gd` prepara posiciones para inspección visual. Son propuestas de código sin fuente Pixelorama ni aprobación artística.

### Segundo tramo recuperable de Tierra Silente

En el túnel, después de la cobertura, un segundo tramo marcado de 32 px cede tras 0,75 s de apoyo. Si Nico cae, pierde un punto de salud y vuelve al apoyo cercano; el suelo se reconstruye. Si lo cruza antes de que ceda, las consolas a ambos lados permiten rearmarlo con D. El resultado añade `puente_rearmado` sin cambiar captura ni suministros; R reinicia la sala. `prueba_puente_secundario.gd` prepara casos para comprobar caída y rearme desde ambos lados. `recorrido_puente.gd` juega desde la entrada, provoca la caída, vuelve, rearma y completa el contrato por teclado sin recolocar actores. `captura_puente_secundario.gd` prepara posiciones para revisar el hueco y los controles. Pendiente valoración humana de sensación y dificultad.

### Reserva opcional de Última Brasa

Una plataforma de paso único elevada junto al primer encuentro permite saltar hasta una reserva de aire. Con D, Nico la recupera para el refugio y restaura hasta un punto de salud una sola vez; no revive a Nico ni sustituye el cargamento que debe recuperarse tras capturar a Krann. Su uso se registra como `reserva_refugio` en el resultado y no bloquea la ruta directa. Reutiliza el recurso de oxígeno existente. `prueba_reserva_refugio.gd` prepara estados para comprobar plataforma, salud y resultado; `recorrido_reserva.gd` salta, recoge la reserva y completa la misión con teclado desde la entrada sin recolocaciones. `captura_reserva_refugio.gd` prepara la posición para inspección visual. Pendiente valoración humana del salto y del balance.
