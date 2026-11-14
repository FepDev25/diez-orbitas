# Helíade y Nocturna: prototipos autónomos

Escenas independientes dentro del proyecto existente; no están conectadas al menú, Oficina ni campaña. Se pueden ejecutar con:

```sh
godot --path animaciones --scene res://modulos_orbitas/heliade.tscn
godot --path animaciones --scene res://modulos_orbitas/nocturna.tscn
godot --headless --path animaciones --script res://modulos_orbitas/prueba.gd
godot --headless --path animaciones --script res://modulos_orbitas/prueba_extremos.gd
godot --headless --path animaciones --script res://modulos_orbitas/recorrido_teclado.gd
```

Controles existentes de Nico: flechas para caminar/saltar/agacharse, S correr, A disparar, D interactuar/avanzar diálogo, R reinicio local. Tres puntos de salud; al perderlos se requiere R. Azul significa protección y dorado vulnerabilidad. Los guardianes persiguen dentro de un radio limitado y requieren dos impactos durante su ventana dorada. En Nocturna, la luz también los expone y protege a Nico de sus ataques de contacto.

**Helíade:** hablar con Nerea en la entrada, accionar los dos mecanismos, saltar las dos trampas de lanzas rítmicas y derrotar el coloso disparando durante su ventana dorada. D junto a Talos para detenerlo; D en el terminal del extremo derecho para recuperar las pruebas.

**Nocturna:** hablar con Rhel, atravesar los encuentros, activar con D el foco situado antes de Véspera y disparar durante sus cinco segundos de exposición. Sus proyectiles pueden esquivarse saltando; las bandas iluminadas intermitentes disipan proyectiles. D junto a Véspera tras derrotarla y D en el extremo derecho para liberar los suministros.

## Contrato de integración

Instanciar `heliade.tscn` o `nocturna.tscn` como escena activa a 320×180, con un viewport y sin otra cámara activa. Cada módulo crea su Nico, cámara, HUD y entrada; no consume ni cambia estado de Ferruna ni navega por sí mismo. Conectar antes de jugar:

```gdscript
nivel.contract_resolved.connect(func(mundo: String, resultado: Dictionary):
    # Guardar progreso y escoger transición desde el integrador.
    pass
)
```

Se emite una sola vez por intento, tras captura **y** recuperación: `mundo` es `"heliade"` o `"nocturna"`; `resultado` contiene `{"captured": true, "evidence_recovered": true}` más `fraud_exposed` en Helíade o `medical_supplies_released` en Nocturna. En Nocturna `evidence_recovered` representa suministros liberados. No hay persistencia ni retorno automático. R restablece únicamente el módulo y permite emitir de nuevo; el integrador debe hacer idempotente su tratamiento si conserva progreso. El módulo captura teclas no gestionadas, por lo que no debe coexistir con otro controlador activo. Las dependencias compartidas de solo lectura son `scenes/nico_sala.tscn`, su script y recursos.

## Arte y límites

Los fondos y personajes son pixel art original reproducible con `python3 animaciones/modulos_orbitas/arte.py` (Python y Pillow). La receta y los PNG están en este directorio; no hay fuentes `.pxo` ni capas separadas. Se usó código porque Pixelorama estaba ocupado por una tarea concurrente. Los sprites son estáticos y bastante más simples que Nico: **no son arte final aprobado ni se garantiza paridad de calidad**. Indicadores y varios mecanismos siguen dibujados por código. No se alteraron recursos canónicos.

Hay dos plataformas sólidas por mundo, dos interruptores y dos trampas de lanza en Helíade, guardianes perseguidores, coloso con articulaciones expuestas, Nerea y resolución. Su barrido amenaza 155 px a ambos lados, anuncia en dorado y golpea en rojo; puede saltarse. Nocturna incluye luces cíclicas que protegen de enemigos, Rhel, esbirros y Véspera móvil con proyectiles y foco. El destello y la línea anuncian hacia qué lado va a disparar. Los disparos de Nico deciden impacto principalmente por distancia horizontal; no hay hitboxes precisas ni navegación por niveles de altura. El coloso tiene un único patrón y Talos se representa en la parte superior de la máquina, no en una plataforma jugable separada. El viaje de sirena/SOS y la elección de ayuda se implementan en otra escena conectada por el anfitrión. El proyecto tiene audio provisional; este módulo no guarda partida. Falta valoración humana de arte, ritmo y combate; no declarar cumplimiento íntegro de History ni calidad final.

