# ADR 0115: un suceso gordo cambia el humor de una raza durante unos días

Estado: propuesto por Claude y aprobado por el director el 29-dic-2026 («Si»). Cumple P-14 («Un suceso grande altera a
esa especie en la zona durante unos días»). Falta que lo juegue.

## Contexto

`EventSystem.moods` lo apuntaba para un solo suceso, la lluvia de sal, y nadie lo leía.

## Decisión

- **Cuatro humores** (`SpeciesMoods`, `data/world/moods.json`): miedo, luto, rabia y alegría.
- **Los provocan:** lluvia de sal, fenómenos, fiesta reventada, venganza, boda mixta, la muerte de Don Ramón o de El
  Contestador, ganar o perder una batalla, y matar a tres de la misma raza en diez minutos.
- **Se nota en:** el paso, los gestos, cuánto salen de casa y se reúnen, lo que sienten (y por tanto lo que hacen), el
  saludo de cada raza y la opción «¿Qué os pasa a todos?», que cuenta la causa. Con rabia aguantan un aviso menos
  antes de pegarte. Las IAs lo anuncian al empezar, al acabar y al llegar a la zona.
- **Días de calendario**, de uno a tres. También pasan con el juego cerrado. El humor nuevo sustituye al anterior.
- Se guarda en `moods` dentro del mundo de cada zona. Las partidas anteriores empiezan sin humor.

## Pruebas

`tests/simulation/species_moods_test.gd`; `tools/validar_datos.py` comprueba que cada raza tenga saludo para cada humor.
