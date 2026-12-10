# ADR 0050: límite de 10 GB a los ficheros de pruebas y muerte de Godot a las 2 h (9-dic)

Estado: decisiones del director del 9-dic-2026, implementadas en la rama
`feature/integracion-batallas-misiones` y todavía **sin fusionar**.
Sin servicios externos y sin cambiar la versión del motor.

## Contexto

El 9-dic el disco C: amaneció al 100 % (0 bytes libres de 231,49 GB). La
causa no era el proyecto (325 MB) sino dos copias del mismo bucle
`debug>` de GdUnit corriendo desde el día anterior:

- 66,18 GB en la salida `.out` capturada por la shell de OpenCode
  (`~/.local/share/opencode/shell/.../sh_257acc1b....out`).
- 77,37 GB en los logs del propio Godot
  (`%APPDATA%\Godot\app_userdata\Bug de Familia\logs\godot*.log`).

Total liberado al borrar los logs: **143,55 GB** (quedan 148,91 GB
libres). El bucle lo disparaba un error de parseo en
`tests/combat/ai_tactics_test.gd` y en `combat/battle_system.gd`
(funciones duplicadas, ternarios estilo C, bucles `for k, v in dict`,
`export` de Godot 3…): al ejecutarse en headless con depurador, cada
error abre un `debug>` que, con la entrada cerrada, reimprime el mismo
mensaje sin parar (~1,24 millardos de líneas en el `.out`).

La vigilancia existente (`aut_214a57db2001HiueaEfF237SmH`, cada 5 min)
avisaba de procesos de más de 10 minutos pero, por la regla del 25-nov,
solo podía matar procesos del juego **con confirmación del director**;
los dos Godot huérfanos sobrevivieron 13,5 h porque nadie confirmó.

## Decisiones

1. **Límite de 10 GB para los ficheros que generan las pruebas.**
   `tools/limpiar_pruebas.py` suma `reports/` del repo, las salidas
   `.out` de la shell de OpenCode y los `*.log` de `user://logs/` de
   este juego, y borra de lo más antiguo a lo más nuevo hasta quedar en
   ≤10 GB. No toca archivos escritos hace menos de 60 s (pueden estar
   en uso) ni enlaces simbólicos. Está integrado en `verificar.py`
   justo tras `limpiar_logs.py`, así que se aplica al verificar o antes
   de commitear (`--dry-run` y `--limite-gb` para ajustar; ADR 0037
   sigue cubriendo los `.log` de `reports/` por antigüedad).

2. **Todo proceso de Godot con más de 2 horas de vida se mata siempre,
   sin confirmación.** Lo hace la tarea programada
   `aut_25bb45fc70013k8iBSkvZfuE30` (cada 5 minutos, acción shell sin
   modelo) ejecutando `tools/vigilar_godot.ps1`, que además corre
   `limpiar_pruebas.py`. Es una excepción acotada a la regla del 25-nov:
   sigue haciendo falta confirmación para matar procesos del juego de
   menos de 2 h, y los procesos de otros proyectos o del sistema solo
   se informan, nunca se matan.

3. **Lanzamientos seguros de GdUnit en sesión.** La salida va siempre
   redirigida a un archivo con timeout y el proceso se mata al expirar
   (p. ej. `Start-Process` con redirección y `WaitForExit`): así un
   bucle `debug>` llena como mucho el archivo del timeout y no la
   captura de la shell. Si una ejecución supera los 5 minutos se
   detiene y se avisa con PID y test (regla del 25-nov, sin cambios).

## Consecuencias

- Tras corregir los errores de parseo, `tests/combat` pasa de no poder
  cargar a **87/87 en verde** (11 suites), ejecutado con el método
  seguro del punto 3.
- El coste es perder informes `.out`/HTML antiguos cuando se supera el
  tope: son regenerables y no se versionan.
- `verificar.py` hace dos limpiezas (logs por edad y tope de 10 GB);
  ambas están probadas con tests unitarios propios.
