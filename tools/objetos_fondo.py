"""Reparte por cada zona sus objetos de fondo, en rincones que cuentan algo (ADR 0116).

Uso: python tools/objetos_fondo.py [zona ...]

Cada rincón es un grupo de objetos y se repite tantas veces como diga la zona. Se colocan en suelo
libre y alcanzable, lejos de todo lo demás, y sin mover nada de lo que ya hay. Se puede repetir:
quita lo que puso la vez anterior. `planos_zona.py` lo llama al final, así que rehacer un plano
no los pierde. Los dibujos salen de `tools/art/objetos_fondo_gen.py`.
"""

import json
import math
import pathlib
import sys

import planos_zona

ROOT = pathlib.Path(__file__).resolve().parents[1]
PREFIX = "fondo_"
GAP = 60  # Hueco entre el borde de un rincón y cualquier cosa que ya estuviera.
BETWEEN = (700, 520, 380, 260)  # Entre rincones: se prueba de más a menos.

# En qué se convierte cada objeto y lo que ocupa a cada lado.
MATERIAL = {
    "madera_cuantica": ["reloj_pie", "escalera_biblioteca", "atril", "senal_confusa", "trineo", "colmena_pie", "banco_trabajo",
                        "palet", "mesa_domino", "cesta_fruta", "barricada", "ataud_robot"],
    "nanoacero": ["fila_sillas", "carrito_libros", "bici_rota", "silla_dentista", "coche_prensado", "carretilla", "carrito_compra",
                  "caja_fuerte", "bolas_petanca", "maquina_coser"],
    "aleacion_magnetica": ["semaforo", "barrera", "diapason", "gong", "grua_iman", "bobina_cable", "balanza"],
    "bioceramica": ["megafono_seta", "seta_farol", "cairn", "costillar", "muneco_nieve", "vaso_dentadura", "tarro_miel", "corona_flores"],
    "fibra_fotonica": ["dispensador_turnos", "bocina", "gramofono", "banderin_cumbre", "conos", "maletas"],
    "gel_memoria": ["pila_carpetas", "urna", "barco_papel", "grulla_papel", "torre_servidores", "buzon"],
    "cristal_plasma": ["farol", "tanque_probeta", "enchufe_gigante", "cepillo_gigante"],
    "antimateria": ["bidones", "garita"],
}
MATERIAL_OF = {name: material for material, names in MATERIAL.items() for name in names}

