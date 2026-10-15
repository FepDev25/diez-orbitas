# HISTORY.md — Cazarrecompensas de las Diez Órbitas

> **Biblia narrativa inicial, versión 0.1 — borrador para revisión.**
> Este archivo desarrolla el argumento del documento `juego-01.docx` y los diez mundos propuestos posteriormente. **Los detalles de nombres, escenas, orden de planetas, personajes y desenlace que no estaban definidos en el documento son propuestas creativas nuevas, editables.** No es un documento de arquitectura ni obliga a programar diez niveles durante el primer sprint.

## 1. Premisa y tono (canon conservado)

Juego de acción retro inspirado en la sensación de los títulos Java de Gameloft de finales de los 2000: aventura comprimida, mundos muy diferentes, diálogos con personalidad, acción terrestre 2D, plataformas ligeras y secuencias breves de nave. Un tono de *space opera* pulp, humor absurdo y momentos dramáticos. Cada planeta tiene una idea memorable y **un nivel**, no una campaña propia.

El protagonista es un **humano normal y competente**, no un elegido ni un superhéroe. Procede de una Tierra afectada por una crisis económica y social. Su familia arrastra deudas e hipotecas heredadas por generaciones; un sistema financiero automatizado aún le cobra intereses por una propiedad que ni siquiera sabe localizar. Se convierte en cazarecompensas porque necesita cobrar, no salvar la galaxia.

Trabaja para una agencia interplanetaria que asigna contratos. Hay **diez misiones principales**: **siete objetivos son criminales reales** y **tres encargos están manipulados por el antagonista**, quien suplantó al jefe de la agencia y usa a los cazadores para eliminar a quienes conocen su pasado. Al comienzo las aventuras parecen independientes; las pistas se unen al final. Algunas misiones son simplemente trabajos extraños: no todo gira alrededor de una conspiración.

### Título y nombres de trabajo

- **Título provisional del juego:** *Diez Órbitas* (o *Cazarrecompensas de las Diez Órbitas*). Pendiente de elección.
- **Protagonista:** **Nico Varela**. Nombre provisional: personalidad seca, pragmática y con humor de supervivencia; puede renombrarse.
- **Agencia:** **Oficina Galáctica de Reclamaciones y Capturas (OGRC)**, conocida como «la Oficina». Empresa privada que parece más una ventanilla de trámites que una organización heroica.
- **Nave:** **La Cuota 37**, carguero ligero remendado con piezas de distintos sistemas. «37» por el número de cuotas vencidas el día que Nico la compró.
- **Jefe visible:** **director Damián Rusk**, cordial, calculador y últimamente demasiado interesado en ciertos contratos.
- **Antagonista verdadero:** **Veyr**, un alienígena que puede copiar rostros, voz y rasgos externos tras contacto cercano y preparación. La copia no es perfecta: desconoce recuerdos privados y ciertos hábitos. Veyr sustituyó a Rusk antes de la primera misión.
- **Jefe auténtico:** Damián Rusk, mantenido con vida y apartado de la agencia; su situación se revela en la fase final.

Estos nombres no estaban fijados en el documento original; se incluyen para que el borrador pueda leerse como una historia completa.

## 2. El hub: una agencia diminuta con gente memorable

Un escenario compacto de 2D con **tres zonas funcionales**: mostrador de contratos, rincón de compañeros y hangar/puerta de salida. Regresar entre misiones permite una o dos conversaciones nuevas y pequeñas alteraciones visuales. No es una ciudad abierta.

- **Mara Quill — operadora de contratos.** Organizada, sarcástica, obsesionada con los formularios. Cree en los procedimientos porque es la única manera de que la Oficina pague. Detecta irregularidades antes que nadie, pero tarda en arriesgar su puesto.
- **Bixo — mecánico de origen anfibio.** Improvisa reparaciones imposibles, adora la nave y negocia por chatarra. Aporta chistes de viaje y algún comentario emocional inesperado.
- **Ena Sol — analista de comunicaciones.** Tranquila y observadora. Reconoce patrones de señales y silencios, no habla de más. Se convierte en la primera aliada que sospecha del director.
- **Rusk/Veyr — director.** Entrega órdenes especiales y aparenta proteger al protagonista. En el arco final usa las identidades de compañeros para confundirlo.

