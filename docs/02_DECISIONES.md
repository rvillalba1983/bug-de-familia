# Decisiones vigentes

Fuente única de lo que está decidido. Si otro documento dice otra cosa, manda este, salvo lo marcado como conflicto en `01_CONFLICTOS_Y_PENDIENTES.md`.

**Orden de prioridad:** decisión más reciente del director > este registro > documentos especializados de este paquete > fuentes antiguas (PDF del 4-nov, maestro v0.3, consolidada v0.5).

## Paseos y reuniones (29-dic, ADR 0091)

- **Decidido por el director:** los vecinos pasean por el mapa o van de un sitio a otro, sin repetir el
  mismo ir y venir, y en las reuniones se les ve haciendo algo. Actividades y tiempos son provisionales.

## Zonas que cambian para siempre (28-dic, ADR 0060)

- **Decidido por el director:** lo que haces deja huella en la zona y se queda así en la partida,
  con puentes que se rompen o zonas que se inundan. El reparto y los valores son provisionales.

## Peligros en todas las zonas (28-dic, ADR 0057)

- **Decidido por el director:** los peligros de la primera ciudad (lluvia ácida, minas, cámaras,
  drones y encuentros con grupos) se llevan a todas las zonas. El reparto es provisional.

## Situaciones que fuerzan la vista (28-dic, ADR 0086)
- **Decidido por el director:** a veces el juego fuerza una vista u otra en situaciones graciosas. Son doce, duran segundos y V las corta.

## Tercera persona (28-dic, ADR 0084)
- **Decidido por el director:** el juego se puede jugar como hasta ahora o en tercera persona, con la misma partida. V cambia de vista.
- **Decidido por el director:** más adelante, algunas situaciones graciosas forzarán una vista u otra durante unos segundos.

## Optimización (28-dic, ADR 0059)

- El director quiere el juego bien optimizado. Lo que se comparte entre personajes
  (sonidos, animaciones) se carga una vez, y los pasos de un grupo no suenan a la vez.
- Los sonidos cortos que se repiten mucho van en WAV; música y voces siguen en Ogg.

## Aspecto de las 24 zonas (28-dic, ADR 0058)
- **Decidido por el director:** decoración, noche con color por hora, halos y sombras alargadas en todas las zonas, sin zona de prueba. No se pasaba a 3D (sustituido el mismo día: ver «Tercera persona»).
- **Decidido por el director:** lo que se busca es que el juego esté bien optimizado, lo juegue en su PC o en otro mejor.

## Batallas en las demás zonas (27-dic, ADR 0055)
- **Decidido por el director:** solo hay batallas entre razas rivales, en las nueve zonas donde conviven. No se inventan motivos para otras parejas.
- **Decidido por el director (P-64):** una batalla de misión cortada por cambiar de zona o recargar se puede reintentar.
- **Decidido por el director (P-65):** ganar la batalla de una misión da una pieza de repuesto del material de la raza ganadora. Sustituye la recompensa solo de reputación.

## Misiones con batalla visible (27-dic, ADR 0052)
- **Decidido por el director:** la misión `batalla` lanza la batalla que se ve en la ciudad (`BattleDirector`), con el jugador en el bando de quien se la cuenta. Sustituye el uso de `BattleSystem` descrito abajo; la recompensa (+3 de reputación) no cambia. Ver `adr/0052-misiones-con-batalla-visible.md`. `BattleSystem` se retiró el 28-dic (`adr/0056-retirada-del-codigo-de-batalla-sin-uso.md`).

