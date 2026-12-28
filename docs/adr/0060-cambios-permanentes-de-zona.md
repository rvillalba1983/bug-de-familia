# ADR 0060: cambios permanentes de zona por datos

Estado: alcance aprobado por el director el 28-dic-2026 («Zonas que cambian para siempre»).
Falta que los juegue.

## Contexto

`02_DECISIONES.md` y `15_mundo_tiempo.md` fijan que la geometría de una zona no cambia y que los
cambios relevantes persisten como estados diseñados de antemano, como un puente roto o una
inundación. El guardado tenía sitio para ellos (`ZoneRecord.changes`), pero nadie lo usaba.

## Decisión

- Cada zona declara sus cambios en la sección `changes` de `data/zones/<id>.json`. Los aplica
  `ZoneChanges` (`scenes/zones/zone_changes.gd`), que documenta el formato, también en
  `despliegue_cero`.
- Los provoca el final del caso: la guerra estropea la zona, la paz la mejora y la tregua la deja
  como estaba.
- Tres tipos: `flood` (charcos que frenan a todos y delatan a quien no va agachado), `cut` (un
  paso a otra zona se hunde) y `calm` (un peligro de la zona desaparece).
- Un paso hundido corta los dos lados. La vecina lo sabe por el registro del gestor
  (`ZoneManager.is_passage_cut`). El viaje rápido sigue llegando, al punto de inicio.
- El cambio llega seis segundos después del final, nunca en mitad de una conversación ni con
  alguien encima del hueco, y después no se puede deshacer en esa partida.
- El hueco asoma más allá de los edificios del pasillo, porque en las salidas este y oeste las
  fachadas tapan el interior (P-53) y no se vería.
- `tools/validar_datos.py` comprueba la sección y que, con todos los pasos hundidos a la vez, se
  siga llegando andando a cualquier zona.

## Reparto (provisional)

- Pasos que se hunden con la guerra: `atajo`-`colmena`, `camino`-`poligono`,
  `canon`-`instalacion`, `desguace`-`taller`, `encrucijada`-`valle`, `paso`-`gran_cruce` y
  `valle`-`cementerio`. En las otras 17 zonas la guerra inunda el suelo.
- La paz quita un peligro en las 24 zonas: la lluvia, las minas, la cámara o el dron.
- También son provisionales la posición de los charcos, los textos, la espera, el freno
  (velocidad por 0,6) y el alcance del chapoteo.

## Comprobado

`tests/zones/zone_changes_test.gd`: las 24 zonas aplican los dos cambios y se sigue llegando a
personajes, puntos de guardado y pasos abiertos; el cambio sobrevive al guardado. Capturas de
los 17 charcos y de cuatro huecos. **Sin comprobar:** jugado a mano, en Windows y en la gráfica
del director.
