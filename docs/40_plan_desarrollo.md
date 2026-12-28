# Plan de desarrollo

Objetivo inmediato: una beta jugable que demuestre que el sigilo y la investigación son divertidos, antes de invertir en arte final o en simulación masiva. Cada fase acaba con una versión ejecutable, pruebas reales e informe.

| Fase | Contenido | Criterio de aceptación | Necesita |
|---|---|---|---|
| 0. Preparación | Fijar versión de Godot, repositorio, GdUnit4, estructura, escena de prueba con gráficos sencillos | Proyecto mínimo que arranca con sus pruebas | — |
| 1. Movimiento y cámara | Vista inclinada, ratón y teclado, colisiones, orden Y, oclusión y pausa táctica | Moverse y leer el espacio es fiable | — |
| 2. **Sigilo** | Conos de visión, ruido, coberturas, guardia, cámara y dron básicos | **Hito de diversión:** un reto resoluble de tres formas, probado por el director | P-04 provisional |
| 3. Cuerpo modular | Ranuras, inventarios, desgaste, pérdida, sustitución con pausa, muerte, autoguardado y único espacio | Reglas de muerte y guardado superan pruebas | — |
| 4. Conversión | Flujo completo con subconjunto de materiales, objetivos y preguntas | Convertir un objeto da una pieza usable y nunca falla | P-02, P-09 |
| 5. IAs e investigación | 3 activas de un subconjunto, tokens, cola, parloteo; prototipo de investigación con Mohócratas y Jubilados | Investigar, deducir y conversar resulta divertido sin combatir | P-05, P-18 |
| 6. Combate | Tiempo real con coberturas, armas, daño por extremidad | Peligroso, legible y evitable | — |
| 7. **Beta** | Zona de bosque, 4 retos, 2 progenitores, encuentros, peligros | Se completa de varias formas sin matar | P-01, P-08, P-10 |
| Arte | En paralelo desde la fase 2: arte con Godot y SVG, protagonista por piezas y zona de bosque | Se ve bien en el juego y se aprueba | — |
| 7b. Pulido visual e interfaz | Animación, impacto, acabado de pantalla, shaders, escena de convertir, silueta del cuerpo y resto de `42_pulido_visual_interfaz.md` | Aprobado en partida por el director, sin empeorar el rendimiento | Arte verificado en Godot |
| 8. Mundo vivo (en la zona beta) | Acontecimientos, cadenas de consecuencias, misiones emergentes, 36 festividades, nacimientos y llegadas en directo y motor social completo | Sin duplicados ni estados incoherentes | P-11, P-13, P-14 |
| 9. Contenido y pulido | Resto de IAs; batallas y vista de estrategia; música y voces; rendimiento | Medido, estable y documentado | — |
| Post-beta. Mundo completo | Las otras cuatro razas y 13 progenitores, zonas nuevas, cargas y transiciones, tres niveles de simulación, migraciones entre zonas, viaje entre puntos de guardado y consecuencias al salir de la zona | Sin perder ni duplicar nada al cambiar de zona o de nivel | Mapa del director |

## Por qué este orden
El plan anterior ponía el combate antes que la investigación y construía el ecosistema muy pronto. Con el núcleo decidido el 8-nov, lo primero es probar lo más arriesgado y barato de cambiar: si el sigilo divierte. La simulación masiva es lo más caro y se apoya en decisiones aún abiertas, así que va después de la beta.

## Primera sesión de Claude Code
1. Leer `CLAUDE.md`, `00_LEEME.md` y `02_DECISIONES.md`.
2. Comprobar la versión estable de Godot 4 y registrarla.
3. Seguir por la primera fase sin terminar.

## Riesgos a validar pronto
1. Que el arte vectorial mantenga al personaje y el ángulo pieza a pieza.
2. Legibilidad de cuatro brazos y piezas intercambiables en cámara.
3. Lectura de conos de visión con vista inclinada.
4. Coste de arte por dirección.
5. Rendimiento de 40–60 personajes.

## Gestión de cambios
Toda decisión técnica relevante se documenta como ADR. Si obliga a cambiar la experiencia aprobada, se detiene y se pide autorización.

## Plan de continuación (27-dic-2026, aprobado por el director)

Sustituye los pasos del 13-dic. El director aprueba el alcance de cada fase antes de
implementarla.

