# ADR 0083: bichito de chatarra

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Con tres piezas puestas de la misma raza nace un bichito**, dulce y con nombre propio. No se repite
  ningún nombre hasta gastar los dieciséis. Para saberlo, las piezas guardan de qué raza son.
- **Te sigue unos noventa segundos**, también de zona en zona, y se va agriando. Después muta en un monstruo
  que ataca al vecino más cercano, o a ti si eres lo más cercano, hasta morir.
- **No se puede salvar:** se consume solo y los vecinos le devuelven los golpes. Lo que mata no cuenta como tuyo.
- **Si cambias de zona cuando ya es un monstruo**, muere allí.

## Provisional

Piezas necesarias, duración, vida y golpes del monstruo.

## Pruebas

`tests/zones/zone_oddities_test.gd` y `_comprobar_rarezas` en `tools/validar_datos.py`.
