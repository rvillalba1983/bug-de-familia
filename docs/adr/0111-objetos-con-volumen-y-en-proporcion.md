# ADR 0111: objetos con volumen y en proporción

- Fecha: 29-dic-2026
- Estado: aprobado (petición del director); falta que lo vea jugando
- Sustituye: los tamaños de objetos de los ADR 0010 y 0073, y los dibujos planos de `props_gen.py` y de P-23

## Contexto

El director pidió «revisión visual de todos los objetos actuales» y «ten en cuenta el tamaño tb». Al ponerlos al lado
de los personajes salieron tres problemas:

- Una cuchara, un anillo o un ratón medían 60 y las cámaras y los paneles 96, cuando un vecino mide unos 36 y el
  protagonista unos 53.
- Casi todos eran iconos planos junto a personajes con volumen.
- Nueve cosas no tenían dibujo y enseñaban el bulto de «objeto perdido»: la consola de El Enchufe, el observador de la
  Antecámara, la mina suelta del Desguace y las seis piezas únicas de los jefes.

## Decisión

- `tools/art/objetos_gen.py` dibuja los 85 objetos de `art/shared/props/` con los mismos trazos, degradados y brillos
  que las piezas sueltas (ADR 0085). `tools/art/rare_pieces_gen.py` dibuja también las seis piezas de los jefes.
- **El tamaño lo manda el dibujo:** cada SVG tiene 3 píxeles por unidad del mundo (`DENSIDAD` en el generador,
  `PropArt.DENSITY` en el juego) y su altura se decide en la tabla `OBJETOS`. Los `size` de los JSON de zonas ya no
  cuentan para los objetos; solo para los personajes, la mina y las piezas raras.
- Lo muy pequeño (un anillo) se dibuja algo mayor que en la realidad para que se pueda ver y pulsar. La zona donde
  se pulsa no se reduce.
- Si falta un dibujo, `PropArt` avisa con un error y una prueba lo comprueba.
- También se rehacen con código los adornos de fiesta, el señuelo del protagonista y sus seguidores, los charcos y los
  cráteres de la primera ciudad.
- Origen: dibujo propio de Claude por código. Sin recursos ni servicios externos.

## Cómo cambiar o añadir uno

Función de dibujo y línea en `OBJETOS` (ancho, alto, alto en el mundo, función), después
`python tools/art/objetos_gen.py <nombre>` y `godot --headless --import`. Para verlos todos junto a los vecinos:
`tools/lamina_objetos.gd`. Pruebas: `tests/art/prop_art_test.gd` y `tests/art/loose_piece_test.gd`.
