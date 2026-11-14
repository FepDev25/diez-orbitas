# Misiones 8 y 9 — prototipos ampliados independientes

```sh
godot --path animaciones --scene res://misiones_08_09/tierra_silente.tscn
godot --path animaciones --scene res://misiones_08_09/ultima_brasa.tscn
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/prueba.gd
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/mecanicas.gd
godot --headless --fixed-fps 60 --path animaciones --script res://misiones_08_09/teclado.gd
```

Flechas: mover/saltar/agachar; S: correr; A: disparar; D: hablar/interactuar y avanzar; R: reiniciar. Ada/Tera dan contexto y una pista. Las coberturas bloquean movimiento y disparos; se pueden saltar. Hay dos adversarios que persiguen, anuncian y atacan, con dos impactos cada uno. El jefe alterna dos sectores de ataque señalados en amarillo y rojo; al quedar doradas sus dos piezas, dispararles. Luego D cerca para capturar y otra vez para recuperar suministros. En Tierra, la pasarela marcada cae tras pisarla y la caída resta salud y restaura el apoyo; en Brasa hay ráfagas periódicas.

## Interfaz para integración

Instanciar cualquiera de las escenas antes de añadirla al árbol; conectar `mission_completed(result: Dictionary)`. Emite **una sola vez**, al recuperar suministros después de capturar:

```
{mission: 8 o 9, complete: true, criminal_captured: true,
 supplies_restored: true, mimesis_chart: false en 8 / true en 9}
```

No cambia de escena ni accede a campaña o guardado; el integrador decide cómo conservar el resultado y salir. La señal se emite al comenzar el diálogo final, no al terminarlo; para no ocultarlo esperar a que `dialogo` quede vacío. R reinicia la escena completa; no se transfiere salud ni orientación. No se ha conectado ni modificado ninguna escena compartida.

## Arte y revisión

`atlas.pxo` y `fondos.pxo` son fuentes originales editables de **una capa**, importadas en Pixelorama desde los PNG generados por `dibujar_atlas.py` y `dibujar_fondos.py`. Esos scripts reproducen los exports; reexportaciones en Pixelorama comparadas píxel a píxel. Nico reutiliza la escena y el arte aprobados. Los seis fondos están a resolución nativa; los sprites, vehículos y objetos son originales, estáticos y esquemáticos. Las barras, marcadores de peligro y partículas de viento se dibujan en Godot. Se inspeccionaron seis capturas renderizadas en Godot (tres zonas por mundo), con posiciones preparadas; el atlas y las escenas no han sido aprobados por el propietario.

## Pruebas y límites

Godot 4.7.2: `prueba.gd` comprueba testigos, encuentros, blindaje, piezas y orden captura/recogida/señal con posiciones y fases preparadas. `mecanicas.gd` comprueba caída/restitución del puente, empuje del viento y persecución, con posiciones preparadas. `teclado.gd` envía eventos reales de teclado desde el inicio hasta la resolución en ambos mundos, sin recolocaciones ni alterar salud o tiempos; usa `--fixed-fps` y una ruta automatizada. La ruta no visita los diálogos opcionales y puede atacar al jefe desde fuera de sus sectores de daño. No demuestra sensación, balance ni que se hayan esquivado sus patrones. Las capturas usan `captura.gd`, que sí prepara posiciones. La ejecución MCP solicitó confirmación que no fue respondida; las pruebas y capturas anteriores se ejecutaron directamente con Godot.

**Pendientes:** las zonas son contiguas en un único mapa corto, no escenas separadas ni niveles terminados. Las plataformas/coberturas son simples; el puente frágil es un único tramo. Hay un único arquetipo de IA por mundo, sin navegación de plataformas; el dron comparte ataque corto con el saqueador. Los jefes son vehículos estáticos con dos sectores temporizados y dos piezas, no embestida física ni brazo animado; existe una posición segura desde la que se pueden destruir sin esquivarlos. No hay animaciones originales de civiles, enemigos o jefes, y los fondos aún son esquemáticos; la captura y restitución son texto, no personajes/objetos animados. Los diálogos finales mencionan cobro y comunicaciones vigiladas, pero no existen viaje propio, regreso, pago real ni persistencia. La carta es una bandera incidental, no un objeto físico. Las escenas y diálogos necesitan revisión humana y más producción antes de considerarlos completos.
