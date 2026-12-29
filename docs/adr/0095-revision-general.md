# ADR 0095: revisión general, las mismas reglas en las 24 zonas

- Estado: aceptada (29-dic-2026). Petición del director: revisar todo lo hecho, sobre todo lo de opencode.

## Qué pasaba

Las pruebas pasaban, pero jugando fallaban cosas decididas:

- **Peleas (P-37).** Al caer el primer rival, o al moverse con el teclado, el protagonista dejaba de pegar para
  el resto de la pelea: el clic no engancha durante la pelea y nadie volvía a enganchar solo.
- **Rumores (P-14).** Duraban 7 segundos en vez de los 4 minutos decididos, y comparar versiones no se ejecutaba.
- **Apagón de los Jubilados.** A las 8:00 todos los vecinos Jubilados pasaban a atacar al jugador.
- **Reglas que solo existían en la primera ciudad:** comentarios del protagonista, piezas que explotan, piezas
  que dependen de la noche, pistas de Ma-Ma-Matriz y Conspi-Ranoia, avisos de peligro, forzar puertas, robar
  piezas, malmeter entre razas y el resumen al morir.
- Los 24 sitios nombraban los lugares de la primera ciudad («el bosque», «el barrio norte»).
- Convertir a un vecino aturdido no lo quitaba de su zona; las huellas de los progenitores se perdían al recargar.

## Decisión

- `CombatSystem` busca al siguiente rival que ya persigue al protagonista. Si el jugador se mueve a mano, solo
  pega a quien tenga al lado y no le quita el mando. Nunca engancha a quien no pelea (P-39).
- Si te descubren agachado, la pelea empieza al levantarte.
- `Guard.set_night_rest` recuerda cómo era cada cual de día.
- Lo común a todas las zonas vive en `ZoneBase`; la primera ciudad solo añade lo suyo.
- Los nombres de lugar salen de `ZoneDefinition.places()`, con `places` opcional en el JSON de la zona.
- El mundo de las demás zonas también espera en pausa.

## Provisional

`NEXT_TARGET_RANGE` (420) y `HOME_OUTSKIRTS` (200).

## Segunda tanda: sitios imposibles

- Diez objetos de la Colmena, las rutas de dos personajes del Cementerio y varias piezas del
  Archivo, el Atajo, la Asamblea y la Lonja estaban dentro de edificios. Se han movido al sitio
  libre más cercano. También los objetos que caían encima del punto de inicio.
- Quien patrulla en línea recta y choca con una pared rodea por la rejilla a los 0,5 s, sin pararse a mirar
  (`Guard.STUCK_TIME`, provisional).
- Comprobado en las 24 zonas, con las puertas de los retos abiertas: a todo se llega a menos de
  `Interactable.RANGE` y nadie se queda atascado en 25 s.

## Tercera tanda: leer y llegar

- El chat de las IAs quita mensajes viejos hasta que cabe el nuevo; las opciones de conversación ya no lo tapan.
- Los avisos largos siguen en otra línea y llevan borde. El menú de viaje se reparte en columnas.
- Lo perdido de una misión nunca cae dentro de una pared.
