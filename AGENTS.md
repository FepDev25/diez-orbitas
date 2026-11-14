# AGENTS.md — Diez Órbitas

> Instrucciones para Codex, OpenCode y otros agentes que trabajen en el videojuego. **Leer primero `History.md`.** Este archivo registra las decisiones técnicas y las puertas de decisión para un prototipo jugable; no sustituye la historia ni autoriza producir los diez niveles de una vez.

## 1. Concepto y fuentes de verdad

**Diez Órbitas** es un juego de acción y aventura **2D lateral, pixel art retro panorámico**, inspirado por la *sensación* compacta y variada de los juegos Java clásicos de Gameloft, pero con controles y calidad de vida modernos. Un humano endeudado trabaja para una pequeña agencia interplanetaria de cazarrecompensas. Cada contrato lleva a un mundo muy diferente, con interludios cortos de nave, combate terrestre, exploración ligera y humor. Detrás de ciertos contratos se revela una conspiración de suplantación de identidades.

- `History.md`: **fuente principal para premisa, personajes, hub, mundo de Ferruna, secuencia de diez contratos, diálogo y arco narrativo**. Sus nombres nuevos siguen siendo editables por el propietario; no renombrar ni reescribir sin consultar.
- `juego-01.docx`: fuente original de decisiones narrativas, cuando esté disponible. Si difiere del borrador de `History.md`, **señalar** la discrepancia; no cambiar el canon en silencio.
- `AGENTS.md`: decisiones técnicas, prueba de viabilidad artística, alcance y reglas de desarrollo.
- No copiar personajes, sprites, escenarios ni símbolos reconocibles de franquicias existentes. Los mundos pueden evocar géneros y atmósferas, pero deben tener identidad propia.

## 2. Decisiones técnicas cerradas

1. **Motor:** Godot 4, rama estable compatible con el entorno, **GDScript**.
2. **Plataforma inicial:** PC (prioridad Linux; comprobar exportación/compatibilidad con Windows cuando haya demo). Control por teclado; mando opcional después.
3. **Imagen:** pixel art 2D retro, panorámico **16:9**, resolución interna **propuesta de 320×180** que debe verificarse en pantalla. Escalado entero/nítido donde sea posible, filtro de textura nearest y tamaños de píxel visualmente coherentes. Subir resolución si legibilidad o UI lo exigen, sin perder identidad retro.
4. **Juego terrestre:** acción lateral 2D, plataformas ligeras y combate. Conjunto inicial: caminar/correr, saltar, ataque principal, esquiva, salud, enemigos básicos, interacción, diálogos y jefe con patrones sencillos. Evitar sistemas RPG amplios.
5. **Nave:** secuencia arcade breve como segundo modo jugable; puede alternar viajes tranquilos y eventos. No exigir combate espacial en cada contrato.
6. **Hub:** pequeño espacio explorable de la agencia con mostrador de contratos, compañeros recurrentes y acceso al hangar; no es un mundo abierto.
7. **Campaña narrativa:** diez contratos escritos en `History.md`, pero **primera entrega = hub mínimo + viaje de nave breve + nivel 1 Ferruna jugable completo**. Los otros nueve niveles quedan fuera de este primer vertical.
8. **Godot MCP disponible en el entorno del propietario:** configuración de referencia observada: `godot-mcp-runtime` lanzado con `npx` y `GODOT_PATH=/usr/bin/godot`. El agente debe comprobar que su cliente MCP lo detecta y funciona; no asumirlo sin prueba ni modificar globalmente la configuración a ciegas.
9. **Pipeline artístico:** **Pixelorama + Pixelorama-MCP**. **Validado y adoptado como herramienta de producción en Fase 0 (§3.5)** — no solo genera prompts: dibuja, anima y exporta recursos reproducibles en Godot.

## 3. PRIORIDAD ABSOLUTA: fase 0, experimento de arte con LLM

**Puerta de decisión obligatoria:** no empezar el nivel, sistemas definitivos ni un amplio scaffold de Godot hasta evaluar si un agente puede producir arte útil para el juego con Pixelorama-MCP. Esta fase está antes del prototipo jugable, no es una tarea secundaria.

### 3.1 Preparación controlada

- Verificar instalaciones y versiones de Pixelorama, Godot, Node/npm y el cliente MCP que se utilizará (Codex/OpenCode). Revisar README y requisitos del repositorio comunitario **https://github.com/abidoo22/Pixelorama-MCP** en su versión actual antes de instalar; la compatibilidad y el conjunto de herramientas pueden cambiar.
- Pixelorama-MCP es un proyecto **comunitario**, no una integración oficial garantizada. Inspeccionar el código, permisos y las instrucciones antes de ejecutar servicios o scripts descargados. Evitar comandos remotos opacos o modificaciones innecesarias del sistema; mantener la conexión local y no exponer el servidor a la red pública.
- Confirmar conectividad real agente → MCP → Pixelorama: abrir un documento, dibujar elementos, guardar proyecto editable y exportar PNG. No considerar el setup completo solo porque el MCP figure en una lista.
- Verificar formato, licencia y posibilidades reales de exportación a Godot. Conservar el fuente editable de Pixelorama (`.pxo` u otro formato nativo que realmente produzca la versión utilizada) y el PNG/spritesheet exportado.

### 3.2 Prueba artística pequeña, no un juego ni un editor nuevo

Realizar **tres experimentos incrementales** de bajo costo, empezando por el más sencillo:

1. **Prop de Ferruna:** cristal luminoso, lámpara minera o elemento industrial en pixel art (por ejemplo, lienzo de 16×16 o 32×32). Evaluar silueta, sombras, paleta, transparencia y exportación.
2. **Personaje original:** sprite lateral de un cazarecompensas humano con silueta legible (por ejemplo, 32×48 o tamaño coherente). No hace falta apariencia final perfecta; importa que sea reconocible y editable.
3. **Animación breve:** idle y/o ciclo corto de caminar de ese mismo personaje. Comprobar tamaño de lienzo constante, pies/anclaje estables, proporciones, coherencia entre frames y reproducción real en Godot. Si el MCP falla en animaciones, documentar exactamente la limitación.

En cada prueba: **pedir → dibujar con herramientas → capturar/inspeccionar preview → corregir una o dos veces → guardar fuente → exportar → abrir/probar en Godot cuando corresponda**. No aceptar un spritesheet aparentemente bonito si tiene cuadros desalineados, fondos opacos inesperados o dimensiones inconsistentes.

### 3.3 Criterios de aceptación y decisión

La fase artística **PASA** solo cuando:

- El MCP controla Pixelorama de verdad, no solo genera prompts o describe imágenes.
- Al menos un prop y un personaje tienen apariencia legible a escala de juego, con estilo pixel art coherente.
- El personaje conserva su silueta y proporciones en una animación breve, reproducible en Godot sin retoque manual extenso.
- El proceso puede repetirse con instrucciones razonables y genera **fuentes editables más recursos exportados**.
- El propietario **aprueba explícitamente** que la calidad y el esfuerzo de producción bastan para continuar. Un test técnico correcto no equivale por sí solo a calidad artística aceptable.

Informar qué pudo dibujar el agente, qué falló, cuánto trabajo manual hizo falta, muestras de recursos y recomendación fundada: **CONTINUAR, PROBAR FALLBACK o PAUSAR**. No maquillar resultados ni declarar éxito a partir de un único icono.

### 3.4 Fallbacks y condición de pausa

