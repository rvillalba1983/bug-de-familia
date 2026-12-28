# ADR 0080: tu sombra va por libre

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **De noche tu sombra tiene ojos y gestos propios** (`scenes/zones/zone_shadow.gd`): señala lo escondido
  más cercano que no has recogido, saluda a los vecinos, se burla de ti o te delata al guardia más próximo.
- **Delatar no es detectar:** el guardia va a mirar a donde estabas, así que da tiempo a irse. Agachado no te delata.
- **Es solo dibujo** (`entities/art/rogue_shadow.gd`): no usa luces del motor ni lee la pantalla (ADR 0059).
- Las rarezas de la partida (ADR 0080 a 0083) comparten un diccionario guardado, `ZoneManager.oddities`.

## Provisional

Tiempos, alcances y probabilidades del gesto.

## Pruebas

`tests/zones/zone_oddities_test.gd` y `_comprobar_rarezas` en `tools/validar_datos.py`.
