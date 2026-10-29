# Roadmap de personajes — Diez Órbitas

> Inventario de diseño de personajes, criaturas, jefes y vehículos a partir de `History.md`.
> Fuente narrativa: `History.md` (nombres provisionales, editables por el propietario).
> Reglas visuales fijadas en Fase 0 (§3.5 de `AGENTS.md`): pixel art lateral, **outline 1px**, sombreado con **luz desde arriba-izquierda**, humano de referencia **32×48**, fuente `.pxo` + PNG exportado, revisión visual por iteración.

---

## 1. Estado actual

| Personaje | Estado | Arte existente |
|---|---|---|
| **Nico Varela** (protagonista) | ✅ V2 DEFINITIVA E INTEGRADA | `art/nico/v2/`: estático 32×48 y siete animaciones aprobadas en Pixelorama y reproducidas en Godot 4.7.2 dentro de `animaciones/`: idle, caminar, correr, salto, disparo, esquiva y daño. Cuatro páginas dedicadas en la galería compartida y siete escenas individuales. El anterior V3.1 queda como histórico |
| **Brakk Barrena** (enano, N1 Ferruna) | ✅ ESTÁTICO Y ANIMACIONES APROBADOS E INTEGRADOS | `art/brakk/animaciones/`: reposo, conversación y rendición corregida, 12 frames de 28×32; integrados en `animaciones/` con anclaje `(-14,-32)` y páginas 13–14. Sin gameplay implementado |
| **Perforadora blindada** (boss-vehículo N1) | ✅ ESTÁTICO Y ANIMACIONES APROBADOS E INTEGRADOS | `art/brakk/animaciones/`: reposo, funcionamiento, preparación, embestida, recuperación, núcleo vulnerable y desactivación, 29 frames de 96×64; bandas corregidas, anclaje `(-48,-63)` y páginas 15–21. Sin jefe funcional |
| **Guardia contratado** (enemigo básico N1) | ✅ ESTÁTICO Y 7 ANIMACIONES APROBADOS E INTEGRADOS | Estático 32×40 en `art/ferruna/guardia.*`, intacto. `art/ferruna/guardia/`: idle 4f, patrulla 8f, preparación 3f, estocada 4f, recuperación 3f, daño 2f y desarme aprobado 5f; fuentes `.pxo` de dos capas y exports. Celda 80×48 con margen de lanza y anclaje 40,48, sin ampliar al personaje. Integrado y probado en Godot 4.7.2: siete escenas individuales y páginas 5–8 de `animaciones/`. Sin IA ni combate implementados |
| **Autómata de carga modificado** (enemigo N1) | ✅ ESTÁTICO Y 7 ANIMACIONES APROBADOS E INTEGRADOS | Estático aprobado 24×32 en `art/ferruna/automata_carga.*`, intacto. `art/ferruna/automata/`: reposo 4f, desplazamiento 4f, preparación 3f, pinza 5f, recuperación 3f, daño 2f y desactivación 5f; tres capas editables y exports. Celda 48×40 con anclaje 24,39, sin ampliar al robot. Integrado y probado en Godot 4.7.2: siete escenas y páginas 9–12 de `animaciones/`. Sin IA ni combate implementados |
| **Dorna** (capataz enana, N1) | ✅ ANIMACIONES APROBADAS E INTEGRADAS | Estático 28×32 y reposo/gesto en `art/npc_ferruna_hub/dorna/`; página 22 y dos escenas en `animaciones/`. Sin interacción jugable |
| **La Cuota 37** (nave del jugador) | ✅ ANIMACIONES APROBADAS E INTEGRADAS | Estático arcade 48×32 aprobado en `art/cuota37/`. Vuelo e impulso en `art/cuota37/animaciones/`, celda 64×32, anclaje `(-40,-16)` y página 27 en Godot. Impacto aplazado por decisión del propietario; escala de hangar y navegación jugable pendientes |
| **Mara Quill** (operadora de contratos, hub) | ✅ ANIMACIONES APROBADAS E INTEGRADAS | Estático 32×48 y reposo/gesto en `art/npc_ferruna_hub/mara/`; página 23 y dos escenas. Retrato e interacción pendientes |
| **Bixo** (mecánico anfibio, hub) | ✅ ANIMACIONES APROBADAS E INTEGRADAS | Estático 32×40 y reposo/gesto en `art/npc_ferruna_hub/bixo/`; página 24 y dos escenas. Retrato e interacción pendientes |
| **Ena Sol** (analista de comunicaciones, hub) | ✅ ANIMACIONES APROBADAS E INTEGRADAS | Estático 32×48 y reposo/gesto en `art/npc_ferruna_hub/ena/`; página 25 y dos escenas. Retrato e interacción pendientes |
| **Director Rusk / Veyr** (jefe visible, hub) | ✅ VEYR COMO RUSK ANIMADO E INTEGRADO | Estáticos duales aprobados en `art/rusk/`. Reposo y gesto de Veyr como Rusk en `art/npc_ferruna_hub/veyr_rusk/`, página 26 y dos escenas. Sin animación del Rusk auténtico ni forma verdadera de Veyr |

