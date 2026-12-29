# ADR 0113: la primera ciudad también cambia de una partida a otra

Estado: aprobado por el director el 29-dic-2026 («Si», a hacer lo que quedaba a medias). Amplía el
ADR 0063, donde solo se movían tres pruebas. Falta que lo juegue.

## Decisión

- **Se mueven ahora:** Paca y Eusebio, Seta y Anselmo (cada pareja junta, porque hablan entre ellos), el
  escondite de Manolo con su rastro de aceite, las dos soldaduras de Don Ramón, las dos cajas, la mina suelta,
  el brazo y la pierna del suelo, el banco, los dos objetos graciosos y las doce minas de tierra de nadie.
- **`sets`** en `variation`: repartos aparte, cada uno con sus puntos, para que lo de un barrio no salga en otro.
- **`bundles`**: cosas que solo tienen sentido juntas; cada partida elige una de las opciones.
- **No cambia** lo atado a un edificio: bobina, etiqueta, muro agrietado, panel, central, depósito, rondas y
  guardias. Lo que cuentan los personajes sigue siendo cierto en cualquier reparto.
- La ciudad lee esos puntos de la definición que le da `ZoneManager`; `DespliegueCeroLayout` conserva los edificios.
- Las partidas empezadas siguen con el reparto que ya tenían.

## Pruebas

`tests/zones/zone_variation_test.gd`: todo punto es accesible, nada cae encima de otra cosa en 60 repartos, las
minas quedan a más de 100 u y la ciudad se monta con su reparto. `tools/validar_datos.py` comprueba `sets` y `bundles`.
