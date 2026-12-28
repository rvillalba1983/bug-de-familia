> **Prevalece sobre este documento (8-nov):** nacimientos y llegadas pueden ocurrir también en directo, con el jugador presente; lo demás de "sin generación durante la estancia" sigue vigente para objetos y estructuras. La geometría es fija, con estados diseñados de antemano. Con el juego cerrado el mundo se congela. Al regresar a una zona se aplican los cambios de su nivel de simulación.

# Zonas y contenido

2. Principio fundamental: zonas fijas y contenido aleatorio
Esta decisión condiciona toda la arquitectura gráfica.
2.1. Zonas estáticas
Las zonas del videojuego serán escenarios diseñados y construidos previamente.
Una zona tendrá siempre:
* La misma distribución geográfica.
* Los mismos límites.
* Los mismos caminos.
* Los mismos edificios.
* Las mismas estructuras.
* Los mismos obstáculos permanentes.
* Los mismos accesos.
* La misma distribución de terreno.
* Los mismos elementos estructurales.
Una zona no cambiará su geometría entre partidas.
Por ejemplo, una zona puede tener siempre un lago en el centro, una estructura abandonada al norte, un bosque al oeste y una entrada al sur.
Esta distribución será fija.
No generaremos mapas nuevos aleatoriamente en cada partida.
2.2. Contenido aleatorio por partida
Aunque el escenario sea fijo, su contenido podrá cambiar.
Entre partidas podrán variar:
* Personajes.
* Criaturas.
* Individuos de cada especie.
* Grupos de personajes.
* Objetos.
* Elementos interactivos.
* Recursos.
* Organismos ambientales.
* Situaciones y acontecimientos.
* Elementos temporales.
* Anomalías ambientales, cuando corresponda.
La distribución de estos elementos podrá variar dentro de las zonas autorizadas para ello.
Por ejemplo, el lago siempre estará en el mismo sitio, pero podrán aparecer diferentes criaturas en sus alrededores, distintos objetos en sus orillas y diferentes personajes en las proximidades.
2.3. Sin generación durante la estancia en una zona
No habrá generación procedural de contenido mientras el jugador permanezca dentro de una zona.
El comportamiento será:
1. El jugador entra en una zona.
2. El juego comprueba si ya existe una instancia de esa zona para la partida actual.
3. Si no existe, genera su contenido aleatorio utilizando la configuración y la semilla de la partida.
4. Si ya existe, recupera el estado guardado.
5. Durante la estancia, los personajes y objetos pueden comportarse e interactuar, pero no se regeneran nuevos elementos.
6. Al abandonar la zona, se conserva su estado.
7. Al regresar, se recupera exactamente el estado que tenía.
La generación se produce exclusivamente durante las transiciones o cargas de zona.
No debe existir un sistema que esté creando personajes, objetos o estructuras continuamente mientras el jugador juega.
2.4. Persistencia entre visitas
La aleatoriedad debe ser diferente entre partidas, pero coherente dentro de una misma partida.
Para conseguirlo utilizaremos una semilla global de partida y una semilla derivada para cada zona.
Una vez generada una zona, su composición inicial quedará registrada.
Si el jugador sale y vuelve a entrar, no se volverá a sortear su contenido.
Se conservarán:
* Personajes presentes.
* Posiciones.
* Objetos.
* Estados de los objetos.
* Elementos descubiertos.
* Elementos recogidos.
* Personajes fallecidos.
* Situaciones pendientes.
* Cambios producidos por el jugador.
La generación inicial y la simulación posterior serán responsabilidades independientes.
5. Sistema de producción de zonas
Esta es una de las partes más importantes de la arquitectura gráfica.
No construiremos zonas mediante generación procedural del mapa.
Construiremos escenarios previamente diseñados y utilizaremos un sistema de distribución aleatoria para su contenido.
5.1. Diseño fijo del escenario
Cada zona será un escenario previamente construido en Godot.
Contendrá:
* Terreno.
* Caminos.
* Edificios.
* Ruinas.
* Vegetación permanente.
* Obstáculos.
* Elementos arquitectónicos.
* Límites.
* Accesos.
* Zonas transitables.
* Zonas no transitables.
* Elementos de oclusión.
Estos elementos serán iguales en todas las partidas.
Utilizaremos TileMapLayer para terrenos y elementos repetitivos, y escenas independientes para estructuras y objetos complejos.
5.2. Puntos de aparición
Cada zona tendrá puntos o áreas autorizadas para colocar contenido aleatorio.
Por ejemplo:
* Puntos para personajes.
* Áreas para criaturas.
* Puntos para objetos.
* Áreas para vegetación variable.
* Lugares para acontecimientos.
* Zonas de aparición de grupos.
Estos puntos estarán definidos previamente en el escenario.
El generador no podrá colocar contenido en cualquier lugar del mapa.
Deberá respetar:
* Zonas permitidas.
* Distancias mínimas.
* Colisiones.
* Accesibilidad.
* Capacidad de población.
* Reglas de cada especie.
* Compatibilidad con el entorno.
5.3. Generación inicial de contenido
Cuando se visite una zona por primera vez en una partida:
* Se seleccionarán los personajes.
* Se determinarán sus posiciones.
* Se seleccionarán las especies presentes.
* Se distribuirán los objetos.
* Se establecerán los elementos temporales.
* Se inicializarán los acontecimientos correspondientes.
La generación será controlada mediante reglas y parámetros.
No será una distribución completamente aleatoria.
Cada zona tendrá una identidad y unas condiciones propias.
5.4. Reentrada en una zona
Al regresar a una zona ya visitada:
* No se ejecutará una nueva generación.
* Se recuperarán los personajes existentes.
* Se recuperarán las posiciones.
* Se restaurarán los objetos según su estado real.
* Se mantendrán los cambios producidos.
* Se actualizarán los estados que deban evolucionar con el tiempo.
La zona seguirá siendo la misma instancia lógica durante toda la partida.
5.5. Ampliación futura de zonas
El sistema deberá permitir incorporar nuevas zonas sin modificar las existentes.
Cada nueva zona tendrá:
* Diseño estático.
* Identificador único.
* Configuración propia.
* Puntos de aparición.
* Reglas de población.
* Recursos gráficos.
* Accesos y conexiones.
* Condiciones ambientales.
El sistema de generación de contenido será reutilizable.
Añadir una zona nueva no deberá exigir desarrollar un generador específico desde cero.
14. Mapas
Los mapas representarán las zonas fijas del videojuego.
No se generarán mapas diferentes para cada partida.
Podrán cambiar los indicadores de contenido:
* Personajes conocidos.
* Lugares descubiertos.
* Objetos identificados.
* Zonas de interés.
* Acontecimientos registrados.
La estructura geográfica será siempre la misma.
16. Persistencia y semillas aleatorias
El sistema gráfico y de contenido deberá respetar la persistencia de cada partida.
Utilizaremos:
* Una semilla global por partida.
* Una semilla derivada por zona.
* Una configuración de generación por zona.
* Un registro de contenido generado.
* Un registro de cambios de estado.
La semilla permitirá reproducir la composición inicial de una zona si fuera necesario.
Sin embargo, no dependeremos exclusivamente de regenerar el contenido desde la semilla para recuperar una zona visitada.
La fuente de verdad será el estado persistido.
Esto es importante porque los personajes pueden morir, desplazarse, recoger objetos o modificar el entorno.
> **Multi-zona (11-nov):** la infraestructura multi-zona está definida en `docs/adr/0027-multi-zona.md`. Los parámetros de las 24 zonas (nombres, tamaños, formas, conexiones) están en `art/mapa_zonas_propuesta.svg`. Cada zona es un escenario cuadrado con geometría fija en escena y población/objetos desde JSON. Las formas se tallan con `shape_blocks` (rectángulos bloqueados) y los corredores se declaran en `geometry.corridors`.

