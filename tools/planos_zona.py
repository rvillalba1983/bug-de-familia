"""Pone a una zona su plano propio (ADR 0106). Fuente de los planos de 23 zonas.

Uso: python tools/planos_zona.py [zona ...]

Cada plano dice a mano lo que da forma a la zona: bloques, salidas y dónde va el recinto del
caso, que se muda entero. También puede fijar barrios, inicio y puntos concretos. Lo demás
(objetos, pistas, refugios, minas, rutas, puntos del reparto) se coloca solo, siempre igual,
en sitios libres a los que se llega andando.
Es repetible: el recinto se mide desde su posición actual, no desde la del plano viejo.
"""
import collections
import json
import math
import pathlib
import random
import sys

import recintos

ROOT = pathlib.Path(__file__).resolve().parent.parent
CELL = 20
CLEAR = 46  # Hueco libre alrededor de lo que se coloca solo.
APART = 190  # Separación entre cosas sueltas.



def row(x, y, w, h, count, step):
    """Bloques iguales en fila."""
    return [[x + step * index, y, w, h] for index in range(count)]


def column(x, y, w, h, count, step):
    return [[x, y + step * index, w, h] for index in range(count)]


def circle(cx, cy, radius, size, count, skip=()):
    """Pilares en corro; `skip` deja huecos."""
    result = []
    for index in range(count):
        if index not in skip:
            angle = math.tau * index / count
            result.append([round((cx + radius * math.cos(angle) - size / 2) / 10) * 10,
                           round((cy + radius * math.sin(angle) - size / 2) / 10) * 10, size, size])
    return result


def heaps(seed, size, count, avoid):
    """Montones desiguales con calles de al menos 230 entre ellos."""
    rng, result = random.Random(seed), []
    for _ in range(4000):
        w, h = rng.randrange(140, 520, 20), rng.randrange(120, 380, 20)
        x, y = rng.randrange(120, size[0] - w - 120, 20), rng.randrange(120, size[1] - h - 120, 20)
        if len(result) < count and not any(
                x < o[0] + o[2] + 230 and o[0] < x + w + 230 and y < o[1] + o[3] + 230 and o[1] < y + h + 230
                for o in result + avoid):
            result.append([x, y, w, h])
    return result


