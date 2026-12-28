# ADR 0070: tu doble te persigue

Estado: idea y origen de las piezas aprobados por el director el 28-dic-2026. Falta que lo juegue.

## Decisión

- **De qué se hace:** de las piezas que tiras en el panel, de las que hay en el suelo y dejas
  atrás tras pasar cerca, y de los muertos junto a los que pasas sin convertirlos. De los
  muertos solo coge lo que le falta, y como mucho una pieza cada 30 segundos.
- **Las piezas raras del suelo no las toca:** siguen esperando a que tengas hueco.
- **Crece por etapas:** con tres piezas te sigue y opina, pero no ataca; con cinco va a por ti;
  con las siete pega y aguanta más. Cada derrota lo hace volver más resistente y más ofendido.
- **Te sigue de zona en zona.** Si en minuto y medio no hay pelea, se marcha y vuelve más tarde.
- **Al vencerlo recuperas** sus piezas, primero las mejores, hasta donde te quepan. Las raras
  que no quepan se las queda para la próxima. No se puede convertir.
- **Se dibuja con el arte del protagonista** y solo con las piezas que ha recogido.
- **Reparto del código:** `Pursuer` lleva las cuentas y se guarda con la partida; `ZoneDouble`
  recoge, lo saca a la calle y lo mueve; `BodyDouble` es un `Guard` con otro dibujo. Las frases
  están en `data/world/body_double.json`.

Distancias, tiempos, vida y daño son provisionales (constantes de esas tres clases).
