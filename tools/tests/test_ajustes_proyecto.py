#!/usr/bin/env python3
"""Pruebas de ajustes globales del proyecto (stdlib, sin Godot)."""
from __future__ import annotations

import unittest
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]


def ajuste(texto: str, seccion: str, clave: str) -> str | None:
    """Devuelve el valor de una clave dentro de una seccion de project.godot."""
    actual = None
    for linea in texto.splitlines():
        limpia = linea.strip()
        if not limpia or limpia.startswith((";", "#")):
            continue
        if limpia.startswith("[") and limpia.endswith("]"):
            actual = limpia[1:-1].strip()
            continue
        if actual == seccion and "=" in limpia:
            nombre, valor = limpia.split("=", 1)
            if nombre.strip() == clave:
                return valor.strip()
    return None


class AjustesProyectoTest(unittest.TestCase):
    def test_importacion_en_un_solo_hilo(self) -> None:
        # Godot 4.7.2 aborta de forma intermitente al reimportar en varios
        # hilos. El ajuste es la mitigacion del ADR 0049.
        texto = (RAIZ / "project.godot").read_text(encoding="utf-8")
        self.assertEqual(
            ajuste(texto, "editor", "import/use_multiple_threads"),
            "false",
        )