**Broma recurrente:** tras cada recompensa, el sistema bancario terrestre comunica un nuevo cargo: «tarifa de amortización histórica», «recuperación de gravamen ancestral», etc. La deuda apenas baja. El humor nunca sustituye las consecuencias de lo que ocurre en los mundos.

### Ritmo entre niveles

1. Regreso al hub y cobro del contrato.
2. Una conversación nueva o un cambio visible.
3. Presentación de la siguiente orden y su motivo.
4. Salida en la nave: trayecto tranquilo o evento arcade corto.
5. Aterrizaje, recorrido terrestre, confrontación y resolución.

Las escenas pueden contarse con cuadros de texto y retratos: no hacen falta cinemáticas extensas.

## 3. Estructura global de la campaña

| Nivel | Mundo y concepto | Objetivo principal | Tipo de contrato | Pista / avance |
|---|---|---|---|---|
| 1 | **Ferruna** — reino de enanos industriales | Brakk, contrabandista de núcleos | Criminal real | Presenta agencia, deuda y nave |
| 2 | **Helíade** — mitología griega planetaria | Talos el Falso Oráculo | Criminal real | Contratos regulares |
| 3 | **Nocturna** — civilización vampírica | Lady Véspera, traficante de plasma | Criminal real | Primer rumor sobre identidades robadas |
| 4 | **Cineria** — fantasía oscura estilo Berserk | Ser Caldor, desertor acusado | **Manipulado 1/3** | El objetivo conocía otro rostro del director |
| 5 | **Neotera** — humanos de robótica avanzada | Dra. Keira Vox, saboteadora | Criminal real | Una pieza técnica reaparece después |
| 6 | **Brevía** — humanos de vida de 1 a 10 años | Miro, traficante de años registrados | Criminal real | Contraste moral sobre el tiempo y las deudas |
| 7 | **Dominio Áureo** — dictadura humana totalitaria | Lía Orsen, «terrorista» buscada | **Manipulado 2/3** | Red de identidades y registros falsificados |
| 8 | **Tierra Silente** — humanidad conquistada por alienígenas | Vorrek, saqueador de refugios | Criminal real | Nico reconsidera qué significa «Tierra» |
| 9 | **Última Brasa** — planeta arrasado con pocos supervivientes | Krann, depredador de suministros | Criminal real | El rastro lleva al origen de Veyr |
| 10 | **Mímesis** — mundo natal de los cambiaformas | «El Archivista», supuesto fugitivo | **Manipulado 3/3** | Desenmascaramiento, rescate y final |

**Nota de continuidad:** los niveles 4, 7 y 10 son los únicos contratos manipulados *directamente* por Veyr. En 4 y 7 las órdenes inventan o alteran delitos para usar a Nico contra personas incómodas. En el 10, el expediente es una trampa destinada a eliminar el último testigo y después al propio Nico. Los otros siete antagonistas sí han cometido delitos reales; sus conflictos no dependen de la conspiración. Veyr ha seleccionado y aprovechado el momento de los tres encargos especiales, no controla cada aventura.

## 4. Los diez niveles

### Nivel 1 — **Ferruna: La mina que se tragó el sol**

- **Objetivo:** recuperar los núcleos energéticos robados y detener al contrabandista.
- **Planeta / ubicación:** Ferruna, mundo de cordilleras de hierro, ciudades enanas excavadas en montañas y trenes mineros sobre abismos. El «sol» del título es un reactor subterráneo que ilumina una comarca.
- **Criminal:** **Brakk Barrena**, enano ingenioso y charlatán, líder de una banda de saqueadores.
- **Motivo de la recompensa:** robó núcleos que mantienen en marcha ascensores y sistemas de ventilación comunitarios.
- **Gameplay terrestre:** recorrido horizontal de mina → ascensor/plataformas → depósito ferroviario. Enemigos: guardias contratados y pequeños autómatas de carga modificados.
- **Evento durante el viaje:** conversación tranquila con Bixo por radio; tutorial opcional de control de nave al esquivar restos minerales en la entrada orbital.
- **Boss / enfrentamiento final:** Brakk en una perforadora blindada: esquivar embestida, atacar componente expuesto; dos patrones sencillos.
- **Personajes secundarios:** **Dorna**, capataz enana que ayuda a abrir el acceso a la mina.
- **Elemento nuevo del nivel:** tutorial de movimiento, salto, combate, interacción y recompensa; plataformas móviles simples.
- **Información narrativa importante:** Nico cobra su primera recompensa y recibe de inmediato una notificación por «interés retroactivo de la hipoteca bisabuela». Se establece la cultura burocrática de la Oficina.
- **Resultado del contrato:** Brakk es capturado; se recupera el cargamento; la agencia parece fiable.
- **Línea de diálogo:** «¿Cuántas cuotas me quedan?» — «Según el banco, faltan cuotas por *nacer*.»

