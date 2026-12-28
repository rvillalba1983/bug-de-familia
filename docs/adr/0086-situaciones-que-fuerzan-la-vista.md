# ADR 0086: situaciones que fuerzan la vista

Estado: pedido por el director el 28-dic-2026 («comportamientos que cambien la vista a veces forzando
una u otra»). Le gustaron las doce propuestas. Falta que las juegue.

## Decisión

- **`ViewGags` (`scenes/zones/view_gags.gd`) se queda con la cámara unos segundos y la devuelve.** Textos,
  duración y normas de cada situación, en `data/world/view_gags.json`; los planos, en `gag_shots.gd`.
- **La vista elegida por el jugador no se toca.** V corta la situación y devuelve la suya.
- **Como mucho una cada cuatro minutos** entre todas, y las más frecuentes tienen además su propia espera.
  La espera se guarda con la partida.
- **No hacen perder peleas:** el jefe, la foto, la mutación y la IA cotilla en plena pelea detienen el juego
  mientras duran. Las tranquilas se cortan en cuanto empieza una pelea.
- **Se apagan en F1**, «Bromas de la cámara». Con «Reducir temblores y destellos» no hay destello ni giro de lado.

| Situación | Cuándo | Qué hace la cámara |
|---|---|---|
| IA cotilla | De vez en cuando; en plena pelea si se la ha ignorado | Te mira de frente |
| Entrada de jefe | Al empezar a pelear con él | Desde el suelo. Si es bajito, primero lo busca en el cielo |
| Tu doble | Cuando te habla | Se pone detrás de él |
| Huida cobarde | Las piernas huyen solas | Se queda clavada viéndote ir |
| Sin cabeza | Pierdes la cabeza y tienes otra | Desde arriba, hasta que te la pones |
| Juicio | Viene el alguacil | Desde arriba hasta el veredicto |
| Vecino enterado | Pasas a su lado en tercera persona | Te la apaga y luego se queja |
| Huelga de IAs | Al declararse | Se cae al suelo y después cuelga del techo |
| Tu sombra | Cuando gesticula de noche | La sigue a ella |
| Bichito | Cuando habla. Al mutar | Lo que ve él. Sale huyendo |
| Culto a tu brazo | Rezan contigo cerca | Encuadra los brazos y te corta la cabeza |
| Foto del periódico | Pierdes una pieza en una pelea | Gira sola, destello y titular |

## Cómo se añade otra

Una entrada en el JSON, un plano en `GagShots` si es en 3D y una llamada a `level.gags.play(id, quien)`.
Si puede coincidir con una conversación abierta, `want` en lugar de `play`.

## Provisional

Duraciones, esperas, distancias y textos.

## Pruebas

`tests/view3d/view_gags_test.gd`.
