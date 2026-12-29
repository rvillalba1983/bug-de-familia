"""Pone a una zona su plano propio (ADR 0106). Fuente de los planos de muestra.

Uso: python tools/planos_zona.py [zona ...]

Cada plano dice a mano lo que da forma a la zona: bloques, salidas, barrios, inicio y dónde
va el recinto del caso, que se muda entero. Lo suelto (objetos, pistas, refugios, puntos del
reparto) se coloca solo, siempre igual, en sitios libres a los que se llega andando.
Es repetible: el recinto se mide desde su posición actual, no desde la del plano viejo.
"""
import collections
import json
import math
import pathlib
import random
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CELL = 20
CLEAR = 46  # Hueco libre alrededor de lo que se coloca solo.
APART = 190  # Separación entre cosas sueltas.

PLANS = {
    # Un cañón: desfiladero largo que serpentea entre paredes, con un barranco al este.
    "canon": {
        "size": [3800, 5400],
        "blocks": [
            [2500, 0, 1300, 2700], [2500, 3600, 1300, 1800],
            [0, 0, 800, 800], [1700, 0, 800, 600],
            [1200, 1100, 1300, 450], [0, 2050, 1300, 450],
            [1200, 3450, 1300, 450], [0, 4350, 1250, 400],
            [0, 4950, 700, 450], [1800, 5000, 700, 400],
            [1500, 2880, 260, 220],
        ],
        "exits": {"camara": 1130, "instalacion": 1130},
        "homes": {"eco": [250, 1600, 400, 400], "grux": [1900, 3930, 400, 400]},
        "start": [700, 2950],
        "room": [2640, 2800],
        "open_spots": [[700, 2950], [500, 1050], [1900, 1800], [600, 4100], [1900, 4850]],
        "save_points": [[1250, 760], [2150, 2650], [420, 3700], [1500, 4860]],
        "points": {
            "puntos_eco": [[1000, 1750], [2150, 3250], [900, 3600]],
            "puestos": [[1500, 4120], [1700, 4500], [2250, 4600]],
            "paredes": [[1800, 1650], [600, 2600]],
            "ronda_ruta": [[1500, 1800], [1920, 1800]],
            "ronda_fuera": [900, 950],
        },
        "routes": {"eco_route": [250, 1600], "grux_route": [1880, 3950]},
    },
    # Un mercado: hileras de puestos con calles entre medias y el puesto central en la plaza.
    "gran_mercado": {
        "size": [4600, 4000],
        "blocks": [[x, y, 420, 180] for y in (640, 1020, 2640, 3020) for x in (810, 1450, 2090, 2730, 3370)]
        + [[x, y, 420, 180] for y in (1500, 1860, 2220) for x in (560, 3620)],
        "exits": {"colmena": 2180, "el_enchufe": 1130, "lonja": 2506, "camino": 1880},
        "homes": {"grux": [250, 160, 400, 400], "manada": [2100, 160, 400, 400], "mohocrata": [3950, 160, 400, 400]},
        "start": [2300, 3360],
        "room": [2140, 1560],
        "open_spots": [[2300, 3360], [1340, 1700], [3200, 2100], [1300, 2520], [3260, 1380]],
        "save_points": [[2300, 1330], [3500, 2520], [1150, 3380], [350, 2300]],
        "points": {
            "ruinas": [[1340, 930], [3260, 2920], [660, 2900]],
            "archivos": [[1900, 560], [2700, 560]],
            "tunel": [[4250, 1500], [4250, 2700]],
            "ronda_ruta": [[2900, 2520], [3320, 2520]],
            "ronda_fuera": [4100, 3300],
        },
        "routes": {"ruta_1": [700, 200], "ruta_2": [3400, 200]},
    },
    # Una colmena: celdas a tresbolillo, cerradas entre sí salvo por algunos huecos.
    "colmena": {
        "size": [4200, 4200],
        "blocks": [
            [0, 1240, 900, 160], [1200, 1240, 440, 160], [1940, 1240, 1060, 160], [3300, 1240, 400, 160], [4000, 1240, 200, 160],
            [0, 2800, 160, 160], [460, 2800, 1180, 160], [1940, 2800, 360, 160], [2600, 2800, 400, 160], [3300, 2800, 900, 160],
            [1320, 0, 160, 500], [1320, 800, 160, 440], [2720, 0, 160, 500], [2720, 800, 160, 440],
            [620, 1400, 160, 550], [620, 2250, 160, 550], [2020, 1400, 160, 550], [2020, 2250, 160, 550],
            [3420, 1400, 160, 550], [3420, 2250, 160, 550],
            [1320, 2960, 160, 520], [1320, 3780, 160, 420], [2720, 2960, 160, 790], [2720, 4050, 160, 150],
        ],
        "exits": {"atajo": 1980, "gran_mercado": 3420, "encrucijada": 1980, "asamblea": 1980},
        "homes": {"eco": [450, 400, 400, 400], "mohocrata": [2600, 1700, 400, 400]},
        "start": [1400, 2100],
        "room": [3060, 3180],
        "open_spots": [[1400, 2100], [660, 950], [2100, 1000], [650, 3500], [2100, 3150]],
        "save_points": [[1400, 1560], [1700, 900], [300, 3800], [3150, 2600]],
        "points": {
            "ruinas": [[300, 1080], [3850, 2560], [1700, 3900]],
            "archivos": [[950, 1550], [1850, 1550]],
            "tunel": [[3300, 900], [900, 3200]],
            "ronda_ruta": [[1750, 650], [2170, 650]],
            "ronda_fuera": [3900, 700],
        },
        "routes": {"ruta_1": [250, 250], "ruta_2": [2450, 1550]},
    },
}