# Zona: [(veces, [(objeto, dx, dy), ...]), ...]
CORNERS = {
    # Aquí se espera sin saber a qué.
    "antecamara": [
        (3, [("fila_sillas", 0, 0), ("dispensador_turnos", 62, 8)]),
        (3, [("reloj_pie", 0, 0), ("maletas", 48, 14)]),
        (2, [("reloj_pie", -40, 0), ("reloj_pie", 0, 10), ("reloj_pie", 40, 0)]),
        (2, [("pila_carpetas", 0, 0), ("fila_sillas", 60, 12)]),
    ],
    # Se archivan esquinas, y no caben.
    "archivo": [
        (4, [("escalera_biblioteca", 0, 0), ("pila_carpetas", 52, 10)]),
        (3, [("carrito_libros", 0, 0), ("pila_carpetas", 54, -6), ("pila_carpetas", 74, 18)]),
        (2, [("dispensador_turnos", 0, 0), ("fila_sillas", 60, -4)]),
        (2, [("grulla_papel", 0, 0), ("carrito_libros", 62, 6)]),
    ],
    # Se vota todo, también si se vota.
    "asamblea": [
        (3, [("atril", 0, 0), ("megafono_seta", 52, 8)]),
        (3, [("urna", 0, 0), ("urna", 46, 6), ("pila_carpetas", 90, -4)]),
        (2, [("atril", 0, 0), ("fila_sillas", -10, 50), ("fila_sillas", 60, 50)]),
        (3, [("seta_farol", 0, 0), ("megafono_seta", 54, 10)]),
    ],
    # El camino corto que nunca lo es.
    "atajo": [
        (4, [("senal_confusa", 0, 0), ("maletas", 48, 12)]),
        (3, [("seta_farol", 0, 0), ("seta_farol", 50, 12)]),
        (2, [("bici_rota", 0, 0), ("cairn", 62, 4)]),
        (2, [("senal_confusa", -30, 0), ("senal_confusa", 34, 8)]),
    ],
    # Todo suena, y vuelve.
    "camara": [
        (3, [("gong", 0, 0), ("gramofono", 62, 12)]),
        (3, [("diapason", 0, 0), ("diapason", 48, 10)]),
        (3, [("gramofono", 0, 0), ("fila_sillas", 60, 10)]),
        (2, [("bocina", 0, 0), ("diapason", 54, 6)]),
    ],
    # La boca más grande del mundo, sin cita previa.
    "camino": [
        (3, [("silla_dentista", 0, 0), ("vaso_dentadura", 46, 12)]),
        (3, [("cepillo_gigante", 0, 0), ("vaso_dentadura", 42, 8)]),
        (2, [("fila_sillas", 0, 0), ("dispensador_turnos", 60, 6)]),
        (2, [("cepillo_gigante", 0, 0), ("caja_fuerte", 50, 10)]),
    ],
    # Se grita y contesta otro.
    "canon": [
        (4, [("bocina", 0, 0), ("cairn", 54, 10)]),
        (3, [("costillar", 0, 0), ("cairn", 66, 12)]),
        (2, [("bocina", -26, 0), ("bocina", 30, 8)]),
        (2, [("cairn", 0, 0), ("maletas", 50, 6)]),
        (2, [("gramofono", 0, 0), ("bocina", 56, 4)]),
    ],
    # Robots que no están seguros de estar muertos.
    "cementerio": [
        (4, [("ataud_robot", 0, 0), ("corona_flores", 60, 8)]),
        (4, [("farol", 0, 0), ("corona_flores", 44, 10)]),
        (2, [("ataud_robot", 0, 0), ("ataud_robot", 14, 48), ("farol", 72, 30)]),
        (2, [("corona_flores", 0, 0), ("coche_prensado", 58, 6)]),
        (2, [("fila_sillas", 0, 0), ("farol", 54, -6)]),
    ],
    # Miel con opinión.
    "colmena": [
        (4, [("colmena_pie", 0, 0), ("tarro_miel", 50, 12)]),
        (3, [("tarro_miel", 0, 0), ("tarro_miel", 42, 8), ("seta_farol", 86, -4)]),
        (2, [("colmena_pie", -26, 0), ("colmena_pie", 30, 10)]),
        (2, [("megafono_seta", 0, 0), ("colmena_pie", 54, 4)]),
        (2, [("tarro_miel", 0, 0), ("carretilla", 46, 6)]),
    ],
    # Lo más alto que ha llegado un papel.
    "cumbre": [
        (3, [("banderin_cumbre", 0, 0), ("trineo", 60, 12)]),
        (3, [("muneco_nieve", 0, 0), ("grulla_papel", 58, 8)]),
        (3, [("grulla_papel", 0, 0), ("grulla_papel", 60, 14)]),
        (2, [("cairn", 0, 0), ("banderin_cumbre", 50, 4)]),
    ],
    # Lo que otros tiraron, aplastado.
    "desguace": [
        (4, [("coche_prensado", 0, 0), ("bidones", 60, 12)]),
        (3, [("grua_iman", 0, 0), ("coche_prensado", 66, 14)]),
        (3, [("bidones", 0, 0), ("bobina_cable", 58, 8)]),
        (2, [("coche_prensado", -28, 0), ("coche_prensado", 34, 10), ("bici_rota", 6, 48)]),
    ],
    # Dos bandos, una calle y una partida a medias.
    "despliegue_cero": [
        (2, [("barricada", 0, 0), ("bidones", 66, 10)]),
        (2, [("mesa_domino", 0, 0), ("bolas_petanca", 58, 14)]),
        (2, [("barricada", 0, 0), ("conos", 64, 12)]),
        (2, [("farol", 0, 0), ("mesa_domino", 52, 14)]),
        (2, [("bici_rota", 0, 0), ("buzon", 54, 4)]),
    ],
    # Alguien desenchufó algo y nadie sabe qué.
    "el_enchufe": [
        (4, [("enchufe_gigante", 0, 0), ("bobina_cable", 56, 10)]),
        (3, [("torre_servidores", 0, 0), ("torre_servidores", 42, 6), ("bobina_cable", 94, 14)]),
        (2, [("enchufe_gigante", 0, 0), ("torre_servidores", 48, 0)]),
        (2, [("dispensador_turnos", 0, 0), ("enchufe_gigante", 46, 8)]),
        (2, [("farol", 0, 0), ("enchufe_gigante", 50, 8)]),
    ],
    # Todos los caminos salen de aquí; ninguno sabe adónde.
    "encrucijada": [
        (4, [("senal_confusa", 0, 0), ("maletas", 48, 12)]),
        (3, [("semaforo", 0, 0), ("conos", 48, 14)]),
        (2, [("farol", 0, 0), ("fila_sillas", 56, 10)]),
        (2, [("senal_confusa", -32, 4), ("semaforo", 30, 0)]),
    ],
    # Cuatro razas y un semáforo que las odia.
    "gran_cruce": [
        (4, [("semaforo", 0, 0), ("conos", 50, 12)]),
        (3, [("barrera", 0, 0), ("conos", 64, 14)]),
        (2, [("bici_rota", 0, 0), ("semaforo", 54, -4)]),
        (2, [("garita", 0, 0), ("barrera", 74, 10)]),
    ],
    # Se vende lo que haya, y lo que no.
    "gran_mercado": [
        (4, [("cesta_fruta", 0, 0), ("cesta_fruta", 44, 6), ("balanza", 92, -2)]),
        (3, [("carrito_compra", 0, 0), ("cesta_fruta", 50, 8)]),
        (3, [("balanza", 0, 0), ("palet", 62, 8)]),
        (2, [("carrito_compra", -24, 0), ("carrito_compra", 26, 12)]),
        (2, [("vaso_dentadura", 0, 0), ("balanza", 50, 6)]),
    ],
    # Se probaba con gente. Gente parecida a ti.
    "instalacion": [
        (4, [("tanque_probeta", 0, 0), ("tanque_probeta", 48, 6)]),
        (3, [("torre_servidores", 0, 0), ("pila_carpetas", 46, 10)]),
        (2, [("tanque_probeta", 0, 0), ("silla_dentista", 58, 10)]),
        (2, [("bidones", 0, 0), ("torre_servidores", 52, 0)]),
    ],
    # Los dientes son dinero.
    "lonja": [
        (4, [("caja_fuerte", 0, 0), ("balanza", 58, 8)]),
        (3, [("balanza", 0, 0), ("vaso_dentadura", 48, 12)]),
        (2, [("caja_fuerte", -22, 0), ("caja_fuerte", 24, 8)]),
        (2, [("cepillo_gigante", 0, 0), ("caja_fuerte", 46, 10)]),
        (2, [("silla_dentista", 0, 0), ("caja_fuerte", 56, 8)]),
    ],
    # Se cierra a las nueve. No se sabe de qué día.
    "paso": [
        (3, [("barrera", 0, 0), ("garita", 78, -4)]),
        (3, [("muneco_nieve", 0, 0), ("trineo", 58, 10)]),
        (2, [("reloj_pie", 0, 0), ("muneco_nieve", 48, 8)]),
        (3, [("trineo", 0, 0), ("maletas", 58, 8)]),
    ],
    # Tu paquete está en reparto desde siempre.
    "poligono": [
        (4, [("palet", 0, 0), ("carretilla", 58, 10)]),
        (3, [("buzon", 0, 0), ("buzon", 40, 6), ("carretilla", 84, 8)]),
        (2, [("palet", -30, 0), ("palet", 34, 12)]),
        (2, [("conos", 0, 0), ("palet", 58, -4)]),
        (2, [("bici_rota", 0, 0), ("buzon", 52, 6)]),
    ],
    # Un bosque que alguien dobló.
    "sendero": [
        (3, [("barco_papel", 0, 0), ("grulla_papel", 62, 8)]),
        (3, [("grulla_papel", 0, 0), ("seta_farol", 56, 4)]),
        (3, [("barco_papel", 0, 0), ("cairn", 58, 6)]),
        (2, [("senal_confusa", 0, 0), ("grulla_papel", 60, 10)]),
    ],
    # Abuela RAM arregla lo que no se ha roto.
    "taller": [
        (4, [("banco_trabajo", 0, 0), ("bobina_cable", 64, 10)]),
        (3, [("maquina_coser", 0, 0), ("reloj_pie", 50, -4)]),
        (2, [("bidones", 0, 0), ("banco_trabajo", 64, 6)]),
        (2, [("maquina_coser", 0, 0), ("bici_rota", 60, 10)]),
    ],
    # El último autobús pasó, y no paró.
    "ultima_ruta": [
        (4, [("fila_sillas", 0, 0), ("maletas", 60, 8)]),
        (3, [("bici_rota", 0, 0), ("bidones", 60, 6)]),
        (2, [("semaforo", 0, 0), ("coche_prensado", 58, 12)]),
        (2, [("buzon", 0, 0), ("fila_sillas", 58, 8)]),
    ],
    # Ecos y esquinas que no se ponen de acuerdo.
    "valle": [
        (3, [("costillar", 0, 0), ("bocina", 68, 6)]),
        (3, [("grulla_papel", 0, 0), ("cairn", 58, 8)]),
        (3, [("cairn", -24, 0), ("cairn", 26, 10)]),
        (2, [("bocina", 0, 0), ("barco_papel", 62, 12)]),
    ],
}

