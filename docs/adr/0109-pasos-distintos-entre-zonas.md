# ADR 0109: pasos distintos entre zonas

- Fecha: 29-dic-2026
- Estado: aprobado (petición del director); falta que lo vea jugando
- Amplía: ADR 0107 (senderos con maleza y carteles viejos), que sigue valiendo para los senderos

## Contexto

El director, tras ver los caminos: «Los senderos me gustan pero no tienen por qué ser siempre senderos».

## Decisión

- Cada pareja de zonas vecinas tiene su tipo de paso, igual visto desde las dos: `sendero`, `tunel`, `cueva`,
  `escalera`, `puente`, `tuberia`, `verja`, `boca`, `cinta` y `pasillo`. La lista está en `PASSAGES`, en
  `tools/planos_zona.py`, y se guarda en `style` dentro de cada corredor.
- El recorrido, los obstáculos y el cartel viejo no cambian: solo el suelo (`TrailArt`), lo que hay a los lados
  (`PassageStructures`, en los huecos de `thickets`) y un portal en el borde (`PassageGate`).
- El portal choca solo a los lados de la salida y sus huecos entran en `_all_blockers()`.
- Vale para las dos vistas con el mismo modelo que las estructuras (ADR 0108).
- Origen del dibujo: código propio, sin recursos externos.

## Límites conocidos

- Por el puente y las tuberías no hay caída: el agua y el lodo se pisan sin efecto.
