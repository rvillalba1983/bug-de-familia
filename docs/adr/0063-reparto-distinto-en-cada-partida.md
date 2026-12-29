# ADR 0063: reparto distinto en cada partida

Estado: alcance aprobado por el director el 28-dic-2026 («Partidas que no se repiten»).
Aplica «Retos diseñados» de `18_encuentros_misiones_progenitores.md` y «Segunda partida» de
`02_DECISIONES.md`. Falta que lo juegue.

## Contexto

El diseño pide que los retos estén en puntos fijos durante una partida y se distribuyan de otra
forma en la siguiente, con el mapa y la historia base iguales. Hasta ahora todo salía siempre
en el mismo sitio.

## Decisión

- **Qué cambia en las 23 zonas:** el sitio de los testigos que están al aire libre, de las
  pruebas que no dependen de un lugar, de las cajas y piezas sueltas, del progenitor (dentro de
  su zona) y de las minas.
- **Quién sabe el secreto:** en 12 casos, lo que destraba un reto lo cuenta uno u otro de los
  dos testigos. El que no lo sabe lo dice con otras frases (`secret` en el caso).
- **Primera ciudad** (ampliado en el ADR 0113): solo se mueven tres pruebas (`e_sombrero`, `e_acta` y `e_placa`). Su
  geometría la comparten sistemas propios y casi todo está atado a un edificio.
- **Qué no cambia:** mapa, salas, puertas, guardias, historias, finales y rondas.
- **Puntos autorizados, no al azar libre.** Cada zona declara en `variation` los puntos válidos.
  Como todos son accesibles, cualquier reparto se puede resolver. No hay dos cosas en un punto.
- **Se sortea una vez y se guarda.** La partida nueva lleva `layout_seed`; al entrar por primera
  vez en una zona, `ZoneManager` pide el reparto a `ZoneVariation` y lo guarda en `ZoneRecord`.
- **Partidas anteriores:** no tienen `layout_seed` y siguen con el reparto de siempre.

`profile["seed"]` no servía como semilla porque se sobrescribe con la de la zona actual.

## Comprobado

`tests/zones/zone_variation_test.gd`, y en `zone_cases_test.gd` los 12 casos con el secreto en el
otro testigo. `tools/validar_datos.py` comprueba `variation` y `secret`. En la nube, un reparto
cuesta unos 0,05 ms y solo ocurre la primera vez que se entra en una zona. **Sin comprobar:**
jugado a mano, en Windows y si los puntos elegidos resultan naturales.