### Nivel 2 — **Helíade: El oráculo de cobre**

- **Objetivo:** desenmascarar al falso vidente que desvía tributos y desaparece caravanas.
- **Planeta / ubicación:** Helíade, islas de mármol flotando sobre mares luminosos; ciudades de columnas, autómatas con forma de hoplitas y viejos templos tratados como tecnología sagrada.
- **Criminal:** **Talos el Falso Oráculo**, humano que controla una máquina de predicciones y manipula a sus seguidores.
- **Motivo de la recompensa:** estafa, extorsión y secuestro de comerciantes que descubren el truco.
- **Gameplay terrestre:** templo y terrazas con columnas; activar dos interruptores para atravesar puertas y evitar lanzas mecánicas. Combate contra guardianes autómatas.
- **Evento durante el viaje:** una «sirena espacial» emite música capaz de desorientar la navegación; breve sección arcade de esquiva, sin introducir combate complejo.
- **Boss / enfrentamiento final:** Talos maneja desde una plataforma un coloso mecánico; atacar sus articulaciones tras esquivar golpes previsibles.
- **Personajes secundarios:** **Nerea**, sacerdotisa que sospecha del engaño y entrega una pista ambiental.
- **Elemento nuevo del nivel:** trampas con ritmo y activación de mecanismos.
- **Información narrativa importante:** mundo autónomo que muestra que religión, mito y maquinaria pueden convivir en este universo. El director felicita a Nico con una frase sorprendentemente fría, aún sin una pista concluyente.
- **Resultado del contrato:** el fraude queda expuesto; Talos es detenido.
- **Línea de diálogo:** «El destino exige una donación». — «Pues que el destino me haga factura».

### Nivel 3 — **Nocturna: La ciudad que no duerme**

- **Objetivo:** localizar un cargamento médico ilegal y capturar a su responsable.
- **Planeta / ubicación:** Nocturna, planeta de noche prolongada, puentes góticos y fábricas de luz artificial. Sus habitantes vampíricos viven en comunidades con normas civiles propias; no todos son hostiles.
- **Criminal:** **Lady Véspera**, aristócrata y traficante que monopoliza suministro médico esencial para varios distritos.
- **Motivo de la recompensa:** contrabando coercitivo, chantaje y agresiones de su red criminal.
- **Gameplay terrestre:** calles en azoteas y pasadizos de una fábrica; enemigos ágiles y focos de luz intermitentes que cambian rutas de cobertura.
- **Evento durante el viaje:** SOS de un mercante; elegir auxiliarlo añade un breve combate contra piratas y un diálogo, sin cambiar el final principal.
- **Boss / enfrentamiento final:** Véspera usa desplazamientos rápidos y proyectiles; un foco activable abre ventanas para atacarla. No se presenta la naturaleza vampírica como delito.
- **Personajes secundarios:** **Dr. Rhel**, médico nocturniano que explica el impacto del monopolio.
- **Elemento nuevo del nivel:** zonas de luz/sombra con efecto sencillo sobre enemigos y cobertura.
- **Información narrativa importante:** un testigo menciona un traficante que «tenía una cara distinta cada vez». Parece un rumor entre criminales; aún no se vincula a Rusk.
- **Resultado del contrato:** Véspera capturada, suministros liberados.
- **Línea de diálogo:** «No juzgues a un planeta por sus colmillos». — «Yo juzgo por el expediente fiscal».

### Nivel 4 — **Cineria: El caballero de la ceniza** — CONTRATO MANIPULADO I

