#!/usr/bin/env python3
"""Validador determinista de los datos del juego (Bug de Familia).

Solo biblioteca estandar de Python 3.12. No modifica nada dentro de `data/`.

Uso (desde la raiz del repo):

    python tools/validar_datos.py              # valida
    python tools/validar_datos.py --actualizar # reescribe tools/referencia_datos.json
    python tools/validar_datos.py --estricto   # los conteos tambien fallan

Salida: una linea `ERROR <archivo> <detalle>` por problema y un resumen final.
Codigo de salida 0 si todo esta bien, 1 si hay errores.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

RAIZ: Path = Path(__file__).resolve().parent.parent
DATA: Path = RAIZ / "data"
REFERENCIA: Path = RAIZ / "tools" / "referencia_datos.json"

ESPECIE_RAIZ: str = "res://art/shared/"

## Lo que ocupa un personaje grande, como un jefe, alrededor de un sitio abierto.
MARGEN_ABIERTO: int = 75


class Informe:
    """Acumula errores y avisos de la validacion."""

    def __init__(self) -> None:
        self.errores: list[str] = []
        self.avisos: list[str] = []
        self.comprobaciones: int = 0
        self.archivos: set[str] = set()

    def error(self, archivo: str, detalle: str) -> None:
        self.errores.append("ERROR %s %s" % (archivo, detalle))

    def aviso(self, archivo: str, detalle: str) -> None:
        self.avisos.append("AVISO %s %s" % (archivo, detalle))

    def cuenta(self, archivo: str) -> None:
        """Registra que se ha hecho una comprobacion sobre un archivo."""
        self.comprobaciones += 1
        self.archivos.add(archivo)


# ---------------------------------------------------------------------------
# Utilidades de carga
# ---------------------------------------------------------------------------


# Tipos de paso entre zonas (ADR 0109).
ESTILOS_DE_PASO = {
    "sendero", "tunel", "cueva", "escalera", "puente", "tuberia", "verja", "boca", "cinta", "pasillo",
}


def cargar_json(ruta: Path, informe: Informe) -> Any:
    """Carga un JSON y avisa si el archivo esta roto."""
    rel = ruta.relative_to(RAIZ).as_posix()
    informe.archivos.add(rel)
    try:
        texto = ruta.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as exc:
        informe.error(rel, "no se puede leer como UTF-8: %s" % exc)
        return None
    try:
        return json.loads(texto)
    except json.JSONDecodeError as exc:
        informe.error(rel, "JSON invalido: linea %d columna %d: %s" % (exc.lineno, exc.colno, exc.msg))
        return None


def ids_unicos(lista: Any, campo: str, rel: str, informe: Informe, contexto: str) -> list[str]:
    """Comprueba que no haya ids repetidos en una lista de diccionarios."""
    vistos: dict[str, int] = {}
    orden: list[str] = []
    if not isinstance(lista, list):
        informe.error(rel, "%s: se esperaba una lista" % contexto)
        return orden
    for indice, entrada in enumerate(lista):
        if not isinstance(entrada, dict):
            informe.error(rel, "%s[%d]: no es un objeto" % (contexto, indice))
            continue
        if campo not in entrada:
            informe.error(rel, "%s[%d]: falta el campo '%s'" % (contexto, indice, campo))
            continue
        valor = entrada[campo]
        if not isinstance(valor, str) or not valor:
            informe.error(rel, "%s[%d].%s: debe ser una cadena no vacia" % (contexto, indice, campo))
            continue
        if valor in vistos:
            informe.error(
                rel,
                "%s: id duplicado '%s' (indices %d y %d)" % (contexto, valor, vistos[valor], indice),
            )
        else:
            vistos[valor] = indice
            orden.append(valor)
    return orden


def claves_unicas(mapa: Any, rel: str, informe: Informe, contexto: str) -> list[str]:
    """Las claves de un diccionario JSON ya son unicas: se valida el tipo."""
    if not isinstance(mapa, dict):
        informe.error(rel, "%s: se esperaba un objeto" % contexto)
        return []
    return list(mapa.keys())


def comprobar_referencia(
    valor: Any,
    validos: set[str],
    rel: str,
    campo: str,
    informe: Informe,
) -> None:
    """Comprueba que un identificador exista en el catalogo indicado."""
    if not isinstance(valor, str):
        informe.error(rel, "%s: debe ser una cadena" % campo)
        return
    if valor not in validos:
        informe.error(rel, "%s: '%s' no existe en el catalogo referenciado" % (campo, valor))


def comprobar_lista_de_referencias(
    valores: Any,
    validos: set[str],
    rel: str,
    campo: str,
    informe: Informe,
) -> None:
    if not isinstance(valores, list):
        informe.error(rel, "%s: se esperaba una lista" % campo)
        return
    for indice, valor in enumerate(valores):
        comprobar_referencia(valor, validos, rel, "%s[%d]" % (campo, indice), informe)


def comprobar_duplicados(valores: list[str], rel: str, campo: str, informe: Informe) -> None:
    vistos: set[str] = set()
    for valor in valores:
        if valor in vistos:
            informe.error(rel, "%s: valor duplicado '%s'" % (campo, valor))
        vistos.add(valor)


def comprobar_fichero_existe(ruta: Path, rel: str, campo: str, informe: Informe) -> None:
    if not ruta.is_file():
        informe.error(rel, "%s: no existe el archivo '%s'" % (campo, ruta.relative_to(RAIZ).as_posix()))


# ---------------------------------------------------------------------------
# Comprobaciones por archivo
# ---------------------------------------------------------------------------


def validar_mundo(informe: Informe) -> dict[str, Any]:
    """Especies, progenitores, misiones, eventos, festivales y batallas."""
    conteos: dict[str, Any] = {}

    especies = cargar_json(DATA / "world" / "species.json", informe)
    rel_sp = "data/world/species.json"
    informe.cuenta(rel_sp)
    ids_especie = claves_unicas(especies, rel_sp, informe, "raices")
    conteos["species"] = len(ids_especie)

    conversiones = cargar_json(DATA / "conversion" / "catalog.json", informe)
    rel_ca = "data/conversion/catalog.json"
    informe.cuenta(rel_ca)
    materiales = set(claves_unicas(conversiones.get("materials", {}), rel_ca, informe, "materials"))
    propiedades = set(claves_unicas(conversiones.get("properties", {}), rel_ca, informe, "properties"))

    muertes = cargar_json(DATA / "combat" / "deaths.json", informe)
    rel_de = "data/combat/deaths.json"
    informe.cuenta(rel_de)
    ids_muerte = claves_unicas(muertes, rel_de, informe, "raices")
    conteos["deaths"] = len(ids_muerte)

    # --- Especies: rival, actor y rangos de poblacion.
    if isinstance(especies, dict):
        for nombre, datos in especies.items():
            campo = "especies.%s" % nombre
            if not isinstance(datos, dict):
                informe.error(rel_sp, "%s: no es un objeto" % campo)
                continue
            rival = datos.get("rival")
            if rival is None:
                informe.error(rel_sp, "%s: falta 'rival'" % campo)
            else:
                comprobar_referencia(rival, set(ids_especie), rel_sp, "%s.rival" % campo, informe)

            inicio = datos.get("start")
            objetivo = datos.get("target")
            maximo = datos.get("max")
            if not all(isinstance(v, int) for v in (inicio, objetivo, maximo)):
                informe.error(rel_sp, "%s: 'start', 'target' y 'max' deben ser enteros" % campo)
            else:
                if not inicio <= objetivo <= maximo:
                    informe.error(
                        rel_sp,
                        "%s: start(%d) <= target(%d) <= max(%d) no se cumple"
                        % (campo, inicio, objetivo, maximo),
                    )

            actor = datos.get("actor")
            if not isinstance(actor, dict):
                informe.error(rel_sp, "%s.actor: falta o no es un objeto" % campo)
            else:
                material = actor.get("material")
                if material is None:
                    informe.error(rel_sp, "%s.actor: falta 'material'" % campo)
                else:
                    comprobar_referencia(material, materiales, rel_sp, "%s.actor.material" % campo, informe)
                muertes_especie = actor.get("deaths")
                if not isinstance(muertes_especie, list) or not muertes_especie:
                    informe.error(rel_sp, "%s.actor.deaths: debe ser una lista no vacia" % campo)
                else:
                    comprobar_lista_de_referencias(
                        muertes_especie, set(ids_muerte), rel_sp, "%s.actor.deaths" % campo, informe
                    )
                arte = actor.get("art")
                if not isinstance(arte, str) or not arte:
                    informe.error(rel_sp, "%s.actor.art: debe ser una cadena no vacia" % campo)
                else:
                    for sufijo in ("", "_e", "_n"):
                        comprobar_fichero_existe(
                            RAIZ / "art" / "shared" / ("%s%s.svg" % (arte, sufijo)),
                            rel_sp,
                            "%s.actor.art%s" % (campo, sufijo or " (base)"),
                            informe,
                        )

            for lista in ("names", "surnames"):
                valores = datos.get(lista)
                if not isinstance(valores, list):
                    informe.error(rel_sp, "%s.%s: falta o no es una lista" % (campo, lista))
                else:
                    comprobar_duplicados(valores, rel_sp, "%s.%s" % (campo, lista), informe)

    # --- Progenitores.
    progenitores = cargar_json(DATA / "world" / "progenitors.json", informe)
    rel_pr = "data/world/progenitors.json"
    informe.cuenta(rel_pr)
    ids_progenitor = claves_unicas(progenitores, rel_pr, informe, "raices")
    conteos["progenitors"] = len(ids_progenitor)
    if isinstance(progenitores, dict):
        for nombre, datos in progenitores.items():
            campo = "progenitores.%s" % nombre
            if not isinstance(datos, dict):
                informe.error(rel_pr, "%s: no es un objeto" % campo)
                continue
            material = datos.get("material")
            if material is None:
                informe.error(rel_pr, "%s: falta 'material'" % campo)
            else:
                comprobar_referencia(material, materiales, rel_pr, "%s.material" % campo, informe)
            fija = datos.get("fixed_property")
            if fija is None:
                informe.error(rel_pr, "%s: falta 'fixed_property'" % campo)
            else:
                comprobar_referencia(fija, propiedades, rel_pr, "%s.fixed_property" % campo, informe)
            muertes_prog = datos.get("deaths")
            if isinstance(muertes_prog, list):
                comprobar_lista_de_referencias(
                    muertes_prog, set(ids_muerte), rel_pr, "%s.deaths" % campo, informe
                )

    # --- Misiones.
    misiones = cargar_json(DATA / "world" / "missions.json", informe)
    rel_mi = "data/world/missions.json"
    informe.cuenta(rel_mi)
    ids_mision = claves_unicas(misiones, rel_mi, informe, "raices")
    conteos["missions"] = len(ids_mision)

    # --- Eventos.
    eventos = cargar_json(DATA / "world" / "events.json", informe)
    rel_ev = "data/world/events.json"
    informe.cuenta(rel_ev)
    lista_eventos = eventos.get("events") if isinstance(eventos, dict) else None
    ids_evento = ids_unicos(lista_eventos, "id", rel_ev, informe, "events")
    conteos["events"] = len(ids_evento)
    if isinstance(lista_eventos, list):
        for indice, evento in enumerate(lista_eventos):
            if not isinstance(evento, dict):
                continue
            campo = "events[%d]" % indice
            especie = evento.get("species")
            if especie is not None:
                comprobar_referencia(especie, set(ids_especie), rel_ev, "%s.species" % campo, informe)
            mision = evento.get("mission")
            if mision is not None:
                comprobar_referencia(mision, set(ids_mision), rel_ev, "%s.mission" % campo, informe)
            siguiente = evento.get("next")
            if siguiente is not None:
                if not isinstance(siguiente, list):
                    informe.error(rel_ev, "%s.next: se esperaba una lista" % campo)
                else:
                    for indice_next, enlace in enumerate(siguiente):
                        if not isinstance(enlace, dict):
                            informe.error(rel_ev, "%s.next[%d]: no es un objeto" % (campo, indice_next))
                            continue
                        comprobar_referencia(
                            enlace.get("event"),
                            set(ids_evento),
                            rel_ev,
                            "%s.next[%d].event" % (campo, indice_next),
                            informe,
                        )

    # --- Festivales.
    festivales = cargar_json(DATA / "world" / "festivals.json", informe)
    rel_fe = "data/world/festivals.json"
    informe.cuenta(rel_fe)
    lista_festivales = (
        festivales.get("festivals") if isinstance(festivales, dict) else None
    )
    ids_festival = ids_unicos(lista_festivales, "id", rel_fe, informe, "festivals")
    conteos["festivals"] = len(ids_festival)
    locales = festivales.get("local", {}) if isinstance(festivales, dict) else {}
    for raza, fiestas in locales.items():
        ids_unicos(fiestas, "id", rel_fe, informe, "local.%s" % raza)
        for fiesta in fiestas:
            if fiesta.get("id") in ids_festival or not all(fiesta.get(c) for c in ("name", "lines", "trace")):
                informe.error(rel_fe, "local.%s: fiesta repetida o sin textos (%s)" % (raza, fiesta.get("id")))
    if isinstance(lista_festivales, list):
        for indice, festival in enumerate(lista_festivales):
            if not isinstance(festival, dict):
                continue
            campo = "festivals[%d]" % indice
            comprobar_referencia(festival.get("host"), set(ids_especie), rel_fe, "%s.host" % campo, informe)
            mes = festival.get("month")
            dia = festival.get("day")
            if not isinstance(mes, int) or not isinstance(dia, int):
                informe.error(rel_fe, "%s: 'month' y 'day' deben ser enteros" % campo)
            elif not (1 <= mes <= 12) or not (1 <= dia <= 31):
                informe.error(rel_fe, "%s: fecha fuera de rango (month=%s, day=%s)" % (campo, mes, dia))
    # --- Batallas.
    batalla = cargar_json(DATA / "world" / "battles.json", informe)
    rel_ba = "data/world/battles.json"
    informe.cuenta(rel_ba)
    if isinstance(batalla, dict):
        for seccion in ("names", "orders", "witness"):
            bloque = batalla.get(seccion)
            if not isinstance(bloque, dict):
                informe.error(rel_ba, "%s: falta o no es un objeto" % seccion)
                continue
            for clave in bloque:
                comprobar_referencia(
                    clave, set(ids_especie), rel_ba, "%s.%s" % (seccion, clave), informe
                )
    else:
        informe.error(rel_ba, "raices: se esperaba un objeto")

    return conteos


def _es_numero(valor: Any) -> bool:
    return isinstance(valor, (int, float)) and not isinstance(valor, bool)


def _comprobar_rect(valor: Any, rel: str, campo: str, informe: Informe) -> list[float] | None:
    if not isinstance(valor, list) or len(valor) != 4 or not all(_es_numero(v) for v in valor):
        informe.error(rel, "%s: se esperaba [x, y, ancho, alto]" % campo)
        return None
    ancho = float(valor[2])
    alto = float(valor[3])
    if ancho <= 0.0 or alto <= 0.0:
        informe.error(rel, "%s: ancho y alto deben ser positivos" % campo)
        return None
    return [float(v) for v in valor]


def _dentro_de(valor: list[float], caja: list[float]) -> bool:
    return (
        valor[0] >= caja[0]
        and valor[1] >= caja[1]
        and valor[0] + valor[2] <= caja[0] + caja[2]
        and valor[1] + valor[3] <= caja[1] + caja[3]
    )


def _lado_del_rect(rect: list[float], suelo: list[float]) -> str:
    if rect[1] == suelo[1]:
        return "north"
    if rect[1] + rect[3] == suelo[1] + suelo[3]:
        return "south"
    if rect[0] == suelo[0]:
        return "west"
    if rect[0] + rect[2] == suelo[0] + suelo[2]:
        return "east"
    return ""


def _se_solapan(a: list[float], b: list[float]) -> bool:
    """Solape real de dos rectangulos: tocarse por un borde no cuenta."""
    return (
        a[0] < b[0] + b[2]
        and b[0] < a[0] + a[2]
        and a[1] < b[1] + b[3]
        and b[1] < a[1] + a[3]
    )


def _comprobar_camino(
    rel: str,
    campo: str,
    corredor: dict,
    rect: list[float],
    mundo_box: list[float] | None,
    informe: Informe,
) -> None:
    """Camino entre zonas (ADR 0107): `trail`, `thickets` y `sign_at`."""
    es_punto = lambda valor: (
        isinstance(valor, list) and len(valor) == 2 and all(isinstance(n, (int, float)) for n in valor)
    )
    if corredor.get("style", "sendero") not in ESTILOS_DE_PASO:
        informe.error(rel, "%s.style: %r no es un paso conocido" % (campo, corredor.get("style")))
    camino = corredor.get("trail")
    if not isinstance(camino, list) or len(camino) < 4 or not all(es_punto(punto) for punto in camino):
        informe.error(rel, "%s.trail: se esperaban al menos cuatro puntos [x, y]" % campo)
        camino = []
    cartel = corredor.get("sign_at")
    if not es_punto(cartel):
        informe.error(rel, "%s.sign_at: se esperaba un punto [x, y]" % campo)
        cartel = None
    for punto in camino + ([cartel] if cartel else []):
        if mundo_box is not None and not _dentro_de([*punto, 0.0, 0.0], mundo_box):
            informe.error(rel, "%s: el punto %s se sale de world_size" % (campo, punto))
    if camino and not _se_solapan([camino[0][0] - 1, camino[0][1] - 1, 2, 2], rect):
        informe.error(rel, "%s.trail: no empieza en la salida" % campo)
    maleza = corredor.get("thickets")
    if not isinstance(maleza, list):
        informe.error(rel, "%s.thickets: se esperaba una lista de rectangulos" % campo)
        return
    for indice, entrada in enumerate(maleza):
        etiqueta = "%s.thickets[%d]" % (campo, indice)
        mata = _comprobar_rect(entrada, rel, etiqueta, informe)
        if mata is None:
            continue
        if mundo_box is not None and not _dentro_de(mata, mundo_box):
            informe.error(rel, "%s: se sale de world_size" % etiqueta)
        if _se_solapan(mata, rect):
            informe.error(rel, "%s: tapa la salida" % etiqueta)
        if any(_se_solapan(mata, [x - 40, y - 40, 80, 80]) for x, y in camino):
            informe.error(rel, "%s: tapa el camino" % etiqueta)


def _comprobar_peligros(
    zona: dict[str, Any], geometria: dict[str, Any], materiales: set[str], rel: str, informe: Informe
) -> None:
    """Seccion `hazards` de scenes/zones/zone_hazards.gd (ADR 0057)."""
    peligros = zona.get("hazards")
    if peligros is None:
        return
    if not isinstance(peligros, dict):
        informe.error(rel, "hazards: se esperaba un objeto")
        return
    # parte: (claves de geometry, claves obligatorias)
    partes = {
        "rain": (("shelters",), ("shelters",)),
        "mines": (("at",), ("at", "material")),
        "camera": (("at",), ("at", "center", "amplitude", "material")),
        "drone": (("route",), ("route", "material")),
        "encounters": (("route", "away"), ("npc", "route", "away")),
    }
    for clave in peligros:
        if clave not in partes:
            informe.error(rel, "hazards.%s: peligro desconocido" % clave)
    caso: Any = {}
    if peligros.get("encounters"):
        caso = cargar_json(RAIZ / str(zona.get("case", "")).replace("res://", ""), informe) or {}
    for parte, (geometricas, obligatorias) in partes.items():
        if parte not in peligros:
            continue
        entradas = peligros[parte] if parte == "encounters" else [peligros[parte]]
        for indice, entrada in enumerate(entradas):
            campo = "hazards.%s[%d]" % (parte, indice) if parte == "encounters" else "hazards.%s" % parte
            for clave in obligatorias:
                if clave not in entrada:
                    informe.error(rel, "%s: falta '%s'" % (campo, clave))
            for clave in geometricas:
                if clave in entrada and entrada[clave] not in geometria:
                    informe.error(
                        rel, "%s.%s: '%s' no existe en geometry" % (campo, clave, entrada[clave])
                    )
            if "material" in entrada:
                comprobar_referencia(entrada["material"], materiales, rel, "%s.material" % campo, informe)
            if parte == "encounters":
                npc = entrada.get("npc")
                if npc not in [n.get("id") for n in caso.get("npcs", [])]:
                    informe.error(rel, "%s.npc: '%s' no esta en el caso" % (campo, npc))


def _comprobar_clima(zona: dict[str, Any], rel: str, informe: Informe) -> None:
    """Seccion `climate` de scenes/zones/zone_climate.gd (ADR 0061)."""
    clima = zona.get("climate")
    if clima is None:
        return
    if clima.get("kind") not in ("wear", "mute"):
        informe.error(rel, "climate.kind: '%s' desconocido" % clima.get("kind"))
    if clima.get("kind") == "wear" and clima.get("pieces") not in ("arms", "legs", "metal", "soft", "all"):
        informe.error(rel, "climate.pieces: '%s' desconocido" % clima.get("pieces"))
    for clave in ("label", "remark"):
        if not clima.get(clave):
            informe.error(rel, "climate: falta '%s'" % clave)


def _comprobar_cambios(zona: dict[str, Any], geometria: dict[str, Any], rel: str, informe: Informe) -> None:
    """Seccion `changes` de scenes/zones/zone_changes.gd (ADR 0060)."""
    campos = {"flood": ("liquid", "pools"), "cut": ("to",), "calm": ("stops",)}
    vistos: set[str] = set()
    for indice, cambio in enumerate(zona.get("changes", [])):
        campo = "changes[%d]" % indice
        tipo = cambio.get("kind")
        if tipo not in campos:
            informe.error(rel, "%s.kind: '%s' desconocido" % (campo, tipo))
            continue
        for clave in ("id", "flag", "notice", "ai", *campos[tipo]):
            if not cambio.get(clave):
                informe.error(rel, "%s: falta '%s'" % (campo, clave))
        if cambio.get("id") in vistos:
            informe.error(rel, "%s.id: '%s' repetido" % (campo, cambio["id"]))
        vistos.add(str(cambio.get("id")))
        if cambio.get("flag") not in ("paz", "tregua", "guerra"):
            informe.error(rel, "%s.flag: '%s' no es un final" % (campo, cambio.get("flag")))
        if tipo == "cut" and cambio.get("to") not in [c.get("to") for c in geometria.get("corridors", [])]:
            informe.error(rel, "%s.to: no hay pasillo hacia '%s'" % (campo, cambio.get("to")))
        # La primera ciudad monta sus peligros en su escena y solo sabe retirar la lluvia.
        peligros = ["rain"] if zona.get("id") == "despliegue_cero" else list(zona.get("hazards", {}))
        for parte in cambio.get("stops", []) if tipo == "calm" else []:
            if parte not in peligros or parte == "encounters":
                informe.error(rel, "%s.stops: la zona no tiene '%s'" % (campo, parte))


def _comprobar_reparto(zona: dict[str, Any], geometria: dict[str, Any], rel: str, informe: Informe) -> None:
    """Seccion `variation` y `secret` del caso, de core/data/zone_variation.gd (ADR 0063)."""
    ruta = str(zona.get("case", ""))
    caso = (cargar_json(RAIZ / ruta.replace("res://", ""), informe) or {}) if ruta else {}
    dialogo = caso.get("dialogue", {})
    secreto = caso.get("secret")
    if secreto:
        for clave in ("from", "to"):
            if "oido_%s" % secreto.get(clave) not in [
                marca for nodo in dialogo.values() for o in nodo["options"] for marca in o.get("sets", [])
            ]:
                informe.error(ruta, "secret.%s: nadie pone 'oido_%s'" % (clave, secreto.get(clave)))
        for nodo in secreto.get("texts", {}):
            if nodo not in dialogo:
                informe.error(ruta, "secret.texts: no existe la conversacion '%s'" % nodo)
    reparto = zona.get("variation")
    if reparto is None:
        return
    validos = {
        "npcs": [n.get("id") for n in caso.get("npcs", [])],
        "evidence": [e.get("id") for e in caso.get("evidence", [])],
        "points": list(geometria),
        "routes": list(geometria),
    }
    for parte in [reparto] + reparto.get("sets", []):
        movidos = 0
        for grupo, conocidos in validos.items():
            movidos += len(parte.get(grupo, []))
            for clave in parte.get(grupo, []):
                if conocidos and clave not in conocidos:
                    informe.error(rel, "variation.%s: '%s' no existe" % (grupo, clave))
        if len(parte.get("spots", [])) <= movidos:
            informe.error(rel, "variation.spots: hacen falta mas puntos que cosas que mover (%d)" % movidos)
    for opciones in reparto.get("bundles", []):
        juntas = [sorted((g, i) for g, cosas in opcion.items() for i in cosas) for opcion in opciones]
        if len(opciones) < 2 or any(j != juntas[0] for j in juntas):
            informe.error(rel, "variation.bundles: hacen falta dos opciones o mas con las mismas cosas")
        for grupo, clave in juntas[0] if juntas else []:
            if grupo not in validos or (validos[grupo] and clave not in validos[grupo]):
                informe.error(rel, "variation.bundles: '%s' no existe en %s" % (clave, grupo))
    minas = zona.get("hazards", {}).get("mines", {}).get("at", "mines")
    if "mine_spots" in reparto and len(reparto["mine_spots"]) <= len(geometria.get(minas, [])):
        informe.error(rel, "variation.mine_spots: hacen falta mas puntos que minas")


def _comprobar_vida(informe: Informe) -> None:
    """Pandillas y antojos (ADR 0114) y humores de raza (ADR 0115)."""
    razas = set(cargar_json(DATA / "world" / "species.json", informe) or {})
    sucesos = {e["id"] for e in (cargar_json(DATA / "world" / "events.json", informe) or {}).get("events", [])}
    gestos = set(cargar_json(DATA / "art" / "enemy_animations.json", informe) or {})
    rel = "data/world/pursuits.json"
    informe.cuenta(rel)
    antojos = cargar_json(DATA / "world" / "pursuits.json", informe) or {}
    for raza in razas:
        if len(antojos.get("gangs", {}).get(raza, [])) < 2:
            informe.error(rel, "gangs.%s: hacen falta dos pandillas o mas" % raza)
    for suceso in antojos.get("cases", []):
        if suceso not in sucesos:
            informe.error(rel, "cases: no existe el suceso '%s'" % suceso)
    for tipo, datos in antojos.get("kinds", {}).items():
        for clave in ("talk", "yes", "no", "ask"):
            for charla in datos.get(clave, []):
                if not charla.get("a") or not charla.get("b"):
                    informe.error(rel, "kinds.%s.%s: cada charla lleva 'a' y 'b'" % (tipo, clave))
    rel = "data/world/moods.json"
    informe.cuenta(rel)
    humores = cargar_json(DATA / "world" / "moods.json", informe) or {}
    propios = set(humores.get("facts", {}))
    for suceso, datos in humores.get("events", {}).items():
        if suceso not in sucesos | propios:
            informe.error(rel, "events: no existe el suceso '%s'" % suceso)
        if datos.get("mood") not in humores.get("moods", {}):
            informe.error(rel, "events.%s: humor desconocido" % suceso)
        if datos.get("who") not in razas | {"actors", "all", "host"}:
            informe.error(rel, "events.%s: 'who' desconocido" % suceso)
    for humor, datos in humores.get("moods", {}).items():
        for gesto in datos.get("gestures", []):
            if gesto not in gestos:
                informe.error(rel, "moods.%s: no existe el gesto '%s'" % (humor, gesto))
        for raza in razas:
            if not humores.get("greet", {}).get(raza, {}).get(humor):
                informe.error(rel, "greet.%s.%s: falta el saludo" % (raza, humor))


def _comprobar_doble(informe: Informe) -> None:
    """Frases del doble de scenes/zones/zone_double.gd (ADR 0070)."""
    rel = "data/world/body_double.json"
    informe.cuenta(rel)
    frases = cargar_json(DATA / "world" / "body_double.json", informe) or {}
    if not frases.get("formed"):
        informe.error(rel, "falta 'formed'")
    for clave in ("gather", "watch", "hunt", "whole", "again"):
        if not isinstance(frases.get(clave), list) or not frases[clave]:
            informe.error(rel, "%s: hace falta una lista con frases" % clave)
    for frase in frases.get("gather", []):
        if frase.count("%d") != 1:
            informe.error(rel, "gather: cada frase lleva un solo %d")


def _comprobar_jefes(zonas: dict[str, dict[str, Any]], informe: Informe) -> None:
    """Jefes de zona de scenes/zones/zone_boss.gd (ADR 0071)."""
    rel = "data/world/bosses.json"
    informe.cuenta(rel)
    trucos = {
        "crew": ("every", "count", "range"), "vote": ("heal", "range", "voters"),
        "fold": ("every", "time", "near"), "seize": ("every", "time", "near"),
        "echo": ("every", "delay", "radius", "damage"),
        "charge": ("every", "windup", "reach", "damage", "rest"),
    }
    piezas = cargar_json(DATA / "conversion" / "rare_pieces.json", informe) or {}
    con_pieza = [pieza.get("boss") for pieza in piezas.values()]
    razas: set[str] = set()
    for zona, jefe in (cargar_json(DATA / "world" / "bosses.json", informe) or {}).items():
        raza = str(jefe.get("race"))
        if raza not in zonas.get(zona, {}).get("species", []):
            informe.error(rel, "%s: en esa zona no vive la raza '%s'" % (zona, raza))
        if raza in razas or con_pieza.count(raza) != 1:
            informe.error(rel, "%s: la raza '%s' necesita un solo jefe y una sola pieza" % (zona, raza))
        razas.add(raza)
        for clave in ("name", "remark", "intro", "wrong", "deal", "friend", "cry", "beaten"):
            if not jefe.get(clave):
                informe.error(rel, "%s: falta '%s'" % (zona, clave))
        truco = jefe.get("trick", {})
        for clave in trucos.get(truco.get("k"), ("k",)):
            if clave not in truco or truco.get("k") not in trucos:
                informe.error(rel, "%s.trick: falta '%s' o el truco no existe" % (zona, clave))
        rondas = jefe.get("rounds", [])
        if not rondas or any(not r.get("text") or not r.get("right") or not r.get("wrong") for r in rondas):
            informe.error(rel, "%s.rounds: cada pregunta lleva texto, una buena y alguna mala" % zona)


def _comprobar_combos(informe: Informe) -> None:
    """Combos de piezas de body/piece_combos.gd (ADR 0072)."""
    rel = "data/conversion/combos.json"
    informe.cuenta(rel)
    catalogo = cargar_json(DATA / "conversion" / "catalog.json", informe) or {}
    manias = cargar_json(DATA / "conversion" / "opinions.json", informe) or {}
    for clave, combo in (cargar_json(DATA / "conversion" / "combos.json", informe) or {}).items():
        for campo in ("name", "desc", "hint", "cheer"):
            if not combo.get(campo):
                informe.error(rel, "%s: falta '%s'" % (clave, campo))
        if not combo.get("effects") and combo.get("action") not in catalogo.get("actions", {}):
            informe.error(rel, "%s: necesita efectos o una acción del catálogo" % clave)
        if not combo.get("needs") and not combo.get("soft"):
            informe.error(rel, "%s: no pide ninguna pieza" % clave)
        for pide in combo.get("needs", []):
            objetivo = pide.get("objective")
            ficha = catalogo.get("objectives", {}).get(objetivo)
            if objetivo and (ficha is None or pide.get("kind") not in ficha["slots"]):
                informe.error(rel, "%s: ninguna pieza cumple %s" % (clave, pide))
            if "opinion" in pide and pide["opinion"] not in manias:
                informe.error(rel, "%s: la manía '%s' no existe" % (clave, pide["opinion"]))


def _comprobar_bromas(informe: Informe) -> None:
    """Bromas de scenes/zones/zone_pranks.gd (ADR 0073)."""
    rel = "data/world/pranks.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "world" / "pranks.json", informe) or {}
    efectos = {"crowd", "queue", "flee", "freeze", "feud"}
    for grupo, texto in (("signs", "text"), ("lies", "label")):
        for broma in datos.get(grupo, []):
            if not broma.get(texto) or not broma.get("lines") or broma.get("effect") not in efectos:
                informe.error(rel, "%s: falta '%s', las frases o un efecto conocido" % (grupo, texto))
    if not any(mentira.get("effect") == "feud" for mentira in datos.get("lies", [])):
        informe.error(rel, "lies: hace falta un pique ('feud') para el disfraz")


def _comprobar_fama(informe: Informe) -> None:
    """Motes de scenes/zones/zone_fame.gd y juicio de simulation/trial.gd (ADR 0074)."""
    rel = "data/world/fame.json"
    informe.cuenta(rel)
    fama = cargar_json(DATA / "world" / "fame.json", informe) or {}
    vistos: set[str] = set()
    for mote in fama.get("titles", []):
        if mote.get("id") in vistos or not mote.get("needs"):
            informe.error(rel, "mote '%s' repetido o sin condición" % mote.get("id"))
        vistos.add(str(mote.get("id")))
        for campo in ("name", "remark", "greet", "song"):
            if not mote.get(campo):
                informe.error(rel, "%s: falta '%s'" % (mote.get("id"), campo))
    rel = "data/world/trial.json"
    informe.cuenta(rel)
    juicio = cargar_json(DATA / "world" / "trial.json", informe) or {}
    ias = (cargar_json(DATA / "ai" / "personalities.json", informe) or {}).get("ais", {})
    for ia in ias:
        if not juicio.get("defence", {}).get(ia) or not juicio.get("betrayal", {}).get(ia):
            informe.error(rel, "la IA '%s' necesita alegato y traición" % ia)
    razas = cargar_json(DATA / "world" / "species.json", informe) or {}
    for raza in razas.get("species", razas):
        if raza not in juicio.get("judges", {}):
            informe.error(rel, "falta juez de la raza '%s'" % raza)


def _comprobar_familia(informe: Informe) -> None:
    """Entierros y reunión de progenitores (ADR 0075)."""
    rel = "data/world/funeral.json"
    informe.cuenta(rel)
    entierro = cargar_json(DATA / "world" / "funeral.json", informe) or {}
    for tipo in ("head", "arm", "leg"):
        if len(entierro.get("speeches", {}).get(tipo, [])) < 3 or tipo not in entierro.get("names", {}):
            informe.error(rel, "'%s' necesita nombre y tres discursos" % tipo)
    rel = "data/world/reunion.json"
    informe.cuenta(rel)
    reunion = cargar_json(DATA / "world" / "reunion.json", informe) or {}
    jueces = reunion.get("judges", {})
    familia = cargar_json(DATA / "world" / "progenitors.json", informe) or {}
    if set(jueces) != set(familia):
        informe.error(rel, "faltan o sobran progenitores: %s" % sorted(set(jueces) ^ set(familia)))
    for nombre, juez in jueces.items():
        if juez.get("sign") not in (1, -1) or not all(juez.get(c) for c in ("watch", "high", "low")):
            informe.error(rel, "%s: necesita watch, sign, high y low" % nombre)
    if set(reunion.get("endings", {})) != {"orgullo", "consejo", "bochorno"}:
        informe.error(rel, "endings: deben ser orgullo, consejo y bochorno")


def _comprobar_recuerdos(informe: Informe) -> None:
    """Recuerdos de scenes/zones/zone_memories.gd (ADR 0076)."""
    rel = "data/world/memories.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "world" / "memories.json", informe) or {}
    tipos = datos.get("kinds", {})
    if set(tipos) != {"secreto", "deuda", "asesino", "tu"} or not all(tipos.values()):
        informe.error(rel, "kinds: hacen falta textos de secreto, deuda, asesino y tu")
    for tipo in ("deuda", "asesino"):
        if any("{objetivo}" not in texto for texto in tipos.get(tipo, [])):
            informe.error(rel, "%s: cada texto debe nombrar a {objetivo}" % tipo)
    if len(datos.get("directions", [])) != 8:
        informe.error(rel, "directions: deben ser ocho rumbos")


def _comprobar_relaciones(informe: Informe) -> None:
    """Cómo se llevan las razas, simulation/species_relations.gd (ADR 0104)."""
    rel = "data/world/species_relations.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "world" / "species_relations.json", informe) or {}
    razas = sorted(cargar_json(DATA / "world" / "species.json", informe) or {})
    parejas = {"%s|%s" % (a, b) for i, a in enumerate(razas) for b in razas[i + 1:]}
    if set(datos.get("pairs", {})) != parejas:
        informe.error(rel, "faltan o sobran parejas: %s" % sorted(set(datos.get("pairs", {})) ^ parejas))
    for pareja, dato in datos.get("pairs", {}).items():
        if not -100 <= dato.get("start", 999) <= 100 or not dato.get("why"):
            informe.error(rel, "%s: necesita valor entre -100 y 100 y su porqué" % pareja)
    umbrales = [estado.get("from") for estado in datos.get("states", [])]
    if not umbrales or umbrales[0] != -100 or umbrales != sorted(umbrales):
        informe.error(rel, "states: umbrales en orden desde -100")


def _comprobar_fenomenos(informe: Informe) -> None:
    """Fenómenos extraordinarios, scenes/zones/zone_phenomena.gd (ADR 0105)."""
    rel = "data/world/phenomena.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "world" / "phenomena.json", informe) or {}
    razas = set(cargar_json(DATA / "world" / "species.json", informe) or {})
    ids_unicos(datos.get("phenomena", []), "id", rel, informe, "phenomena")
    for dato in datos.get("phenomena", []):
        if not all(dato.get(c) for c in ("kind", "name", "color", "start", "report", "cause", "blame", "effect")):
            informe.error(rel, "%s: le falta un campo" % dato.get("id"))
        if set(dato.get("lines", {})) != razas:
            informe.error(rel, "%s: cada raza necesita su frase" % dato.get("id"))
        if "{a}" not in dato.get("blame", "") or "{b}" not in dato.get("blame", ""):
            informe.error(rel, "%s: la culpa nombra a {a} y a {b}" % dato.get("id"))


def _comprobar_peleas(informe: Informe) -> None:
    """IAs que pegan, scenes/zones/zone_brawl.gd (ADR 0103)."""
    rel = "data/ai/brawls.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "ai" / "brawls.json", informe) or {}
    ias = (cargar_json(DATA / "ai" / "personalities.json", informe) or {}).get("ais", {})
    if not set(datos.get("fighters", {})) <= set(ias):
        informe.error(rel, "fighters: IAs desconocidas")
    if not all(datos.get(c) for c in ("fighters", "fight", "calm", "beaten")):
        informe.error(rel, "faltan frases")
    avisos = datos.get("notices", {})
    if any(str(avisos.get(c, "")).count("%s") != 1 for c in ("start", "calm", "beaten")):
        informe.error(rel, "notices: cada aviso nombra una vez a la IA con %s")


def _comprobar_votos(informe: Informe) -> None:
    """Votaciones de las IAs, scenes/zones/zone_votes.gd (ADR 0077)."""
    rel = "data/ai/votes.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "ai" / "votes.json", informe) or {}
    ias = (cargar_json(DATA / "ai" / "personalities.json", informe) or {}).get("ais", {})
    votos = {"paz", "tregua", "guerra", "esperar"}
    if set(datos.get("ais", {})) != set(ias):
        informe.error(rel, "faltan o sobran IAs: %s" % sorted(set(datos.get("ais", {})) ^ set(ias)))
    for ia, voto in datos.get("ais", {}).items():
        if set(voto.get("order", [])) != votos or not voto.get("line"):
            informe.error(rel, "%s: necesita frase y los cuatro votos en orden" % ia)
    if set(datos.get("lines", {})) != votos or set(datos.get("names", {})) != votos:
        informe.error(rel, "lines y names: uno por cada voto")


def _comprobar_prensa(informe: Informe) -> None:
    """El periódico, simulation/press.gd (ADR 0078)."""
    rel = "data/world/press.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "world" / "press.json", informe) or {}
    tonos = set(datos.get("talk", {}))
    if tonos != {"bueno", "malo", "raro"}:
        informe.error(rel, "talk: hacen falta los tonos bueno, malo y raro")
    for hecho, noticia in datos.get("articles", {}).items():
        if noticia.get("tone") not in tonos or any(len(t) != 2 for t in noticia.get("texts", [[]])):
            informe.error(rel, "%s: necesita tono y textos de titular y cuerpo" % hecho)
    if len(datos.get("filler", [])) < 3:
        informe.error(rel, "filler: hacen falta al menos tres secciones")


def _comprobar_final(informe: Informe) -> None:
    """El epílogo, simulation/epilogue.gd (ADR 0079)."""
    rel = "data/world/epilogue.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "world" / "epilogue.json", informe) or {}
    ias = (cargar_json(DATA / "ai" / "personalities.json", informe) or {}).get("ais", {})
    frases = datos.get("ais", {}).get("lines", {})
    if set(frases) != set(ias) or not all(f.get("good") and f.get("bad") for f in frases.values()):
        informe.error(rel, "cada IA necesita una opinión buena y una mala")
    finales = datos.get("endings", [])
    if not finales or finales[-1].get("min") != 0:
        informe.error(rel, "endings: el último debe valer para cualquier partida (min 0)")


def _comprobar_rarezas(informe: Informe) -> None:
    """Sombra, culto, vecino enterado y bichito (ADR 0080 a 0083)."""
    listas = {
        "shadow": ("point", "greet", "snitch", "mock", "directions"),
        "cult": ("chants", "god_chants", "heresy"),
        "knower": ("hello", "faults"),
        "critter": ("names", "sweet", "sour", "monster", "victims"),
    }
    for nombre, claves in listas.items():
        rel = "data/world/%s.json" % nombre
        informe.cuenta(rel)
        datos = cargar_json(DATA / "world" / ("%s.json" % nombre), informe) or {}
        for clave in claves:
            if not datos.get(clave):
                informe.error(rel, "%s: hace falta al menos un texto" % clave)
        if nombre == "shadow" and len(datos.get("directions", [])) != 8:
            informe.error(rel, "directions: deben ser ocho rumbos")
        if nombre == "shadow" and any("%s" not in texto for texto in datos.get("point", [])):
            informe.error(rel, "point: cada texto debe decir hacia dónde (%s)")
        nombres = datos.get("names", [])
        if nombre == "critter" and len(set(nombres)) != len(nombres):
            informe.error(rel, "names: hay nombres repetidos")


def _comprobar_rasgos(informe: Informe) -> None:
    """Sentidos, armas y frases de cada raza (ADR 0101)."""
    rel = "data/world/species_traits.json"
    informe.cuenta(rel)
    rasgos = cargar_json(DATA / "world" / "species_traits.json", informe) or {}
    especies = cargar_json(DATA / "world" / "species.json", informe) or {}
    armas = (cargar_json(DATA / "combat" / "weapons.json", informe) or {}).get("enemy", {})
    for especie in especies:
        rasgo = rasgos.get(especie)
        if not rasgo:
            informe.error(rel, "falta la raza '%s'" % especie)
            continue
        for sentido in ("view", "angle", "hearing", "wall_hearing", "smell"):
            if not isinstance(rasgo.get("senses", {}).get(sentido), (int, float)):
                informe.error(rel, "%s.senses.%s: debe ser un numero" % (especie, sentido))
        if rasgo.get("weapon") not in armas:
            informe.error(rel, "%s.weapon: '%s' no existe" % (especie, rasgo.get("weapon")))
    if len(rasgos.get("mohocrata", {}).get("votes", [])) != 3:
        informe.error(rel, "mohocrata.votes: deben ser tres")


def _comprobar_errantes(zonas: dict[str, dict[str, Any]], informe: Informe) -> None:
    """Grupos errantes de simulation/wanderers.gd (ADR 0062)."""
    rel = "data/world/wanderers.json"
    datos_errantes = cargar_json(DATA / "world" / "wanderers.json", informe) or {}
    grupos = datos_errantes.get("groups", {})
    ias = (cargar_json(DATA / "ai" / "personalities.json", informe) or {}).get("ais", {})
    if set(datos_errantes.get("ais", {})) != set(ias):
        informe.error(rel, "ais: tiene que hablar cada una de las IAs")
    for nombre, ia in datos_errantes.get("ais", {}).items():
        if ia.get("style") not in ("ayuda", "sabotea", "mezcla") or not ia.get("line"):
            informe.error(rel, "ais.%s: necesita line y un style valido" % nombre)
    especies = cargar_json(DATA / "world" / "species.json", informe) or {}
    inicios: set[str] = set()
    for nombre, grupo in grupos.items():
        for clave in ("name", "remark"):
            if not grupo.get(clave):
                informe.error(rel, "%s: falta '%s'" % (nombre, clave))
        if grupo.get("race") not in especies:
            informe.error(rel, "%s.race: '%s' no existe" % (nombre, grupo.get("race")))
        rival = grupos.get(grupo.get("rival"), {})
        if rival.get("rival") != nombre:
            informe.error(rel, "%s.rival: '%s' no es un rival mutuo" % (nombre, grupo.get("rival")))
        for clave in ("start", "tip_zone"):
            if grupo.get(clave) not in zonas:
                informe.error(rel, "%s.%s: la zona '%s' no existe" % (nombre, clave, grupo.get(clave)))
        if grupo.get("start") in inicios:
            informe.error(rel, "%s.start: ya sale otro grupo de '%s'" % (nombre, grupo["start"]))
        inicios.add(str(grupo.get("start")))
        dialogo = grupo.get("dialogue", {})
        if set(grupo.get("recall", {})) != {"regalo", "insulto", "paliza", "huida", "caza", "chivatazo"}:
            informe.error(rel, "%s.recall: hace falta un recuerdo de cada tipo" % nombre)
        for nodo in ("alto", "enfado", "amigo", "vencido", "escarmentados", "no_cuela", "por_el_regalo", "ia_bien", "ia_mal"):
            if nodo not in dialogo:
                informe.error(rel, "%s.dialogue: falta '%s'" % (nombre, nodo))
        for nodo, datos in dialogo.items():
            campo = "%s.dialogue.%s" % (nombre, nodo)
            opciones = datos.get("options", [])
            if not 1 <= len(opciones) <= 6:
                informe.error(rel, "%s: tiene que haber de 1 a 6 opciones" % campo)
            elif opciones[-1].get("cost_piece"):
                informe.error(rel, "%s: la ultima opcion es la de callarse y no puede costar nada" % campo)
            for opcion in opciones:
                if opcion.get("next") and opcion["next"] not in dialogo:
                    informe.error(rel, "%s: destino '%s' no existe" % (campo, opcion["next"]))
                for marca in opcion.get("sets", []):
                    if marca not in ("amigo", "enfadado", "pelea", "caza", "pista", "regalo"):
                        informe.error(rel, "%s: marca '%s' desconocida" % (campo, marca))


def _comprobar_guerras(informe: Informe) -> None:
    """Emisarios de scenes/zones/zone_front.gd (ADR 0064)."""
    rel = "data/world/zone_wars.json"
    datos = cargar_json(DATA / "world" / "zone_wars.json", informe) or {}
    especies = cargar_json(DATA / "world" / "species.json", informe) or {}
    for clave in ("pay", "join", "warn", "nothing", "bye"):
        if not datos.get(clave):
            informe.error(rel, "falta '%s'" % clave)
    razas = datos.get("races", {})
    if set(razas) != set(especies):
        informe.error(rel, "races: tiene que haber una entrada por raza")
    for raza, textos in razas.items():
        for clave in ("name", "remark", "offer", "paid", "joined", "warned"):
            if not textos.get(clave):
                informe.error(rel, "%s: falta '%s'" % (raza, clave))


def _comprobar_pasos_cortados(zonas: dict[str, dict[str, Any]], informe: Informe) -> None:
    """Con todos los pasos hundidos a la vez se sigue llegando andando a cualquier zona."""
    cortados = {
        frozenset((nombre, str(c.get("to"))))
        for nombre, zona in zonas.items()
        for c in zona.get("changes", [])
        if c.get("kind") == "cut"
    }
    vistas: set[str] = set()
    pendientes = [next(iter(zonas))] if zonas else []
    while pendientes:
        nombre = pendientes.pop()
        if nombre in vistas or nombre not in zonas:
            continue
        vistas.add(nombre)
        for pasillo in zonas[nombre].get("geometry", {}).get("corridors", []):
            if frozenset((nombre, pasillo.get("to"))) not in cortados:
                pendientes.append(pasillo.get("to"))
    for nombre in sorted(set(zonas) - vistas):
        informe.error("data/zones/%s.json" % nombre, "changes: con los pasos cortados queda aislada")


def validar_zonas(informe: Informe) -> None:
    """Zonas: indice, grafo, reparto, rutas, objetos y convertibles."""
    directorio = DATA / "zones"
    if not directorio.is_dir():
        informe.error("data/zones", "no existe el directorio")
        return
    indice = cargar_json(DATA / "world" / "zones.json", informe)
    rel_indice = "data/world/zones.json"
    informe.cuenta(rel_indice)
    ids_indice: list[str] = []
    if isinstance(indice, dict):
        declaradas = indice.get("zones")
        if not isinstance(declaradas, list):
            informe.error(rel_indice, "zones: falta o no es una lista")
        else:
            for posicion, valor in enumerate(declaradas):
                if not isinstance(valor, str) or not valor:
                    informe.error(
                        rel_indice, "zones[%d]: debe ser una cadena no vacia" % posicion
                    )
                elif valor in ids_indice:
                    informe.error(rel_indice, "zones: id duplicado '%s'" % valor)
                else:
                    ids_indice.append(valor)
    else:
        informe.error(rel_indice, "raices: se esperaba un objeto")
    archivos = sorted(ruta.stem for ruta in directorio.glob("*.json"))
    if not ids_indice:
        informe.error(rel_indice, "zones: no declara ninguna zona")
    else:
        if set(archivos) != set(ids_indice):
            faltan = sorted(set(ids_indice) - set(archivos))
            sobran = sorted(set(archivos) - set(ids_indice))
            if faltan:
                informe.error(rel_indice, "zonas del indice sin archivo: %s" % ", ".join(faltan))
            if sobran:
                informe.error(rel_indice, "zonas sin entrada en el indice: %s" % ", ".join(sobran))

    especies = cargar_json(DATA / "world" / "species.json", informe)
    ids_especie = set(especies.keys()) if isinstance(especies, dict) else set()
    zonas_validas: dict[str, dict] = {}
    grafo: dict[str, dict[str, str]] = {}
    for ruta in sorted(directorio.glob("*.json")):
        rel = ruta.relative_to(RAIZ).as_posix()
        zona = cargar_json(ruta, informe)
        informe.cuenta(rel)
        if not isinstance(zona, dict):
            informe.error(rel, "raices: se esperaba un objeto")
            continue
        geometria = zona.get("geometry")
        if not isinstance(geometria, dict):
            informe.error(rel, "geometry: falta o no es un objeto")
            continue
        claves_geometria = set(geometria.keys())
        zonas_validas[ruta.stem] = zona

        zona_id = zona.get("id")
        if zona_id != ruta.stem:
            informe.error(
                rel, "id: '%s' no coincide con el nombre del archivo" % str(zona_id)
            )
        nombre = zona.get("name")
        if not isinstance(nombre, str) or not nombre.strip():
            informe.error(rel, "name: falta un nombre visible de la zona")

        mundo = geometria.get("world_size")
        if not isinstance(mundo, list) or len(mundo) != 2 or not all(_es_numero(v) for v in mundo):
            informe.error(rel, "geometry.world_size: se esperaba [ancho, alto]")
            mundo_box = None
        else:
            mundo_box = [0.0, 0.0, float(mundo[0]), float(mundo[1])]
            if mundo[0] <= 0 or mundo[1] <= 0:
                informe.error(rel, "geometry.world_size: ancho y alto deben ser positivos")
        suelo = _comprobar_rect(
            geometria.get("floor_rect"), rel, "geometry.floor_rect", informe
        )
        if suelo is not None and mundo_box is not None and not _dentro_de(suelo, mundo_box):
            informe.error(rel, "geometry.floor_rect: se sale de world_size")
        inicio = geometria.get("start")
        if suelo is not None and isinstance(inicio, list) and len(inicio) == 2:
            dentro = (
                suelo[0] <= float(inicio[0]) <= suelo[0] + suelo[2]
                and suelo[1] <= float(inicio[1]) <= suelo[1] + suelo[3]
            )
            if not dentro:
                informe.error(rel, "geometry.start: queda fuera del suelo")
        for seccion in ("save_points", "open_spots"):
            if seccion not in geometria:
                continue
            if not isinstance(geometria[seccion], list):
                informe.error(rel, "geometry.%s: se esperaba una lista" % seccion)
                continue
            for posicion_indice, posicion in enumerate(geometria[seccion]):
                if not isinstance(posicion, list) or len(posicion) != 2:
                    informe.error(
                        rel, "geometry.%s[%d]: se esperaba [x, y]" % (seccion, posicion_indice)
                    )

        for punto in geometria.get("open_spots", []):
            for muro in geometria.get("shape_blocks", []) + geometria.get("walls", []):
                if (
                    muro[0] - MARGEN_ABIERTO < punto[0] < muro[0] + muro[2] + MARGEN_ABIERTO
                    and muro[1] - MARGEN_ABIERTO < punto[1] < muro[1] + muro[3] + MARGEN_ABIERTO
                ):
                    informe.error(rel, "geometry.open_spots: %s cae dentro o pegado a %s" % (punto, muro))

        zona_especies = zona.get("species")
        if not isinstance(zona_especies, list):
            informe.error(rel, "species: falta o no es una lista")
            especies_declaradas: set[str] = set()
        else:
            comprobar_lista_de_referencias(
                zona_especies, ids_especie, rel, "species", informe
            )
            especies_declaradas = {str(v) for v in zona_especies}

        planeadas = zona.get("planned_species", [])
        if not isinstance(planeadas, list):
            informe.error(rel, "planned_species: se esperaba una lista")
        else:
            for indice_especie, valor in enumerate(planeadas):
                if not isinstance(valor, str) or not valor.strip():
                    informe.error(
                        rel,
                        "planned_species[%d]: debe ser una cadena no vacia" % indice_especie,
                    )
                elif valor in especies_declaradas:
                    informe.error(
                        rel, "planned_species[%d]: '%s' ya esta en species" % (indice_especie, valor)
                    )

        poblacion = zona.get("population", {})
        if not isinstance(poblacion, dict):
            informe.error(rel, "population: se esperaba un objeto")
            poblacion = {}
        for especie_poblacion, limites in poblacion.items():
            if especie_poblacion not in especies_declaradas:
                informe.error(
                    rel, "population.%s: no esta declarada en species" % especie_poblacion
                )
            if not isinstance(limites, dict):
                informe.error(rel, "population.%s: se esperaba un objeto" % especie_poblacion)
                continue
            valores: dict[str, int] = {}
            for clave in ("start", "target", "max"):
                valor = limites.get(clave)
                if not isinstance(valor, int) or isinstance(valor, bool) or valor < 0:
                    informe.error(
                        rel, "population.%s.%s: se esperaba un entero >= 0"
                        % (especie_poblacion, clave)
                    )
                else:
                    valores[clave] = valor
            if len(valores) == 3 and not (valores["start"] <= valores["target"] <= valores["max"]):
                informe.error(
                    rel,
                    "population.%s: se esperaba start <= target <= max" % especie_poblacion,
                )

        # Decision del director (docs/02): entre 80 y 150 habitantes por zona.
        if poblacion and all(isinstance(limites, dict) for limites in poblacion.values()):
            al_empezar = sum(limites.get("start", 0) for limites in poblacion.values())
            como_mucho = sum(limites.get("max", 0) for limites in poblacion.values())
            if al_empezar < 80 or como_mucho > 150:
                informe.error(
                    rel,
                    "population: suma de %d a %d habitantes, fuera de 80 a 150"
                    % (al_empezar, como_mucho),
                )

        homes = zona.get("homes")
        casas = homes if isinstance(homes, dict) else {}
        if isinstance(homes, dict):
            for nombre, casa in homes.items():
                if nombre not in ids_especie:
                    informe.error(rel, "homes.%s: no es una especie del catalogo" % nombre)
                if not isinstance(casa, dict):
                    informe.error(rel, "homes.%s: no es un objeto" % nombre)
                    continue
                for campo in ("area", "gate"):
                    valor = casa.get(campo)
                    if not isinstance(valor, str):
                        informe.error(rel, "homes.%s.%s: debe ser una cadena" % (nombre, campo))
                    elif valor not in claves_geometria:
                        informe.error(
                            rel,
                            "homes.%s.%s: '%s' no existe en geometry" % (nombre, campo, valor),
                        )
        for especie_poblacion in poblacion:
            if especie_poblacion not in casas:
                informe.error(
                    rel,
                    "homes.%s: falta el hogar de una especie con poblacion" % especie_poblacion,
                )

        bloques = geometria.get("shape_blocks", [])
        if not isinstance(bloques, list):
            informe.error(rel, "geometry.shape_blocks: se esperaba una lista")
        else:
            for indice_bloque, bloque in enumerate(bloques):
                rect = _comprobar_rect(
                    bloque, rel, "geometry.shape_blocks[%d]" % indice_bloque, informe
                )
                if rect is not None and mundo_box is not None and not _dentro_de(rect, mundo_box):
                    informe.error(
                        rel,
                        "geometry.shape_blocks[%d]: se sale de world_size" % indice_bloque,
                    )

        corredores = geometria.get("corridors", [])
        grafo[ruta.stem] = {}
        if not isinstance(corredores, list):
            informe.error(rel, "geometry.corridors: se esperaba una lista")
        elif suelo is not None:
            for indice_corredor, corredor in enumerate(corredores):
                campo = "geometry.corridors[%d]" % indice_corredor
                if not isinstance(corredor, dict):
                    informe.error(rel, "%s: se esperaba un objeto" % campo)
                    continue
                destino = corredor.get("to")
                if not isinstance(destino, str) or not destino:
                    informe.error(rel, "%s.to: falta la zona de destino" % campo)
                else:
                    if destino == ruta.stem:
                        informe.error(rel, "%s.to: una zona no puede apuntar a si misma" % campo)
                    grafo[ruta.stem][destino] = str(corredor.get("edge", ""))
                lado = corredor.get("edge")
                if lado not in ("north", "south", "west", "east"):
                    informe.error(rel, "%s.edge: debe ser north, south, west o east" % campo)
                rect = _comprobar_rect(corredor.get("rect"), rel, "%s.rect" % campo, informe)
                if rect is None:
                    continue
                if mundo_box is not None and not _dentro_de(rect, mundo_box):
                    informe.error(rel, "%s.rect: se sale de world_size" % campo)
                lado_real = _lado_del_rect(rect, suelo)
                if not lado_real:
                    informe.error(rel, "%s.rect: no llega a ningun borde del suelo" % campo)
                elif lado != lado_real:
                    informe.error(
                        rel,
                        "%s.edge: dice '%s' pero el rectangulo toca el borde %s"
                        % (campo, str(lado), lado_real),
                    )
                _comprobar_camino(rel, campo, corredor, rect, mundo_box, informe)

        conversiones = cargar_json(DATA / "conversion" / "catalog.json", informe)
        materiales = set(conversiones.get("materials", {}).keys()) if isinstance(conversiones, dict) else set()

        actores = zona.get("actors")
        if isinstance(actores, list):
            ids_unicos(actores, "id", rel, informe, "actors")
            for indice, actor in enumerate(actores):
                if not isinstance(actor, dict):
                    continue
                campo = "actors[%d]" % indice
                especie = actor.get("species")
                if especie is not None:
                    comprobar_referencia(especie, ids_especie, rel, "%s.species" % campo, informe)
                ruta_patron = actor.get("route")
                if not isinstance(ruta_patron, str):
                    informe.error(rel, "%s.route: debe ser una cadena" % campo)
                elif ruta_patron not in claves_geometria:
                    informe.error(
                        rel, "%s.route: '%s' no existe en geometry" % (campo, ruta_patron)
                    )
                progenitor = actor.get("progenitor")
                if progenitor is not None:
                    progenitores = cargar_json(DATA / "world" / "progenitors.json", informe)
                    ids_progenitor = set(progenitores.keys()) if isinstance(progenitores, dict) else set()
                    comprobar_referencia(
                        progenitor, ids_progenitor, rel, "%s.progenitor" % campo, informe
                    )
                arma = actor.get("weapon")
                if arma is not None:
                    armas = cargar_json(DATA / "combat" / "weapons.json", informe)
                    ids_arma = set(armas.get("enemy", {}).keys()) if isinstance(armas, dict) else set()
                    comprobar_referencia(arma, ids_arma, rel, "%s.weapon" % campo, informe)

        objetos = zona.get("items")
        if isinstance(objetos, list):
            ids_unicos(objetos, "id", rel, informe, "items")
            for indice, objeto in enumerate(objetos):
                if not isinstance(objeto, dict):
                    continue
                campo = "items[%d]" % indice
                posicion = objeto.get("at")
                if not isinstance(posicion, str):
                    informe.error(rel, "%s.at: debe ser una cadena" % campo)
                elif posicion not in claves_geometria:
                    informe.error(rel, "%s.at: '%s' no existe en geometry" % (campo, posicion))
                arte = objeto.get("art")
                if isinstance(arte, str) and arte:
                    if arte.startswith("res://"):
                        comprobar_fichero_existe(RAIZ / arte[len("res://"):], rel, "%s.art" % campo, informe)
                    else:
                        comprobar_fichero_existe(
                            RAIZ / "art" / "shared" / ("%s.svg" % arte), rel, "%s.art" % campo, informe
                        )

        convertibles = zona.get("convertibles")
        if isinstance(convertibles, list):
            ids_unicos(convertibles, "id", rel, informe, "convertibles")
            for indice, convertible in enumerate(convertibles):
                if not isinstance(convertible, dict):
                    continue
                campo = "convertibles[%d]" % indice
                material = convertible.get("material")
                if material is None:
                    informe.error(rel, "%s.material: falta" % campo)
                else:
                    comprobar_referencia(material, materiales, rel, "%s.material" % campo, informe)

        props = zona.get("props")
        if isinstance(props, list):
            for indice, prop in enumerate(props):
                if not isinstance(prop, dict):
                    continue
                campo = "props[%d]" % indice
                posicion = prop.get("at")
                if not isinstance(posicion, str):
                    informe.error(rel, "%s.at: debe ser una cadena" % campo)
                elif posicion not in claves_geometria:
                    informe.error(rel, "%s.at: '%s' no existe en geometry" % (campo, posicion))
                material = prop.get("material")
                if material is not None:
                    comprobar_referencia(material, materiales, rel, "%s.material" % campo, informe)

        material_mina = zona.get("mine_material")
        if material_mina is not None:
            comprobar_referencia(material_mina, materiales, rel, "mine_material", informe)
        _comprobar_peligros(zona, geometria, materiales, rel, informe)
        _comprobar_clima(zona, rel, informe)
        _comprobar_cambios(zona, geometria, rel, informe)
        _comprobar_reparto(zona, geometria, rel, informe)

    _comprobar_pasos_cortados(zonas_validas, informe)
    _comprobar_doble(informe)
    _comprobar_vida(informe)
    _comprobar_jefes(zonas_validas, informe)
    _comprobar_combos(informe)
    _comprobar_bromas(informe)
    _comprobar_fama(informe)
    _comprobar_familia(informe)
    _comprobar_recuerdos(informe)
    _comprobar_votos(informe)
    _comprobar_peleas(informe)
    _comprobar_fenomenos(informe)
    _comprobar_relaciones(informe)
    _comprobar_prensa(informe)
    _comprobar_final(informe)
    _comprobar_rarezas(informe)
    _comprobar_rasgos(informe)
    _comprobar_errantes(zonas_validas, informe)
    _comprobar_guerras(informe)

    for zona_id, vecinas in grafo.items():
        rel = "data/zones/%s.json" % zona_id
        for destino, lado in vecinas.items():
            if destino not in zonas_validas:
                informe.error(rel, "geometry.corridors: la zona '%s' no existe" % destino)
                continue
            if zona_id not in grafo.get(destino, {}):
                informe.error(
                    rel,
                    "geometry.corridors.%s: la conexion no es reciproca" % destino,
                )
                continue
            lado_destino = grafo[destino][zona_id]
            opuestos = {"north": "south", "south": "north", "west": "east", "east": "west"}
            if opuestos.get(lado) != lado_destino:
                informe.error(
                    rel,
                    "geometry.corridors.%s: lados incoherentes (%s y %s)"
                    % (destino, lado, lado_destino),
                )


def _comprobar_retos_ia(ids_ia: list[str], informe: Informe) -> None:
    """Retos que proponen las IAs, de ai/ai_dares.gd (ADR 0068)."""
    rel = "data/ai/dares.json"
    informe.cuenta(rel)
    datos = cargar_json(DATA / "ai" / "dares.json", informe) or {}
    tipos = (
        "unseen", "crouched", "away", "still", "talk", "convert", "answers",
        "fight_whole", "fight_no_hit",
    )
    for nombre, reto in datos.get("dares", {}).items():
        if reto.get("kind") not in tipos:
            informe.error(rel, "%s.kind: '%s' desconocido" % (nombre, reto.get("kind")))
        if reto.get("prize") not in ("pieza", "arreglo"):
            informe.error(rel, "%s.prize: '%s' desconocido" % (nombre, reto.get("prize")))
        for clave in ("amount", "time"):
            if not isinstance(reto.get(clave), (int, float)) or reto[clave] <= 0:
                informe.error(rel, "%s.%s: tiene que ser mayor que cero" % (nombre, clave))
        for clave in ("text", "progress"):
            if not reto.get(clave):
                informe.error(rel, "%s: falta '%s'" % (nombre, clave))
    voces = datos.get("voices", {})
    if set(voces) != set(ids_ia):
        informe.error(rel, "voices: no coincide con las IAs de personalities.json")
    for nombre, voz in voces.items():
        for clave in ("offer", "win", "lose", "pass"):
            if not voz.get(clave):
                informe.error(rel, "voices.%s: falta '%s'" % (nombre, clave))


def validar_ia(informe: Informe) -> dict[str, Any]:
    """Personalidades, apodos y caras: misma lista de IAs en los tres."""
    conteos: dict[str, Any] = {}

    personalidades = cargar_json(DATA / "ai" / "personalities.json", informe)
    rel_pe = "data/ai/personalities.json"
    informe.cuenta(rel_pe)
    ids_ia: list[str] = []
    if isinstance(personalidades, dict):
        ais = personalidades.get("ais")
        ids_ia = claves_unicas(ais, rel_pe, informe, "ais")
        conteos["personalities_ais"] = len(ids_ia)
        pares = personalidades.get("pairs")
        if not isinstance(pares, list):
            informe.error(rel_pe, "pairs: falta o no es una lista")
            conteos["personalities_pairs"] = 0
        else:
            conteos["personalities_pairs"] = len(pares)
            for indice, par in enumerate(pares):
                if not isinstance(par, dict):
                    informe.error(rel_pe, "pairs[%d]: no es un objeto" % indice)
                    continue
                for lado in ("a", "b"):
                    comprobar_referencia(
                        par.get(lado), set(ids_ia), rel_pe, "pairs[%d].%s" % (indice, lado), informe
                    )
                lineas = par.get("lines")
                if not isinstance(lineas, list):
                    informe.error(rel_pe, "pairs[%d].lines: falta o no es una lista" % indice)
    else:
        informe.error(rel_pe, "raices: se esperaba un objeto")

    caras = cargar_json(DATA / "art" / "ai_faces.json", informe)
    rel_ca = "data/art/ai_faces.json"
    informe.cuenta(rel_ca)
    ids_cara = claves_unicas(caras, rel_ca, informe, "raices")
    conteos["ai_faces"] = len(ids_cara)

    apodos = cargar_json(DATA / "ai" / "nicknames.json", informe)
    rel_ni = "data/ai/nicknames.json"
    informe.cuenta(rel_ni)
    total_grupos = 0
    total_motes = 0
    if isinstance(apodos, dict):
        for seccion in ("ais", "progenitors"):
            bloque = apodos.get(seccion)
            if not isinstance(bloque, dict):
                informe.error(rel_ni, "%s: falta o no es un objeto" % seccion)
                continue
            total_grupos += len(bloque)
            for clave, motes in bloque.items():
                if not isinstance(motes, list) or not motes:
                    informe.error(rel_ni, "%s.%s: debe ser una lista no vacia" % (seccion, clave))
                    continue
                total_motes += len(motes)
                comprobar_duplicados(motes, rel_ni, "%s.%s" % (seccion, clave), informe)
                if seccion == "ais":
                    comprobar_referencia(clave, set(ids_ia), rel_ni, "%s.%s" % (seccion, clave), informe)
                else:
                    progenitores = cargar_json(DATA / "world" / "progenitors.json", informe)
                    ids_progenitor = set(progenitores.keys()) if isinstance(progenitores, dict) else set()
                    comprobar_referencia(
                        clave, ids_progenitor, rel_ni, "%s.%s" % (seccion, clave), informe
                    )
    else:
        informe.error(rel_ni, "raices: se esperaba un objeto")
    conteos["nicknames_grupos"] = total_grupos
    conteos["nicknames_motes"] = total_motes

    _comprobar_retos_ia(ids_ia, informe)

    # Alineacion de IAs entre los tres catalogos.
    conjunto_ia = set(ids_ia)
    for etiqueta, lista in (("ai_faces", ids_cara),):
        if conjunto_ia != set(lista):
            solo_ia = sorted(conjunto_ia - set(lista))
            solo_otr = sorted(set(lista) - conjunto_ia)
            detalle = "las IAs no coinciden con data/ai/personalities.json"
            if solo_ia:
                detalle += "; solo en personalities: %s" % ", ".join(solo_ia)
            if solo_otr:
                detalle += "; solo en %s: %s" % (etiqueta, ", ".join(solo_otr))
            informe.error(rel_ca, detalle)

    return conteos


def _comprobar_piezas_raras(acciones: list[str], informe: Informe) -> None:
    """Piezas raras y con opinion, de conversion/rare_pieces.gd y body/piece_opinions.gd (ADR 0069)."""
    tipos = ("head", "arm", "leg")
    rel = "data/conversion/rare_pieces.json"
    informe.cuenta(rel)
    for nombre, pieza in (cargar_json(DATA / "conversion" / "rare_pieces.json", informe) or {}).items():
        if nombre not in acciones:
            informe.error(rel, "%s: no hay accion con ese id en catalog.json" % nombre)
        if pieza.get("kind") not in tipos:
            informe.error(rel, "%s.kind: '%s' desconocido" % (nombre, pieza.get("kind")))
        # Las de los jefes no se esconden, así que no llevan pista.
        for clave in ("name", "desc", "boss" if "boss" in pieza else "hint"):
            if not pieza.get(clave):
                informe.error(rel, "%s: falta '%s'" % (nombre, clave))
        if not isinstance(pieza.get("effects"), dict) or not isinstance(pieza.get("metal"), bool):
            informe.error(rel, "%s: 'effects' o 'metal' no son validos" % nombre)
    rel = "data/conversion/opinions.json"
    informe.cuenta(rel)
    opiniones = cargar_json(DATA / "conversion" / "opinions.json", informe) or {}
    if set(opiniones) != {"leal", "cobarde", "chivata"}:
        informe.error(rel, "raices: tienen que ser 'leal', 'cobarde' y 'chivata'")
    for nombre, opinion in opiniones.items():
        if opinion.get("kind") not in tipos:
            informe.error(rel, "%s.kind: '%s' desconocido" % (nombre, opinion.get("kind")))
        if not opinion.get("desc") or not opinion.get("lines"):
            informe.error(rel, "%s: falta 'desc' o 'lines'" % nombre)


def validar_conversion(informe: Informe) -> dict[str, Any]:
    """Catalogo de conversion y banco de preguntas."""
    conteos: dict[str, Any] = {}

    catalogo = cargar_json(DATA / "conversion" / "catalog.json", informe)
    rel_ca = "data/conversion/catalog.json"
    informe.cuenta(rel_ca)
    if isinstance(catalogo, dict):
        materiales = claves_unicas(catalogo.get("materials", {}), rel_ca, informe, "materials")
        objetivos = claves_unicas(catalogo.get("objectives", {}), rel_ca, informe, "objectives")
        propiedades = claves_unicas(catalogo.get("properties", {}), rel_ca, informe, "properties")
        acciones = claves_unicas(catalogo.get("actions", {}), rel_ca, informe, "actions")
        conteos["conversion_materials"] = len(materiales)
        conteos["conversion_objectives"] = len(objetivos)
        conteos["conversion_properties"] = len(propiedades)
        conteos["conversion_actions"] = len(acciones)

        _comprobar_piezas_raras(acciones, informe)

        conjunto_propiedades = set(propiedades)
        for material, datos in (catalogo.get("materials") or {}).items():
            if not isinstance(datos, dict):
                informe.error(rel_ca, "materials.%s: no es un objeto" % material)
                continue
            comprobar_lista_de_referencias(
                datos.get("properties", []),
                conjunto_propiedades,
                rel_ca,
                "materials.%s.properties" % material,
                informe,
            )
        conjunto_acciones = set(acciones)
        for objetivo, datos in (catalogo.get("objectives") or {}).items():
            if not isinstance(datos, dict):
                informe.error(rel_ca, "objectives.%s: no es un objeto" % objetivo)
                continue
            comprobar_lista_de_referencias(
                datos.get("actions", []),
                conjunto_acciones,
                rel_ca,
                "objectives.%s.actions" % objetivo,
                informe,
            )
    else:
        informe.error(rel_ca, "raices: se esperaba un objeto")

    preguntas = cargar_json(DATA / "conversion" / "questions.json", informe)
    rel_qu = "data/conversion/questions.json"
    informe.cuenta(rel_qu)
    conteos["questions"] = len(preguntas) if isinstance(preguntas, list) else 0
    if isinstance(preguntas, list):
        textos: list[str] = []
        for indice, pregunta in enumerate(preguntas):
            if not isinstance(pregunta, dict):
                informe.error(rel_qu, "questions[%d]: no es un objeto" % indice)
                continue
            campo = "questions[%d]" % indice
            texto = pregunta.get("text")
            if not isinstance(texto, str) or not texto:
                informe.error(rel_qu, "%s.text: debe ser una cadena no vacia" % campo)
            else:
                textos.append(texto)
            opciones = pregunta.get("options")
            if not isinstance(opciones, list):
                informe.error(rel_qu, "%s.options: falta o no es una lista" % campo)
                continue
            if len(opciones) < 2:
                informe.error(rel_qu, "%s.options: hacen falta al menos 2 opciones" % campo)
            respuesta = pregunta.get("answer")
            if not isinstance(respuesta, int) or isinstance(respuesta, bool):
                informe.error(rel_qu, "%s.answer: debe ser un entero" % campo)
            elif not (0 <= respuesta < len(opciones)):
                informe.error(
                    rel_qu,
                    "%s.answer: %d esta fuera de las opciones (0..%d)" % (campo, respuesta, len(opciones) - 1),
                )
        comprobar_duplicados(textos, rel_qu, "questions.text", informe)
    else:
        informe.error(rel_qu, "raices: se esperaba una lista")

    return conteos


def validar_combat(informe: Informe) -> dict[str, Any]:
    """Armas y catalogo de muertes."""
    conteos: dict[str, Any] = {}
    armas = cargar_json(DATA / "combat" / "weapons.json", informe)
    rel_w = "data/combat/weapons.json"
    informe.cuenta(rel_w)
    if isinstance(armas, dict):
        for seccion in ("player", "enemy"):
            bloque = armas.get(seccion)
            if not isinstance(bloque, dict):
                informe.error(rel_w, "%s: falta o no es un objeto" % seccion)
                conteos["weapons_%s" % seccion] = 0
                continue
            conteos["weapons_%s" % seccion] = len(bloque)
            claves_unicas(bloque, rel_w, informe, seccion)
    else:
        informe.error(rel_w, "raices: se esperaba un objeto")
    return conteos


def _comprobar_retos(caso: dict[str, Any], rel: str, informe: Informe) -> None:
    """Secciones de scenes/zones/zone_challenges.gd (ADR 0054). Solo casos con retos.

    Toda marca que se exige tiene que poder ponerse desde algun sitio del caso:
    si no, el reto o la opcion serian imposibles.
    """
    if "challenges" not in caso:
        return
    obligatorios = {
        "challenges": ("id", "name", "goal", "done", "ai"),
        "objects": ("id", "name", "pos", "sets", "missing", "done"),
        "doors": ("id", "rect", "flag", "name"),
        "noises": ("flag", "at", "radius"),
        "gone": ("actor", "flag"),
    }
    puestas: set[str] = {"paz", "tregua", "guerra"}
    exigidas: list[tuple[str, str]] = []
    for prueba in caso.get("evidence", []):
        puestas.add(str(prueba.get("id")))
    for npc in caso.get("npcs", []):
        for indice, luego in enumerate(npc.get("later", [])):
            campo = "npcs.%s.later[%d]" % (npc.get("id"), indice)
            if luego.get("dialogue") not in caso.get("dialogue", {}):
                informe.error(rel, "%s: '%s' no es un nodo de dialogo" % (campo, luego.get("dialogue")))
            exigidas += [(campo, marca) for marca in luego.get("requires", [])]
    for clave, nodo in caso.get("dialogue", {}).items():
        for indice, opcion in enumerate(nodo.get("options", [])):
            campo = "dialogue.%s.options[%d]" % (clave, indice)
            puestas.update(opcion.get("sets", []))
            exigidas += [(campo, marca) for marca in opcion.get("requires", [])]
    for seccion, claves in obligatorios.items():
        for indice, entrada in enumerate(caso.get(seccion, [])):
            campo = "%s[%d]" % (seccion, indice)
            for clave in claves:
                if clave not in entrada:
                    informe.error(rel, "%s: falta '%s'" % (campo, clave))
            if seccion == "objects":
                puestas.update(entrada.get("sets", []))
                exigidas += [(campo, marca) for marca in entrada.get("requires", [])]
            elif seccion == "gone":
                puestas.add(str(entrada.get("flag")))
            elif seccion == "challenges":
                objetivo = entrada.get("goal", {})
                if not objetivo.get("flags") and "area" not in objetivo:
                    informe.error(rel, "%s.goal: necesita flags o area" % campo)
                exigidas += [(campo, marca) for marca in objetivo.get("flags", [])]
            else:
                exigidas.append((campo, str(entrada.get("flag"))))
    for campo, marca in exigidas:
        if marca not in puestas:
            informe.error(rel, "%s: nada del caso pone la marca '%s'" % (campo, marca))


def _comprobar_misiones_cortas(caso: dict[str, Any], rel: str, informe: Informe) -> None:
    """Misiones cortas de la zona (ADR 0111), sumadas a su caso como hace CaseFile."""
    ruta = DATA / "short_missions" / (Path(rel).stem.removeprefix("case_") + ".json")
    if not ruta.exists():
        return
    rel = "data/short_missions/" + ruta.name
    informe.cuenta(rel)
    misiones = cargar_json(ruta, informe) or {}
    junto = dict(caso)
    for clave, valor in misiones.items():
        base = junto.get(clave, {} if isinstance(valor, dict) else [])
        repes = set(base) & set(valor) if isinstance(valor, dict) else {
            e.get("id") for e in base if isinstance(e, dict)} & {e.get("id") for e in valor}
        if repes:
            informe.error(rel, "%s: repite del caso %s" % (clave, sorted(map(str, repes))))
        junto[clave] = {**base, **valor} if isinstance(valor, dict) else [*base, *valor]
    _comprobar_retos(junto, rel, informe)
    if len(misiones.get("enclosures", [])) != 2:
        informe.error(rel, "enclosures: cada zona lleva dos misiones cortas")
    condiciones = {"night", "day", "crouch", "still", "spare"}
    finales: dict[str, int] = {}
    entradas = [("objects.%s" % o["id"], o) for o in misiones.get("objects", [])]
    for clave, nodo in misiones.get("dialogue", {}).items():
        if nodo.get("speaker") not in {n["id"] for n in misiones.get("npcs", [])}:
            informe.error(rel, "dialogue.%s: '%s' no es un personaje de la mision" % (clave, nodo.get("speaker")))
        for opcion in nodo.get("options", []):
            if opcion.get("next") and opcion["next"] not in misiones["dialogue"]:
                informe.error(rel, "dialogue.%s: '%s' no existe" % (clave, opcion["next"]))
            entradas.append(("dialogue.%s" % clave, opcion))
            if "ending" in opcion:
                quien = opcion["ending"]["mission"]
                finales[quien] = finales.get(quien, 0) + 1
    for campo, entrada in entradas:
        for cosa in entrada.get("when", []):
            if cosa not in condiciones and not cosa.startswith("piece:"):
                informe.error(rel, "%s.when: condicion desconocida '%s'" % (campo, cosa))
    for recinto in misiones.get("enclosures", []):
        if finales.get(recinto["id"].removeprefix("m_"), finales.get(recinto["id"], 0)) != 2:
            informe.error(rel, "%s: necesita dos finales" % recinto["id"])


def validar_investigacion(informe: Informe) -> dict[str, Any]:
    """Casos de investigacion: npcs, pruebas, ambiente y dialogos.

    El contrato es el que comprueba investigation/investigation_director.gd:
    cada npc apunta a un nodo de dialogo, cada nodo lo pronuncia un npc y
    cada opcion apunta a otro nodo existente o a "" para cerrar.
    """
    conteos: dict[str, Any] = {}
    directorio = DATA / "investigation"
    for ruta in sorted(directorio.glob("*.json")):
        rel = ruta.relative_to(RAIZ).as_posix()
        caso = cargar_json(ruta, informe)
        informe.cuenta(rel)
        if not isinstance(caso, dict):
            informe.error(rel, "raices: se esperaba un objeto")
            continue

        npcs = caso.get("npcs")
        ids_npc: list[str] = []
        if isinstance(npcs, list):
            ids_npc = ids_unicos(npcs, "id", rel, informe, "npcs")
            for indice, npc in enumerate(npcs):
                if not isinstance(npc, dict):
                    continue
                campo = "npcs[%d]" % indice
                for clave in ("name", "race", "pos", "dialogue"):
                    if clave not in npc:
                        informe.error(rel, "%s: falta '%s'" % (campo, clave))
                # La raza puede no estar en el catalogo (p.ej. 'maquina'): el juego
                # usa un color por defecto, asi que basta con que sea una cadena.
                raza = npc.get("race")
                if not isinstance(raza, str) or not raza:
                    informe.error(rel, "%s.race: debe ser una cadena no vacia" % campo)
                posicion = npc.get("pos")
                if posicion is not None and (
                    not isinstance(posicion, list)
                    or len(posicion) != 2
                    or not all(isinstance(v, (int, float)) for v in posicion)
                ):
                    informe.error(rel, "%s.pos: se esperaba [x, y] numerico" % campo)
        else:
            informe.error(rel, "npcs: falta o no es una lista")

        pruebas = caso.get("evidence")
        if isinstance(pruebas, list):
            ids_unicos(pruebas, "id", rel, informe, "evidence")
            for indice, prueba in enumerate(pruebas):
                if not isinstance(prueba, dict):
                    continue
                campo = "evidence[%d]" % indice
                for clave in ("name", "pos", "text", "observation"):
                    if clave not in prueba:
                        informe.error(rel, "%s: falta '%s'" % (campo, clave))
        else:
            informe.error(rel, "evidence: falta o no es una lista")

        dialogos = caso.get("dialogue")
        if not isinstance(dialogos, dict):
            informe.error(rel, "dialogue: falta o no es un objeto")
            dialogos = {}
        for clave, nodo in dialogos.items():
            campo = "dialogue.%s" % clave
            if not isinstance(nodo, dict):
                informe.error(rel, "%s: no es un objeto" % campo)
                continue
            hablante = nodo.get("speaker")
            if not isinstance(hablante, str):
                informe.error(rel, "%s.speaker: debe ser una cadena" % campo)
            elif hablante not in ids_npc:
                informe.error(rel, "%s.speaker: '%s' no es un npc del caso" % (campo, hablante))
            if not isinstance(nodo.get("text"), str) or not nodo.get("text"):
                informe.error(rel, "%s.text: debe ser una cadena no vacia" % campo)
            opciones = nodo.get("options")
            if not isinstance(opciones, list):
                informe.error(rel, "%s.options: falta o no es una lista" % campo)
                continue
            for indice, opcion in enumerate(opciones):
                if not isinstance(opcion, dict):
                    informe.error(rel, "%s.options[%d]: no es un objeto" % (campo, indice))
                    continue
                sub = "%s.options[%d]" % (campo, indice)
                if not isinstance(opcion.get("text"), str) or not opcion.get("text"):
                    informe.error(rel, "%s.text: debe ser una cadena no vacia" % sub)
                destino = opcion.get("next")
                if not isinstance(destino, str):
                    informe.error(rel, "%s.next: debe ser una cadena" % sub)
                elif destino and destino not in dialogos:
                    informe.error(rel, "%s.next: '%s' no es un nodo de dialogo" % (sub, destino))
                for clave in ("requires", "forbids", "sets"):
                    if clave in opcion and not isinstance(opcion[clave], list):
                        informe.error(rel, "%s.%s: se esperaba una lista" % (sub, clave))

        for indice, npc in enumerate(npcs if isinstance(npcs, list) else []):
            if not isinstance(npc, dict):
                continue
            entrada = npc.get("dialogue")
            if isinstance(entrada, str) and entrada and entrada not in dialogos:
                informe.error(
                    rel, "npcs[%d].dialogue: '%s' no es un nodo de dialogo" % (indice, entrada)
                )

        ambiente = caso.get("ambient")
        if isinstance(ambiente, list):
            for indice, amb in enumerate(ambiente):
                if not isinstance(amb, dict):
                    informe.error(rel, "ambient[%d]: no es un objeto" % indice)
                    continue
                campo = "ambient[%d]" % indice
                comprobar_lista_de_referencias(
                    amb.get("npcs", []), set(ids_npc), rel, "%s.npcs" % campo, informe
                )
                lineas = amb.get("lines")
                if not isinstance(lineas, list):
                    informe.error(rel, "%s.lines: falta o no es una lista" % campo)
                    continue
                for indice_linea, linea in enumerate(lineas):
                    if not isinstance(linea, list) or len(linea) < 2:
                        informe.error(
                            rel,
                            "%s.lines[%d]: se esperaba [hablante, texto]" % (campo, indice_linea),
                        )
                        continue
                    hablante = linea[0]
                    if hablante not in set(ids_npc):
                        informe.error(
                            rel,
                            "%s.lines[%d]: '%s' no es un npc del caso" % (campo, indice_linea, hablante),
                        )
        else:
            informe.error(rel, "ambient: falta o no es una lista")

        _comprobar_retos(caso, rel, informe)
        _comprobar_misiones_cortas(caso, rel, informe)

        conteos[ruta.stem] = {
            "npcs": len(npcs) if isinstance(npcs, list) else 0,
            "evidence": len(pruebas) if isinstance(pruebas, list) else 0,
            "ambient": len(ambiente) if isinstance(ambiente, list) else 0,
            "dialogue": len(dialogos) if isinstance(dialogos, dict) else 0,
        }
    return conteos


def validar_arte(informe: Informe) -> dict[str, Any]:
    """Atlas de piezas, animaciones enemigas y vista del protagonista."""
    conteos: dict[str, Any] = {}

    atlas = cargar_json(DATA / "art" / "atlas_piezas.json", informe)
    rel_at = "data/art/atlas_piezas.json"
    informe.cuenta(rel_at)
    claves_atlas = claves_unicas(atlas, rel_at, informe, "raices")
    conteos["atlas_piezas"] = len(claves_atlas)

    # El atlas debe cubrir las piezas de los rigs y solo las piezas de los rigs.
    directorio_rig = RAIZ / "art" / "shared" / "rig"
    piezas_rig: set[str] = set()
    if directorio_rig.is_dir():
        for sub in sorted(directorio_rig.iterdir()):
            if not sub.is_dir():
                continue
            for svg in sorted(sub.glob("*.svg")):
                piezas_rig.add("%s/%s" % (sub.name, svg.stem))
    else:
        informe.error(rel_at, "no existe el directorio de rigs 'art/shared/rig'")

    for clave in piezas_rig:
        if clave not in claves_atlas:
            informe.error(rel_at, "falta la pieza del rig '%s'" % clave)
    for clave in claves_atlas:
        if clave not in piezas_rig and "/" in clave:
            informe.error(rel_at, "la pieza '%s' no corresponde a ningún rig" % clave)

    # Fotogramas por acción (P-25): claves sin '/' para no confundirlas con piezas de rig.
    fotogramas = cargar_json(DATA / "art" / "action_frames.json", informe)
    rel_fr = "data/art/action_frames.json"
    informe.cuenta(rel_fr)
    acciones = fotogramas.get("acciones") if isinstance(fotogramas, dict) else None
    if not isinstance(acciones, dict):
        informe.error(rel_fr, "acciones: falta o no es un objeto")
    else:
        conteos["action_frames"] = len(acciones)
        for accion, bloque in acciones.items():
            if not isinstance(bloque, dict):
                informe.error(rel_fr, "%s: no es un objeto" % accion)
                continue
            claves = bloque.get("frames")
            rig_only = bloque.get("rig_only") is True
            if not isinstance(claves, list) or (not claves and not rig_only):
                informe.error(rel_fr, "%s.frames: falta o está vacío" % accion)
                continue
            if rig_only and claves:
                informe.error(rel_fr, "%s: rig_only no puede declarar fotogramas" % accion)
            fps = bloque.get("fps")
            if not isinstance(fps, (int, float)) or fps <= 0:
                informe.error(rel_fr, "%s.fps: debe ser un número positivo" % accion)
            for campo in ("duration", "priority"):
                if campo in bloque and not isinstance(bloque[campo], (int, float)):
                    informe.error(rel_fr, "%s.%s: debe ser un número" % (accion, campo))
            for clave in claves:
                if "/" in str(clave):
                    informe.error(rel_fr, "%s: '%s' no puede llevar '/'" % (accion, clave))
                elif clave not in claves_atlas:
                    informe.error(rel_fr, "%s: '%s' no está en el atlas" % (accion, clave))

    animaciones = cargar_json(DATA / "art" / "enemy_animations.json", informe)
    rel_en = "data/art/enemy_animations.json"
    informe.cuenta(rel_en)
    conteos["enemy_animations"] = len(claves_unicas(animaciones, rel_en, informe, "raices"))

    protagonista = cargar_json(DATA / "art" / "protagonista.json", informe)
    rel_pr = "data/art/protagonista.json"
    informe.cuenta(rel_pr)
    if isinstance(protagonista, dict):
        vistas = protagonista.get("views")
        variantes = protagonista.get("variants")
        if not isinstance(vistas, dict):
            informe.error(rel_pr, "views: falta o no es un objeto")
            conteos["protagonista_vistas"] = 0
        else:
            conteos["protagonista_vistas"] = len(vistas)
        if not isinstance(variantes, dict):
            informe.error(rel_pr, "variants: falta o no es un objeto")
            conteos["protagonista_variantes"] = 0
        else:
            conteos["protagonista_variantes"] = len(variantes)
            for nombre, lista in variantes.items():
                if not isinstance(lista, list):
                    informe.error(rel_pr, "variants.%s: se esperaba una lista" % nombre)
    else:
        informe.error(rel_pr, "raices: se esperaba un objeto")

    return conteos


## Vistas que GuardVisual espera para cada progenitor (ADR de la fase post-beta).
VISTAS_PROGENITOR: tuple[str, ...] = ("", "_se", "_e", "_ne", "_n")
## Nodos que todo árbol debe tener para saludo + versión + respuesta al insulto.
NODOS_PROGENITOR: tuple[str, ...] = ("root", "version", "insultado", "regalo", "calma")
## Acciones que LiveDialogue entiende en los diálogos de progenitor.
ACCIONES_PROGENITOR: tuple[str, ...] = (
    "gift_piece", "hit", "provoke_battle", "praise", "insult", "contestador_bobina",
)


def validar_dialogos_progenitores(informe: Informe) -> dict[str, Any]:
    """Diálogos y cinco vistas de arte de los 15 progenitores (fase post-beta)."""
    conteos: dict[str, Any] = {}
    rel = "data/conversation/progenitors.json"
    dialogos = cargar_json(DATA / "conversation" / "progenitors.json", informe)
    informe.cuenta(rel)
    ids = claves_unicas(dialogos, rel, informe, "raices")
    conteos["progenitor_dialogues"] = len(ids)

    # Los árboles deben cubrir exactamente el catálogo de progenitores del mundo.
    progenitores = cargar_json(DATA / "world" / "progenitors.json", informe)
    ids_mundo = set(progenitores) if isinstance(progenitores, dict) else set()
    for pid in sorted(ids_mundo - set(ids)):
        informe.error(rel, "falta el árbol de diálogo de '%s'" % pid)
    for pid in sorted(set(ids) - ids_mundo):
        informe.error(rel, "el árbol '%s' no corresponde a ningún progenitor" % pid)

    if isinstance(dialogos, dict):
        for pid, datos in dialogos.items():
            campo = "dialogos.%s" % pid
            if not isinstance(datos, dict):
                informe.error(rel, "%s: no es un objeto" % campo)
                continue
            # El Contestador es un objeto, no una criatura: su especie es vacía.
            if not isinstance(datos.get("species"), str):
                informe.error(rel, "%s.species: debe ser una cadena" % campo)
            # Mortalidad aprobada: todo progenitor debe tener consecuencia de muerte.
            muerte = datos.get("death")
            if not isinstance(muerte, str) or not muerte.strip():
                informe.error(rel, "%s.death: falta la consecuencia de su muerte" % campo)
            nodos = datos.get("nodes")
            if not isinstance(nodos, dict):
                informe.error(rel, "%s.nodes: falta o no es un objeto" % campo)
                continue
            for obligatorio in NODOS_PROGENITOR:
                if obligatorio not in nodos:
                    informe.error(rel, "%s.nodes: falta el nodo '%s'" % (campo, obligatorio))
            if pid != "contestador" and "pista" not in nodos:
                informe.error(rel, "%s.nodes: falta la pista" % campo)
            for nid, nodo in nodos.items():
                ncampo = "%s.nodes.%s" % (campo, nid)
                if not isinstance(nodo, dict):
                    informe.error(rel, "%s: no es un objeto" % ncampo)
                    continue
                texto = nodo.get("text")
                if not isinstance(texto, str) or not texto.strip():
                    informe.error(rel, "%s.text: falta texto" % ncampo)
                opciones = nodo.get("options")
                # Un nodo sin opciones es un final: el juego añade cómo seguir (ADR 0090).
                if not isinstance(opciones, list) or (nid == "root" and not opciones):
                    informe.error(rel, "%s.options: falta o está vacío" % ncampo)
                    continue
                for indice, opcion in enumerate(opciones):
                    ocampo = "%s.options[%d]" % (ncampo, indice)
                    if not isinstance(opcion, dict):
                        informe.error(rel, "%s: no es un objeto" % ocampo)
                        continue
                    etiqueta = opcion.get("label")
                    if not isinstance(etiqueta, str) or not etiqueta.strip():
                        informe.error(rel, "%s.label: falta etiqueta" % ocampo)
                    siguiente = opcion.get("next")
                    if not isinstance(siguiente, str):
                        informe.error(rel, "%s.next: debe ser una cadena" % ocampo)
                    elif siguiente and siguiente not in nodos:
                        informe.error(rel, "%s.next: el nodo '%s' no existe" % (
                            ocampo, siguiente
                        ))
                    accion = opcion.get("action")
                    if accion is not None and accion not in ACCIONES_PROGENITOR:
                        informe.error(rel, "%s.action: acción desconocida '%s'" % (
                            ocampo, accion
                        ))

    # Las cinco vistas declaradas deben existir y la ruta de arte cuadrar con el id.
    directorio_arte = RAIZ / "art" / "shared" / "progenitores"
    rel_arte = "art/shared/progenitores"
    informe.cuenta(rel_arte)
    total_vistas = 0
    if isinstance(progenitores, dict):
        for pid, datos in progenitores.items():
            arte = datos.get("art") if isinstance(datos, dict) else None
            esperado = "progenitores/%s" % pid
            if arte != esperado:
                informe.error(
                    "data/world/progenitors.json",
                    "%s.art: se esperaba '%s', hay '%s'" % (pid, esperado, arte),
                )
            for sufijo in VISTAS_PROGENITOR:
                nombre = "%s%s.svg" % (pid, sufijo)
                if (directorio_arte / nombre).is_file():
                    total_vistas += 1
                else:
                    informe.error(rel_arte, "falta '%s'" % nombre)
    conteos["progenitor_art_views"] = total_vistas

    return conteos


def validar_voces(voces: dict[str, Any], informe: Informe) -> int:
    """Cada acento tiene sus susurros, y cada IA y el protagonista, su voz normal (ADR 0088)."""
    rel = "data/audio/library.json"
    acentos = voces.get("whispers", [])
    ias = (cargar_json(DATA / "ai" / "personalities.json", informe) or {}).get("ais", {})
    if set(voces.get("normal", {})) != set(ias) | {"protagonista"}:
        informe.error(rel, "voices.normal: no coincide con las IAs y el protagonista")
    tomas = [(a, "susurro", voces.get("whisper_takes", 0)) for a in acentos]
    tomas += [(a, "voz", voces.get("normal_takes", 0)) for a in voces.get("normal", {}).values()]
    for acento, tipo, cuantas in tomas:
        for toma in range(cuantas):
            nombre = "%s_%s_%d.ogg" % (acento, tipo, toma)
            comprobar_fichero_existe(RAIZ / "audio" / "voices" / nombre, rel, "voices", informe)
    return len(acentos)


def validar_audio(informe: Informe) -> dict[str, Any]:
    """Banco de musica y voces."""
    conteos: dict[str, Any] = {}
    biblioteca = cargar_json(DATA / "audio" / "library.json", informe)
    rel_li = "data/audio/library.json"
    informe.cuenta(rel_li)
    if isinstance(biblioteca, dict):
        pistas = biblioteca.get("tracks")
        voces = biblioteca.get("voices")
        conteos["library_pistas"] = len(pistas) if isinstance(pistas, list) else 0
        conteos["library_voces"] = validar_voces(voces, informe) if isinstance(voces, dict) else 0
        if isinstance(pistas, list):
            for indice, pista in enumerate(pistas):
                if not isinstance(pista, dict):
                    informe.error(rel_li, "tracks[%d]: no es un objeto" % indice)
                    continue
                archivo = pista.get("file")
                if not isinstance(archivo, str) or not archivo:
                    informe.error(rel_li, "tracks[%d].file: falta o vacio" % indice)
                elif archivo.startswith("res://"):
                    comprobar_fichero_existe(
                        RAIZ / archivo[len("res://"):], rel_li, "tracks[%d].file" % indice, informe
                    )
            archivos = [p.get("file") for p in pistas if isinstance(p, dict)]
            comprobar_duplicados(
                [a for a in archivos if isinstance(a, str)], rel_li, "tracks.file", informe
            )
    else:
        informe.error(rel_li, "raices: se esperaba un objeto")
    return conteos


def validar_comentarios(informe: Informe) -> dict[str, Any]:
    """Comentarios del protagonista."""
    conteos: dict[str, Any] = {}
    comentarios = cargar_json(DATA / "protagonist" / "comments.json", informe)
    rel_co = "data/protagonist/comments.json"
    informe.cuenta(rel_co)
    if isinstance(comentarios, dict):
        conteos["comments_grupos"] = len(comentarios)
        for clave, valor in comentarios.items():
            if not isinstance(valor, list):
                informe.error(rel_co, "%s: se esperaba una lista" % clave)
                continue
            comprobar_duplicados(valor, rel_co, clave, informe)
    else:
        informe.error(rel_co, "raices: se esperaba un objeto")
    return conteos


def validar_i18n(informe: Informe) -> dict[str, Any]:
    """Tabla de textos en español."""
    conteos: dict[str, Any] = {}
    ruta = DATA / "i18n" / "textos.csv"
    rel = ruta.relative_to(RAIZ).as_posix()
    informe.cuenta(rel)
    if not ruta.is_file():
        informe.error(rel, "no existe el archivo")
        return conteos
    try:
        texto = ruta.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError) as exc:
        informe.error(rel, "no se puede leer como UTF-8: %s" % exc)
        return conteos
    lineas = [linea for linea in texto.splitlines() if linea.strip()]
    if not lineas:
        informe.error(rel, "el archivo esta vacio")
        return conteos
    if lineas[0].strip() != "keys,es":
        informe.error(rel, "la cabecera debe ser 'keys,es' (es '%s')" % lineas[0].strip())
    entradas = lineas[1:]
    conteos["textos"] = len(entradas)
    claves: list[str] = []
    for indice, linea in enumerate(entradas):
        partes = linea.split(",")
        if len(partes) < 2:
            informe.error(rel, "línea %d: faltan columnas" % (indice + 2))
            continue
        claves.append(partes[0].strip())
    comprobar_duplicados(claves, rel, "keys", informe)
    return conteos


def validar_controles(informe: Informe) -> None:
    """Controles de la interfaz."""
    ruta = DATA / "ui" / "controls.json"
    rel = ruta.relative_to(RAIZ).as_posix()
    controles = cargar_json(ruta, informe)
    informe.cuenta(rel)
    if not isinstance(controles, dict):
        informe.error(rel, "raices: se esperaba un objeto")
        return
    for seccion in ("compact", "keyboard", "mouse", "notes"):
        if not isinstance(controles.get(seccion), list):
            informe.error(rel, "%s: falta o no es una lista" % seccion)


def validar_creditos(informe: Informe) -> None:
    """Créditos: cada obra ajena lleva título, autores y enlace, como pide CC BY."""
    ruta = DATA / "ui" / "credits.json"
    rel = ruta.relative_to(RAIZ).as_posix()
    creditos = cargar_json(ruta, informe)
    informe.cuenta(rel)
    if not isinstance(creditos, dict) or not isinstance(creditos.get("sections"), list):
        informe.error(rel, "sections: falta o no es una lista")
        return
    for seccion in creditos["sections"]:
        for obra in seccion.get("works", []):
            for campo in ("use", "title", "authors", "url"):
                if not obra.get(campo):
                    informe.error(rel, "%s: falta %s" % (obra.get("title", "obra"), campo))


def validar_formato(informe: Informe) -> None:
    """UTF-8 sin BOM y finales de linea LF en todos los JSON de data/."""
    for ruta in sorted(DATA.rglob("*.json")):
        rel = ruta.relative_to(RAIZ).as_posix()
        informe.cuenta(rel)
        bytes_leidos = ruta.read_bytes()
        if bytes_leidos.startswith(b"\xef\xbb\xbf"):
            informe.error(rel, "el archivo tiene BOM UTF-8")
        if b"\r\n" in bytes_leidos:
            informe.error(rel, "el archivo tiene finales de linea CRLF (deben ser LF)")
        if b"\r" in bytes_leidos.replace(b"\r\n", b""):
            informe.error(rel, "el archivo tiene finales de linea CR (deben ser LF)")
        try:
            bytes_leidos.decode("utf-8")
        except UnicodeDecodeError as exc:
            informe.error(rel, "no es UTF-8 valido: %s" % exc)


# ---------------------------------------------------------------------------
# Referencia de conteos
# ---------------------------------------------------------------------------


def construir_conteos() -> dict[str, Any]:
    """Calcula los conteos actuales de cada archivo de datos."""
    informe = Informe()
    conteos: dict[str, Any] = {}
    conteos.update(validar_mundo(informe))
    conteos.update(validar_zonas(informe) or {})
    conteos.update(validar_ia(informe))
    conteos.update(validar_conversion(informe))
    conteos.update(validar_combat(informe))
    conteos.update(validar_investigacion(informe))
    conteos.update(validar_arte(informe))
    conteos.update(validar_dialogos_progenitores(informe))
    conteos.update(validar_audio(informe))
    conteos.update(validar_comentarios(informe))
    conteos.update(validar_i18n(informe))
    conteos["zones"] = len(list((DATA / "zones").glob("*.json"))) if (DATA / "zones").is_dir() else 0
    return conteos


def comparar_conteos(
    conteos: dict[str, Any], referencia: dict[str, Any], informe: Informe, estricto: bool
) -> None:
    """Compara los conteos actuales con la referencia guardada."""
    claves = sorted(set(conteos) | set(referencia))
    for clave in claves:
        actual = conteos.get(clave)
        esperado = referencia.get(clave)
        if esperado is None:
            mensaje = "no hay en la referencia (valor actual %s)" % json.dumps(actual, ensure_ascii=False)
            if estricto:
                informe.error("tools/referencia_datos.json", "%s: %s" % (clave, mensaje))
            else:
                informe.aviso("tools/referencia_datos.json", "%s: %s" % (clave, mensaje))
            continue
        if actual != esperado:
            mensaje = "conteo %s, se esperaba %s" % (
                json.dumps(actual, ensure_ascii=False),
                json.dumps(esperado, ensure_ascii=False),
            )
            if estricto:
                informe.error("tools/referencia_datos.json", "%s: %s" % (clave, mensaje))
            else:
                informe.aviso("tools/referencia_datos.json", "%s: %s" % (clave, mensaje))


def actualizar_referencia(conteos: dict[str, Any]) -> None:
    REFERENCIA.parent.mkdir(parents=True, exist_ok=True)
    REFERENCIA.write_text(
        json.dumps(conteos, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
        encoding="utf-8",
        newline="\n",
    )


# ---------------------------------------------------------------------------
# Principal
# ---------------------------------------------------------------------------


def main(argv: list[str]) -> int:
    analizador = argparse.ArgumentParser(
        description="Valida los datos del juego Bug de Familia (sin modificar data/)."
    )
    analizador.add_argument(
        "--actualizar",
        action="store_true",
        help="reescribe tools/referencia_datos.json con los conteos actuales",
    )
    analizador.add_argument(
        "--estricto",
        action="store_true",
        help="los conteos que no cuadran con la referencia tambien son errores",
    )
    argumentos = analizador.parse_args(argv)

    if not DATA.is_dir():
        print("ERROR data no existe el directorio 'data/'", file=sys.stderr)
        return 1

    informe = Informe()

    conteos: dict[str, Any] = {}
    conteos.update(validar_mundo(informe))
    validar_zonas(informe)
    conteos.update(validar_ia(informe))
    conteos.update(validar_conversion(informe))
    conteos.update(validar_combat(informe))
    conteos.update(validar_investigacion(informe))
    conteos.update(validar_arte(informe))
    conteos.update(validar_dialogos_progenitores(informe))
    conteos.update(validar_audio(informe))
    conteos.update(validar_comentarios(informe))
    conteos.update(validar_i18n(informe))
    validar_controles(informe)
    validar_creditos(informe)
    conteos["zones"] = len(list((DATA / "zones").glob("*.json"))) if (DATA / "zones").is_dir() else 0
    validar_formato(informe)

    if argumentos.actualizar:
        actualizar_referencia(conteos)
        print("Referencia actualizada: %s" % REFERENCIA.relative_to(RAIZ).as_posix())

    if REFERENCIA.is_file():
        try:
            referencia = json.loads(REFERENCIA.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError, json.JSONDecodeError) as exc:
            informe.error(
                REFERENCIA.relative_to(RAIZ).as_posix(), "no se puede leer la referencia: %s" % exc
            )
            referencia = {}
        if isinstance(referencia, dict):
            comparar_conteos(conteos, referencia, informe, argumentos.estricto)
        else:
            informe.error(
                REFERENCIA.relative_to(RAIZ).as_posix(), "la referencia debe ser un objeto JSON"
            )
    elif argumentos.estricto:
        informe.error(
            REFERENCIA.relative_to(RAIZ).as_posix(),
            "no existe la referencia; ejecuta el script con --actualizar",
        )

    for aviso in informe.avisos:
        print(aviso)
    for error in informe.errores:
        print(error)

    total_errores = len(informe.errores)
    if total_errores:
        print(
            "FALLO: %d errores (%d comprobaciones, %d archivos)"
            % (total_errores, informe.comprobaciones, len(informe.archivos))
        )
        return 1
    print("OK: %d comprobaciones, %d archivos" % (informe.comprobaciones, len(informe.archivos)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
