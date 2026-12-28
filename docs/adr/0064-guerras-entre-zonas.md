# ADR 0064: guerras entre zonas

Estado: alcance aprobado por el director el 28-dic-2026 («Guerras entre zonas»).
Falta que las juegue.

## Contexto

`02_DECISIONES.md` pide que en las zonas lejanas ocurran sucesos grandes, como guerras y
migraciones, que se oigan como rumores o se vean al volver. El final en guerra de un caso solo
afectaba a su propia zona.

## Decisión

- **Qué la provoca:** el caso de una zona acaba en guerra. Una de sus razas marcha contra su
  raza rival de una zona vecina con el paso abierto. Cada zona provoca una guerra por partida.
- **La paz protege:** nadie ataca una zona cuyo caso acabó en paz, ni una ya conquistada.
- **Emisario:** espera junto al paso, en las dos zonas. Se puede parar la guerra con una pieza,
  apoyar a los que atacan, avisar a los que defienden o no meterse.
- **Si estás en la zona atacada**, la batalla se pelea en la calle con `BattleDirector`
  (`begin_war`), aunque la raza que llega no viva allí. Si ganas con tu bando, te dan una pieza.
- **Si no estás**, se decide por sorteo según cuántos defienden y a quién apoyaste.
- **Si ganan los que atacan**, se quedan a vivir. De los vencidos quedan unos pocos y el resto
  se refugia en una vecina donde ya viva su raza. Nadie desaparece del todo.
- **Reparto del código:** `ZoneWars` lleva las cuentas, `ZoneManager` cambia la población
  (`ZoneRecord.people_rules`) y `ZoneFront` lo enseña en la zona actual. Los textos están en
  `data/world/zone_wars.json` y los comprueba `tools/validar_datos.py`.
- **Los casos no cambian:** sus personajes no son habitantes y siguen en su sitio.

`archivo`, `poligono` y `sendero` no tienen rivales al lado y no provocan guerras. `atajo` hunde
con su propia guerra el único paso hacia una rival, así que tampoco.

## Corrección incluida

Al volver a una zona se cargaba el mundo tal como lo dejaste y se perdía lo simulado en tu
ausencia. Ahora se carga lo simulado (`ZoneManager._zone_state`), como pedía el ADR 0027.

## Valores (provisionales)

Marcha de 180 segundos, seis atacantes contra hasta ocho defensores y un 25 % de peso para tu
apoyo. Tras conquistar: 8 a 14 de la raza que manda, 3 o 4 vencidos y 3 refugiados más.

## Comprobado

`tests/simulation/zone_wars_test.gd` y `tests/zones/zone_front_test.gd`. En 32 batallas simuladas
con el jugador quieto ganaron los atacantes 15, en unos 20 a 35 segundos. En la nube cuesta unos
4 microsegundos por fotograma. **Sin comprobar:** jugado a mano, en Windows y si el plazo de la
marcha resulta cómodo.