- **Objetivo:** localizar a **Ser Caldor**, presentado falsamente como asesino de una guarnición.
- **Planeta / ubicación:** Cineria, mundo de fantasía oscura: castillos ennegrecidos, campos de ceniza y espadas enormes mezcladas con chatarra orbital. Inspiración tonal de *Berserk*, sin usar sus personajes ni su mundo.
- **Criminal:** **Caldor** aparece en el contrato como criminal; en realidad es un desertor que sobrevivió a una orden ilegal y conoce a Veyr. **No es uno de los siete criminales reales.**
- **Motivo de la recompensa:** acusación fabricada de traición y matanza; la recompensa se tramita por una vía excepcional del director.
- **Gameplay terrestre:** camino de fortaleza → muralla en ruinas → patio del castillo. Enemigos: mercenarios acorazados enviados por otro contratista; plataformas entre vigas caídas.
- **Evento durante el viaje:** emboscada breve de una nave sin identificación; Ena observa que el código de ruta fue filtrado desde la Oficina.
- **Boss / enfrentamiento final:** Caldor se defiende con espada pesada, pero la pelea se interrumpe tras suficiente daño: baja el arma y aporta información. Evitar un boss imposible o múltiples desenlaces extensos.
- **Personajes secundarios:** **Caldor**, veterano cansado, y una mensajera que lo ha ocultado.
- **Elemento nuevo del nivel:** enemigo lento de gran alcance y confrontación que termina en conversación.
- **Información narrativa importante:** Caldor recuerda haber visto al hombre que hoy dirige la Oficina usando otro rostro años atrás. Muestra una vieja insignia con **tres cortes paralelos**. Nico desobedece la orden de ejecución y consigna «objetivo no apto para entrega, datos contradictorios».
- **Resultado del contrato:** Caldor escapa con ayuda indirecta de Nico; el pago se retiene. Rusk reacciona demasiado rápido al informe.
- **Línea de diálogo:** «Me ofrecen dinero por tu cabeza». — «Entonces pregunta quién necesita que no hable».

### Nivel 5 — **Neotera: Los dioses de silicona**

- **Objetivo:** detener una serie de sabotajes a infraestructuras automatizadas.
- **Planeta / ubicación:** Neotera, metrópolis humana ultratecnológica, rascacielos con brazos robóticos y patrullas autónomas. La tecnología sostiene la vida cotidiana, pero concentra poder económico.
- **Criminal:** **Dra. Keira Vox**, ingeniera brillante que vende accesos a robots de mantenimiento y provoca averías para cobrar rescates.
- **Motivo de la recompensa:** sabotaje, extorsión y manipulación de seguridad industrial.
- **Gameplay terrestre:** fábrica automatizada y corredor de pruebas; cintas transportadoras, drones y puertas temporizadas.
- **Evento durante el viaje:** tramo tranquilo con anuncio publicitario automatizado que intenta embargar La Cuota 37 por una deuda terrestre.
- **Boss / enfrentamiento final:** Vox pilota un exoesqueleto ligero con patrón de salto y ráfagas. Al derrotarlo, se expone el control central.
- **Personajes secundarios:** **Omi-4**, robot de mantenimiento con carácter servicial, que ayuda a abrir una compuerta.
- **Elemento nuevo del nivel:** plataformas móviles/cintas y torretas previsibles; reutilizar reglas de ataque ya existentes.
- **Información narrativa importante:** Nico recupera un **lector biométrico de identidades** como recompensa técnica. No explica la conspiración, pero será útil en el final.
- **Resultado del contrato:** Keira detenida y servicio de robots restaurado.
- **Línea de diálogo:** «La fábrica funciona sola». — «Entonces, ¿quién cobra las horas extra?»

### Nivel 6 — **Brevía: Diez años para siempre**

