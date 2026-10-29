# Ferruna — terreno 16×16 aprobado e integrado

**2026-10-29 · Rejilla 16×16 elegida y conjunto A autorizado para integración por el propietario.** La propuesta B de 32×32 se conserva como histórico no elegido.

Dos atlas completos producidos mediante **Pixelorama-MCP**, no imágenes externas ni un mapa jugable. El de 16×16 está copiado exactamente en `animaciones/assets/ferruna_terreno/`, con `TileSet` de 64 celdas y escena técnica `animaciones/scenes/terreno_ferruna.tscn`. Revisión visual a 320×180, pruebas físicas y entradas reales simuladas completadas en Godot 4.7.2. **No hay todavía una sala jugable de Nico ni fondo artístico de mina.** Fuentes `.pxo` y PNG originales intactos.

## Revisar primero

- **[Comparativa A/B con personajes a igual escala](previews/comparativa_rejillas.png)**: mina y depósito, ambas a resolución interna de 320×180 ampliada 2×.
- **[Catálogo A — 16×16](previews/catalogo_16.png)** · **[Catálogo B — 32×32](previews/catalogo_32.png)**: todas las celdas numeradas, transparencia visible. Ambos catálogos amplían los píxeles 2×; B ocupa el doble porque sus piezas son mayores, no porque se haya ampliado el arte de A.
- **[Empalmes A](previews/empalmes_16_2x.png)** · **[Empalmes B](previews/empalmes_32_2x.png)**: bloques cerrados, concavidades, pared, pasarela, raíles y elevador, sin rejilla superpuesta que oculte juntas.

| | A — módulo 16×16 | B — módulo 32×32 |
|---|---|---|
| Atlas | 128×128, 8×8 celdas | 256×256, 8×8 celdas |
| Nico 32×48 | 2 módulos de ancho, 3 de alto | 1 módulo de ancho, 1,5 de alto |
| Viewport 320×180 | 20×11,25 módulos | 10×5,625 módulos |
| Ventaja | Ajustes de bordes, alturas y encuentros más finos | Estructuras grandes con menos piezas |
| Compromiso | Repetición más visible; combinar variantes y motivos grandes | Alturas y estructuras básicas ocupan más pantalla |

**Recomendación: A, rejilla de 16×16**, con estructuras grandes compuestas de varios tiles. Así no se confunde el tamaño de un módulo con el de una máquina o un personaje. B está dibujada de forma nativa, con contornos, brillos y detalles de 1 píxel; **no** es A ampliada 2×. La resolución de 320×180 tampoco queda fijada por estas muestras.

## Contenido completo

Cada atlas contiene **64 celdas modulares**, incluidas algunas reutilizaciones deliberadas de apoyos para mantener juntas las familias. `catalogo.json` da nombre, ID y coordenadas de cada celda; los IDs son iguales en A y B.

| IDs | Familia | Contenido |
|---|---|---|
| 00–15 | Suelo rocoso | Superficie, rellenos, veta apagada, laterales, base, bloque aislado, cuatro esquinas exteriores y cuatro concavidades |
| 16–23 | Plataformas | Pasarela izquierda/centro/derecha, corta, tres apoyos y rejilla colgante |
| 24–32 | Paredes | Nueve piezas para construir un cerramiento industrial de tamaño variable |
| 33–39 | Vigas | Vertical, horizontal, cruce, pie, dos diagonales y escuadra |
| 40–47 | Depósito ferroviario | Raíl lateral, terminaciones, topes, traviesas y dos posiciones de palanca visual |
| 48–55 | Ascensor | Cubierta modular, dos guías, dos carros de unión y cable |
| 56–63 | Mecanismo y límites | Base/foso modular, motor, polea, contrapeso, banda de advertencia y placa de unión |

Hierro gris, roca parda y refuerzos de bronce; sombras inferiores/derechas, luz superior izquierda, alfa binario y sin antialiasing. Los raíles son **de perfil lateral**, coherentes con el juego, no una vía vista desde arriba. No se añadieron recursos de terceros.

Las piezas del ascensor son una **alternativa modular de terreno**, no un reemplazo aprobado del diseño `art/ferruna/objetos/ferruna_ascensor.pxo` de 64×20. No hay motor, cable ni palanca funcionales. Las paredes y vigas son propuestas visuales: no se deduce de ellas qué objetos bloquean al jugador.

## Fuentes editables y muestras

- `ferruna_16.pxo` / `ferruna_32.pxo`: **tres capas**: `Masa y silueta`, `Bordes y material`, `Remaches y detalles`.
- `exports/ferruna_16.png` / `exports/ferruna_32.png`: atlas RGBA sin márgenes ni separación, celda nativa según el nombre.
- `muestra_mina_16.pxo`, `muestra_deposito_16.pxo`, `muestra_mina_32.pxo`, `muestra_deposito_32.pxo`: **composiciones técnicas aplanadas de una capa**, guardadas también en Pixelorama. El arte modular editable está en los dos atlas de tres capas.
- `previews/muestra_*.png`: muestras originales 320×180 y versiones 3× nearest.
- `generar_terreno.gd`: receta de dibujo y composición ejecutada dentro de Pixelorama. No es lógica del juego.
- `verificar_terreno.py`: comprobaciones, catálogos, montaje de empalmes y comparativa; no dibuja los atlas originales.