> **Mapas de zonas:** `art/mapas_zonas/` contiene 24 SVG (uno por zona, 680Ã520) con la distribución de edificios, vegetación, montañas, ríos y corredores. Son mapas de diseño (blueprints): en Godot el juego real se construye con nodos separados (suelo, paredes, props, fachadas). Los SVG son importables en Godot (sin texto). La leyenda de cada mapa está en `art/mapas_zonas/README.md`.

## Qué se genera y cuándo
| Elemento | Momento |
|---|---|
| Geometría de zonas, caminos, edificios, terrenos y obstáculos | Desarrollo |
| Bibliotecas de personajes y objetos, animaciones | Desarrollo |
| Distribución de personajes, criaturas, objetos variables y grupos | Primera entrada en la zona |
| Anomalías asignadas a una zona | Generación inicial de la zona |
| Efectos visuales, movimiento de personajes, estados de objetos | Durante la partida |
| Recuperación de zonas visitadas | Al regresar |

Clima y anomalías: pueden determinarse al generar la zona o por reglas de la partida, y su aspecto puede evolucionar mientras estás presente.

---

## Estado de las zonas (fase contenido-zonas, 12-nov-2026)

### Zonas jugables (mundo vivo completo)

| Zona | Especies | Población | Contenido | Estado |
|---|---|---|---|---|
| despliegue_cero (Despliegue Cero) | jubilado, mohocrata | 18/20/26 | Completo (escena propia) | Jugable |
| el_enchufe | jubilado, mohocrata | 8/10/14 | Completo, con caso y tres retos (ADR 0054) | Jugable |
| lonja | jubilado, grux | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| taller | jubilado, mohocrata | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| desguace | jubilado, manada | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| atajo | manada, mohocrata | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| asamblea | mohocrata, plegado | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| archivo | jubilado, plegado | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| ultima_ruta | grux, manada | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| camara | eco, manada | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| gran_mercado | grux, manada, mohocrata | 6/8/12 | Completo, con caso y tres retos (fase 5) | Jugable |
| colmena | eco, mohocrata | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| poligono | jubilado, manada | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| paso | jubilado, mohocrata | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| cumbre | plegado | 10/12/16 | Completo, con caso y tres retos (fase 5) | Jugable |
| camino | grux, plegado | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| valle | eco, grux, plegado | 6/8/12 | Completo, con caso y tres retos (fase 5) | Jugable |
| canon | eco, grux | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| cementerio | grux, jubilado, manada | 6/8/12 | Completo, con caso y tres retos (fase 5) | Jugable |
| sendero | manada, plegado | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| encrucijada | eco, grux, jubilado, plegado | 5/7/10 | Completo, con caso y tres retos (fase 5) | Jugable |
| gran_cruce | eco, grux, jubilado, plegado | 5/7/10 | Completo, con caso y tres retos (fase 5) | Jugable |
| antecamara | eco, plegado | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |
| instalacion | eco, plegado | 8/10/14 | Completo, con caso y tres retos (fase 5) | Jugable |

