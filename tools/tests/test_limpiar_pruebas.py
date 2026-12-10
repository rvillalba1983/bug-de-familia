#!/usr/bin/env python3
"""Pruebas de `tools/limpiar_pruebas.py` (stdlib, sin Godot ni repo)."""
from __future__ import annotations

import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import limpiar_pruebas  # noqa: E402

AHORA = 1_800_000_000.0
MB = 1024 * 1024


def crear(ruta: Path, tamano: int, hace_segundos: float) -> Path:
	ruta.parent.mkdir(parents=True, exist_ok=True)
	ruta.write_bytes(b"x" * tamano)
	instante = AHORA - hace_segundos
	os.utime(ruta, (instante, instante))
	return ruta


class LimpiarPruebasTest(unittest.TestCase):
	def test_bajo_el_limite_no_borra_nada(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			ruta = crear(carpeta / "reports" / "viejo.log", 10, 100000)
			resultado = limpiar_pruebas.limpiar(
				reports=carpeta / "reports", limite_bytes=1000, ahora=AHORA)
			self.assertEqual(resultado, (0, 0, []))
			self.assertTrue(ruta.exists())

	def test_borra_lo_mas_antiguo_hasta_el_limite(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			antiguo = crear(carpeta / "reports" / "a.log", 100, 100000)
			medio = crear(carpeta / "reports" / "b.log", 100, 50000)
			reciente = crear(carpeta / "reports" / "c.log", 100, 10000)
			borrados, liberados, errores = limpiar_pruebas.limpiar(
				reports=carpeta / "reports", limite_bytes=150, ahora=AHORA)
			self.assertEqual((borrados, liberados, errores), (2, 200, []))
			self.assertFalse(antiguo.exists())
			self.assertFalse(medio.exists())
			self.assertTrue(reciente.exists())

	def test_no_toca_la_salida_de_otros_proyectos(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			salida = crear(carpeta / "shell" / "s1" / "x.out", 100, 100000)
			otro = crear(carpeta / "shell" / "s1" / "notas.txt", 100, 100000)
			limpiar_pruebas.limpiar(
				shell=carpeta / "shell", limite_bytes=50, ahora=AHORA)
			self.assertFalse(salida.exists())
			self.assertTrue(otro.exists())

	def test_respeta_el_limite_en_la_suma_de_las_tres_raices(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			godot = crear(carpeta / "logs" / "godot.log", 100, 100000)
			reports = crear(carpeta / "reports" / "r.log", 100, 90000)
			borrados, liberados, _ = limpiar_pruebas.limpiar(
				reports=carpeta / "reports",
				godot_logs=carpeta / "logs",
				limite_bytes=100,
				ahora=AHORA,
			)
			self.assertEqual((borrados, liberados), (1, 100))
			self.assertFalse(godot.exists())
			self.assertTrue(reports.exists())

	def test_no_borra_lo_escrito_recientemente(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			recien = crear(carpeta / "reports" / "en_uso.log", 1000, 10)
			borrados, _, errores = limpiar_pruebas.limpiar(
				reports=carpeta / "reports", limite_bytes=10, ahora=AHORA)
			self.assertEqual((borrados, errores), (0, []))
			self.assertTrue(recien.exists())

	def test_raices_ausentes_no_son_error(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			resultado = limpiar_pruebas.limpiar(
				reports=carpeta / "no_reports",
				shell=carpeta / "no_shell",
				godot_logs=carpeta / "no_logs",
				ahora=AHORA,
			)
			self.assertEqual(resultado, (0, 0, []))

	def test_dry_run_no_borra(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			ruta = crear(carpeta / "reports" / "viejo.log", 100, 100000)
			resultado = limpiar_pruebas.limpiar(
				reports=carpeta / "reports", limite_bytes=10,
				ahora=AHORA, seco=True)
			self.assertEqual(resultado[0], 1)
			self.assertTrue(ruta.exists())

	def test_ignora_enlaces_simbolicos(self) -> None:
		with tempfile.TemporaryDirectory() as temporal:
			carpeta = Path(temporal)
			objetivo = crear(carpeta / "reports" / "objetivo.log", 100, 100000)
			enlace = carpeta / "reports" / "enlace.log"
			try:
				enlace.symlink_to(objetivo)
			except (OSError, NotImplementedError):
				self.skipTest("el sistema no permite crear enlaces simbolicos")
			limpiar_pruebas.limpiar(
				reports=carpeta / "reports", limite_bytes=10, ahora=AHORA)
			self.assertTrue(enlace.is_symlink())
			self.assertFalse(objetivo.exists())


if __name__ == "__main__":
	unittest.main()
