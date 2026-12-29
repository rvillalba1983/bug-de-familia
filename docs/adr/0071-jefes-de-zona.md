# ADR 0071: jefes de zona

Estado: idea aprobada por el director el 28-dic-2026. Falta que los juegue.

## Decisión

Un jefe por raza, siempre en la misma zona y lejos de la entrada. Recibe hablando.

| Zona | Jefe | Truco en la pelea | Su contra |
|---|---|---|---|
| Desguace de las Nueve | Don Perpetuo (Jubilados) | Llama a dos vecinos | Llevárselo lejos de los suyos |
| Asamblea de las Esporas | La Mayoría Absoluta (Mohócratas) | Se cura con dos votantes cerca | Llevárselo lejos de los suyos |
| Cumbre de los Pliegues | El Octavo Pliegue (Plegados) | Se dobla y no le duele nada; se despliega a tu espalda | Esperar a que se despliegue |
| Gran Mercado | Doña Usura Colmillo (Grux) | Te bloquea las acciones un rato | Guardar las distancias |
| Cañón del Eco | La Última Palabra (Ecos) | El suelo que pisabas te golpea | No quedarse quieto |
| Polígono de Reparto | El Carrito Alfa (Manada) | Embiste en línea recta | Apartarse: si falla, se marea |

- **Convencerlo:** tres preguntas absurdas. Una respuesta mala acaba en pelea.
- **Vencerlo** es para siempre. Si se huye, vuelve a su sitio con la vida entera.
- **El premio es el mismo** por las dos vías: una pieza única que se queda en el suelo hasta que
  quepa. No se reparten por el mapa como las raras del ADR 0069.
- **No se les puede convertir**, y los aturdimientos les duran menos.
- **Datos** en `data/world/bosses.json` y piezas `b01` a `b06` en `rare_pieces.json`; la lógica
  está en `ZoneBoss`. Lo que dura se guarda como marcas del caso de la zona.
- `Guard` gana vida máxima propia y factores de daño y aturdimiento, que también usa el doble.

Vida, daño, tiempos y distancias son provisionales. Su aspecto y su sitio: ADR 0089.
