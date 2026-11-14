# Mímesis — escena autónoma en desarrollo

Entrada: `godot --path animaciones --scene res://mimesis/mimesis.tscn`. La apertura directa no altera la escena principal ni el estado global; la campaña la conecta mediante el anfitrión. También se puede instanciar como `PackedScene`: supone que Nico trae el lector de Neotera y conoce las pistas anteriores; no comprueba progreso previo.

Controles: flechas izquierda/derecha, arriba salto, S correr, A disparar, D interactuar/avanzar (Enter también avanza), R reiniciar toda la escena. Salta los bloques físicos del sendero y las ruinas; derrota al mercenario y al guardián y avanza a la derecha. Tras las ruinas, activa con D los dos ecos de memoria y cruza el haz anunciado para abrir el paso al santuario. Ambos enemigos solo reciben disparos en recuperación; la línea ámbar anuncia su alcance y el área roja muestra el ataque. En el santuario la línea ámbar anuncia el alcance y la zona roja indica el ataque: esquiva y dispara durante recuperación. A media vida, esquiva el barrido, acércate y mira a Veyr; pulsa D durante la recuperación para identificarlo y termina el combate. Habla con Iril y activa el archivo con D; avanza el diálogo de regreso y confirma con D/Enter. El epílogo continúa en la Oficina.

Salida: señal `finalizado(resultado: Dictionary)` tras confirmar el regreso, con `contract_complete`, `veyr_detained`, `evidence_published` y `rusk_rescued`. El anfitrión conduce al hangar y a la Oficina, donde se muestra el epílogo. No guarda partida. R reinicia la escena.

## Arte y pruebas

`crear_arte.py` es la fuente editable y reproducible, con Pillow, de las tres ilustraciones PNG y del sprite estático original de Iril. Son imágenes planas, **no proyectos Pixelorama ni capas editables separadas**, y requieren valoración artística. Los ciclos de Iril y de la forma propia de Veyr proceden de `crear_personajes.py` (Pillow, cuatro cuadros de 32×48 a 6 FPS); no son proyectos Pixelorama ni tienen aprobación artística. Veyr alterna Rusk/Mara/Bixo/Ena hasta que el lector revela su forma. Los encuentros iniciales usan centinelas originales de `crear_centinelas.py`: cinco poses y cuatro cuadros de caminar a 48×48, con apoyo estable y estados de patrulla, aviso, ataque y recuperación. `validar_centinelas.py` comprueba atlas y anclaje; `test_centinelas.gd`, la integración. La Oficina reutiliza su fondo anterior. Las capturas preparadas de [Iril](../../docs/niveles/evidencias/mimesis/iril_santuario.png) y [Veyr](../../docs/niveles/evidencias/mimesis/veyr_revelado.png) provienen de Godot.

- `godot --headless --path animaciones --script res://mimesis/test_mimesis.gd`: comprobaciones de estados con posiciones/tiempos preparados.
- `godot --path animaciones --script res://mimesis/test_teclado.gd`: partida desde entrada al regreso mediante eventos de teclado, sin modificar posiciones ni adelantar el reloj. En entorno gráfico guarda capturas de inicio, santuario e Iril en `/tmp/opencode/`. También funciona con `--headless`, sin capturas. La prueba salta los bloques, entra en alcance de los ataques, salta y dispara durante recuperación; no sustituye una evaluación humana de equilibrio.

**Pendiente:** las composiciones y ciclos propuestos de Iril, Veyr y los centinelas son simples y carecen de aprobación del propietario. Faltan ilustraciones Pixelorama por capas y mayor variedad de animación. El alcance de disparo (48 px) es menor que la zona de ataque terrestre (54 px para enemigos y 60 px para Veyr); falta pulido de IA, variedad de plataformas y una prueba humana de sensación. El rescate de Rusk es narrado, no jugable. La campaña incluye un viaje de ida separado con interceptores y audio provisional; no hay voces ni guardado. El retorno usa la transición de hangar, sin viaje de regreso jugable. El embarque en Oficina no tiene animación propia de entrada a la nave. No se afirma campaña ni nivel final terminados.

### Auditoría de extremos de combate

`godot --headless --path animaciones --fixed-fps 60 --script res://mimesis/prueba_extremos_combate.gd` prepara posiciones y relojes para comprobar ambos lados del barrido de Veyr, salto, ventanas de disparo, alcance desde zonas seguras y dirección/recuperación del guardia. Son pruebas aisladas y no miden la sensación humana. `test_teclado.gd` comprueba el recorrido del módulo con entradas de teclado.

## Fondos V2 propuestos

`crear_fondos_v2.py` compone los PNG originales con dos capas RGBA independientes por zona (`*_detalle_v2.png` y `*_brillos_v2.png`): fragmentos reflectantes, placas de memoria y paneles de archivo. Los tres `*_v2.png` resultantes son los fondos usados por la escena. Las fuentes son el script y los PNG originales; no son proyectos Pixelorama, que no se modificaron. `validar_fondos_v2.py` verifica reproducción exacta, tamaño 320×180, transparencia de capas y suelo original intacto. No cambia colisiones, combate ni historia.

Se revisaron capturas de las tres zonas en Godot con fases preparadas y físicas pausadas; son inspecciones de composición, no combates reproducidos. Arte propuesto pendiente de valoración humana; las capas son estáticas y no constituyen parallax ni recursos `.pxo`.

## Lector durante la suplantación

Al llegar a media vida, Veyr imita a los compañeros y queda protegido hasta que Nico active el lector. Para identificarlo, Nico debe mirar hacia él, estar a menos de 70 px y pulsar D durante la recuperación (1,15–2,8 s del ciclo). El aviso del combate señala el momento; el lector no altera el patrón ni la cantidad de impactos. `prueba_lector.gd` verifica ventana, orientación, altura y alcance con posiciones preparadas; el recorrido de teclado esquiva y activa el lector sin recolocar a Nico. La ventana y la claridad necesitan valoración humana.

## Sala de reflejos

Entre ruinas y santuario, dos ecos accesibles con D muestran pistas sobre el identificador repetido y el custodio. El paso se abre al activar ambos. Un haz de suelo alterna reposo, aviso dorado y descarga roja; puede esperarse o saltarse. Al agotar salud, Nico vuelve al inicio de la sala con los ecos activados conservados. Usa el fondo de ruinas y espejos dibujados en Godot; no se produjeron nuevos `.pxo`. El registro decisivo de Iril sigue en el santuario y su publicación conserva la misma secuencia.

`prueba_reflejos.gd` prepara posiciones y reloj para comprobar el cierre, los ecos y la recuperación. `test_teclado.gd` cruza la sala desde la entrada del nivel mediante teclado, y `tests/recorrido_campana_real.gd` la incluye en la campaña sin preparar posiciones. La claridad y el ritmo de la sala requieren valoración humana.
