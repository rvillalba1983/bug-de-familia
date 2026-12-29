# ADR 0103: pelea física con una IA

Estado: aprobado por el director el 29-dic-2026 (programar lo pedido que faltaba). Falta que lo juegue.

## Contexto
El diseño dice que una IA se puede perder para siempre, también por una pelea física con ella. Solo
existía la pérdida por acumular enfados, y sin pelea.

## Decisión
- Al último enfado que aguanta, una IA de mal genio (`fighters` en `data/ai/brawls.json`) no se va: se
  sale de tu cabeza y te pega. Las tranquilas se siguen yendo sin más.
- Espera a que no haya combate, conversación ni batalla. Si cambias de zona, te sigue.
- **Tumbarla** es perderla para siempre. **Aguantar o apartarse** 35 segundos es reconciliarse: vuelve,
  pero al siguiente enfado grave se repite.
- Solo pelea una a la vez. Pega flojo: quiere desahogarse, no matarte.
- `ZoneBrawl` lleva la pelea y `AiBrawler` es un `Guard` con el aspecto del fantasma de esa IA.

## Provisional
Quién pega y quién no, la vida, la fuerza y los tiempos.

## Pruebas
`tests/ai/ai_brawl_test.gd` y `_comprobar_peleas` en `tools/validar_datos.py`.