- **Objetivo:** capturar a un falsificador que vende certificados de edad y desvía suministros.
- **Planeta / ubicación:** Brevía, mundo de humanos cuya vida dura **entre uno y diez años terrestres** por su biología. Sus sociedades funcionan a un ritmo vertiginoso; las generaciones se suceden con rapidez. No son infantiles de forma permanente: maduran de manera acelerada.
- **Criminal:** **Miro el Contador**, falsificador que altera registros civiles para apropiarse de herencias y raciones.
- **Motivo de la recompensa:** fraude, robo de suministros y extorsión a familias brevíanas.
- **Gameplay terrestre:** ciudad vertical con reloj monumental y archivo de registros; carrera de plataformas suaves con puertas que se abren/cierra por ciclos.
- **Evento durante el viaje:** conversación de Nico y Bixo sobre el tiempo; Bixo descubre que la deuda de Nico tiene más años que cualquier civilización conocida de Brevía.
- **Boss / enfrentamiento final:** Miro controla un autómata custodio y huye entre paneles de registro; persecución corta seguida de combate sencillo.
- **Personajes secundarios:** **Sela**, historiadora de nueve años, considerada anciana respetada en Brevía.
- **Elemento nuevo del nivel:** obstáculos temporizados y persecución breve.
- **Información narrativa importante:** nivel deliberadamente independiente. La pregunta emocional es qué significa «perder una vida pagando una deuda» cuando una vida entera puede durar unos pocos años.
- **Resultado del contrato:** Miro capturado; expedientes falsos devueltos al archivo.
- **Línea de diálogo:** «Tengo nueve años». — «¿Y ya eres historiadora?» — «Fui aprendiz durante mi juventud».

### Nivel 7 — **Dominio Áureo: La voz única** — CONTRATO MANIPULADO II

- **Objetivo:** localizar a **Lía Orsen**, acusada por el régimen de terrorismo y sabotaje.
- **Planeta / ubicación:** Dominio Áureo, mundo de humanos gobernado por un dictador de ideología supremacista y totalitaria, con propaganda monumental, culto al líder, vigilancia y persecución de disidentes. Inspiración histórica en regímenes fascistas como el de Hitler **desde una representación inequívocamente crítica**, sin glorificación ni símbolos reales.
- **Criminal:** **Lía Orsen** es una archivista de la resistencia civil, no una criminal demostrada. La acusación fue falsificada a petición de Veyr. **No cuenta entre los siete criminales reales.**
- **Motivo de la recompensa:** el régimen afirma que destruyó archivos estatales; en realidad copió pruebas de redes de identidades suplantadas y registros alterados.
- **Gameplay terrestre:** distrito de propaganda → alcantarilla de servicio → archivo central. Guardia totalitaria, cámaras y alarmas como variantes de enemigos y obstáculos existentes; no crear sigilo complejo.
- **Evento durante el viaje:** recepción de un mensaje de la agencia con prioridad excesiva y prohibición de preguntar por la fuente del contrato.
- **Boss / enfrentamiento final:** comandante de seguridad **Mariscal Hadrik**, con escudo móvil y ráfagas. Lía aparece al final y demuestra que el expediente fue alterado.
- **Personajes secundarios:** Lía, archivista firme, y un operador de radio clandestina.
- **Elemento nuevo del nivel:** cámaras con cono de alerta que activan enemigos; se pueden resolver luchando o atravesando rápidamente.
- **Información narrativa importante:** Lía entrega copias de documentos donde se repite el símbolo de **tres cortes paralelos** y registros con un mismo identificador usado por diferentes personas. Ena confirma que la orden vino personalmente de Rusk, fuera del circuito ordinario.
- **Resultado del contrato:** Nico protege la huida de Lía y rechaza la entrega. Rusk amenaza con cancelar su licencia y embargar la nave.
- **Línea de diálogo:** «Aquí todos somos libres de repetir lo que dice el Líder». — «La palabra libre está haciendo demasiado trabajo».

### Nivel 8 — **Tierra Silente: Las ciudades prestadas**