Si Pixelorama-MCP resulta inestable o insuficiente, seguir este orden sin convertir el experimento en un proyecto nuevo:

1. Corregir problemas simples de versión, configuración, plugin o exportación; poner un límite razonable al tiempo de diagnóstico.
2. **Probar otra integración MCP existente para edición de sprites**, por ejemplo servidores comunitarios para **Aseprite** (en vivo o batch), **solo después de verificar compatibilidad, licencias y herramientas disponibles**. No asumir que Aseprite o sus extensiones están instalados o son gratuitos en ese entorno.
3. Considerar **automatización por CLI/scripts** de Pixelorama/Aseprite, o sprites originales generados por código, únicamente si permite producir personajes/animaciones coherentes y editables sin dibujo manual sustancial. Los assets de terceros con licencias compatibles pueden servir como prototipos, pero no esconden el problema de arte original si ese es el objetivo.
4. Si ninguna alternativa permite obtener personajes/animaciones suficientes sin que el propietario deba dibujar a mano de manera significativa, **PAUSAR el desarrollo de Diez Órbitas**. Explicar pruebas, límites y posibles pasos futuros. No proceder por inercia a crear un juego de placeholders ni construir PixelQuest Editor como proyecto previo.

**No insistir indefinidamente** con nuevas herramientas. La pausa es una decisión de alcance deliberada para proteger el tiempo de los otros proyectos.

### 3.5 Resultado de Fase 0 — COMPLETADA (2026-10-15)

**Veredicto: PASA → CONTINUAR.** El pipeline **Pixelorama + Pixelorama-MCP** quedó validado: el agente controla Pixelorama de verdad (dibujo por píxel, capas, paletas, sombreado, animación, exportación), y los recursos se **reproducen en Godot 4.7.2** sin retoque manual. El propietario aprobó la calidad para continuar.

**Evidencias** (cada una con fuente editable `.pxo` + PNG exportado):

| Pieza | Tamaño | Resultado |
|---|---|---|
| Escena "árbol en el llano" | 160×90 | cielo, llano, árbol, sombras |
| Escena "panda descansando" | 160×90 | nubes, sol, panda, bambú, sombras |
| Prop de Ferruna (cristal) | 16×16 RGBA | transparencia limpia |
| Personaje **Nico Varela** (estático) | 32×48 | aprobado como **V3.1** |
| Nico — **idle** de combate | 32×48, 4 frames @6 FPS | respiración sutil, pies fijos |
| Nico — **caminar** | 32×48, 8 frames @10 FPS | flexión de rodilla, bob, brazo |

- Reproducción verificada en Godot con `AnimatedSprite2D` + `SpriteFrames` (`.tres`): `idle` y `walk` en bucle, frames avanzando.
- Recursos canónicos de Nico en **`art/nico/`** (estático, idle, walk, `frames/`, `godot/`).
- Detalle de aprendizaje y errores resueltos en **`docs/`** (`aprendizajes-pixelorama-mcp.md`, `aprendizajes-godot.md`, `aprendizajes-entorno-arch.md`, `fase0-validacion.md`).

**Decisiones desbloqueadas:** tamaño del personaje **32×48**; paleta de Nico fijada; herramienta de producción **Pixelorama-MCP**; estilo pixel art lateral con **outline 1px** y sombreado por grupos con **luz desde arriba-izquierda**.

**Limitaciones conocidas:** dibujar por script es preciso en silueta pero costoso para microdetalles; la pose de brazos/armas a 32×48 es el punto más difícil; conviene **revisión visual por iteración** (humana o subagente multimodal). Ver `docs/`.

**Siguiente paso:** primer vertical (sección 5), empezando por movimiento/combate en una sala corta de Ferruna con los sprites ya validados.

### 3.6 Actualización artística — Nico V2 definitivo (2026-10-19)

- El propietario aprobó **Nico V2 como reemplazo definitivo** del diseño de Fase 0 (V3.1). La propuesta se llamó V4 durante su elaboración, pero su nombre definitivo es **V2**.
- **Fuente de verdad actual: `art/nico/v2/`**, con estático `.pxo` + PNG 32×48 y preview. Ambos zapatos apuntan a la derecha. Conserva identidad, outline de 1px y luz superior izquierda; la paleta vigente es la del estático V2.
- Idle de **4 frames @6 FPS** y caminar de **8 frames @10 FPS** recreados mediante Pixelorama-MCP, guardados y probados en Pixelorama y **aprobados visualmente por el propietario**. Integración en Godot autorizada.
- **Único proyecto Godot vigente: `animaciones/`**, banco de revisión con galería y escenas independientes. Idle y caminar V2 integrados y probados visualmente y mediante pruebas automatizadas en Godot 4.7.2, incluidos bucles, pausa y escala. `godot_test/` fue eliminado por petición del propietario.
- Añadir futuras escenas de revisión dentro de `animaciones/`; **no crear proyectos de prueba separados** por personaje o animación. Ver `animaciones/README.md`. Los `.tres` históricos de `art/nico/godot/` pertenecen al Nico anterior y no se cargan en el proyecto vigente.
- Los archivos anteriores de `art/nico/`, `art/fase0/` y la propuesta `art/nico/v4/` se conservan como histórico; no usarlos como base para nuevas animaciones. Detalles en `art/nico/v2/README.md`.
- **Las cinco animaciones de `art/nico/v2/gameplay/` están aprobadas e integradas en Godot:** correr (8f), salto (4f), disparo (5f), esquiva baja con rodillas corregidas (6f) y recibir daño (2f). Con idle/caminar forman **siete animaciones** en `animaciones/`: cuatro páginas dedicadas en la galería compartida y siete escenas independientes, verificadas con pruebas headless, capturas e inputs reales simulados en Godot 4.7.2. Fuentes `.pxo` y PNG artísticos aprobados permanecen intactos. Las acciones usan `LOOP_NONE`; su repetición automática con pausa de 0,35s pertenece solo al visor, no a reglas de gameplay.

### 3.7 Guardia de Ferruna — paquete V1 aprobado e integrado

- Fuentes canónicas en **`art/ferruna/guardia/`**: siete animaciones aprobadas por el propietario, 29 frames en total, con cuerpo y lanza en capas editables separadas. Estático original de 32×40 conservado en `art/ferruna/guardia.*`.
- **Celda de animación 80×48**, con el sprite original situado en `(24,8)`: el margen permite la estocada completa, no amplía al personaje. Anclaje común `(40,48)`; en Godot usar offset `(-40,-48)` y `centered=false`. No recortar el margen ni confundirlo con una hitbox corporal.
- Idle/patrulla en bucle; preparación, estocada, recuperación, daño y desarme aprobados como acciones `LOOP_NONE`. El desarme es una resolución visual no letal; todavía no hay IA, colisiones de ataque ni lógica de derrota.
- Integración verificada en Godot 4.7.2: siete escenas individuales y páginas 5–8 de `animaciones/`, que ahora reúne **14 animaciones, 66 frames y ocho páginas** entre Nico y el guardia. Fuentes artísticas intactas; pruebas headless y revisión visual completas. Ver `docs/niveles/nivel-1.md` para el siguiente trabajo de Ferruna.

### 3.8 Autómata de carga — paquete V1 aprobado e integrado

