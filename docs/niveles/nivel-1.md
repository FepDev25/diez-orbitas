# Nivel 1 — Ferruna: La mina que se tragó el sol

Checklist de preparación, arte e implementación del primer nivel y del vertical al que pertenece.

**Estado vigente:** el propietario completó y validó el primer vertical de Ferruna como versión inicial, y valoró positivamente los últimos cambios de hangar, orientación y escala del autómata. Están conectados la Oficina, los viajes, las cuatro salas, la captura de Brakk, la recuperación de núcleos y el regreso con pago. La perforadora **sí tiene chasis sólido** y Dorna y los diálogos están implementados. Esto no declara terminado el juego ni su pulido final.

**Fuentes:** [History.md](../../History.md), especialmente el contrato 1; [AGENTS.md](../../AGENTS.md); [roadmap de personajes](../../roadmap-personajes.md).

**Objetivo del contrato:** recuperar los núcleos energéticos robados y capturar a Brakk Barrena. Recorrido previsto: mina → ascensor/plataformas → depósito ferroviario → enfrentamiento con la perforadora.

## Resumen vigente y pendientes

- [x] Menú, Oficina explorable, aceptación de contrato, despegue del hangar y viaje de ida con aterrizaje en Ferruna.
- [x] Mina S1, ascensor S2, depósito S3 y arena S4 conectados; guardia, autómata y perforadora funcionales. Dorna, captura no letal de Brakk y recuperación del cargamento implementadas.
- [x] Viaje de regreso invertido, aterrizaje en hangar, cobro y referencia a la deuda en la Oficina; estado temporal durante la sesión.
- [x] Nico conserva su orientación al cambiar entre S1–S4. El autómata se muestra a 1,25× solo en gameplay; la nave a 3× en el hangar y 1× en vuelo.
- [x] Última tanda registrada: pruebas de hangar, orientación, salas, combates, viajes y transiciones sin fallos; el propietario revisó y valoró positivamente esta versión. Algunas pruebas preparan posiciones o transiciones: no se presenta como partida automatizada completa sin preparación. [Detalle y alcance](ferruna-recorrido.md#18-maniobras-del-hangar-orientación-y-autómata).
- [ ] Pulido adicional de combate, animación, ritmo, UI y arte según futuras revisiones; el tamaño fraccionario del autómata puede producir píxeles desiguales.
- [ ] Valorar y pulir el audio provisional, añadir guardado de campaña y cerrar resolución interna y exportación/demo Linux; comprobar Windows al preparar la demo. El cuerpo físico aún no se reduce al agacharse.

**Controles actuales:** flechas para moverse, arriba salta y abajo agacha; A dispara, S mantenida corre, D interactúa/avanza diálogos y R reinicia la sala. Flechas para la nave. Enter también avanza diálogos. El progreso no sobrevive al cierre; R en S4 reinicia jefe, captura y cargamento.

Para jugar: `godot --path animaciones` → **Comenzar**. Las animaciones de hangar y aterrizaje son automáticas; el banco artístico sigue accesible desde el menú.

## Registro histórico: checklist y cierres anteriores

> **Importante:** desde aquí hasta el final se conserva el checklist de producción y los cierres tal como se registraron en su momento. Las casillas, comandos, controles, pendientes y «próxima sesión» pueden estar superados y **no representan el estado vigente**. Usar el resumen anterior y [`ferruna-recorrido.md`](ferruna-recorrido.md) para continuar.

## Cómo se usó esta lista

- `[x]` significa realizado y verificado, no solo diseñado o planeado.
- Para arte nuevo: producir en Pixelorama, revisar, obtener aprobación del propietario, guardar `.pxo` + PNG y probar en Godot cuando corresponda. Las pruebas visuales de animación se añaden al proyecto único `animaciones/`.
- Mantener este documento y el roadmap de personajes coherentes al cerrar tareas.
- Los elementos **opcionales o condicionales** no bloquean el inicio de Ferruna. Decidir si se incluyen antes de producirlos.
- **No es necesario completar toda esta lista antes de empezar una sala de prueba.** Los sistemas jugables y la construcción del recorrido forman parte del trabajo del nivel, no de un proyecto previo de sistemas vacíos.
- El hub y el viaje se necesitan para completar el vertical, pero pueden trabajarse después de probar Ferruna.

## 1. Base ya disponible

### Pipeline y protagonista

- [x] Pipeline Pixelorama-MCP aprobado, con fuentes editables y exports reproducibles.
- [x] Nico V2 estático aprobado, 32×48, con ambos zapatos orientados a la derecha.
- [x] Idle de Nico: 4 frames a 6 FPS, aprobado e integrado en Godot.
- [x] Caminar: 8 frames a 10 FPS, aprobado e integrado.
- [x] Correr: 8 frames a 14 FPS, aprobado e integrado.
- [x] Salto: 4 poses a 8 FPS, aprobado e integrado.
- [x] Disparo: 5 frames a 12 FPS, incluido destello editable, aprobado e integrado.
- [x] Esquiva baja: 6 frames a 12 FPS, con rodillas corregidas y pies fijos, aprobada e integrada.
- [x] Recibir daño: 2 frames a 10 FPS, aprobado e integrado.
- [x] Banco `animaciones/` con **43 animaciones**, 43 escenas individuales y cinco escenas estáticas de objetos, galería de 32 páginas y pruebas de reproducción y controles.

Fuentes de Nico en [`art/nico/v2/`](../../art/nico/v2/README.md); banco de revisión en [`animaciones/`](../../animaciones/README.md). **El visor no implementa movimiento, combate ni física de juego.**

### Diseños estáticos aprobados

- [x] Guardia contratado de Ferruna, 32×40.
- [x] Autómata de carga modificado, 24×32.
- [x] Brakk Barrena a pie, 28×32.
- [x] Perforadora blindada de Brakk, 96×64.
- [x] Dorna, 28×32.
- [x] Cristal luminoso de Ferruna, 16×16, validado en Fase 0.
- [x] La Cuota 37, representación arcade de 48×32.
- [x] Mara Quill, 32×48.
- [x] Bixo, 32×40.
- [x] Ena Sol, 32×48.
- [x] Rusk auténtico y Veyr bajo su apariencia, 32×48, con diferencia sutil de expresión.

Estos diseños no equivalen a personajes funcionales dentro del nivel. Nico, el guardia, el autómata, Brakk, la perforadora, Dorna, los NPC del hub y la nave tienen sus paquetes de animación aprobados e integrados en el banco visual. El visor todavía no implementa controles de personaje, diálogos, IA ni navegación de nave.

### Paquetes de animación por personaje

| Personaje | Estado | Detalle |
|---|---|---|
| Nico V2 | ✅ Aprobado e integrado | 7 animaciones, 37 frames, celda 32×48, anclaje `(-16,-48)` |
| Guardia de Ferruna | ✅ Aprobado e integrado | 7 animaciones, 32 frames, celda 80×48, anclaje `(-40,-48)` |
| Autómata de carga | ✅ Aprobado e integrado | 7 animaciones, 26 frames, celda 48×40, anclaje `(-24,-39)` |
| Brakk | ✅ Aprobado e integrado | 3 animaciones, 12 frames, celda 28×32, anclaje `(-14,-32)` |
| Perforadora | ✅ Aprobado e integrado | 7 animaciones, 29 frames, celda 96×64, anclaje `(-48,-63)` |
| Dorna | ✅ Aprobado e integrado | 2 animaciones, 9 frames, celda 28×32, anclaje `(-14,-32)` |
| Mara | ✅ Aprobado e integrado | 2 animaciones, 9 frames, celda 32×48, anclaje `(-16,-48)` |
| Bixo | ✅ Aprobado e integrado | 2 animaciones, 9 frames, celda 32×40, anclaje `(-16,-40)` |
| Ena | ✅ Aprobado e integrado | 2 animaciones, 9 frames, celda 32×48, anclaje `(-16,-48)` |
| Veyr como Rusk | ✅ Aprobado e integrado | 2 animaciones, 9 frames, celda 32×48, anclaje `(-16,-48)` |
| La Cuota 37 | ✅ Aprobado e integrado | 2 animaciones, 10 frames, celda 64×32, anclaje `(-40,-16)` |

Comparten `animaciones/`, con páginas 1–4 para Nico, 5–8 para el guardia, 9–12 para el autómata, 13–14 para Brakk, 15–21 para la perforadora, 22–26 para Dorna y el elenco del hub y 27 para La Cuota 37.

## 2. Paquete mínimo para empezar una sala corta

Esta es la preparación prioritaria; no exige terminar de antemano el jefe, todo el hub ni todos los paisajes.

- [x] Completar el paquete inicial de animaciones del guardia de la sección 3, con aprobación e integración en el banco Godot.
- [x] Crear un pequeño conjunto de suelo, bordes y plataformas de Ferruna: atlas 16×16 aprobado e integrado, ver sección 4.
- [x] Crear un fondo de mina sencillo que permita evaluar contraste y profundidad: A para mina y B para depósito, aprobados e integrados por capas en Godot.
- [x] Crear un objeto de interacción básico: panel y compuerta conectados y probados en la primera sala.
- [x] Componer una muestra con Nico, guardia, suelo, fondo y panel visual de interacción a escala de juego; panel todavía sin funcionalidad.
- [x] Validar esa composición técnica a 320×180: legibilidad, tamaño de enemigos, plataformas y espacio visible. La sensación de control y cámara durante juego real sigue pendiente de la primera sala.

Con este paquete puede empezar la implementación de movimiento y combate en una sala. Si se usan temporales aprobados como tales, dejar identificado qué recurso los sustituirá.

## 3. Animaciones pendientes

### Nico

- [ ] Resolver la derrota con una pose o animación sencilla y una transición de reintento.
- [ ] Resolver visualmente la recuperación/reaparición, sin exigir un ciclo extenso si una transición basta.

No hace falta rehacer salto o aterrizaje: sus poses ya existen. Tampoco producir automáticamente copias hacia la izquierda; comprobar primero el reflejo del sprite.

### Guardia contratado — primer enemigo

**Paquete V1 aprobado e integrado en Godot:** [fuentes y previews](../../art/ferruna/guardia/README.md). Siete animaciones, 29 frames, cuerpo y lanza en capas separadas en Pixelorama. Celda 80×48 con anclaje `(40,48)`; el personaje conserva el tamaño del estático 32×40. Fuentes artísticas intactas, siete escenas individuales y páginas 5–8 de `animaciones/`, verificadas con pruebas automatizadas, capturas y controles reales simulados. Esto no implementa todavía la IA ni los ataques funcionales de la sección 8.

- [x] Guardar y verificar técnicamente las siete fuentes `.pxo`, PNG y spritesheets, con paleta, anclaje y transiciones consistentes.
- [x] Idle — 4 frames a 6 FPS, aprobado e integrado.
- [x] Caminar/patrullar — 8 frames a 8 FPS, aprobado e integrado.
- [x] Preparación legible del ataque con lanza — 3 frames a 8 FPS, aprobada e integrada.
- [x] Ataque — estocada de 4 frames a 12 FPS, aprobada e integrada.
- [x] Recuperación del ataque — 3 frames a 10 FPS, aprobada e integrada.
- [x] Reacción al daño — 2 frames a 10 FPS, aprobada e integrada.
- [x] Derrota o desarme — desarme no letal de 5 frames a 8 FPS, aprobado e integrado como animación.
- [x] Revisar y aprobar el conjunto en Pixelorama e incorporarlo al banco Godot.

### Autómata de carga — segundo enemigo

**Paquete V1 aprobado e integrado:** [fuentes y previews](../../art/ferruna/automata/README.md). Siete proyectos, 26 frames y tres capas editables: orugas, chasis y pinza. Celda 48×40 con el sprite original de 24×32 sin ampliar; anclaje `(24,39)` por la fila transparente inferior. Aprobado explícitamente por el propietario el 2026-10-20; siete escenas y páginas 9–12 verificadas en Godot 4.7.2, con pruebas headless, capturas e inputs simulados. Fuentes artísticas intactas; IA y combate pendientes.

- [x] Guardar y verificar técnicamente las siete fuentes `.pxo`, PNG y spritesheets, con paleta original, apoyo estable y transiciones consistentes.
- [x] Reposo/funcionamiento — 4 frames a 6 FPS, aprobado e integrado.
- [x] Desplazamiento — 4 frames a 10 FPS, aprobado e integrado.
- [x] Preparación del ataque de pinza — 3 frames a 8 FPS, aprobada e integrada.
- [x] Ataque — extensión y cierre de pinza, 5 frames a 12 FPS, aprobado e integrado.
- [x] Recuperación — 3 frames a 10 FPS, aprobada e integrada.
- [x] Reacción al daño — 2 frames a 10 FPS, aprobada e integrada.
- [x] Desactivación — pérdida de energía y brazo caído, 5 frames a 8 FPS, aprobada e integrada.
- [x] Revisar y aprobar el conjunto en Pixelorama e incorporarlo al banco Godot.

### Brakk y perforadora

**Paquete V1 aprobado e integrado:** [`art/brakk/animaciones/`](../../art/brakk/animaciones/README.md) contiene diez proyectos `.pxo` y sus PNG/GIF. El propietario aprobó expresamente las versiones corregidas de rendición y orugas. Integrados en Godot 4.7.2 con diez escenas individuales y páginas 13–21; verificados atlas, anclajes, reproducción y controles. No hay gameplay ni jefe funcional.

- [x] Idle de Brakk a pie.
- [x] Gesto de conversación de Brakk.
- [x] Pose de captura o rendición para cerrar el contrato.
- [x] Funcionamiento visual de orugas y taladro de la perforadora.
- [x] Anticipación visual de la embestida.
- [x] Embestida visual; desplazamiento físico pendiente de gameplay.
- [x] Recuperación tras la embestida.
- [x] Estado visual del núcleo/componente expuesto.
- [x] Desactivación visual de la máquina; captura funcional pendiente.
- [x] Revisar y aprobar el conjunto en Pixelorama e incorporarlo al banco Godot.

### Dorna y elenco del hub

**Paquete V1 aprobado e integrado:** [fuentes y previews](../../art/npc_ferruna_hub/README.md). Diez `.pxo` con tres capas y 45 frames: reposo 4f/6 FPS y gesto 5f/8 FPS por personaje. Aprobados por el propietario y probados en Godot 4.7.2: páginas 22–26 y diez escenas individuales. La versión del director es Veyr con apariencia de Rusk.

- [x] Dorna: idle y gesto de conversación/interacción.
- [x] Mara: idle y gesto breve de revisar formularios.
- [x] Bixo: idle y gesto breve con su herramienta.
- [x] Ena: idle y gesto breve con el receptor.
- [x] Veyr como Rusk: idle y gesto de ofrecimiento.
- [x] Revisar, aprobar y probar estas animaciones en Godot.

No son necesarios ciclos de caminar para NPC que permanezcan en sus puestos. El Rusk auténtico y la forma verdadera de Veyr no requieren contenido jugable para este primer contrato.

### La Cuota 37 — para la fase de viaje

**Paquete V1 aprobado e integrado:** [fuentes y previews](../../art/cuota37/animaciones/README.md). Vuelo con motores encendidos (4f/8 FPS) e impulso (6f/10 FPS), en celdas 64×32 con la nave 48×32 intacta y capas de estela separadas. Aprobadas por el propietario y verificadas en Godot 4.7.2: página 27 y dos escenas individuales.

- [x] Motores encendidos.
- [x] Variación de propulsión — impulso visual.
- [ ] Condicional: impacto, si se decide que puede recibir daño durante el viaje. **El propietario indicó no hacerlo por ahora.**
- [x] Revisar, aprobar y probar la nave animada en Godot.

## 4. Escenario y paisajes de Ferruna

### Escala y terreno construible

**Conjunto A 16×16 elegido y autorizado para integración (2026-10-29):** [`art/ferruna/terreno/`](../../art/ferruna/terreno/README.md). Atlas de 64 celdas con fuentes `.pxo` de tres capas y PNG intactos, copiado exactamente a `animaciones/` e importado como `TileSet`. Escena técnica `scenes/terreno_ferruna.tscn`, accesible con T desde la galería: composición a 320×180, catálogo y sonda física. **397 comprobaciones, capturas e inputs reales simulados en Godot 4.7.2.** La alternativa de 32×32 queda histórica. Esto cierra el paquete inicial de terreno, no el fondo de mina ni el diseño de todo el recorrido.

- [x] Elegir y probar la rejilla de tiles: **16×16** por decisión del propietario.
- [x] Suelo rocoso: superficie y relleno; conjunto inicial aprobado e integrado.
- [x] Bordes, esquinas y terminaciones del terreno; piezas iniciales y montajes de empalme.
- [x] Plataformas industriales.
- [x] Paredes y límites visuales de la mina; piezas modulares, no límites del recorrido definitivo.
- [x] Vigas, soportes y pasarelas.
- [x] Piezas ferroviarias y raíles para el depósito.
- [x] Piezas visuales del ascensor/plataforma móvil; estáticas, sin movimiento funcional.
- [x] Probar un pequeño conjunto de tiles contiguos sin costuras ni diferencias de tamaño de píxel.
- [x] Importar el conjunto en Godot y comprobar su correspondencia con colisiones técnicas: roca 16×16, pasarela 16×8 y cubierta de elevador 16×10; decoración sin colisión. Reglas definitivas de gameplay pendientes.

### Fondos por capas

**Ambas variantes aprobadas e integradas (2026-10-29):** [`art/ferruna/fondos/`](../../art/ferruna/fondos/README.md). **A caverna mineral para mina / B mina industrial para depósito**, cinco capas editables 640×180 por variante y diez PNG copiados exactamente a Godot. Escena técnica existente, D alterna zonas; parallax nativo opcional con P, marco con F y comparación neutra con B. **2.185 comprobaciones** de fondos, 397 de terreno y regresión del banco sin fallos; catorce capturas representativas y entradas simuladas revisadas a 320×180. Las fuentes artísticas siguen intactas. Esto valida el paquete artístico y su montaje técnico, no un recorrido ni seguimiento de cámara jugable.

- [x] Cavernas lejanas y siluetas de profundidad.
- [x] Estructuras industriales intermedias.
- [x] Iluminación ambiental pintada de cristales, compatible con el contraste de personajes y enemigos; no luces dinámicas.
- [x] Opcional: marco de primer plano que deja libre y24…167; desactivable y debajo del HUD.
- [x] Opcional: parallax sencillo probado mediante Parallax2D, offsets enteros y luces ancladas a su soporte; apagado por defecto. Seguimiento de cámara real pendiente.
- [x] Aprobar una composición original de hierro, bronce, roca y cristales: A mina / B depósito por decisión del propietario.

### Zonas del recorrido — construcción durante el nivel

**Bosquejo completo y primera sala construida (2026-10-29):** [`ferruna-recorrido.md`](ferruna-recorrido.md). Ruta provisional mina → ascensor → depósito → arena. Solo `animaciones/scenes/ferruna_sala_01.tscn` está construida: 800px, terreno editable, Nico con movimiento/salto, cámara real, panel y compuerta. **33 comprobaciones** con recorrido de teclado completo y revisión visual en Godot; sin combate ni transición al resto del nivel. Las zonas restantes no se dan por construidas a partir del bosquejo.

- [x] Bosquejar una ruta principal corta con puntos de entrada, salida y encuentros.
- [ ] Entrada y recorrido de mina — primera sala recorrible construida y probada; guardia/combate y Dorna pendientes antes de cerrar la zona.
- [x] Tramo de ascensor y plataformas — S2 aprobada por el propietario y conectada con S1/S3.
- [x] Depósito ferroviario — S3 construida, probada y aprobada por el propietario.
- [ ] Espacio legible para el enfrentamiento con la perforadora y sus dos patrones — S4 construida; revisión del propietario pendiente.
- [ ] Revisar continuidad visual, orientación y lectura de peligros entre zonas — S1 revisada; continuidad S2–S4 pendiente de construcción real.

Una ilustración de fondo no sustituye el terreno jugable, las plataformas ni sus colisiones. No dibujar el recorrido entero antes de comprobar la primera sala.

## 5. Objetos e interacciones

**Diseños iniciales V1 aprobados e integrados:** [fuentes, catálogo y muestras](../../art/ferruna/objetos/README.md). 13 proyectos `.pxo` de tres capas y 16 PNG, copiados sin cambios a `animaciones/`, páginas 28–32. El propietario los aprobó **sin medidas definitivas**; las escalas de revisión no fijan la rejilla ni las colisiones. Fuentes/exportaciones, alfa, estados y empalmes verificados en Pixelorama; galería y escenas probadas en Godot. Las casillas siguen abiertas porque falta probar las funcionalidades en una escena jugable.

- [ ] Núcleos energéticos robados y representación de su cargamento — propuestas producidas.
- [x] Puerta/compuerta básica: ejemplar estático funcional en S1, con dos estados y colisión central removible; no sistema universal de puertas.
- [x] Panel básico con estados legibles de activo/inactivo: E al alcance abre la compuerta de S1 y cambia ambos PNG de estado.
- [ ] Ascensor/plataforma móvil y puntos de acceso — arte de plataforma y acceso producido; movimiento pendiente.
- [ ] Cajas y elementos de carga del depósito — propuestas producidas.
- [ ] Tuberías y piezas industriales reutilizables — tramo, codo y T producidos; verificar composición en Godot.
- [ ] Lámparas o soportes de cristales — lámpara propuesta.
- [ ] Señalización minera y señales de acceso/peligro — señal propuesta.
- [ ] Indicación visual consistente de qué se puede activar o recoger — símbolo propuesto, pendiente de validación en juego.
- [ ] Verificar escala, transparencia y legibilidad de los objetos junto a Nico — muestras técnicas generadas; falta aprobación y revisión en Godot.

No se presupone un inventario profundo ni un sistema de equipamiento. Recuperar el cargamento puede resolverse con una interacción y estado de misión simples.

## 6. Efectos visuales

- [x] Destello de disparo de Nico, incluido en la animación aprobada.
- [ ] Definir y producir proyectil o trazo de disparo según se resuelva el ataque principal.
- [ ] Impacto sobre enemigos.
- [ ] Impacto sobre superficies.
- [ ] Chispas de metal.
- [ ] Polvo de aterrizaje.
- [ ] Polvo o restos de la embestida de la perforadora.
- [ ] Señal visual complementaria de recibir daño, diferenciada de la animación corporal ya existente.
- [ ] Señal clara de vulnerabilidad del componente expuesto.
- [ ] Efecto breve de desactivación del autómata.
- [ ] Efecto breve de desactivación de la perforadora.
- [ ] Comprobar que los efectos no oculten hitboxes, peligros ni ventanas de ataque.

Los efectos de pulido no bloquean la primera prueba de combate; pueden comenzar con representaciones sencillas.

## 7. Interfaz, diálogos y sonido

### Interfaz mínima del juego

- [ ] Salud de Nico.
- [x] Indicador de interacción básico: aviso E al alcance del panel en S1; otros objetos pendientes.
- [ ] Caja de diálogo con nombre del interlocutor y fuente legible.
- [ ] Objetivo actual del contrato.
- [ ] Indicación de salud o vulnerabilidad del jefe.
- [ ] Pausa y opción de reintentar dentro de la escena jugable, no solo en el visor.
- [x] Mensajes breves de controles/tutorial para la sala inicial, con controles provisionales.
- [ ] Comprobar textos y HUD a la resolución interna propuesta antes de fijarla definitivamente.

### Diálogos y retratos

- [ ] Preparar los intercambios breves de entrada y ayuda de Dorna, fieles a `History.md`.
- [ ] Preparar la presentación de Brakk y el cierre de su captura.
- [ ] Decidir si se usan retratos en esta entrega; las cajas con nombre y texto bastan para comenzar.
- [ ] Condicional: retrato de Nico.
- [ ] Condicional: retrato de Dorna.
- [ ] Condicional: retrato de Brakk.
- [ ] Condicional, para el hub/viaje: retratos de Mara, Bixo, Ena y Rusk/Veyr.
- [ ] Si se producen retratos, conservar rasgos y paletas de los sprites aprobados y validarlos con el propietario.

### Audio y música

- [ ] Disparo e impactos.
- [ ] Pasos, salto y aterrizaje.
- [ ] Recibir daño y derrota.
- [ ] Ataque de lanza y ataque del autómata.
- [ ] Motor, taladro, anticipación y embestida de la perforadora.
- [ ] Puertas, interruptores y ascensor.
- [ ] Ambiente de mina.
- [ ] Música sencilla para el nivel; música de jefe diferenciada solo si aporta valor.
- [ ] Sonidos básicos de interfaz.
- [ ] Para el viaje: motor de nave y avisos del incidente que se implemente.
- [ ] Si se usan recursos externos, registrar origen, licencia y atribución necesaria.
- [ ] Ajustar volúmenes para que diálogo, avisos y ataques sigan siendo legibles.

No se exige doblaje ni una banda sonora completa para probar Ferruna.

## 8. Implementación jugable — parte del trabajo del nivel

El visor de animaciones no implementa estos sistemas. **La sala experimental S1 sí conecta ahora movimiento, cámara e interacción**, según las casillas cerradas; no significa que exista el combate ni el nivel completo.

- [x] Control provisional de Nico en S1: caminar, correr, salto y orientación; velocidades/mapeo sujetos a revisión de sensación.
- [x] Conectar los estados de movimiento con las animaciones aprobadas, incluidas las fases de salto/aterrizaje.
- [x] Reflejo hacia la izquierda, comprobando arma y anclajes a escala de juego.
- [ ] Disparo y detección de impactos — primera versión instantánea en S1; revisión y reglas definitivas pendientes.
- [ ] Salud, aplicación de daño y reacción visual — primera versión en S1; revisión pendiente.
- [ ] Esquiva — primera versión terrestre con protección en S1; revisión de sensación y reglas definitivas pendiente.
- [x] Colisiones de personaje y terreno en S1: cuerpo provisional 14×40, separado de arma y márgenes; sin hurtbox de combate.
- [ ] Zonas de ataque/daño coherentes con los sprites y telegráficos.
- [ ] Guardia funcional: primera versión en S1 con patrulla, preparación, ataque, recuperación y desarme; revisión de balance pendiente.
- [x] Autómata funcional — primera IA y combate en S3 aprobados por el propietario.
- [x] Cámara real y límites de S1: 800×180, posición entera, sin suavizado y parallax ligado al avance; otros tramos pendientes.
- [ ] Interacción básica y diálogos — panel/compuerta funcionales en S1; diálogos pendientes.
- [ ] Derrota y reintento — R y recuperación de caídas al apoyo x512 probados; derrota por salud/daño aún no existe.
- [x] Ascensor/plataformas móviles — S2 construida, probada y aprobada por el propietario.
- [ ] Jefe con embestida, taladro frontal y ventana de núcleo expuesto — primera versión jugable en S4; revisión humana pendiente.
- [ ] Captura de Brakk y recuperación del cargamento — implementadas en S4/S3, pendientes de revisión humana.
- [ ] Estado de contrato completado y salida del nivel — estado terrestre temporal implementado; transición de regreso a la Oficina pendiente.

Priorizar una sala con Nico y un guardia antes de expandir sistemas, añadir el autómata o construir todo el recorrido. No hacen falta managers universales, cuentas, economía compleja ni arquitectura para los diez mundos.

## 9. Hub y viaje — necesarios para cerrar el vertical, no para empezar Ferruna

### Oficina y hangar

- [ ] Escenario compacto con mostrador, rincón de compañeros y acceso al hangar.
- [ ] Objetos mínimos del hub: mostrador/panel de contratos, elementos de comunicaciones y taller.
- [ ] Colocar y probar los NPC aprobados con las animaciones que se terminen.
- [ ] Conversación inicial y aceptación del contrato de Ferruna.
- [ ] Conversaciones breves de regreso.
- [ ] Mostrar el pago y el nuevo cargo de deuda de forma sencilla, sin construir un sistema financiero amplio.
- [ ] Resolver la vista de La Cuota 37 en el hangar: el sprite arcade 48×32 no representa su escala física frente a Nico 32×48.

### Viaje y transiciones

- [ ] Fondo espacial y representación de la entrada orbital de Ferruna.
- [ ] Restos minerales/escombros legibles para el incidente breve.
- [ ] Movimiento y esquiva de nave sencillos.
- [ ] Conversación de Bixo por radio, fiel al contrato 1.
- [ ] Definir el tutorial opcional de maniobra sin exigir combate espacial.
- [ ] Salida de la Oficina y acceso a la nave.
- [ ] Transición de viaje y aterrizaje en Ferruna.
- [ ] Transición de finalización y regreso a la Oficina.

## 10. Validación y cierre del primer vertical

- [ ] Probar en Godot movimiento, salto, colisiones, disparo y esquiva con entradas reales.
- [ ] Probar ataques, recuperación, daño y derrota de los enemigos.
- [ ] Probar plataformas móviles y ausencia de bloqueos en el recorrido.
- [ ] Probar que los dos patrones del jefe se entiendan y permitan completar el enfrentamiento.
- [ ] Comprobar captura de Brakk, recuperación de núcleos y estado de contrato.
- [ ] Completar el ciclo Oficina → contrato → viaje → Ferruna → regreso → pago/deuda.
- [ ] Añadir pruebas automatizadas pertinentes para salud, daño, estados y finalización del contrato.
- [ ] Revisar legibilidad, ritmo, sonido y efectos durante una partida real, no solo en capturas.
- [ ] Revisar logs y corregir errores de ejecución.
- [ ] Preparar y probar una demostración ejecutable en Linux.
- [ ] Al preparar la demo, comprobar exportación/compatibilidad con Windows según el alcance acordado.

No declarar el nivel listo sin probar movimiento, colisiones, combate, transiciones y finalización dentro de Godot.

## 11. Orden recomendado y punto de partida

1. ~~Animaciones del guardia.~~ — **cerrado**: aprobado e integrado.
2. ~~Animaciones del autómata.~~ — **cerrado**: aprobado e integrado en `animaciones/`.
3. ~~Terreno básico y fondo de mina~~ — aprobados e integrados; interacción funcional pendiente dentro de la sala.
4. ~~Composición técnica a escala de juego y validación de legibilidad~~ — cerrada; no sustituye probar jugabilidad.
5. **Sala corta de movimiento, combate e interacción** — siguiente bloque.
6. Jefe y ampliación del recorrido de Ferruna.
7. Hub, viaje, diálogos y ciclo de contrato.
8. Pulido y demostración ejecutable.

## 12. Estado al cierre de sesión (2026-10-20)

**Terminado:** diseño estático aprobado de los once personajes y vehículos de la Fase A. 43 animaciones (188 frames) y 16 diseños iniciales de objetos integrados y probados en Godot 4.7.2: 32 páginas, 43 escenas de animación y cinco de objetos. Medidas de objetos pendientes. Documentación de nivel, learnings y roadmap al día.

**Sin tocar:** `History.md` conserva el canon sin cambios; no se ha modificado la narrativa ni los nombres.

**Próxima sesión — bloque 1: terreno y fondo de Ferruna.**

1. ~~Revisar e integrar el autómata.~~ — completado tras aprobación explícita del propietario.
2. Elegir la **rejilla de tiles** de Ferruna y producir un conjunto pequeño: suelo, borde superior, relleno, esquinas y una plataforma industrial. Empezar por piezas que sirvan tanto en la mina como en el depósito.
3. Producir un **fondo de mina por capas** (caverna lejana, estructura intermedia y luz de cristales) con el mismo criterio de la escena de Fase 0, para evaluar contraste con Nico, el guardia y el autómata.
4. Añadir un **objeto de interacción** simple (panel o interruptor) y una muestra compuesta a 320×180.
5. Decidir la rejilla y el tamaño del tile antes de producir más piezas: corregirlos después obliga a redibujar todo.

**Decisiones pendientes que conviene cerrar pronto:** resolución interna definitiva y rejilla de tiles, mapeo de teclas, y si La Cuota 37 tendrá una vista propia a escala de hangar o reutilizará el sprite arcade.

> Actualización 2026-10-29: la rejilla se cerró en **16×16**; ver sección 14. Este cierre de sesión conserva el estado histórico de 2026-10-20.

**Fuera de alcance previo a este nivel:** arte o implementación de los niveles 2–10, forma verdadera de Veyr, transformaciones del jefe final, sistemas RPG amplios y un editor propio de sprites o mapas.

## 13. Propuestas de terreno para revisión (2026-10-29)

- Dibujado mediante Pixelorama-MCP el conjunto artístico completo de «Escala y terreno construible», en dos propuestas de rejilla: **A 16×16 / B 32×32**. Recomendación técnica: A para ajustes finos, usando motivos mayores de varios tiles; decisión del propietario pendiente.
- Catálogos, comparativa y fuentes en [`art/ferruna/terreno/README.md`](../../art/ferruna/terreno/README.md). Las muestras usan fondo neutro, no un paisaje final ni una sala jugable.
- Comprobadas dimensiones, alfa, celdas, continuidad de superficies y reapertura/exportación exacta de los seis proyectos Pixelorama. Falta aprobación artística, importación y prueba de colisiones en Godot; no se ha cambiado `animaciones/` ni su galería de 32 páginas.
- Siguiente paso: revisión del propietario y correcciones/elección de rejilla; después comprobación técnica en Godot y fondo de mina por capas. Personajes, objetos aprobados, narrativa y gameplay intactos.

## 14. Terreno 16×16 aprobado e integrado (2026-10-29)

- El propietario eligió **16×16** y autorizó integrar el conjunto A. B se conserva como histórico; no se carga en Godot.
- Copia exacta del atlas, `TileSet` de 64 celdas, escena técnica en `animaciones/` y acceso **T** desde la galería, **G** para regresar. Las 32 páginas existentes se conservan.
- Catálogo completo, composición con Nico/guardia/autómata a 1×, mina/raíles y visualización de polígonos. Sonda de 8×12 con movimiento/salto/reinicio solo para comprobar física; no es el controlador de Nico.
- **397 comprobaciones** de importación, polígonos, raycasts, continuidad, cuerpos, escala/anclajes y controles; regresión de 43 animaciones/188 frames/16 objetos/32 páginas aprobada. Capturas y entradas simuladas revisadas en Godot 4.7.2, logs finales sin errores. [Evidencias](evidencias/terreno-ferruna/).
- Fuentes `.pxo` y PNG artísticos originales intactos. Cubiertas sólidas por ambos lados solo en la prueba; no se fijan hitboxes de personajes, plataformas atravesables ni comportamiento de ascensor. No hay combate ni nivel jugable.
- **Siguiente trabajo mínimo:** fondo de mina por capas y validación de contraste; después primera sala de movimiento y combate. Resolución definitiva y controles de gameplay siguen abiertos.

## 15. Fondos por capas — propuestas para revisión (2026-10-29)

- Dibujadas en Pixelorama dos direcciones completas: **A caverna mineral** (roca dominante, tonos petróleo, cristales naturales) y **B mina industrial** (galerías excavadas, pórticos/tuberías, hierro y bronce apagados, lámparas de cristal).
- Dos fuentes `.pxo` 640×180 de cinco capas; diez capas PNG y dos composites. Dos muestras y una referencia de terreno/personajes guardadas también como `.pxo` 320×180. Terreno y sprites canónicos intactos.
- Composiciones revisadas visualmente; corregidos halos opacos y posición de luces. Reapertura de cinco fuentes y reexportación exacta de 15 PNG, alfa por bandas intencional solo en halos, repetición y marco libre en y24…167 verificados. [Comparativa](../../art/ferruna/fondos/previews/comparativa.png).
- Marco y parallax siguen opcionales. GIF de 24 frames/10 FPS con desplazamientos enteros solo como simulación visual; no equivale a una integración ni prueba de cámara de Godot.
- **Pendiente:** elección/aprobación del propietario y posibles correcciones. Después integrar la dirección aprobada en `animaciones/` y comprobar contraste/movimiento. No se ha cambiado el banco Godot ni hay nuevas mecánicas o un nivel terminado.

> Actualización posterior: el propietario aprobó ambas con A para mina y B para depósito; integración y pruebas cerradas en sección 16.

## 16. Fondos aprobados e integrados — A mina / B depósito (2026-10-29)

- Diez capas PNG exactas en `animaciones/assets/ferruna_fondos/`, cinco planos Parallax2D en la escena técnica de terreno ya existente. Sin proyecto ni páginas nuevas; se conservan terreno, colisiones y personajes canónicos.
- **D** cambia zona y raíles; **P** mueve/pausa el fondo, **F** alterna marco, **B** comparación neutra, **N** siete grupos de poses. Parallax apagado por defecto y con desplazamiento técnico cuantizado, no Camera2D de gameplay.
- **2.185 pruebas de fondos + 397 de terreno**, cero fallos, y regresión completa de las 43 animaciones/188 frames/16 objetos/32 páginas. Catorce capturas de contraste, repetición GPU exacta tras vuelta común de 5120px y entradas reales simuladas verificadas. [Evidencias](evidencias/fondos-ferruna/).
- Paquete «Fondos por capas» cerrado como arte y montaje técnico. No hay control funcional de Nico, combate, IA, diálogos ni ascensor móvil. Saltos/cámara y contraste durante una partida se comprobarán al implementar la sala.
- **Siguiente trabajo mínimo:** primera sala de movimiento/combate con una interacción sencilla; no ampliar todo Ferruna antes de probar ese bucle.

## 17. Bosquejo del recorrido y primera sala recorrible (2026-10-29)

- Bosquejadas las cuatro zonas en [`ferruna-recorrido.md`](ferruna-recorrido.md), con entradas/salidas, encuentros futuros y arena de una pantalla. Dimensiones y segundo patrón del jefe son propuestas para iterar, no contenido implementado.
- S1 guardada en Godot: 800px de TileMapLayer editable, escalón, pasarela y desnivel no letal. **L** desde la galería; no se añadió otro proyecto ni se reemplazaron T o las 32 páginas del banco.
- Nico con cuerpo/controles provisionales, caminar/correr/saltar, reflejo y animación de salto por fase. Camera2D real limitada y redondeada; fondo A por avance de cámara. Panel E abre compuerta; R reinicia y la caída vuelve al apoyo. Salida termina solo la prueba de sala, no el contrato.
- **33 comprobaciones**, recorrido completo con entradas de teclado, revisión visual e inputs MCP en Godot 4.7.2; regresiones 397 terreno, 2.185 fondos y banco completo sin fallos. [Evidencias](evidencias/sala-01/). Fuentes `.pxo` y PNG canónicos intactos.
- **No implementado:** ataque/esquiva/salud, guardia/IA/combate, Dorna/diálogos, ascensor móvil, depósito, arena ni captura. S1 aún requiere revisión humana de sensaciones; no se declara lista toda la zona ni Ferruna.
- **Siguiente incremento mínimo:** ajustar el control con el propietario y añadir el primer guardia/combate en esta sala antes de construir S2–S4.

## 18. Primer combate de S1

- El propietario confirmó la validación del movimiento; sus parámetros permanecen intactos. Se añadió un guardia funcional y combate experimental sin ampliar el mapa.
- J dispara, K esquiva en suelo, R reinicia. Nico y el guardia tienen 3 puntos; el guardia se desarma sin muerte. Un ataque anunciado puede causar un punto de daño; hay invulnerabilidad temporal y reintento.
- El disparo es instantáneo con trazo visual, no proyectil físico ni detección de obstáculos. El guardia no bloquea el panel. Alcances, tiempos, controles y balance siguen provisionales; falta revisión humana del combate.
- Pruebas de combate (15), recorrido (33), terreno (397) y fondos (2.185) sin fallos; también entradas J simuladas y revisión visual en Godot MCP. Detalles y limitaciones en [`ferruna-recorrido.md`](ferruna-recorrido.md).
- Siguiente paso: probar y ajustar este encuentro con el propietario antes de construir S2–S4. No hay autómata funcional, jefe, Dorna/diálogos ni contrato completo.

## 19. Carrera y caída revisadas e integradas

- El propietario aprobó ambas propuestas y autorizó sustituir las animaciones existentes. Carrera de Nico: 8 frames a 14 FPS; caída no letal del guardia: 8 frames a 8 FPS, ojo cerrado. Las fuentes y exportaciones canónicas se actualizaron sin cambiar controles o reglas de combate.
- Sincronización de atlas y recursos comprobada; galería de **43 animaciones y 191 frames**, 32 páginas. Pruebas de combate (16, incluida la pose final persistente) y recorrido (33) sin fallos; revisión visual en Godot de la carrera y pose final forzada para inspección.
- Pendiente: valoración de las animaciones en una partida por el propietario; no se han construido las demás zonas.

## 20. Controles y agachado de S1

- Por petición del propietario: J salta, K dispara y L mantenida agacha; L quieta no desliza y L con dirección desplaza lentamente. A/D o flechas, Shift, E, R y Esc/G se conservan. Detalles, protección temporal y limitaciones en [`ferruna-recorrido.md`](ferruna-recorrido.md), sección 7.
- Recorrido completo (33 comprobaciones) y combate/controles (22) sin fallos; revisión con entradas simuladas y captura en Godot. Pendiente valoración humana del cambio.

## 21. S2 — ascensor y rellano (registro histórico)

Las secciones 21–25 registran el estado de cada incremento en su momento. La versión vigente tiene chasis sólido, Dorna, retorno a la Oficina y cobro; el propietario aprobó el vertical inicial. Los controles actuales y las evidencias posteriores están en [`ferruna-recorrido.md`](ferruna-recorrido.md).

- Sala `animaciones/scenes/ferruna_sala_02.tscn` construida: ascensor físico entre dos rellanos, E para usar o llamar, cámara vertical y conexión bidireccional con S1. No hay enemigos ni S3.
- 28 comprobaciones de S2, 34 de S1, 22 de combate y regresión del banco sin fallos; capturas e inputs MCP reales. La salud, compuerta y estado del guardia se mantienen al volver a S1. La salida superior indica depósito pendiente, no completa el contrato.
- Pendiente revisión del propietario. Detalles, controles, estado temporal, límites y evidencias en [`ferruna-recorrido.md`](ferruna-recorrido.md), sección 8.

## 22. S3 — depósito y primer autómata

- El propietario aprobó el ascensor S2. Depósito S3 construido en 640×180, conectado con S2, con terreno y raíles editables, cargamento examinable y un autómata de pinza funcional. S4 y final del contrato siguen pendientes.
- **23 comprobaciones S3**, 28 S2, 34 S1 y 22 de combate sin fallos. Recorrido S3 mediante teclado; algunas pruebas aisladas de combate, estado entre tres salas e inspecciones usaron posiciones preparadas. Capturas y entradas simuladas MCP; detalles en [`ferruna-recorrido.md`](ferruna-recorrido.md), sección 9.
- Pendiente revisión humana de la sala y el autómata antes de construir la arena.

## 23. S4 — arena y combate de la perforadora

- S4 construida y conectada con S3: embestida anunciada, taladro frontal, recuperación y disparos al núcleo por detrás. La desactivación es una victoria de prueba, **no** captura a Brakk ni completa el contrato.
- 29 comprobaciones del combate, recorrido completo del enfrentamiento por teclado y regresiones de las salas anteriores; capturas e inputs MCP. Algunas posiciones de pruebas aisladas e inspección se prepararon por código. La máquina no tiene colisión corporal sólida, limitación explícita del prototipo.
- Pendiente revisión humana del combate, captura, cargamento y resolución. Detalles en [`ferruna-recorrido.md`](ferruna-recorrido.md), sección 10.

## 24. Captura y resolución terrestre

- El propietario aceptó S4 como primer diseño y aplazó corregir la colisión del chasis. Tras la desactivación aparece Brakk; E ejecuta la captura no letal. E en el cargamento de S3 recupera los núcleos y marca el contrato terrestre como resuelto, solo después de capturarlo.
- 20 pruebas de resolución y regresiones de S1–S4/combat sin fallos; capturas e inputs MCP. R en S4 reinicia jefe y resolución. No hay guardado de campaña, salida a la Oficina, pago/deuda ni vertical completo.
- Pendiente valoración humana de la secuencia; detalles, controles y evidencias en [`ferruna-recorrido.md`](ferruna-recorrido.md), sección 11.

## 25. Cierre de sesión

Por indicación del propietario, **iniciar la próxima sesión con su revisión y validación de la versión actual**, especialmente combate S4 → captura de Brakk → regreso a S3 → recuperación de núcleos. Guía de prueba y comandos en [`ferruna-recorrido.md`](ferruna-recorrido.md), sección 12. No marcar esta secuencia como aprobada ni comenzar nuevas funcionalidades antes de recibir sus comentarios.

Sigue pendiente corregir la colisión sólida del chasis; el combate se aceptó solo como primer diseño. El contrato terrestre tiene estado temporal, pero aún faltan Oficina, viaje, retorno, pago/deuda y Dorna/diálogos para cerrar el vertical.
