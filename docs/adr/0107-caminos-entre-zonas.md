# ADR 0107: caminos entre zonas con maleza y carteles viejos

- Fecha: 29-dic-2026
- Estado: aprobado (petición del director); falta que lo vea jugando
- Sustituye: P-53 y los apartados de fachadas, fondos y carteles de los ADR 0034, 0035 y 0044

## Contexto

El director, al ver las salidas: «mi idea era que fueran caminos sinuosos o semiescondidos y con carteles
antiguos y gastados. Y ahora son filas de edificios y un cartel mal hecho».

## Decisión

- Cada salida de las 24 zonas es un camino de tierra en forma de S que se pierde al entrar en la zona, entre
  matorrales, rocas y trastos (`entities/world/thicket.gd`). La maleza choca y la rodean los vecinos.
- Al empezar el camino hay un cartel de tablas podridas, con el nombre de la zona vecina pintado a mano y medio
  borrado, y una tablilla con los metros (`entities/world/old_sign.gd`). Las letras se desgastan pero se leen.
  Si el paso se hunde, la tablilla dice «cortado».
- Datos de cada corredor: `rect` (la salida, igual que antes), `trail` (puntos del camino), `thickets` (maleza)
  y `sign_at` (cartel). Los calcula `tools/planos_zona.py`, siempre igual, y los revisa `validar_datos.py`.
- La tierra la dibuja `ZoneDecor.add_trail` en la misma malla del suelo. En tercera persona la maleza gira hacia
  la cámara y se deshace si queda pegada a ella.
- Se retiran las fachadas de corredor (clase, 100 SVG y sus dos generadores), los muros de pasillo, los fondos
  de las bocas y la clave `sign`. Las señales `señal_XX.svg` siguen en la pantalla de carga y la de historia.
- Origen del dibujo: código propio, sin recursos externos.

## Límites conocidos

- La salida de la primera ciudad hacia la Cumbre es más corta y con menos maleza: solo hay 380 unidades hasta la
  muralla. Se movió un árbol 160 unidades para dejar sitio.
