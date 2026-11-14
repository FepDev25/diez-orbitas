# Cierre de campaña y mecanismos de Cineria y Neotera

Tras publicar las pruebas en Mímesis y confirmar el regreso, el anfitrión conserva el resultado y conduce a la Oficina por el hangar. Mara cierra el contrato y presenta el epílogo: reconocimiento mediante la broma privada, licencia, recompensa y cargo bancario, nueva misión. La interacción con la nave lleva a una pantalla final y después al menú. El rescate de Rusk se relata, no se juega; no hay guardado persistente. La Oficina restaura la salud a tres al regreso. Las conversaciones de Ena, Bixo y Rusk cambian según el contrato.

Cineria conserva tres vigas físicas y el foso; Neotera tiene cinta y dos puertas con colisión física. La segunda alterna dos segundos abierta y dos cerrada y no se cierra sobre Nico. Los mecanismos y el arte siguen sujetos a revisión humana.

Pruebas: `tests/validar_final_oficina.gd`, `tests/validar_mecanismos_cineria_neotera.gd`, `tests/validar_integracion_campana.gd`, `mimesis/test_mimesis.gd` y `tests/recorrido_cineria_neotera.gd`. La integración simula señales de finalización; el recorrido de Cineria/Neotera usa teclado y no demuestra una partida completa de campaña. Captura de la pantalla final inspeccionada en Godot a 320×180; no supone aprobación artística.

Brevía: las puertas temporizadas tienen en cuenta el ancho de Nico desde ambos lados y permiten salir si cierran sobre él; Miro sigue avanzando por delante. Dominio: las cámaras detectan dentro de sus conos visibles y los guardias reaccionan a la alarma; el escudo de Hadrik bloquea impactos fuera de la ventana vulnerable. `misiones_06_07/prueba_mecanismos.gd` comprueba estos estados mediante posiciones y tiempos preparados.
