# ADR 0057: peligros por datos en cualquier zona

Estado: alcance aprobado por el director el 28-dic-2026. Falta que los juegue.

## Contexto

La lluvia ácida, las minas, la cámara, el dron y los grupos que te dan el alto solo existían en
`despliegue_cero`, montados a mano en su escena.

## Decisión

- Cada zona declara sus peligros en la sección opcional `hazards` de `data/zones/<id>.json`. Los
  monta `ZoneHazards` (`scenes/zones/zone_hazards.gd`), que documenta el formato, con las mismas
  clases que la primera ciudad. `despliegue_cero` conserva los suyos y no usa esta sección.
- Los grupos son un personaje más del caso (`ronda`), con su diálogo de 5 a 10 segundos. Agachado
  no te paran, y tampoco en plena pelea.
- El dron y la cámara ocupan `Sandbox.drone` y `Sandbox.security_camera`, así que las piezas de
  hackeo funcionan igual en todas las zonas.
- En las zonas genéricas solo acuden a la alarma los vigilantes. Los vecinos y el portero no dejan
  su sitio, y con paz o tregua nadie acude.
- Las minas que saltan y las respuestas a la ronda se guardan en las marcas de la investigación.
- La cortina de lluvia sale de `DespliegueCeroAtmosphere` a `RainView`, que comparten todas.
- `tools/validar_datos.py` comprueba la sección.

## Reparto (provisional)

| Peligro | Zonas |
|---|---|
| Lluvia ácida, con refugios | `asamblea`, `atajo`, `camino`, `canon`, `cementerio`, `colmena`, `cumbre`, `encrucijada`, `poligono`, `sendero`, `ultima_ruta`, `valle` |
| Minas (6 por zona) | `cementerio`, `desguace`, `el_enchufe`, `gran_cruce`, `paso`, `poligono`, `taller` |
| Cámara | `antecamara`, `archivo`, `camara`, `cumbre`, `el_enchufe`, `gran_mercado`, `instalacion`, `lonja` |
| Dron | `camino`, `desguace`, `encrucijada`, `gran_cruce`, `instalacion`, `poligono`, `ultima_ruta` |
| Ronda que da el alto | `antecamara`, `archivo`, `asamblea`, `atajo`, `camara`, `camino`, `canon`, `colmena`, `gran_mercado`, `lonja`, `paso`, `sendero`, `taller`, `valle` |

Las minas están donde viven Jubilados y la lluvia, en zonas al aire libre. También son
provisionales las posiciones, que en una bronca se sumen dos vecinos y los textos de las rondas.

## Comprobado

`tests/zones/zone_hazards_test.gd`: montaje en las 23 zonas, sitios alcanzables, nada junto a
entradas, guardados, personajes u objetos del caso, y persistencia al recargar. Los nueve caminos
de cada caso siguen pasando. Coste de procesador medido
sin gráfica en la nube, con y sin peligros: entre 0,01 y 0,24 ms más por fotograma (`valle`,
`camino`, `poligono`, `instalacion`). Sin comprobar: nadie los ha jugado a mano ni se ha medido
en el PC del director.
