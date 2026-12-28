# ADR 0054: caso y retos por datos en cualquier zona

Estado: sistema y zona piloto (El Enchufe) hechos el 27-dic-2026 (fase 3). El director aprobó
la propuesta de caso y retos ese día. Falta que juegue la zona.

## Problema

Los retos vivían dentro de `DespliegueCeroChallenges`, con coordenadas, objetos y personajes de
esa zona. Repetirlo en 23 zonas obligaría a escribir una clase por zona.

## Decisión

- El JSON de una zona puede declarar `case`, con la ruta de su caso en `data/investigation/`.
  Sin `case`, la zona se comporta como hasta ahora.
- El caso usa el mismo formato que ya leía `InvestigationDirector`, con más secciones:
  `challenges`, `objects`, `doors`, `noises`, `gone` y `notices`. El formato está descrito en
  `scenes/zones/zone_challenges.gd`.
- `ZoneChallenges` comprueba los objetivos, abre las puertas y gasta los objetos. Todo el estado
  son marcas del caso, así que se guarda con lo que ya había.
- La lista de retos conocidos del chat (P-32) sale de `ZoneBase` para cualquier zona con caso.
- `despliegue_cero` conserva su clase propia: tiene reglas que no se repiten (Don Ramón, los
  grupos que patrullan, el apagón).

- Un `npc` del caso con `actor` habla desde el personaje guionado del mismo id, así que se le
  puede pegar. Un actor con `hostile` vigila y ataca; con paz o tregua deja de hacerlo.
- Un `npc` con `patient` no se enfada ni pierde opciones por insistir. Lo llevan las máquinas y
  los personajes sin cuerpo, a los que no se puede atacar.
- Las zonas con caso enseñan el chat de las IAs y la ventana de controles, como `despliegue_cero`.
- `tools/validar_datos.py` comprueba que toda marca exigida se pueda conseguir en el caso.

## El Enchufe

| Reto | Hablando | Con sigilo | Por la fuerza |
|---|---|---|---|
| Entrar en la sala | El reloj parado convence al portero | Rejilla, agachado | La llave del portero |
| Sacar la queja | Sello de Doblez, con dos pistas | Cortar la corriente antes | De un tirón: ruido de 1800 |
| Devolver la luz | Paz o tregua entre los dos bandos | Cable suelto, agachado | Cuadro, sin las dos celadoras |

Doblez Tercero, un Plegado que hace cola, no estaba en la propuesta: alguien tenía que dar el sello.

## Pendiente

- Validación del director jugando la zona.
- Textos, nombres, distancias y ruidos son provisionales.
- La guerra de esta zona empieza una batalla real desde la fase 4 (ADR 0055).

## Primer grupo de la fase 5 (27-dic-2026)

Aprobado por el director: `lonja`, `taller`, `desguace` y `atajo`. No ha hecho falta código nuevo.

- Las cuatro repiten la planta de la sala de El Enchufe, girada o movida para que quepa.
- `desguace`: el paso entre la chatarra se puede usar a cualquier hora. La propuesta decía «de
  noche», pero la hora del juego es la real y eso cerraría esa vía durante el día.
- `desguace`: si la mina explota, ya no se puede firmar la paz; la tregua sí.
- `tests/zones/zone_cases_test.gd` recorre los nueve caminos y los finales de las cuatro.

## Segundo grupo de la fase 5 (28-dic-2026)

Aprobado por el director: `asamblea`, `archivo`, `ultima_ruta` y `camara`. Tampoco ha hecho falta
código nuevo.

- Solo `camara` tiene razas rivales: su guerra empieza una batalla.
- `ultima_ruta`: ningún personaje confiesa que el paquete está vacío, como dice el lore.

## Tercer grupo de la fase 5 (28-dic-2026)

Aprobado por el director: `gran_mercado`, `colmena`, `poligono` y `paso`. Sin código nuevo.

- Solo `paso` tiene razas rivales: su guerra empieza una batalla.
- `gran_mercado` y `poligono` usan el molde girado y pegado al borde sur, porque sus manzanas
  ocupan el sitio habitual de la sala.
- `gran_mercado`: la Manada vive allí, pero no es parte del conflicto.

## Cuarto y quinto grupo de la fase 5 (28-dic-2026)

`cumbre`, `camino`, `valle`, `canon`, `cementerio`, `sendero`, `encrucijada`, `gran_cruce`,
`antecamara` e `instalacion`. El director pidió hacerlas seguidas, sin aprobar antes las historias.
Sin código nuevo.

- `camino`, `valle`, `encrucijada` y `gran_cruce` tienen Grux y Plegados: su guerra empieza una batalla.
- `cumbre`: los dos bandos son Plegados (Archivistas y Desplegadores), así que no hay batalla.
- `valle`: los Plegados siguen sin saber que los Grux cobran entrada, como dice el lore.
- `gran_cruce`: no se aclara qué es la farola. `antecamara`: tampoco qué es la esquina.
- `instalacion`: el botón que lo arregla todo sigue sin existir. El que aparece es de un abrigo.
- Dos pruebas contaban los actores guionados de `valle`: pasan de 2 a 5 por el portero y las celadoras.
