# ADR 0052: las misiones de batalla usan la batalla visible

Ampliado por el ADR 0055 (otras zonas, P-64 y P-65).

Estado: decisión del director del 27-dic-2026 («Arreglar la batalla de la misión»).
Sustituye los puntos 2 y 3 del ADR 0051 en lo que toca a `BattleSystem`.

## Contexto

La misión `batalla` (ADR 0051) lanzaba `BattleSystem` (`combat/battle_system.gd`), que
solo hace cálculos: ningún nodo dibuja sus señales, no toca a los habitantes del mapa y
el jugador no podía intervenir. Además estaba descompensado. Simulado 200 veces a 60
pasos por segundo con 18 contra 18, ganó `faction_a` (jubilados) las 200 y duró 4,6 s
de mediana: las tácticas de los dos bandos solo restan gente al bando B y las
probabilidades «por turno» se tiran en cada fotograma. Las pruebas no lo detectaban
porque decidían el ganador a mano.

El juego ya tenía otra batalla, `BattleDirector` (ADR 0012): los habitantes pelean en la
tierra de nadie, el jugador puede participar y hay vista de estrategia.

## Decisión

1. `MissionSystem` ya no conoce `BattleSystem`. La escena le da `battle_launcher`, que
   recibe el id de la misión y la especie apoyada y devuelve si la batalla ha empezado.
2. `LiveWorld` lo conecta con `BattleDirector.begin_joined()`, que empieza con el jugador
   ya en el bando del narrador, sin volver a preguntar.
3. La misión se cierra con `finished`: victoria (+3 de reputación), derrota o tablas. Solo
   la cierra la batalla que ella lanzó, no las demás.
4. Si no se puede empezar (otra batalla en marcha o menos de 3 por bando), el narrador lo
   dice y la misión se puede reintentar.
5. Si el narrador cae en la batalla, la misión espera al resultado en vez de cancelarse.
6. Donde no hay `BattleDirector` no nacen misiones de batalla. Hoy solo lo tiene
   `despliegue_cero`.

## Consecuencias

- Al unirse se aplica también la reputación de `BattleDirector` (+8 al bando propio y −12
  al rival), igual que al unirse desde su ventana.
- `BattleSystem` y `TacticalView` quedan sin uso en el juego, solo con sus pruebas.
  Retirarlos es una decisión aparte.
- En `el_enchufe`, `paso` y `taller`, donde también viven jubilados y mohócratas, el
  suceso `bronca_fronteriza` ya no da misión hasta que la batalla visible exista allí.
- Sigue abierto P-64: al cambiar de zona o recargar en plena batalla, la misión queda
  `en_batalla` hasta su plazo.
