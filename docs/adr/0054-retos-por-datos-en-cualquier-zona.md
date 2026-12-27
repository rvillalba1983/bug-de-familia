# ADR 0054: caso y retos por datos en cualquier zona

Estado: sistema hecho el 27-dic-2026 (fase 3). Ninguna zona lo usa todavía: el caso de la zona
piloto está pendiente de aprobar por el director.

## Problema

Los retos vivían dentro de `DespliegueCeroChallenges`, con coordenadas, objetos y personajes de
esa zona. Repetirlo en 23 zonas obligaría a escribir una clase por zona.

## Decisión

- El JSON de una zona puede declarar `case`, con la ruta de su caso en `data/investigation/`.
  Sin `case`, la zona se comporta como hasta ahora.
- El caso usa el mismo formato que ya leía `InvestigationDirector`, con cuatro secciones más:
  `challenges`, `objects`, `doors` y `notices`. El formato está descrito en
  `scenes/zones/zone_challenges.gd`.
- `ZoneChallenges` comprueba los objetivos, abre las puertas y gasta los objetos. Todo el estado
  son marcas del caso, así que se guarda con lo que ya había.
- La lista de retos conocidos del chat (P-32) sale de `ZoneBase` para cualquier zona con caso.
- `despliegue_cero` conserva su clase propia: tiene reglas que no se repiten (Don Ramón, los
  grupos que patrullan, el apagón).

## Pendiente

- Las zonas genéricas no muestran todavía el chat de las IAs, así que `chat_topic()` se calcula
  pero no se ve en ellas.
- `tools/validar_datos.py` no comprueba aún las secciones nuevas. Se añade con el primer caso real.