- Fuentes canónicas en **`art/ferruna/automata/`**: siete animaciones producidas y verificadas en Pixelorama, 26 frames, con **tres capas editables** (orugas, chasis/núcleo/visor y brazo/pinza). El estático original de 24×32 se conserva en `art/ferruna/automata_carga.*`.
- **Celda 48×40**, con el sprite original en `(12,8)`: el margen permite extender la pinza sin ampliar al robot. **Anclaje `(24,39)`** —no `(24,40)`— porque el PNG original reserva una fila transparente bajo las orugas; en Godot usar offset `(-24,-39)` con `centered=false`.
- Reposo y desplazamiento son ciclos; preparación, pinza, recuperación, daño y desactivación son acciones `LOOP_NONE`. La desactivación apaga el núcleo y el visor, sin explosión ni sangre.
- **Aprobado explícitamente por el propietario e integrado en `animaciones/` (2026-10-20).** Siete escenas individuales y páginas 9–12, verificadas con pruebas headless, capturas e inputs simulados en Godot 4.7.2. El banco reúne **21 animaciones y 92 frames**; fuentes artísticas intactas. No hay todavía IA ni combate funcional.

### 3.9 Brakk y perforadora — paquetes V1 aprobados e integrados

- El propietario aprobó las versiones corregidas: **tres animaciones de Brakk** (12 frames, 28×32) y **siete de la perforadora** (29 frames, 96×64). Fuentes canónicas `.pxo` y exports en `art/brakk/animaciones/`. La captura tiene brazo conectado; ambas bandas de las orugas animan en sentidos opuestos. Solo las versiones corregidas están en el banco vigente; el historial de Git conserva los commits anteriores.
- Integradas en `animaciones/`: páginas 13–14 de Brakk y 15–21 de la perforadora, diez escenas individuales. Anclajes `(-14,-32)` y `(-48,-63)` con `centered=false`: la perforadora deja una fila transparente inferior. Reposo/conversación y reposo/funcionamiento/núcleo expuesto son ciclos; las demás son acciones `LOOP_NONE`. Repetición de acciones solo para revisión.
- Banco completo: **31 animaciones, 133 frames, 21 páginas**, pruebas headless y revisión visual en Godot 4.7.2. La perforadora se muestra inicialmente a 1× para dejar legibles los títulos; a 2× se ocultan sus rótulos de detalle. No hay boss funcional, hitboxes, IA ni desplazamiento de embestida.

### 3.10 Dorna y elenco del hub — paquete V1 aprobado e integrado

- `art/npc_ferruna_hub/`: reposo y gesto propuestos para Dorna, Mara, Bixo, Ena y Veyr bajo la apariencia de Rusk; **diez proyectos `.pxo`, 45 frames**, PNG/spritesheets y previews. Cada proyecto tiene capas editables de apoyo, cuerpo y gesto.
- Reposos: 4 frames a 6 FPS; gestos: 5 frames a 8 FPS y retorno exacto a la pose inicial. Pies fijos, paleta original y silueta conectada verificados; revisión de frames y apertura de los diez proyectos en Pixelorama. Los gestos son deliberadamente sutiles.
- **Aprobados por el propietario e integrados en `animaciones/`:** páginas 22–26, diez escenas individuales y cinco recursos `SpriteFrames`. Anclajes de Dorna `(-14,-32)`, Bixo `(-16,-40)` y Mara/Ena/Veyr como Rusk `(-16,-48)`, con `centered=false`. Reposos en bucle y gestos `LOOP_NONE`; la repetición de acciones es exclusiva del visor.
- Banco completo: **41 animaciones, 178 frames, 26 páginas**, verificadas en Godot 4.7.2 con pruebas headless, capturas e inputs simulados. Solo se integró la apariencia de Veyr como Rusk, no animaciones del Rusk auténtico ni la forma verdadera de Veyr; no hay NPC funcionales ni diálogos implementados.

### 3.11 La Cuota 37 — animaciones V1 aprobadas e integradas

- `art/cuota37/animaciones/`: dos propuestas editables con estelas separadas de los dos motores: vuelo **4 frames a 8 FPS** e impulso **6 frames a 10 FPS**. PNG, spritesheets, GIF y fuentes `.pxo` de tres capas; estático aprobado intacto.
- Celda **64×32**, con nave original 48×32 en `(16,0)` y referencia de centro `(40,16)`. La ampliación es margen para las estelas, no escala de la nave ni hitbox. Impulso enlaza píxel a píxel con el primer frame de vuelo al entrar y salir.
- **Aprobadas por el propietario e integradas en `animaciones/`:** página 27 y dos escenas individuales, con `centered=false` y offset `(-40,-16)`. Vuelo usa `LOOP_LINEAR`; impulso, `LOOP_NONE`, con repetición solo en el visor. Banco completo: **43 animaciones, 188 frames, 27 páginas**, verificado en Godot 4.7.2 con pruebas headless, capturas e inputs simulados.
- Por decisión del propietario, **no producir impacto/daño por ahora**. La escala del hangar sigue pendiente; la integración no implementa navegación, controles de nave ni viaje jugable.

### 3.12 Ferruna — diseños iniciales de objetos aprobados e integrados

- `art/ferruna/objetos/`: 13 proyectos `.pxo` de tres capas y 16 PNG de estados para núcleos, cargamento, compuerta, panel, acceso, plataforma, caja, tres piezas de tubería, lámpara, señal e indicador. Compuerta/panel/acceso ofrecen dos estados visuales; no son mecánicas implementadas.
- Fuentes reabiertas y exports comprobados píxel a píxel en Pixelorama. Paleta, alfa, estados, apertura y empalmes horizontales verificados; catálogo y dos composiciones técnicas a 320×180 junto a Nico/guardia. No equivalen a un nivel ni a una prueba jugable.
- **Aprobados por el propietario e integrados como diseños iniciales en `animaciones/`:** 16 PNG copiados exactamente, cinco escenas estáticas y páginas 28–32. La galería reúne 43 animaciones y 16 diseños estáticos en 32 páginas; pruebas headless, capturas e inputs en Godot 4.7.2.
- **Sin medidas definitivas:** el tamaño de los PNG y la escala de visualización no fijan dimensiones de gameplay ni la rejilla de tiles. No hay colisiones, plataforma móvil, detección de interacción ni iluminación funcional. La animación de impacto de la nave sigue aplazada por decisión del propietario.

### 3.13 Terreno de Ferruna — 16×16 elegido e integrado (2026-10-29)

- **Rejilla de Ferruna fijada en 16×16 por el propietario.** Conjunto A de `art/ferruna/terreno/` autorizado para integración: 64 celdas y fuente `.pxo` de tres capas; propuesta de 32×32 conservada como histórico no elegido. Fuentes y PNG de atlas originales intactos.
- Atlas 16×16 copiado exactamente e integrado como `TileSet` en `animaciones/assets/ferruna_terreno/`. Escena técnica `scenes/terreno_ferruna.tscn`, **T** desde la galería, **G** para regresar; no añade páginas a las 32 existentes.
- Composición a 320×180, referencias canónicas a 1×, catálogo y sonda física de 8×12. **397 comprobaciones**, regresión del banco, capturas y entradas simuladas en Godot 4.7.2. Colisiones técnicas: roca/base 16×16, pasarela 16×8, cubierta elevador 16×10; decoración sin colisión. Cubiertas sólidas por ambos lados solo para esta prueba.
- No hay controlador de Nico, IA, combate ni ascensor móvil. La escena no cierra hitboxes ni reglas de plataformas del gameplay. Fondo de mina por capas y primera sala pendientes. Resolución interna definitiva y mapeo de controles siguen abiertos. Ver `docs/niveles/nivel-1.md`, sección 14.