# El panel y la cámara que se repetían en catorce zonas, por algo de la casa. Mismos ids y materiales.
STAND_INS = {
    "archivo": ("carrito_libros", "escalera_biblioteca"), "antecamara": ("reloj_pie", "dispensador_turnos"),
    "asamblea": ("urna", "megafono_seta"), "atajo": ("senal_confusa", "seta_farol"), "cementerio": ("corona_flores", "farol"),
    "colmena": ("tarro_miel", "colmena_pie"), "cumbre": ("grulla_papel", "banderin_cumbre"), "desguace": ("bidones", "grua_iman"),
    "encrucijada": ("maletas", "senal_confusa"), "gran_cruce": ("conos", "semaforo"), "gran_mercado": ("cesta_fruta", "balanza"),
    "paso": ("trineo", "muneco_nieve"), "poligono": ("palet", "buzon"), "taller": ("banco_trabajo", "maquina_coser"),
}
REPEATED = ("panel", "camara")


def is_point(value):
    return isinstance(value, list) and len(value) == 2 and all(isinstance(one, (int, float)) for one in value)


def is_rect(value):
    return isinstance(value, list) and len(value) == 4 and all(isinstance(one, (int, float)) for one in value)


def points_in(value):
    """Todos los sitios que nombra un trozo de datos; de los recorridos, también lo de en medio."""
    if is_point(value):
        yield value
    elif isinstance(value, list):
        if len(value) > 1 and all(is_point(one) for one in value) and max(math.dist(a, b) for a, b in zip(value, value[1:])) < 700:
            yield from planos_zona.along(value, 60)
        for one in value:
            yield from points_in(one)
    elif isinstance(value, dict):
        for one in value.values():
            yield from points_in(one)


