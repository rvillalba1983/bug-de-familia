# ADR 0081: culto a tu brazo

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Una pieza que tiras puede acabar en un altar** en vez de en tu doble (ADR 0070): cuatro de cada diez,
  un culto a la vez y tres por partida. Lo que se llevan los fieles no se lo lleva el doble.
- **Tres salidas:** ser su dios (ofrendas y reputación, hasta que mates a un fiel), desmentirlo (a la primera
  pueden no creerte) o recuperarla, cambiándola por otra o por las bravas. En el cambio se entrega la peor
  pieza que te sobre, y nunca una rara.
- **Al disolverse, la pieza vuelve a tu doble**, como cualquier otra tirada.

## Provisional

Probabilidades, reputación y tiempos.

## Pruebas

`tests/zones/zone_oddities_test.gd` y `_comprobar_rarezas` en `tools/validar_datos.py`.