- **Objetivo:** detener a un saqueador que explota a los supervivientes de una Tierra alternativa colonizada.
- **Planeta / ubicación:** **Tierra Silente**, mundo humano conquistado por una potencia alienígena décadas atrás; no es la Tierra natal de Nico. Ruinas de autopistas, edificios ocupados por tecnología invasora y pequeñas comunidades resistentes.
- **Criminal:** **Vorrek**, alienígena comerciante de guerra que roba filtros de agua y generadores a asentamientos humanos.
- **Motivo de la recompensa:** saqueo, secuestro de cargamentos humanitarios y ataques contra refugios.
- **Gameplay terrestre:** suburbio derruido → túnel de metro → torre de almacenamiento del ocupante. Plataformas de escombros, drones reciclados y enemigos de corto alcance.
- **Evento durante el viaje:** llamadas de auxilio superpuestas; secuencia de nave enfocada en sortear chatarra orbital para abrir un corredor de entrada.
- **Boss / enfrentamiento final:** Vorrek en un vehículo de carga blindado; romper los puntos de anclaje de su defensa.
- **Personajes secundarios:** **Ada**, encargada de un refugio humano que conserva fotografías de la ciudad antes de la conquista.
- **Elemento nuevo del nivel:** terreno derrumbable en puntos señalados y combate alrededor de coberturas.
- **Información narrativa importante:** la misión es real y ajena a la conspiración. Nico reflexiona sobre la fragilidad de su propia Tierra: miserable y endeudada, pero aún libre de una ocupación como esta.
- **Resultado del contrato:** Vorrek capturado y suministros restituidos.
- **Línea de diálogo:** «¿De qué Tierra vienes?» — «De la que aún cobra impuestos por los cráteres».

### Nivel 9 — **Última Brasa: El último cargamento**

- **Objetivo:** capturar al depredador que monopoliza recursos de los escasos supervivientes.
- **Planeta / ubicación:** Última Brasa, mundo casi destruido por una catástrofe antigua no explicada por completo. Continentes fracturados, torres semienterradas y unos pocos habitantes que se aferran a estaciones de supervivencia.
- **Criminal:** **Krann**, antiguo transportista que intercepta el oxígeno y alimentos de las últimas comunidades para extorsionarlas.
- **Motivo de la recompensa:** apropiación de suministros vitales y ataques a caravanas de supervivientes.
- **Gameplay terrestre:** estación en ruinas → desierto de vidrio → depósito de emergencia. Ráfagas ambientales que alteran el movimiento durante intervalos cortos; enemigos de Krann reutilizan arquetipos previos.
- **Evento durante el viaje:** campo de asteroides y una señal de emergencia casi inaudible; breve segmento arcade de evasión.
- **Boss / enfrentamiento final:** Krann opera un robot recolector pesado; destruir dos piezas expuestas entre sus barridos.
- **Personajes secundarios:** **Tera**, técnica superviviente que protege el último depósito comunitario.
- **Elemento nuevo del nivel:** ráfagas de viento/partículas y obstáculos de entorno, sin mecánica nueva de supervivencia.
- **Información narrativa importante:** contrato legítimo. Tras vencer a Krann, Tera entrega a Nico un fragmento de carta estelar obtenido de una nave abandonada: indica la ruta hacia **Mímesis**, planeta casi borrado de los mapas. No convierte a Krann en cómplice de la conspiración; la pista es un hallazgo incidental. Ena enlaza el mapa con los registros de Lía y la insignia de Caldor.
- **Resultado del contrato:** Krann entregado a la justicia local; la Oficina paga la recompensa, pero el director empieza a vigilar las comunicaciones de Nico.
- **Línea de diálogo:** «Aquí un depósito de aire vale más que una corona». — «Mi banco discreparía».

### Nivel 10 — **Mímesis: Los rostros que quedan** — CONTRATO MANIPULADO III / FINAL