### 3.14 Fondos de Ferruna — A mina / B depósito aprobados e integrados (2026-10-29)

- `art/ferruna/fondos/`: **A caverna mineral / B mina industrial**, dos `.pxo` de cinco capas 640×180, diez PNG independientes y dos composites; muestras a 320×180 con terreno/personajes canónicos, sin cambiar recursos previos.
- Capas: atmósfera, caverna lejana, industria intermedia, cristales/halo y marco opcional. Halo con alfa por bandas intencional, sin blur; marco totalmente transparente en y24…167. Cinco fuentes reabiertas y 15 PNG reexportados idénticos, tamaños, alfa, repetición y referencias verificados.
- **El propietario aprobó ambas: A para mina, B para depósito.** Diez capas copiadas exactamente a `animaciones/assets/ferruna_fondos/` y cinco planos Parallax2D en la escena técnica de terreno existente, sin añadir páginas a la galería.
- **D** alterna zonas; **P** mueve/pausa parallax (apagado por defecto), **F** marco, **B** fondo/neutro, **N** siete grupos de poses. Desplazamientos enteros; luces acompañan a su soporte (A roca, B industria). Marco encima de actores y debajo del HUD. Los GIF artísticos siguen siendo simulaciones, no capturas de Godot.
- **2.185 comprobaciones de fondos + 397 de terreno**, regresión del banco, catorce capturas de contraste y entradas simuladas en Godot 4.7.2. Viewport idéntico tras vuelta común de parallax; fuentes y PNG de producción intactos. No hay Camera2D de gameplay: movimiento técnico de fondo, no recorrido ni cámara jugable.
- Siguiente paso: primera sala de movimiento/combate e interacción sencilla. No hay aún controlador de Nico, IA, combate, diálogos ni ascensor móvil. Ver `docs/niveles/nivel-1.md`, sección 16.

### 3.15 Recorrido de Ferruna — bosquejo y primera sala experimental (2026-10-29)

- `docs/niveles/ferruna-recorrido.md`: bosquejo provisional de mina → ascensor → depósito → arena. **Solo S1 está construida**, no se producen mapas completos de S2–S4 antes de probar combate en la primera sala.
- `animaciones/scenes/ferruna_sala_01.tscn`: sala de 800×180 con TileMapLayer nativo editable, escalón 16px, pasarela 32px y desnivel seguro 16px. **L** desde galería, Esc/G para regresar; T y las 32 páginas permanecen intactas.
- Nico reutiliza sus animaciones canónicas: caminar/correr/saltar, orientación y fases de salto/aterrizaje. **Controles provisionales:** A/D/flechas, Shift correr, Espacio salto, E panel y R reinicio. Cuerpo provisional 14×40 anclado a pies, separado del arma; no hurtbox. Velocidades 64/112px/s, impulso 200 y gravedad 500; no fijan el feel ni mapeo final.
- Camera2D real redondeada, límites 800×180 y fondo A ligado a avance real. Panel/compuerta funcionales, recuperación de caída al apoyo x512 y salida solo de sala; no completa contrato. No hay persistencia ni managers globales.
- **33 comprobaciones** con recorrido de teclado completo, capturas e inputs MCP en Godot 4.7.2; regresiones de terreno/fondos/galería sin fallos. Fuentes artísticas intactas. La receta `tools/construir_sala_01.gd` sobrescribe solo esa escena al regenerar; revisar antes cualquier edición manual del mapa.
- **Pendientes:** revisión humana del control, ataque/esquiva/salud, primer guardia y combate, Dorna/diálogos y construcción real de ascensor/depósito/arena. No declarar Ferruna ni toda la mina completos por esta sala. Siguiente paso: validar control e incorporar primer guardia antes de extender.

### 3.16 S1 — primer combate experimental

- El propietario confirmó que validó el movimiento de S1. Se conservan sus parámetros; controles definitivos y resolución final siguen abiertos.
- Un guardia patrulla el tramo seguro y usa anticipación, estocada, recuperación, daño y desarme no letal. Nico tiene disparo de prueba con **J**, esquiva terrestre con **K**, tres puntos de salud y reintento con **R**. El guardia resiste tres disparos. El panel no exige derrotarlo.
- Disparo instantáneo con trazo temporal y alcance limitado; no es proyectil físico. Duraciones, alcance, invulnerabilidad, IA y balance son provisionales. No hay autómata, jefe, diálogos ni contrato completo. La revisión humana del combate queda pendiente.
- Pruebas de combate y regresión documentadas en `docs/niveles/ferruna-recorrido.md`. No regenerar la sala sin revisar la receta existente.

### 3.17 Carrera de Nico y caída del guardia revisadas

- El propietario aprobó ambas revisiones en `art/revisiones_combate/`. Sustituyen los recursos canónicos: carrera de Nico 8 frames a 14 FPS con zancada trasera más baja y desarme/caída no letal del guardia 8 frames a 8 FPS con ojo cerrado.
- Fuentes `.pxo`, PNG, atlas y previews actualizados en `art/nico/v2/gameplay/` y `art/ferruna/guardia/`; integrados en el banco y la S1 actual. La galería suma **43 animaciones y 191 frames**; guardia **32 frames**. El historial de Git conserva los originales.
- Caída `LOOP_NONE` con pose final persistente; movimiento y reglas de combate sin cambios. Falta la valoración del propietario dentro del gameplay. Ver `docs/niveles/ferruna-recorrido.md`.

### 3.18 Controles de S1 revisados

- Por petición del propietario, en S1 **J salta, K dispara y L mantenida agacha**. Sin dirección el agachado no desplaza; con A/D o flechas se desplaza a 48px/s. Shift sigue para correr, E panel y R reinicio. Espacio ya no salta en S1, pero conserva su uso en galería y sonda técnica.
- La protección anterior dura 0,32s al pulsar L en suelo y no se prolonga al mantenerla; colisión física aún no se reduce, y no se dispara ni salta con L mantenida. Control y reglas siguen sujetos a revisión de gameplay. Pruebas de recorrido, combate e inputs reales simulados en `docs/niveles/ferruna-recorrido.md`.

### 3.19 Primera escena S1 aprobada

- El propietario aprobó la primera escena S1 como base suficientemente sólida para continuar, tras revisar movimiento, combate, animaciones y controles. La aprobación no declara terminado Ferruna ni implica que Dorna, los diálogos o las reglas pendientes estén implementados.
- Siguiente incremento según `docs/niveles/ferruna-recorrido.md`: S2 con conexión desde S1, ascensor/plataformas funcionales y salida hacia el depósito; probar primero la plataforma móvil antes de añadir encuentros. S3 y S4 siguen siendo bosquejos.

### 3.20 S2 — ascensor construido y conectado

- `animaciones/scenes/ferruna_sala_02.tscn`: sala 320×352 con dos rellanos y plataforma física móvil de 64px; E a bordo mueve, E en el rellano llama, R reinicia. Cámara vertical; sin enemigos ni escena S3. Salida superior de prueba no completa el contrato.
- S1 → S2 y regreso por izquierda funcionan; se conservan salud, compuerta y estado del guardia mediante estado temporal, sin guardado de campaña. Ascensor vuelve a su posición inicial al reentrar. Caída recupera el apoyo inferior conservando salud.
- **28 comprobaciones S2, 34 S1 y 22 de combate**, regresión del banco, capturas e inputs MCP en Godot 4.7.2. Salto y aterrizaje sobre la plataforma móvil, llamadas desde ambos pisos y reinicio en movimiento verificados. Revisión humana de sensación y velocidad pendiente. Ver `docs/niveles/ferruna-recorrido.md`, sección 8. La receta `tools/construir_sala_02.gd` sobrescribe la escena al regenerar.

