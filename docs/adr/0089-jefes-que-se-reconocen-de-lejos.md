# ADR 0089: jefes que se reconocen de lejos (29-dic)

Estado: pedido por el director el 29-dic-2026. Falta que lo vea jugando.

## Contexto
El director jugó y no vio a ningún jefe. Había dos causas:
- Los jefes del Desguace y del Cañón esperaban dentro de un edificio: su sitio salía de
  `open_spots`, y en 22 zonas varios de esos puntos caían dentro o pegados a un bloque.
- Los seis usaban el dibujo de su raza, solo algo más grande.

## Decisión
- **Dibujo propio**, variante de su raza: otro color y objetos suyos, en las cinco vistas.
  Los genera `tools/art/jefes_gen.py` a partir de los SVG de la raza (`art/shared/jefe_*.svg`).

| Jefe | Color | Objetos |
|---|---|---|
| Don Perpetuo | Oro | Capa roja, corona y banda |
| La Mayoría Absoluta | Azul eléctrico | Coro de setas y cartel de voto |
| El Octavo Pliegue | Negro | Ocho alas de fuego y un ocho |
| Doña Usura Colmillo | Fucsia | Corona, collar de monedas, sacos y estallido |
| La Última Palabra | Carmesí | Bocinas, ondas y exclamación |
| El Carrito Alfa | Violeta | Carro de la compra, sirena y banderas |

- **Unas tres veces un vecino** (`ZoneBoss.ART_SIZE`, provisional). Solo es visual (ADR 0017).
- El mismo dibujo sirve para hablar y pelear, en 2D y en tercera persona. Son vistas planas, sin
  esqueleto, como los progenitores y cuatro de las seis razas.
- `GuardVisual.bend` deforma a quien no tiene esqueleto: antes el Octavo Pliegue no se plegaba a la vista.
- **Los `open_spots` salen de los edificios** en los datos. También los usan los grupos errantes,
  tu doble y las fiestas. `tools/validar_datos.py` rechaza los que caigan a menos de 75 de un muro.

## Consecuencias
- Don Perpetuo espera ahora junto a los suyos, así que su truco de llamar a dos vecinos sí encuentra a quién.
- Los sitios se leen al entrar en la zona: valen también para partidas guardadas.
