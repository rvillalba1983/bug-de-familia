# ADR 0100: los objetos graciosos, repartidos por las zonas

Estado: aprobado por el director el 29-dic-2026 (programar lo pedido que faltaba). Falta que lo juegue.

## Contexto
P-23 aprobó los objetos graciosos convertibles. Estaban en el catálogo y dibujados, pero 39 de los 51
no salían en ninguna zona y diez de los doce colocados quedaban dentro de un edificio de `colmena`.

## Decisión
- Los 51 están colocados: dos o tres por zona, al aire libre, a más de 900 unidades entre sí, lejos de
  otros objetos, minas y puntos de reparto, y siempre en un sitio al que se llega andando.
- Son cajas con su propio dibujo y su material, como los que ya había. No cambian de sitio entre partidas.
- La pierna y el brazo sueltos de `archivo` y la pierna de `colmena` salen de dentro de sus edificios
  (solo afectaba a partidas sin reparto propio, ADR 0063).

## Provisional
Las posiciones y qué objeto toca en cada zona.

## Pruebas
`tests/zones/objetos_graciosos_test.gd`: están todos y ningún objeto de zona queda dentro de un
edificio ni fuera de alcance.
