# ADR 0062: grupos errantes por el mapa

Estado: alcance aprobado por el director el 28-dic-2026 («Grupos errantes por el mapa»).
Aplica el apartado «Grupos errantes» de `18_encuentros_misiones_progenitores.md`. Falta que los juegue.

## Contexto

El diseño pide grupos que se muevan al azar por el mapa, te den el alto, recuerden lo que les
haces y se puedan pelear, comprar o mandar contra otro grupo. Solo había rondas fijas, atadas a
una zona (`encounters`, ADR 0057).

## Decisión

- **El mundo lleva las cuentas.** `Wanderers` (`simulation/wanderers.gd`), que pertenece a
  `ZoneManager`, sabe dónde está cada grupo, cuánto le queda, cuántos son y qué recuerda. Se
  guarda en la clave `wanderers` de la partida; una partida anterior los empieza en su sitio.
- **La zona los enseña.** `ZoneWanderers` (`scenes/zones/zone_wanderers.gd`) dibuja a los que
  están en la zona actual, los pasea y ejecuta tus respuestas. Llegan y se van andando por el
  camino que toca. No cruzan pasos hundidos y no coinciden dos en una zona, salvo de caza.
- **Conversación del caso.** Entran como personajes de paso (`add_visitor`) y usan las mismas
  conversaciones con límite de tiempo. No cuentan como personajes del caso ni descubren retos.
- **Textos por datos:** `data/world/wanderers.json`, comprobado por `tools/validar_datos.py`.
- **Memoria:** cada grupo guarda lo último que decidió sobre ti: amigo, enfadado o vencido.
  Los amigos no te paran, los enfadados te atacan si callas y los vencidos te evitan.
- **Pelea:** el dibujo se cambia por tres guardias reales. Si caen todos, sueltan una pieza y
  desaparecen una temporada. Si escapas, los que queden se reagrupan.
- **Caza:** el grupo va a por su rival por el camino más corto. Al cruzarse gana uno al azar.
  El rival siempre sabe quién los mandó; el que cazaba solo se enfada contigo si pierde.
- **Pista:** a cambio de una pieza, o por amistad, te dicen dónde hay un progenitor y esa zona
  pasa a ser conocida para el viaje rápido.

## Valores (provisionales)

Seis grupos de tres, uno por raza. Paran entre 80 y 160 segundos en cada zona (25 si van de
caza). Un grupo derrotado tarda 480 segundos en volver.

## Comprobado

`tests/simulation/wanderers_test.gd` y `tests/zones/zone_wanderers_test.gd`. En la nube cuesta
unos 6 microsegundos por fotograma. **Sin comprobar:** jugado a mano, en Windows y si la
frecuencia de los encuentros resulta buena.
