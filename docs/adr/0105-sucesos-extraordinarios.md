# ADR 0105: sucesos extraordinarios

Estado: aprobado por el director el 29-dic-2026 (programar lo pedido que faltaba). Falta que lo juegue.

## Contexto
`51_situaciones.md` (apartados 8 y 9) pide fenómenos de gravedad, leyes físicas, atmósfera, espacio y
tiempo, con causa objetiva y consecuencias. Solo existía la lluvia de sal.

## Decisión
| Fenómeno | Qué se nota |
|---|---|
| Gravedad floja | Todos flotan y van lentos; tú corres más |
| Gravedad doble | Todos aplastados y a rastras; tú, un poco menos |
| El tiempo va a tirones | Cada ocho segundos los vecinos vuelven a donde estaban |
| La calle se ha doblado | Los vecinos cambian de sitio por parejas |
| Lluvia de tuercas | Nadie oye nada |
| La luz se ha puesto espesa | Nadie ve lejos |

- Sale uno cada 7 a 12 minutos en la zona donde estás, el primero antes de cinco minutos, y dura 80
  segundos. Nunca en combate, batalla, conversación o lluvia ácida. Salen los seis antes de repetir.
- **La causa** está siempre en la zona, al aire libre y donde se llega andando. Encontrarla la explica,
  lo arregla, une a dos razas y te da fama. Si se pasa solo, una raza culpa a otra.
- Cada raza reacciona a su manera, y lo ocurrido queda como hecho del mundo, con testigos y rumores.
- Al irte de la zona se acaba. No hay cambios permanentes en el terreno: el diseño no los quiere.
- `ZonePhenomena` y `data/world/phenomena.json`, con azar propio.

## Provisional
Todos los tiempos y las fuerzas.

## Pruebas
`tests/zones/zone_phenomena_test.gd` y `_comprobar_fenomenos` en `tools/validar_datos.py`.