- **Objetivo:** encontrar al supuesto fugitivo **«El Archivista»**, al que Rusk acusa de suplantación de identidad y traición.
- **Planeta / ubicación:** Mímesis, origen de una especie cambiaformas. Selvas de roca reflectante, construcciones erosionadas y un santuario de archivos de memoria. Sus habitantes no son colectivamente enemigos: la capacidad de cambiar de apariencia es una característica de la especie, no un signo de maldad.
- **Criminal:** «El Archivista» es **Iril**, custodio superviviente de registros que podrían revelar las antiguas traiciones de Veyr. Su acusación es fabricada. **No es criminal real.**
- **Motivo de la recompensa:** supuestos delitos de identidad; el verdadero objetivo de Veyr es destruir el registro que conserva pruebas de sus crímenes y silenciar a Iril.
- **Gameplay terrestre:** sendero reflectante → ruinas de memoria → santuario. Enemigos: mercenarios enviados por la Oficina y guardianes automáticos corrompidos; plataformas y reflejos como decoración funcional ligera.
- **Evento durante el viaje:** Ena envía un aviso clandestino; la señal cambia de voz a mitad del mensaje. Nico descubre que alguien está copiando transmisiones desde la agencia. Segmento corto de nave esquivando interceptores.
- **Boss / enfrentamiento final:** **Veyr**, que llega tras el protagonista e intenta asesinar a Iril. Primera fase con ataques del director; segunda fase cambia brevemente de silueta y voz para imitar a Mara, Bixo y Ena. El patrón de combate permanece reconocible: cambian aspecto y diálogo, no se requieren tres bosses nuevos. Nico usa el lector de Neotera para desenmascararlo y expone el registro de Iril.
- **Personajes secundarios:** Iril, Veyr, voces/imitaciones de Mara, Bixo y Ena; revelación posterior sobre el Rusk auténtico.
- **Elemento nuevo del nivel:** engaño visual/narrativo mediante cambios de sprite o retrato, sobre un combate ya conocido; evidencia interactiva para identificar al verdadero enemigo.
- **Información narrativa importante:** Veyr reemplazó a Rusk para usar contratos oficiales como herramienta de venganza contra tres personas capaces de vincularlo con sus antiguos delitos: Caldor, Lía e Iril. Nico frustró las dos primeras eliminaciones y cayó deliberadamente en la tercera trampa. El verdadero Rusk permanece retenido en una instalación de la agencia y podrá ser rescatado tras divulgar las pruebas.
- **Resultado del contrato:** Veyr es derrotado y detenido; Iril entrega las pruebas. Nico vuelve a la Oficina, donde los compañeros lo reconocen por una broma privada que Veyr jamás habría sabido repetir. Rusk recupera la agencia. Nico recibe una recompensa extraordinaria... y el banco la absorbe casi completa por una «cuota de regularización intergeneracional». Último plano: la Oficina recibe otro contrato; Nico suspira y se sube a La Cuota 37.
- **Línea de diálogo:** «¿Quién eres en realidad?» — «Alguien a quien le deben dinero». — «Eso no reduce mucho la lista».

## 5. Arco del misterio: cuándo descubre qué el jugador

- **Niveles 1–2:** trabajos limpios, exposición ligera de universo, agencia y humor económico.
- **Nivel 3:** rumor lejano de identidades cambiantes; puede parecer un detalle del mundo.
- **Nivel 4:** primer contrato falso; Caldor aporta símbolo y sospecha directa. Nico aún no sabe que su jefe es el impostor.
- **Nivel 5:** contrato independiente y herramienta biométrica que será útil después.
- **Nivel 6:** historia autónoma y reflexión sobre vivir para pagar.
- **Nivel 7:** segundo contrato falso; la relación con la Oficina se vuelve difícil de negar. Nico y Ena comienzan a investigar.
- **Niveles 8–9:** dos trabajos verdaderos; proporcionan contexto emocional y una pista geográfica incidental, sin hacer que todo el universo sea el plan de Veyr.
- **Nivel 10:** tercer contrato falso; revelación del jefe suplantado, imitación de compañeros, derrota del impostor y resolución del misterio.

**Regla de escritura:** que el jugador pueda volver a pensar «¡esa frase rara sí significaba algo!» pero que no necesite memorizar diez páginas de lore.

## 6. Viajes espaciales: variedad económica

Los viajes sirven para cambiar de tono y dar sensación de galaxia enorme sin exigir diez juegos de naves distintos. Misma nave y controles básicos; reutilizar esquiva, disparo, obstáculos, radio y fondos. Variantes sugeridas: escombros (1), sirenas (2), piratas/SOS (3), emboscada (4), tranquilo publicitario (5), diálogo (6), interceptación de señal (7), chatarra orbital (8), asteroides (9), interceptores (10). Cada uno dura poco y **no todos requieren combate**.

## 7. Alcance narrativo/producción: lo cool por mundo, nada más

