# ADR 0102: fiestas de las seis razas

Estado: aprobado por el director el 29-dic-2026 (programar lo pedido que faltaba). Falta que lo juegue.

## Contexto
Las 36 fiestas del calendario son de Jubilados o de Mohócratas. En nueve zonas no vive ninguna de las dos
y la fiesta no tenía anfitriones.

## Decisión
- Las 36 fechas no cambian. Cada una la celebran las razas que viven en la zona, por turnos.
- Plegados, Ecos, Grux y Manada tienen seis fiestas propias cada uno (`local` en
  `data/world/festivals.json`), con sus frases y su resto para quien se la perdió.
- `WorldCalendar.festival_for` elige la fiesta según la fecha y las razas: el mismo día y en la misma
  zona siempre sale la misma. Asistir, estropearla y los restos funcionan como antes (ADR 0010).

## Provisional
Los textos y el reparto por turnos.

## Pruebas
`tests/simulation/world_calendar_test.gd` y `tools/validar_datos.py`.
