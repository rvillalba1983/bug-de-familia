# ADR 0114: vecinos con vida propia y pandillas

Estado: aprobado por el director el 29-dic-2026 («Si», a hacer lo que quedaba a medias). Falta que lo juegue.

## Contexto

Los vecinos solo elegían entre huir, llorar, cotillear, ir de fiesta, trabajar o decir rarezas. No había grupos
dentro de cada raza ni nadie que investigara por su cuenta.

## Decisión

- **Pandillas** (`Gangs`, `NpcState.group`): tres por raza, con nombre y lema. Las reuniones juntan antes a los de la
  misma. Las partidas anteriores asignan una a cada vecino al cargar.
- **Antojos** (`NeighbourPursuits`, `data/world/pursuits.json`): visitar a un amigo, pedir cuentas, hacer las paces,
  regalar, reclutar para la pandilla, investigar y espiar al jugador. `Motivation.pursue` puntúa cada uno con el
  carácter y las emociones. Cambian el afecto, la ira o la pandilla del otro.
- **Investigar:** quien sabe de un robo, una pelea o una muerte va al sitio, interroga a alguien y saca su conclusión.
  Puede acertar, culpar a uno de otra pandilla o culparte a ti. Es lo que contará desde entonces; `TruthLog` no cambia.
- **«¿En qué andas metido?»** es una opción nueva al hablar. A un investigador se le puede dar la razón, confesar o
  colarle un culpable falso.
- **Espiar:** te sigue a distancia, una IA te avisa y, si te acercas, disimula.
- Cinco a la vez como mucho, uno nuevo cada 4 s y siempre cerca del jugador. Azar propio, sin tocar el de `WorldSim`.
  No se guardan, salvo lo que ya ha cambiado (afecto, pandilla y conclusiones).

## Coste (CPU de la nube, 80 vecinos)

De 0,08 a 0,4 ms de media una vez por segundo, con picos de 1,6 ms. Sin medir en el equipo del director.

## Esperar al que viene

Quien ve venir a otro a menos de 380 unidades se para a esperarle: sin eso, muchas visitas perseguían a alguien
que seguía paseando y acababan en nada.

## Límites

Todos los valores son provisionales.

## Pruebas

`tests/simulation/neighbour_pursuits_test.gd`; `tools/validar_datos.py` comprueba los datos.
