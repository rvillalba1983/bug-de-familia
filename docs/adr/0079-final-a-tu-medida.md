# ADR 0079: final a tu medida

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Sigue sin haber final fijo** (`02_DECISIONES.md`): el epílogo lo pide el jugador en un quiosco, con
  seis zonas decididas o más, y después puede continuar la partida.
- **Siete páginas** (`simulation/epilogue.gd`, `data/world/epilogue.json`): portada con tu mote, zonas,
  quién te odia, piezas perdidas, nota de la familia, lo que opina cada IA y el final.
- **Seis finales**, según lo que más hayas hecho. Matar a veinte o gastar doce bromas pesa más que
  cualquier acuerdo.
- **Al decidir las 24 zonas** se avisa una vez. «Volver al principio» guarda antes y no borra nada.

## Provisional

Los mínimos, en `data/world/epilogue.json`.

## Pruebas

`tests/zones/zone_press_test.gd` y `_comprobar_final` en `tools/validar_datos.py`.