**Resumen:** hay diseño estático aprobado para los once personajes y vehículos de la Fase A, más **43 animaciones** aprobadas e integradas en Godot (188 frames, 27 páginas), incluida La Cuota 37. El resto de la lista sigue sin arte. La derrota de Nico sigue sin definir y no forma parte de los lotes cerrados. La integración en Godot es un **banco visual**, no gameplay implementado: no hay control de personaje ni IA. Existe aparte una escena técnica de terreno 16×16 con colisiones y sonda; no son hitboxes ni gameplay de personajes.

---

## 2. Reglas de escala propuestas

| Tipo de sprite | Tamaño propuesto | Nota |
|---|---|---|
| Humanoide estándar (Nico, hub, criminales) | 32×48 | ya validado |
| Humanoide pequeño/corrido (enanos de Ferruna, niño brevíano) | 28×32 – 32×36 | silueta rechoncha, cabeza grande |
| Enemigo básico / autómata | 24×32 – 32×40 | legible a 1×, paleta reducida |
| Jefe humanoide | 40×56 – 48×64 | imponente sin romper escala |
| Jefe vehículo/máquina (perforadora, exoesqueleto, coloso) | 64×64 – 96×64 | hitbox legible, componentes expuestos |
| Nave (La Cuota 37) | ~48×32 | vista lateral para arcade + hangar |
| Retrato de diálogo | 24×24 – 32×32 | busto con rasgos clave de la paleta del personaje |

Los tamaños se ajustan al validar cada pieza en pantalla a 320×180.

---

## 3. FASE A — Primer vertical (Ferruna + hub + nave) — PRIORIDAD

Necesario para el objetivo observable de AGENTS.md §5.

| # | Personaje | Rol | Mundo | Prioridad | Notas de diseño |
|---|---|---|---|---|---|
| A1 | **Brakk Barrena** | Criminal N1 / jefe final | Ferruna | ✅ Animaciones integradas | Reposo, conversación y rendición aprobados; queda implementar el encuentro y la captura |
| A2 | **Perforadora blindada de Brakk** | Boss-vehículo N1 | Ferruna | ✅ Animaciones integradas | Siete acciones/ciclos aprobados, orugas corregidas; quedan comportamiento, colisiones y vulnerabilidad funcional |
| A3 | **Guardia contratado** | Enemigo básico N1 | Ferruna | ✅ Paquete V1 aprobado e integrado | Estático 32×40 y siete animaciones aprobados (`art/ferruna/guardia/`, 29 frames, celda 80×48, anclaje 40,48). Idle/patrulla/preparación/estocada/recuperación/daño/desarme integrados y probados en `animaciones/`; IA y combate pendientes |
| A4 | **Autómata de carga modificado** | Enemigo básico N1 | Ferruna | ✅ Paquete V1 aprobado e integrado | Estático 24×32 aprobado. Siete animaciones (`art/ferruna/automata/`, 26 frames, celda 48×40, anclaje 24,39): reposo/desplazamiento/preparación/pinza/recuperación/daño/desactivación. Integradas y probadas en `animaciones/`; IA y combate pendientes |
| A5 | **Dorna** | Secundaria N1 (capataz enana) | Ferruna | ✅ Animaciones integradas | Reposo y tablilla aprobados e integrados; interacción pendiente |
| A6 | **La Cuota 37** | Nave del jugador | Hub/viaje | ✅ Animaciones integradas | Vuelo e impulso aprobados y probados en Godot; sin impacto por ahora. Pendientes escala de hangar y nave jugable |
| A7 | **Mara Quill** | Hub — operadora de contratos | Hub | ✅ Animaciones integradas | Reposo y formularios aprobados; retrato e interacción pendientes |
| A8 | **Bixo** | Hub — mecánico anfibio | Hub | ✅ Animaciones integradas | Reposo y herramienta aprobados; retrato e interacción pendientes |
| A9 | **Ena Sol** | Hub — analista | Hub | ✅ Animaciones integradas | Reposo y receptor aprobados; retrato e interacción pendientes |
| A10 | **Director Rusk / Veyr** | Hub — jefe visible | Hub | ✅ Veyr como Rusk integrado | Reposo y ofrecimiento aprobados; forma verdadera y animación del Rusk auténtico fuera del vertical |
| A11 | **Nico — animaciones de gameplay** | Protagonista | — | ✅ Aprobadas e integradas | `art/nico/v2/gameplay/`: correr 8f @14FPS, salto 4f @8FPS, disparo 5f @12FPS, esquiva baja corregida 6f @12FPS y daño 2f @10FPS. Aprobadas en Pixelorama e integradas/probadas en `animaciones/`, sin sistemas de gameplay todavía |

