# ADR 0111: misiones cortas y recintos con historia

- Fecha: 29-dic-2026
- Estado: aprobado (petición del director); falta que lo vea jugando
- Amplía: ADR 0054 (retos por zona), ADR 0106 (planos) y ADR 0108 (estructuras)

## Contexto

El recinto del caso era el mismo cuadrado de edificios en todas las zonas. El director: «quiero que sea variable
dependiendo de la historia del mapa y de la función que le demos con las misiones. Además creo que debería haber más
así en cada zona». Eligió dos misiones cortas por zona, cada una con su recinto.

## Decisión

- **46 misiones cortas**, dos en cada zona menos Despliegue Cero, que ya tiene las suyas. Cada una: alguien cuenta un
  problema, hay un truco (o varios) para entrar en su recinto y al final se decide entre dos cosas.
- La fuente son `tools/misiones/` (textos y plano dibujado con letras) y `tools/recintos.py`, que busca el sitio y
  escribe `data/short_missions/<zona>.json`. **No se editan a mano los JSON**: se regeneran con `tools/planos_zona.py`.
- En el juego, `CaseFile` las suma al caso de la zona: son más personajes, objetos, puertas y diálogos del mismo caso,
  así que se guardan, se cargan y se anuncian igual. `ZoneShortMissions` pone lo nuevo:
  - Condiciones `when`: de noche, de día, agachado, quieto un rato, con repuesto o con una pieza de cierta raza.
  - Final `ending`: mueve la relación con las razas y puede dar una pieza (o arreglar la peor si no cabe).
- El recinto del caso de las 23 zonas tiene su propia planta y su muro (`wall_skin`).
- **21 muros** (`WallSkins`): seto, roca, nieve, papel, archivador, caja, tabla, ladrillo, chatarra, seta, panal,
  diente, hueso, lápida, lona, telón, altavoz, azulejo, tubo, engranaje y obra. Siguen siendo `Wall` (mismo choque y
  transparencia); solo cambia el dibujo, el mismo en las dos vistas. Cada uno con su puerta y su suelo.
- Terminar una misión cuenta como hazaña y sale en el periódico.
- Origen del dibujo y de los textos: código y escritura propios, sin recursos externos.

## Reglas para añadir más

- Pasillos y puertas de al menos dos casillas: por uno de 40 no se cabe.
- Si un truco pide que sea de noche, tiene que haber otra forma de entrar: la noche es la hora real.
- `tests/zones/zone_short_missions_test.gd` resuelve cada misión con cada truco y con sus dos finales.

## Provisional

- Segundos quieto para que cuente (3) y cuánto se mueve la relación con cada raza.
