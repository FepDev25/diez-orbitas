# Interfaz temporal de campaña

`scripts/campana.gd` define el orden de `History.md`. El mismo diccionario
que ya pasa por `hangar_estado` y `oficina_retorno` transporta:

- `campaign_contract`: número de contrato actual, 1–10; ausente equivale a 1.
- `campaign_completed`: último contrato cerrado en Oficina, 0–10; ausente equivale a 0.
- `accepted`: contrato aceptado; `contract_complete`: resolución terrestre;
  `paid`: cierre tramitado por Mara. Para contratos sin pago narrativo, `paid`
  significa únicamente expediente cerrado, no pago económico.

La misión debe conservar el diccionario completo, establecer `contract_complete`
solo al resolver sus condiciones y devolverlo a Oficina mediante el viaje de
regreso existente. Mara cierra el expediente una sola vez y una interacción
posterior acepta el siguiente. El cierre del décimo no crea contrato once.
Al avanzar se borran claves locales conocidas de Ferruna, no los datos de
campaña. El estado vive solo durante la sesión; no hay guardado.

Para integrar un destino: viaje lee `campaign_contract` del diccionario de
`hangar_estado`, enruta ida al nivel correspondiente y regreso a Oficina sin
perderlo. Solo después de conectar y probar ambos sentidos cambiar `available`
en `CONTRACTS` a `true`. Mientras sea `false`, el hangar informa que la ruta no
está disponible y no envía accidentalmente a Ferruna. No presupone nombres de
escenas de otros equipos. Misiones manipuladas 4, 7 y 10 deben respetar sus
resoluciones en `History.md`; el mensaje genérico no afirma una captura.
