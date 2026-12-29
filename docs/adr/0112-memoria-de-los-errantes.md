# ADR 0112: los grupos errantes lo recuerdan todo y las IAs contestan por ti

Estado: aprobado por el director el 29-dic-2026 («Si», a hacer lo que quedaba a medias). Amplía el
ADR 0062. Falta que lo juegue.

## Contexto

Cada grupo recordaba solo lo último que le habías hecho, y las IAs no intervenían en la conversación.

## Decisión

- **Historial** (`Wanderers.history`): se cuentan regalos, insultos, palizas, huidas, cacerías y chivatazos.
  Al encontrarte sacan hasta dos recuerdos, con las veces que ha pasado.
- **Consecuencias:** a la segunda vez que les cuelas lo mismo ya no cuela; tras dos palizas no perdonan con
  palabras; un regalo antiguo compra un perdón; cada recuerdo da 4 s más para contestar.
- **Tus IAs:** en el 70 % de los encuentros, una de las que llevas se ofrece a contestar. Unas ayudan, otras
  sabotean y otras depende (`ais` en `data/world/wanderers.json`, las 20 IAs).
- Las partidas anteriores empiezan con el historial vacío.

Todos los números son provisionales.

## Pruebas

`tests/zones/zone_wanderers_test.gd` y `tests/simulation/wanderers_test.gd`.