| Orden | Fase | Contenido | Criterio de aceptación | Necesita |
|---|---|---|---|---|
| 1 | Batalla de la misión | Fusionada en `main` (PR #55, ADR 0052) | El director la juega de principio a fin | — |
| 2 | Rendimiento | Encontrar y reducir el coste de caminar: 148,58 ms por fotograma (unos 7 fps) el 19-nov en la Intel HD 520. Primera mejora hecha (ADR 0053), sin medir aún en ese equipo | Objetivo propuesto: 30 fps (33 ms) en ciudad y caminando, medido con `MEDIR.bat` | Objetivo aprobado y mediciones del director |
| 3 | Zona piloto | Caso de investigación y retos propios en una segunda zona, con el sistema de retos separado de `despliegue_cero`. El Enchufe, hecho (ADR 0054), sin jugar aún por el director | Cada reto se resuelve de tres formas, una sin matar, y hay pruebas de las rutas | Elegir la zona |
| 4 | Batallas en todo el mundo | Llevar `BattleDirector` a las demás zonas, misiones para las otras dos batallas, P-64 y P-65. Hecho en las nueve zonas con razas rivales (ADR 0055), sin jugar aún por el director | Una batalla visible de cada pareja de razas, terminada en partida | Decidido el 27-dic |
| 5 | Retos en el resto de zonas | Las otras 22 zonas, por lotes, con el molde de la piloto. Hechas las 22 (28-dic), sin jugar aún por el director | El mismo que la fase 3, por lote | Fase 3 aprobada |
| 6 | Cierre | Textos y valores provisionales, código sin uso (`BattleSystem` y `TacticalView`, retirados: ADR 0056), documentos con caracteres rotos (reparados) y ramas antiguas | Sin pendientes abiertos en `01_CONFLICTOS_Y_PENDIENTES.md` | Validaciones del director |

En paralelo, cuando el director juegue: P-29, P-42, P-43, P-51, P-52, P-53, P-58, P-59, P-60 y P-62.

## Siguientes fases (28-dic-2026, aprobadas por el director)

El director aprobó once ideas (fases 1 a 8) y después otras ocho (9 a 16); el orden es de Claude
y se le comunicó.

| Orden | Fase | Contenido |
|---|---|---|
| 1 | Retos de las IAs (hecho, ADR 0068) | Proponen retos y apuestas sobre la marcha (cruzar sin ser visto, ganar sin brazos), con premio o burla |
| 2 | Piezas raras y con opinión (hecho, ADR 0069) | Piezas que cambian cómo se juega (brazo gancho, piernas de muelle, cabeza que imita voces) y piezas con voluntad propia (un brazo de Jubilado no pega a los suyos, unas piernas cobardes huyen) |
| 3 | El doble perseguidor (hecho, ADR 0070) | Se forma con las piezas que tira el jugador, las de los muertos que no recoge y las que deja sin recoger tras pasar cerca. Cada vez más completo y más ofendido |
| 4 | Jefes de zona (hecho, ADR 0071) | Uno por raza, con truco propio y pieza única, al vencerlo o convencerlo |
| 5 | Combos entre piezas (hecho, ADR 0072) | Combinaciones ocultas, con pistas de las IAs |
| 6 | Bromas a los vecinos (hecho, ADR 0073) | Disfraz de otra raza, cambio de carteles y rumores falsos |
| 7 | Fama y juicio (hecho, ADR 0074) | Motes, canciones y carteles de «se busca»; juicio absurdo con las IAs de defensa, y una traiciona |
| 8 | Funeral y progenitores (hecho, ADR 0075) | Funeral de una pieza y reunión de progenitores que ponen nota |
| 9 | Memoria de las piezas (hecho, ADR 0076) | Al ponerse la pieza de un muerto se ve un recuerdo suyo: un secreto, una deuda o quién lo mató. Alguno abre una misión y otros mienten |
| 10 | Tus IAs votan (hecho, ADR 0077) | En las decisiones importantes opinan y votan. Si se las ignora mucho, huelga; si se les hace caso, deben un favor |
| 11 | El periódico de la zona (hecho, ADR 0078) | Cuenta cada día lo que ha hecho el jugador, exagerado y mal, y los vecinos lo tratan según lo que han leído |
| 12 | Final a tu medida (hecho, ADR 0079) | Epílogo que repasa zonas salvadas, enemigos, piezas perdidas y la opinión de cada IA |
| 13 | Tu sombra va por libre (hecho, ADR 0080) | De noche hace gestos propios: señala secretos, saluda a enemigos y a veces delata |
| 14 | Culto a tu brazo (hecho, ADR 0081) | Unos vecinos fundan una religión con una pieza tirada: ser su dios, desmentirlo o pedir que la devuelvan |
| 15 | El vecino que sabe que es un juego (hecho, ADR 0082) | Se queja de los fallos, critica las decisiones y pide que no se cierre la partida |
| 16 | Bichito de chatarra (hecho, ADR 0083) | Con demasiadas piezas de la misma raza nace un bichito, dulce y con nombre propio. Sigue al jugador y al poco tiempo muta en un monstruo grotesco que se pelea con cualquiera de la zona hasta morir |
| 17 | Tercera persona (hecho, ADR 0084) | Segunda vista de la misma partida, desde detrás del protagonista. V la cambia |
| 18 | Situaciones que fuerzan la vista (hecho, ADR 0086) | Doce momentos graciosos que cambian la cámara unos segundos |

No elegidas: sueños prestados, la zona que imita al jugador, vender un recuerdo, el día que no pasó, dejarse piezas a propósito, partida nueva con herencia, una IA que se muda, la hora tonta y la cola infinita. Descartado: comercio entre personajes y cargos sociales.
