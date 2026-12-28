# ADR 0056: retirada del código de batalla sin uso

Estado: aplicado el 28-dic-2026 (fase 6). Está en el plan de continuación aprobado por el
director (`40_plan_desarrollo.md`).

## Contexto

Desde el ADR 0052, las misiones usan la batalla visible (`BattleDirector`). `BattleSystem`
(`combat/battle_system.gd`) y `TacticalView` (`combat/tactical_view.gd`) no los usaba ninguna
escena ni sistema del juego: solo sus propias pruebas.

## Decisión

- Se borran las dos clases y sus seis archivos de pruebas (`ai_tactics`, `battle_loot`,
  `battle_reputation`, `battle_system`, `battle_waves` y `tactical_view`).
- `data/combat/battles.json` conserva lo que lee `MissionSystem` (identificador, nombre,
  descripción y los dos bandos) y la tabla de facciones con sus rivales. Se quitan oleadas,
  terreno, formaciones, recompensas, sucesos y botín, que solo leía `BattleSystem`.
- `battle_catalog_test.gd` deja de comprobar los campos retirados.

## Consecuencias

- El juego no cambia: ganar una batalla sigue dando reputación y una pieza (ADR 0055).
- Las oleadas, las tácticas y el botín por calidad dejan de existir. Si se quieren recuperar,
  están en el historial, hasta el merge del PR #61 (`7514467`).
- Los ADR 0051, 0052 y 0055 siguen describiendo lo que había en su fecha.
