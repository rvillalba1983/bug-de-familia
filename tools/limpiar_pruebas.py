#!/usr/bin/env python3
"""Limita a 10 GB los ficheros que generan las pruebas del proyecto.

Decision del director (9-dic-2026), tras un incidente real: un bucle
`debug>` de GdUnit (error de parseo en `battle_system.gd`) imprimio sin
parar durante horas y lleno el disco C: con dos copias del mismo bucle
(la salida `.out` de la shell de OpenCode y el `godot.log` de
`user://logs/`): 143 GB liberados al limpiar.

Alcance, solo ficheros generados por las pruebas de este proyecto:

- `reports/` del repo (informes de GdUnit).
- Salidas `.out` de la shell de OpenCode
  (`~/.local/share/opencode/shell/`): ahi queda la salida de cada
  comando cuando se captura en segundo plano.
- Logs de Godot de este juego en `user://logs/`
  (`%APPDATA%\\Godot\\app_userdata\\Bug de Familia\\logs` en Windows).

Se borra lo mas antiguo primero hasta quedar en o bajo el limite. Nunca
toca archivos escritos hace menos de 60 segundos (pueden estar en uso
por una ejecucion en curso) ni enlaces simbolicos. No borra la partida
ni ningun otro dato de `user://`.

Uso:
  python tools/limpiar_pruebas.py [--limite-gb 10] [--dry-run]

Lo llama `tools/verificar.py` justo despues de `limpiar_logs.py`, asi
que el tope se aplica solo al verificar o antes de commitear.

Solo stdlib, sin dependencias y sin llamadas a servicios externos.
"""
from __future__ import annotations

import argparse
import os
import sys
import time
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
LIMITE_GB = 10
LIMITE_BYTES = LIMITE_GB * 1024 * 1024 * 1024
RECIENTE_SEGUNDOS = 60
JUEGO = "Bug de Familia"


def raiz_shell() -> Path:
	return Path.home() / ".local" / "share" / "opencode" / "shell"


def raiz_godot_logs() -> Path:
	if os.name == "nt":
		base = Path(os.environ.get("APPDATA", str(Path.home() / "AppData" / "Roaming")))
		return base / "Godot" / "app_userdata" / JUEGO / "logs"
	datos = os.environ.get("XDG_DATA_HOME")
	base = Path(datos) if datos else Path.home() / ".local" / "share"
	return base / "godot" / "app_userdata" / JUEGO / "logs"


def recolectar(
	reports: Path | None,
	shell: Path | None,
	godot_logs: Path | None,
) -> list[Path]:
	"""Junta los ficheros de prueba candidatos de cada raiz que exista."""
	archivos: list[Path] = []
	if reports is not None and reports.is_dir():
		archivos += [p for p in reports.rglob("*") if p.is_file()]
	if shell is not None and shell.is_dir():
		archivos += [p for p in shell.rglob("*.out") if p.is_file()]
	if godot_logs is not None and godot_logs.is_dir():
		archivos += [p for p in godot_logs.glob("*.log") if p.is_file()]
	return archivos


def limpiar(
	reports: Path | None = None,
	shell: Path | None = None,
	godot_logs: Path | None = None,
	limite_bytes: int = LIMITE_BYTES,
	ahora: float | None = None,
	reciente_segundos: int = RECIENTE_SEGUNDOS,
	seco: bool = False,
) -> tuple[int, int, list[str]]:
	"""Borra lo mas antiguo hasta quedar en el limite.

	Devuelve (borrados, bytes_liberados, errores).
	"""
	instante = time.time() if ahora is None else ahora
	errores: list[str] = []
	candidatos: list[tuple[float, int, Path]] = []
	for ruta in recolectar(reports, shell, godot_logs):
		if ruta.is_symlink():
			continue
		try:
			stat = ruta.stat()
		except OSError as error:
			errores.append(f"{ruta.name}: no se pudo leer ({error})")
			continue
		candidatos.append((stat.st_mtime, stat.st_size, ruta))
	candidatos.sort(key=lambda item: item[0])
	total = sum(tamano for _, tamano, _ in candidatos)
	limite_mb = limite_bytes / (1024 * 1024)
	total_mb = total / (1024 * 1024)
	if total <= limite_bytes:
		print(f"Limite de pruebas: {total_mb:.1f} MB, bajo el limite de "
			  f"{limite_mb:.0f} MB; no se borra nada")
		return (0, 0, errores)
	borrados = 0
	liberados = 0
	for mtime, tamano, ruta in candidatos:
		if total - liberados <= limite_bytes:
			break
		if instante - mtime < reciente_segundos:
			continue
		if seco:
			print(f"[SIMULADO] {ruta} ({tamano / (1024 * 1024):.1f} MB)")
		else:
			try:
				ruta.unlink()
			except OSError as error:
				errores.append(f"{ruta.name}: no se pudo borrar ({error})")
				continue
			print(f"[BORRADO] {ruta} ({tamano / (1024 * 1024):.1f} MB)")
		borrados += 1
		liberados += tamano
	print(f"Limite de pruebas: {borrados} borrados, "
		  f"{liberados / (1024 * 1024):.1f} MB liberados "
		  f"(antes {total_mb:.1f} MB, limite {limite_mb:.0f} MB), "
		  f"{len(errores)} errores")
	for error in errores:
		print(f"[ERROR] {error}")
	return (borrados, liberados, errores)


def main() -> int:
	analizador = argparse.ArgumentParser(
		description="Limita a 10 GB los ficheros generados por las pruebas.")
	analizador.add_argument("--limite-gb", type=float, default=float(LIMITE_GB))
	analizador.add_argument("--reports", type=Path, default=RAIZ / "reports")
	analizador.add_argument("--shell", type=Path, default=raiz_shell())
	analizador.add_argument("--godot-logs", type=Path, default=raiz_godot_logs())
	analizador.add_argument("--dry-run", action="store_true")
	args = analizador.parse_args()
	if args.limite_gb <= 0:
		analizador.error("--limite-gb debe ser positivo")
	_, _, errores = limpiar(
		reports=args.reports,
		shell=args.shell,
		godot_logs=args.godot_logs,
		limite_bytes=int(args.limite_gb * 1024 * 1024 * 1024),
		seco=args.dry_run,
	)
	return 1 if errores else 0


if __name__ == "__main__":
	sys.exit(main())
