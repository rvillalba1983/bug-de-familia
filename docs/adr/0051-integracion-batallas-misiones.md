# ADR 0051: integración batallas ↔ misiones (Fase G)

Estado: decisión del director (alcance B/A: cableado completo en escena,
recompensa solo de standing) del 11-dic-2026, **fusionada en `main` el
11-dic-2026 por el PR #54** (merge `199f8ca`, CI en verde en los 6 jobs de
las corridas `48870177297` y `48870207657`).

## Contexto

`BattleSystem` (`combat/battle_system.gd`) era un sistema huérfano: ningún
nodo de escena lo instanciaba, nadie llamaba a `update_battle()` ni escuchaba
sus señales (`battle_started`, `battle_ended`, `loot_dropped`,
`reputation_changed`, `ai_tactic_used`); solo lo ejercitaban los tests.
`MissionSystem` (`simulation/mission_system.gd`, dentro de `WorldSim`)
crecía desde sucesos con tres plantillas (`pertenencia`, `aviso`, `recado`)
y premiaba con standing, sin saber que existían las batallas. Además, los
ids de botín de batalla (`material_aleacion`, `material_fibra`,
`material_cristal`, `material_restos`) no existen en el catálogo de
conversión (`data/conversion/catalog.json`), así que volcar el botín al
inventario exigiría una tabla de equivalencias nueva.

## Decisiones

1. **Plantilla de misión `batalla`** en `data/world/missions.json`, enlazada
   desde el suceso existente `bronca_fronteriza` (antes `recado`, que sigue
   disponible desde otro suceso). La misión guarda `battle_id`
   (`batalla_frontera_norte`) y `supported_faction` (la especie del
   narrador); si el narrador no es de ninguna facción de la batalla, la
   misión no nace. Los campos nuevos viven en el Dictionary de la misión que
   ya se persiste, así que las partidas viejas no cambian de esquema.
2. **La misión lanza la batalla.** Tras `contar`, la conversación ofrece
   `luchar`; `perform` llama a `BattleSystem.start_battle` con los NPC vivos
   de cada facción en orden de `npc_ids` (determinista) y pasa la misión a
   la etapa `en_batalla`. Sin `BattleSystem` inyectado o sin gente viva para
   algún bando, no empieza nada y el error se hace visible con `push_error`.
3. **El cierre escucha `battle_ended`.** `LiveWorld` crea un hijo
   `BattleSystem`, lo inyecta en `sim.missions.battles`, lo tickea en su
   `_physics_process` y conecta `battle_ended` con
   `MissionSystem.on_battle_ended`: si gana la facción apoyada, la misión se
   cierra `victoria_batalla` con `change_standing(+3)` — el mismo baremo que
   entregar una pertenencia — y si pierde, `derrota_batalla` sin standing.
   Un fin de batalla sin misión abierta se ignora. `BattleSystem` sigue
   aplicando su propia reputación interna y su botín por oleadas; ese botín
   **no** entra en el inventario del jugador (sin equivalencias, ver
   contexto) y queda solo registrado en el resultado de la batalla.
4. **Plazo:** si la misión expira con la batalla en curso, se cierra como
   `ignorada` igual que las demás y el final posterior de la batalla se
   ignora (la batalla en sí no se cancela).

## Consecuencias

- La primera batalla de facciones jugable desde una misión: suceso →
  conversación → batalla visible por oleadas → resultado con efecto en el
  standing persistente.
- Cada zona con `LiveWorld` tiene su propio `BattleSystem` hijo; si el
  jugador cambia de zona a mitad de batalla, el nodo de la zona anterior se
  libera con ella y la misión quedará `en_batalla` hasta su plazo.
- Queda para otra fase, si el director lo quiere: tiquetear un único
  `BattleSystem` persistente entre zonas y la tabla de equivalencias del
  botín hacia el catálogo de conversión.
