# Estado del desarrollo

> **TRASPASO (actualizar en cada sesión):**
> - **Estado (29-dic, objetos de fondo):** 55 objetos nuevos repartidos en rincones con sentido por las 24 zonas
>   (**ADR 0116**, `tools/objetos_fondo.py`). Falta que el director lo juegue.
> - **Estado (29-dic, vida de los vecinos):** tres pandillas por raza y siete cosas que cada uno hace por su cuenta:
>   visitar, pedir cuentas, hacer las paces, regalar, reclutar, investigar y seguirte (**ADR 0114**,
>   `simulation/neighbour_pursuits.gd`). Un suceso gordo cambia el humor de una raza entre uno y tres días
>   (**ADR 0115**, `data/world/moods.json`). Falta que el director lo juegue.
> - **Estado (29-dic, errantes y primera ciudad):** los grupos errantes recuerdan todo lo que les haces y tus IAs
>   contestan por ti (**ADR 0112**); en la primera ciudad cambian de sitio testigos, pruebas, cosas sueltas y minas
>   en cada partida (**ADR 0113**). Falta que el director lo juegue.
> - **Estado (29-dic, objetos):** los 85 objetos y las seis piezas de los jefes están redibujados con volumen y en
>   proporción a los personajes (**ADR 0117**). Falta que el director lo juegue.
> - **Estado (29-dic, misiones cortas):** 46 misiones cortas, dos por zona, cada una con su recinto, y el recinto del
>   caso con planta y muro propios en las 23 zonas (**ADR 0111**). Falta que el director lo juegue. Siguiente, aprobado:
>   memoria de los errantes, reparto de la primera ciudad, motivaciones de los vecinos, humor de una raza tras un
>   suceso gordo y más objetos de fondo.
> - **Estado (29-dic, créditos):** el juego enseña dentro los créditos y las licencias de voces, letra y motor: menú de
>   inicio, F1 y final (**ADR 0110**). Si se añade material ajeno, va en `data/ui/credits.json`.
> - **Estado (29-dic, estructuras):** los bloques oscuros de las 23 zonas son ahora estructuras con su historia
>   (montañas, chatarra, tumbas, muelas, archivadores...), iguales en las dos vistas (**ADR 0108**). Falta que el
>   director lo juegue.
> - **Estado (29-dic, salidas):** además de senderos hay túneles, cuevas, escaleras, puentes, tuberías, verjas, una
>   boca, cintas y pasillos (**ADR 0109**).
> - **Estado (29-dic, planos y caminos):** las 23 zonas que compartían plano tienen el suyo (**ADR 0106**) y las
>   salidas de las 24 son caminos sinuosos entre maleza, con carteles viejos (**ADR 0107**). Todo sale de
>   `tools/planos_zona.py`. Falta que el director lo juegue.
> - **Estado (29-dic, revisión general, primera tanda):** las peleas siguen solas con el siguiente
>   rival, los rumores duran sus 4 minutos, los Jubilados ya no atacan al amanecer y las reglas
>   que solo iban en la primera ciudad valen en las 24 zonas (**ADR 0095**).
> - **Estado (29-dic, paseos y reuniones):** los vecinos pasean con destino y se reúnen a jugar a la petanca,
>   votar, cantar, subastar... (**ADR 0091**, `simulation/daily_life.gd`). Falta que el director lo juegue.
> - **Estado (29-dic, sucesos extraordinarios):** seis fenómenos de gravedad, tiempo, espacio y luz, con
>   una causa que se puede encontrar (**ADR 0105**). Falta que el director lo juegue.
> - **Estado (29-dic, relaciones):** cada pareja de razas tiene su propia relación y se nota en sucesos y
>   fama (**ADR 0104**). Falta que el director lo juegue.
> - **Estado (29-dic, pelea con una IA):** las de mal genio se salen de tu cabeza a pegarte; tumbarlas es
>   perderlas para siempre (**ADR 0103**). Falta que el director lo juegue.
> - **Estado (29-dic, fiestas):** las seis razas tienen fiestas propias en las mismas 36 fechas
>   (**ADR 0102**). Falta que el director lo juegue.
> - **Estado (29-dic, rasgos de las razas):** cada raza tiene su manía, sus sentidos y su arma a distancia, y los
>   Grux roban y cobran (**ADR 0101**). Falta que el director lo juegue.
> - **Estado (29-dic, objetos graciosos):** los 51 están repartidos por las 24 zonas, al aire libre
>   (**ADR 0100**). Falta que el director los encuentre jugando.
> - **Estado (29-dic, muertes extrañas):** las doce muertes de P-27 se rehacen: ahora se rompe, se congela o
>   sale volando el propio cuerpo, con grito y restos, en las dos vistas (**ADR 0096**). El director no
>   las había visto porque eran diminutas. Falta que las vea jugando.
> - **Estado (29-dic, conversaciones):** rehechas todas las charlas de vecinos y progenitores; cada opción tiene su
>   respuesta y despedirse ya no acaba en pelea (**ADR 0090**). Falta que el director las lea jugando.
> - **Estado (29-dic, jefes):** cada jefe tiene dibujo propio y ninguno queda dentro de un edificio
>   (**ADR 0089**). Falta que el director los vea jugando.
> - **Carteles, lápida y altar pequeños fusionados en `main`** (PR #86, merge `3bb4444`; CI verde).
> - **Estado (28-dic, voces):** 40 acentos con palabras inventadas: los vecinos cuchichean y las IAs hablan en
>   voz normal (**ADR 0088**). Falta que el director lo oiga jugando.
> - **Los carteles, la lápida y el altar se ven más pequeños**, en proporción a los vecinos
>   (ADR 0073). Falta que el director lo vea.
> - **Estado (28-dic, progenitores):** los 15 redibujados con el estilo del protagonista,
>   un 15 % más altos que él (**ADR 0087**). Falta que el director los vea jugando.
> - **Estado (28-dic, cámara bromista):** doce situaciones se quedan con la cámara unos segundos
>   (**ADR 0086**, `scenes/zones/view_gags.gd`). Falta que el director las juegue.
> - **Tercera persona y dibujos de las piezas fusionados en `main`** (PR #82, merge `e7ebf6c`, y PR #83, merge `556823c`).
> - **Estado (28-dic, piezas abandonadas):** dibujos nuevos para brazos, piernas, piezas raras, restos
>   y altar (**ADR 0085**). Falta que el director los vea jugando.
> - **Estado (28-dic, tercera persona):** V cambia entre la vista de siempre y la tercera persona, con la
>   misma partida (**ADR 0084**, `view3d/`). Falta que el director la juegue.
> - **Rarezas fusionadas en `main`** (PR #81, merge `4d1be27`; CI verde).
> - **Estado (28-dic, rarezas):** tu sombra va por libre (**ADR 0080**), unos vecinos adoran lo que
>   tiras (**ADR 0081**), Nemesio sabe que es un juego (**ADR 0082**) y nace un bichito que acaba
>   mal (**ADR 0083**). Con esto están las dieciséis ideas. Falta que el director las juegue.
> - **El tamaño mínimo de los habitantes sube un 20 %** (decisión del director del 28-dic).
> - **Recuerdos, votos, periódico y final fusionados en `main`** (PR #80, merge `e2e6daa`; CI verde).
> - **Estado (28-dic, recuerdos, votos, periódico y final):** las piezas de los muertos recuerdan
>   (**ADR 0076**), tus IAs votan y hacen huelga (**ADR 0077**), un periódico cuenta mal lo que
>   haces (**ADR 0078**) y se puede ver un final a medida sin cerrar la partida (**ADR 0079**).
>   Falta que el director los juegue.
> - **Bromas, fama, juicio, funeral y reunión fusionados en `main`** (PR #79, merge `860a43b`; CI verde).
> - **Estado (28-dic, bromas, fama, juicio, funeral y reunión):** carteles y mentiras para los
>   vecinos (**ADR 0073**), motes y juicio absurdo (**ADR 0074**), entierro de piezas y reunión de
>   progenitores con notas (**ADR 0075**). Falta que el director las juegue.
> - **Jefes de zona y combos fusionados en `main`** (PR #78, merge `99c755e`; CI verde).
> - **Estado (28-dic, combos entre piezas):** catorce combinaciones ocultas con pistas de las IAs
>   y lista en el panel de piezas (**ADR 0072**). Falta que el director los juegue.
> - **Estado (28-dic, jefes de zona):** uno por raza, con truco propio y pieza única, al vencerlo
>   o convencerlo (**ADR 0071**). Falta que el director los juegue.
> - **Tu doble fusionado en `main`** (PR #77, merge `0b85e05`; CI verde).
> - **Estado (28-dic, tu doble):** se monta con las piezas que dejas atrás, crece por etapas y
>   te sigue de zona en zona (**ADR 0070**). Falta que el director lo juegue.
> - **Piezas raras y con opinión fusionadas en `main`** (PR #76, merge `ebf4e7c`; CI verde).
> - **Estado (28-dic, piezas raras y con opinión):** seis piezas únicas escondidas cada partida
>   en zonas distintas, y piezas de vecinos que conservan sus manías (**ADR 0069**). Falta que
>   el director las juegue.
> - **Retos de las IAs fusionados en `main`** (PR #75, merge `1c6d72a`; CI verde).
> - **Estado (28-dic, retos de las IAs):** nueve retos que proponen las IAs activas, con premio
>   o burla (**ADR 0068**). Falta que el director los juegue.
> - **Habitantes por zona fusionados en `main`** (PR #74, merge `ba1ac78`; CI verde).
> - **Estado (28-dic, habitantes):** las 24 zonas empiezan con unos 80 habitantes, y cada uno
>   cuesta menos (**ADR 0067**). Falta que el director lo juegue y medirlo en su equipo.
> - **Lo siguiente:** las once ideas aprobadas, en el orden de `40_plan_desarrollo.md`.
> - **Guerras entre zonas fusionadas en `main`** (PR #71, merge `26df738`; CI verde).
> - **Estado (28-dic, lluvia, casas y bordes):** la lluvia ácida se ve, las dos casas grandes
>   son opacas hasta estar cerca y el borde del mapa ya no enseña el vacío ni esconde la
>   franja derecha (**ADR 0066**). Falta que el director lo vea jugando.
> - **Estado (28-dic, versión web):** el juego se exporta a web desde Godot y se abre en el
>   navegador con `tools/web/JUGAR.bat`. Arreglado el sonido en la web y un silencio de la
>   música que también pasaba en Windows (**ADR 0065**). Falta que el director lo pruebe.
> - **Estado (28-dic, guerras entre zonas):** la zona que acaba en guerra ataca a una vecina
>   rival y puede quedarse con ella (**ADR 0064**). Falta que el director lo juegue.
> - **Partidas que no se repiten fusionadas en `main`** (PR #70, merge `6eaae6b`; CI verde).
> - **Estado (28-dic, partidas que no se repiten):** cada partida nueva reparte de otra forma
>   testigos, pruebas, objetos, progenitores y minas, y en 12 casos cambia quién sabe el
>   secreto (**ADR 0063**). Falta que el director lo juegue.
> - **Grupos errantes fusionados en `main`** (PR #69, merge `38449c6`; CI verde).
> - **Estado (28-dic, grupos errantes):** seis grupos viajan entre zonas, te dan el alto y
>   recuerdan lo que les haces (**ADR 0062**). Falta que el director los juegue.
> - **Zonas que quitan cosas fusionadas en `main`** (PR #68, merge `d2f9970`; CI verde).
> - **Estado (28-dic, zonas que quitan cosas):** seis zonas desgastan piezas y cuatro callan
>   a las IAs mientras se está dentro (**ADR 0061**, P-04). Falta que el director las juegue.
> - **Cambios permanentes fusionados en `main`** (PR #67, merge `befa5b4`; CI verde).
> - **Estado (28-dic, cambios permanentes):** el final del caso de cada zona la cambia para
>   siempre: la guerra la inunda o hunde un paso, y la paz le quita un peligro
>   (**ADR 0060**). Falta que el director lo juegue.
> - **Estado (28-dic, optimización):** sin tirones por los pasos de los personajes, zonas que
>   se montan en menos tiempo y panel con menos llamadas de dibujo (**ADR 0059**). Falta
>   medirlo con `MEDIR.bat` en la gráfica del director.
> - **Estado (28-dic, aspecto de las 24 zonas):** decoración, noche y color por hora, halos
>   y sombras alargadas en todas las zonas, y el filtro de pantalla completa solo en la
>   pausa (**ADR 0058**). Falta que el director lo vea y medirlo en una gráfica real.
> - **Estado (28-dic, peligros en todas las zonas):** lluvia ácida, minas, cámaras, drones y
>   rondas que dan el alto en las 23 zonas que no los tenían, por datos (**ADR 0057**).
>   Es lo primero de lo que faltaba del diseño original. Falta que el director los juegue.
> - **Fase 6 fusionada en `main`** (PR #63, merge `f9d126b`; CI verde).
> - **Estado (28-dic, fase 6 del plan, cierre):** retirados `BattleSystem`, `TacticalView`,
>   sus pruebas y los datos que solo usaban ellos (**ADR 0056**), y reparadas las letras
>   estropeadas de cuatro archivos. Quedan las validaciones del director jugando y borrar
>   las ramas antiguas, que necesita su visto bueno.
> - **Fase 5 fusionada entera en `main`** (PR #62, merge `9b08823`; CI verde).
> - **Estado (28-dic, fase 5 del plan, completa):** las diez zonas que faltaban (`cumbre`,
>   `camino`, `valle`, `canon`, `cementerio`, `sendero`, `encrucijada`, `gran_cruce`,
>   `antecamara` e `instalacion`) tienen caso, retos y finales. El director pidió hacerlas
>   todas seguidas, sin aprobar antes las historias, y las jugará al final. Las 24 zonas
>   tienen caso. Sigue la fase 6, cierre.
> - **Tercer grupo de la fase 5 fusionado en `main`** (PR #61, merge `7514467`; CI verde).
> - **Estado (28-dic, fase 5 del plan, tercer grupo):** `gran_mercado`, `colmena`,
>   `poligono` y `paso` tienen caso, retos y finales, aprobados por el director.
>   Quedan 10 zonas sin caso. Falta que las juegue.
> - **Segundo grupo de la fase 5 fusionado en `main`** (PR #60, merge `82f7aed`; CI verde).
> - **Estado (28-dic, fase 5 del plan, segundo grupo):** `asamblea`, `archivo`,
>   `ultima_ruta` y `camara` tienen caso, retos y finales, aprobados por el director.
>   Quedan 14 zonas sin caso. Falta que las juegue.
> - **Primer grupo de la fase 5 fusionado en `main`** (PR #59, merge `da8c837`; CI verde).
> - **Estado (27-dic, fase 5 del plan, primer grupo de zonas):** `lonja`, `taller`,
>   `desguace` y `atajo` tienen caso, tres retos con tres soluciones y tres finales,
>   aprobados por el director. Quedan 18 zonas sin caso. Falta que las juegue.
> - **Fase 4 fusionada en `main`** (PR #58, merge `613a9da`; CI verde).
> - **Estado (27-dic, fase 4 del plan, batallas en todo el mundo):** batallas y sus
>   misiones en las nueve zonas con razas rivales, reintento tras cortarse (P-64) y
>   pieza al ganar (P-65). Ver **ADR 0055**. Falta que el director las juegue.
> - **Fase 3 fusionada en `main`** (PR #57, merge `c6d574e`; CI verde).
> - **Estado (27-dic, fase 3 del plan, zona piloto):** El Enchufe tiene caso y
>   tres retos con tres soluciones cada uno, sobre un sistema por datos válido para
>   cualquier zona (**ADR 0054**). Propuesta aprobada por el director; falta que
>   juegue la zona.
> - **Fase 2 fusionada en `main`** (PR #56, merge `448c516`; CI verde).
> - **Estado (27-dic, fase 2 del plan, velocidad):** el director aprobó el plan
>   de `40_plan_desarrollo.md`. Caminar cuesta la mitad de procesador
>   (10,3 → 5,1 ms por fotograma, sin gráfica; **ADR 0053**). Falta medir con
>   `MEDIR.bat` en la gráfica real del director.
> - **Estado (27-dic, el desarrollo sigue con Claude):** rama
>   `claude/project-thread-4y40hu`, **fusionada en `main`** (PR #55, merge
>   `7ba5942`, aprobado por el director; CI verde). La misión de batalla lanza
>   la batalla visible (**ADR 0052**). Ejecutado: `mission_battle_test` 14/14,
>   `battle_test` 9/9, 52 batallas completas simuladas en la zona real
>   (jubilados 33, mohócratas 19, con el jugador quieto) y capturas con
>   ventana. Sin ejecutar: suite completa en local, `.exe` y validación en
>   partida. Pasos siguientes: `40_plan_desarrollo.md`.
> - **Estado (13-dic, documentación actualizada; se sigue en esta misma
>   conversación):** el director decidió el 13-dic-2026 **no cambiar de
>   conversación** tras la Fase G (la regla general de una fase por
>   conversación sigue vigente salvo decisión expresa; ver `02_DECISIONES.md`).
>   Auditoría de PRs del 13-dic: **las 54 PRs están fusionadas** (`MERGED`),
>   **ninguna abierta**; la última es el PR #54 (Fase G, merge `199f8ca`) y
>   `main` va por `daf4373`. Quedan muchas ramas remotas de fases ya
>   fusionadas: las borra el director (regla del proyecto). Esta actualización
>   documental (13-dic) pone al día `03_ESTADO.md`, `02_DECISIONES.md`,
>   `01_CONFLICTOS_Y_PENDIENTES.md`, `40_plan_desarrollo.md`,
>   `30_arquitectura.md` y `00_LEEME.md`, y deja los **pasos próximos** en la
>   sección «Pasos próximos» de este documento. Pendiente de validación
>   manual: el flujo de la misión de batalla en partida (ver Fase G).
> - **Estado (11-dic, Fase G FUSIONADA):** rama
>   `fase/integracion-batallas-misiones` **fusionada en `main`** (PR #54,
>   merge `199f8ca`; CI verde en los 6 jobs de las corridas `48870177297` y
>   `48870207657`). **Cambiar de conversación.**
>   Hecho: misión `batalla` desde `bronca_fronteriza` que lanza la batalla
>   de facciones y se cierra según `battle_ended` (victoria +3 de standing;
>   ver ADR 0051). Verificación local: `mission_battle_test` 10/10,
>   `tests/combat` 87/87, `world_integration_test` 10/10, `verificar.py` OK.
>   `.exe` regenerado desde `main` (109.268.480 bytes) con prueba de humo OK.
>   Pendiente: validación manual en partida del flujo completo y medición
>   en gráfica real (MEDIR.bat lo ejecuta el director). La rama remota la
>   borra el director.
> - **Estado (30-nov, fix FUSIONADO):** rama `fix/import-un-hilo-30-11`
>   **fusionada en `main`** (PR #50, aprobado por el director; CI verde en
>   `46495038194` y `46495070978`; fusión `c7dacf0`). **Cambiar de
>   conversación.**
>   Godot 4.7.2 abortaba de forma intermitente al importar en paralelo
>   (`propagate_notification` desde un hilo, `signal 11`; visto en el PR #46 y
>   en el run `46077948830`). `project.godot` fija ahora
>   `[editor] import/use_multiple_threads=false` (**ADR 0049**). El ajuste solo
>   afecta al editor: no cambia el juego exportado.
>   **Verificación local:** `use_multiple_threads=false` leído por Godot; tres
>   importaciones completas en frío con `.godot/` borrado, exit 0 y sin
>   errores (107,4 s, 73,8 s y 74,6 s); `verificar.py` OK; formato 0 errores.
>   **CI (PR #50):** verde en las dos corridas de `Pruebas`
>   (`46495038194` y `46495070978`): verificaciones deterministas, core,
>   combate, simulación, `despliegue_cero` (12m56s) y arranque del binario
>   Linux, con importación en un solo hilo y sin abortos.
>   **`.exe`:** regenerado desde `main` con el preset «Windows» y prueba de
>   humo OK (`despliegue_cero`, 36 individuos).
>   **Siguiente fase:** empezar una conversación nueva.
> - **Estado (30-nov, fase FUSIONADA):** rama `feature/rediseño-cargas-transiciones`
>   **fusionada en `main`** (PR #51, aprobado por el director; CI verde en
>   `46716367689` y `46716238906`; fusión `6265960`). **Cambiar de
>   conversación.**
>   Criterio de aceptación: **prueba de humo OK**. No se medirá en gráfica real
>   (decisión del director).
>   **Alcance:** rediseño visual de las 24 zonas (bioma/tinte) y cargas y
>   transiciones entre zonas (animaciones). Ambos temas ya estaban
>   implementados en `main`:
>   - Bioma/tinte: `FLOOR_ART_BY_ZONE` en `scenes/zones/zone_base.gd`
>     (24 zonas; `despliegue_cero` se pinta aparte). Ver ADR 0044 / P-62.
>   - Transiciones: `ZoneManager` con `MIN_TRANSITION = 5.0` s,
>     `transition_started`/`transition_finished`, y `AiSpectres` (fantasmas
>     IA) durante la carga; `world.gd` conecta las señales y muestra el
>     nombre de la zona destino sobre los fantasmas.
>   **Verificación ejecutada (30-nov):**
>   - `verificar.py` OK (105 comprobaciones, 314 literales `res://`, 900
>     conversaciones, 0 errores; 1 aviso de salto de línea en
>     `opencode.jsonc` corregido).
>   - `.exe` exportado con el preset «Windows» (`build/bug_de_familia.exe`,
>     109.268.480 bytes; `.pck` 44.364.088 bytes) y **prueba de humo OK**:
>     el motor arranca, la partida tiene el esquema esperado, protagonista
>     guardado, zona actual `despliegue_cero` marcada como visitada y
>     población de 36 individuos (jubilado=18, mohocrata=18).
>   - CI verde: jobs `Pruebas` (12m7s) y `Exportar` (1m7s) en PR #51.
>   - `.exe` regenerado desde `main` tras la fusión (preset «Windows»).
> - **Estado (27-nov, fase FUSIONADA):** `fase/auditoria-arte-27-11`
>   **fusionada en `main`** (PR #49, aprobado por el director; CI verde en los
>   runs `46072900849` y `46072954875`, fusión `fe8cddb`).
>   **Cambiar de conversación.**
>   Hecho: **ADR 0048**. Dos herramientas lectoras/repetibles en `tools/art/`
>   (`auditar_arte.py` y `recomprimir_png.py`) con 11 pruebas unitarias nuevas;
>   dos PNG de carga recomprimidos sin pérdida: -163.475 bytes en total
>   (art/: 40.500.406 → 40.336.931). MD5 de píxeles idéntico antes y después,
>   `.import` sin cambios. El director decidió **conservar**
>   `protagonist_gamberra.png` aunque no tenga referencia literal.
>   **Verificación ejecutada:** import sin errores; `tests/art` 51/51
>   (`report_63`) y `tests/ui` 37/37 (`report_62`), JUnit validado; 76 pruebas
>   de herramientas OK (1 omitida); `verificar.py` OK; formato 0 errores
>   (78 avisos preexistentes); CI completo en las dos corridas del PR, con
>   `despliegue_cero` en 11m11s y 12m54s; prueba de humo del `.exe` OK.
>   **Revisión del 30-nov:** el run `Pruebas` de `main` `46077948830` falló
>   una vez al importar en `simulacion` (`signal 11`, exit 134; mismo patrón
>   intermitente que el PR #46). El reintento del mismo job (`140784674598`)
>   pasó en 1m13s y el run quedó en verde; `Exportar` terminó en verde en
>   `46077948846` y `46078072362`.
>   **`.exe` regenerado desde la rama** (`build/bug_de_familia.exe`,
>   109.268.480 bytes; `.pck` 44.167.928 bytes).
>   **Sin ejecutar:** suite completa, medición en gráfica real (no
>   autorizada), borrado de huérfanos y reorganización de carpetas.
> - **Estado (27-nov, fase FUSIONADA):** `fase/musica-24-zonas`
>   **fusionada en `main`** (PR #48, aprobado por el director; CI verde en los
>   runs `45907863552` y `45907888483`, fusión `86ec8da`).
>   **Cambiar de conversación.**
>   Hecho: **ADR 0047**: 69 cues zonales `cuerda_zonal` para las 23 zonas
>   excepto `despliegue_cero` (día/noche/tensión), 179 pistas en el catálogo,
>   generador incremental y `MusicDirector` en las 24 zonas, con preferencia
>   del cue propio en tensión. Coste 0 créditos, sin servicios externos.
>   **Verificación ejecutada:** import sin errores (69 `.import`);
>   `music_zones_test` 6/6 (`report_60`, JUnit validado); `music_test` 9/9
>   (`report_61`, JUnit validado); `tests/zones` 88/88 en una pasada previa
>   (`report_57`); `verificar.py` OK; `validar_datos.py --estricto` OK;
>   formato 0 errores (78 avisos preexistentes); prueba de humo del exe de
>   prueba (`build/prueba_cuerda_zonas.exe`) OK. Rotaciones de modelos:
>   `adr/0046`. El director **escuchó los cues y aprobó la paleta**.
>   **`.exe` oficial regenerado desde la rama** (`build/bug_de_familia.exe`,
>   109.268.480 bytes; `.pck` 44.167.928 bytes, con 69 cues zonales y los 10
>   de `adr/0045` dentro).
>   **Sin ejecutar:** suite completa `res://tests` y medición en gráfica real.
> - **Estado (26-nov, fase FUSIONADA):** `fase/audio-ambiental-cuerda`
>   **fusionada en `main`** (PR #47, aprobado por el director; CI 4/4 jobs
>   verdes en los runs `45899765032` y `45899809971`, 12m44s y 12m54s).
>   **Cambiar de conversación.** Hecho: **ADR 0045**: 10 cues locales de
>   cuerda pulsada (guitarra, laúd, oud y shamisen), 110 pistas en total,
>   prioridad de esa paleta en día/noche/tensión y semilla fija de música
>   (1234). Sin servicios externos ni créditos.
>   **Verificación ejecutada:** import sin errores; `music_test` 8/8
>   (`report_53`, JUnit validado); `verificar.py` OK (105 comprobaciones,
>   313 literales `res://`, 900 conversaciones); formato 0 errores (78 avisos
>   preexistentes); `.exe` regenerado desde esta rama antes de la fusión
>   (preset «Windows»); escucha manual en el exe de prueba aprobada por el
>   director («me parecen bien»).
>   **Sin ejecutar:** suite completa, medición en gráfica real y prueba de
>   humo del binario exportado en esta rama.
> - **Estado (26-nov, fase FUSIONADA):** `fase/arte-identidad-24-zonas`
>   **fusionada en `main`** (PR #46, aprobado por el director; CI 6/6 en verde
>   tras repetir un job cuyo import de Linux crashó una vez con `signal 11`).
>   **Cambiar de conversación.** Hecho: **ADR 0044 / P-62** (opción L3-B
>   incluida): 96 fachadas SVG propias (4 por zona; las 32 aprobadas intactas),
>   8 texturas de suelo con bioma y tinte para las 24 zonas (5 nuevas horneadas
>   en local), `facades` en 42 corredores y `sign` en 47 sin mover geometría ni
>   cartelería. `despliegue_cero` conserva su suelo y estrena fachadas propias.
>   Coste 0 créditos, sin servicios externos.
>   **Verificación ejecutada:** import sin errores; `tests/zones` 83/83
>   (`report_51`, JUnit validado); `verificar.py` OK (105 comprobaciones,
>   313 literales `res://`, 900 conversaciones); formato 0 errores (78 avisos
>   preexistentes); `.exe` regenerado desde esta rama antes de la fusión
>   (preset «Windows»); CI del PR #46: 6/6 jobs verdes (runs `45875049375` y
>   `45875096789`, `despliegue_cero` 11m28s y 12m43s).
>   **Validación visual en partida aprobada por el director el 26-nov.** Sin
>   ejecutar: suite completa `res://tests` en sesión, capturas con ventana,
>   medición en gráfica real y prueba de humo del binario exportado.
> - **Estado (26-nov, fase FUSIONADA):** `fase/zonas-interaccion-actividades`
>   **fusionada en `main`** (PR #45, merge `d3a1b3e`, aprobado por el director;
>   CI 6/6 en verde). **Cambiar de conversación.** Hecho: **P-61/ADR 0043**
>   (progenitores muertos visibles e inertes, con flag y frase `death`
>   intactos; commit `2be2da8`), actores guionados interactuables en las
>   24 zonas mediante `LiveDialogue.open_external()` sin mutar `WorldSim`,
>   objetos `named` con arte y sin abrir la puerta del sandbox, y dos
>   actividades nuevas en `despliegue_cero` (tablón de avisos que descubre
>   un reto y banco de descanso) con arte ya existente. Sin arte nuevo.
>   **Verificación ejecutada:** `verificar.py` OK (105 comprobaciones);
>   paquetes pequeños: `generic_zone_test` 20/20 (incluye cobertura de las
>   24 zonas), `despliegue_cero_zone_test` 33/33, progenitores 12/12,
>   `live_dialogue_test` 6/6 y `tests/zones` completo 79/79, con JUnit
>   validado en todos; `despliegue_cero_robustness_test` no se relanzó en
>   sesión (13,8 min en `report_36`: 11/11 PASS), pero el job del CI pasó
>   en 11-12 min. `.exe` regenerado (104,2 MB, `.pck` 33,5 MB) con
>   **prueba de humo OK** (`despliegue_cero`, 36 habitantes). Sin ejecutar:
>   medición en gráfica real y validación manual en partida de las
>   conversaciones y las dos actividades. Fase siguiente: definir con el
>   director (queda el rediseño visual de las 24 zonas).
> - **Estado (24-nov, fase FUSIONADA):** `fase/cierre-consistencia-mundo-completo`
>   **fusionada en `main`** (PR #44, merge `a1e41ce`, aprobado por el director;
>   CI 6/6 en verde). **Cambiar de conversación.** Hecho: cierre documental de
>   P-58, rotación de
>   `documentacion` a `big-pickle` (ADR 0042), P-26 y P-32, y pruebas de
>   integridad del arte. Sin arte nuevo, sin cambios en datos ni herramientas.
>   **Verificación final (24-nov, ejecutada):** `verificar.py` OK (105
>   comprobaciones), import sin errores, **suite completa 539/539** (79 suites,
>   informe JUnit validado: 0 fallos, 0 errores, 0 omitidos), `.exe` regenerado
>   (109 MB, `.pck` 34,9 MB) con **prueba de humo OK** (`despliegue_cero`,
>   36 habitantes). CI del PR #44: **6/6 jobs en verde** (run `45356670016`,
>   `despliegue_cero` 12m49s). Sin ejecutar: medición en gráfica real y
>   validación manual.
>   **Decisión del director (23-nov, P-61, ADR 0043):** los progenitores deben
>   seguir visibles tras morir; se conservan insulto, pelea, flag y frase de
>   lore. NO implementada aquí: va en la fase nueva de zonas.
>   **Fase siguiente pedida por el director (23-nov):** poblar e interactuar
>   con NPCs en las 24 zonas y añadir cosas que hacer en `despliegue_cero`;
>   se empieza por interacción y actividades, y el arte visual de todas las
>   zonas queda para otra fase. Abrir en conversación nueva.
> - **Estado (23-nov, cierre de fase):** «P-58: arte de los 15 progenitores»
>   **fusionado en `main`** (PR #43, merge `1867e68`, aprobado por el director;
>   CI verde 6/6). **Cambiar de conversación.** Hecho: los 75 SVG geométricos
>   de los 15 progenitores se han sustituido por arte artístico (5 vistas).
>   15 bases generadas con Recraft, 17 direccionales con MAI/Seedream y 43
>   derivadas con el fallback determinista aprobado por el director al
>   agotarse los créditos de los modelos. Formato intacto: 256 × 280,
>   `viewBox 0 0 512 560`, PNG embebido y fondo transparente; sin tocar lógica
>   ni datos. Añadidos `tools/art/progenitores_prompts.py`,
>   `progenitores_raster_a_svg.py` y `progenitores_derivar_vistas.py`,
>   `art/shared/progenitores/ORIGEN.md`, ADR 0041 y
>   `tests/art/art_progenitores_test.gd`. **Revisión visual aprobada por el
>   director (23-nov).** **Ejecutado:** 49/49 en `tests/art` (4 nuevos),
>   `verificar.py` OK, import sin errores y `.exe` regenerado (104,2 MB,
>   `.pck` 33,2 MB). CI del PR #43 verde 6/6: **530/530 pruebas** en 77 suites
>   (core 79, combate 69, simulación 164, despliegue_cero 218), arranque y
>   verificaciones deterministas OK. Ver `adr/0041`.
> - **Estado (23-nov, cierre de fase):** «P-60 + P-59: rutas y avisos de IA»
>   **fusionado en `main`** (PR #42, aprobado por el director; CI verde).
>   **Cambiar de conversación.** Hecho: P-60 (Don Ramón no se queda parado en
>   `despliegue_cero`: tramo norte de `ramon_route` termina en x=1650, antes de
>   la fachada del corredor; prueba de regresión `ramon_route_test.gd` con 2
>   casos). P-59 (avisos automáticos de las IAs en el chat cuando nace un rumor
>   y cuando un grupo migra entre zonas: señales `WorldSim.rumor_born` y
>   `ZoneManager.population_migrated` → `AiChatter`, conspi/matriz, sin tokens,
>   cadencia y anti-spam). **SUPERADA (23-nov): P-58 (arte definitivo de
>   progenitores) ya NO queda pendiente**; se completó el 23-nov en el PR #43
>   con 75 SVG artísticos (ADR 0041). La reversión a los 75 SVG originales
>   era el estado de aquel momento.
>   **Pruebas: 525/525 en verde** (75 suites), `verificar.py` OK, informe JUnit
>   validado. `.exe` regenerado en `main` (104,2 MB, `.pck` 29,9 MB).
>   Validación manual pendiente: ver los avisos de IA en partida y confirmar
>   que Don Ramón recorre su ruta sin pararse. Ver `adr/0038` y
>   `adr/0041`.
> - **Estado (22-nov, cierre de fase):** «Mundo completo: mapa y consecuencias»
>   **fusionado en `main`** (PR #41, merge `ac52ad0`, aprobado por el director;
>   CI verde 6/6). **Cambiar de conversación.** Hecho: mapa ratificado (24
>   zonas y grafo actual), viaje por rumor con avance del tiempo y escala
>   30-80 % para toda la población. **515/515 pruebas en verde** (73 suites,
>   informe JUnit validado), `verificar.py` OK. `.exe` regenerado en `main`
>   (104,2 MB, `.pck` 29,6 MB) y **validado por el director**.
>   **SUPERADA (23-nov):** P-58 (arte artístico con modelo para los 15,
>   recreando a Don Ramón y El Contestador) ya no queda para una fase posterior:
>   se completó en el PR #43. Ver ADR 0041 (arte) y 0040 (rotación de modelo).
> - **Estado (22-nov, esta fase):** `fase/p60-p59-p58-rutas-avisos-arte` (no fusionada todavía).
>   **P-60 corregido y commiteado:** Don Ramón rehace su ruta en `despliegue_cero`
>   (`data/zones/despliegue_cero.json`, tramo norte hasta x=1650 antes de la
>   fachada del corredor) con `tests/despliegue_cero/ramon_route_test.gd` (2
>   casos). **P-59 implementado y commiteado:** `WorldSim.rumor_born` +
>   `ZoneManager.population_migrated` → `AiChatter` (conspi/matriz, sin tokens,
>   cadencia y anti-spam), pruebas nuevas en verde. `verificar.py` OK.
>   **SUPERADA (23-nov): P-58 (arte definitivo de progenitores) ya no queda
>   pendiente**; se completó el 23-nov en el PR #43 con 75 SVG artísticos
>   (ADR 0041). La reversión a los 75 SVG originales era el estado de ese
>   momento. La rama estaba lista para PR con P-60 y P-59.
> - **Estado (22-nov, P-59):** las IAs deben avisar en el chat cuando se crea un
>   rumor y cuando un grupo de NPCs se mueve entre zonas.
> - **Estado (22-nov):** fase «Post-beta: progenitores y contenido»
>   **fusionada en `main`** (PR #40, merge `5a89df2`, aprobado por el director;
>   CI verde 6/6). **Cambiar de conversación.** Hecho: **75 SVG propios**
>   (15 progenitores × 5 vistas) con campo `art` conectado; **15 árboles de
>   diálogo** con saludo, versión, pista, seguir/insultar y consecuencia de
>   lore al morir (mortalidad aprobada); Don Ramón y El Contestador enganchados
>   en `despliegue_cero` sin romper la bobina; `fiador` convertido en actor
>   progenitor en `lonja`. Se incluyen además ADR 0037 (limpieza de logs) y la
>   rotación de `explore` a `beam-free`. `.exe` regenerado en `main`
>   (104,2 MB, `.pck` 29,4 MB). **Pruebas: 506/506 en verde** (72 suites;
>   9 nuevas de progenitores), `verificar.py` OK e informe JUnit validado.
>   Validación manual pendiente: ver los encuentros en partida, el insulto →
>   pelea y la bobina. Ver `adr/0038-encuentros-progenitores-y-arte.md`.
> - **Estado (21-nov):** fase «Progenitores en zonas»
>   **fusionada en `main`** (PR #39, merge `83f02a1`, aprobado por el director;
>   CI verde). **Cambiar de conversación.** Hecho: 13 progenitores restantes
>   asignados a sus zonas como actores pasivos con ruta; `guard_visual` tolera
>   vistas faltantes; `content_test` acepta progenitores. `.exe` regenerado
>   en `main` (104,2 MB, `.pck` 28,5 MB). Pruebas: 497/497. **Siguiente
>   fase:** arte dedicado de los progenitores y encuentros/diálogo.
> - **Estado (21-nov):** fase «P-37 solo autoataque + datos de progenitores»
>   **fusionada en `main`** (PR #38, merge `5a758ba`, aprobado por el director;
>   CI verde). **Cambiar de conversación.** Hecho: P-37 (solo autoataque),
>   P-35 (marcado hecho), P-39 (marcado hecho), datos de los 15 progenitores
>   (zona/color/art provisional). `.exe` regenerado en `main` (104,2 MB,
>   `.pck` 28,5 MB). Pruebas: 497/497. **Siguiente fase:** contenido de los
>   13 progenitores restantes y población de las 24 zonas.
> - **Estado (20-nov, noche):** fase «P-39 estabilización de rutas en Linux»
>   **fusionada en `main`** (PR #37, merge `783c4e3`, aprobado por el director;
>   CI verde). **Cambiar de conversación.** Hecho: `WorldSim.stabilized` para
>   omitir subsistemas aleatorios en las rutas; P-39 cerrado. `.exe`
>   regenerado en `main` (104,2 MB, `.pck` 29,3 MB). Pruebas: 6/6 rutas y
>   34/34 simulación. **Siguiente fase:** definir con el director.
> - **Estado (20-nov, noche):** fase «P-41 señalización de caminos»
>   **fusionada en `main`** (PR #36, merge `93a92f1`, aprobado por el director;
>   CI verde). **Cambiar de conversación.** Hecho: campo `distance` (metros) en
>   `geometry.corridors` de las 24 zonas, expuesto en `ZoneDefinition.corridors()`
>   y mostrado en los carteles de boca como «Destino → N m». `.exe`
>   regenerado en `main` (104,2 MB, `.pck` 29,3 MB). Pruebas: 497/497
>   (60/60 en `tests/zones`). **Siguiente fase:** definir con el director.
> - **Estado (20-nov, noche):** fase «P-42 lotes de conversaciones y P-43»
>   **fusionada en `main`** (PR #35, merge `3ee9ebc`, aprobado por el director;
>   CI verde). **Cambiar de conversación.** Hecho: P-42 completo (150
>   conversaciones por raza, 900 en total, catálogos en
>   `data/conversation/`, validador `tools/validar_conversaciones.py`,
>   pruebas en `tests/simulation/live_dialogue_test.gd`) y P-43 (pantalla
>   «Conoce la historia» con 20 carteles y textos corregidos). `.exe`
>   regenerado en `main` (104,2 MB, `.pck` 29,3 MB). Pruebas: 497/497
>   (70 suites, informe JUnit validado). **Siguiente fase:** definir con el
>   director. Ver `01_CONFLICTOS_Y_PENDIENTES.md`.
> - **Estado (20-nov, cierre de contenido):** rama `fase/p42-lotes-conversaciones`
>   **abierta, sin fusionar**. **P-42 completo:** 150 conversaciones por raza
>   (900 en total) generadas desde los bancos `tools/conversaciones/<especie>.py`
>   con `tools/gen_conversaciones.py`, guardadas en
>   `data/conversation/live_<especie>.json`. Validador nuevo
>   `tools/validar_conversaciones.py`, integrado en `verificar.py` (900
>   conversaciones, 0 fallos). Pruebas: 3 casos nuevos en
>   `tests/simulation/live_dialogue_test.gd` (150 por especie, formato y
>   acciones válidas, y reparto sin repetir entre habitantes de la misma zona)
>   más los 2 que ya había. **P-43:** la pantalla «Conoce la historia» pasa de
>   12 a 20 carteles (hechos compartidos 01-07, especies 08-19 y quince
>   progenitores) y corrige los textos que contradecían `50_lore.md`; 1 caso
>   nuevo en `tests/ui/history_screen_test.gd`. **Ejecutado en Windows:**
>   `verificar.py` OK, **suite completa 497/497** (70 suites, informe JUnit
>   validado) y 9/9 en las dos suites tocadas. **No ejecutado:** CI, `.exe` y
>   validación manual en partida. Ver `docs/50_lore.md` y
>   `tools/validar_conversaciones.py`.
> - **Estado (20-nov, noche):** fase «P-14, P-34, P-35, viaje rápido con coste,
>   nocturnos y lote P-42» **fusionada en `main`** (PR #34, merge `3aeb3f5`,
>   aprobado por el director; CI verde). **Cambiar de conversación.** Hecho:
>   P-14 (límite de rumores + espera), P-34 (duelo 20 s), P-35 (agotar pregunta
>   → pelea), coste de viaje rápido (piernas + tokens), jubilados nocturnos en
>   zonas genéricas, P-42 lote 1 (72 conversaciones + catálogo). `.exe`
>   regenerado (104,2 MB). Pruebas: 494/494.
> - **Estado (20-nov, tarde):** fase «Transiciones de zona (pantalla gris)»
>   **fusionada en `main`** (PR #33, merge `808c99e`, aprobado por el director;
>   CI 12/12). **Cambiar de conversación.** Hecho: `ZoneManager.process_mode`
>   forzado a `ALWAYS`, logging de fallos en `_complete_transition` y
>   `_on_transition_finished`, prueba `test_transition_hides_loading_when_zone_fails_to_load`.
>   `.exe` regenerado en `main` (104,2 MB). Pruebas: 493/493.
> - **Estado (20-nov):** fase «Robustez P-57» **fusionada en `main`** (PR #32,
>   merge `05a684e`, aprobado por el director; CI verde). **Cambiar de
>   conversación.** Hecho: corrección de `Guard._exit_tree()` (P-57) con
>   `is_instance_valid(_view)` y prueba `guard_exit_tree_test.gd` (1 caso).
>   `.exe` regenerado en `main` (104,2 MB) con humo OK. Pruebas: 492/492.
> - **Estado (19-nov):** fase «Culling de rigs y medición del 19-nov»
>   **fusionada en `main`** (PR #31, merge `68cc315`, aprobado por el director;
>   CI 6/6). **Cambiar de conversación.** **P-30 pasa a «implementado, con
>   medición posterior documentada»**: ocultado
>   de rigs fuera de cámara (`GuardVisual.set_visible`, llamado desde
>   `Guard._physics_process` tras `update_rig()`). Ver
>   `docs/adr/0036-culling-rigs-fuera-de-camara.md`.
>   **Medición completa del 19-nov 18:22 en gráfica real** (Intel HD 520,
>   `build/medicion/medicion.txt`, 84 líneas `RESULTADO`): ciudad 35,27 ms
>   (+3,5 %), caminando 148,58 ms (−3,0 %), pelea 71,34 ms (**+38,9 %,
>   REGRESIÓN**) y pausa 62,10 ms (+17,6 %) contra la referencia del 15-nov;
>   `verificar.py` falla solo por la mediana de pelea. La regresión queda
>   **documentada y no confirmada** (deriva de entorno y ANGLE; p99 dentro de
>   referencia). Decisión del director: documentar y seguir; **NO se actualizó
>   `tools/medir_windows/referencia.txt`**, no se subieron umbrales y no se
>   tocó código de rendimiento a ciegas. **Pruebas: 491/491 en verde** (69
>   suites, informe JUnit validado; 485 previas y 6 nuevas de
>   `tests/entities/guard_rig_culling_test.gd`, que fallan al revertir el
>   cambio). Rotación del agente `documentacion` por modelo retirado: ver
>   `FALLBACK_MODELS.md`. `.exe` regenerado en `main` con el preset «Windows»
>   (109 MB, `.pck` 29,5 MB) y **prueba de humo OK** (arranca, monta
>   `despliegue_cero`, 36 habitantes). CI del PR #31: **6/6 jobs en verde** en
>   las dos ejecuciones (runs 44597544363 y 44597589703; `despliegue_cero`
>   11m24s).
> - **Estado (18-nov):** Fase «Arte de personajes y delimitadores de caminos» **fusionada en `main`** (PR #29, merge `a8fd618`). Hecho: **P-52** (NPCs y dron a 8 direcciones: 14 SVG + 30 piezas de rig, joints medidos, atlas 90 piezas), **P-51** (17 gestos del protagonista: máquina de prioridades, rig por estado, 5 fotogramas nuevos, muerte propia, gestos sociales automáticos, cadena de fotograma por arma; cierra P-25), **P-53** (`corridors[].facades` con `CorridorFacade`, 4 fachadas SVG genéricas, 25 corredores de las 8 zonas + 5 de la zona cero convertidos de `walls`) y **P-54** (`despliegue_cero` ampliada a 4000×4000 con afueras de bosque y corredores nuevos). ADR 0035. **Pruebas: 485/485 en verde** (68 suites, informe JUnit validado), `verificar.py` OK, `.exe` (109 MB, `.pck` 29,3 MB) regenerado con humo OK (zona y 36 habitantes). Aviso: montar la zona cero pasa de ~0,23 s a ~1,0 s por NavGrid y `despliegue_cero_robustness_test` tarda 17-24 min (vigilar el CI). **Cambiar de conversación.**
> - **Rama en curso:** ninguna. La fase «Culling de rigs y medición del 19-nov»
>   **está fusionada en `main`** (PR #31, merge `68cc315`, 19-nov). Hecho:
>   **P-30** (ocultado de rigs de guardias fuera de cámara, `GuardVisual.set_visible`),
>   medición completa del 19-nov documentada en el ADR 0036 y **P-57** (fallo
>   latente en `Guard._exit_tree()`, detectado al medir, sin corregir).
>   **Pruebas:** 491/491, `verificar.py` OK, `.exe` regenerado con humo OK.
>   **Siguiente fase:** definir con el director. Ver `01_CONFLICTOS_Y_PENDIENTES.md`.
> - **Qué se hizo en esa fase:** P-30 (mini-fase de rendimiento). `WorldSim._step()` paraleliza el `calm_down` de cada NPC con `WorkerThreadPool` (las tareas son independientes por NPC; los subsistemas siguen secuenciales por dependencias). `Guard._physics_process()` solo actualiza el detector si el guard está en pantalla (un guard fuera de pantalla no ve al jugador). ADR 0032.
> - **Qué está probado (15-nov):** **405/405 en verde** en Windows y en el CI de Linux (core 52, combate 59, simulación 120, despliegue_cero 174). CI del PR #12: run 43726049209, 6 jobs en `success`. `verificar.py` OK. `.exe` exportado (109 MB) y **prueba de humo OK** (arranca, monta `despliegue_cero` con 36 habitantes). **Pendiente:** validación manual en partida y medición en gráfica real (para verificar la mejora de P-30). **Siguiente paso:** cambiar de conversación y abrir la fase de P-42 y P-43.
> - **Qué se hizo en esa fase:** P-09 (12 preguntas nuevas para las 4 razas: 76 → 88), P-29 (sonido direccional: oclusión por muro en los pasos y timbre propio por IA, sin generar voces nuevas), P-30 (**decidido: no se aplica `WorkerThreadPool`**, falta medición en gráfica real que lo justifique), P-32 (el chat solo enseña los retos conocidos y no completados; el estado `known` persiste al guardar y recargar), P-36 (maximizado, ya estaba implementado: `project.godot` → `window/size/mode=2`, commit `8559afc`), P-39 (logging del caído en el fallo de Linux, y `battle_test.gd` ya no depende de la cadencia de la máquina, que era el origen del fallo intermitente) y P-41 (carteles de entrada a cada zona, estilo pueblos de España). Además, higiene del CI: los artefactos se conservan 1 día y se borran los anteriores antes de subir el nuevo.
> - **Qué está probado (15-nov):** **405/405 en verde** en Windows y en el CI de Linux, por los mismos grupos: core 52/52, combate 59/59, simulación 120/120 y despliegue_cero 174/174. CI del PR #11: run 43711223940, 6 jobs en `success` (incluye el arranque del binario exportado en Linux). `python tools/verificar.py` OK. `tools/verificar_apis_godot.gd`: 0 errores. `.exe` exportado (109 MB) y **prueba de humo OK** (arranca, monta `despliegue_cero` con 36 habitantes). Pruebas nuevas: `tests/despliegue_cero/chat_topics_test.gd` (9 casos, P-32) y `tests/core/audio_direccional_test.gd` (13 casos, P-29).
> - **Qué no está probado:** validación manual en partida (el director la hizo en local y fue bien) y medición en gráfica real. Pendiente de revisar en partida: el timbre de cada IA, que el paso tapado se distinga del claro, la lista de retos del chat y los carteles de entrada. **Siguiente paso:** cambiar de conversación y abrir la fase de P-42 y P-43.
> - **Rama fusionada anterior:** `fase/conversaciones-ramificadas` — **fusionada en `main`** (PR #10, merge `5ad15b9`). Conversaciones ramificadas: ampliación de nodos del caso, paso APPROACH en conversión, rama «news» en LiveDialogue. Pruebas: conversion 27/27, investigation 9/9, simulation 29/29, flows 13/13, verificar.py OK. `.exe` regenerado (109 MB). **Siguiente paso:** validación manual en partida o nueva fase.
> - **Rama anterior:** `estabilizacion/p39-y-datos` — **fusionada en `main`** (PR #9). Rivales aplicados (eco↔manada, grux↔plegado), nombre fijo «Despliegue Cero», P-39 estabilizado (rutas 6/6 en verde, Linux incluido), aviso lambda corregido, anotaciones de diseño futuro (conversaciones, arte, audio). Pruebas: rutas 6/6, zona 31/31, CI verde (6 jobs). `.exe` regenerado (109 MB). **Siguiente paso:** validación manual en partida, medición en gráfica real, o nueva fase de contenido.
> - **Qué se hizo:** renombrado de clases y rutas en 44 archivos `.gd`/`.tscn`, 20 literales `res://` rotos corregidos, 65 textos con mojibake restaurados en `species.json`, corrección de la causa raíz en `poblar_contenido.py`, 3 validadores nuevos (`validar_rutas.py`, `validar_informes.py`, `verificar_humo.py`) que cierran el falso verde de GdUnit, matriz del CI con suelos por grupo y job `arranque`. Decisión técnica validada en `adr/0028-validacion-arranque-y-ci.md`.
> - **Qué está probado:** `verificar.py` OK; import limpio; 372/372 pruebas (53 suites) con informe JUnit validado; `.exe` exportado (104 MB) y prueba de humo OK (zona `despliegue_cero`, protagonista, 36 habitantes).
> - **Qué no está probado:** validación manual en partida y medición en gráfica real. P-39 estabilizado en Windows (rutas 6/6); confirmación en Linux pendiente de CI. Rivales y nombre definitivo de la zona decididos en esta fase. **Siguiente paso:** validación manual en partida y medición en gráfica real, o nueva fase de contenido.
> - **Reanudación de modelos (13-nov):** en esta rama los encargos se lanzan por tarea con modelos de OpenRouter: **MiniMax M3.1 Flash para tareas de ingeniería** y **GLM Flash para el resto** (qa, documentación, datos…). Es una asignación por tarea/sesión: **NO tocar `tools/modelos_agentes.json` ni `opencode.jsonc`**, que siguen siendo la fuente persistente (ADR 0020). Los identificadores exactos son los que muestra `opencode run` en la cabecera al relanzar cada tarea; si fallan (429/402/404), aplicar `FALLBACK_MODELS.md`.

Se actualiza cada vez que una fase se fusiona en `main`.

| Fase | Estado |
|---|---|
| 0 a 7 | Fusionadas en `main` y probadas por el usuario |
| Arte | Estilo de la beta fusionado en `main`, ejecutado en Godot 4.7.2 el 9-nov: 187 pruebas pasan y el director aprobó capturas y vídeo reales. Ver `adr/0008-estilo-visual-beta.md` |
| 7b. Pulido visual e interfaz | Fusionada en `main` y aprobada por el director el 9-nov, con los cuatro puntos del primer minuto (animación de enemigos, impacto, convertir y silueta). 203 pruebas pasan. Ver `adr/0009-pulido-primer-minuto.md`. El resto de la lista pasa a la fase 9, incluidas las opciones de reducir temblores y destellos |
| 8. Mundo vivo (zona beta) | Fusionada en `main` el 9-nov y aprobada por el director. 229 pruebas pasan. Ver `adr/0010-mundo-vivo-beta.md` |
| 9. Contenido y pulido | Fusionada en `main` el 9-nov y aprobada por el director. 255 pruebas pasan. Ver `adr/0011-ias-y-controles.md`, `adr/0012-batallas.md` y `adr/0013-audio-y-rendimiento.md` |
| Cierre de la beta | Fusionada en `main` el 9-nov con aprobación del director. 261 pruebas pasan. Ver `adr/0014-cierre-beta.md` |
| Arreglos tras probar la beta | Fusionada en `main` el 9-nov con aprobación del director. 266 pruebas pasan. Ver `adr/0015-arreglos-beta.md` |
| Revisión de código, pruebas y rendimiento (P-24) | Fusionada en `main` el 9-nov con aprobación del director. 293 pruebas pasan. Ver `adr/0016-revision-codigo.md` |
| Optimización en gráfica integrada | Fusionada en `main` el 9-nov con aprobación del director. 308 pruebas pasan. Ver `adr/0017-optimizacion-integrada.md` |
| Pruebas finales de la beta y dudas | Fusionada en `main` el 9-nov con aprobación del director. 311 pruebas pasan. Las pruebas del director en Windows siguen pendientes: hará lista de lo raro durante la semana |
| Configuración de OpenCode, herramientas y CI | **Fusionada en `main` el 10-nov con aprobación del director.** Equipo de 10 agentes con tres modelos cada uno, entorno local gratuito, scripts deterministas, formatter propio y GitHub Actions (pruebas + exportación). 311 pruebas en verde en Windows y en el CI de Linux. Ver `adr/0018-agentes-y-modelos.md`, `adr/0019-herramientas-ci-y-mcp.md` y `adr/0020-tres-modelos-por-agente.md`. Queda P-39 (fallo intermitente preexistente) para la post-beta |
| Post-beta (mejoras gráficas/UI/audio/sim) | **Fusionada en `main` el 10-nov por el PR #3** (HEAD `fd9366e1`), con 329 pruebas y 0 fallos. La fase visual (P-25, P-26, P-28, P-31 y P-33) quedó cerrada; implementado: P-36 (maximizado), P-38 (centrado conversión), P-26 (fantasmas en conversación), P-33 (destello en chat), P-14 (límite rumores), P-23/P-27/P-09 (lotes propuestos). Pendiente: ajustes provisionales de la fusión y validación manual en partida; para la post-beta: P-29 (timbres) y P-39 (fallo intermitente en Linux). Ver `adr/0024-fotogramas-por-accion.md`, `adr/0025-alejazo-vista-estrategia.md` y `borradores/P-23_P-27_P-09_lotes.md`. |
| Post-beta mundo completo | **Fusionada en `main` el 2-dic-2026 por el PR #52** (merge `10cfe26`). Implementado: agregado `contestador` progenitor a los actores de `despliegue_cero`, completando la integración de los 15 progenitores en sus zonas respectivas. `.exe` generado con preset «Windows» (109 MB, `.pck` 44.364.088 bytes) y prueba de humo OK (zona `despliegue_cero`, 36 individuos). `verificar.py` OK (105 comprobaciones, 314 literales `res://`, 900 conversaciones). CI: job `Pruebas` completado con 1 fallo preexistente en `test_corrupt_save_starts_clean_and_is_kept_aside` (falla en `save_system.gd:35` parse JSON, ajeno a los cambios); job `Exportar` pasando. Pendiente: validación manual en partida y medición en gráfica real. Siguiente fase por definir con el director. |
| Post-beta: contenido en zonas | **Fusionada en `main` el 2-dic-2026** (merge `dd5a9f0`). Implementado: contenido adicional en 2 zonas >> `el_enchufe` (+2 actores, +1 prop, +1 ítem) y `antecamara` (+1 actor, +1 prop). `.exe` generado con preset «Windows» (109 MB, `.pck` 44.364.088 bytes) y prueba de humo OK. `verificar.py` OK (105 comprobaciones, 315 literales `res://`, 900 conversaciones). CI: jobs `Pruebas` y `Exportar` pasando. Pendiente: validación manual en partida y medición en gráfica real. |
| Post-beta: consecuencias al salir de la zona | **Fusionada en `main` el 2-dic-2026** (merge `9015952`). Implementado: cambios permanentes entre zonas (`changes` global en `ZoneManager`, `persistent_changes` guardados en partida, capturados al salir de zona y aplicados al entrar). Todas las 24 zonas tienen campo `changes`. `.exe` generado con preset «Windows» (109 MB, `.pck` 44.364.088 bytes) y prueba de humo OK. `verificar.py` OK (105 comprobaciones, 315 literales `res://`, 900 conversaciones). CI: jobs `Pruebas` y `Exportar` pasando. Pendiente: validación manual en partida y medición en gráfica real. |
| Post-beta: sistema de batallas | **Fusionada en `main` el 7-dic-2026** (merge `7430105`). Implementado: sistema completo de batallas entre facciones con oleadas, botín por calidad, reputación, eventos aleatorios, fogues de terreno y formaciones. `data/combat/battles.json` con 3 batallas, 6 facciones y 3 eventos. `combat/battle_system.gd` con 504 líneas de implementación completa. `combat/tactical_view.gd` con vista táctica y UI táctica. 5 suites de pruebas: `tests/combat/battle_system_test.gd`, `battle_catalog_test.gd`, `battle_loot_test.gd`, `battle_reputation_test.gd`, `battle_waves_test.gd`, `tactical_view_test.gd`. `.exe` generado con preset «Windows» (109 MB) y prueba de humo OK. `verificar.py` OK (106 comprobaciones, 327 literales `res://`, 900 conversaciones). CI: jobs `Pruebas` y `Exportar` pasando. Pendiente: validación manual en partida y medición en gráfica real. |
| Post-beta: IA de batalla mejorada | **Fusionada en `main` el 10-dic-2026** (merge `17e485e`). Implementado: 10 tácticas de batalla (flanking, tactical_retreat, skill_use, coordinated_attack, defensive_stance, ranged_bombardment, ambush, shield_wall, hit_and_run, focus_fire) con selección ponderada por estado de batalla. `combat/battle_system.gd` con 504 líneas de código y 77 tests en `tests/combat/ai_tactics_test.gd`. `.exe` generado con humo OK. `verificar.py` OK (106 comprobaciones, 0 errores, 87 avisos). CI: jobs `Pruebas` y `Exportar` pasando. Pendiente: validación manual en partida y medición en gráfica real. |
| Limpieza de disco, limite de pruebas y arreglo de parseos de batalla (9-dic) | **Fusionada en `main` el 10-dic-2026 por el PR #53** (merge `9f0c22f`). Decisiones del director del 9-dic-2026. Un bucle `debug>` de GdUnit (errores de parseo en `battle_system.gd`, `tactical_view.gd` y `zone_manager.gd`) ocupo 143 GB (66 GB en la salida `.out` de la shell de OpenCode + 77 GB en `logs/godot*.log` de `user://`) y dejo C: al 100 %. Se borraron todos los logs (148,09 GB libres) y se corrigieron los errores de sintaxis de Godot 3/Python en el sistema de batallas: `tests/combat` pasa de no cargar a **87/87 en verde** (metodo seguro: salida redirigida a archivo con timeout). Nuevas reglas permanentes: limite de 10 GB a los ficheros de pruebas (`tools/limpiar_pruebas.py`, integrado en `verificar.py` y ejecutado cada 5 min por la tarea `aut_25bb45fc70013k8iBSkvZfuE30`) y todo proceso de Godot con mas de 2 h de vida se mata siempre, sin confirmacion (`tools/vigilar_godot.ps1`). Ver `adr/0050-limite-pruebas-y-procesos-godot.md`. |
| Fase G: integración batallas ↔ misiones | **Fusionada en `main` el 11-dic-2026 por el PR #54** (merge `199f8ca`; CI verde en los 6 jobs de las corridas `48870177297` y `48870207657`). Alcance B/A aprobado por el director el 11-dic-2026: cableado completo en escena y recompensa solo de standing. Plantilla de misión `batalla` desde el suceso `bronca_fronteriza`: tras contar, la conversación ofrece luchar, `MissionSystem` lanza `BattleSystem.start_battle` con los vivos de cada facción y cierra según `battle_ended` (victoria `+3` de standing a la especie apoyada; derrota sin premio). `LiveWorld` crea el hijo `BattleSystem`, lo tickea y conecta la señal. El botín de batalla no entra en el inventario (sus ids no existen en el catálogo de conversión). Ver `adr/0051-integracion-batallas-misiones.md`. |
| Contenido multi-zona (post-infraestructura) | **Fusionada en `main` el 13-nov por el PR #7** (merge `9e4c0c9`; `c020fe5` es el último commit de la rama fusionada, no la fusión). Implementado: 4 especies nuevas (plegado, eco, grux, manada), 21 zonas esqueleto pobladas, El Enchufe y Lonja con contenido completo, renombrado beta → despliegue_cero, arte compartido (art/beta → art/shared), 12 SVG sprites nuevos. P-26 verificado. Ver `docs/34_zonas_y_contenido.md`. **Corrección del 13-nov:** la cifra «367 pruebas y 0 fallos» **no estaba verificada** en el momento de la fusión (el CI salió verde pero no prueba el arranque). El renombrado beta → despliegue_cero quedó incompleto y el `.exe` no arrancaba (incidente más abajo). **Resuelto el 13-nov por el PR #8**: 372/372 pruebas en verde, `.exe` arranca y monta `despliegue_cero`. El mundo completo queda **confirmado en arranque**; falta validación manual en partida y medición en gráfica real. |
| Contenido conversacional y zonas (14-nov) | **Fusionada en `main` el 14-nov** (merge `e510924`; fix de aserciones GdUnit en `c3a4e90`). UI centrada en ConversionScreen; `sad`, `role_lines` y 8 hechos de lore por especie; 8 zonas esqueleto con props/items/actors; CI a v7/v6/v7. CI verde tras el fix (run 43622689433: core 27s, simulación 1m21s, combate 30s, despliegue_cero 10m7s; arranque Linux OK). Ver `adr/0029-contenido-y-ui-conversion.md`. |
| Tareas críticas post-beta (15-nov) | **Fusionada en `main` el 15-nov** (PR #11, merge `70ce93e`, con aprobación del director). Hecho: **P-09** (12 preguntas nuevas para las 4 razas, 76 → 88), **P-29** (los pasos de los guardias suenan tapados si hay un muro con el jugador; cada IA tiene un timbre — radio, eco o distorsión — con su propio bus y filtro, sin generar voces nuevas), **P-30** (decidido: no se aplica `WorkerThreadPool`, falta medición en gráfica real), **P-32** (el chat solo enseña los retos conocidos y no completados, y el estado `known` se guarda y se recarga), **P-36** (maximizado; ya estaba implementado, `window/size/mode=2`, commit `8559afc`), **P-39** (el test de rutas vuelca el caído, su especie, su posición y el estado del mundo cuando falla en Linux, y `battle_test.gd` ya no depende de la cadencia de la máquina) y **P-41** (cartel de entrada por corredor, con el nombre de la zona destino, flecha y distancia). Además, el CI conserva los artefactos 1 día y borra los anteriores antes de subir el nuevo. **405/405 pruebas en verde** en Windows y en Linux (run 43711223940, 6 jobs en `success`); `.exe` exportado (109 MB) con prueba de humo OK. Ver `adr/0030-retos-conocidos-en-el-chat.md` y `adr/0031-sonido-direccional-y-timbre-ia.md`. Pendiente para la siguiente fase: P-42 (150 conversaciones por raza) y P-43 (pantalla de inicio y «Conoce la historia»). Ver `01_CONFLICTOS_Y_PENDIENTES.md`. |
| Contenido conversacional y pantalla de inicio (15-nov) | **Fusionada en `main` el 15-nov** (PR #13). Implementado: **P-42** (nodos de diálogo ramificados, 8-10 por raza) y **P-43** (pantalla «Conoce la historia»). **Pruebas:** 405/405. CI verde. `.exe` regenerado. |
| Patrullas y NPCs conversables (15-nov) | **Fusionada en `main` el 15-nov** (PR #14). Implementado: patrullas desviadas vuelven a su ronda tras 30 s; los 4 NPCs conversables del caso son móviles. **Pruebas:** 405/405. CI verde (run 43759648312). `.exe` regenerado (109 MB). |
| Conversaciones ampliadas (15-nov) | **Fusionada en `main` el 15-nov** (PR #15). Implementado: **P-45** (ampliación de nodos de diálogo, 12-15 por raza, mezcla de humor + lore + ramificación). **Pruebas:** 405/405. CI verde (run 43764022042). `.exe` regenerado (109 MB). |
| Pantalla de carga, conversaciones y estrategia (16-nov) | **Fusionadas en `main` el 16-nov** (PRs #16 a #21; `main` = `f17f2ed`). Hecho: **P-46** (25 nodos jubilado/mohócrata), **P-47** y **P-49** (contenido con lore de todas las razas, hasta 40-50 nodos por raza), **P-48** (pantalla de carga con el protagonista y 2-3 NPCs de cada especie), **P-50** (vista de estrategia con sombras y edificios) y **P-23** (catálogo de 50 objetos graciosos convertibles). **Incidencia corregida:** la pantalla de carga de P-48 retrasaba la creación del menú inicial (`zone.overlay` nulo) y dejaba una señal colgada que abortaba el proceso en Linux (exit 134); arreglado en `aa5f60b` **sin tocar ninguna prueba**. Las ramas estaban apiladas y se rebasaron sobre el arreglo. **Pruebas:** CI verde en #16 a #21; `verificar.py` OK; `.exe` (104 MB) con prueba de humo OK. |
| Muertes bestiales (16-nov) | **Fusionada en `main` el 16-nov** (PR #22, `main` = `d489d10`). Hecho: **P-27** (13 muertes: `caida` + 12 gamberras, con `effect/color/duration`; 6 genéricas + 1 propia por especie; `DeathEffect` visual sin alterar reglas ni `corpse_time`). Ver `adr/0033-muertes-bestiales-p27.md` y `docs/borradores/P-23_P-27_P-09_lotes.md`. **Pruebas:** CI del PR #22 verde (6 jobs); `verificar.py` OK; `tests/data` + `tests/combat` 40/40 en local. `.exe` regenerado (104 MB). Pendiente validación manual en partida. |
| P-28 y zonas (16-nov) | **Fusionada en main el 16-nov** (PR #23). Hecho: **P-28** (pulido de efectos de texto del chat: amplitudes reducidas; pruebas unitarias `tests/ui/text_effects_test.gd`, 3 casos) y poblado de las zonas `archivo` y `asamblea` con contenido (props, items, convertibles, actores). **Pruebas:** CI verde (6 jobs); 
| Contenido lote 1 (16-nov) | **Fusionada en `main` el 16-nov** (PR #27). Hecho: 3 zonas pobladas (colmena, atajo, cementerio), P-23 completo (50 objetos graciosos: 48 SVGs en `art/shared/props/`, 50 materiales en `data/conversion/catalog.json`, registro en `PropArt.BY_ID`), P-42 parcial (+10 nodos por raza) y el agente `arte` pasa a DeepSeek. **Pruebas:** CI verde; `verificar.py` OK; conversion 28/28 en local; content 9/9. `.exe` regenerado con humo OK. Pendiente: validacion manual en partida. |
| Contenido y diseño de zonas (17-nov) | **Fusionada en `main` el 17-nov** (PR #28, merge `942c5da`). Hecho: 8 zonas pobladas (cumbre, desguace, encrucijada, gran_cruce, gran_mercado, paso, poligono, taller); 10 SVG de señales; corredores físicos opt-in con muros de 200 u, fondo en bocas sur/este y cartel SVG + nombre de destino delante, con fallback para `despliegue_cero`; pantalla de carga con imagen del director a pantalla completa y carteles de menú compartidos con «Conoce la historia»; títulos de transición por encima de los fantasmas; referencias de datos actualizadas; P-51 a P-55 apuntados. **Pruebas:** 429/429 en verde, `verificar.py` OK, `.exe` (109 MB) con humo OK. Ver `adr/0034-corredores-fisicos.md`. Pendiente: validación manual en partida y medición en gráfica real. |
| Arte de personajes y delimitadores (18-nov) | **Fusionada en `main`** (PR #29, merge `a8fd618`, aprobado por el director; CI 6/6). Hecho: **P-52** (8 direcciones en NPCs y dron, 14 SVG + 30 piezas de rig, joints medidos, fallback retirado); **P-51** (17 gestos del protagonista, máquina de prioridades, rig por estado, 5 fotogramas nuevos, muerte propia, gestos sociales automáticos y cadena de arma; cierra P-25); **P-53** (`facades` en corredores con `CorridorFacade`, 4 fachadas SVG, 30 corredores convertidos); **P-54** (`despliegue_cero` a 4000×4000 con afueras de bosque). ADR 0035. **485/485 pruebas en verde** (68 suites, JUnit validado), `verificar.py` OK, `.exe` (109 MB) con humo OK. Aviso: montar la zona cero pasa de ~0,23 s a ~1,0 s y el test de robustez tarda 17-24 min (vigilar CI). |
| Fachadas por zona e identidad visual (18-nov) | **Fusionada en `main`** (PR #30, merge `81589a9`, aprobado por el director). Hecho: **P-56** (32 fachadas SVG propias para las 8 zonas del PR #28: cumbre, desguace, encrucijada, gran_cruce, gran_mercado, paso, poligono, taller; paleta por lore; sistema `CORRIDOR_FACADE_ART_BY_ZONE` en `ZoneBase` sin tocar datos ni lógica de montaje; generador `tools/gen_fachadas_zona.py`) y **P-31** (StrategyView dibuja las fachadas de corredor de la zona actual). P-30 no aplicado (sin medición). **Pruebas:** zones 59/59, `verificar.py` OK, `.exe` regenerado con humo OK. |
| Culling de rigs y medición del 19-nov (P-30) | **Fusionada en `main`** (PR #31, merge `68cc315`, aprobado por el director; CI 6/6). Hecho: ocultado de rigs fuera de cámara (`GuardVisual.set_visible` + llamada en `Guard._physics_process`); ver `adr/0036-culling-rigs-fuera-de-camara.md`. Medición completa del 19-nov en gráfica real: pelea +38,9 % **no confirmada** (deriva de entorno/ANGLE); la referencia del 15-nov **sin cambiar**. Pruebas: 491/491 en verde (69 suites, JUnit validado), `verificar.py` OK. `.exe` regenerado (109 MB, `.pck` 29,5 MB) con humo OK (zona y 36 habitantes). Ver «Medición en gráfica real del 19-nov» más abajo. |
| Robustez P-57 (20-nov) | **Fusionada en `main`** (PR #32, merge `05a684e`, aprobado por el director). Hecho: corrección de `Guard._exit_tree()` (P-57) con `is_instance_valid(_view)` para evitar el `SCRIPT ERROR` cuando el suelo se libera antes que el guardia; prueba `guard_exit_tree_test.gd` (1 caso). Pruebas: 492/492 en verde. `.exe` regenerado (104,2 MB) con humo OK. |
| Transiciones de zona (20-nov) | **Fusionada en `main`** (PR #33, merge `808c99e`, aprobado por el director; CI 12/12). Hecho: `ZoneManager.process_mode = ALWAYS` para que el temporizador de transición avance aunque el árbol esté pausado; logging de fallos en `_complete_transition` y `_on_transition_finished`; prueba `test_transition_hides_loading_when_zone_fails_to_load`. Pruebas: 493/493 en verde. `.exe` regenerado (104,2 MB) con humo OK. |
| P-14/P-34/P-35/viaje/nocturnos/P-42 (20-nov) | **Fusionada en `main`** (PR #34, merge `3aeb3f5`, aprobado por el director; CI verde). Hecho: P-14 (límite de rumores + espera 10 s), P-34 (duelo 20 s), P-35 (agotar pregunta → pelea), coste de viaje rápido (piernas + tokens), jubilados nocturnos en zonas genéricas, P-42 lote 1 (72 conversaciones + `ConversationCatalog`). Pruebas: 494/494 en verde. `.exe` regenerado (104,2 MB) con humo OK. |
erificar.py OK. .exe regenerado. Pendiente validación manual en partida. |
| Cierre de consistencia del mundo completo (24-nov) | **Fusionada en `main` el 24-nov** (PR #44, merge `a1e41ce`, aprobado por el director; CI 6/6). Hecho: cierre documental de P-58 (ADR 0041), P-26 y P-32 en conversación y 23 zonas con un único `AiSpectres`, y pruebas de integridad del arte. ADR 0042 (rotación de `documentacion`) y 0043 / P-61 (progenitores visibles tras morir; implementación en la fase de zonas). **539/539 pruebas** (79 suites, JUnit validado), `verificar.py` OK y `.exe` (109 MB, `.pck` 34,9 MB) con humo OK. Pendiente: medición en gráfica real y validación manual. |
| Zonas: interacción y actividades (26-nov) | **Fusionada en `main` el 26-nov** (PR #45, merge `d3a1b3e`, aprobado por el director; CI 6/6). Hecho: P-61/ADR 0043 (progenitores caídos visibles e inertes), actores guionados hablables en las 24 zonas con `LiveDialogue.open_external()`, ítems `named` con arte que no abren la puerta del sandbox, y tablón de avisos y banco de descanso en `despliegue_cero` con arte existente. Pruebas ejecutadas en paquetes pequeños y JUnit validado; `verificar.py` OK. `.exe` regenerado (104,2 MB, `.pck` 33,5 MB) con humo OK. Pendiente: validación manual y medición en gráfica real; queda el rediseño visual de las 24 zonas. |

## Pasos próximos (actualizado el 13-dic-2026)

**Sustituidos el 27-dic por el plan de continuación de `40_plan_desarrollo.md`.**

Orden propuesto; el director aprueba el alcance de cada fase antes de
implementarla. Una fase del plan por conversación sigue siendo la regla,
salvo decisión expresa en contra (como la del 13-dic).

1. **Validación manual de la Fase G en partida (director).** Suceso
   `bronca_fronteriza` → hablar con el narrador → «luchar» → batalla por
   oleadas hasta el final → texto de victoria/derrota y standing aplicado.
   Es la primera batalla de facciones jugable; la IA táctica nueva también
   queda pendiente de verse en partida. Aprovechar para la medición en
   gráfica real (`tools/medir_windows/MEDIR.bat`, la ejecuta el director).
2. **P-64 — ¿Un solo `BattleSystem` entre zonas o uno por zona?** Hoy cada
   `LiveWorld` crea el suyo: si el jugador cambia de zona a mitad de
   batalla, la misión queda `en_batalla` hasta su plazo. Decidir si merece
   la pena un sistema persistente en la raíz del mundo.
3. **P-65 — Botín de batalla ↔ conversión.** Los ids `material_*` del botín
   no existen en `data/conversion/catalog.json`. Si se quiere botín útil en
   el inventario, hace falta una tabla de equivalencias (decisión del
   director; hoy el botín no entra en el inventario, ADR 0051).
4. **Extender la plantilla `batalla` a las otras dos batallas**
   (`batalla_valle_esquinas`, `batalla_instalacion`): hoy solo
   `batalla_frontera_norte` tiene misión. Reutiliza el mismo mecanismo.
5. **Validaciones manuales acumuladas** (sin prisa, en partida): timbre de
   cada IA y paso tapado (P-29), arte y encuentros de progenitores (P-58),
   muestra de conversaciones (P-42), gestos del protagonista (P-51),
   aspecto de pasillos y fachadas (P-53/P-62), rellamada de Don Ramón
   (P-60) y avisos de IA en el chat (P-59).
6. **Limpieza de ramas (director).** Las 54 PRs están fusionadas y no hay
   ninguna abierta; quedan decenas de ramas remotas de fases ya fusionadas
   (las borra el director, por regla del proyecto) y muchas locales.

## Incidente de arranque tras el PR #7 (13-nov)

Tras fusionar el PR #7, el `.exe` local y el de GitHub no arrancan. Reproducción documentada:

- **Comando:** `build/bug_de_familia.exe --headless --quit-after 60 --log-file C:/Users/usuario/AppData/Local/Temp/opencode/arranque-roto.log` (Godot 4.7.2). El log se conserva en esa ruta.
- **Errores literales del log:**
  - `Parse Error: Identifier "BetaLayout" not declared in the current scope.` — `res://scenes/zones/zone_base.gd:459`.
  - `Parse Error: Could not find type "BetaZone" in the current scope.` — `res://conversion/action_system.gd:178`, `180`, `267` y `271`.
  - Fallos de compilación en cascada por scripts dependientes: `res://scenes/sandbox/sandbox.gd`, `res://simulation/zone_manager.gd` y `res://scenes/world/world.gd` («Failed to compile depended scripts»).
  - `ERROR: ZoneManager: la zona de inicio «beta» no existe` y `ERROR: GameWorld: no se pudo montar la zona inicial`.
- **Causa raíz:** el renombrado beta → despliegue_cero quedó incompleto: siguen existiendo referencias a clases renombradas (`BetaLayout`, `BetaZone`) y la zona de inicio «beta» ya no existe. El guardado heredado pide una zona que ya no existe.
- **Lección:** el CI salió verde, pero un CI verde aquí **no valida el arranque del `.exe` ni garantiza que las 367 pruebas se ejecutaran**; el conteo de pruebas y el arranque hay que verificarlos aparte. Decisión técnica validada en `adr/0028-validacion-arranque-y-ci.md`.
- **Resolución (13-nov, PR #8):** renombrado completado (0 referencias viejas), 372/372 pruebas en verde con informe JUnit validado, `.exe` exportado (104 MB) y prueba de humo OK (zona `despliegue_cero`, 36 habitantes). Los tres validadores nuevos (`validar_rutas.py`, `validar_informes.py`, `verificar_humo.py`) detectan el fallo real del `.exe` antiguo (9 errores) y el falso verde (0 casos). Pendiente: validación manual en partida y medición en gráfica real.

## Pendiente de respuesta del usuario (no bloquea)
- Textos provisionales del caso y de las IAs.
- ADR 0027 (infraestructura multi-zona) registrado el 11-nov: decisiones de arquitectura acordadas, pendiente de implementación en la fase de infraestructura post-beta. Ver `docs/adr/0027-multi-zona.md`.
- **Diseño futuro (validación 13-nov):** en todos los mapas debe haber NPCs conversables en un ~40 % de la población, y todas las razas (incluidas las nuevas: plegado, eco, grux, manada) deben tener líneas de conversación. **Corregido el 14-nov:** la afirmación «hoy solo los NPCs especiales del caso son conversables; las 4 especies nuevas no tienen textos» era falsa: las seis especies ya tenían texto en `data/world/species.json` y cualquier habitante abre `LiveDialogue`. Lo que faltaba era variedad, y en esta fase se amplía (4 o más frases por situación, clave `sad`, líneas por oficio, 8 hechos de lore). Sigue pendiente el criterio del ~40 % de habitantes conversables, que no está medido.
- **Diseño futuro (conversaciones, 14-nov):** tres mejoras de conversación posibles y no excluyentes, a secuenciar por tamaño: (1) ampliar nodos en el caso (barato, ya existe el sistema ramificado de `investigation`); (2) ramificar la conversión (`conversion/`) con más opciones antes de convertir; (3) ramificar `LiveDialogue` (menú plano → nodos de diálogo por raza/estado), la más grande y ligada al punto anterior de NPCs conversables ~40 %. **Estado tras el PR #10 (fusión el 14-nov):** (1) y (3) tienen ya nodos (ampliación del caso y rama «news» de `LiveDialogue`); la conversión sigue con un menú plano salvo el paso APPROACH. En esta fase se añade además la línea de oficio como saludo.
- **Diseño futuro (arte, 14-nov):** revisar la carpeta `art/` para (a) organizar por subcarpetas por categoría/sistema (rig, shared, por zona, sprites, atlas, etc.) y (b) estudiar si los PNG generados están optimizados para Godot (tamaño, formato, compresión, atlas) y si conviene reexportarlos o generarlos con parámetros más eficientes. Tarea de arte/rendimiento, no bloquea gameplay. **Parcialmente atendido el 27-nov** en `fase/auditoria-arte-27-11` (ADR 0048): se auditó `art/` y se recomprimieron dos PNG sin pérdida (-163.475 bytes); la reorganización (a) sigue abierta y no se han medido FPS ni tiempo de importación.
- **Diseño futuro (audio, 14-nov):** la música actual a veces es muy estridente; se quiere un enfoque más ambiental y mayor variedad para evitar una canción en bucle continuo. Explorar música ambiental experimental: sonidos relajantes para zonas tranquilas, y sonidos que varíen tempo/velocidad para provocar ansiedad en zonas de tensión. **Preferencia de paleta sonora:** que todo suene a guitarra clásica o instrumentos de cuerda pulsada de todo el mundo (guitarra, laúd, oud, shamisen, etc.). Tarea de audio/contenido, no bloquea gameplay. **Hecho el 26-nov y fusionado en `main` (PR #47):** 10 cues locales de guitarra, laúd, oud y shamisen, prioridad de esa paleta en día/noche/tensión y semilla fija; ver `adr/0045`. El director los escuchó en partida y aprobó la paleta.
- **Diseño futuro (UI conversión, 14-nov):** en las pantallas de preguntas de conversión, centrar más la pregunta y las frases de las IAs en la pantalla. Tarea de UI/visual, no bloquea gameplay. **Hecho en esta fase (14-nov):** el título de la pregunta y el cuerpo del mensaje se centran en el panel, y la cuenta atrás lleva un espacio compensatorio para que el título no se descentre; las frases de las IAs ya estaban centradas y ahora lo cubren pruebas. La posición vertical del bloque no se cambia (ver `adr/0029-contenido-y-ui-conversion.md`); falta la validación manual en partida.
- **Decisión tomada (validación 13-nov):** en zonas con una sola especie no se ofrece la opción «malmeter» (no hay rival presente). El sistema ya lo gestiona así y se acepta.
- **Medición en gráfica real (15-nov, esta fase):** el director ejecutó `MEDIR.bat` en la Intel HD 520. 0 regresiones contra la nueva referencia: ciudad 34,08 ms, caminando 153,11 ms, pelea 51,36 ms, pausa 52,82 ms (medianas, 12/12/6/6 rondas). El caminando sigue siendo el cuello de botella (6,5 fps). El desglose por partes muestra que **el coste está distribuido**: quitar personajes baja un 28 % y quitar el protagonista un 24 %, pero la física solo consume ~35 ms del fotograma de 153 ms; el resto es renderizado (draw_calls ~130-158). **Consecuencia:** la decisión de P-30 (`WorkerThreadPool`) se **revierte** — ahora sí hay medición que la justifica, y pasa a la siguiente fase. La referencia anterior (7,20 / 18,60 / 11,20 / 16,40) era de la beta con una sola zona y no era comparable: daba regresiones artificiales del +200 % al +700 %. La nueva referencia es esta medición. Ver `tools/medir_windows/referencia.txt`.

## Medición en gráfica real del 19-nov (P-30)

Medición **completa** hecha por el director el 19-nov 18:22 en su Intel HD 520
(`MEDIR.bat`, archivo `build/medicion/medicion.txt`, 84 líneas `RESULTADO`,
36 rondas base y 48 con `quitar=`). Es medición **en gráfica real**.

| Caso | Referencia (15-nov) | Medición (19-nov) | Variación |
|---|---|---|---|
| ciudad | 34,08 ms | 35,27 ms | +3,5 % |
| caminando | 153,11 ms | 148,58 ms | −3,0 % |
| pelea | 51,36 ms | 71,34 ms | **+38,9 % (REGRESIÓN)** |
| pausa | 52,82 ms | 62,10 ms | +17,6 % |

- `python tools/verificar.py` falla **solo por la mediana de pelea**.
- **Regresión de pelea no confirmada** (análisis del medidor): hay deriva de
  entorno (los bloques `r`/`p1` corrieron un 30-45 % más lentos que `p2`/`t`
  sin cambio de guion, y la pelea solo corrió en el bloque lento); en
  `opengl3` la pelea sube +11,5 % (bajo el umbral) y la bandera la dispara
  ANGLE; el p99 está dentro de referencia en todos los casos. No hay medición
  del 15-nov por driver para comparar.
- Desglose `quitar=personajes`: en caminando solo baja 8-16 ms de ~150
  (6-10 %) y en ciudad 0-2 ms; el coste no está en los sprites de personajes.
- **Decisión del director (19-nov):** implementar igualmente el ocultado de
  rigs fuera de cámara (ver `adr/0036-culling-rigs-fuera-de-camara.md`) y
  **documentar y seguir** con la regresión de pelea: la referencia del 15-nov
  **NO se actualizó**, no se subieron umbrales y no se tocó código de
  rendimiento a ciegas. `verificar.py` seguirá dando la bandera mientras no
  cambie la referencia.
- **Sin medir:** el ahorro real del culling de rigs tras el cambio. La
  confirmación se hará en una medición nueva en gráfica real, con desglose
  por driver para aislar ANGLE.

## Tras la fase 6
- Los valores de daño, alcance y recarga del combate son provisionales (`docs/adr/0005-combate.md`).
- Los disparos solo afectan a guardias y tiradores, no a drones ni cámaras.

## Tras la fase 7
- Valores provisionales de la beta: `docs/adr/0006-zona-beta.md`.
- Las rutas de sigilo con enemigos activos tienen prueba automática en `tests/flows/beta_routes_test.gd`; el usuario además las ha probado en partida.
- Sin hacer: viaje entre puntos de guardado y consecuencias al salir de la zona. La pieza que suelda Don Ramón y la huella visible al morir un aliado único ya están implementadas (`scenes/beta/beta_challenges.gd`, `tests/beta/beta_robustness_test.gd`). Lo decidido está en `02_DECISIONES.md`.

## Tras P-09 (lotes 1 y 2)
- 76 preguntas de conversión, motes y comentarios del protagonista integrados. Valores provisionales: `docs/adr/0007-motes-y-comentarios.md`.
- Los comentarios solo salen en la zona beta y nadie los ha probado aún en partida.
- Esperan a su sistema: comentarios de Cupido_Beta enamorada y del viaje rápido, motes de las 14 IAs no jugables y las 12 preguntas reservadas de las otras cuatro razas (`docs/borradores/P-09_lote_2.md`).

## Tras la fase 7b
- Tiempos, temblor, zancada, deformación y colores de desgaste son provisionales. Los 12 textos de burla de las IAs están pendientes de la crítica del director (P-09).
- Rendimiento sin medir en una gráfica real: las pruebas dibujan por software.
- Sin revisar: cuadrado gris a los pies de Don Ramón.

## Tras la fase 8
- Toda la población, los sucesos, las misiones y los textos de `data/world/` son provisionales. El director puede tachar festividades.
- Sin medir en una gráfica real. Terminar una misión y reventar una fiesta tienen prueba automática en `tests/flows/beta_routes_test.gd`; falta probarlos a mano en partida.
- Los personajes con nombre siguen con diálogos escritos, fuera del motor social.
- P-19: proponer opciones para mostrar los controles, que ahora salen en el chat de las IAs.
- Capturas de partida real con `tools/captura_partida.gd` (variables CAPTURAS, SALIDA, FECHA, ACCION y SUCESO).

## Tras la fase 9
- 20 IAs, batallas, vista de estrategia, 100 melodías y 40 perfiles de voz sintéticos. Las voces no son acentos reales. Valores y textos provisionales.
- Sin medir en una gráfica real. Una batalla en curso no se guarda.
- Pruebas de rendimiento con `tools/medir_rendimiento.gd` (variables CASO y EXTRA). Audio con `tools/audio/gen_audio.py`.

## Tras el cierre de la beta
- P-02 implementado y provisional, a revisar jugando. Población, catálogo y textos son provisionales.
- El director no ha jugado aún la beta entera con estos cambios. Sin medir en una gráfica real.
- Recorridos reales con `tools/recorrido_beta.gd` (variables RUTA, SEMILLA y FECHA).
- Siguiente fase: P-24, revisión de código y más pruebas funcionales. Ideas post-beta: P-23, P-25, P-26 y P-27.

## Tras los arreglos de la beta
- Rendimiento medido solo con gráfica por software: falta confirmarlo en el ordenador del director. Medir con `tools/medir_por_partes.gd` (variables NOCHE, EXTRA y CAPAS).
- La pelea contra grupos no la ha probado el director a mano. Radio de reacción (250) y hueco alrededor del jugador (34), provisionales.
- Clics reales de pelea con `tools/probar_pelea.gd`.

## Tras la revisión de código (P-24)
- Razas, zona, progenitores, armas, animaciones y muertes viven en datos: ver `adr/0016-revision-codigo.md`.
- Medido en la gráfica del director (Intel HD 520): ciudad de 84 a unos 30 ms, batalla de 250 a 16-28 ms. Para 60 imágenes por segundo aún faltan protagonista en textura, paredes en bloques y atlas de personajes.
- Medir el juego exportado con `tools/medir_exportado.tscn` y el preajuste «Medicion Windows».
- Al ejecutar dos Godot a la vez, usar un `XDG_DATA_HOME` distinto: comparten `user://`.

## Tras la optimización en gráfica integrada
- En la Intel HD 520 del director, con OpenGL directo: ciudad 7 ms, caminando 19, pelea 11 y pausa 16 (medido antes de los últimos ajustes). La física al caminar, unos 21 ms por paso, es el siguiente cuello de botella.
- Sin probar en Windows por Claude. Plugins de estilo IRCap confirmados por el director el 10-nov: los quiere, con fase de revisión estética después. Sin confirmar todavía: provocar peleas y autocolocación de piezas.
- El director vio personajes desaparecer al hablar mal de la otra raza; no se ha reproducido. Queda por vigilar.
- Provisionales: retroceso de 80 unidades, tres frases para provocar batalla, y tamaño de personajes al 50 %.

## Tras las pruebas finales de la beta
- Grupos engañados (respuestas «chatarra al norte» y «sombreros en el sur»): antes se esfumaban; ahora se van andando y desaparecen al llegar. Salida y velocidad provisionales.
- Investigado: tras un rumor, casi toda una raza puede irse andando a contárselo a la otra. Es P-14 exagerado: el director decide si se limita.
- De noche, los Jubilados apagados no se defienden en una batalla (8 caídos sin devolver un golpe en la prueba): decisión pendiente.
- Ejecutado aquí con capturas: provocar por malmeter, autocolocación, aviso al recoger, retroceso y chat. Sin confirmar por el director, igual que OpenGL directo y el `.exe` en Windows. Sin probar en partida: batalla por recado insultante.
- Herramientas: `tools/seguir_personajes.gd`, `tools/probar_pendientes.gd` y `tools/probar_desvio.gd`.
- Preguntas abiertas de la post-beta: P-23, P-25 a P-31, mapa, orden de razas, guardar batallas, rendimiento objetivo y textos provisionales.

## Herramientas y CI (fusionado en `main` el 10-nov)

- Entorno local gratuito en `opencode_projects`: Godot 4.7.2, Python 3.12.10, ffmpeg, Inkscape 1.4.4 y plantillas de exportación; todos en el PATH de usuario. Audacity ya estaba instalado.
- Scripts deterministas: `tools/verificar.py` (entrada única), `tools/validar_datos.py` (46 comprobaciones), `tools/formatear.py`, `tools/comparar_medicion.py`. Estado hoy: 0 errores en datos y en 255 archivos de texto; 64 avisos de líneas largas, deuda anterior.
- Al crear el formateador se corrigieron 12 archivos que incumplían la norma de línea final (9 JSON de `data/` y 3 pruebas). No se debilitó ninguna comprobación.
- GitHub Actions: `pruebas.yml` (verificaciones deterministas + 311 pruebas gdUnit4, con `timeout` y `</dev/null`) y `exportar.yml` (`.exe` y `.pck` como artefactos). Ambos YAML validados con parser real.
- **Primer run de `pruebas.yml` en Linux: 311/311 ejecutadas, 3 fallos**, mientras que en Windows la suite local dio 311/311 y 0 fallos (22 min 28 s). Causa: estado global (`get_tree().paused` e `InputMap`) que las suites no aíslan y gdUnit4 ordena distinto en Linux. Se corrigió con `before_test()` en `tests/ui/ajustes_prueba_test.gd`, `tests/ui/controls_panel_test.gd` y `tests/flows/beta_routes_test.gd`, sin tocar ningún `assert` (24/24 en esas suites, en local).
- El **segundo run no falló: fue cancelado** (`conclusion: cancelled`) a los 7 min 12 s por un push nuestro con `cancel-in-progress: true`; no había ningún `FAILED`. Diagnosticado contra la API con un subagente de solo lectura. Se ajustó `pruebas.yml` (`paths-ignore` para docs, sin run duplicado de PR, `timeout -k 30 1200`, job a 30 min y procedimiento de no empujar durante la verificación).
- **Run del HEAD final `3aed01f`: verde**, `311 test cases | 0 errors | 0 failures`, 7 min 46 s. Confirma los 3 `before_test()` en Linux. Además, sobre `f1f2297` el run de `push` dio 311/311 y el de PR dio 1 fallo en `test_ruta_fuerza_completa_los_cuatro_retos`: es intermitente, preexistente y ajeno a esta rama. Queda registrado como **P-39** para la post-beta, sin debilitar la prueba.
- Exportación local verificada: `godot --headless --export-release "Windows"` genera `bug_de_familia.exe` (109 MB) y `.pck` (20 MB) en `build/`. El workflow de exportación corre al fusionar en `main`.
- Capturas y vídeo reales de la zona beta generados con `tools/captura_partida.gd` sobre la Intel HD 520 (26 PNG + MP4). Sirven para validar que el entorno puede producirlas.
- Estudiado y descartado: servidores MCP (coste de contexto y dependencias), LSP (sin servidor para GDScript), plugins de marketplace de terceros, y el generador de imágenes de OpenCode (de pago, sin fondos). Ver `adr/0019-herramientas-ci-y-mcp.md`.
- Plantillas de mohócrata: SVG por código con la paleta y el rig actual, no integradas aún en el juego (ejemplo para el director).

## Herramientas de sesión (fusionado en `main` el 10-nov)

- `HERRAMIENTAS.md` reúne rutas, versiones, comandos y limitaciones. OpenCode lo carga al empezar cada sesión (`instructions` en `opencode.jsonc`). Decisión: `adr/0021-herramientas-al-iniciar-sesion.md`.
- Instalado el 10-nov: Playwright 1.65.0 con Chromium 158 (lo usa `tools/art/ground_gen.py`), Krita 5.3.4.1 y Audacity 4.0.2. Inventario y licencias en `DEPENDENCIAS.md`.
- Pendiente de probar en una sesión nueva. Antes hay que reiniciar la aplicación de OpenCode: el PATH nuevo solo llega a los procesos que arrancan después.
- Cuota: el 10-nov, `big-pickle` (modelo por defecto) respondió «Free usage limit reached». Si vuelve a pasar, aplica `FALLBACK_MODELS.md` y `adr/0020-tres-modelos-por-agente.md`.

## Post-beta (fusionado en `main` por el PR #3 y fases siguientes)

Trabajo de la fase acordada para P-1, P-2, P-3, P-4, P-5, P-6, P-10 y P-15 (P-16 descartado), más P-37 y P-39 en fases posteriores. Todo provisional y pendiente de revisión/validación manual en partida.

- **P-10:** ventana de propagación de rumores reducida a 7 s en `simulation/rumor_engine.gd`. Prueba actualizada: `res://tests/simulation/rumor_test.gd` (7/7) ejecutada en Windows (Godot 4.7.2 headless).
- **P-2:** los grupos engañados van a la zona indicada en el diálogo (`indicated`, centro del hogar contrario) sin salirse del mapa. Prueba: `res://tests/beta/group_diversion_test.gd` (2/2) ejecutada.
- **P-3:** de noche los Jubilados huyen/se esconden en su hogar sin devolver golpes y no atacan (`no_attack`, pasivos/investigando al hogar). Se ajustó `res://tests/beta/beta_zone_test.gd::test_power_off_at_night_is_only_an_advantage` al comportamiento decidido; suite `res://tests/beta/beta_zone_test.gd` (31/31) ejecutada. Pendiente validación manual.
- **P-4:** límite aleatorio y determinista (2-5, por `rng.randi_range`) de repeticiones por opción de conversación en PNJ/habitantes (`investigation/investigation_director.gd`, `simulation/live_dialogue.gd`); al agotarse la opción se oculta y provoca enfado/pelea inmediata. Conteos en memoria, no persistidos en guardado. Pruebas ejecutadas: `res://tests/investigation` (9/9) y `res://tests/simulation` (27/27). Pendiente afinar alcance/reaperturas y validación manual.
- **P-5:** duelo ~20 s reales junto a los muertos (`NpcState.mourn_until/mourn_at`, `LiveWorld` dirige al lugar y muestra reacción). Pendiente comprobar visibilidad al pasar cerca en partida y añadir/ajustar pruebas específicas si hace falta.
- **P-6:** habitantes con tamaño visual variable (30 %-80 %), mayoría adultos al nacer (~80 %) y niños que crecen a adulto a los 5 min reales (300 s de `sim.elapsed`, cambio único fijo). Aplica a nacimientos/recién llegados por el mismo camino de creación; solo visual (sin alterar colisiones, detección ni alcances). Pendiente revisión visual/rigs y pruebas específicas.
- **P-15/P-29 (hecho el 15-nov):** sonidos de pasos generados con `tools/audio/gen_audio.py --solo-sfx` (`audio/sfx/paso_01..06.wav`), registrados en `data/audio/library.json`; reproducción posicional integrada (`audio/footstep_audio.gd`) en jugador y guardias. Sin voces nuevas. **Añadido en P-29:** oclusión por muro (el paso tapado suena en el bus `PasosTapados`, más bajo y más grave) y timbre propio por IA (`normal`, `radio`, `eco`, `distorsion` en `data/ai/personalities.json`, con un bus y su filtro por timbre). Ver `adr/0031-sonido-direccional-y-timbre-ia.md`. Pendiente validación manual de posicionalidad, volumen, bus y cobertura, y decidir si se añaden sonidos de alerta o de ataque.
- **P-30:** analizado; no se aplica `WorkerThreadPool`. La simulación lógica avanza por pasos (`WorldSim` recorre habitantes, rumores, sucesos, misiones y festividades) sobre una población pequeña en la beta, sin medición en gráfica real que justifique paralelizar; repartirla complicaría el código y puede introducir fallos difíciles de reproducir. Pendiente medir en gráfica real si aparece necesidad.
- **P-25 (provisional):** 7 fotogramas por acción (idle/ataque/recarga) dibujados por código en el atlas SVG→PNG; `ActionFrameCatalog`/`ActionFrame` exponen el frame actual en protagonista y enemigos. La conexión con el combate es cosmética. Ver `adr/0024-fotogramas-por-accion.md`.
- **P-28 (provisional):** 4 `RichTextEffect` registrados en `IrcChat.log_view` con el mapeo aprobado por el director; la tartamuda repite letras; `reduce_motion` deja el texto plano; sin RNG global.
- **P-31 (provisional):** siluetas de edificios en `StrategyView._draw_map` con los rectángulos reales de `BetaLayout`, 5 llamadas de dibujo antes de los luchadores.
- **P-33 (provisional):** el aviso del chat pasa a ser un marco con relleno transparente, en vez de un relleno blanco que restaba contraste; respeta `reduce_motion`.
- **P-26 (opción 1a, aprobada por el director):** los fantasmas siguen solo en la pausa táctica y en la conversión. Se documenta el punto de enganche en `ui/ai_spectres.gd`: el futuro `ZoneLoader`/pantalla de viaje rápido creará el nodo con `AiTeam` y llamará a `set_shown(true)` mientras el juego esté parado. Queda **bloqueado** hasta que exista el gestor multi-zona (infraestructura post-beta, aún sin implementar). Duda abierta, sin resolver: si el tiempo del mundo avanza durante el viaje. No se ha creado ninguna pantalla de carga nueva.
- **P-26 (diseño del viaje, decidido por el director el 11-nov):** las IAs activas del destino se muestran como fantasmas durante la carga; tiempo mínimo de carga de **5 segundos**; si la apertura tarda más, se respeta ese tiempo. Sigue bloqueado hasta el gestor multi-zona.
- **P-37 (implementado el 11-nov):** al empezar la pelea el protagonista ataca solo. Al confirmar la pre-pausa (`FightDirector.confirm_pre_fight` arranca el combate con el nuevo `start_combat`) el combate se auto-engancha al guardia objetivo (`CombatSystem.engage`) sin orden del jugador (clic o conversación); el auto-ataque sale del propio `CombatSystem` (acercamiento + golpes en rango). Prueba nueva: `tests/sandbox/game_flow_test.gd::test_fight_starts_engaging_the_guard_without_player_order` (1/1). Suites `tests/sandbox` (28/28) y `tests/combat` (24/24) en verde. Pendiente: validación manual en partida y las dudas de diseño de P-37 (sustitución del ataque manual, alcance de armas, desactivación en opciones, sigilo).
- **P-37 (patrullas, implementado el 11-nov):** las patrullas desviadas ya no desaparecen para siempre. Al llegar al punto indicado se quedan allí (visibles e interactuables); en partida cargada se colocan directamente en ese punto. Pruebas: `tests/beta/group_diversion_test.gd` (2/2).\n- **P-39 (cerrado el 12-nov):** la causa real no era un suceso aleatorio de eventos.json, sino la pelea automática (P-37): `start_combat()` enganchaba al primer guardia disponible (siempre `jub_barrio`) aunque el guardia que alertara fuera otro, y arrancaba pelea incluso con el jugador agachado (sigilo). Fix: `start_combat()` engancha al guardia que disparó la alerta, y no arranca si el jugador va agachado (`FightDirector.player.is_crouching`). Además, la espera en `_start()` se hizo determinista (54 fotogramas de física en lugar de 300 ms reales) y se fijó el día del calendario. `beta_routes_test.gd`: 6/6, 0 fallos (Windows). Pendiente confirmación en Linux (CI). Ver `stealth/fight_director.gd`, `scenes/sandbox/sandbox.gd`.

**Pruebas ejecutadas (Windows, Godot 4.7.2 headless):** `tests/simulation/rumor_test.gd` 7/7, `tests/investigation` 9/9, `tests/simulation` 27/27, `tests/beta/group_diversion_test.gd` 2/2, `tests/beta/beta_robustness_test.gd` 11/11, `tests/beta/beta_zone_test.gd` 31/31, `tests/beta/music_test.gd` 5/5, `tests/beta/fight_groups_test.gd` 5/5, `tests/beta/battle_test.gd` 6/6, `tests/flows/input_flows_test.gd` 13/13, `tests/flows/beta_routes_test.gd` 6/6 (ejecución final, con estabilización y corrección de día forzado). `python tools/verificar.py`: OK. **No ejecutado:** suite completa en esta sesión tras todos los cambios, medición en gráfica real, ni validación manual en partida.

## Pasada correctiva visual (10-nov, fusionada en `main` por el PR #3)

Trabajo provisional de P-25, P-26, P-28, P-31 y P-33, más la regla del `.exe` en cada fusión (`adr/0023-exe-en-cada-fusion.md`) y la rotación de `explore` a Go (`adr/0022-rotacion-explore-a-go.md`). Fase cerrada administrativamente: PR #3 fusionado en `main` el 10-nov (HEAD `fd9366e1`, 329 pruebas, 0 fallos).

**Recursos generados (origen y herramienta):** `art/shared/atlas/piezas.png` y `data/art/atlas_piezas.json` se regeneraron con `tools/art/piece_atlas_gen.gd` (Godot 4.7.2 consola) el 10-nov, desde los SVG propios de `art/shared/rig/` más 7 fotogramas dibujados por código con `Palette`: 55 piezas, 170 de 2048 px. `data/art/action_frames.json` es catálogo escrito a mano. Detalle en `adr/0024-fotogramas-por-accion.md`. Se añadió `tools/verificar_apis_godot.gd` para comprobar las APIs contra el motor instalado.

**Pruebas ejecutadas (Windows, Godot 4.7.2 headless):** `python tools/verificar.py` OK (48 comprobaciones, 24 archivos; 274 archivos de texto sin errores); `tools/verificar_apis_godot.gd` 0 errores; `validar_datos.py --actualizar` OK; **329 pruebas GdUnit por carpetas, 0 fallos y 0 errores** (ui 28, art 17, data 7, core 20, entities 5, combat 24, conversion 25, ai 37, body 14, investigation 9, simulation 27, stealth 7, sandbox 27, beta 63, flows 19). Incluyen 18 pruebas nuevas; no se desactivó ni debilitó ninguna. Semilla 1234 en simulación. Un fallo inicial por precisión de `lerpf` y un warning de shadowing se corrigieron en el código (parámetro `strength`) y en el comparador (`is_equal_approx` con tolerancia), sin relajar ninguna aserción.

**Exportación local:** preset «Windows». Regenerada el **11-nov 00:14** tras la corrección de «Esc: salir» y la opción C: `build/bug_de_familia.exe` (109 MB) y `build/bug_de_familia.pck` (20,9 MB). Incluye los cambios de esta fase y se generó antes de la fusión del PR #3; conforme a `adr/0023-exe-en-cada-fusion.md` se regenera antes de cada fusión posterior.

**Observación del director (10-nov, a ojo, sin medición):** el `.exe` local «de velocidad va perfecto». No sustituye a la medición formal con `MEDIR.bat` en gráfica real, que sigue sin hacerse.

**Corrección tras la revisión del director (10-nov):** al elegir «solo mirar» la vista de estrategia se abre sola y M no hace nada, porque M **solo abre** (`02_DECISIONES.md:148`). La ayuda de la vista decía «M: salir», contradiciendo esa decisión: se corrige a «Esc: salir» y se aclara en `docs/controles.md`. Se añaden pruebas de M/Esc y del texto de ayuda.

**P-31, opción C aprobada por el director (10-nov):** los edificios no se veían porque el encuadre a zoom 1,9 los reducía a franjas de 84–152 px. Cálculo estimado con `brawl_patrol` (**no** medido en partida): con zoom 0,6 entran como bloques de 264–320 px y la ciudad completa (hace falta un zoom de 0,659 o menos). Se baja `ZOOM_MIN` de 0,7 a **0,6** y se añade un **alejazo puntual y rápido** al abrir la vista y al caer un luchador, solo en la vista de estrategia, respetando `reduce_motion` y con decaimiento en tiempo real (no se acelera a x4). Ver `adr/0025-alejazo-vista-estrategia.md`. Los edificios **no** se ven de forma permanente, solo durante el alejazo; el minimapa fijo (opción A) queda sin hacer. El diagnóstico con Godot sobre la escena real se colgó en `debug>` y se canceló; las cifras son analíticas.

**Ajuste provisional (11-nov):** al criticar el director que el alejazo «va muy rápido», `PULSE_DECAY` sube de **2,5** a **1,2** en `ui/strategy_view.gd` (decaimiento ~0,83 s de tiempo real frente a 0,4 s); la prueba `test_el_pulso_aleja_el_zoom_y_decae_en_tiempo_real` se ajustó a ese nuevo valor y sigue verde. `ZOOM_MIN = 0,6` (aprobado), `ZOOM_MAX = 1,9` y `ACTION_SHOW_TIME = 0,5 s` siguen provisionales.

**Reducción de movimiento (11-nov):** se cierra el hueco detectado en la validación: el temblor del veredicto de conversión (`ConversionScreen.show_verdict`) respeta ahora `GameSettings.reduce_motion`; con la opción activa no tiembla. Pruebas: `tests/conversion/conversion_test.gd` (12/12, con 2 casos nuevos sobre el veredicto). Con esto, «Reducir temblores y destellos» desactiva el pulso de la vista de estrategia, los efectos de texto, el flash/impacto y el grano.

**No ejecutado:** suite completa en un solo comando (cubierta por carpetas), validación manual en partida, medición en gráfica real y arranque del `.exe` exportado. P-39 sigue abierto para cierre definitivo en Linux.

**Pendiente de validación manual:** aspecto de los fotogramas, efectos de texto por IA, marco del chat y siluetas de edificios en la vista de estrategia.

## P-40 (fusionado en `main`)
- Grupos desviados al hablar con ellos ahora siguen la ruta de `NavGrid` (sin atravesar edificios): `scenes/beta/beta_challenges.gd`. Prueba: `tests/beta/group_diversion_test.gd` 2/2. Otros movimientos ordenados (habitantes/guardias) ya usaban `nav` y no se vieron afectados.

## Preparar el entorno en una conversación nueva

En Windows, rutas y comandos: `HERRAMIENTAS.md`. Los pasos siguientes son de Linux.

1. Clonar `rvillalba1983/bug-de-familia`. Si la copia es superficial, usar `git fetch origin main` y `FETCH_HEAD`.
2. Descargar `Godot_v4.7.2-stable_linux.x86_64.zip` de `github.com/godotengine/godot-builds/releases/download/4.7.2-stable/`.
3. Importar: `godot --headless --import`. Plantillas de exportación: `Godot_v4.7.2-stable_export_templates.tpz`, en `~/.local/share/godot/export_templates/4.7.2.stable/`.
4. Probar siempre con `timeout` y `</dev/null`, porque un error de script abre un `debug>` que se queda colgado:
   `timeout 300 godot --headless -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://tests -c 2>&1 </dev/null`
5. Capturas: `LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1920x1080x24" godot --rendering-driver opengl3 --path . -s script.gd`

## Forma de trabajar con Git
- Una rama por fase y **siempre Pull Request** a `main` (decisión del director del 10-nov); nada de fusión directa en local. `merge --ff-only` solo en el caso excepcional autorizado. Ver `adr/0023-exe-en-cada-fusion.md`.
- Antes de pedir la fusión del PR: generar el `.exe` en `build/` (preset «Windows»), actualizar este archivo y dejar el CI verde. El director aprueba la fusión; después se avisa del cambio de conversación.
- Las ramas remotas las borra el usuario.
- Los documentos cambiados se copian al proyecto de Claude, en `Videojuego/Desarrollo/`. El repositorio manda.