### 3.21 S2 aprobada y S3 construida

- El propietario aprobó S2 y la sensación del ascensor. Se construyó `animaciones/scenes/ferruna_sala_03.tscn`: depósito de 640×180 con fondo B, raíles, escalón/pasarela, cargamento examinable y un autómata funcional que patrulla, anuncia ataque, usa la pinza, recibe daño y se desactiva.
- S2 conecta con S3 y el retorno deja a Nico y al ascensor en el rellano superior. Salud y estados del guardia/autómata se mantienen durante la ida/vuelta S1–S2–S3, sin persistencia de campaña. La salida derecha de S3 es antesala de prueba; no existe S4 ni se completa el contrato.
- **23 comprobaciones S3**, 28 S2, 34 S1 y 22 de combate; revisión visual y entradas simuladas en Godot 4.7.2. Alcances/balance provisionales y revisión humana de S3 pendiente. Ver `docs/niveles/ferruna-recorrido.md`, sección 9; la receta `tools/construir_sala_03.gd` sobrescribe la escena al regenerar.

### 3.22 S3 aprobada

- El propietario aprobó S3 y el encuentro con el autómata. La siguiente zona prevista es S4: arena de Brakk y su perforadora, conectada con S3. Los patrones y la resolución del contrato deben implementarse y probarse; la aprobación de S3 no completa Ferruna.

### 3.23 S4 — arena y combate de perforadora

- `animaciones/scenes/ferruna_sala_04.tscn`: arena de 320×180 conectada bidireccionalmente con S3. Perforadora con embestida anunciada y taladro frontal alternos, recuperación y núcleo vulnerable por detrás; 5 impactos la desactivan. La salud de Nico y el estado del jefe se conservan temporalmente al regresar. R reinicia el encuentro.
- **29 comprobaciones de S4**, partida completa por teclado, pruebas de transiciones y regresiones de S1–S3, combate y galería; capturas e inputs MCP en Godot 4.7.2. Ciertas pruebas aisladas e inspecciones preparan posiciones. Sin cambio de recursos artísticos aprobados.
- **Pendiente aprobación humana del combate.** El chasis no bloquea físicamente a Nico; solo los ataques activos dañan. La desactivación no implementa captura de Brakk, recuperación de núcleos ni contrato completo. Valores y hitboxes provisionales. Detalles en `docs/niveles/ferruna-recorrido.md`, sección 10; receta `tools/construir_sala_04.gd` sobrescribe la escena al regenerar.

### 3.24 Resolución terrestre de Ferruna

- El propietario aceptó el combate de S4 como primer diseño y pidió continuar; **la falta de colisión sólida del chasis sigue pendiente de corrección**, no aprobada como comportamiento definitivo.
- Al terminar la desactivación aparece Brakk; **E** cerca ejecuta su rendición aprobada. Tras capturarlo, **E** en el cargamento de S3 recupera los núcleos y marca `contract_complete` en el estado temporal entre escenas. Sin ambas condiciones no se resuelve. El cargamento desaparece visualmente y la resolución sobrevive al recorrido S1–S4; no hay guardado de campaña.
- **20 comprobaciones de resolución**, combate S4 (29), S3 (23), S2 (28), S1 (34), combate S1 (22), sync de arte, capturas e inputs MCP en Godot 4.7.2. La prueba de combate/captura/recogida usa teclado tras preparar el acceso inicial a S3; algunas comprobaciones de propagación preparan posiciones. **R en S4 reinicia al jefe y borra captura/cargamento/resolución.**
- **No se implementaron salida a la Oficina, pago/deuda, Dorna ni hub/viaje.** La resolución terrestre no equivale al vertical completo; falta valoración humana y corregir la colisión del jefe. Ver `docs/niveles/ferruna-recorrido.md`, sección 11.

### 3.25 Cierre de sesión — próxima sesión

- El propietario indicó que **la próxima sesión comenzará revisando y validando personalmente la versión actual**, antes de iniciar nuevas funcionalidades. La captura de Brakk y la recuperación de núcleos de §3.24 aún no tienen su aprobación.
- Para revisar: ejecutar `godot --path animaciones --scene res://scenes/ferruna_sala_04.tscn`, desactivar la perforadora, pulsar E junto a Brakk, volver a S3 por la izquierda y pulsar E junto al cargamento. También puede iniciar en la galería y recorrer S1–S4. Confirmar sensación, claridad de instrucciones, captura y mensaje de resolución.
- El combate se aceptó solo como primer diseño; la **colisión sólida del chasis sigue pendiente**. No hay todavía retorno a la Oficina, pago/deuda, Dorna, hub ni viaje; `contract_complete` es temporal, no guardado de campaña. Esperar el resultado de la revisión antes de elegir el siguiente incremento.

### 3.26 Vertical inicial de Ferruna — revisión integral pendiente

- El propietario aceptó captura y cargamento como primera versión inicial y autorizó implementar sin revisiones intermedias: chasis sólido, Dorna/diálogos, Oficina, viaje y cobro. **La nueva versión completa aún no tiene su aprobación visual ni de jugabilidad.**
- El chasis usa colisión 48×24, saltarlo permite alcanzar el núcleo; los ataques siguen siendo los que causan daño. Test S4: 30 comprobaciones, incluida victoria con teclado. La resolución terrestre conserva sus 20 comprobaciones, ahora saltando la máquina.
- Dorna está en S1 y ofrece diálogo con E. Al recuperar cargamento y capturar a Brakk, regresar por S2 a S1 y hablar con ella inicia el viaje de vuelta. El estado es temporal; R en S4 continúa reiniciando la resolución.
- **H desde la galería** abre `scenes/oficina.tscn`: Mara entrega el contrato; Ena, Rusk y Bixo tienen líneas breves; la nave sale tras aceptarlo. Viaje arcade de 14s con WASD/flechas, obstáculos, 3 impactos y reintento automático. En el regreso Mara muestra pago de 1.000 créditos y cargo de 970. El diseño de Oficina, estrellas y obstáculos es **geométrico provisional**, no arte aprobado; usa sprites existentes y no modifica fuentes artísticas. El pago es presentación narrativa, no economía persistente.
- Tests: Dorna, viaje (5), transiciones del vertical (10, con posiciones y tiempos preparados), S1 (34), S2 (28), S3 (23), combate S1 (22), S4 (30), resolución (20) y banco (43 animaciones). Vuelo completo probado sin adelantar reloj; la prueba de resolución prueba combate/captura/recogida con teclado después de preparar acceso a S3. No afirmar una partida completa sin preparación de principio a fin. MCP: capturas de Oficina/viaje y controles simulados; sin errores en la última ejecución.
- Pendientes: revisión integral humana, pulir combate y animación/presentación de Brakk capturado, arte de hub/viaje, sonido, persistencia y exportación. Valores/controles y resolución interna siguen provisionales. La versión no implementa los otros nueve contratos.

### 3.27 Primera revisión de pulido — pendiente de evaluación