Desde el 28-dic no queda ninguna zona sin contenido: las 24 tienen caso y retos.

### Especies implementadas

| Especie | Color | Material | Sprite |
|---|---|---|---|
| jubilado | #a0a8b8 | nanoacero | jubilado_hierro |
| mohocrata | #8fbf60 | bioceramica | mohocrata |
| plegado | #c8b8e8 | fibra_fotonica | plegado |
| eco | #8fdbd8 | cristal_plasma | eco |
| grux | #d8985a | restos | grux |
| manada | #a8c860 | gel_memoria | manada |

### Pruebas de contenido

- `tests/zones/content_test.gd`: 7 pruebas + 2 nuevas (14-nov) sobre las zonas con objetos, decorado y actores guiados.
- `tests/zones/generic_zone_test.gd`: 1 prueba nueva (14-nov): una zona con actores montada en escena.
- `tests/data/species_content_test.gd`: 3 pruebas nuevas (14-nov) sobre los textos de las especies.
- `tests/simulation/live_dialogue_test.gd`: 2 pruebas nuevas (14-nov) sobre el saludo por oficio.
- El total de la carpeta `tests/zones` se anota en `docs/03_ESTADO.md` con el resultado de la corrida.

## Peligros por zona (28-dic, ADR 0057)

Cada zona declara los suyos en `hazards` (formato en `scenes/zones/zone_hazards.gd`). La tabla del
reparto está en `adr/0057-peligros-por-datos-en-cualquier-zona.md`.

