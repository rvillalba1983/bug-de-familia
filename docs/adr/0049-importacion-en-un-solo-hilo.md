# ADR 0049: importación en un solo hilo (30-nov)

Estado: decisión del director del 30-nov, implementada en la rama
`fix/import-un-hilo-30-11` y todavía **sin fusionar**. Coste: 0 créditos.
Sin servicios externos y sin cambiar la versión del motor.

## Contexto

Godot 4.7.2 ha abortado dos veces al importar el proyecto en el CI:

- PR #46 (26-nov): un job de importación de Linux cayó una vez con
  `signal 11`; se repitió el job y el run quedó verde.
- Run `46077948830` (27-nov): el job `simulacion` falló al 53 % de la
  reimportación de audio con:

  ```
  ERROR: /root: The caller thread can't call the function
  `propagate_notification()` on this node.
     at: propagate_notification (scene/main/node.cpp:2578)
  handle_crash: Program crashed with signal 11
  ```

  El reintento de ese mismo job (`140784674598`) pasó en 1m13s.

El fallo no viene del código del juego: la traza entra en el sistema de
importación del editor, que desde 4.5 reimporta recursos en varios hilos por
defecto (`editor/import/use_multiple_threads=true`, registrado en
`editor/register_editor_types.cpp`). Varias tareas del editor no son seguras
desde los hilos de importación y llaman a notificaciones del árbol de escenas
desde un hilo que no es el principal.

Dos informes upstream de la misma versión lo confirman:

- [#125245](https://github.com/godotengine/godot/issues/125245): con el ajuste
  en `true`, 1 importación en frío de cada 16–27 termina en `SIGSEGV`/`SIGABRT`;
  con `false`, 0 fallos en 54 ejecuciones.
- [#125712](https://github.com/godotengine/godot/issues/125712): con `true`,
  19 de 53 importaciones en frío con muchos CSV de traducción fallan por
  corrupción de memoria; con `false`, 0 de 42.

La versión del motor está fijada y no se parchea el binario. La mitigación
soportada por el propio motor es desactivar la importación multihilo.

## Decisión

`project.godot` fija el ajuste global de editor:

```ini
[editor]

import/use_multiple_threads=false
```

Es un ajuste **solo de editor**: no cambia el juego exportado ni el
comportamiento en ejecución. Se aplica también al CI, porque los workflows
importan con `godot --headless --import` desde el propio proyecto.

Una prueba determinista (`tools/tests/test_ajustes_proyecto.py`) fija el valor
y se ejecuta dentro de `verificar.py`: si alguien quita el ajuste, la
verificación falla antes de llegar a Godot.

No se añade un reintento automático del paso de importación: ocultaría un
fallo real y alargaría cada run. Si el aborto vuelve a aparecer con el ajuste
en `false`, se revisará este ADR con la traza nueva.

## Consecuencias

- La importación completa en frío es más lenta. Medido en Windows con el
  `.godot/` borrado antes de cada corrida: 107,4 s la primera, 73,8 s y 74,6 s
  las siguientes. No se ha medido la misma importación con varios hilos en
  esta sesión, así que no se afirma un porcentaje de coste.
- La reimportación incremental (la habitual al tocar pocos recursos) apenas
  cambia: el ajuste solo reparte entre hilos los recursos que hay que
  reimportar.
- Se elimina una fuente de fallos intermitentes del CI y de los clones
  nuevos, a cambio de ese tiempo en las importaciones completas.

## Verificación ejecutada

- El ajuste se lee de verdad: un script headless imprimió
  `use_multiple_threads=false`.
- Tres importaciones completas en frío con `.godot/` borrado: código de
  salida 0 y sin líneas `ERROR:`/`SCRIPT ERROR:`/`Parse Error:`.
- `python tools/verificar.py`: OK, incluidas 77 pruebas de herramientas (1
  omitida) y la nueva que fija el ajuste.
- `python tools/formatear.py --comprobar`: 0 errores.

## No ejecutado

- CI del PR (se lanzará al subir la rama).
- Suite completa `res://tests` y `.exe` de esta rama; el `.exe` se genera
  antes de pedir la fusión, según `adr/0023-exe-en-cada-fusion.md`.
- Reproducir el fallo con varios hilos: es probabilístico y exigiría decenas
  de importaciones en frío.

## Límites

- No se corrige el fallo de Godot: se evita la ruta que lo dispara.
- Cuando una versión estable del motor corrija la importación multihilo, este
  ajuste se podrá quitar con una medición de tiempo y una tanda de CI.
- El ajuste es global del proyecto, no de un solo workflow: afecta también a
  la importación local del editor.