- El propietario completó y **aprobó el vertical inicial** de §3.26 y pidió pulir combate, captura, Oficina y viaje. Las mejoras de esta sección están implementadas y probadas, **pero aún no han sido evaluadas por él**.
- Oficina expandida a 768×180, con cámara y tres sectores (contratos, comunicaciones y hangar), interacciones por proximidad y NPC separados. `art/oficina/oficina_ogrc.pxo` contiene tres capas editables; PNG en esa carpeta y copia idéntica en `animaciones/assets/oficina/`. Es una propuesta de arte de producción, no declarada aprobada. Banco y acceso H preservados.
- `art/espacio/restos_orbitales.pxo` y PNG: atlas de cuatro minerales 24×24, tres capas editables; copia idéntica en `animaciones/assets/espacio/`. Siete obstáculos de viaje avanzan a **145px/s**, antes 65; mantienen 14s, tres impactos y reinicio. Es posible pasar por la ruta superior. Arte pendiente de revisión humana.
- Los disparos instantáneos usan raycast contra el terreno/compuertas y el trazo se corta en el mismo punto; no se han convertido en proyectiles. El jefe muestra destello al recibir impacto; recuperación 0,65s (antes 0,5), exposición conservada en 2,8s. Las hitboxes y el equilibrio siguen sujetos a sensación humana; el agachado aún no reduce la colisión física.
- Brakk y Nico intercambian dos frases tras interactuar; la animación de rendición aprobada se reproduce **después** del diálogo para que no quede oculta. Un indicador de detenido y una baliza/campo de contención visual persisten al regresar. Fuente editable de tres capas y PNG en `art/brakk/animaciones/baliza_captura.*`; copia en Godot. No se redibujó el personaje ni se agregó escolta jugable.
- Pixelorama reabrió ambos `.pxo` con tres capas, reexportó PNG idénticos y coinciden con los assets Godot. Godot 4.7.2: S1 34, S2 28, S3 23, S4 30, combate S1 23, resolución 23, Oficina 5, viaje 6, transiciones vertical 10; sin fallos. Prueba de Oficina recorre con teclado; viaje completo sin adelantar tiempo con posición segura preparada; transiciones preparadas, no una partida completa de principio a fin. MCP: capturas de Oficina, viaje y diálogo de captura (posiciones de captura preparadas); sin errores finales.
- Siguen pendientes revisión humana de este bloque, audio, persistencia y exportación. No declarar calidad final hasta su valoración.

### 3.28 Miradas, encuentros y entrada inicial

- Tras probar la revisión anterior, el propietario pidió personajes que miren a Nico, encuentros más exigentes y una pantalla inicial simple, sin intro narrativa. Este bloque está implementado y **pendiente de su valoración**.
- Mara, Ena, Rusk, Bixo, Dorna y Brakk miran hacia el lado donde está Nico al interactuar; Nico también se orienta hacia el interlocutor. Se usa el reflejo horizontal del sprite aprobado, **sin crear ni modificar archivos de arte**; Brakk conserva la pose de rendición.
- Guardia y autómata detectan y persiguen dentro de una zona acotada, anuncian ataque y solo reciben daño en recuperación. Al impactar vuelven a cubrirse: hay que provocar otra apertura. Barra azul = protegido; dorada = vulnerable. La estocada/pinza avanzan durante el ataque, pero su ventana de daño es acotada para permitir esquivar. Ambos siguen con tres impactos y derrota no letal. El HUD explica la regla; valores sujetos a revisión de gameplay.
- Perforadora conserva dos patrones y cinco impactos, pero acepta **máximo dos impactos por exposición**; tras ellos el indicador vuelve a azul y hay que esquivar de nuevo. La victoria requiere al menos tres aperturas, disparando siempre al núcleo posterior. Se preservan colisión, captura y estado temporal.
- `scenes/entrada.tscn` es ahora escena principal: Comenzar abre Oficina; Galería conserva el banco; Salir cierra. Botones accesibles por flechas/Enter y ratón; no hay intro. Abrir `godot --path animaciones`; acceso directo a las escenas anteriores intacto.
- Godot 4.7.2: S1 34, S2 28, S3 24, S4 32, combate S1 24, resolución 23, encuentros 22, transiciones vertical 10, miradas 10 y entrada sin fallos; banco de 43 animaciones/191 frames sin cambios. Combates de guardia/autómata probados con teclado después de preparar posiciones iniciales; jefe completo con teclado sin recolocar en S4; resolución prepara entrada inicial S3. Transiciones del vertical preparadas, no afirmar partida completa sin preparación. Revisión MCP de menú y guardia; posiciones de guardia preparadas para inspección. Audio, guardado y exportación siguen pendientes.

### 3.29 Controles, llegada y diálogos revisados

- El propietario indicó que guardia, autómata y menú se sienten mejor; pidió controles más cómodos, aterrizaje, espacio más elaborado y diálogos más naturales. Este nuevo bloque está **pendiente de su revisión**.
- Gameplay: **flechas** para movimiento terrestre y nave; **W** salto, **S** agacharse/protección breve, **A** disparo, **D mantenida** correr, **E** interacción; R reinicia. D se asignó a carrera porque el propietario no especificó su función. J/K/L y Shift ya no ejecutan acciones de gameplay; galería/sonda conservan atajos propios. No se alteró la mecánica de agachado ni la colisión corporal.
- `art/espacio/orbita_ferruna.*`: panorama 640×180 de tres capas Pixelorama, nebulosa, estrellas y planeta, con parallax de desplazamiento. `art/espacio/aterrizaje_ferruna.*`: 320×180, tres capas, exterior minero y plataforma. PNG copiados a `animaciones/assets/espacio/`; fuentes reabiertas y reexportadas idénticas. Arte nuevo pendiente de aprobación humana.
- Tras el viaje de ida, `scenes/aterrizaje_ferruna.tscn` muestra durante 5s el descenso de la nave existente en Godot (animación de vuelo, desplazamiento y polvo); al tocar la plataforma cambia al estático aprobado sin estelas y funde a S1. No es una nueva animación `.pxo` de la nave ni gameplay de aterrizaje. Estado del contrato conservado. Regreso sigue directo a la Oficina. `art/cuota37/cuota37_static.png` se copió sin cambios.
- Diálogos de Mara, Nico, Bixo, Ena, Rusk, Dorna, Brakk y banco reescritos manteniendo objetivos, pago y número de intervenciones; se corrigió un redraw fuera de rango al cerrar rápidamente. Sin reescribir `History.md` ni cambiar canon.
- Pruebas Godot 4.7.2: controles 6, S1 34, S2 28, S3 24, S4 32, encuentros 22, resolución 23, viaje 8, aterrizaje 5, vertical 11, diálogos 62, miradas 10 y menú sin fallos. Viaje y aterrizaje completos probados sin adelantar tiempo (ruta segura del vuelo preparada); vertical adelanta transiciones, encuentros preparan posición inicial. Pruebas históricas de salas traducen sus antiguas constantes mediante `tests/controles_prueba.gd` y emiten eventos del mapa vigente; `validar_controles_nuevos.gd` prueba directamente las teclas. No se afirma partida integral sin preparación. MCP inspeccionó la nave descendiendo, espacio y diálogo real de Mara; sin errores finales.
- El aterrizaje, controles, arte y diálogos nuevos requieren valoración del propietario. Audio, guardado, exportación y colisión física reducida al agacharse siguen pendientes.

### 3.30 Escala de nave, regreso y controles revisados