## Pruebas

Godot 4.7.2: `prueba.gd` hace 23 comprobaciones con posiciones y fases preparadas. `prueba_extremos.gd` comprueba ocho casos preparados: daño del coloso y salto, y dirección e impacto de proyectiles de Véspera a ambos lados y a 140 px. `recorrido_teclado.gd` envía eventos de teclado desde el inicio a través de ambos niveles, habla con los civiles, activa interruptores, supera encuentros/jefes y comprueba ambas señales de resolución, sin recolocar a Nico. La rutina observa posición, estado de los proyectiles y fases para dirigir la entrada; no demuestra sensación humana. Se corrió también con renderizado real y se inspeccionaron capturas de entrada y combate de ambos mundos; la revisión visual identificó la simplicidad del arte. El MCP de Godot no se utilizó por confirmación no respondida en el intento anterior. Los PNG de captura quedan en `/tmp/opencode/`, no se incluyen como arte de producción.

## Revisión visual de fondos

La receta `arte.py` genera fondos de 1280×180 con siluetas y alturas variadas: puerto y arquitectura solar para Helíade; cubiertas, chimeneas y ciudad nocturna para Nocturna. El suelo conserva sus dimensiones y el HUD tiene contorno oscuro para mantener contraste con el cielo claro. Son propuestas editables mediante código, sin aprobación artística. `godot --path animaciones --fixed-fps 60 --script res://modulos_orbitas/captura_arte.gd` guarda capturas de las entradas y de las arenas en `/tmp/opencode/`; las arenas preparan la posición de Nico solo para inspección visual.

## Revisión de personajes

La receta reconstruye Nerea, Rhel, Talos, Véspera, esbirro y autómata con rostros más pequeños, brazos separados, prendas con pliegues y botas ancladas; conserva lienzos 48×56 y pies en y=55. Son sprites estáticos generados por código, no fuentes Pixelorama ni diseños aprobados; siluetas, estilo y legibilidad siguen pendientes de valoración humana. No se cambió el comportamiento ni el coloso.

## Alcance de mecanismos y lectura del foco

Los interruptores requieren proximidad también en altura (incluida la plataforma), y el foco requiere estar cerca de su consola: no se activan desde un salto muy por encima. El foco de Nocturna conserva su ventana de cinco segundos y su reactivación; el HUD cuenta los segundos restantes y un haz acompaña a Véspera mientras está expuesta. Las lanzas y las luces intermitentes conservan sus ritmos. `prueba_mecanismos.gd` verifica altura, activación, daño y caducidad; `captura_foco.gd` prepara la posición y pulsa D para inspección visual. Revisión humana del ritmo y legibilidad pendiente.

## Luz y sombra de Nocturna

Los esbirros bajo una lámpara activa se detienen, no atacan y quedan expuestos; vuelven a perseguir y atacar cuando se apaga. `LUZ` y el indicador dorado muestran el estado, y Rhel lo explica. La inmunidad de Nico bajo luz y la disipación de proyectiles mantienen sus reglas anteriores; el foco de Véspera no cambia. `prueba_luz.gd` prepara posiciones y tiempos para comprobar inmovilización, exposición y retorno a sombra; `captura_luz.gd` prepara ambos estados para revisión visual. Sensación y balance requieren valoración humana.

## Ciclos de personajes V1

Nerea, Rhel, el autómata y el esbirro tienen ciclos sutiles de cuatro celdas 48×56: el torso sube un píxel mientras los pies permanecen anclados. Los NPC usan 4 FPS y los enemigos 6 FPS; un esbirro inmovilizado por luz mantiene la pose inicial. `dibujar_idle.py` genera los cuatro atlas a partir de los PNG estáticos conservados; `prueba_idle.py` verifica reproducción idéntica, variedad y pies fijos. Son propuestas de código sin fuentes animadas Pixelorama ni aprobación; no son ciclos de caminar o ataque. `captura_idle.gd` prepara posiciones y tiempos para comparar las poses junto a Nico.

## Palanca opcional de Helíade

