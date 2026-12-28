# ADR 0076: memoria de las piezas

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Qué piezas:** las que se sacan de alguien con raza (`ConversionDirector.forged`). El recuerdo va
  en `BodyPiece.memory` y se guarda con la pieza.
- **Cuándo se ve:** la primera vez que se lleva puesta, fuera de combate. Queda escrito en el panel.
- **Tipos** (`data/world/memories.json`): un secreto (una equis donde escarbar), una deuda (se le
  reclama al vecino), quién lo mató (se le puede acusar) o tú matándolo, si fuiste tú.
- **Mentiras:** un tercio largo de los recuerdos es falso. Seguirlos no da nada y acusar a un inocente
  cuesta reputación.
- **Pistas abiertas:** hasta cinco, en `ZoneManager.memory_leads`, y se guardan. La pista muere con el
  vecino al que señala.

## Provisional

Probabilidades y castigos, constantes en `ZoneMemories`.

## Pruebas

`tests/zones/zone_memories_test.gd` y `_comprobar_recuerdos` en `tools/validar_datos.py`.
