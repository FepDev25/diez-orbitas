# Cineria y Neotera: prototipos independientes

Ejecutar desde la raíz:

```sh
godot --path animaciones --scene res://scenes/cineria_mvp.tscn
godot --path animaciones --scene res://scenes/neotera_mvp.tscn
godot --headless --path animaciones --script res://tests/validar_cineria_neotera_mvp.gd
```

Flechas izquierda/derecha mueven, arriba salta, abajo protege brevemente, A dispara, S corre, D interactúa/avanza diálogo y R reinicia. En Neotera, D junto a Omi-4 abre la compuerta. Derrota al enemigo cuando su barra esté dorada; al llegar al jefe, dispara también durante su apertura dorada. Tras los tres impactos y el diálogo, D junto al jefe resuelve el contrato. No existe guardado.

## Interfaz para integrar

Cada escena es autónoma y no modifica el flujo actual. Instanciar `res://scenes/cineria_mvp.tscn` o `res://scenes/neotera_mvp.tscn`; no requiere argumentos. La raíz emite una sola vez `completed(result: Dictionary)` al interactuar tras el combate. El receptor decide transición y persistencia: la escena no cambia de nivel automáticamente. `result` también queda disponible en la raíz.

- Cineria: `{world: "cineria", caldor_escaped: true, payment_withheld: true, three_cuts_clue: true}`.
- Neotera: `{world: "neotera", vox_captured: true, service_restored: true, biometric_reader: true}`.

El resultado ocurre antes de terminar los últimos diálogos, por lo que el integrador debe esperar si quiere mostrarlos antes de salir. R reinicia la escena y borra el resultado local.

## Limitaciones importantes

Son prototipos muy reducidos, no niveles completos ni aprobados: geometría, enemigos, Omi-4 y jefes son rectángulos dibujados por código, sin fuentes Pixelorama ni animaciones propias. El recorrido es plano, sin murallas escalables, plataformas, drones, torretas o puerta temporizada; la cinta desplaza al jugador. Los encuentros tienen un ciclo de ataque y apertura simplificado: Caldor no tiene animación de espada y Vox no salta ni dispara ráfagas físicas. No hay viajes, campaña, persistencia, entrega/pago real, audio ni integración del lector con el final. La mensajera aparece en diálogo, no como NPC interactivo. Se reutilizan la escena y sprites canónicos de Nico sin modificarlos. Los gráficos y la jugabilidad requieren revisión humana y producción artística.

La prueba automatizada prepara posiciones y reloj y llama directamente a acciones: verifica estados y resultados, **no** es una partida integral con teclado ni una valoración visual o del equilibrio.