Nico, guardia, autómata y panel se toman de los PNG canónicos, **sin cambiar tamaño ni paleta**. Su colocación sirve como regla de escala; no implica que una pasarela sea saltable, un ascensor accesible o el panel interactuable. El fondo gris de las muestras es **neutro de prueba**, no el fondo artístico por capas de la mina, que pertenece al bloque siguiente.

## Verificación realizada

1. Conexión real con Pixelorama comprobada; dibujo y exportación con MCP.
2. Inspección visual de atlas y composiciones; corregidas la unión entre vigas/pasarela y la silueta de la polea.
3. Reabiertos **los seis `.pxo`** y reexportados sus PNG: igualdad exacta píxel a píxel con los exports conservados. Confirmadas tres capas por atlas y tamaños de los seis documentos.
4. Verificación automatizada: dimensiones, 128 celdas no vacías, alfa 0/255, roca sin huecos, continuidad de líneas de cubierta/rodadura, cuatro muestras 320×180 y diferencia entre B y un reescalado de A.
5. Empalmes montados para revisión visual. Esto **no** verifica un autotiling universal ni sustituye las futuras pruebas de colisiones o jugabilidad.

```bash
python art/ferruna/terreno/verificar_terreno.py
# Tras reabrir y exportar los seis proyectos a una carpeta temporal:
python art/ferruna/terreno/verificar_terreno.py --roundtrip /tmp/opencode/ferruna-terreno-roundtrip
```

Para reproducir el dibujo: crear un lienzo transparente de `size*8` por `size*8` con las tres capas indicadas; ejecutar la receta con `eval_gdscript` para `part=0/1/2` sobre la capa correspondiente y `size=16/32`; guardar y exportar. Para muestras, crear un lienzo 320×180 y usar `mode="sample"`, `size` y `depot=true/false`, una vez exportado el atlas. El adaptador es:

```gdscript
func run(api, image: Image, project, params: Dictionary):
	var script = GDScript.new()
	script.source_code = FileAccess.get_file_as_string("/ruta/al/repositorio/art/ferruna/terreno/generar_terreno.gd")
	if script.reload() != OK: return "ERROR receta"
	return script.new().run(api, image, project, params)
```

La constante `ROOT` de la receta apunta a este checkout; ajustarla si cambia la ubicación. **Guardar un proyecto cambia el nombre de su pestaña al nombre del archivo**: usar índices confirmados con `list_canvases`, comprobar errores tras cada llamada y no continuar si falla `switch_canvas`.

## Integración y comprobaciones en Godot

Desde la galería, **T** abre la prueba; **G** regresa. **Tab** alterna el catálogo de 64 tiles, **C** muestra los polígonos reales, **D** alterna mina/raíles; flechas, Espacio y R mueven, hacen saltar y reinician una **sonda rectangular de 8×12**, no a Nico. Referencias animadas canónicas a 1× con sus anclajes correctos. La galería conserva sus 32 páginas.

Colisiones técnicas explícitas: roca y base/foso sólidos de 16×16; pasarelas de 16×8; cubierta de elevador de 16×10. Paredes, vigas, raíles, guías, cable y mecanismos son decoración sin colisión. Las cubiertas son sólidas por ambos lados en esta prueba; esto **no decide** plataformas atravesables, colisiones móviles, cuerpo de Nico ni reglas del nivel. El ascensor no se mueve.

`godot --headless --path animaciones --script res://tests/validar_terreno_ferruna.gd` pasa **397 comprobaciones**: atlas, clasificación y polígonos de todas las celdas, raycasts físicos, continuidad de pasarelas píxel a píxel, alfa inferior sin colisión, caída/recorrido/choque inferior de un cuerpo, escala/anclajes y controles. La regresión de 43 animaciones/188 frames/16 objetos/32 páginas también pasa. Logs del runtime MCP sin errores. Un lote largo de inputs en modo oculto agotó el timeout; se comprobó el estado y se completaron las entradas en lotes cortos, sin reenviar acciones a ciegas.

Capturas reales: [composición](../../../docs/niveles/evidencias/terreno-ferruna/muestra_3x.png), [colisiones](../../../docs/niveles/evidencias/terreno-ferruna/colisiones_3x.png), [catálogo](../../../docs/niveles/evidencias/terreno-ferruna/catalogo_3x.png). Detalle de reproducción en `animaciones/README.md`.

**Siguiente bloque:** fondo de mina por capas y contraste con este terreno. La validación de salto/alcances de Nico, límites reales del nivel y plataformas móviles sigue pendiente de la primera sala jugable.
