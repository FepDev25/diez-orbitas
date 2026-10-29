# Ferruna — fondos por capas aprobados e integrados

**2026-10-29 · El propietario aprobó ambas variantes: A para mina y B para depósito.** Diez capas copiadas exactamente a `animaciones/assets/ferruna_fondos/` e integradas en la escena técnica existente de terreno. Fuentes `.pxo` y PNG originales intactos.

## Revisar

**[Comparativa con el terreno y los personajes](previews/comparativa.png)** — misma composición a 320×180 en ambos casos, ampliada 2× sin suavizado. No se ha cambiado ningún sprite ni el terreno 16×16 aprobado.

| Propuesta | Dirección | Muestra 3× | Desglose editable | Parallax simulado |
|---|---|---|---|---|
| **A — Caverna mineral** | Dominio de roca, bóvedas y pilares; profundidad verde petróleo, cristales naturales, industria más dispersa | [Imagen](previews/muestra_mineral_3x.png) | [Cinco capas](previews/capas_mineral.png) | [GIF](previews/parallax_mineral.gif) |
| **B — Mina industrial** | Galerías excavadas, pórticos, tuberías y tolvas; roca gris cálida, bronce apagado y lámparas de cristal | [Imagen](previews/muestra_industrial_3x.png) | [Cinco capas](previews/capas_industrial.png) | [GIF](previews/parallax_industrial.gif) |

**Decisión del propietario:** A es el fondo de la mina; B el del depósito. Se conserva esta distinción sin ampliar el recorrido, crear mapas ni cambiar narrativa. La composición técnica permite comparar ambas zonas sobre la misma geometría de terreno.

## Capas y archivos

Dos proyectos nativos **640×180, un frame, cinco capas**, `ferruna_mineral.pxo` y `ferruna_industrial.pxo`. El ancho de dos viewports permite variar el encuadre y probar repetición horizontal; **no es la longitud del nivel** ni modifica la rejilla de tiles.

Orden de abajo arriba:

1. **Atmosfera** — base opaca con bandas de color discretas; sin degradado suave ni ruido aleatorio.
2. **Caverna lejana** — techo, grandes caras de roca, agujas y siluetas que establecen profundidad. B añade arcos de galerías excavadas.
3. **Industria intermedia** — hierro y bronce menos contrastados que el terreno: pasarelas lejanas y conducciones en A; pórticos, tuberías, tolvas y puentes en B. Son decoración, no plataformas jugables.
4. **Cristales y luz** — cristales naturales anclados visualmente a la roca en A; lámparas con soportes/cables en B. Halos pixelados por bandas con alfa **20/40/70**; cristal y estructura opacos. Esta translucidez es intencional, no antialiasing accidental. No es iluminación dinámica del motor ni cambia el color del personaje/terreno.
5. **Marco opcional** — roca oscura solo arriba y muy abajo. **Toda la franja y=24…167 queda transparente**, incluidos personajes de referencia, armas, panel, pasarela, ascensor y superficie del suelo. Se exporta aparte y puede omitirse: [A sin marco](previews/sin_marco_mineral.png), [B sin marco](previews/sin_marco_industrial.png).

`exports/{mineral,industrial}_{atmosfera,caverna,industria,cristales,marco}.png`: diez capas RGBA independientes. `*_compuesto.png`: composites 640×180 exportados de Pixelorama, **no reemplazan las capas**. `fondos.json` recoge tamaños, orden y parámetros de la simulación.

`muestra_mineral.pxo`, `muestra_industrial.pxo` y `referencias_terreno.pxo` son tres **composiciones técnicas aplanadas**, de 320×180 y una capa. La edición artística del fondo se realiza en los dos proyectos de cinco capas, no sobre los personajes de las muestras.

Nico, guardia, autómata y panel se toman de sus PNG canónicos sin reescalar ni recolorear. El autómata conserva su fila transparente inferior; sus orugas quedan apoyadas en y144. El suelo, pasarela, pared, vigas y piezas de ascensor proceden exactamente del atlas 16×16 aprobado. Ningún recurso previo fue sobrescrito.

## Qué se probó

- Conectividad real con Pixelorama, dibujo nativo mediante MCP y exportación de fuentes y PNG.
- Inspección visual de ambas direcciones, primero solas y luego con terreno/personajes a 320×180. Se corrigieron halos opacos que borraban estructuras y luces detrás de la franja de cabezas/armas de esta composición. No se da por validado el contraste de todas las poses ni el salto en movimiento.
- Reapertura de **los cinco `.pxo`**: dos con cinco capas, tres con una. Reexportados **15 PNG** (10 capas, dos composites y tres muestras/referencias): igualdad exacta píxel a píxel con los archivos conservados.
- Verificación de dimensiones, capas no vacías, alfa esperado, fondo opaco, continuidad horizontal de bordes, franja transparente del marco y conservación exacta de referencias opacas.
- Muestras que atraviesan la unión horizontal: [A](previews/empalme_mineral_3x.png), [B](previews/empalme_industrial_3x.png). Sin rejilla que oculte juntas.

```bash
python art/ferruna/fondos/verificar_fondos.py
# Tras reabrir y reexportar los cinco PXO en una carpeta temporal:
python art/ferruna/fondos/verificar_fondos.py --roundtrip /tmp/opencode/ferruna-fondos-roundtrip
```