def exit_shape(edge, at, size):
    """Paso de 240 de ancho y sus dos fachadas de 400 hacia dentro."""
    wide, high = size
    if edge in ("north", "south"):
        y, inner = (0, 64) if edge == "north" else (high - 64, high - 464)
        return [at, y, 240, 64], [[at - 40, inner, 40, 400], [at + 240, inner, 40, 400]]
    x, inner = (0, 64) if edge == "west" else (wide - 64, wide - 464)
    return [x, at, 64, 240], [[inner, at - 40, 400, 40], [inner, at + 240, 400, 40]]


class Ground:
    """Suelo libre alcanzable desde el inicio, y colocación sin amontonar."""

    def __init__(self, zone_id, plan, solids, keep_out):
        self.size = plan["size"]
        self.random = random.Random("plano_" + zone_id)
        self.taken = []
        self.keep_out = keep_out
        self.solids = solids
        free = {
            (cx, cy)
            for cx in range(self.size[0] // CELL) for cy in range(self.size[1] // CELL)
            if self.is_clear((cx + 0.5) * CELL, (cy + 0.5) * CELL, CLEAR)
        }
        first = (int(plan["start"][0] // CELL), int(plan["start"][1] // CELL))
        assert first in free, f"{zone_id}: el inicio está tapado"
        self.reached = {first}
        queue = collections.deque([first])
        while queue:
            cx, cy = queue.popleft()
            for step in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                if step in free and step not in self.reached:
                    self.reached.add(step)
                    queue.append(step)
        self.cells = sorted(self.reached)

    def is_clear(self, x, y, margin):
        if not (margin + 20 <= x <= self.size[0] - margin - 20 and margin + 20 <= y <= self.size[1] - margin - 20):
            return False
        return not any(r[0] - margin < x < r[0] + r[2] + margin and r[1] - margin < y < r[1] + r[3] + margin for r in self.solids)

    def is_reached(self, at):
        return (int(at[0] // CELL), int(at[1] // CELL)) in self.reached

    def take(self, at):
        self.taken.append(at)

    def spot(self, half=(0, 0)):
        for apart in (APART, 150, 110):
            for _ in range(1500):
                cx, cy = self.random.choice(self.cells)
                at = [cx * CELL + CELL // 2, cy * CELL + CELL // 2]
                if any(math.dist(at, other) < apart for other in self.taken):
                    continue
                if any(r[0] < at[0] < r[0] + r[2] and r[1] < at[1] < r[1] + r[3] for r in self.keep_out):
                    continue
                corners = [(at[0] + sx * half[0], at[1] + sy * half[1]) for sx in (-1, 0, 1) for sy in (-1, 0, 1)]
                if not all(self.is_clear(x, y, 24) for x, y in corners):
                    continue
                self.take(at)
                return at
        raise SystemExit("No queda sitio libre")


def moved(value, by):
    if isinstance(value[0], list):
        return [moved(one, by) for one in value]
    return [value[0] + by[0], value[1] + by[1]] + value[2:]


def apply(zone_id):
    plan = PLANS[zone_id]
    zone_path = ROOT / "data" / "zones" / f"{zone_id}.json"
    zone = json.loads(zone_path.read_text(encoding="utf-8"))
    case_path = ROOT / zone["case"].removeprefix("res://")
    case = json.loads(case_path.read_text(encoding="utf-8"))
    shape = zone["geometry"]
    wide, high = plan["size"]

    # El recinto del caso se muda entero: muros, puertas, guardias y lo que hay dentro o al lado.
    left, top = min(w[0] for w in shape["walls"]), min(w[1] for w in shape["walls"])
    by = [plan["room"][0] - left, plan["room"][1] - top]
    guards = [p for key in ("celadora_1_route", "celadora_2_route", "portero_route") for p in shape[key]]
    xs = [p[0] for p in guards] + [left, left + 480]
    around = [min(xs) - 60, top - 20, max(xs) - min(xs) + 120, 520]
    in_room = lambda p: around[0] <= p[0] <= around[0] + around[2] and around[1] <= p[1] <= around[1] + around[3]
    for key in ("walls", "celadora_1_route", "celadora_2_route", "portero_route"):
        shape[key] = moved(shape[key], by)
    if "camara_at" in shape:
        shape["camara_at"] = moved(shape["camara_at"], by)
    for door in case["doors"]:
        door["rect"] = moved(door["rect"], by)
    for noise in case["noises"]:
        noise["at"] = moved(noise["at"], by)
    for challenge in case["challenges"]:
        if "area" in challenge["goal"]:
            challenge["goal"]["area"] = moved(challenge["goal"]["area"], by)
    loose = []
    encounters = [entry["npc"] for entry in zone["hazards"].get("encounters", [])]
    for group in ("npcs", "evidence", "objects"):
        for entry in case[group]:
            if entry["id"] in encounters:
                entry["pos"] = plan["points"]["ronda_ruta"][0]
            elif in_room(entry["pos"]):
                entry["pos"] = moved(entry["pos"], by)
            else:
                loose.append(entry)

    zone["plan"] = 2
    shape["world_size"], shape["floor_rect"] = [wide, high], [0, 0, wide, high]
    shape["shape_blocks"] = plan["blocks"]
    shape["start"] = plan["start"]
    shape["open_spots"], shape["save_points"] = plan["open_spots"], plan["save_points"]
    facades = []
    for corridor in shape["corridors"]:
        corridor["rect"], corridor["facades"] = exit_shape(corridor["edge"], plan["exits"][corridor["to"]], plan["size"])
        facades += corridor["facades"]
    for race, area in plan["homes"].items():
        home = zone["homes"][race]
        shape[home["area"]] = area
        shape[home["gate"]] = [area[0] + area[2] // 2, area[1] + area[3] // 2]
    for key, value in plan["points"].items():
        assert key in shape, f"{zone_id}: {key} no existe"
        shape[key] = value
    for key, (x, y) in plan["routes"].items():
        shape[key] = [[x, y], [x, y + 340], [x + 350, y + 340], [x + 350, y]]

    room = [around[0] + by[0], around[1] + by[1], around[2], around[3]]
    solids = plan["blocks"] + shape["walls"] + facades + [door["rect"] for door in case["doors"]]
    ground = Ground(zone_id, plan, solids, [room])
    fixed = [plan["start"]] + plan["open_spots"][1:] + plan["save_points"]
    for value in list(plan["points"].values()) + [shape[key] for key in plan["routes"]]:
        fixed += value if isinstance(value[0], list) else [value]
    for at in fixed:
        assert ground.is_reached(at), f"{zone_id}: {at} no es alcanzable"
        ground.take(at)
    for area in plan["homes"].values():
        assert all(ground.is_clear(area[0] + dx, area[1] + dy, 20) for dx in range(0, 401, 50) for dy in range(0, 401, 50)), f"{zone_id}: barrio tapado {area}"
    for corridor in shape["corridors"]:
        rect = corridor["rect"]
        inside = {"north": [rect[0] + 120, 500], "south": [rect[0] + 120, high - 500],
                  "west": [500, rect[1] + 120], "east": [wide - 500, rect[1] + 120]}[corridor["edge"]]
        assert ground.is_reached(inside), f"{zone_id}: salida a {corridor['to']} cerrada"
        ground.take(inside)

    for entry in loose:
        entry["pos"] = ground.spot()
    singles = [c["id"] for c in zone["convertibles"]] + ["pie_1", "brazo_1"]
    for key in singles:
        if key in shape:
            shape[key] = ground.spot((30, 30))
    if "refugios" in shape:
        shape["refugios"] = [[at[0] - 100, at[1] - 60, 200, 120] for at in (ground.spot((110, 70)) for _ in shape["refugios"])]
    zone["variation"]["spots"] = [ground.spot((30, 30)) for _ in zone["variation"]["spots"]]
    for key in zone["variation"]["routes"]:
        shape[key] = [plan["start"]] * 3

    for path, data in ((zone_path, zone), (case_path, case)):
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{zone_id}: {wide}×{high}, {len(ground.cells) * CELL * CELL / 1e6:.1f} M de suelo útil")


if __name__ == "__main__":
    for name in sys.argv[1:] or PLANS:
        apply(name)
