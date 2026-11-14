# Apertura de Tierra

Escena autónoma `res://scenes/apertura_tierra.tscn`: anuncio optimista, cierre de una tienda, notificación de deuda a descendientes inexistentes y firma ante el adelanto de la OGRC, según `History.md`. D o Enter avanza; no hay movimiento ni salto durante esta viñeta narrativa. La persiana desciende al avanzar el anuncio. Nico reutiliza el idle V2 aprobado.

Ejecutar desde la raíz: `godot --path animaciones --scene res://scenes/apertura_tierra.tscn`. Por defecto el último diálogo abre `res://scenes/oficina.tscn`. La propiedad exportada `destino` permite seleccionar otra escena; si no existe, se indica el error y se puede volver a intentar. No modifica el estado de campaña.

Para integrar, hacer que la opción inicial elegida cargue esta escena en lugar de Oficina; esta tarea no modifica el menú. La integración de campaña corresponde a otro trabajo.

## Arte y verificación

`art/tierra/apertura/calle_tierra.pxo` contiene tres capas editables (atmósfera, arquitectura y detalles), 320×180. Se generó arte original por código mediante `generar_calle.py`, usando únicamente la estructura del archivo Pixelorama del fondo industrial como plantilla, sin copiar sus píxeles. La paleta de metal, bronce apagado y luz turquesa busca coherencia con Ferruna sin convertir la Tierra en una mina. El PNG se reabrió y exportó desde Pixelorama 1.2.3: coincide píxel a píxel con `calle_tierra.png` y la copia `animaciones/assets/apertura_tierra/calle_tierra.png`. No modifica recursos artísticos anteriores. La persiana sigue animada en Godot y los rótulos son texto editable; no forman parte del PNG.

Godot 4.7.2, ejecución gráfica con `godot --path animaciones --script res://tests/validar_apertura_tierra.gd`: se comprueban los siete diálogos mediante D/Enter, el cierre completo de la persiana, el error por destino inexistente, una salida configurable y la transición real por defecto a Oficina. Las capturas `/tmp/opencode/apertura_inicial.png` y `/tmp/opencode/apertura_tienda_cerrada.png` se tomaron desde el viewport de Godot; se inspeccionó la segunda. El diseño sigue pendiente de aprobación visual y narrativa del propietario.
