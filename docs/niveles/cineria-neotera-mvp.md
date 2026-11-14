# Cineria y Neotera: prototipos independientes

Ejecutar desde la raíz:

```sh
godot --path animaciones --scene res://scenes/cineria_mvp.tscn
godot --path animaciones --scene res://scenes/neotera_mvp.tscn
godot --headless --path animaciones --script res://tests/validar_cineria_neotera_mvp.gd
```

Flechas izquierda/derecha mueven, arriba salta, abajo protege brevemente, A dispara, S corre, D interactúa/avanza diálogo y R reinicia. En Cineria, D junto a la mensajera da su testimonio; dos mercenarios se protegen fuera de la apertura dorada. En Neotera, D junto a Omi-4 habilita la primera compuerta; la segunda alterna abierta/cerrada cada dos segundos, la cinta empuja y el dron hace daño por contacto. Derrota al enemigo cuando su barra esté dorada; al llegar al jefe, dispara también durante su apertura dorada. Tras los tres impactos y el diálogo, D junto al jefe resuelve el contrato. No existe guardado.

## Interfaz para integrar

Cada escena es autónoma y no modifica el flujo actual. Instanciar `res://scenes/cineria_mvp.tscn` o `res://scenes/neotera_mvp.tscn`; no requiere argumentos. La raíz emite una sola vez `completed(result: Dictionary)` al interactuar tras el combate. El receptor decide transición y persistencia: la escena no cambia de nivel automáticamente. `result` también queda disponible en la raíz.

- Cineria: `{world: "cineria", caldor_escaped: true, payment_withheld: true, three_cuts_clue: true}`.
- Neotera: `{world: "neotera", vox_captured: true, service_restored: true, biometric_reader: true}`.

El resultado ocurre antes de terminar los últimos diálogos, por lo que el integrador debe esperar si quiere mostrarlos antes de salir. R reinicia la escena y borra el resultado local.

## Limitaciones importantes

Son prototipos, no niveles completos ni aprobados. Dos fondos originales 320×180 y una lámina de seis personajes estáticos 32×48 se dibujaron en Pixelorama: fuentes editables de **una sola capa** `art/cineria_neotera/*.pxo` y PNG en `animaciones/assets/cineria_neotera/`. Los personajes son bocetos V0 sin animaciones ni aprobación artística; no tienen la calidad de los recursos de Ferruna. Los fondos se repiten tres veces.

En Cineria, un hueco de 120 px requiere usar las tres vigas unidireccionales; caer devuelve a Nico al borde y puede quitar salud. Dos mercenarios patrullan dentro de límites y muestran aviso naranja antes del ataque, azul durante protección y dorado en apertura. El ataque de espada es una zona temporal dibujada, no una animación ni hitbox de arma. Neotera tiene cinta, dron con desplazamiento acotado y aviso previo, y puerta temporizada con límite por posición, no física. Vox salta siguiendo una trayectoria que también afecta su zona de contacto y origen de las ráfagas; no tiene animación de exoesqueleto ni colisión física de cuerpo completo. Las colisiones y patrones no alcanzan aún el detalle de Ferruna. No hay torretas, viajes, campaña, persistencia, entrega/pago real, audio ni integración del lector con el final. Se reutilizan la escena y sprites canónicos de Nico sin modificarlos.

La prueba automatizada utiliza eventos de teclado para cerrar el diálogo inicial, caminar y saltar; prepara posiciones y reloj y llama directamente a las acciones restantes. Verifica estados, patrulla, trayectoria de Vox y resultados, **no** es una partida integral con teclado ni verifica que el recorrido sea superable. `tests/captura_cineria_neotera.gd` captura los inicios de las dos escenas con render real en `/tmp/opencode/`; la revisión detectó y corrigió contraste de los cuadros de diálogo. No se inspeccionaron visualmente los encuentros ni se validó el equilibrio. Queda pendiente una partida íntegra sin preparar estados y revisión humana de arte y gameplay.
