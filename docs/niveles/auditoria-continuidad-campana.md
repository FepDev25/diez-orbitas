# Auditoría de continuidad y proximidad

La resolución de Ferruna conserva captura de Brakk y recuperación de carga en `mission_1` antes de limpiar el estado local al avanzar. Las otras misiones guardan sus resultados en `mission_2`…`mission_10`. Al regresar a la Oficina se recupera la salud; el estado de sala de Ferruna no es persistencia de campaña.

El acceso a Mímesis comprueba los resultados reales: `mission_4.three_cuts_clue`, `mission_5.biometric_reader`, `mission_7.evidence_copied` y `mission_9.mimesis_chart`. La Oficina indica la primera pista que falta. Estas condiciones protegen la coherencia de la ruta y los diálogos; no implementan un sistema de guardado.

Las capturas y recogidas de Helíade y Nocturna, y la resolución de Cineria, Neotera, Brevía y Dominio Áureo, requieren proximidad vertical además de horizontal. Tierra Silente y Última Brasa ya exigían ambas. Las pruebas preparan posiciones para comprobar límites; no sustituyen una partida humana.

Verificación headless Godot: `validar_campana.gd`, `validar_pistas_oficina.gd`, `validar_proximidad_campana.gd`, pruebas de estados y extremos de jefes de los módulos 2–9. Estas pruebas no establecen balance definitivo.
