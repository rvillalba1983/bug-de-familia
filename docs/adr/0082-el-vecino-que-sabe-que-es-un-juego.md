# ADR 0082: el vecino que sabe que es un juego

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Nemesio sale en una de cada tres zonas** de cada partida, sin textura a propósito. Se queja de fallos
  reales (fotogramas por segundo incluidos), critica lo que más has hecho y te hace un truco una sola vez.
- **Nota cuánto tiempo real llevas sin jugar**, a partir de diez minutos.
- **Al cerrar la ventana pide que no lo hagas**, solo si ya lo conoces y una vez por visita a una zona.
  Cerrar sigue a un clic, y la segunda equis cierra sin preguntar.

## Provisional

Frecuencia, tiempo de ausencia y reparación del truco.

## Pruebas

`tests/zones/zone_oddities_test.gd` y `_comprobar_rarezas` en `tools/validar_datos.py`.
