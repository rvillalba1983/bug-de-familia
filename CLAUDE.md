# Bug de Familia: instrucciones para Claude Code

El usuario es el director del producto. Claude es responsable técnico y de producción: programa, integra, prueba y documenta. No le traslades decisiones técnicas triviales.

## Antes de trabajar
Lee `docs/00_LEEME.md` y `docs/02_DECISIONES.md`, y después solo los documentos de la tarea según la tabla del índice. Lee también `HERRAMIENTAS.md`: comandos, rutas y herramientas del proyecto.

## Comandos
Motor: Godot 4.7.2 estable.

```
godot --headless --import                          # importar el proyecto
godot --headless -s -d res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://tests -c   # pruebas
python tools/verificar.py                     # limpieza de logs + datos + normas (determinista, local)
```

Comprobaciones deterministas antes de commitear: `tools/verificar.py` (borra `reports/*.log` con más de 8 h). En OpenCode, comando `/verificar`. Ver `docs/adr/0019-herramientas-ci-y-mcp.md` y `docs/adr/0037-limpieza-automatica-de-logs.md`.

Escena principal: `res://scenes/world/world.tscn` (la zona inicial la monta `ZoneManager`), igual que en `AGENTS.md`.

## Reglas
- Respeta `docs/02_DECISIONES.md`. No restaures decisiones sustituidas.
- No resuelvas por tu cuenta nada de `docs/01_CONFLICTOS_Y_PENDIENTES.md`: propón alternativas y sigue con tareas independientes.
- No inventes lo que falta. Parámetros provisionales, sí, marcados como tales.
- Mantén siempre una versión ejecutable. Trabaja por fases (`docs/40_plan_desarrollo.md`) y entregas pequeñas.
- No afirmes que algo funciona sin probarlo. Distingue pruebas ejecutadas de no ejecutadas.
- Pruebas automáticas por sistema e integración donde haya interacciones. Semillas reproducibles.
- Comprueba las APIs contra la versión fijada de Godot. Normas de código: `docs/35_normas_codigo.md`.
- Actualiza la documentación cuando cambie una decisión técnica, y registra ADR en `docs/adr/`.
- No subas código ni recursos a servicios externos sin autorización.
- Registra origen y herramienta de cada recurso generado.
- Vigilancia permanente de procesos (decisión del director del 25-nov): la tarea programada `aut_214a57db2001HiueaEfF237SmH` avisa cada 5 minutos de procesos con más de 10 minutos (Godot, GdUnit, `cmd.exe`, `python.exe` y servicios de otros proyectos). Solo se pueden matar procesos del juego (Godot/GdUnit) y con confirmación del director; los procesos de otros proyectos y del sistema solo se informan, nunca se matan (decisión del director del 25-nov). **Excepción (decisión del director del 9-dic-2026): todo proceso de Godot con más de 2 horas de vida se mata siempre, sin confirmación** — lo hace la tarea `aut_25bb45fc70013k8iBSkvZfuE30` cada 5 minutos con `tools/vigilar_godot.ps1`.
- **Límite de 10 GB para los ficheros de pruebas (decisión del director del 9-dic-2026):** `tools/limpiar_pruebas.py` (integrado en `verificar.py`, ADR 0050) borra de lo más antiguo hasta dejar en ≤10 GB el total de `reports/`, las salidas `.out` de la shell de OpenCode y los logs de `user://logs/` de este juego. Un bucle `debug>` llegó a ocupar 143 GB entre el `.out` y el `godot.log` y dejó el disco al 100 %. Al lanzar GdUnit en sesión, redirige la salida a un archivo con timeout y mata el proceso al expirar; nunca dejes la salida directa capturada sin control.
- Pruebas en paquetes pequeños (decisión del director del 25-nov): ejecuta GdUnit por archivo o grupo reducido que termine en menos de 5 minutos; no lances `res://tests` completo en la conversación. `tests/despliegue_cero/despliegue_cero_robustness_test.gd` tarda ~13,8 min (`report_36`): se deja para CI o se divide. Si una ejecución supera 5 minutos, detenerla y avisar.

## Modelo
- `opencode.jsonc` define el equipo: ver `CONFIG_AGENTS.md` (quién es quién) y `FALLBACK_MODELS.md` (precios, límites y alternativos). Decisión: `docs/adr/0018-agentes-y-modelos.md`.
- El modelo por defecto es `opencode/big-pickle` (gratuito); los agentes especializados usan OpenCode Go (`opencode-go/<modelo>`) o su gemela gratuita cuando existe.
- Go no encadena modelos: el fallback es a mano, siguiendo `FALLBACK_MODELS.md` y documentándolo en un ADR.
- Franja punta: solo el DeepSeek de Go (respaldo de qa), de lunes a viernes en 02:00-05:00 y 07:00-11:00, hora española de invierno.
- `.opencode/_disabled/model-fallback` sigue desactivado a propósito (hook inexistente en V2). No lo reactives.
- Comprobación rápida: `opencode run` debe mostrar `big-pickle` en la cabecera. Si falla por cuota o retirada (429/402/404), pega el error literal y aplica `FALLBACK_MODELS.md`.
- **Tres modelos por agente:** la fuente única es `tools/modelos_agentes.json`. Si un modelo agota su límite, ejecuta `python tools/cambiar_modelo.py --rotar <agente>` y **relanza la tarea**: V2 no reintenta la petición fallida con el modelo nuevo. `--validar` comprueba la sincronización. Decisión: `docs/adr/0020-tres-modelos-por-agente.md`.

## Una fase por conversación
- Cada fase del plan se hace en una conversación propia, que termina al fusionar esa fase en `main`.
- Cada fase va en su **rama** y se cierra con un **Pull Request** a `main` (decisión del 10-nov): nada de fusiones directas en local. Ver `adr/0023-exe-en-cada-fusion.md`.
- Al empezar, lee también `docs/03_ESTADO.md`: indica por dónde vamos y cómo preparar el entorno.
- Al fusionar en `main`: genera el `.exe` en `build/` (preset «Windows»), actualiza `docs/03_ESTADO.md` y comunica al usuario que hay que cambiar de conversación. Ver `adr/0023-exe-en-cada-fusion.md`.

## Al cerrar una tarea
Informa de: qué se ha hecho, archivos afectados, pruebas y resultados, validación manual necesaria, limitaciones y decisiones que requieren aprobación.

## Trabajar con OpenCode
- Una fase del plan por conversación; la conversación termina al fusionar esa fase en `main`.
- El trabajo de dominio se delega a subagentes especialistas (equipo en `opencode.jsonc`, ver `CONFIG_AGENTS.md`).
- Las tareas deterministas van en scripts: solo se revisa la respuesta.
- La conversación principal coordina y decide con el director.
