# Ferruna — diseños iniciales de objetos V1 aprobados

Conjunto **aprobado por el propietario e integrado en Godot como diseños iniciales, sin medidas finales**. Son diseños de objetos, no objetos jugables ni un mapa. Fuentes nativas `.pxo` con tres capas (`Estructura`, `Cuerpo`, `Detalle`) y exportaciones PNG RGBA en `frames/`.

| Proyecto | Tamaño | Contenido |
|---|---:|---|
| `ferruna_nucleo.pxo` | 16×24 | Cartucho energético industrial; no reemplaza el cristal ornamental de Fase 0. |
| `ferruna_cargamento.pxo` | 48×28 | Dos cartuchos sobre una base de carga. |
| `ferruna_compuerta.pxo` | 48×64 | Cerrada e iluminada en rojo / abierta con hueco transparente y luz teal. |
| `ferruna_panel.pxo` | 16×24 | Panel inactivo / activo; diferencias de color **y forma** en pantalla y botón. |
| `ferruna_acceso.pxo` | 16×24 | Punto de acceso de plataforma, con flecha e indicadores inactivo / activo. |
| `ferruna_ascensor.pxo` | 64×20 | Plataforma industrial vista de perfil. Es una imagen estática, no un ascensor funcional. |
| `ferruna_caja.pxo` | 24×24 | Caja metálica con refuerzos de bronce. |
| `ferruna_tuberia.pxo` | 48×16 | Tramo horizontal con abrazaderas. |
| `ferruna_tuberia_codo.pxo` / `ferruna_tuberia_t.pxo` | 16×16 | Codo y unión en T; los extremos horizontales coinciden con el perfil del tramo. |
| `ferruna_lampara.pxo` | 16×24 | Lámpara de cristal con soporte de bronce. |
| `ferruna_senal.pxo` | 16×20 | Placa minera de advertencia. |
| `ferruna_indicador.pxo` | 12×12 | Indicador propuesto de interacción con puntos; no fija una tecla. |

Las compuertas, paneles y accesos tienen **dos frames de estados estáticos**, no una animación ni una relación funcional entre ellos. Las dimensiones y el módulo de tuberías son medidas de estos objetos, **no fijan la rejilla de tiles de Ferruna**. No hay hitboxes, movimiento de plataforma, iluminación real, detección de interacción, misión, recogida ni inventario.

## Previews

- [Catálogo ampliado 4×](previews/catalogo_4x.png).
- [Muestra de interacciones a 320×180](previews/muestra_interacciones_320x180.png) · [ampliada 3×](previews/muestra_interacciones_3x.png).
- [Muestra de depósito a 320×180](previews/muestra_deposito_320x180.png) · [ampliada 3×](previews/muestra_deposito_3x.png).

Las muestras son **composiciones técnicas de escala**, sobre fondo neutro, con Nico y guardia aprobados. Las líneas no son suelo ni colisiones; no son un nivel ni un fondo de mina. No sustituyen la futura prueba de contraste, composición y jugabilidad real en Godot.

## Verificación y repetibilidad

Los 13 proyectos se reabrieron en Pixelorama; se exportaron los 16 estados y se compararon píxel a píxel con los PNG conservados. `python art/ferruna/objetos/verificar_objetos.py` verifica tamaños, alfa binario, paleta, estados distintos, hueco transparente de la compuerta abierta y coincidencia de los empalmes horizontales de tuberías; regenera el catálogo y las muestras. Esta verificación técnica no prueba las interacciones jugables.

Los 16 PNG se integraron sin modificar en `animaciones/assets/ferruna_objetos/`; `python animaciones/tools/sync_objetos_ferruna.py --check` comprueba copias exactas. Páginas **28–32** de la galería y cinco escenas estáticas independientes, verificadas mediante pruebas headless, capturas y navegación simulada en Godot 4.7.2. Las posiciones y escalas son solo del visor y no establecen medidas de juego.

`generar_objetos.gd` es la receta ejecutada mediante Pixelorama-MCP con `kind`, `layer`, `state`, `width` y `height`; no es código del juego. Se usó arte original del proyecto y no se añadieron assets externos.
