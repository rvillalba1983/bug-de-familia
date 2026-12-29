# ADR 0104: relaciones propias entre las seis razas

Estado: aprobado por el director el 29-dic-2026 (programar lo pedido que faltaba). Falta que lo juegue.

## Contexto
P-10 decidió que las relaciones iniciales salen del lore y cambian con la partida. Solo había un número
por zona, pensado para Mohócratas y Jubilados.

## Decisión
- Cada una de las quince parejas tiene su relación, de -100 a 100, con su porqué sacado de
  `50_lore.md` (`data/world/species_relations.json`). `SpeciesRelations` las guarda dentro de `WorldSim`:
  cada zona tiene las suyas.
- **Cambian** con sucesos, misiones, batallas, bromas y rumores, solo entre las razas implicadas. Los
  textos que hablan de «las dos razas» usan la pareja principal: los rivales o, si no hay, la peor.
- **Se nota:**
  - al llegar por primera vez, las IAs cuentan qué dos razas no se tragan y por qué, y avisan cuando
    una pareja cambia de trato;
  - ayudar o dañar a una raza salpica a sus amigos y a sus enemigos;
  - bodas mixtas solo entre razas que se llevan bien, boicots solo entre las que se odian.
- Las batallas siguen siendo solo entre razas rivales, como decidió el director.
- Las partidas anteriores conservan su número en la pareja principal.

## Provisional
Los valores iniciales, los umbrales de trato y cuánto salpica (`STRONG_BOND`, `ECHO_STANDING`).

## Pruebas
`tests/simulation/species_relations_test.gd` y `_comprobar_relaciones` en `tools/validar_datos.py`.