PLANS = {
    # Una sala de espera detrás de otra, con las puertas cambiadas de lado y columnas.
    "antecamara": {
        "size": [5200, 2900],
        "blocks": [[1620, 0, 160, 400], [1620, 760, 160, 2140], [3420, 0, 160, 2050], [3420, 2410, 160, 490]]
        + row(400, 900, 130, 130, 3, 420) + row(400, 1950, 130, 130, 3, 420)
        + row(3900, 700, 130, 130, 3, 420) + row(3900, 2250, 130, 130, 3, 420),
        "exits": {"instalacion": 300, "encrucijada": 1300},
        "start": [2500, 600],
        "room": [2050, 1250],
    },
    # Estanterías larguísimas con pasillos.
    "archivo": {
        "size": [4400, 4400],
        "blocks": column(350, 650, 1500, 150, 7, 430) + column(2350, 650, 1700, 150, 4, 430),
        "exits": {"cumbre": 1980, "camara": 1980, "sendero": 3700},
        "start": [2100, 2500],
        "room": [3500, 2750],
    },
    # Un anfiteatro: dos corros de bancos alrededor de la sala del banco.
    "asamblea": {
        "size": [4600, 4400],
        "blocks": [
            [1350, 1150, 750, 140], [2500, 1150, 750, 140], [1350, 3110, 750, 140], [2500, 3110, 750, 140],
            [1350, 1290, 140, 600], [1350, 2410, 140, 700], [3110, 1290, 140, 600], [3110, 2410, 140, 700],
            [700, 560, 1050, 140], [2850, 560, 1050, 140], [700, 3700, 1050, 140], [2850, 3700, 1050, 140],
            [700, 700, 140, 450], [700, 3250, 140, 450], [3760, 700, 140, 900], [3760, 2800, 140, 900],
            [700, 1950, 140, 500],
        ],
        "exits": {"lonja": 2180, "atajo": 2180, "despliegue_cero": 1330, "desguace": 2830, "colmena": 2080},
        "start": [2300, 3420],
        "room": [1700, 1800],
    },
    # Un atajo de verdad: una bajada en diagonal, estrecha, entre dos laderas en escalera.
    "atajo": {
        "size": [3600, 4800],
        "blocks": [[0, 480 * index, 140 * index - 60, 480] for index in range(2, 10)]
        + [[1900 + 170 * index, 480 * index, 1700 - 170 * index, 480] for index in range(0, 9)]
        + [[900, 900, 420, 180], [1900, 1500, 180, 420], [1050, 2800, 420, 180], [2350, 3550, 420, 180]],
        "exits": {"asamblea": 760, "colmena": 2300},
        "start": [1500, 2500],
        "room": [2050, 2050],
    },
    # Una sala redonda: corros de pilares que rebotan el sonido hacia el timbre.
    "camara": {
        "size": [4600, 4600],
        "blocks": circle(2300, 2300, 980, 170, 12) + circle(2300, 2300, 1700, 280, 16),
        "exits": {"archivo": 2180, "canon": 2180},
        "start": [2300, 3700],
        "room": [2420, 2000],
    },
    # Un camino entre dos filas de dientes: los de arriba y los de abajo encajan.
    "camino": {
        "size": [6200, 2500],
        "blocks": row(700, 0, 380, 760, 6, 850) + row(1125, 1780, 380, 720, 2, 850) + row(4525, 1780, 380, 720, 2, 850),
        "exits": {"gran_mercado": 1130, "poligono": 1130},
        "start": [2500, 1150],
        "room": [2750, 1700],
    },
    # Filas de tumbas a los dos lados de una avenida que acaba en la capilla.
    "cementerio": {
        "size": [4200, 4600],
        "blocks": [block for y in (700, 1240, 1780, 2320) for block in row(400, y, 170, 260, 4, 400) + row(2430, y, 170, 260, 4, 400)]
        + [[1500, 3000, 170, 260], [2500, 3000, 170, 260]],
        "exits": {"valle": 1980, "gran_cruce": 3080},
        "start": [2100, 1500],
        "room": [1850, 3420],
    },
    # Una cumbre por terrazas: cada una se sube por el lado contrario a la anterior.
    "cumbre": {
        "size": [4600, 4600],
        "blocks": [
            [500, 700, 1500, 170], [2600, 700, 1500, 170], [500, 870, 170, 2600], [3930, 870, 170, 700], [3930, 2000, 170, 1470],
            [500, 3470, 3600, 170],
            [1200, 1350, 2200, 150], [1200, 1500, 150, 1400], [3250, 1500, 150, 1400], [1200, 2900, 800, 150], [2600, 2900, 800, 150],
        ],
        "exits": {"archivo": 800, "despliegue_cero": 2180, "el_enchufe": 3500, "valle": 1660},
        "start": [2300, 3250],
        "room": [2450, 1750],
    },
    # Montones de chatarra sin orden ninguno.
    "desguace": {
        "size": [4800, 4000],
        "blocks": heaps("desguace", [4800, 4000], 26, [
            [2900, 2600, 1300, 800], [2160, 0, 360, 520], [0, 1700, 520, 360], [4280, 1700, 520, 360], [2150, 1750, 300, 300]]),
        "exits": {"despliegue_cero": 2220, "taller": 1760, "asamblea": 1760},
        "start": [2300, 1900],
        "room": [3000, 2700],
    },
    # Una placa: un chip enorme en medio, sus patas y las pistas que salen de él.
    "el_enchufe": {
        "size": [4600, 4200],
        "blocks": [[1850, 1050, 800, 620]] + row(1870, 820, 90, 110, 4, 220) + row(1870, 1790, 90, 110, 4, 220)
        + [
            [650, 700, 800, 130], [650, 830, 130, 600], [3050, 700, 850, 130], [3770, 830, 130, 600],
            [650, 2500, 130, 900], [780, 3270, 800, 130], [1150, 2250, 130, 700], [1280, 2820, 700, 130],
            [3150, 2150, 900, 130], [2350, 3350, 130, 330],
        ],
        "exits": {"cumbre": 2180, "taller": 2180, "despliegue_cero": 1780, "gran_mercado": 1500, "lonja": 2500},
        "start": [2250, 2250],
        "room": [2800, 2840],
        "fixed": {"amparo": [1700, 1900], "boleto": [2450, 2110]},
    },
    # Un cruce: cuatro manzanas, cuatro calles y la garita en medio.
    "encrucijada": {
        "size": [5000, 4800],
        "blocks": [
            [750, 750, 1400, 950], [2850, 750, 1400, 950], [750, 3100, 1400, 950], [2850, 3100, 1400, 950],
            [750, 2150, 620, 500], [3650, 2150, 600, 500],
        ],
        "exits": {"colmena": 2380, "gran_cruce": 2380, "antecamara": 1800, "valle": 1800},
        "start": [2500, 1300],
        "room": [2000, 2080],
    },
    # Una avenida ancha que se corta contra otra: una T con medianas, y la farola en el cruce.
    "gran_cruce": {
        "size": [5400, 3400],
        "blocks": [
            [0, 0, 1750, 1150], [3650, 0, 1750, 1150], [500, 1900, 1100, 130], [3900, 1900, 1000, 130],
            [2300, 750, 130, 600], [2970, 750, 130, 600],
            [0, 2900, 900, 500], [1300, 2900, 1000, 500], [2700, 2900, 1000, 500], [4100, 2900, 1300, 500],
        ],
        "exits": {"encrucijada": 2580, "paso": 1500, "cementerio": 1500},
        "start": [2700, 1500],
        "room": [2050, 1800],
    },
    # Un edificio de oficinas: un pasillo central y despachos a los lados.
    "instalacion": {
        "size": [4400, 4600],
        "blocks": [
            [1650, 0, 140, 450], [1650, 850, 140, 1000], [1650, 2250, 140, 900], [1650, 3550, 140, 1050],
            [2450, 0, 140, 300], [2450, 700, 140, 800], [2450, 2700, 140, 700], [2450, 3800, 140, 800],
            [0, 1350, 1650, 140], [0, 2750, 700, 140], [1100, 2750, 550, 140],
            [2590, 1300, 1810, 140], [2590, 3050, 1810, 140],
        ],
        "exits": {"canon": 600, "ultima_ruta": 3300, "antecamara": 2000},
        "start": [2120, 2050],
        "room": [3000, 2000],
    },
    # Una lonja: mostradores largos, bosque de columnas y el almacén al fondo.
    "lonja": {
        "size": [4800, 3600],
        "blocks": [[x, y, 130, 130] for y in (620, 2850) for x in range(700, 4100, 480)]
        + [[700, 1150, 1500, 170], [2600, 1150, 1500, 170], [700, 2350, 900, 170], [3300, 2350, 800, 170],
           [700, 1750, 800, 170], [3400, 1750, 700, 170]],
        "exits": {"asamblea": 2280, "el_enchufe": 1900, "gran_mercado": 1900},
        "start": [2400, 2650],
        "room": [2500, 1650],
    },
    # Un puerto de montaña: dos valles y, entre ellos, un estrecho con la caseta a la entrada.
    "paso": {
        "size": [4200, 5000],
        "blocks": [
            [0, 1750, 500, 350], [0, 2100, 950, 350], [0, 2450, 1500, 500], [0, 2950, 950, 350], [0, 3300, 500, 350],
            [3700, 1750, 500, 350], [3250, 2100, 950, 350], [2300, 2450, 1900, 500], [3000, 2950, 1200, 350], [3600, 3300, 600, 350],
            [500, 700, 350, 260], [3300, 600, 300, 380], [1200, 4100, 500, 220], [2500, 3900, 260, 400],
        ],
        "exits": {"taller": 1980, "gran_cruce": 4200},
        "start": [1900, 3300],
        "room": [1500, 1450],
    },
    # Naves enormes, calles anchas de camión y el almacén en el hueco de una de ellas.
    "poligono": {
        "size": [5000, 4200],
        "blocks": [
            [700, 650, 1000, 650], [2150, 650, 1000, 650], [3600, 650, 900, 650],
            [700, 1750, 1000, 650], [3600, 1750, 900, 650],
            [700, 2850, 1000, 650], [2150, 2850, 1000, 650], [3600, 2850, 420, 650], [4250, 2850, 250, 250],
        ],
        "exits": {"camino": 1410, "ultima_ruta": 2510},
        "start": [2650, 1500],
        "room": [2600, 1800],
    },
    # Un sendero doblado sobre sí mismo como un papel, con la caseta en el último pliegue.
    "sendero": {
        "size": [5600, 3000],
        "blocks": [
            [900, 0, 150, 2250], [1750, 750, 150, 2250], [2600, 0, 150, 2250], [3450, 750, 150, 2250],
            [3600, 1500, 1200, 130],
        ],
        "exits": {"archivo": 700},
        "start": [2200, 1500],
        "room": [4150, 1950],
    },
    # Un taller: huecos de trabajo a los dos lados y una mesa larga en medio.
    "taller": {
        "size": [4600, 4400],
        "blocks": [[0, y, 1250, 140] for y in (850, 1550, 2600, 3300)] + [[3350, y, 1250, 140] for y in (850, 1500)]
        + [[3350, 3500, 1250, 140], [1950, 1100, 300, 1000], [1950, 2500, 300, 900], [2750, 1100, 200, 600]],
        "exits": {"el_enchufe": 2180, "paso": 2180, "desguace": 2100},
        "start": [1600, 2300],
        "room": [2900, 2650],
    },
    # Una carretera larguísima con naves a los lados y callejones por detrás.
    "ultima_ruta": {
        "size": [3400, 6000],
        "blocks": column(480, 700, 560, 560, 5, 960) + [[2300, 700, 620, 560], [2300, 1660, 620, 560], [2300, 4540, 620, 560]]
        + column(1640, 1300, 90, 420, 4, 960),
        "exits": {"despliegue_cero": 1580, "instalacion": 1580, "poligono": 3900},
        "start": [1350, 3200],
        "room": [2180, 2700],
    },
    # Un valle: laderas que bajan en escalones hacia un llano con peñascos.
    "valle": {
        "size": [5000, 4200],
        "blocks": [
            [0, 0, 1700, 420], [0, 420, 900, 400], [3000, 0, 2000, 420], [3700, 420, 1300, 400], [4350, 820, 650, 500],
            [0, 3780, 1500, 420], [0, 3400, 700, 380], [3300, 3780, 1700, 420], [4000, 3380, 1000, 400], [4500, 2900, 500, 480],
            [1350, 1250, 300, 240], [2250, 850, 260, 220], [1500, 2750, 340, 260], [2550, 3050, 240, 300], [3300, 1250, 260, 260],
        ],
        "exits": {"cementerio": 2280, "cumbre": 1150, "encrucijada": 2650},
        "start": [2100, 2050],
        "room": [2900, 1950],
    },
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
        "room": [3030, 3180],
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


def exit_rect(edge, at, size):
    wide, high = size
    if edge in ("north", "south"):
        return [at, 0 if edge == "north" else high - 64, 240, 64]
    return [0 if edge == "west" else wide - 64, at, 64, 240]


def touches(rect, solid, margin):
    return (rect[0] - margin < solid[0] + solid[2] and solid[0] < rect[0] + rect[2] + margin
            and rect[1] - margin < solid[1] + solid[3] and solid[1] < rect[1] + rect[3] + margin)


def along(points, step):
    """La línea quebrada, con un punto cada `step`."""
    result = []
    for (ax, ay), (bx, by) in zip(points, points[1:]):
        parts = max(1, round(math.dist((ax, ay), (bx, by)) / step))
        result += [(ax + (bx - ax) * i / parts, ay + (by - ay) * i / parts) for i in range(parts)]
    return result + [tuple(points[-1])]


def exit_trail(name, edge, rect, floor, solids, busy=()):
    """Camino sinuoso desde el borde, con maleza a los lados y un cartel viejo (ADR 0107)."""
    dice = random.Random("camino_" + name)
    mouth = (rect[0] + rect[2] / 2, rect[1] + rect[3] / 2)
    # `d`, distancia al borde del mapa; `o`, desvío hacia un lado.
    place = {
        "north": lambda d, o: (mouth[0] + o, rect[1] + d), "south": lambda d, o: (mouth[0] + o, rect[1] + 64 - d),
        "west": lambda d, o: (rect[0] + d, mouth[1] + o), "east": lambda d, o: (rect[0] + 64 - d, mouth[1] + o),
    }[edge]
    first = dice.choice((-1, 1))

    def is_free(area, margin):
        inside = (floor[0] <= area[0] - margin and floor[1] <= area[1] - margin
                  and area[0] + area[2] + margin <= floor[0] + floor[2] and area[1] + area[3] + margin <= floor[1] + floor[3])
        return inside and not any(touches(area, solid, margin) for solid in solids)

    for length, sway in ((l, s * side) for l in (720, 600, 480, 380, 320) for s in (185, 150, 110, 70) if s < l * 0.27 for side in (first, -first)):
        bend = lambda d: 0 if d < 120 else sway * math.sin(2 * math.pi * (d - 120) / (length - 120))
        trail = [place(d, bend(d)) for d in [0] + [120 + (length - 120) * i / 12 for i in range(13)]]
        path = along(trail, 20)
        if all(is_free([x - 1, y - 1, 2, 2], 78) for x, y in path[7:]):
            break
    else:
        raise SystemExit(f"{name}: no cabe el camino")

    thickets = []
    # Donde empieza el camino no se cierra: tiene que poder entrarse desde varios lados.
    busy = [*busy, place(length + 30, 0), place(length + 130, 0)]

    def grow(d, off):
        size = (dice.randrange(84, 132, 4), dice.randrange(56, 88, 4))
        x, y = place(d, off)
        area = [round(x - size[0] / 2), round(y - size[1] / 2), *size]
        gap = min(math.hypot(max(area[0] - px, 0, px - area[0] - size[0]), max(area[1] - py, 0, py - area[1] - size[1])) for px, py in path)
        if gap < 66 or not is_free(area, 6) or any(touches(area, other, -22) for other in thickets):
            return False
        if touches(area, rect, 4) or any(math.dist(at, (x, y)) < 150 for at in busy):
            return False
        thickets.append(area)
        return True

    # Dos filas pegadas al camino, con huecos desiguales, y matas sueltas más lejos.
    for side in (-1, 1):
        d = 90 + dice.randrange(30)
        while d < length - 40:
            for off in [*range(104, 190, 8), *range(96, 240, 12)]:
                if grow(d + dice.randrange(-12, 12), bend(d) + side * off):
                    break
            if dice.random() < 0.85:
                grow(d + dice.randrange(-30, 30), bend(d) + side * dice.randrange(230, 340))
            d += dice.randrange(66, 92)
    for off in ((132, 100, 165, 200) + (-132, -100, -165, -200)):
        x, y = place(length + 10, bend(length) + off * first)
        if is_free([x - 14, y - 14, 28, 28], 14) and not any(touches([x - 60, y - 10, 120, 20], t, 0) for t in thickets):
            break
    else:
        x, y = place(length + 10, 105 * first)
    return {"trail": [[round(px), round(py)] for px, py in trail], "thickets": thickets, "sign_at": [round(x), round(y)]}


# Cómo es cada paso entre dos zonas (ADR 0109). Igual por los dos lados. El resto son senderos.
PASSAGES = {
    "tunel": [("archivo", "camara"), ("canon", "instalacion"), ("el_enchufe", "taller"), ("poligono", "ultima_ruta")],
    "cueva": [("camara", "canon"), ("atajo", "colmena"), ("asamblea", "colmena")],
    "escalera": [("archivo", "cumbre"), ("cumbre", "despliegue_cero"), ("cumbre", "el_enchufe"), ("paso", "taller")],
    "puente": [("cumbre", "valle"), ("despliegue_cero", "ultima_ruta"), ("camino", "poligono"), ("colmena", "encrucijada")],
    "tuberia": [("asamblea", "lonja"), ("asamblea", "desguace"), ("el_enchufe", "lonja")],
    "verja": [("cementerio", "valle"), ("cementerio", "gran_cruce")],
    "boca": [("camino", "gran_mercado"), ("gran_mercado", "lonja")],
    "cinta": [("desguace", "taller"), ("el_enchufe", "gran_mercado"), ("instalacion", "ultima_ruta")],
    "pasillo": [("antecamara", "instalacion"), ("antecamara", "encrucijada"), ("encrucijada", "gran_cruce")],
}


def passage_style(one, other):
    for style, pairs in PASSAGES.items():
        if tuple(sorted((one, other))) in pairs:
            return style
    return "sendero"


def lay_exit(name, corridor, floor, solids, busy=()):
    for old in ("facades", "walls", "sign"):
        corridor.pop(old, None)
    corridor.update(exit_trail(f"{name}_{corridor['to']}", corridor["edge"], corridor["rect"], floor, solids, busy))
    corridor["style"] = passage_style(name, corridor["to"])


class Ground:
    """Suelo libre alcanzable desde el inicio, y colocación sin amontonar."""

    def __init__(self, zone_id, plan, solids, keep_out):
        self.zone_id = zone_id
        self.size = plan["size"]
        self.random = random.Random("plano_" + zone_id)
        self.taken = []
        self.mines = []
        self.keep_out = keep_out
        self.solids = solids
        self.start = (int(plan["start"][0] // CELL), int(plan["start"][1] // CELL))
        self.free = {
            (cx, cy)
            for cx in range(self.size[0] // CELL) for cy in range(self.size[1] // CELL)
            if self.is_clear((cx + 0.5) * CELL, (cy + 0.5) * CELL, CLEAR)
        }
        assert self.start in self.free, f"{zone_id}: el inicio está tapado"
        self.reached = self.flood(self.free)
        self.cells = sorted(self.reached)

    def flood(self, free):
        reached = {self.start}
        queue = collections.deque([self.start])
        while queue:
            cx, cy = queue.popleft()
            for step in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                if step in free and step not in reached:
                    reached.add(step)
                    queue.append(step)
        return reached

    def reached_with(self, walls):
        """Casillas a las que se llegaría con estos muros de más."""
        shut = set()
        for x, y, w, h in walls:
            for cx in range(int((x - CLEAR) // CELL), int((x + w + CLEAR) // CELL) + 1):
                for cy in range(int((y - CLEAR) // CELL), int((y + h + CLEAR) // CELL) + 1):
                    if x - CLEAR < (cx + 0.5) * CELL < x + w + CLEAR and y - CLEAR < (cy + 0.5) * CELL < y + h + CLEAR:
                        shut.add((cx, cy))
        return self.flood(self.free - shut)

    def is_clear(self, x, y, margin):
        if not (margin + 20 <= x <= self.size[0] - margin - 20 and margin + 20 <= y <= self.size[1] - margin - 20):
            return False
        return not any(r[0] - margin < x < r[0] + r[2] + margin and r[1] - margin < y < r[1] + r[3] + margin for r in self.solids)

    def is_reached(self, at):
        return (int(at[0] // CELL), int(at[1] // CELL)) in self.reached

    def is_kept_out(self, x, y):
        return any(r[0] < x < r[0] + r[2] and r[1] < y < r[1] + r[3] for r in self.keep_out)

    def take(self, at):
        self.taken.append(at)

    def spot(self, half=(0, 0), away=(), far=0, aparts=(APART, 150, 110), steps=()):
        """Punto libre. `half` es lo que ocupa; `away`, sitios de los que se aleja al menos
        `far`; `steps`, otros puntos que también tienen que caber, contados desde él."""
        for apart in aparts:
            for _ in range(1500):
                cx, cy = self.random.choice(self.cells)
                at = [cx * CELL + CELL // 2, cy * CELL + CELL // 2]
                if any(math.dist(at, other) < apart for other in self.taken):
                    continue
                if any(math.dist(at, other) < 170 for other in self.mines) or any(math.dist(at, other) < far for other in away):
                    continue
                if self.is_kept_out(*at):
                    continue
                corners = [(at[0] + sx * half[0], at[1] + sy * half[1]) for sx in (-1, 0, 1) for sy in (-1, 0, 1)]
                corners += [(at[0] + dx, at[1] + dy) for dx, dy in steps]
                if not all(self.is_clear(x, y, 24) for x, y in corners):
                    continue
                self.take(at)
                return at
        raise SystemExit(f"{self.zone_id}: no queda sitio libre")

    def mine(self, start):
        at = self.spot((30, 30), [start], 450, (APART, 175))
        self.taken.pop()
        self.mines.append(at)
        return at

    def area(self, size, away=(), far=0):
        """Esquina de un rectángulo despejado, lo más lejos posible de `away`."""
        best, best_far = None, -1.0
        for _ in range(2500):
            cx, cy = self.random.choice(self.cells)
            corner = [cx * CELL, cy * CELL]
            across = [step * size[0] / 8 for step in range(9)]
            down = [step * size[1] / 8 for step in range(9)]
            middle = [corner[0] + size[0] / 2, corner[1] + size[1] / 2]
            distance = min([math.dist(middle, other) for other in away] or [0.0])
            if distance < far or distance <= best_far:
                continue
            if all(self.is_clear(corner[0] + dx, corner[1] + dy, CLEAR + 6) and not self.is_kept_out(corner[0] + dx, corner[1] + dy)
                   for dx in across for dy in down):
                best, best_far = corner, distance
                if not away:
                    break
        if best is None:
            raise SystemExit(f"{self.zone_id}: no cabe un área de {size}")
        return best


def moved(value, by):
    if isinstance(value[0], list):
        return [moved(one, by) for one in value]
    return [value[0] + by[0], value[1] + by[1]] + value[2:]


def loop(x, y):
    return [[x, y], [x, y + 340], [x + 350, y + 340], [x + 350, y]]


def apply(zone_id):
    plan = PLANS[zone_id]
    zone_path = ROOT / "data" / "zones" / f"{zone_id}.json"
    zone = json.loads(zone_path.read_text(encoding="utf-8"))
    case_path = ROOT / zone["case"].removeprefix("res://")
    case = json.loads(case_path.read_text(encoding="utf-8"))
    shape, hazards = zone["geometry"], zone["hazards"]
    wide, high = plan["size"]

    # El recinto del caso se muda entero: muros, puertas, guardias y lo que hay dentro o al lado.
    left, top = shape.get("room_at") or (min(w[0] for w in shape["walls"]), min(w[1] for w in shape["walls"]))
    by = [plan["room"][0] - left, plan["room"][1] - top]
    guards = [p for key in ("celadora_1_route", "celadora_2_route", "portero_route") for p in shape[key]]
    xs = [p[0] for p in guards] + [left, left + 480]
    around = [min(xs) - 60, top - 20, max(xs) - min(xs) + 120, 520]
    in_room = lambda p: around[0] <= p[0] <= around[0] + around[2] and around[1] <= p[1] <= around[1] + around[3]
    for key in ("celadora_1_route", "celadora_2_route", "portero_route"):
        shape[key] = moved(shape[key], by)
    if "camara_at" in shape:
        shape["camara_at"] = moved(shape["camara_at"], by)
    for door in case["doors"]:
        door["rect"] = moved(door["rect"], by)
    for noise in case["noises"]:
        noise["at"] = moved(noise["at"], by)
    recintos.lay_room(zone_id, shape, case, plan["room"])
    loose, rounds = [], {}
    meetings = {entry["npc"]: entry for entry in hazards.get("encounters", [])}
    for group in ("npcs", "evidence", "objects"):
        for entry in case[group]:
            if entry["id"] in meetings:
                rounds[entry["id"]] = entry
            elif entry["id"] in plan.get("fixed", {}):
                entry["pos"] = plan["fixed"][entry["id"]]
            elif in_room(entry["pos"]):
                entry["pos"] = moved(entry["pos"], by)
            else:
                loose.append(entry)

    zone["plan"] = 3
    shape["world_size"], shape["floor_rect"] = [wide, high], [0, 0, wide, high]
    shape["shape_blocks"] = plan["blocks"]
    shape["start"] = plan["start"]
    room = [around[0] + by[0], around[1] + by[1], around[2], around[3]]
    solids = plan["blocks"] + shape["walls"] + [door["rect"] for door in case["doors"]]
    busy = [plan["start"]] + plan.get("open_spots", []) + plan.get("save_points", []) + list(plan.get("fixed", {}).values())
    for value in plan.get("points", {}).values():
        busy += value if isinstance(value[0], list) else [value]
    for corner in plan.get("routes", {}).values():
        busy += loop(*corner)
    for key in ("celadora_1_route", "celadora_2_route", "portero_route"):
        busy += shape[key]
    for corridor in shape["corridors"]:
        corridor["rect"] = exit_rect(corridor["edge"], plan["exits"][corridor["to"]], plan["size"])
        lay_exit(zone_id, corridor, [0, 0, wide, high], solids + [room], busy)
    trails = [at for corridor in shape["corridors"] for at in along(corridor["trail"], 60)]
    solids += [area for corridor in shape["corridors"] for area in corridor["thickets"]]
    fixed_homes = [area for area in plan.get("homes", {}).values()]
    placed = recintos.place(zone_id, lambda s, k: Ground(zone_id, plan, s, k), solids, [room], busy + trails, fixed_homes)
    zone["short_missions"] = recintos.write(zone_id, placed)
    keep_out = [room]
    for _, site, at in placed:
        solids += [recintos.shifted(area, at) for area in site.walls + site.doors["D"] + site.doors["d"]]
        keep_out.append([at[0] - 40, at[1] - 40, site.size[0] + 80, site.size[1] + 80])
    ground = Ground(zone_id, plan, solids, keep_out)
    for key in ("celadora_1_route", "celadora_2_route", "portero_route"):
        for at in shape[key]:
            assert ground.is_reached(at), f"{zone_id}: {key} {at} no es alcanzable"
    ground.take(plan["start"])
    gates = []
    for corridor in shape["corridors"]:
        inside = corridor["trail"][-1]
        assert ground.is_reached(inside), f"{zone_id}: salida a {corridor['to']} cerrada"
        gates.append(inside)
        ground.take(corridor["sign_at"])
    # Nada suelto en medio de un camino.
    ground.taken += trails

    # Lo que el plano fija a mano.
    done = {"walls", "wall_skin", "room_at", "room_inside", "corridors", "world_size", "floor_rect", "shape_blocks", "start", "refugios", "open_spots", "save_points",
            "celadora_1_route", "celadora_2_route", "portero_route", "camara_at"}
    fixed = list(plan.get("fixed", {}).values()) + plan.get("open_spots", [])[1:] + plan.get("save_points", [])
    for key, value in plan.get("points", {}).items():
        assert key in shape, f"{zone_id}: {key} no existe"
        shape[key] = value
        done.add(key)
        fixed += value if isinstance(value[0], list) else [value]
    for key, corner in plan.get("routes", {}).items():
        shape[key] = loop(*corner)
        done.add(key)
        fixed += shape[key]
    for at in fixed:
        assert ground.is_reached(at), f"{zone_id}: {at} no es alcanzable"
        ground.take(at)

    # Los barrios, repartidos: lejos unos de otros, del inicio y del recinto.
    middle = [room[0] + room[2] / 2, room[1] + room[3] / 2]
    others = [plan["start"], middle]
    for race in zone["homes"]:
        home = zone["homes"][race]
        area = plan["homes"][race] if "homes" in plan else ground.area([400, 400], others) + [400, 400]
        assert all(ground.is_clear(area[0] + dx, area[1] + dy, 20) for dx in range(0, 401, 50) for dy in range(0, 401, 50)), f"{zone_id}: barrio tapado {area}"
        shape[home["area"]] = area
        shape[home["gate"]] = [area[0] + area[2] // 2, area[1] + area[3] // 2]
        done.update((home["area"], home["gate"]))
        others.append(shape[home["gate"]])

    # Puntos abiertos: el inicio y otros cuatro bien separados. Los de guardar, igual.
    spread = max(wide, high)
    for key, half in (("open_spots", (90, 90)), ("save_points", (40, 40))):
        if key in plan:
            shape[key] = plan[key]
            continue
        kept = [plan["start"]] if key == "open_spots" else []
        while len(kept) < len(shape[key]):
            for part in (0.36, 0.28, 0.2, 0.12, 0.05):
                try:
                    kept.append(ground.spot(half, kept + [plan["start"]], spread * part))
                    break
                except SystemExit:
                    continue
        shape[key] = kept

    for entry in meetings.values():
        if entry["route"] not in done:
            # Media ronda más lo que alcanza a ver: lejos de donde el jugador habla o guarda.
            stands = [[at[0] + mark[0], at[1] + mark[1]] for _, site, at in placed for mark in site.marks.values()]
            stands += [[room[0] + dx, room[1] + dy] for dx in (0, room[2]) for dy in (0, room[3] + 80)]
            x, y = ground.area([420, 60], gates + stands + shape["save_points"], 400)
            shape[entry["route"]] = [[x, y + 30], [x + 420, y + 30]]
            shape[entry["away"]] = ground.spot((60, 60), shape[entry["route"]], 700)
            ground.taken += along(shape[entry["route"]], 60)
            done.update((entry["route"], entry["away"]))
        rounds[entry["npc"]]["pos"] = shape[entry["route"]][0]
    if "drone" in hazards:
        x, y = ground.area([420, 420], [plan["start"]], 500)
        shape[hazards["drone"]["route"]] = [[x, y], [x + 420, y + 420]]
        done.add(hazards["drone"]["route"])
    mines = hazards.get("mines", {}).get("at")
    if mines:
        shape[mines] = [ground.mine(plan["start"]) for _ in shape[mines]]
        done.add(mines)
    if "mine_spots" in zone["variation"]:
        # Las minas de partida son también parte de los sitios posibles.
        extra = len(zone["variation"]["mine_spots"]) - len(shape[mines])
        zone["variation"]["mine_spots"] = shape[mines] + [ground.mine(plan["start"]) for _ in range(extra)]

    for entry in loose:
        entry["pos"] = ground.spot()
    for key in shape:
        value = shape[key]
        if key in done or not isinstance(value, list):
            continue
        if key in zone["variation"]["routes"] or (len(value) == 3 and value[0] == value[1] == value[2]):
            shape[key] = [plan["start"]] * 3 if key in zone["variation"]["routes"] and len(value) == 3 else loop(*ground.area([350, 340]))
        elif key.endswith("_route") or key.startswith("ruta_"):
            shape[key] = loop(*ground.area([350, 340], []))
        elif isinstance(value[0], list):
            shape[key] = [ground.spot((56, 56)) for _ in value]
        else:
            shape[key] = ground.spot((30, 30))
    if "refugios" in shape:
        shape["refugios"] = [[at[0] - 100, at[1] - 60, 200, 120] for at in (ground.spot((110, 70)) for _ in shape["refugios"])]
    routes = [shape[key] for key in zone["variation"]["routes"]]
    reach = max([0] + [abs(p[axis] - route[0][axis]) for route in routes for p in route for axis in (0, 1)]) + 30
    steps = [(p[0] - route[0][0], p[1] - route[0][1]) for route in routes for p in route]
    zone["variation"]["spots"] = [ground.spot((reach, reach), steps=steps) for _ in zone["variation"]["spots"]]

    for path, data in ((zone_path, zone), (case_path, case)):
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{zone_id}: {wide}×{high}, {len(ground.cells) * CELL * CELL / 1e6:.1f} M de suelo útil")
    lay_background(zone_id)


def lay_background(zone_id):
    """Los objetos de fondo, lo último: ocupan lo que haya quedado libre (ADR 0116)."""
    import objetos_fondo

    objetos_fondo.lay(zone_id)


def lay_first_city():
    """La primera ciudad tiene su plano en su escena: aquí solo se le ponen los caminos."""
    path = ROOT / "data" / "zones" / "despliegue_cero.json"
    zone = json.loads(path.read_text(encoding="utf-8"))
    shape = zone["geometry"]
    solids = shape["walls"] + shape["low_covers"] + [[x - 45, y - 45, 90, 90] for x, y in shape["rocas"] + shape["restos"]]
    busy = [at for key in ("ramon_route", "save_points", "open_spots", "mines") for at in shape[key]]
    busy += [[3780, y] for y in range(1060, 1600, 60)]  # El único paso entre las dos salidas del este.
    for corridor in shape["corridors"]:
        lay_exit("despliegue_cero", corridor, shape["floor_rect"], solids, busy)
    path.write_text(json.dumps(zone, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    lay_background("despliegue_cero")


if __name__ == "__main__":
    for name in sys.argv[1:] or [*PLANS, "despliegue_cero"]:
        if name == "despliegue_cero":
            lay_first_city()
        else:
            apply(name)
