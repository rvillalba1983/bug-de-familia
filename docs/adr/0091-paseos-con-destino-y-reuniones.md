# ADR 0091: paseos con destino y reuniones en las que se hace algo

Estado: pedido por el director el 29-dic-2026 («muchos personajes van de un punto a otro y repiten, no da
sensación de que estén dando un paseo»; «si hay reuniones me gustaría que parezca que están reunidos haciendo
algo»). Falta que lo juegue.

## Contexto

Cada vecino iba y venía entre dos puntos separados 90 u, y de vez en cuando corría a otro par de puntos. Los
grupos parados eran casualidad: no hacían nada.

## Decisión

- **Paseos** (`simulation/daily_life.gd`): cada vecino elige un sitio (un objeto, un lugar de paso, un rincón de su
  barrio o de toda la zona), va andando a su propio paso y se para allí un rato. Después elige otro distinto de
  los últimos. Algunos llevan cosas en la cabeza y, si dos se cruzan cerca del jugador, a veces se paran a charlar.
- **Caminos sin quiebros:** `NavGrid.find_walk` endereza la ruta de la rejilla.
- **Reuniones** (`Gathering`, `data/world/gatherings.json`): una por cada 16 vecinos, seis como mucho. Cada una
  tiene actividad, objeto en medio (`GatheringProp`, dibujado por código), turnos, gestos y frases a dos voces.
  Hay doce: petanca, dominó, votación, sombrero, mapa, coro, subasta, reparto, reparación, baile, hoguera (solo de
  noche) y cotilleo. Duran entre 45 y 110 s; al acabar, dos o tres suelen irse juntos.
- **Gestos:** trece animaciones nuevas en `enemy_animations.json`. Las razas sin esqueleto (plegado, eco, grux y
  manada) se inclinan, saltan y se estiran con `BodyPose`, también al andar. Valen en las dos vistas.
- **Noticias:** quien tiene una va a contarla de vez en cuando (45 a 110 s), no a todas horas.
- **Fiestas, duelos y tristeza:** los vecinos bailan alrededor de los adornos, y de duelo se quedan quietos y cabizbajos.
- **Personajes con nombre y rondas:** pasean cerca de su sitio con `Amble` o con el mismo sistema. Los vigilantes que
  atacan y los guardias de los retos de Despliegue Cero conservan sus rondas, porque el sigilo depende de ellas.
- **Azar propio**, sembrado con el de la partida. Las reuniones no se guardan: al cargar se convocan otras.
- Una pelea a menos de 520 u deshace la reunión.

## Medidas (CPU de la nube, sin gráfica, 80 vecinos, 90 s)

| | Antes | Ahora |
|---|---|---|
| Lonja, media por fotograma | 2,08 a 2,34 ms | 2,35 a 2,63 ms |
| Cañón, media por fotograma | 2,22 ms | 2,72 ms |
| Cañón, terreno que cubre cada vecino (diagonal) | 1139 u | 1799 u |

En las 24 zonas hay cuatro o cinco reuniones en marcha y anda más o menos la mitad de la gente.

## Límites

Pasos, tiempos, distancias y cantidad de reuniones son provisionales. Sin medir en el equipo del director.

## Pruebas

`tests/simulation/daily_life_test.gd`.