- **Un concepto dominante por nivel:** mina enana; templo griego mecánico; luz y vampiros; caballero de ceniza; fábrica robotizada; reloj de vida breve; vigilancia totalitaria; ciudad humana ocupada; depósito en planeta arrasado; santuario de rostros.
- **Una ruta principal corta, un jefe o confrontación y pocos personajes secundarios** por contrato.
- **Reutilización:** tres o cuatro arquetipos de enemigos con sprites adaptados; jefes con 2–3 patrones; interacciones de abrir puertas, activar interruptores y esquivar obstáculos.
- **No implementar por exigencia narrativa:** economía compleja de deuda, árbol de habilidades, árbol de diálogo ramificado, decisiones morales con diez finales, IA social, crafting, inventario profundo ni mundos abiertos.
- La progresión es sobre todo narrativa/ambiental; Nico sigue siendo vulnerable. El lector biométrico es un objeto argumental que puede resolverse con una interacción de guion, no con un subsistema de equipamiento.
- Si el prototipo exige recortar, conservar el **hub mínimo + Contrato 1 funcional + bosquejo jugable del misterio**. **Esta biblia describe la campaña ideal, no el contenido que deba codificarse en tres días.**

## 8. Escenas clave y diálogos recurrentes

**Apertura — Tierra:** un anuncio celebra «el trimestre económico más prometedor en 200 años» mientras tras Nico cierran otra tienda. Una pantalla bancaria informa que la deuda familiar ha sido transferida a sus descendientes todavía inexistentes. Nico firma su contrato de cazarecompensas mirando el adelanto.

**Primera entrada a la Oficina:** Mara pregunta «Nombre, número de licencia y motivo por el que aún no has demandado al banco». Bixo observa que la nave está retenida con cinta estructural. Ena se limita a señalar que el director nunca olvida una cara. Rusk sonríe: «Nosotros ofrecemos segundas oportunidades». Nico responde: «Con una me vale, si paga».

**Después de Cineria:** el jefe pregunta si Caldor pronunció un nombre, antes de leer el informe. Nico lo nota.

**Después del Dominio Áureo:** Mara descubre que los tres contratos especiales carecen del sello de validación que ella misma diseñó. Ena teme que las comunicaciones hayan sido intervenidas.

**Clímax:** Veyr adopta la apariencia de Bixo. Le pide a Nico que abandone el lector biométrico «porque interfiere con el motor». Nico responde: «Bixo jamás me pediría abandonar un aparato que puede desmontar». Veyr cambia de rostro.

**Epílogo:** Mara devuelve a Nico su licencia. Ena señala la coordenada de una nueva misión. Bixo pregunta qué reparará primero. Entra un mensaje del banco: «Enhorabuena, su deuda se ha reducido un 0,03 %». Nico: «Vámonos antes de que recalculen».

## 9. Cuestiones editables antes de programar

1. Título final, nombre del protagonista y nombres de la Oficina/nave.
2. Orden de los diez mundos (aquí se propone una progresión dramática; no era canon previo).
3. Si Nico captura, deja huir o derrota definitivamente a ciertos objetivos; mantener una sola resolución principal por nivel para no aumentar alcance.
4. Si Rusk auténtico aparece en persona al final o solo mediante una transmisión de rescate.
5. Qué personajes secundarios conservamos si el tiempo obliga a reducir retratos y diálogos.
6. Si el boss final cambia solo de retratos/sprites o también ajusta una mecánica ya implementada.

## 10. Canon vs. propuesta nueva

**Canon de `juego-01.docx`:** protagonista humano endeudado de Tierra en crisis; agencia como hub pequeño; colegas recurrentes; 10 niveles; 7 criminales reales y 3 contratos manipulados; impostor alienígena que suplanta jefe y compañeros; 2D acción/plataformas ligeras + nave arcade; viajes variados; comedia y drama; scope pequeño sin sistemas RPG complejos.

**Propuestas nuevas de este `History.md`:** título *Diez Órbitas*, nombres propios, las diez culturas concretas desarrolladas, ubicación del orden, cuáles son los tres contratos falsos, pistas recurrentes, identidad/limitaciones específicas del cambiaformas, escenas y desenlace detallado. Todo esto puede modificarse tras revisión del propietario.

---

**Principio narrativo:** *diez mundos fascinantes, diez contratos compactos y un protagonista que solo quería pagar sus deudas*. La galaxia parece infinita; el juego debe seguir siendo realizable.
