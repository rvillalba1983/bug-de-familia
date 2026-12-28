# ADR 0073: bromas a los vecinos

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Datos** en `data/world/pranks.json`; reglas en `scenes/zones/zone_pranks.gd` (`ZonePranks`).
- **Carteles:** dos por zona. Al cambiarlos, hasta doce vecinos cercanos obedecen: se amontonan,
  hacen cola, huyen, se quedan quietos o discuten.
- **Mentiras:** se cuentan hablando con un vecino, una por vecino y visita, y se contagian al pasar
  cerca. Los piques son solo de dos.
- **Tendedero:** ropa de otra raza. Disfrazado se puede pasar por pariente o hablar mal en su nombre.
  A veces te pillan.
- **Quien está en una broma** no recibe otras órdenes: `LiveWorld.is_borrowed`.
- **`Deeds`** (`simulation/deeds.gd`) apunta lo que hace el protagonista en toda la partida. Vive en
  `ZoneManager`, se guarda en el campo `deeds` y sirve también a la fama y a la reunión familiar.
  Las partidas anteriores cargan igual, con la cuenta a cero.

- **Tamaños (28-dic):** carteles, «se busca», lápida y altar se dibujan reducidos
  (`PrankProp.SIZES`) para guardar proporción con los personajes. Solo cambia el dibujo. El resto
  (quiosco, tendedero, alijo y restos) no se reduce: el director da por buenos esos tamaños.

## Provisional

Los tamaños de `PrankProp.SIZES`. Duraciones, alcances y probabilidades, constantes en `ZonePranks`.

## Pruebas

`tests/zones/zone_pranks_test.gd` y `_comprobar_bromas` en `tools/validar_datos.py`.
