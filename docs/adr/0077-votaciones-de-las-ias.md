# ADR 0077: tus IAs votan en las decisiones gordas

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Decisión gorda:** la respuesta que cierra la historia de una zona (paz, tregua o guerra) y las que
  se dan al emisario de una guerra. `InvestigationDirector.annotate` escribe al lado quién la vota.
- **Voto:** cada IA tiene su orden de preferencias en `data/ai/votes.json`. Puede votar «esperar»; si
  gana esa opción o hay empate, decidir no ofende a nadie.
- **Consecuencias:** dos veces seguidas sin hacer caso, huelga de minuto y medio (ni hablan ni ayudan).
  Dos veces seguidas haciendo caso, deben un favor: en la siguiente pelea gritan y aturden a los
  enemigos cercanos. Se guarda con el equipo de IAs.

## Provisional

Límites y duraciones, constantes en `ZoneVotes`.

## Pruebas

`tests/zones/zone_votes_test.gd` y `_comprobar_votos` en `tools/validar_datos.py`.
