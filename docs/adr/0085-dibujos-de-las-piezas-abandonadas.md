# ADR 0085: dibujos de las piezas abandonadas

Estado: pedido por el director el 28-dic-2026 («son muy toscos»). Falta que lo vea jugando.

## Decisión

- **Las piernas y los brazos del suelo usan las formas del protagonista** (`LoosePiece`), tumbados, con los
  cables arrancados, sombra, aceite y tornillos. Sustituyen a los dos dibujos fijos anteriores.
- **Hay 19 brazos y 9 piernas distintos.** El aspecto sale del sitio donde está la pieza, sin gastar azar, y
  es el mismo que llevas al ponértela.
- **Cada una de las seis piezas raras tiene su propio dibujo**, en lugar de un cubo con una estrella.
- **Los restos de una pieza rota y el altar del culto** enseñan la pieza de verdad: su tipo y su aspecto.

**Tamaño en el suelo:** 37 unidades de largo y 42 de ancho las raras. El director vio la primera versión y
pidió la mitad (28-dic).

Cada aspecto se calcula una sola vez y se pinta en una llamada de dibujo.

## Provisional

Grosor del borde claro y tamaño en el altar (74 unidades de largo).

## Origen del recurso

`art/shared/props/rara_r01.svg` a `rara_r06.svg` los genera `tools/art/rare_pieces_gen.py`, escrito por
Claude a mano, sin generadores de imágenes ni material de terceros.

## Pruebas

`tests/art/loose_piece_test.gd`.
