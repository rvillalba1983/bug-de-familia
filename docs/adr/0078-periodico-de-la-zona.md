# ADR 0078: el periódico de la zona

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **«El Bulo Diario»** (`simulation/press.gd`, `data/world/press.json`): un quiosco por zona. Convierte
  las hazañas de `Deeds` en noticias exageradas; la portada es para lo peor.
- **«Cada día»** se entiende como edición: el calendario del juego sigue la fecha real y sería demasiado
  lento. Sale una al entrar en una zona con dos hazañas nuevas o más, y después cada ocho minutos.
- **Se lo creen:** el tono de la portada cambia la reputación en la zona, el ánimo de los vecinos y lo
  que te dicen.
- **Rectificación:** se puede exigir una vez por edición. Sale bien o fatal, a partes iguales.

## Provisional

Tiempos y efectos, constantes en `ZonePress` y `Press`.

## Pruebas

`tests/zones/zone_press_test.gd` y `_comprobar_prensa` en `tools/validar_datos.py`.
