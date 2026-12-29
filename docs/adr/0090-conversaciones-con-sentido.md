# ADR 0090: conversaciones con sentido

Estado: pedido por el director el 29-dic-2026 («algunas no tienen sentido las respuestas y en otras no tienen
sentido las opciones iniciales»). Falta que las lea jugando.

## Qué fallaba

- Las 900 charlas de los vecinos salían de diez plantillas con opciones genéricas («Sí», «Sigue», «Vale») que no
  dependían de la frase, y a veces el vecino decía lo que tenía que preguntar el jugador.
- El vecino volvía a decir su última frase encima de la reacción a lo elegido.
- «Volver», «Adiós» y «Me largo» contaban como insistir: repetirlos acababa en pelea.
- Fuera de Despliegue Cero, quien regalaba una pieza no la daba.
- Los jefes de cada caso seguían con la queja inicial después de la paz, la tregua o la guerra.

## Decisión

- **El vecino abre con una afirmación y cada opción es una réplica a esa frase**, con su propia respuesta. Cada tema
  de `tools/conversaciones/<especie>.py` son cinco parejas de pregunta y respuesta, una pulla, un elogio, un regalo
  y una queja del rival de verdad. `tools/validar_conversaciones.py` rechaza las etiquetas genéricas.
- **Los nodos traen solo lo que se dice; el motor añade cómo salir**: «Otra pregunta», «Cambiar de tema» y
  «Me largo». Un nodo final puede no tener opciones.
- **Las preguntas generales de cada raza** están en `data/conversation/trees.json`; `DialogueTrees` solo las carga.
- **Solo cansan las preguntas repetidas** (P-35). Tras 2 a 5 respuestas la pregunta desaparece con una queja; la
  segunda agotada trae un aviso y la tercera, pelea. Navegar, despedirse, las misiones y lo que hace avanzar un caso
  no cuentan.
- **El regalo es una pieza de repuesto real**, una sola por vecino, y se recuerda al guardar. Si no cabe, se dice y
  no se gasta.
- **Tras el desenlace**, los dos jefes de los 25 casos abren con lo que ha pasado (`later`).

## Provisional

Número de avisos antes de la pelea (2) y repeticiones por pregunta (de 2 a 5).