## Integración batallas ↔ misiones (11-dic, ADR 0051)
- **Decidido por el director (alcance B/A):** cableado completo en escena y recompensa solo de standing. La plantilla de misión `batalla` (desde el suceso `bronca_fronteriza`) lanza `BattleSystem.start_battle` tras contar el suceso y se cierra según `battle_ended`: victoria de la facción apoyada → `change_standing(+3)`; derrota → sin premio. Ver `adr/0051-integracion-batallas-misiones.md` (fusionado en el PR #54, merge `199f8ca`).
- El botín de las batallas **no** entra en el inventario del jugador: sus ids (`material_*`) no existen en el catálogo de conversión. Las equivalencias quedan como decisión pendiente (P-65 en `01_CONFLICTOS_Y_PENDIENTES.md`).
- Cada zona tiene su propio `BattleSystem` (hijo de `LiveWorld`): cambiar de zona a mitad de batalla deja la misión `en_batalla` hasta su plazo. Un sistema único entre zonas es decisión pendiente (P-64).
- **Procedimiento (13-dic):** el director decidió continuar en la misma conversación tras fusionar la Fase G, en lugar de cambiar de conversación. La regla general («una fase por conversación», ver «Fusiones» y «Autonomía de Claude») sigue vigente salvo decisión expresa en contra.

## Producto
| Tema | Decisión | Fecha |
|---|---|---|
| Plataforma | PC exclusivamente. Android descartado definitivamente | 8-nov |
| Versión para navegador | Además del `.exe`, el juego se exporta a web desde Godot para jugarlo en el navegador del PC. No se reescribe en JavaScript (`adr/0065-version-web-desde-godot.md`) | 28-dic |
| Controles | Teclado y ratón exclusivamente, al estilo WoW adaptado a cámara fija (`controles.md`). Sin mando ni táctil | 8-nov |
| Perspectiva | Vista alta inclinada, tipo Zelda, con cámara de ángulo fijo. Desde el 28-dic, también tercera persona a elección del jugador (`adr/0084-tercera-persona-como-segunda-vista.md`) | 28-dic |
| Núcleo | Sigilo táctico + investigación | 8-nov |
| Motor | Godot 4.7.2 estable con GDScript tipado (ver `adr/0001-motor-y-pruebas.md`) | 8-nov |
| Conectividad | Juego completamente offline. Sin IA generativa en ejecución | 6-nov |
| Idioma | Español, con los textos separados del código | 8-nov |
| Modelo | Gratuito, por hobby, sin anuncios, compras, telemetría ni DRM. Actualizaciones gratuitas | 4-nov |
| Plazo | Sin plazo | 4-nov |
| Roles | El usuario dirige y prueba; Claude programa, integra, prueba y documenta | 4-nov |
| Dificultad | Fija, sin selector ni adaptación | 6-nov |
| Modo de juego | Un jugador. Sin multijugador, nube obligatoria, cuentas ni mods | 6-nov |

## Guardado y muerte
- Autoguardado en puntos de guardado y momentos seguros. Un único espacio de partida.
- Muerte permanente del protagonista. Nueva partida desde cero, que sobrescribe la anterior.
- Muerte inmediata al quedarse sin piernas (8-nov).
- La cabeza tiene repuestos como las extremidades y se puede cambiar en plena pelea. Si se rompe y no queda ninguno, muerte inmediata (8-nov).
- Con una sola pierna: mitad de velocidad y sin correr (8-nov).
- Si el único guardado se corrompe, se empieza otra partida, sin copias de seguridad (8-nov).
- La protección ante corrupción técnica no permite revertir una muerte.
- Al terminar la partida: resumen de lo aprendido y críticas de las IAs.

## Protagonista
- Sujeto Sobrante: experimento fallido, híbrido de robot, animal e IA.
- Cuatro brazos (dos desde los hombros, dos desde los omóplatos), dos piernas, una cabeza y una cola. Las seis extremidades y la cabeza son modulares.
- La hoja de diseño (`Hoja de diseño del simio cyborg neón.png`) es la referencia visual.
- Aspecto: el de la hoja, medio mono medio robot. Origen: experimento híbrido.
- Sin niveles, experiencia, barra de salud, hambre, sed ni descanso.

## Conversión y piezas
- La conversión es la del diseño original: **nunca falla** y el conocimiento decide la calidad (8-nov).
- La conversión es la única forma de crear piezas. No existe fabricación aparte (8-nov).
- Las preguntas de conversión también verifican: confirman claramente si un dato era cierto o falso (8-nov).
- Descartar piezas recarga tokens de una IA dormida; lo que exceda su capacidad se pierde (8-nov).
- Inventario: 4 repuestos por zona del cuerpo (6 extremidades y cabeza), 28 en total (8-nov).
- Una pierna dura unos 10 minutos andando sin parar (8-nov).
- Los golpes caen sobre todo en extremidades; la cabeza, mucho menos (8-nov).
- Cambio de piezas (8-nov): si no estás interactuando, libertad total. Si va a empezar una pelea, hay una pausa inicial para elegir piezas. En medio de la pelea, solo se cambia una pieza cuando se destruye una puesta, y la selección pausa el juego.

## Mundo y misiones
- Zonas conectadas, de geometría diseñada a mano, con contenido variable por partida.
- Día y noche con la hora local real, de forma estricta (8-nov).
- Con el juego cerrado el mundo se congela. Las festividades pasadas dejan rastro al volver (restos y comentarios), sin simular nada más (8-nov).
- Geometría de zona fija, con estados diseñados de antemano como puente roto o zona inundada (8-nov).
- Pueden nacer y llegar nuevos individuos también en directo, con el jugador presente (8-nov).
- Sin vehículos, pero se puede viajar entre puntos de guardado (8-nov).
- Rol fijo por individuo. Los cargos sociales que cambian y el comercio entre personajes quedan descartados (28-dic).
- Los personajes aprenden hechos, lugares y relaciones, pero no habilidades (8-nov).
- Historia larga de las seis especies; dos razas alienígenas llegaron a este planeta antes del colapso y dos después (8-nov).
- 36 festividades fijas al año, tres por mes.
- Tres niveles de simulación: completa cerca, simplificada en zonas próximas y estadística en zonas lejanas.
- Misiones en dos capas: retos diseñados y misiones emergentes de acontecimientos (8-nov).
- Retos de zona: la lista solo se llena cuando se detecta información (conversaciones, encuentros); no salen completas desde el principio (decidido el 11-nov, P-32).
- Muerte individual permanente de NPC; las poblaciones se recuperan por reproducción.
- Los humanos existieron y desaparecieron (8-nov).
- Sin final fijo. Historias independientes conectadas por un misterio general.
- Mohócratas y Grux llegaron a este planeta después del colapso; las otras dos razas alienígenas ya estaban. Todas se conocían fuera de este planeta, y por eso pudieron influir en sucesos anteriores (8-nov).
- Si muere un personaje único aliado, se pierde para siempre y deja huella: restos y comentarios de otros personajes. Lo que sabía solo se recupera por otras pistas (8-nov).

## IAs
- Una IA se pierde para siempre al acumular varios agravios: tres enfados graves o una pelea física, según su personalidad (8-nov).
- Descartar una pieza da una recarga mínima de tokens: hacen falta muchas para despertar a una IA (8-nov).

## Combate
- Preguntas con tiempo solo al convertir y en encuentros tensos; el resto es conversación contextual (8-nov).
- Tiempo real con pausa táctica. Durante la pausa: cambiar piezas permitidas, seleccionar objetivos y planificar acciones.
- Las soluciones no violentas valen lo mismo que las violentas. Siempre hay al menos una vía sin matar.

## Conocimiento
- El conocimiento pertenece al jugador: sin diario ni enciclopedia automática.
- Todo misterio tiene explicación objetiva, aunque el jugador no la descubra.
- Nadie está protegido por el guion.

## Producción
- Sprites en 8 direcciones (8-nov).
- Todo el arte del juego se hace con Godot y SVG. Se descarta generar imágenes con ChatGPT (9-nov).
- La hoja de diseño del protagonista sigue siendo la referencia visual. El protagonista se dibuja con polígonos de Godot, por piezas, calcado de ella (9-nov).
- Paleta «Cuñado Radiactivo» y reglas de estilo en `36_pipeline_graficos.md` (9-nov).
- Recursos por paquetes completos y validados. Todo recurso de la partida es local.
- El prototipo usa gráficos sencillos para probar la diversión; el arte final llega después.

## Interacción (8-nov)
- Los objetos se recogen solo con pasar por encima, sin pulsar nada.
- Convertir usa una tecla propia (Q): actúa sobre lo convertible más cercano al alcance, que se marca en el mundo.

## Armas a distancia (8-nov)
- Existen al menos cuatro, creadas por conversión con su propio objetivo; además, lanzar chatarra (F) está siempre disponible.
- Romper una caja deja restos visibles, que se pueden convertir.

## Beta
- Una zona de bosque con ciudades perdidas, cuatro retos y solo Mohócratas y Jubilados de Hierro, en tensión por la chatarra (8-nov).
- Antes de la beta se define solo el mapa y los progenitores que necesita (8-nov).
- Progenitores de la beta: El Contestador (IA vieja) y Don Ramón de Mantenimiento (robot).
- Mapa de la beta (8-nov): ciudad perdida en el centro con la chatarra en disputa, Jubilados al norte, Mohócratas al sur, tierra de nadie entre ambos y bosque alrededor. Un bando por raza.
- El Contestador sigue en una centralita sellada y solo reproduce mensajes grabados de los progenitores discutiendo el experimento. Con la bobina recuperada se oye el resto (8-nov).
- Don Ramón va errante reparando cosas y solo habla si antes discutes o peleas con él: revela que te escondió de los demás progenitores (8-nov).
- Ambos progenitores pueden morir. El reto de Don Ramón cuenta al encontrarlo (8-nov).
- El apagón de los Jubilados va de las 21:00 a las 8:00 reales. Es una ventaja, y ningún reto depende de él (8-nov).
- Al completar los cuatro retos, las IAs comentan lo logrado y se sigue jugando en la zona (8-nov).
- Enemigos y peligros de la beta: patrullas de las dos razas, cámaras y drones viejos, minas y lluvia ácida ocasional, que destruye piezas metálicas. Las zonas que quitan habilidades quedan para después (8-nov).

## Pendientes cerrados (8-nov)
- **Lumi Influencer:** crea señuelos y atrae seguidores curiosos que distraen a los enemigos (P-15).
- **Publicación:** itch.io, descarga gratuita (P-16).
- **Ausencias largas:** si una especie cae mucho en una zona sin el jugador, llegan individuos que migran desde otra (P-17).
- **Zonas que quitan cosas:** hay dos tipos, las que desgastan o rompen piezas de forma permanente y las que silencian a las IAs activas y anulan sus ventajas mientras estés dentro (P-04). Programadas en diez zonas el 28-dic (ADR 0061); reparto y ritmo, provisionales.
- **Misiones emergentes:** las cuentan las IAs activas y los personajes cercanos, sin lista ni marcadores. Pueden dar piezas, información y favores, sin moneda, o no dar premio directo y solo cambiar el mundo (P-11).
- **Cadenas de consecuencias:** máximo 4 pasos, y el mismo suceso no se repite en una zona hasta pasado un tiempo de enfriamiento (P-13).
- **Difusión de información:** si pasa algo interesante, quienes lo ven van hacia otros personajes o incluso a otras zonas a contarlo (P-14).
- **Relaciones entre razas:** las iniciales salen del lore y cambian con lo que ocurra en cada partida (P-10).
- **Viaje rápido:** desde un punto de guardado a cualquier otro ya visitado, nunca en plena pelea. El mundo sigue durante el viaje y cada viaje cuesta desgaste de piernas y tokens de las IAs activas.
- **Progenitores en la beta:** Don Ramón te suelda un repuesto al contarte la verdad; El Contestador solo da historia.
- **Zonas lejanas:** solo ocurren sucesos grandes (población, guerras, migraciones y festividades), que llegan como rumores o se ven al volver (P-13).
- **Tono:** muy ofensivo con el protagonista, la humanidad y las máquinas, sin ataques a colectivos reales (P-09).
- **Peligros de la beta:** mina de 45 de daño; lluvia ácida a intervalos irregulares; de 5 a 10 s al azar para responder en encuentros tensos; Don Ramón se rinde al perder el 70 % de su salud.
- **Alcance de los rumores:** no se mide en distancia. Durante los 4 minutos siguientes al acontecimiento, quienes lo han visto y todos los que se van enterando lo propagan hasta donde les dé tiempo. Pasado ese plazo, nadie más lo difunde (P-14).
- **Rumores:** cada persona que cuenta algo puede cambiar detalles. Un suceso grande altera a esa especie en la zona durante unos días (P-14).
- **Conocimiento por individuo:** cada rol sabe de lo suyo y la especie marca cómo lo cuenta. El rol es fijo y se asigna al nacer según lo que necesite su grupo (P-14).
- **Descubrir consecuencias:** por restos, cambios en el mundo y conversaciones, y las IAs dicen lo que observan sin explicar la causa. El resumen de fin de partida revela cada cadena solo hasta donde llegó (P-13).
- **Contenido por encargo:** Claude propone las compatibilidades del catálogo y el director revisa la tabla (P-02); Claude implementa las 20 IAs definidas y ajusta números jugando (P-05); Claude escribe preguntas, motes y comentarios, y el director marca lo que no le haga gracia (P-09).

## Multi-zona (post-beta, 11-nov)

- 24 zonas, mundo de 16.700 × 16.700 u (≈ 500 × 500 m). Mapa en `art/mapa_zonas_propuesta.svg`.
- Cada zona es un escenario cuadrado con geometría fija en escena y población/objetos desde JSON.
- Forma tallada con `shape_blocks` (rectángulos bloqueados); corredores explícitos con destino y borde (`geometry.corridors`).
- Tres niveles de simulación por saltos en el grafo: completa (actual), simplificada (vecinas directas, individuos sin animar), estadística (resto).
- Transición con carga de 5 s mínimo y fantasmas de IAs del destino.
- Autoguardado en cada transición. Tiempo del mundo avanza durante el viaje.
- Especies fijas por zona, relacionadas con el lore. 80–150 NPCs por zona (hecho el 28-dic, ADR 0067).
- Todas las zonas conocidas se simulan siempre (estadística si están lejos).

Ver `docs/adr/0027-multi-zona.md`.

## Mundo completo: mapa y consecuencias (22-nov)

Decisiones del director para la fase abierta el 22-nov
(`fase/mundo-completo-mapa-y-consecuencias`):

- **Mapa ratificado:** las **24 zonas** ya presentes en `data/zones/` y en
  `art/mapa_zonas_propuesta.svg` son el mapa definitivo, con `world_size` de
  4000 × 4000 u y el grafo de corredores actual (`despliegue_cero` mantiene su
  `floor_rect` de 3800 × 3800 u dentro de ese mundo). No se rediseña ni se
  amplía el mapa en esta fase. Cierra la decisión abierta del 10-nov en
  `01_CONFLICTOS_Y_PENDIENTES.md`.
- **Tiempo del mundo durante el viaje:** avanza. Confirma la decisión de la
  infraestructura multi-zona del 11-nov y cierra la duda del 10-nov.
  `ZoneManager.fast_travel()` ya avanza 60 s por salto y `_process()` sigue
  avanzando durante la carga; la fase solo lo valida con pruebas.
- **Viaje rápido a zonas oídas por rumores:** incluido en esta fase. Se podrá
  viajar a una zona conocida por rumor sin haberla pisado, además de a las ya
  visitadas. Detalle técnico en el ADR 0039.
- **Tamaño variable de la población:** el rango 30-80 % se aplica a **todos**
  los habitantes, incluidos los iniciales y los ya generados, no solo a
  nacimientos y llegadas. Solo afecta al dibujo: colisiones, detección y
  alcances no cambian. Requiere revisión estética de las 24 zonas.
  **Cambio del 28-dic:** el director sube el mínimo un 20 %: los adultos van del 66 % al 80 %
  (antes 55 %) y las crías del 36 % al 50 % (antes 30 %). Los máximos no cambian.

## Progenitores visibles tras morir (23-nov)

- El director aprueba el arte definitivo en pantalla (ADR 0041), pero no que el
  progenitor desaparezca al insultar y pelear. Se mantiene el encuentro completo
  del 22-nov —saludo, pista, insulto, pelea, mortalidad, flag
  `progenitor_<id>_muerto` y frase `death`— y se elimina solo la desaparición:
  el progenitor muerto queda visible y no interactuable. Pendiente de aplicar en
  la fase de zonas (P-61). Detalle técnico en `adr/0043`.

## Identidad visual de las 24 zonas (26-nov)

El director aprobó el plan de arte presentado el 26-nov, **incluida la opción
L3-B** y la petición de que `despliegue_cero` tenga fachadas propias. Coste:
0 créditos; solo generadores locales, sin modelos ni servicios externos.

- (Retiradas el 29-dic, ADR 0107.) Las 24 zonas tienen **4 fachadas SVG propias** cada una (96 en total). Las 32
  ya aprobadas se conservan sin cambios; las 64 restantes cubren las 15 zonas
  sin fachadas y `despliegue_cero`. Las 4 genéricas quedan como fallback.
- Las 24 zonas tienen **bioma y tinte** declarados. Se reutilizan las 3 texturas
  de suelo anteriores y se añaden 5 horneadas en local: `taller`, `mercado`,
  `archivo`, `colmena` y `piedra`. El tinte es solo visual.
- `despliegue_cero` conserva su suelo propio (`DespliegueCeroGround.paint()`) y
  deja de usar las fachadas genéricas.
- Se declaran `facades` en 42 corredores y `sign` en 47, sin mover la geometría
  ni cambiar la cartelería ya vista en partida.
- Detalle técnico, origen de los recursos y verificación en `adr/0044`. Queda
  pendiente la validación visual en partida por el director.

## Música ambiental de cuerda pulsada (26-nov)

El director eligió esta fase entre tres opciones y autorizó un lote pequeño de
cues generados en local. Coste: 0 créditos; sin servicios externos ni muestras
de terceros.

- La biblioteca pasa de 100 a **110 pistas**. Las originales no se regeneran:
  se añaden 10 cues de guitarra, laúd, oud y shamisen con semillas fijas.
- `MusicDirector` prefiere esa paleta en día, noche y tensión si hay un cue
  disponible para la zona; combate y festival siguen con la música anterior.
- La selección tiene semilla propia (1234) para ser reproducible en pruebas;
  la semilla de la partida no cambia.
- Las pistas de tensión aceleran 18 BPM; las tranquilas llevan drone suave y
  no llevan batería.
- Detalle técnico, medición y verificación en `adr/0045`. Escucha manual en
  partida aprobada por el director el 26-nov.

## Música zonal en las 24 zonas (26-nov, FUSIONADA)

Tras aprobar los diez cues de `adr/0045`, el director eligió «cues nuevos por
zona» y «día, noche y tensión» para las 23 zonas que no son `despliegue_cero`.
Después decidió que en tensión suene siempre el cue de la zona en las zonas
genéricas. Coste: 0 créditos; síntesis local, sin servicios externos.

- La biblioteca pasa de 110 a **179 pistas**: 100 originales, 10 de la ADR
  0045 y 69 `cuerda_zonal` (23 zonas × día/noche/tensión).
- `despliegue_cero` conserva sus cuatro barrios y sus diez cues; combate y
  festival siguen con la biblioteca original.
- Fase `fase/musica-24-zonas` **fusionada en `main`** (PR #48, 27-nov);
  detalle técnico y verificación en `adr/0047`. El director escuchó los cues
  en partida y aprobó la paleta.

## Caminos delimitados entre zonas (post-beta, 14-nov)

- Las rutas hacia otras zonas serán **caminos delimitados**, no encontrados por casualidad.
- El pasillo (`geometry.corridors`) se descubre hoy al llegar al borde; el jugador no sabe a dónde lleva hasta entrar.
- Se quiere que los caminos estén **señalizados en el mapa/vista de estrategia** (con destino visible antes de entrar) para que el viaje sea intencionado, no aleatorio.
- Pendiente de diseño: cómo se señala (icono, flecha, nombre de zona), si se ve desde el inicio o al acercarse, y si aplica a los puntos de guardado también.
- **Añadido (14-nov):** en los caminos a otras zonas se pondrán **señales de entrada con el nombre de la zona a la que se entra**, en un cartel con estilo «pueblos de España» (tabla con nombre de zona, flecha y distancia aproximada).
- **Añadido (14-nov):** también se quiere una **pantalla de carga inicial del juego** en la que aparezca el protagonista en una pose gamberra rodeado de 2 o 3 NPCs de cada especie (jubilado, mohocrata, plegado, eco, grux, manada).
- Registrado como **P-41** en `01_CONFLICTOS_Y_PENDIENTES.md`.

## Contenido conversacional masivo (post-beta, 14-nov)

- Cada raza debe tener **al menos 150 conversaciones**, alternando:
  - Conversaciones de **una sola pregunta** (pregunta rápida, respuesta corta).
  - Conversaciones de **3-4 preguntas** que llevan a información interesante.
  - Conversaciones con **bifurcaciones**: si respondes distinto, vas por otro flujo.
- El juego debe parecer que **cada NPC de cada zona sabe cosas distintas** y habla de sus propias cosas.
- Deben existir conversaciones que acaben en un **regalo al protagonista en forma de pieza** (recarga de tokens, pieza de cuerpo, etc.).
- Deben existir conversaciones que acaben en que el NPC se **enfada** y:
  1. Se pega con el protagonista (pelea directa).
  2. Se forma pelea con otra raza (provocación entre facciones).
- El sistema de `LiveDialogue` debe soportar nodos de diálogo por raza/estado (ramificación), no solo menú plano.
- Registrado como **P-42** en `01_CONFLICTOS_Y_PENDIENTES.md`.

## Pantalla de carga inicial y «Conoce la historia» (post-beta, 14-nov)

- **Pantalla de carga inicial:** el protagonista aparece en una pose gamberra rodeado de 2 o 3 NPCs de cada especie (jubilado, mohocrata, plegado, eco, grux, manada). Señalado como P-41 (parte del mismo bloque de interfaz/mundo).
- **Pantalla de inicio del juego (menú principal):** además de los botones actuales (Nueva partida, Continuar), debe aparecer otro botón que sea **«Conoce la historia»**. Al pulsarlo, se mostrará el lore del juego en modo gracioso de videojuego, con las imágenes que hemos creado de los hechos históricos.
- Registrado como **P-43** en `01_CONFLICTOS_Y_PENDIENTES.md`.

## Reparto del cálculo del mundo entre núcleos (post-beta, 15-nov)

- **Implementado en la mini-fase de rendimiento (15-nov).** La medición en gráfica real
  (`MEDIR.bat`, Intel HD 520) mostró que el caminando consume 153,11 ms por fotograma
  (6,5 fps) y que la física consume ~35 ms (23 % del fotograma). Repartir la física del
  mundo vivo entre núcleos con `WorkerThreadPool` era el primer candidato.
- **Lo que se hizo:**
  1. `WorldSim._step()`: el `calm_down` de cada NPC se lanza como tarea en
     `WorkerThreadPool` y se espera a todas antes de seguir con los subsistemas.
  2. `Guard._physics_process()`: el `detector.update()` (rayo de física por fotograma)
     solo se ejecuta si el guard está en pantalla.
- **Lo que NO se hizo (pendiente):** culling de guards fuera de pantalla en el renderizado
  (los 36 guards se animan y dibujan aunque estén fuera de la cámara). Los draw_calls
  (~130-158) y el coste de los rigs animados siguen ahí.
- **Pruebas:** 31/31 simulación, 83/83 core+stealth. Pendiente: medición con `MEDIR.bat`
  para verificar la mejora.
- Ver `docs/adr/0032-rendimiento-workerthreadpool-y-culling.md`.
- Registrado como **P-30** en `01_CONFLICTOS_Y_PENDIENTES.md`.
- **Actualización (19-nov):** se completa el culling de rigs fuera de cámara
  (segunda parte de P-30, `GuardVisual.set_visible`) y se documenta la
  medición completa del 19-nov, con la regresión de pelea **no confirmada** y
  la referencia del 15-nov sin cambiar. Decisión del director. Ver
  `docs/adr/0036-culling-rigs-fuera-de-camara.md`.

## Sonido direccional y timbre de las IAs (post-beta, 15-nov)

- **Oír de dónde viene un guardia y si está tras una pared** es información de sigilo: el paso
  tapado suena en un bus con filtro de agudos, más bajo y más grave.
- **Cada IA tiene un timbre propio**: radio rota, eco o distorsión, además del timbre normal.
- **Sin generar más voces**: el timbre se aplica con filtros de audio sobre los clips grabados
  que ya hay, no con archivos nuevos.
- **Voces con acento humano y palabras inventadas** (28-dic, ADR 0088): los vecinos cuchichean y las IAs hablan
  en voz normal. Nunca dicen palabras reales.
- Godot 4.7.2 no tiene oclusión de audio: se calcula con un rayo contra los muros.
- Implementado en esta rama. Ver `adr/0031-sonido-direccional-y-timbre-ia.md`.
- Registrado como **P-29** en `01_CONFLICTOS_Y_PENDIENTES.md`.

## Retos de la zona en el chat (post-beta, 15-nov)

- La lista de retos de la zona solo aparece en el chat del canal **si el jugador se ha enterado
  de que existen**: hablando con un habitante o por las IAs.
- Los retos completados **se quitan** de la lista.
- No se tocan las **misiones emergentes**, que están decididas sin lista ni marcadores (P-11).
- Implementado en esta rama: el estado «conocido» (`InvestigationDirector.known`) va aparte del
  estado «completado» (`flags`), y la zona decide el texto del tema del chat
  (`ZoneBase.chat_topic()`). Ver `adr/0030-retos-conocidos-en-el-chat.md`.
- Registrado como **P-32** en `01_CONFLICTOS_Y_PENDIENTES.md`.

## Caminos entre zonas (29-dic, sustituye a los edificios de P-53)

- Decisión del director: las salidas a otras zonas son **caminos sinuosos o semiescondidos, con carteles antiguos
  y gastados**, no filas de edificios. Ver `adr/0107-caminos-entre-zonas.md`.
- **29-dic:** los espacios cerrados de cada zona dan carácter: son estructuras según su historia (montañas, basura,
  tumbas...), nunca bloques negros ni edificios iguales. Ver `adr/0108-estructuras-con-historia.md`.
- **29-dic:** las salidas no tienen por qué ser siempre senderos: varían con la zona. Ver
  `adr/0109-pasos-distintos-entre-zonas.md`.
- **29-dic:** los recintos varían de forma según la historia del mapa y su papel en la misión, y hay más por zona:
  **dos misiones cortas por zona**, cada una con el suyo. Ver `adr/0111-misiones-cortas-y-recintos.md`.
- **Errantes y primera ciudad (29-dic):** los grupos errantes recuerdan todo lo que les haces y tus IAs contestan por
  ti (`adr/0112-memoria-de-los-errantes.md`); la primera ciudad también cambia en cada partida
  (`adr/0113-reparto-de-la-primera-ciudad.md`).
- **Vida de los vecinos (29-dic):** pandillas dentro de cada raza y vecinos que deciden por su cuenta, también
  investigar lo ocurrido y sacar conclusiones, a veces falsas (`adr/0114-vecinos-con-vida-propia.md`). El humor de
  una raza tras un suceso gordo (P-14) queda programado (`adr/0115-humor-de-raza.md`).
- **29-dic:** los objetos guardan proporción con los personajes y tienen su mismo acabado; el tamaño lo manda el
  dibujo. Ver `adr/0117-objetos-con-volumen-y-en-proporcion.md`.
- **29-dic:** cada zona tiene sus propios objetos de fondo, en rincones que cuentan algo de su historia. Ver
  `adr/0116-objetos-de-fondo-por-zona.md`.
- Decisión del director: **cada zona tiene su propio plano** (`adr/0106-planos-propios-por-zona.md`).

## Corredores delimitados por edificios (post-beta, 17-nov) — SUSTITUIDA el 29-dic

- Decisión del director (P-53): los caminos entre zonas se delimitan con **edificios con
  fachada**, no con muros. Las fachadas son la **forma normal**; los `walls` quedan como
  solución **legacy** soportada y no hay que rehacer las zonas que ya los usan.
- El modelo de datos es una clave opcional nueva por corredor, `geometry.corridors[].facades`
  (lista de rects `[x, y, w, h]`, misma interpretación que `walls`). Un corredor declara
  `walls`, `facades` o ninguno, **nunca los dos**.
- La fachada de corredor **oculta** lo que hay más allá (no se aclara al acercarse el jugador,
  al contrario que la fachada de un edificio interior) y el fondo de las bocas sur/este se
  mantiene.
- Implementado en la rama `fase/arte-personajes-y-delimitadores`; ver el apartado 7 de
  `adr/0034-corredores-fisicos.md`. Pendiente: las fachadas SVG genéricas de corredor (arte) y
  declarar `facades` en `data/zones/*.json`.

## Lo que no se puede inventar
Progenitores y su origen, personalidades de las IA, reglas de tokens, mapa, barra de salud, diario, personajes protegidos, multijugador, conexión online, vehículos, recetas cerradas de conversión.

## Fase 8 (9-nov)
- Las zonas nuevas, los tres niveles de simulación y el viaje entre puntos de guardado se aplazan a una etapa post-beta. La fase 8 se hace dentro de la zona beta, sin cambiar lo decidido para el juego completo.
- Claude escribe las 36 festividades (`data/world/festivals.json`) y el director tacha las que no le gusten.

## Fase 9 (9-nov)
- Las otras cuatro razas y los 13 progenitores restantes se aplazan a la etapa post-beta. La zona beta sigue con solo Mohócratas y Jubilados.
- La música se sintetiza por código hasta las 100 melodías, sabiendo que serán más parecidas entre sí.
- Controles: chapa con F1 y ventana tipo chat arriba a la izquierda.
- La silueta del cuerpo se usa también al cambiar piezas.
- En la pausa táctica el mundo se oscurece y se cubre de niebla, y las tres IAs activas aparecen como fantasmas de colores, con ojos y boca propios según su personalidad, divagando (9-nov; antes eran las 20). No gasta tokens.
- La vista de cambio de piezas va centrada, con el personaje casi a pantalla completa y las piezas dibujadas enteras. Cada pieza muestra su nivel (1 a 5, color del marco) y si es especial (estrella). Los valores concretos de sus estadísticas siguen sin mostrarse.

## Cierre de la beta (9-nov)
- Población: 18 por especie al empezar, objetivo 20 y máximo 26. Provisional.
- Controles: ver `controles.md`. Esc sale de cualquier panel; C, F1 y M solo abren.
- El chat de las IAs enseña solo sus últimos 4 mensajes, sin scroll ni historial.
- Al convertir se ve qué llevas y cuántos repuestos quedan en cada zona.
- Las consecuencias al salir de la zona siguen en la etapa post-beta: no hay por dónde salir.

## Optimización en gráfica integrada (9-nov)
- Personajes dibujados al 50 % de su tamaño. Solo visual: colisiones, alcances y detección no cambian.
- Cola del protagonista quieta. Su color sigue indicando qué IA habla.
- Efectos en movimiento reducidos: charcos, cables, plantas y copas quietos, sin moscas ni humo, y menos lluvia y esporas.
- Límite opcional de 30 imágenes por segundo en las opciones, apagado por defecto.
- Solo se puede convertir a un personaje inmovilizado o derrotado. Las cosas, drones, cámaras y minas, como siempre.
- Llevar un recado insultante entre razas distintas hace estallar la batalla entre los dos bandos. También, malmeter de la otra raza tres veces en conversación (provisional).
- En pelea, si la zona rota solo tiene un repuesto se pone solo, y sin repuestos no se abre nada. Solo hay que elegir con dos o más.
- Al recibir daño, protagonista y enemigos retroceden 4,5 metros (80 unidades, provisional), sin atravesar paredes. No se aplica en las batallas de la vista de estrategia.

## Rejugabilidad, información y pruebas (9-nov)
- **Segunda partida:** la historia base es fija y una parte de los detalles varía entre partidas (por ejemplo, quién miente o dónde están los progenitores). Primera versión programada el 28-dic (provisional hasta que el director la juegue): `adr/0063-reparto-distinto-en-cada-partida.md`.
- **Muertes de personajes clave:** la misma información se puede obtener de pistas, de NPC o de progenitores, para que ninguna muerte deje la partida sin salida.
- **Hora real:** se acepta como gracia del juego que quien juegue siempre a la misma hora no vea parte del mundo. No se añade forma de saltar el tiempo.
- **Pruebas finales de la beta:** incluyen observar a una o dos personas ajenas jugando sin explicarles nada.

## Fusiones (10-nov)
- **Siempre por rama y Pull Request**: nunca una fusión directa en local. `merge --ff-only` queda solo para el caso excepcional autorizado. La fusión la aprueba el director tras el CI verde; `git push` y la apertura del PR se confirman con él en el momento (no se sube código a servicios externos sin autorización). Ver `adr/0023-exe-en-cada-fusion.md`.
- Cada vez que se vaya a fusionar una fase en `main` se genera también el `.exe` de Windows en `build/` (preset «Windows»), se actualiza `03_ESTADO.md` y se avisa del cambio de conversación. Es local: `build/` no va a git. Con PR, el `.exe` y el estado se preparan **antes de pedir la fusión**.

## Vista de estrategia (10-nov)
- **Decidido por el director (opción C):** el zoom da un **alejazo puntual y muy rápido** al abrir la vista y al caer un luchador. Solo en la vista de estrategia, no en la cámara del mundo. `ZOOM_MIN` baja de 0,7 a **0,6** (aprobado por el director) para que entre la ciudad y se vean los edificios de P-31. Respeta `GameSettings.reduce_motion`: con la opción activa no hay alejazo. Ver `adr/0025-alejazo-vista-estrategia.md`.
- Corregida la ayuda de la vista: decía «M: salir» y contradecía la regla «Esc sale de cualquier panel; C, F1 y M solo abren». Ahora dice «Esc: salir»; se aclara en `controles.md`.

## Autonomía de Claude
- Una fase por conversación: termina al fusionar en `main`, se anota el avance en `03_ESTADO.md` y se avisa al usuario de que hay que cambiar de conversación (8-nov).
**Decide solo y documenta:** módulos, algoritmos, datos, herramientas locales, orden técnico de tareas, parámetros provisionales, refactorizaciones, optimizaciones medidas y decisiones artísticas menores.

**Pregunta antes de:** cambiar plataforma, motor, controles o perspectiva; alterar mecánicas, muerte, guardado, combate, conversión, tokens o el protagonista; añadir dependencias online; eliminar características; convertir objetivos orientativos en límites que reduzcan el alcance; y subir código o recursos a servicios externos.

## Objetivos orientativos (a validar, no son promesas)
40–60 personajes visibles · al menos 100 melodías · voces en al menos 40 idiomas o acentos · diez vías para cada fragmento de lore importante, cuando sea razonable.

## Decisiones sustituidas
| Antes | Ahora |
|---|---|
| Solo vista alta inclinada | Vista alta inclinada o tercera persona |
| Android, control táctil, mando | PC con teclado y ratón |
| Isométrica; después, cenital | Vista alta inclinada |
| Guardado solo en puntos concretos | Autoguardado en puntos y momentos seguros |
| Conversión que puede fallar, con mesa o recetas | Conversión que nunca falla |
| Misiones solo fijas o solo dinámicas | Dos capas |
| Gráficos solo SVG sin generadores externos | Imágenes base con ChatGPT |
| Generador de imágenes integrado en Claude | El usuario genera con ChatGPT |
| Imágenes base con ChatGPT | Arte con Godot y SVG |
| Descarte del protagonista en SVG por su acabado | Protagonista con polígonos de Godot, aprobado para seguir (9-nov) |
| Fabricación experimental aparte | Solo conversión |
| Solo sustituir piezas rotas, siempre | Libre fuera de peleas, pausa inicial y sustitución al destruirse en pelea |
| Protagonista cuadrúpedo tipo zorro | Humanoide de cuatro brazos, dos piernas y cola |
| Límite fijo de 20 NPC por especie | Configurable por especie y zona |
| Reaparición o recuperación del protagonista | Muerte permanente |
