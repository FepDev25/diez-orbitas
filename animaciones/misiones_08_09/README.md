# Misiones 8 y 9: prototipos independientes

Ejecutar desde la raíz del repositorio:

```sh
godot --path animaciones --scene res://misiones_08_09/tierra_silente.tscn
godot --path animaciones --scene res://misiones_08_09/ultima_brasa.tscn
godot --headless --path animaciones --script res://misiones_08_09/prueba.gd
```

Flechas: mover/saltar/agachar; S: correr; A: disparar; D: hablar/interactuar y avanzar; R: reiniciar. Hablar con Ada o Tera es opcional; D junto a la barrera abre el camino. Eliminar los dos enemigos; el jefe solo recibe disparos en las dos piezas doradas, durante su recuperación. Luego D junto al jefe captura y D de nuevo recupera suministros. En Última Brasa hay ráfagas periódicas. La salud se reinicia con R.

## Interfaz para integración

Instanciar cualquiera de las escenas antes de añadirla al árbol; conectar la señal `mission_completed(result: Dictionary)` antes de que el jugador complete la misión. Emite una sola vez tras captura **y** recuperación:

```
{mission: 8 o 9, complete: true, criminal_captured: true,
 supplies_restored: true, mimesis_chart: false en 8 / true en 9}
```

No cambia de escena ni accede a autoloads, campaña o guardado; el integrador decide cómo conservar el resultado y salir. R reinicia la escena completa. La señal se emite al comenzar el diálogo final, no al terminarlo; un integrador que cambie inmediatamente de escena ocultará ese diálogo y debe esperar a que `dialogo` quede vacío. No se transfiere salud ni orientación desde otras escenas.

## Alcance y limitaciones

Prototipo no aprobado, no niveles finales: Nico usa la escena y sprites existentes; todos los demás elementos visuales son formas dibujadas mediante código, editables en GDScript, sin fuentes Pixelorama. El recorrido es un solo pasillo por misión: no hay las tres zonas, plataformas de escombros, cobertura, suelo derrumbable ni drones reciclados solicitados por la biblia. Los dos enemigos son contactos estáticos que se eliminan de un disparo, no IA. El vehículo/recolector es una silueta geométrica con dos piezas vulnerables y un ataque de área temporizado, sin animación propia ni patrones espaciales elaborados. La barrera se retira mediante interacción, no se derrumba. El viento desplaza horizontalmente sin partículas. No hay viaje, cinemática, entrega visible, recompensa, comunicaciones de Ena ni retorno a la Oficina; la carta estelar es un diálogo y bandera, incidental a Krann. No hay persistencia. El arte y la jugabilidad necesitan revisión humana y producción posterior.

Prueba automatizada: instancia ambas escenas y prepara posiciones/tiempos; comprueba barrera, enemigos, blindaje, dos piezas, orden captura/suministros y señal. No es una partida completa ni validación de sensación o presentación visual.