- Por petición del propietario: flechas izquierda/derecha mueven a Nico; **arriba salta, abajo agacha/protege brevemente, A dispara, S mantenida corre y D interactúa/avanza diálogos**. Enter sigue avanzando diálogos y R reinicia; E y W ya no realizan sus funciones anteriores. La nave se controla con las cuatro flechas. Galería/sonda conservan controles propios. HUD y ayudas actualizados.
- Solo en Oficina, la nave usa el sprite existente escalado a **3×**, anclado al suelo; no se redibujó. En vuelo y aterrizaje permanece a **1×**. Escala y composición esperan revisión del propietario.
- El regreso sitúa la nave a la derecha y la refleja para mirar a la izquierda; obstáculos y estrellas cercanas avanzan de izquierda a derecha y el planeta se aleja hacia la derecha. El anclaje cambia de `(-40,-16)` a `(-24,-16)` por el margen asimétrico del atlas. El reflejo también invierte visualmente el número 37; no se alteró el arte original. Ida y llegada conservan sentido y escala previos.
- Godot 4.7.2: controles 11, S1 34, S2 28, S3 24, S4 32, encuentros 22, resolución 23, diálogos 62, miradas 10, Oficina 6, vuelo de ida 9, regreso 8, aterrizaje 6 y vertical 11 sin fallos. Se verifican explícitamente D/E, reinicio y colisiones de regreso, y escalas. Viajes completos con ruta segura preparada; vertical con transiciones preparadas y combates desde posiciones preparadas donde corresponde: **no se afirma partida completa sin preparación**. MCP inspeccionó hangar a 3× y regreso espejado, sin errores finales. Nuevos cambios pendientes de valoración humana.

### 3.31 Hangar animado, orientación y tamaño del autómata

- La Oficina conecta a una maniobra automática de **despegue de 5s** antes del viaje; al regresar, otra de **aterrizaje de 5s** precede la Oficina. `scenes/hangar_transicion.tscn` y su script reutilizan el fondo, a Bixo y los sprites aprobados de La Cuota 37, a 3×; movimiento y polvo se animan en Godot, con fundidos. El casco estático aprobado se muestra sin estelas mientras la nave está aparcada; no se produjeron ni alteraron fuentes `.pxo` de la nave. Estado del contrato se conserva en ambos sentidos.
- Las seis transiciones S1↔S2↔S3↔S4 copian en el estado temporal la orientación `player_facing_left`; se restaura al crear a Nico, incluso antes de moverlo. No es guardado persistente ni cambia la orientación al interactuar con un personaje.
- Autómata del depósito escalado **1,25× visualmente** desde el anclaje original `(-24,-39)` y con barra elevada; se preservan recursos, alcance, reglas y salud, sin cambiar el banco de revisión. Escala fraccionaria con filtro nearest: puede producir píxeles de ancho desigual, pendiente de valoración humana.
- Godot 4.7.2: hangar 8, orientación de las seis transiciones 12, controles 11, S1 34, S2 28, S3 25, S4 32, resolución 23, encuentros 22, vertical 13, viajes ida/regreso 9/9, llegada a Ferruna 6 y Oficina 7, cero fallos. Maniobras completas sin adelantar reloj; test de orientación prepara cada salida y simula flechas; vertical adelanta transiciones, encuentros preparan posición. MCP revisó despegue, aterrizaje y autómata (posición de inspección preparada) sin errores finales. No se afirma partida completa sin preparación.
- Pendiente revisión humana de duración/claridad de maniobras, escala y orientación. Audio, guardado de campaña y exportación siguen pendientes.

## 4. Dirección artística si fase 0 pasa

- Dirección: retro 2D panorámico, sprites nítidos, siluetas claras, animaciones pequeñas pero cuidadas y sensación ágil. No replicar restricciones técnicas de teléfonos Java antiguos.
- Mantener guía de escala/paleta ligera, no una biblia visual extensa. Para **Ferruna**: ambiente subterráneo de fantasía industrial en hierro/bronce y cristales de luz; su identidad exacta proviene de `History.md`.
- **Personajes y animaciones:** preferir producción editable mediante Pixelorama-MCP si demuestra calidad; usar alternativas aprobadas por el propietario si falla.
- **Mapas y entornos:** combinar TileMap/TileSet de Godot, assets con licencia compatible, generación de tiles o fondos con IA y composición por capas. Godot es la fuente del nivel y las colisiones; una ilustración de fondo no reemplaza un mapa jugable.
- **Efectos:** partículas, luces, sacudida de cámara y sonidos livianos dentro del motor, sin sobrecargar la estética.
- Mantener un registro mínimo de origen/licencias para recursos externos. No usar sprites de juegos comerciales ni assets sin permiso.
- **No construir PixelQuest Editor ahora**; solo reconsiderarlo como proyecto separado si tras trabajar se descubre una necesidad real.

## 5. Primer vertical jugable, únicamente después de la aprobación artística

**Objetivo observable:** desde el pequeño hub, aceptar el primer contrato, salir en una nave durante una secuencia corta, entrar a **Ferruna**, recorrer una sección de plataformas con enemigos, enfrentarse al jefe, resolver el contrato, regresar y ver el pago/deuda reflejados en una conversación o UI sencilla.

- Un solo nivel completo antes de duplicar sistemas para otros mundos.
- Reutilizar escenas Godot, recursos (`Resource`) o datos simples para configuración de contratos y diálogos cuando ahorren trabajo real. No escribir una arquitectura de campañas universal.
- Combate con controles responsivos: caminar/correr, salto, ataque, esquiva, puntos de vida y un tipo de enemigo primero. Añadir variedad solo cuando el bucle básico sea divertido.
- Nave con movimiento arcade y un incidente breve (por ejemplo, asteroides), sin exigir un sistema espacial complejo.
- Jefe de Ferruna con uno o dos patrones claros; reglas y telegráficos legibles. Evitar efectos gráficos intensos que oculten hitboxes.
- Hub compacto con pocas interacciones y diálogos, fiel a `History.md`.
- Interfaces: legibles a resolución interna; subtítulos/cajas de diálogo simples y controles documentados.
- Cuando un recurso artístico aún no esté terminado, usar temporales **solo dentro de una fase cuya viabilidad artística ya fue aprobada**, con tareas claras para sustituirlos.

## 6. Estructura y sistemas mínimos de Godot

- Godot 4 + GDScript, nodos/escenas habituales: `CharacterBody2D`, `TileMapLayer`/TileSet compatibles con versión, `AnimationPlayer`/`AnimatedSprite2D`, cámara y UI `Control`, según haga falta.
- Separar escenas solo por responsabilidades reales: hub, viaje, nivel, personaje, enemigo, jefe e interfaz. Evitar decenas de managers, singletons y plugins antes del primer vertical.
- Recursos compartidos mínimos para salud, daños, diálogos y progreso, sin crafting, árbol de habilidades, inventario profundo, MMO ni backend externo.
- Persistencia de progreso puede esperar; si es imprescindible, guardar la última misión completada y ajustes sencillos. No construir un sistema de cuentas.
- Revisar que el juego se ejecute realmente en el Godot instalado; pruebas automatizadas donde sean útiles, pero **también probar jugabilidad visual y entradas reales** mediante herramientas disponibles.
- No asumir que el MCP de Godot puede comprobar por sí mismo la sensación del control o la calidad artística. Revisar visualmente/correr el juego.

## 7. Plan acotado, sin ceremonias

**Hito 0 (obligatorio): COMPLETADO — ver §3.5.** Integración Pixelorama-MCP, pruebas de prop/personaje/animación, preview y exportación; decisión **CONTINUAR**.

**Si se aprueba continuar:**

