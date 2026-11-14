# Apertura de Tierra

Escena autónoma `res://scenes/apertura_tierra.tscn`: anuncio optimista, cierre de una tienda, notificación de deuda a descendientes inexistentes y firma ante el adelanto de la OGRC, según `History.md`. D o Enter avanza; no hay movimiento ni salto durante esta viñeta narrativa. La persiana desciende al avanzar el anuncio. Nico reutiliza el idle V2 aprobado.

Ejecutar desde la raíz: `godot --path animaciones --scene res://scenes/apertura_tierra.tscn`. Por defecto el último diálogo abre `res://scenes/oficina.tscn`. La propiedad exportada `destino` permite seleccionar otra escena; si no existe, se indica el error y se puede volver a intentar. No modifica el estado de campaña.

Para integrar, hacer que la opción inicial elegida cargue esta escena en lugar de Oficina; no se ha modificado el menú ni ninguna escena existente. El decorado es original, geométrico y editable en `_draw()` de `scripts/apertura_tierra.gd`; no es un archivo Pixelorama ni arte aprobado. Está pendiente de revisión visual y narrativa del propietario.