## 4. FASE B — Niveles 2–4

| # | Personaje | Rol | Mundo | Prioridad | Notas de diseño |
|---|---|---|---|---|---|
| B1 | **Talos el Falso Oráculo** | Criminal N2 / jefe | Helíade | 🟠 Baja | Humano vistoso en plataforma + **coloso mecánico** (jefe 64×80, articulaciones expuestas) |
| B2 | **Hoplita autómata** | Enemigo N2 | Helíade | 🟠 Baja | Guardián de mármol/cobre 32×40; lanza mecánica |
| B3 | **Nerea** | Secundaria N2 | Helíade | 🟠 Baja | Sacerdotisa, togas, 32×48 |
| B4 | **Lady Véspera** | Criminal N3 / jefe | Nocturna | 🟠 Baja | Aristócrata nocturniana ágil 32×48; capa, desplazamiento rápido |
| B5 | **Enemigo ágil nocturniano** | Enemigo N3 | Nocturna | 🟠 Baja | Variante rápida del arquetipo básico |
| B6 | **Dr. Rhel** | Secundario N3 | Nocturna | 🟠 Baja | Médico nocturniano civil, no hostil |
| B7 | **Ser Caldor** | Objetivo N4 (manipulado) / boss interrumpido | Cineria | 🟠 Baja | Veterano cansado, espada pesada, armadura de ceniza 40×56 |
| B8 | **Mercenario acorazado** | Enemigo N4 | Cineria | 🟠 Baja | Enemigo lento de gran alcance |
| B9 | **Mensajera de Caldor** | Secundaria N4 | Cineria | 🟠 Baja | Aparición breve |

## 5. FASE C — Niveles 5–7

| # | Personaje | Rol | Mundo | Notas de diseño |
|---|---|---|---|---|
| C1 | **Dra. Keira Vox** | Criminal N5 / jefe | Neotera | Exoesqueleto ligero con patrón de salto; 32×48 a pie + traje |
| C2 | **Omi-4** | Secundario N5 | Neotera | Robot de mantenimiento servicial 24×32 |
| C3 | **Dron de patrulla** | Enemigo N5 | Neotera | Vuelo, telegráfico |
| C4 | **Miro el Contador** | Criminal N6 / jefe | Brevía | Brevíano: humano de vida corta; 32×40, robes de archivero + autómata custodio |
| C5 | **Sela** | Secundaria N6 | Brevía | Anciana de 9 años: adulta pequeña, 28×36 |
| C6 | **Lía Orsen** | Objetivo N7 (manipulado) | Dominio Áureo | Archivista de la resistencia; 32×48 |
| C7 | **Mariscal Hadrik** | Jefe N7 | Dominio Áureo | Comandante con escudo móvil y ráfagas; 40×56, estética totalitaria sin símbolos reales |
| C8 | **Guardia totalitaria** | Enemigo N7 | Dominio Áureo | Variante de paleta/_uniforme del arquetipo básico |
| C9 | **Cámara de vigilancia** | Obstáculo N7 | Dominio Áureo | Enemigo-objeto con cono de alerta |

## 6. FASE D — Niveles 8–10 (final)

