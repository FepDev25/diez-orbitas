# Helíade y Nocturna: prototipos autónomos

Escenas independientes dentro del proyecto existente; no están conectadas al menú, Oficina ni campaña. Se pueden ejecutar con:

```sh
godot --path animaciones --scene res://modulos_orbitas/heliade.tscn
godot --path animaciones --scene res://modulos_orbitas/nocturna.tscn
godot --headless --path animaciones --script res://modulos_orbitas/prueba.gd
```

Controles existentes de Nico: flechas para caminar/saltar/agacharse, S correr, A disparar, D interactuar/avanzar diálogo, R reinicio local. Tres puntos de salud; al perderlos se requiere R. Azul significa protección y dorado vulnerabilidad. Los guardias requieren dos impactos durante su ventana dorada.

**Helíade:** hablar con Nerea en la entrada, accionar los dos mecanismos, esquivar la lanza rítmica y derrotar el coloso disparando durante su ventana dorada. D junto a Talos para detenerlo; D en el terminal del extremo derecho para recuperar las pruebas.

**Nocturna:** hablar con Rhel, atravesar los encuentros, activar con D el foco situado antes de Véspera y disparar durante sus cinco segundos de exposición. Sus proyectiles pueden esquivarse saltando; las bandas iluminadas intermitentes disipan proyectiles. D junto a Véspera tras derrotarla y D en el extremo derecho para liberar los suministros.

## Contrato de integración

Instanciar `heliade.tscn` o `nocturna.tscn` como escena activa a 320×180, con un viewport y sin otra cámara activa. Cada módulo crea su Nico, cámara, HUD y entrada; no consume ni cambia estado de Ferruna ni navega por sí mismo. Conectar antes de jugar:

```gdscript
nivel.contract_resolved.connect(func(mundo: String, resultado: Dictionary):
    # Guardar progreso y escoger transición desde el integrador.
    pass
)
```

Se emite una sola vez por intento, tras captura **y** recuperación: `mundo` es `"heliade"` o `"nocturna"`; `resultado` contiene `{"captured": true, "evidence_recovered": true}`. En Nocturna `evidence_recovered` representa suministros liberados. No hay persistencia ni retorno automático. R restablece únicamente el módulo y permite emitir de nuevo; el integrador debe hacer idempotente su tratamiento si conserva progreso. El módulo captura teclas no gestionadas, por lo que no debe coexistir con otro controlador activo. Las dependencias compartidas de solo lectura son `scenes/nico_sala.tscn`, su script y recursos.

## Alcance y límites

Esto es un **bloqueo jugable preliminar**, no arte ni niveles finales aprobados: fondos, enemigos, civiles, coloso y Véspera son geometría editable en `nivel.gd`, no sprites ni fuentes Pixelorama. No hay viaje de sirena/SOS, plataformas elevadas, laberinto, animación original de personajes ni escenas de cobro; Talos no aparece visualmente en una plataforma separada. Las bandas de luz afectan proyectiles, no IA ni cobertura física. Guardianes estacionarios comparten lógica; el coloso tiene un solo golpe y Véspera movimiento lateral/proyectiles. No hay audio, guardado ni diálogos de la Oficina. Distancias, balance y accesibilidad necesitan revisión humana y pruebas completas con teclado. El rumor no identifica a Rusk. Resolución de Talos: fraude expuesto y captura; Véspera: captura y suministros liberados.

La prueba automatizada comprueba estados y señal con posiciones y fases preparadas: no demuestra recorridos completos, calidad visual ni sensación. El intento de revisión mediante Godot MCP no se ejecutó al agotarse el tiempo de la confirmación; está pendiente la revisión visual e inputs reales.