## Cambios permanentes por zona (28-dic, ADR 0060)

Cada zona declara en `changes` lo que le pasa si su caso acaba en guerra o en paz (formato en
`scenes/zones/zone_changes.gd`). El reparto está en `adr/0060-cambios-permanentes-de-zona.md`.

## Habitantes por zona (28-dic, ADR 0067)

Entre todas sus razas, cada zona empieza con al menos 80 habitantes y no pasa de 150 (`population` en `data/zones/*.json`). Lo comprueba `tools/validar_datos.py`.

## Guerras entre zonas (28-dic, ADR 0064)
La zona cuyo caso acaba en guerra ataca a la raza rival de una vecina. Los que ganan se quedan a vivir y los vencidos se refugian con los suyos. Una zona en paz queda a salvo. Ver `adr/0064-guerras-entre-zonas.md`.

## Reparto por partida (28-dic, ADR 0063)
Cada zona declara en `variation` qué se mueve (`npcs`, `evidence`, `points`, `routes`) y a qué puntos (`spots`, `mine_spots`). Al añadir un punto debe ser accesible desde el inicio de la zona; lo comprueba `zone_variation_test.gd`. Un caso puede traer `secret` para que el dato clave lo sepa uno u otro testigo.

## Grupos errantes (28-dic, ADR 0062)

Seis grupos de `data/world/wanderers.json` viajan por las 24 zonas; no pertenecen a ninguna.

## Zonas que desgastan o callan (28-dic, ADR 0061)

Diez zonas declaran `climate` (formato en `scenes/zones/zone_climate.gd`). La tabla está en
`adr/0061-zonas-que-desgastan-o-callan.md`.

## Identidad visual por zona (26-nov, ADR 0044)

Las 24 zonas tienen cuatro fachadas SVG propias y un suelo repetible con bioma
y tinte asignados. Las 32 fachadas de las ocho zonas aprobadas el 18-nov no se
tocaron; las 64 restantes incluyen las de `despliegue_cero`, que conserva su
suelo propio. Los corredores que antes no estaban delimitados ahora declaran
`facades` y `sign` sin cambiar su geometría.

| Bioma | Textura | Zonas |
|---|---|---|
| bosque | `suelo_bosque.png` | despliegue_cero (solo declarada), atajo, paso, sendero, valle |
| ciudad | `suelo_ciudad.png` | cumbre, encrucijada, gran_cruce, antecamara |
| barro | `suelo_barro.png` | desguace |
| taller | `suelo_taller.png` | poligono, taller, camara, el_enchufe, instalacion |
| mercado | `suelo_mercado.png` | gran_mercado, camino, lonja, ultima_ruta |
| archivo | `suelo_archivo.png` | archivo |
| colmena | `suelo_colmena.png` | asamblea, colmena |
| piedra | `suelo_piedra.png` | canon, cementerio |

El tinte solo modula el dibujo: no cambia colisiones, navegación, detección ni
alcances. `tests/zones/zone_visual_identity_test.gd` comprueba las 24
asignaciones, las cuatro fachadas por zona, los carteles y que las bocas siguen
siendo alcanzables. Pendiente: validación visual en partida por el director.