La palanca señalizada entre las dos zonas de guardianes desactiva con D las lanzas junto a la puerta final; la primera trampa, los dos interruptores y la puerta mantienen sus reglas. Es opcional y R rearma las lanzas. Nerea explica su función y el rótulo cambia al activarla. `prueba_palanca_lanzas.gd` comprueba altura, activación, daño y reinicio; `recorrido_teclado.gd` la acciona durante el recorrido completo. `captura_palanca.gd` prepara la posición solo para revisión visual.

## Consola de luz de calle

En Nocturna, D junto a la consola opcional prolonga durante cinco segundos la lámpara de la calle situada junto al primer esbirro. La luz mantiene sus efectos existentes: detiene y expone al enemigo, protege a Nico y disipa proyectiles. El letrero muestra el tiempo; al agotarse, la lámpara vuelve a su ciclo normal y R reinicia la consola. No bloquea el camino ni cambia el foco del jefe. `prueba_consola_luz.gd` comprueba activación, altura, luz vecina, efecto y caducidad con estados preparados; `recorrido_teclado.gd` activa la consola desde la entrada. `captura_consola_luz.gd` prepara posición y reloj para inspección visual.

## Planos atmosféricos de Helíade y Nocturna

`dibujar_planos.py` genera dos atlas transparentes 640×100 por mundo: bandas de cielo e islas distantes para Helíade, y nubes y torres para Nocturna. Los planos se superponen al fondo conservado sin añadir colisiones, y se desplazan al 15 % y 35 % del movimiento visual de cámara, con posiciones enteras. No alteran reglas ni geometría. `prueba_planos.py` y `prueba_planos.gd` verifican reproducción, alfa y desplazamientos; `captura_planos.gd` prepara posiciones para inspección. Son propuestas de código sin fuente Pixelorama ni aprobación artística.

## Pórtico solar de Helíade

En el tramo posterior al segundo interruptor hay un rayo bajo: línea dorada de aviso durante 0,8 s, descarga roja durante 0,3 s y recuperación hasta el siguiente ciclo de cuatro segundos. En su área daña a Nico en suelo; se evita esperando o saltando. Nerea avisa del rayo. No sustituye las dos lanzas, interruptores ni el coloso, y no usa nuevos recursos gráficos. `prueba_rayo_solar.gd` prepara estados para revisar aviso, descarga, salto y extremos; `captura_rayo_solar.gd` prepara las fases para revisión. El recorrido con teclado completa ambos mundos sin preparar posición.

## Haz móvil de la fábrica de Nocturna

Un foco se desplaza por un carril entre x580 y x720, completa el vaivén en ocho segundos y proyecta una franja de 30 px. Usa las reglas de luz existentes: protege a Nico, inmoviliza y expone esbirros y disipa proyectiles; al pasar deja sombra. El carril y el haz son visibles, Rhel explica la opción, y no bloquean el recorrido ni modifican el foco de Véspera. `prueba_haz_fabrica.gd` prepara tiempos y posiciones para probar el efecto y `captura_haz_fabrica.gd` prepara dos fases visuales. El recorrido de teclado sigue completando ambos mundos.

## Ala de servicio opcional de Helíade

Tras capturar a Talos puede recorrerse hacia la derecha una extensión de 320 px del templo. Incluye una plataforma, un segundo pórtico con el aviso y la descarga del rayo solar y un suministro que recupera 1 punto de salud una sola vez; si Nico tiene toda la salud, queda disponible. Se regresa al terminal original para recuperar las pruebas, y la resolución directa sigue disponible. R reinicia el ala. La extensión reutiliza el fondo existente como propuesta y no cambia los archivos artísticos; necesita valoración humana. `prueba_ala_servicio.gd` prepara estados para comprobar acceso, uso, peligro, regreso y reinicio. `recorrido_teclado.gd` entra desde la apertura, cruza el rayo, recoge el suministro y vuelve al terminal sin recolocaciones; `captura_ala_servicio.gd` prepara estados para inspección visual.

Antes de capturar a Talos, una barrera y el texto «ALA: CAPTURA A TALOS» señalizan el límite existente; tras la captura dejan paso al rótulo del ala opcional. La barrera es solo dibujo, sin nueva colisión. `captura_bloqueo_ala.gd` prepara ambos estados para inspección visual.