1. ~~Nico gameplay~~ — cerrado: siete animaciones aprobadas e integradas.
2. ~~Animaciones de enemigos de Ferruna~~ — guardia y autómata aprobados e integrados; IA y combate pendientes.
3. ~~Terreno, fondos, primera sala corta e interacción básica~~ — S1 recorrible con panel/compuerta (§3.13–3.15); todavía sin combate ni validación humana del control.
4. **Ajustar movimiento y añadir primer guardia/combate terrestre en esa sala**, antes de extender al ascensor y al resto de zonas.
5. Enemigo/jefe, escenario y resultado del contrato.
6. Hub mínimo, diálogos y transiciones de misión.
7. Nave arcade breve y ciclo de ida/regreso.
8. Pulido de ritmo, sonido, UI, visuales y demostración ejecutable.

La meta de los **tres días** es un primer vertical jugable, no diez niveles ni arte completo. Este calendario es una prioridad de alcance, **no garantía** de plazo.

## 8. Reglas para agentes

- **No implementar el videojuego antes de superar la puerta artística.** El primer trabajo autorizado es evaluar Pixelorama-MCP con evidencias visuales y recursos editables.
- Investigar e instalar herramientas externas solo en el alcance mínimo necesario; preguntar antes de pasos que requieran compras/licencias o cambios sustanciales al entorno.
- Inspeccionar archivos y repositorio antes de escribir; nunca borrar trabajo existente.
- Para cada tarea: breve objetivo → implementación o experimento → prueba real → comunicar resultado. Evitar cadenas extensas de brainstorming, UX architecture, visual design y SDD para tareas pequeñas.
- Tras fase 0, trabajar por verticales jugables, no por paquetes de sistemas vacíos.
- No confundir recursos generados automáticamente con arte de calidad aprobada. Pedir decisión cuando la viabilidad o dirección artística cambia.
- Informar qué funciona, cómo reproducir, qué archivos se generaron, problemas conocidos y siguiente paso mínimo.
- No afirmar que está listo un nivel sin probar movimiento, colisiones, combate, transición y finalización dentro de Godot.

## 9. Decisiones aplazadas

- ~~Aspecto visual final del protagonista, paleta exacta, tamaño de sprites, herramienta definitiva de producción~~ **RESUELTO en Fase 0 (2026-10-15):** personaje **32×48**, paleta de Nico fijada, herramienta de producción **Pixelorama-MCP**, estilo con **outline 1px y luz desde arriba-izquierda**. El **número de frames** sigue abierto por animación concreta (idle 4, walk 8 de partida).
- ~~Diseño visual de Nico~~ **RESUELTO (2026-10-20):** **Nico V2** aprobado como reemplazo definitivo, con siete animaciones integradas en Godot.
- **Rejilla de tiles de Ferruna: RESUELTA (2026-10-29), 16×16.** Atlas elegido integrado y probado en escena técnica, sin fijar aún geometría del nivel ni reglas de plataformas.
- Mapeo definitivo de controles, resolución interna final, assets de música/sonido y exportador Windows.
- Si La Cuota 37 tendrá vista propia a escala de hangar o reutiliza el sprite arcade de 48×32.
- Implementación detallada de los niveles 2–10, eventos alternativos de viaje, progresión y final jugable.
- Nombre definitivo de los personajes propuestos en `History.md`, sujeto a revisión del propietario.

---

**Principio rector:** **primero comprobar que los agentes pueden crear arte original, editable y animable con herramientas reales; solo entonces construir Ferruna**. Si la calidad requiere dibujo manual intensivo y los fallbacks no lo resuelven, pausar sin culpa. El objetivo es hacer un juego compacto, divertido y visualmente coherente, no fabricar herramientas previas ni sacrificar tres días persiguiendo una posibilidad artística no validada.

## Política de desarrollo pragmático

- Por defecto, implementar directamente las tareas pequeñas y bien definidas.
- Utilizar especificación ligera cuando existan reglas o criterios ambiguos; aplicar TDD cuando sea importante verificar invariantes, estados y casos límite.
- Reservar SDD estructurado para decisiones arquitectónicas, integraciones complejas y cambios difíciles de revertir.
- No exigir aprobación intermedia entre especificar e implementar salvo que exista una decisión material pendiente.
- Priorizar ciclos cortos con código funcionando, pruebas pertinentes y resultados observables.

### Configuración estándar de desarrollo

- Opencode construye la mayoría de las funcionalidades.
- Codex interviene en problemas que requieren mayor razonamiento.
- TDD protege las reglas críticas.
- Mini-SDD aclara las funcionalidades de complejidad media.
- SDD estructurado se utiliza excepcionalmente.
- Los spikes resuelven incertidumbres técnicas antes de comprometer arquitectura.

## Commit

- Por indicación del propietario, **realizar un commit al terminar cada cambio autocontenido**, tras probarlo; no acumular tareas distintas sin commitear. Guardar también recursos editables, exports y documentación pertinente. Esto no autoriza hacer push sin solicitud.
- Commits pequeños, descriptivos y autocontenidos; no mezclar cambios de distintas tareas.
- Estilo: "ft: add feature X", "fix: correct validation Y", "refactor: improve Z", "test: add unit tests for A", "docs: update README with B", "ci: configure GitHub Actions for C".

### Campaña de diez contratos — estado de integración

- `animaciones/scenes/entrada.tscn` inicia apertura en Tierra y Oficina. Los diez destinos de `History.md` están conectados mediante el anfitrión y estado temporal descrito en `animaciones/CAMPANA.md`; no existe guardado persistente. La Oficina restaura la salud entre contratos.
- Ferruna conserva el vertical aprobado; Helíade y Nocturna usan `modulos_orbitas/`, Cineria y Neotera `scripts/cineria_neotera_mvp.gd`, Brevía y Dominio Áureo `misiones_06_07/`, Tierra Silente y Última Brasa `misiones_08_09/`, y Mímesis `mimesis/`. Sus rutas, encuentros y resoluciones son jugables, pero los mundos 2–10 y su arte siguen pendientes de valoración del propietario y no equivalen en profundidad o acabado al vertical aprobado.
- Las pistas de Caldor, Neotera, Lía y Tera se conservan por misión y se comprueban antes de Mímesis. La resolución vuelve a la Oficina para el reconocimiento, recompensa y cierre. Los viajes 2–10 tienen ida; el regreso usa la maniobra de hangar, sin viaje jugable.
- `tests/recorrido_campana_real.gd` recorre apertura, diez contratos, epílogo y menú con teclado, sin preparar posiciones, relojes, salud o señales (`godot --headless --fixed-fps 60 --path animaciones --script res://tests/recorrido_campana_real.gd`). No sustituye la revisión humana de sensación, balance ni calidad artística.
- Pendientes: elevar arte, animación y profundidad de los mundos 2–10 hacia Ferruna; revisar balance y legibilidad en juego; valorar el audio provisional y su mezcla. No hay guardado persistente. No afirmar aprobación artística sin valoración del propietario.
- Incrementos posteriores: recorridos adicionales en Helíade, Cineria, Neotera y Mímesis; rutas y obstáculos recuperables en Brevía, Dominio, Tierra Silente y Última Brasa. Se añadieron fondos y props editables en Pixelorama, ciclos originales y parallax en varios mundos; las fuentes y limitaciones se detallan en los README de los módulos. La salida accidental a la galería durante la campaña se bloquea con aviso. El recorrido global se repitió tras estos cambios con teclado y sin preparación; la aprobación artística y la sensación jugable continúan pendientes.