def rects_in(value):
    if is_rect(value):
        yield value
    elif isinstance(value, list):
        for one in value:
            yield from rects_in(one)
    elif isinstance(value, dict):
        for one in value.values():
            yield from rects_in(one)


def ground_of(zone, zone_id):
    """Suelo libre de la zona tal y como está en los datos, con sus sitios ya ocupados."""
    shape = zone["geometry"]
    solids = list(shape["walls"]) + list(shape.get("shape_blocks", []))
    keep_out, taken = [], []
    for corridor in shape["corridors"]:
        solids += corridor.get("thickets", [])
        taken += planos_zona.along(corridor["trail"], 60) + [corridor["sign_at"]]
    if zone_id == "despliegue_cero":
        solids += shape["low_covers"] + [shape[key] for key in ("central_facade", "depot_facade")] + shape["shelters"]
        keep_out += [shape["no_mans_land"], shape["crossing_goal"]]
        solids += [[x - 45, y - 45, 90, 90] for x, y in shape["rocas"] + shape["restos"]]
        x, y, wide, high = shape["floor_rect"]
        size = [int(x + wide), int(y + high)]
        case = {}
    else:
        size = shape["world_size"]
        case = json.loads((ROOT / zone["case"].removeprefix("res://")).read_text(encoding="utf-8"))
        solids += [door["rect"] for door in case["doors"]]
        xs, ys = [w[0] for w in shape["walls"]], [w[1] for w in shape["walls"]]
        keep_out.append([min(xs) - 90, min(ys) - 90, 660, 640])
    if "short_missions" in zone:
        short = json.loads((ROOT / zone["short_missions"].removeprefix("res://")).read_text(encoding="utf-8"))
        for enclosure in short["enclosures"]:
            walls = enclosure["walls"]
            solids += walls
            left, top = min(w[0] for w in walls), min(w[1] for w in walls)
            right, bottom = max(w[0] + w[2] for w in walls), max(w[1] + w[3] for w in walls)
            keep_out.append([left - 80, top - 80, right - left + 160, bottom - top + 160])
        taken += list(points_in({key: value for key, value in short.items() if key != "enclosures"}))
    taken += list(points_in({key: value for key, value in shape.items() if key not in ("corridors", "world_size")}))
    taken += list(points_in(zone["variation"])) + list(points_in(case))
    ground = planos_zona.Ground(zone_id, {"size": size, "start": shape["start"]}, solids, keep_out)
    ground.random.seed("fondo_" + zone_id)
    ground.taken = taken
    return ground


