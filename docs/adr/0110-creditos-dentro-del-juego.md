# ADR 0110: créditos dentro del juego

- Fecha: 29-dic-2026
- Estado: aprobado (petición del director: «añade ya los créditos donde haga falta»)

## Contexto

Las voces con licencia CC BY 4.0 (ADR 0088), la letra Bangers (OFL) y Godot (MIT) obligan a nombrar a sus autores al
repartir el juego. Hasta ahora solo constaba en `docs/`, que no viaja con el juego. `art/fuentes/OFL.txt` tampoco viajaba.

## Decisión

- `CreditsScreen` (`ui/credits_screen.gd`) se abre desde el menú de inicio, desde F1 y al acabar el epílogo.
- El texto está en `data/ui/credits.json`. Cada obra CC BY lleva uso, título, autores y enlace, y se avisa de que está
  modificada y de que sus autores no avalan el juego.
- «Licencias completas» enseña la OFL y lo que da el propio motor (`Engine.get_license_text`, `get_copyright_info`,
  `get_license_info`), así que se actualiza solo al cambiar de versión de Godot.
- Los presets de exportación incluyen `art/fuentes/OFL.txt`.
- No se citan GdUnit4 ni las herramientas de `docs/DEPENDENCIAS.md`: no van dentro del juego.

## Límites

- Del corpus estonio se cita a los autores de su estudio, porque su ficha no se pudo abrir.
- Pruebas: `tests/ui/credits_screen_test.gd` compara los créditos con la tabla de `docs/creditos_voces.md`.
