# ADR 0087: progenitores con el estilo del protagonista (28-dic)

Estado: aceptado. Sustituye al arte del ADR 0041 (P-58).

## Contexto
El director vio a los progenitores y pidió que se parezcan más al protagonista, «cada uno con sus
características». Los anteriores salían de generadores de imagen: un solo color por figura, trazo
distinto del resto del juego y 43 de las 75 vistas eran la de frente estirada o reflejada.

## Decisión
- Los 15 se dibujan con las mismas reglas que el protagonista: trazo de tinta, degradados de dos
  tonos, cara partida en mitad viva y mitad máquina con ojo luminoso, bufanda, cinturón de hebilla,
  manazas con garras y zapatillas. Reutilizan los colores y la mano de `protagonist_gen.py`.
- Cada uno conserva su color, su oficio y lo que aportó al experimento (`50_lore.md`, sección 13):
  El Susurro tiene tu cola, El Último Mono tu cara, El Avalista brazos de repuesto.
- `tools/art/figura_gen.py` describe la figura una vez con volúmenes sencillos y la gira, así que
  las cinco vistas son coherentes. `progenitores_gen.py` contiene los 15.
- Miden un 15 % más que el protagonista, sin contar su cola (decisión del director, 28-dic):
  `ProgenitorCatalog.VISUAL_SCALE`. Es solo visual (ADR 0017). El Contestador deja de salir ensanchado: `Interactable.art_size` respeta sus proporciones.
- Se borran `progenitores_prompts.py`, `progenitores_raster_a_svg.py` y
  `progenitores_derivar_vistas.py`, que solo servían para el arte anterior.

## Consecuencias
- Los 75 SVG pasan de unos 24 MB a 2,4 MB. La textura que usa la partida mide lo mismo.
- El Contestador solo existe en su centralita: la copia que hacía la ruta de Don Ramón se quitó el 29-dic.
- Siguen siendo vistas planas, sin esqueleto. La lámina del lore (`20_los_quince_progenitores`) es
  una ilustración rupestre aparte y no cambia.
