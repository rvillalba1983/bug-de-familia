# ADR 0075: funeral de una pieza y reunión de progenitores

Estado: ideas aprobadas por el director el 28-dic-2026. Falta que las juegue.

## Decisión

- **Funeral** (`scenes/zones/zone_funeral.gd`, `data/world/funeral.json`): una pieza que se rompe deja
  restos durante cuatro minutos. Al enterrarlos vienen hasta seis vecinos y hay tres discursos.
- **Ladrón:** la mitad de las veces un invitado huye con los restos. Si lo alcanzas, sigue el entierro.
  Si escapa, la pieza se la queda tu doble.
- **Recuerdo:** el entierro da un repuesto «de luto» del mismo tipo, que recibe menos daño, y una lápida
  que dura hasta salir de la zona.
- **Reunión** (`scenes/zones/zone_reunion.gd`, `simulation/family_grades.gd`, `ui/reunion_screen.gd`,
  `data/world/reunion.json`): se presentan los quince. Cada uno mira una sola cosa de `Deeds`; hablan
  los cinco con la nota más extrema y se ven las notas de todos.
- **Finales según la media:** orgullo (una pieza de la familia), consejo (arregla la pieza más gastada)
  o bochorno (una IA se calla un minuto).
- **Cuándo:** la primera con quince hazañas y las siguientes cada cuarenta, nunca en combate.

## Provisional

Notas, umbrales y tiempos, constantes en esos archivos.

## Pruebas

`tests/zones/zone_family_test.gd` y `_comprobar_familia` en `tools/validar_datos.py`.