| # | Personaje | Rol | Mundo | Notas de diseño |
|---|---|---|---|---|
| D1 | **Vorrek** | Criminal N8 / jefe | Tierra Silente | Alienígena comerciante de guerra + **vehículo de carga blindado** |
| D2 | **Ada** | Secundaria N8 | Tierra Silente | Encargada de refugio humano |
| D3 | **Krann** | Criminal N9 / jefe | Última Brasa | **Robot recolector pesado** (2 piezas expuestas), operador dentro |
| D4 | **Tera** | Secundaria N9 | Última Brasa | Técnica superviviente |
| D5 | **Iril («El Archivista»)** | Secundario N10 | Mímesis | Custodio cambiaformas; diseño sereno, no amenazante |
| D6 | **Veyr — forma verdadera** | Antagonista final N10 | Mímesis | Boss de 2 fases que **reutiliza sprites/retratos de Mara, Bixo y Ena** con alteración sutil; el reto es de dirección, no de producción |
| D7 | **Rusk auténtico** | Rescate final N10 | — | Mismo diseño que A10 sin el "detalle incorrecto" |
| D8 | Mercenarios de la Oficina / guardianes corrompidos | Enemigos N10 | Mímesis | Reutilizar arquetipos con paleta de Mímesis |

## 7. Reutilización deliberada (ahorro de producción)

- **Arquetipos de enemigo** (3–4): básico melee, rápido/ágil, a distancia/torreta, pesado lento. Cada mundo es una **variante de paleta + 1–2 piezas distintas** (yelmo, arma), no un sprite nuevo desde cero.
- **Bosses**: vehículo/máquina (perforadora, coloso, recolector, carga blindada) y humanoide con patrón (Véspera, Caldor, Hadrik, Vox, Veyr). Máximo 2–3 patrones cada uno.
- **Cambiaformas**: Veyr imita usando los retratos ya existentes del hub — no produce arte extra significativo.
- **Retratos de diálogo** 32×32 como piezas independientes y baratas para todo secundario con texto.

## 8. Orden de trabajo (estado real)

1. ~~**Nico gameplay:** correr → salto → ataque → esquiva~~ — **cerrado**, más recibir daño. Falta solo la derrota.
2. ~~**Nave La Cuota 37** (A6)~~ — vuelo e impulso aprobados e integrados; impacto aplazado y navegación jugable pendiente.
3. ~~**Autómata (A4)**~~ — paquete de 7 animaciones **aprobado e integrado**.
4. **Terreno, fondo y objeto de interacción de Ferruna** — terreno **16×16 elegido, aprobado e integrado** en la escena técnica `animaciones/scenes/terreno_ferruna.tscn`, con pruebas de colisiones; alternativa 32×32 histórica. [`art/ferruna/terreno/`](art/ferruna/terreno/README.md). Fondos A/B de cinco capas producidos en Pixelorama, **pendientes de elección/aprobación e integración**: [`art/ferruna/fondos/`](art/ferruna/fondos/README.md). Primera sala pendiente; objetos iniciales aprobados sin medidas definitivas. La sonda de prueba no es un controlador de personaje.
5. ~~**Brakk a pie + perforadora** (A1, A2)~~ — paquete artístico aprobado e integrado; implementación del primer boss pendiente.
6. ~~**Dorna + animaciones del hub** (A5, A7–A10)~~ — aprobadas e integradas en el banco; NPC funcionales pendientes.
7. Fases B–D según avance de niveles; cada nivel nuevo empieza por su criminal/jefe y sus variantes de arquetipo.

El detalle operativo de cada bloque vive en [`docs/niveles/nivel-1.md`](docs/niveles/nivel-1.md).

**Actualización:** Dorna, Mara, Bixo, Ena y Veyr como Rusk tienen reposo y gesto V1 aprobados en [`art/npc_ferruna_hub/`](art/npc_ferruna_hub/README.md) e integrados en `animaciones/`, páginas 22–26. El Rusk auténtico no requiere animación para este vertical.

## 9. Flujo por personaje (el mismo de Fase 0)

1. Definir paleta + silueta (spans por script) → `draw_pixels_fast`.
2. Generar el outline de 1px **recolectando antes de aplicar** (ver `docs/aprendizajes-pixelorama-mcp.md`).
3. `capture_canvas_image{scale:12}` → revisión visual del propietario.
4. 1–2 correcciones → **guardar `.pxo` en `art/<personaje>/`** + exportar PNG y spritesheet.
5. Si tiene animación: un proyecto `.pxo` por acción, frames + `set_fps` + tag por acción, y script `generar_animaciones.gd` en la carpeta del personaje.
6. Verificar exports con el `verificar_previews.py` del personaje y, tras la aprobación, integrar en el proyecto único `animaciones/` con su propio `tools/sync_*.py`.

**Criterio de confirmado:** sprite legible a 1× en 320×180, silueta reconocible, `.pxo` + PNG guardados, y aprobación visual del propietario.
