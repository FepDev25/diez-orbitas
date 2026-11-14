# Interfaz temporal de campaña

`scripts/campana.gd` define el orden de `History.md`. El mismo diccionario
que ya pasa por `hangar_estado` y `oficina_retorno` transporta:

- `campaign_contract`: número de contrato actual, 1–10; ausente equivale a 1.
- `campaign_completed`: último contrato cerrado en Oficina, 0–10; ausente equivale a 0.
- `accepted`: contrato aceptado; `contract_complete`: resolución terrestre;
  `paid`: cierre tramitado por Mara. Para contratos sin pago narrativo, `paid`
  significa únicamente expediente cerrado, no pago económico.

El anfitrión `scenes/campana_anfitrion.tscn` conserva el diccionario completo,
conecta las señales de los prototipos y establece `contract_complete` después
de su resolución y diálogos finales. Mara cierra el expediente una sola vez y
una interacción posterior acepta el siguiente. El cierre del décimo no crea
contrato once.
Al cerrar Ferruna se preservan captura y carga en `mission_1`; al avanzar se
borran claves locales de sus encuentros, no los datos de campaña. La Oficina
restaura la salud de Nico al regresar; cada módulo comienza con salud completa.
El estado vive solo durante la sesión; no hay guardado.

Antes de partir a Mímesis, la Oficina comprueba los resultados de la insignia
de Caldor (`mission_4`), el lector (`mission_5`), las pruebas de Lía
(`mission_7`) y la carta de Tera (`mission_9`). Si falta alguno, indica cuál.
`rusk_suspicion` conserva el avance de la sospecha: 1 tras la insignia y 2
tras obtener las pruebas de Lía; no se borra al pasar de contrato.

El despegue de Ferruna conserva su flujo original. Para 2–10 el hangar entrega
`campana_estado` y `campana_etapa` al anfitrión; este instancia el viaje de ida
configurado y después el nivel. Guarda su resultado bajo `travel_N` y
`mission_N` respectivamente, sin mezclar resultados de diferentes mundos.
`R` recarga el anfitrión en la etapa actual sin perder ese estado. Las señales
`contract_resolved`, `completed`, `mission_completed` y `finalizado` se adaptan
sin editar los módulos. Al finalizar vuelve a la maniobra de aterrizaje del
hangar y luego a la Oficina; **los viajes 2–10 no tienen trayecto de regreso**.
Para 2/3 se muestran tres segundos del mensaje de resolución; 4–9 esperan que
se cierre el diálogo. Mímesis emite tras publicar las pruebas y confirmar el
regreso; el epílogo ocurre en la Oficina antes de la pantalla final.

Todas las rutas están conectadas a **prototipos**, no a niveles terminados ni
aprobados. El menú Comenzar abre la introducción terrestre y después la Oficina.
Los módulos de 2–10 comienzan con salud completa y orientación propia; no
transportan salud ni orientación entre contratos. Las misiones manipuladas deben respetar sus
resoluciones de `History.md`; `paid` es cierre administrativo, no pago real.

## Pruebas y límites

`tests/validar_integracion_campana.gd` recorre con teclado desde una Oficina
preparada para Cineria: camina al hangar, completa el despegue y un viaje de
14 s sin adelantar relojes, llega a Cineria y prueba `R`. Después instancia los
nueve niveles con estado preparado y emite artificialmente sus señales, para
verificar conexión, diálogos, resultado y regreso; **no juega sus combates**.
`tests/validar_campana.gd` prueba la secuencia de cierre de diez expedientes.
`tests/recorrido_campana_real.gd` también completó apertura, diez contratos,
epílogo y vuelta al menú con entradas simuladas sin preparar posiciones ni
emitir señales; usa lectura de estado para decidir las acciones y se ejecutó
con `--fixed-fps 240`. No sustituye una partida humana. El test aislado del
vertical de Ferruna prepara transiciones. No hay guardado de campaña; destinos,
arte y balance de los prototipos siguen pendientes de revisión humana.