def place_corner(ground, pieces, corners):
    """Punto donde cabe el rincón entero, sin tocar nada de lo que ya había."""
    for between in BETWEEN:
        for _ in range(500):
            cx, cy = ground.random.choice(ground.cells)
            at = (cx * planos_zona.CELL + 10, cy * planos_zona.CELL + 10)
            if any(math.dist(at, other) < between for other in corners):
                continue
            spots = [(at[0] + dx, at[1] + dy) for _, dx, dy in pieces]
            if any(ground.is_kept_out(*spot) or not ground.is_clear(*spot, 44) or not ground.is_reached(spot) for spot in spots):
                continue
            # Lo alto no puede quedar dibujado encima de un muro.
            if any(not ground.is_clear(x, y - 50, 24) for x, y in spots):
                continue
            if any(math.dist(spot, other) < GAP + 40 for spot in spots for other in ground.taken):
                continue
            return at
    return None


def lay(zone_id):
    path = ROOT / "data" / "zones" / f"{zone_id}.json"
    zone = json.loads(path.read_text(encoding="utf-8"))
    shape = zone["geometry"]
    for key in [key for key in shape if key.startswith(PREFIX)]:
        del shape[key]
    zone["props"] = [prop for prop in zone["props"] if not prop["at"].startswith(PREFIX)]
    for prop in zone["props"]:
        if zone_id in STAND_INS and prop["prop"] in REPEATED:
            prop["prop"] = STAND_INS[zone_id][REPEATED.index(prop["prop"])]
    ground = ground_of(zone, zone_id)
    corners, spots, missed = [], {}, 0
    for times, pieces in CORNERS[zone_id]:
        for _ in range(times):
            at = place_corner(ground, pieces, corners)
            if at is None:
                missed += 1
                continue
            corners.append(at)
            for name, dx, dy in pieces:
                spots.setdefault(name, []).append([at[0] + dx, at[1] + dy])
    for name, where in spots.items():
        shape[PREFIX + name] = where
        zone["props"].append({"at": PREFIX + name, "id_prefix": PREFIX + name, "material": MATERIAL_OF[name], "prop": name})
    path.write_text(json.dumps(zone, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{zone_id}: {len(corners)} rincones, {sum(map(len, spots.values()))} objetos" + (f", {missed} sin sitio" if missed else ""))


if __name__ == "__main__":
    for name in sys.argv[1:] or CORNERS:
        lay(name)
