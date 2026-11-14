# Mímesis — MVP aislado

Entrada: `godot --path animaciones --scene res://mimesis/mimesis.tscn`. No altera la escena principal ni el estado global. La escena también se puede instanciar como `PackedScene`: supone que Nico trae el lector de Neotera y conoce las pistas anteriores. No comprueba progreso previo.

Controles: flechas izquierda/derecha, arriba salto, S correr, A disparar, D interactuar/avanzar (Enter también avanza), R reiniciar toda la escena. Derrota al mercenario del sendero y al guardián de ruinas; avanza a la derecha. En el santuario esquiva saltando, dispara durante recuperación; a media vida, usa D cerca de Veyr para identificarlo y termina el combate. Acércate a Iril y pulsa D; avanza el epílogo.

Salida: señal `finalizado(resultado: Dictionary)` tras cerrar el último diálogo, una sola vez, con `contract_complete`, `veyr_detained`, `evidence_published` y `rusk_rescued` a `true`. La escena permanece en pantalla de final; el integrador decide transición y persistencia. No modifica el estado compartido, guarda partida ni cambia de escena automáticamente. R usa `reload_current_scene`: para integración como hija habrá que sustituir ese reinicio o instanciarla como escena principal.

Prueba: `godot --headless --path animaciones --script res://mimesis/test_mimesis.gd`. Prepara posiciones y temporizadores: no equivale a una partida humana completa.

**Límites:** geometría y figura de Iril son provisionales editables en GDScript, sin fuentes Pixelorama nuevas; los sprites existentes representan mercenario y guardián sin redibujarlos. Veyr utiliza la apariencia de Rusk y los sprites de los compañeros como imitaciones; carece de diseño verdadero. Solo hay dos encuentros simples y un único patrón del jefe; el lector es una interacción contextual. El rescate de Rusk se comunica en el epílogo, no es misión jugable; no hay viaje/interceptores, voces, audio, guardado ni arte final de oficina/nave. La pantalla final menciona La Cuota 37, pero no muestra el embarque. Estética, balance y legibilidad requieren revisión humana.
