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

Son prototipos muy reducidos, no niveles completos ni aprobados. Dos fondos originales 320×180 se dibujaron en Pixelorama: fuentes editables de **una sola capa** `art/cineria_neotera/*.pxo` y PNG en `animaciones/assets/cineria_neotera/`; se repiten tres veces y se han inspeccionado como imagen, no como composición final de nivel. Personajes nuevos, enemigos, jefes y geometría siguen siendo rectángulos de código sin sprites ni animaciones propias. Las tres vigas de Cineria son plataformas unidireccionales opcionales sobre un suelo continuo; hay dos mercenarios inmóviles y mensajera interactiva. El ataque de espada es una zona temporal dibujada, no una animación ni hitbox de arma. Neotera tiene cinta, un dron estático por contacto y una puerta temporizada con límite por posición, no física; Vox tiene salto solo visual y ráfagas simplificadas, no un exoesqueleto animado. Las colisiones y patrones no alcanzan aún el detalle de Ferruna. No hay torretas, viajes, campaña, persistencia, entrega/pago real, audio ni integración del lector con el final. Se reutilizan la escena y sprites canónicos de Nico sin modificarlos. Los gráficos y la jugabilidad requieren revisión humana y producción artística.

La prueba automatizada utiliza eventos de teclado para cerrar el diálogo inicial, caminar y saltar; prepara posiciones y reloj y llama directamente a las acciones restantes. Verifica estados y resultados, **no** es una partida integral con teclado ni una valoración visual del juego o del equilibrio.
