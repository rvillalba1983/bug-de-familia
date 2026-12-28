# ADR 0072: combos ocultos entre piezas

Estado: idea aprobada por el director el 28-dic-2026. Falta que los juegue.

## Decisión

- **Catorce combos** en `data/conversion/combos.json`. Llevar a la vez las piezas que piden da un
  poder que ninguna tiene sola: un efecto pasivo o una tecla nueva (acciones `c01` a `c04`).
- **Condiciones:** por objetivo de la pieza (las acciones que trae), por manía, por ser rara o de
  jefe, o por no llevar nada de metal. Cada condición la cumple una pieza distinta.
- **El poder dura** mientras se lleven puestas. Lo descubierto y las pistas oídas se guardan con el
  cuerpo (`combos` en `ModularBody.to_dict`); las partidas anteriores cargan igual.
- **Pistas:** una IA suelta una cada pocos minutos, sin repetir y antes de los combos para los que
  ya se tiene alguna pieza. El panel de piezas guarda las pistas y lo que hace cada uno.
- `PieceCombos` lo calcula solo cuando cambian las piezas puestas, cada cuarto de segundo.
- **Teclas:** hay seis. La acción de un combo ocupa como tarde la sexta, para que siempre se pueda
  usar aunque las piezas traigan muchas.

Efectos, tiempos y esperas son provisionales.