`generar_fondos.gd` es la receta ejecutada **dentro de Pixelorama**; produce los píxeles originales, las capas y las muestras. `verificar_fondos.py` usa Pillow para verificar exports y montar únicamente diagramas, comparativas y GIF derivados. Todo el arte es original del proyecto; sin assets de terceros.

### Reproducción del dibujo

Crear un lienzo transparente 640×180 con los cinco nombres de capa anteriores. Ejecutar `eval_gdscript` sobre cada capa con `mode="layer"`, `variant="mineral"/"industrial"` y `part=0…4`, usando este adaptador:

```gdscript
func run(api, image: Image, project, params: Dictionary):
	var script = GDScript.new()
	script.source_code = FileAccess.get_file_as_string("/ruta/al/repositorio/art/ferruna/fondos/generar_fondos.gd")
	if script.reload() != OK: return {"error": "compile"}
	return script.new().run(api, image, project, params)
```

Guardar `.pxo` y exportar composite con MCP. `mode="export_layers"` y `path="/carpeta/existente/"` exporta las imágenes reales de las capas por nombre, desde Pixelorama. La constante `ROOT` se ajusta al checkout local; las muestras admiten `root` alternativo. Para una muestra, crear lienzo 320×180 y ejecutar `mode="preview"`; `background=false, foreground=false` genera solo las referencias con terreno. Confirmar índices con `list_canvases`: guardar cambia el nombre de pestaña al nombre del archivo.

## Parallax: propuesta opcional, no implementación

Los GIF derivados tienen **24 frames a 10 FPS**, ida/vuelta de un encuadre de prueba, desplazamientos de píxel entero, nearest y paleta común para evitar parpadeo de cuantización. Las referencias permanecen quietas para apreciar separación de planos; no representan caminar, cámara funcional ni un nivel desplazándose.

Factores explorados: atmósfera 0, caverna 0,125, industria 0,25, marco 0,5. Cristales de A usan 0,125 para acompañar a la roca; lámparas de B usan 0,25 para acompañar a su estructura. No se debe separar una luz de su soporte con velocidades distintas. Los GIF son vistas de revisión con paleta indexada; los assets de producción siguen siendo PNG RGBA sin esa cuantización.

No hay obligación de incluir parallax ni marco en gameplay: la composición estática funciona sin ellos. Repetición y movimiento de fondo ya están comprobados en el visor Godot; la cámara y lectura durante una partida real se validarán con la primera sala.

## Integración en Godot y próximo paso

**T desde la galería** abre `animaciones/scenes/terreno_ferruna.tscn`. **D** alterna mina A / depósito B con raíles. **P** activa/pausa movimiento de prueba (apagado por defecto); **F** alterna el marco y **B** fondo aprobado/neutro. **N** recorre siete grupos de poses de Nico/guardia/autómata; las acciones no se convierten en ciclos de gameplay. Tab, C y G mantienen catálogo, colisiones y regreso. Se conservan las 32 páginas del banco, el atlas de terreno y sus polígonos.

`fondo_ferruna.gd` crea cinco planos **Parallax2D** con repetición horizontal 640px y sprites a 1×. Atmósfera/caverna/industria/cristales quedan detrás del terreno; marco encima de actores y debajo del HUD. Factores iguales a la simulación, redondeados antes de asignar `scroll_offset`; luz y soporte se desplazan juntos. El visor **no tiene Camera2D ni recorrido jugable**: el movimiento es un encuadre técnico de ida/vuelta, no valida aún seguimiento de cámara durante saltos reales. No se impone parallax a la entrega jugable.

Pruebas: **2.185 comprobaciones de fondos**, **397 de terreno** y regresión del banco (43 animaciones/188 frames/16 objetos/32 páginas), sin fallos. Se revisaron **14 capturas nativas**, siete poses representativas por zona a resolución interna 320×180; no se confunden esas poses ancladas con saltos o desplazamientos funcionales. Repetición GPU comprobada: el viewport completo es idéntico a offsets 0 y 5120 con las referencias congeladas; también se inspeccionó el cruce de unión. Entradas reales simuladas de D/P/F/B/N y controles heredados verificadas. Una consulta auxiliar MCP con lambda no compiló; se reemplazó por un bucle explícito, sin cambiar código del proyecto.

[Capturas y hoja de contraste](../../../docs/niveles/evidencias/fondos-ferruna/). Comandos:

```bash
python animaciones/tools/sync_fondos_ferruna.py --check
godot --headless --path animaciones --script res://tests/validar_fondos_ferruna.gd
godot --headless --path animaciones --script res://tests/validar_terreno_ferruna.gd
```

**Actualización de recorrido:** ya existe `animaciones/scenes/ferruna_sala_01.tscn`, con Nico controlable, panel/compuerta y Camera2D real. Reutiliza el fondo A en CanvasLayer, conducido por el desplazamiento de cámara; la escena técnica T conserva su demo independiente. Ver [`ferruna-recorrido.md`](../../../docs/niveles/ferruna-recorrido.md). Siguiente incremento: revisión humana del control y primer guardia/combate antes de extender zonas. Los GIF de `previews/` siguen siendo simulaciones de revisión, no capturas del runtime; las evidencias de Godot están en `docs/`.
