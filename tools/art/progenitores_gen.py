#!/usr/bin/env python3
"""Los 15 progenitores con el estilo del protagonista (ADR 0087).

Todos comparten con él el trazo, la cara partida en dos mitades, la bufanda, el cinturón de
hebilla, las manazas con garras y las zapatillas. Cada uno añade su oficio, su silueta y la
parte del cuerpo que aportó al experimento (`docs/50_lore.md`, sección 13).

Uso: python tools/art/progenitores_gen.py [carpeta] [id ...]
Escribe cinco vistas por progenitor en `art/shared/progenitores/`. Sin servicios externos."""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from figura_gen import GIROS, Lienzo, curva, elipse, fleco, forma, linea, mano, talla  # noqa: E402
from protagonist_gen import (  # noqa: E402
    CREAM, CYAN, FUR, FUR_D, FUR_L, GOLD, GOLD_D, INK, LILAC, LILAC_D, LILAC_L, MAG, MAG_D,
    NAVY, NAVY_L, OLIVE, OLIVE_D, PURP, PURP_L, RUST, SKIN, SKIN_D, WHITE, mixh,
)

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "art" / "shared" / "progenitores"
NOTA = "Dibujo propio generado con tools/art/progenitores_gen.py (ADR 0087). Registro: art/shared/progenitores/ORIGEN.md"
## Alto de cada figura dentro del lienzo, de los pies a lo más alto. Lo usa
## `ProgenitorCatalog.VISUAL_SCALE` para la altura en la partida.
ALTURA = 466
BUTANO = "#f08a20"
PAPEL = "#f6e7c8"
CUERO = "#5d4a38"


def claro(c, t=0.35):
    return mixh(c, WHITE, t)


def oscuro(c, t=0.45):
    return mixh(c, INK, t)


def deg(c, a=0.2, b=0.4):
    return (claro(c, a), oscuro(c, b))


def bajo_ropa(v, x):
    """Las piernas van siempre por debajo de faldones y abrigos, y la cercana tapa a la otra."""
    return -90 + 0.25 * v.fondo(x, 0)


# Piezas comunes ------------------------------------------------------------------------
def zapatilla(v, x, z, lado, color=NAVY, suela=CREAM, tam=1.0, h=0.0):
    tam *= 1.22
    g = math.radians((12 + 22 * abs(math.cos(v.a))) * lado)

    def q(a, b, c):
        """a: hacia la puntera; b: hacia fuera; c: altura."""
        a, b = a * tam, b * tam
        return (x + a * math.sin(g) + b * math.cos(g), h + c * tam / 0.8, z + a * math.cos(g) - b * math.sin(g))

    planta = [(120, -30), (128, 0), (120, 30), (60, 56), (-40, 46), (-66, 20), (-66, -20), (-40, -46), (60, -56)]
    capa = v.casco([q(a, b, c) for a, b in planta for c in (0, 40)], (suela, mixh(suela, "#8a5a50", 0.45)), 6, fondo=bajo_ropa(v, x) + 2)
    capa.append(linea([v.p(*q(a, b, 7)) for a, b in planta if v.fondo(*q(a, b, 0)[::2]) > v.fondo(x, z) - 8], PURP_L, 7))
    alto = [(92, -26), (96, 0), (92, 26), (50, 46), (-40, 40), (-58, 0), (-40, -40), (50, -46)]
    capa = v.casco([q(a, b, 40) for a, b in alto] + [q(a, b, 78) for a, b in ((56, -24), (56, 24))] + [q(a, b, 150) for a, b in ((14, -36), (14, 36), (-50, -34), (-50, 34))], (claro(color, 0.18), color), 6, fondo=bajo_ropa(v, x) + 3)
    if not v.detras:
        for a, c in ((66, 70), (44, 92)):
            capa.append(linea([v.p(*q(a, -26, c)), v.p(*q(a + 4, 26, c))], suela, 10))
        capa.append(forma([v.p(*q(a, b, c)) for a, b, c in ((20, -34, 118), (20, 34, 118), (16, 38, 156), (16, -38, 156))], (suela, mixh(suela, "#e8a0b0", 0.7)), 4))


def pierna(v, lado, color=NAVY_L, cadera=470, x=62, ancho=(56, 50, 40), rodilla=None, zapato=True, **kw):
    puntos = [(x * lado, cadera, 0), ((x + 24) * lado, cadera * 0.56, 14), ((x + 34) * lado, 120, 0)]
    capa = v.tramo(puntos, ancho, deg(color, 0.12, 0.5), 6, fondo=bajo_ropa(v, x * lado))
    if rodilla and not v.detras:
        a, b = v.p(puntos[1][0], puntos[1][1], 50)
        capa.append(forma([(a + p, b + q) for p, q in elipse(0, 0, 34, 38)], deg(rodilla), 5))
        capa.append(forma([(a + p, b + q) for p, q in elipse(0, 0, 14, 16)], INK, 0))
    if zapato:
        zapatilla(v, (x + 36) * lado, 0, lado, **kw)


def torso(v, color=NAVY, alto=(710, 455), ancho=(150, 132, 112), hondo=0.72, sesgo=0.0):
    a, b = alto
    t = v.torneado([(a, ancho[0] * 0.8), (a - 40, ancho[0]), ((a + b) / 2, ancho[1]), (b, ancho[2])], deg(color, 0.16, 0.45), 7, hondo=hondo, sesgo=sesgo)
    return t


def cinturon(v, h=478, w=118, color="#2c2340", hebilla=GOLD, hondo=0.76):
    c = v.torneado([(h + 28, w), (h - 28, w + 4)], color, 6, hondo=hondo, sesgo=8)
    for x in (-70, 70):
        c.pega([(x - 14, h + 24), (x + 14, h + 24), (x + 14, h - 24), (x - 14, h - 24)], hebilla)
    c.pega([(-38, h + 34), (38, h + 34), (40, h - 36), (-40, h - 36)], (hebilla, oscuro(hebilla)), 6)
    c.pega([(-20, h + 18), (20, h + 18), (22, h - 20), (-22, h - 20)], "#2c2340")
    c.raya([(-24, h - 1), (24, h - 1)], hebilla, 9)
    return c


def faldon(v, color, alto=470, bajo=285, w0=120, w1=150, picos=5, roto=RUST, hondo=0.8, sesgo=4):
    """Taparrabos de tela rota, como el del protagonista."""
    e = math.sqrt(math.cos(v.a) ** 2 + (hondo * math.sin(v.a)) ** 2)
    corte = []
    for i in range(picos + 1):
        x = -w1 + 2 * w1 * i / picos
        corte.append((x * e, -talla(bajo + 46 + 10 * (i % 3))))
        if i < picos:
            corte.append(((x + w1 / picos) * e, -talla(bajo - 30 * ((i * 5) % 3))))
    capa = v.capa(sesgo)
    capa.append(forma([(-w0 * e, -talla(alto))] + corte + [(w0 * e, -talla(alto))], (color, oscuro(color)), 5))
    if roto:
        tira = [((-w1 + 2 * w1 * i / 6) * e * 0.985, -talla(bajo + 84 + 12 * (i % 2))) for i in range(7)]
        capa.append(forma(tira + corte[::-1], (roto, oscuro(roto)), 0))
        capa.append(forma([(-w0 * e, -talla(alto))] + corte + [(w0 * e, -talla(alto))], "none", 5))
    return capa


def bufanda(v, color=MAG, h=700, w=150, cola=True, hondo=0.8):
    hondo_c = mixh(color, PURP, 0.75)
    b = v.torneado([(h + 58, w * 0.72), (h + 24, w), (h - 20, w * 0.98), (h - 62, w * 0.6), (h - 92, w * 0.2)], (color, hondo_c), 7, hondo=hondo, sesgo=16)
    raya = mixh(color, INK, 0.5)
    for d, g in ((22, 6), (-8, 6), (-38, 5)):
        b.raya([(x, h + d - 34 * (1 - (x / w) ** 2)) for x in range(int(-w * 0.9), int(w * 0.91), 15)], raya if d < 20 else claro(color, 0.25), g)
        b.raya([(x, h + d - 12 * (1 - (x / w) ** 2)) for x in range(int(-w * 0.9), int(w * 0.91), 15)], raya if d < 20 else claro(color, 0.25), g, nuca=True)
    if cola:
        x, y = -w * 0.55, h - 30
        capa = v.casco([(x - 26, y, -60), (x + 26, y, -66), (x + 34, y - 150, -110), (x - 40, y - 170, -110)], (hondo_c, color), 6, sesgo=-20)
        capa.append(linea([v.p(x, y - 20, -64), v.p(x - 4, y - 140, -108)], raya, 5))
    return b


def brazo(v, lado, codo, muneca, color=PURP, hombro=(140, 670, 0), ancho=(44, 40, 34), placa=LILAC_L,
          hombrera=None, fleco_c=None, piel=None, unas=CREAM, tam=0.95, giro=0.0, sesgo=26, manos=True, adorno=GOLD):
    s = (hombro[0] * lado, hombro[1], hombro[2])
    c = (codo[0] * lado, codo[1], codo[2])
    m = (muneca[0] * lado, muneca[1], muneca[2])
    f = (v.fondo(s[0], s[2]) + v.fondo(m[0], m[2])) / 2 + (0 if v.detras else sesgo)
    if fleco_c:
        a = v.cartel(c[0], c[1] - 18, c[2], [fleco(100, 32, claro(fleco_c, 0.2), oscuro(fleco_c))])
        v.capas[-1] = (f - 1, v.capas[-1][1], a)
    capa = v.tramo([s, c, m], ancho, deg(color, 0.22, 0.45), 6, fondo=f)
    (cx, cy), (mx, my) = v.p(*c), v.p(*m)
    if placa:
        largo = math.hypot(mx - cx, my - cy) or 1.0
        dx, dy = (mx - cx) / largo, (my - cy) / largo
        if largo > 50:
            def q(t, n):
                return (cx + dx * largo * t - dy * n, cy + dy * largo * t + dx * n)
            capa.append(forma([q(0.2, -24), q(0.55, -22), q(0.55, 14), q(0.2, 18)], placa, 4))
            capa.append(forma([q(0.66, -24), q(0.86, -22), q(0.86, 22), q(0.66, 24)], WHITE, 4))
            capa.append(forma([q(0.3, -10), q(0.46, -10), q(0.46, 4), q(0.3, 5)], adorno, 0))
    if hombrera:
        x, y = v.p(s[0] + 6 * lado, s[1] - 14, s[2])
        k = max(0.65, abs(math.cos(v.a)))
        capa.append(forma([(x + a * lado * k, y + b) for a, b in ((-52, -32), (4, -54), (50, -30), (70, 14), (44, 8), (40, 42), (14, 22), (-14, 46), (-46, 22))], deg(hombrera, 0.15, 0.35), 6))
    if manos:
        g = mano(v, m[0], m[1] - 22, m[2], lado, giro * lado, tam, piel, unas)
        v.capas[-1] = (f + 1, v.capas[-1][1], g)
    return m


def oreja(v, x, h, color, dentro=MAG_D, tam=1.0, punta=1.0):
    lado = 1 if x > 0 else -1
    forma_o = [(0, -34), (62 * punta, -52), (52, 6), (0, 44)]
    dentro_o = [(8, -18), (44 * punta, -36), (34, 0), (6, 24)]
    ancho = math.cos(v.a)
    k = lado * tam * (ancho if abs(ancho) > 0.35 else -0.75 * lado)
    v.cartel(x, h, -8, [forma([(a * k, b * tam) for a, b in forma_o], deg(color, 0.1, 0.3), 6), forma([(a * k, b * tam) for a, b in dentro_o], dentro, 0)], sesgo=-30 if abs(ancho) > 0.35 else 60)


def hocico(v, h, color, z=105, w=62, alto=44, boca=INK, nariz=True, mitad=None, gesto=0):
    """Morro que sobresale: es lo que da perfil a la cara."""
    m = v.torneado([(h + alto, w * 0.5), (h + alto * 0.6, w * 0.86), (h, w), (h - alto * 0.7, w * 0.8), (h - alto, w * 0.45)], (claro(color, 0.2), color), 5, z=z, mitades=None if mitad is None else ((claro(color, 0.2), color), (claro(mitad, 0.2), mitad)))
    if nariz:
        m.pega([(-20, h + alto * 0.95), (20, h + alto * 0.95), (24, h + alto * 0.6), (0, h + alto * 0.4), (-24, h + alto * 0.6)], INK)
    m.raya([(-46, h - 20 + gesto), (-24, h - 10), (4, h - 14), (46, h - 6 - gesto)], boca, 8)
    return m


def cabeza(v, perfil, vivo, maquina, hondo=0.95, sesgo=30, z=0.0):
    """Mitad viva y mitad máquina, como la del protagonista."""
    return v.torneado(perfil, vivo, 7, z=z, hondo=hondo, sesgo=sesgo, mitades=(vivo, maquina))


def grietas(c, h, w, color=NAVY):
    """Las juntas de las placas en la mitad mecánica, por delante y por la nuca."""
    for nuca in (False, True):
        c.raya([(w * 0.1, h + 120), (w * 0.4, h + 70), (w * 0.85, h + 45)], color, 5, nuca)
        c.raya([(w * 0.4, h + 70), (w * 0.22, h + 20)], color, 5, nuca)
    c.raya([(w * 0.3, h - 20), (w * 0.62, h - 60)], color, 5, True)


def melena(v, h, w, puas, color, fondo=-6.0, z=0.0, ancho=34):
    """Mechones alrededor de la cabeza: [(grados, subida, largo)], 0 grados al frente."""
    lista = []
    for g, sube, largo in puas:
        a = math.radians(g)
        x, y = math.sin(a), math.cos(a)
        lista.append(((x * w * 0.7, h, z + y * w * 0.7), (x * (w + largo), h + sube, z + y * (w + largo)), ancho))
    return v.puas(lista, color, 7, fondo)


def tornillos(t, puntos, color=GOLD, r=8):
    for x, h in puntos:
        t.pega(elipse(x, h, r, r), color, 2)
        t.pega(elipse(-x, h, r, r), color, 2, nuca=True)


CRANEO = [(1075, 60), (1050, 112), (980, 146), (900, 150), (830, 128), (770, 84), (748, 50)]


# Los quince ------------------------------------------------------------------------------
def ramon(v):
    """Mantenimiento: gorra de butano, bigotón, mono azul y llave inglesa. Mantuvo el cuerpo unido."""
    ambar, azul = "#e0a040", "#0a6aa8"
    for s in (-1, 1):
        pierna(v, s, azul, x=70, ancho=(66, 56, 48), rodilla=GOLD if s > 0 else None)
    t = torso(v, "#4a2a6a", ancho=(172, 172, 150), hondo=0.85)
    t.pega([(-92, 640), (92, 640), (120, 460), (-120, 460)], deg(azul, 0.2, 0.3), 6)
    for s in (-1, 1):
        t.pega([(s * 92, 640), (s * 62, 640), (s * 92, 712), (s * 122, 712)], azul, 5)
        t.pega(elipse(s * 76, 632, 14, 14), GOLD, 4)
        t.pega([(s * 150, 712), (s * 100, 712), (s * 20, 470), (s * 70, 470)], azul, 5, nuca=True)
    t.pega([(-60, 600), (60, 600), (54, 530), (-54, 530)], oscuro(azul, 0.3), 5)
    t.pega([(-30, 652), (-12, 652), (-12, 580), (-30, 580)], LILAC_L, 4)
    t.pega([(8, 640), (28, 640), (28, 580), (8, 580)], BUTANO, 4)
    cinturon(v, 470, 154, CUERO, hondo=0.88)
    v.cartel(-120, 440, 60, [forma([(-34, -10), (34, -10), (28, 66), (-28, 66)], deg(CUERO), 6), linea([(-28, 14), (28, 14)], GOLD_D, 6)])
    brazo(v, -1, (230, 560, 10), (225, 420, 60), "#4a2a6a", (160, 670, 0), (56, 48, 44), LILAC_L, ambar, PURP, tam=1.1)
    m = brazo(v, 1, (235, 570, 10), (250, 440, 80), "#4a2a6a", (160, 670, 0), (56, 48, 44), WHITE, ambar, PURP, tam=1.1)
    acero = (LILAC_L, LILAC_D)
    v.cartel(m[0] + 10, m[1] - 40, 84, [forma([(-16, -190), (16, -190), (20, 90), (-20, 90)], acero, 6), forma([(-18, -180), (-62, -214), (-58, -276), (-26, -300), (-26, -244), (22, -244), (22, -300), (56, -276), (60, -214), (18, -180)], acero, 6)], ancho=0.5 + 0.5 * abs(math.cos(v.a)), sesgo=6)
    bufanda(v, MAG, 706, 160, cola=False)
    oreja(v, -146, 900, ambar, tam=1.1)
    oreja(v, 146, 900, LILAC, tam=1.0)
    c = cabeza(v, [(1040, 90), (1000, 140), (920, 160), (840, 150), (770, 104), (745, 60)], (claro(ambar, 0.15), "#a05a24"), (LILAC_L, LILAC_D))
    grietas(c, 850, 160)
    c.ojo(-66, 926, 1.05)
    c.optica(70, 922, 1.12, "#ffd400", "#8a5a00")
    c.raya([(30, 980), (72, 1000), (118, 976)], INK, 12)
    c.raya([(-120, 860), (-100, 836)], FUR_D, 6)
    # Bigote: dos mechones que salen de la nariz.
    v.torneado([(905, 16), (880, 32), (850, 36), (834, 18)], deg("#d98a4a", 0.15, 0.3), 5, z=150)
    for s in (-1, 1):
        v.casco([(s * 4, 846, 162), (s * 40, 852, 156), (s * 112, 812, 122), (s * 134, 768, 104), (s * 92, 776, 128), (s * 30, 796, 158), (s * 2, 816, 164)], (NAVY_L, INK), 5, sesgo=12)
    # Gorra de obra.
    g = v.torneado([(1122, 60), (1108, 116), (1060, 152), (1002, 160)], (BUTANO, "#b8480c"), 7, hondo=0.98, sesgo=36)
    g.raya([(-150, 1016), (150, 1016)], "#b8480c", 10).raya([(-150, 1016), (150, 1016)], "#b8480c", 10, nuca=True)
    g.pega([(-46, 1090), (46, 1090), (42, 1040), (-42, 1040)], NAVY, 5).pega([(-28, 1078), (28, 1078), (26, 1052), (-26, 1052)], CYAN)
    v.casco([(-130, 1020, 90), (130, 1020, 90), (-90, 1024, 216), (90, 1024, 216), (0, 1024, 234), (0, 1040, 150)], (BUTANO, "#8f3a0c"), 6, sesgo=6)


def contestador(v):
    """IA vieja: un contestador por cabeza, con dos bobinas por ojos y la cinta por bufanda."""
    azul = "#3f7fd0"
    for s in (-1, 1):
        pierna(v, s, "#1f3a78", x=60, ancho=(44, 34, 34), rodilla=LILAC)
    faldon(v, "#2a4a8a", bajo=330, roto=MAG_D)
    t = torso(v, azul, ancho=(150, 140, 112))
    for r, c in ((62, NAVY), (50, LILAC_D), (36, NAVY), (20, CYAN)):
        t.pega(elipse(0, 586, r, r), c, 4 if r == 62 else 0)
    for h in (640, 600, 560):
        t.raya([(-60, h), (60, h)], LILAC_L, 9, nuca=True)
    tornillos(t, [(-110, 650), (110, 650), (-96, 530), (96, 530)])
    cinturon(v, 474, 118)
    brazo(v, -1, (220, 590, 0), (200, 440, 50), "#24407f", placa=LILAC_L, hombrera=azul, fleco_c=PURP)
    # La otra mano sostiene el auricular.
    m = brazo(v, 1, (236, 610, 30), (214, 760, 90), "#24407f", placa=WHITE, hombrera=azul, fleco_c=PURP, giro=180)
    v.cartel(m[0] + 14, m[1] + 30, 100, [forma([(-20, -110), (20, -110), (20, 90), (-20, 90)], deg(MAG), 6), forma([(-58, -140), (26, -146), (26, -88), (-50, -84)], deg(MAG), 6), forma([(-58, 60), (26, 64), (26, 122), (-50, 118)], deg(MAG), 6)], ancho=0.55 + 0.45 * math.cos(v.a), sesgo=10)
    # Cinta suelta en vez de bufanda.
    b = bufanda(v, "#7a3a2a", 704, 150)
    b.raya([(x, 668 - 0.0012 * x * x) for x in range(-130, 131, 20)], CYAN, 4)
    # Cabeza: caja con dos bobinas.
    x, z, a, b = 176, 112, 1000, 770
    tapa = (claro(azul, 0.45), claro(azul, 0.1))
    frente = (claro(azul, 0.25), oscuro(azul, 0.2))
    lado = (azul, oscuro(azul, 0.5))
    ranuras = [("linea", [(x, 940 - i * 32, 70), (x, 940 - i * 32, -70)], NAVY, 9) for i in range(5)]
    otras = [("linea", [(-x, 940 - i * 32, 70), (-x, 940 - i * 32, -70)], NAVY, 9) for i in range(5)]
    atras = [("linea", [(-110, 940 - i * 40, -z), (110, 940 - i * 40, -z)], NAVY, 9) for i in range(4)]
    v.caras([
        ([(-x, a, -z), (x, a, -z), (x, a, z), (-x, a, z)], tapa, []),
        ([(x, a, z), (x, a, -z), (x, b, -z), (x, b, z)], lado, ranuras),
        ([(-x, a, -z), (-x, a, z), (-x, b, z), (-x, b, -z)], lado, otras),
        ([(x, a, -z), (-x, a, -z), (-x, b, -z), (x, b, -z)], lado, atras),
        ([(-x, a, z), (x, a, z), (x, b, z), (-x, b, z)], frente, [
            ("poli", [(-140, 972, z), (140, 972, z), (150, 866, z), (-150, 866, z)], NAVY, 5),
            ("linea", [(-80, 880, z), (80, 880, z)], "#a8603a", 8),
            ("poli", [(-70, 846, z), (70, 846, z), (58, 792, z), (-58, 792, z)], INK, 4),
            *[("poli", [(-60 + i * 24, 844, z), (-40 + i * 24, 844, z), (-50 + i * 24, 818, z)], PAPEL, 0) for i in range(5)],
            ("poli", [(92, 836, z), (128, 836, z), (128, 806, z), (92, 806, z)], "#ff2b3a", 4),
            ("poli", [(-128, 836, z), (-92, 836, z), (-92, 806, z), (-128, 806, z)], GOLD, 4)])], sesgo=60)
    if not v.detras:
        k = max(0.3, math.cos(v.a))
        for s in (-1, 1):
            vivo = s < 0
            formas = [forma(elipse(0, 0, 60, 60), (CREAM, "#b8905a") if vivo else (LILAC_L, LILAC_D), 6)]
            for i in range(3):
                g = math.radians(20 + 120 * i)
                formas.append(forma(elipse(40 * math.cos(g), 40 * math.sin(g), 11, 11), NAVY, 0))
            if vivo:
                formas += [forma(elipse(0, 0, 26, 24), WHITE, 5), forma(elipse(5, 3, 11, 13), INK, 0)]
                formas += [forma([(-66, -58), (0, -48), (52, -22), (46, -4), (-14, -26), (-62, -34)], INK, 0)]
            else:
                formas += [forma(elipse(0, 0, 28, 28), NAVY, 4), forma(elipse(0, 0, 20, 20), CYAN, 0), forma(elipse(0, 0, 9, 9), WHITE, 0)]
            for f in formas:
                f["q"] = [(p * k, q) for p, q in f["q"]]
            v.cartel(s * 86, 926, z, formas, sesgo=70)
    v.tramo([(120, 1000, -40), (140, 1070, -50), (120, 1130, -60)], (7, 6, 5), LILAC, 4, sesgo=70)
    v.cartel(120, 1136, -60, [forma(elipse(0, 0, 18, 18), MAG, 5)], sesgo=72)


def biela(v):
    """Las articulaciones: esqueleto de bielas, sonrisa de anuncio y una rodilla descomunal."""
    plata, oro = "#c0c4d0", GOLD
    for s in (-1, 1):
        puntos = [(54 * s, 560, 0), (96 * s, 330, 30), (74 * s, 110, 0)]
        v.tramo(puntos, (24, 22, 24), (WHITE, LILAC_D), 6, fondo=bajo_ropa(v, 54 * s))
        r = 74 if s > 0 else 40
        x, y = v.p(96 * s, 330, 60)
        capa = v.capa(bajo_ropa(v, 78 * s) + 4)
        capa.append(forma([(x + a, y + b) for a, b in elipse(0, 0, r, r)], (oro, GOLD_D) if s > 0 else deg(plata, 0.3, 0.5), 7))
        for i in range(6 if s > 0 else 0):
            g = i * math.tau / 6
            capa.append(forma([(x + a, y + b) for a, b in elipse(52 * math.cos(g), 52 * math.sin(g), 9, 9)], INK, 0))
        capa.append(forma([(x + a, y + b) for a, b in elipse(0, 0, r * 0.45, r * 0.45)], (LILAC_L, LILAC_D), 5))
        capa.append(forma([(x + a, y + b) for a, b in elipse(0, 0, r * 0.2, r * 0.2)], CYAN if s > 0 else INK, 0))
        zapatilla(v, 78 * s, 0, s, NAVY, CREAM)
    faldon(v, OLIVE, 588, 430, 96, 124, picos=5, hondo=0.8)
    # Costillas de máquina sobre un émbolo.
    v.tramo([(0, 560, 0), (0, 760, 0)], (30, 30), (LILAC_L, LILAC_D), 6)
    for h, w in ((752, 138), (708, 130), (664, 112), (624, 92)):
        cos = v.torneado([(h + 16, w * 0.94), (h, w), (h - 16, w * 0.94)], (WHITE, "#8088a8"), 6, hondo=0.7, sesgo=2)
        cos.pega([(-16, h + 14), (16, h + 14), (16, h - 14), (-16, h - 14)], NAVY)
    cinturon(v, 582, 96, CUERO, hondo=0.8)
    for s in (-1, 1):
        c, m = ((250, 640, 0), (290, 470, 40)) if s < 0 else ((262, 700, 10), (330, 830, 50))
        brazo(v, s, c, m, plata, (142, 748, 0), (22, 22, 20), None, None, piel="#8088a8", unas=WHITE, tam=0.9, giro=0 if s < 0 else 190)
        for q, r in (((142 * s, 748, 14), 36), ((c[0] * s, c[1], c[2] + 14), 32)):
            x, y = v.p(*q)
            capa = v.capa(v.fondo(q[0], q[2]) + 34)
            capa.append(forma([(x + a, y + b) for a, b in elipse(0, 0, r, r)], (oro, GOLD_D), 6))
            capa.append(forma([(x + a, y + b) for a, b in elipse(0, 0, r * 0.4, r * 0.4)], INK, 0))
    bufanda(v, MAG, 800, 112)
    P = [(1136, 56), (1112, 104), (1050, 128), (980, 126), (930, 100), (880, 92), (850, 62)]
    c = cabeza(v, P, (WHITE, "#a8a498"), (LILAC_L, LILAC_D))
    grietas(c, 960, 128)
    c.pega(elipse(-56, 1010, 42, 40), INK)
    c.pega(elipse(-50, 1008, 13, 13), "#ff6a00")
    c.pega([(-104, 1066), (-10, 1048), (-8, 1030), (-100, 1044)], INK)
    c.optica(58, 1010, 0.95)
    c.pega([(-12, 968), (12, 968), (18, 940), (-18, 940)], INK)
    c.pega([(-88, 934), (-40, 922), (40, 922), (88, 940), (76, 876), (40, 866), (-40, 866), (-76, 872)], INK, 3)
    for i in range(7):
        x = -72 + i * 21
        c.pega([(x, 926), (x + 17, 926), (x + 16, 900), (x + 1, 900)], oro if i == 4 else WHITE)
        c.pega([(x + 2, 896), (x + 16, 896), (x + 15, 874), (x + 3, 874)], WHITE)
    v.torneado([(1158, 20), (1128, 34)], (oro, GOLD_D), 5, sesgo=40)
    for s in (-1, 1):
        v.cartel(132 * s, 980, 0, [forma(elipse(0, 0, 26, 30), (oro, GOLD_D), 6), forma(elipse(0, 0, 10, 12), INK, 0)], ancho=0.5 + 0.5 * abs(math.sin(v.a)), sesgo=-20 if abs(math.cos(v.a)) > 0.4 else 60)


def pliegue_oculto(v):
    """Papel doblado que niega existir: media figura es solo la línea de recortar."""
    lila, luz = "#a890e8", "#e8dcff"
    zapatilla(v, -70, 0, -1, "#4a3a8a", CREAM)
    v.tramo([(-56, 420, 0), (-70, 270, 14), (-66, 110, 0)], (52, 44, 38), deg("#4a3a8a"), 6, fondo=bajo_ropa(v, -56))
    # La pierna que no existe.
    hueco = v.capa(bajo_ropa(v, 70))

    def fantasma(pts, capa, cerrado=True):
        q = pts + pts[:1] if cerrado else pts
        capa.append(forma(pts, CYAN, 0, alfa=0.14))
        for (ax, ay), (bx, by) in zip(q, q[1:]):
            n = max(1, round(math.hypot(bx - ax, by - ay) / 34))
            for i in range(n):
                t0, t1 = i / n, (i + 0.55) / n
                capa.append(linea([(ax + (bx - ax) * t0, ay + (by - ay) * t0), (ax + (bx - ax) * t1, ay + (by - ay) * t1)], CYAN, 9))

    fantasma([v.p(*q) for q in ((40, 420, 0), (104, 420, 0), (112, 130, 0), (110, 100, 60), (170, 40, 110), (150, 0, 120), (46, 0, 0), (50, 130, 0))], hueco)

    # Capa de pliegues: cada lámina tiene un claro y un oscuro.
    def lamina(pts, c, sesgo=0.0):
        capa = v.capa(sum(v.fondo(p[0], p[2]) for p in pts) / len(pts) + sesgo)
        capa.append(forma([v.p(*p) for p in pts], c, 6))
        return capa

    v.casco([(-130, 700, 0), (110, 700, 0), (-190, 330, -20), (120, 380, -20), (0, 690, 80), (-40, 300, 96), (0, 690, -80), (-30, 300, -96)], (mixh(lila, luz, 0.3), oscuro(lila, 0.45)), 7, sesgo=-6)
    lamina([(0, 700, 84), (-140, 690, 20), (-196, 330, 0), (-40, 300, 98)], (luz, lila), 30)
    lamina([(0, 700, 84), (110, 690, 20), (122, 380, 0), (-40, 300, 98)], (lila, "#4a3a8a"), 28)
    lamina([(-20, 640, 92), (60, 520, 80), (-26, 440, 100), (-96, 520, 80)], (WHITE, luz), 50)
    lamina([(-20, 640, 92), (60, 520, 80), (-26, 440, 100)], (lila, oscuro(lila)), 51)
    lamina([(0, 700, -84), (140, 690, -10), (120, 380, -10), (-30, 300, -98)], (lila, "#4a3a8a"), 28)
    lamina([(0, 700, -84), (-140, 690, -10), (-196, 330, -10), (-30, 300, -98)], (luz, lila), 28)
    # Brazo con sello; el otro es otra línea de puntos.
    brazo(v, -1, (246, 600, 10), (270, 450, 60), lila, (130, 676, 0), (46, 38, 32), WHITE, luz, None, piel="#7a62c8", unas=WHITE)
    capa = v.capa(v.fondo(200, 40) + 10)
    fantasma([v.p(*q) for q in ((110, 700, 0), (230, 640, 10), (300, 780, 50), (290, 850, 60), (230, 850, 60), (200, 720, 10), (110, 630, 0))], capa)
    bufanda(v, MAG, 716, 140)
    # Cabeza: cucurucho de papel con la cara en sombra.
    base = [(-150, 800, 40), (150, 800, 40), (0, 760, 130), (-110, 790, -100), (110, 790, -100)]
    v.casco(base + [(-60, 1090, -50), (-100, 960, 60), (100, 960, 60)], (lila, "#5a48a8"), 7, sesgo=30)
    lamina([(-60, 1092, -50), (150, 800, 40), (0, 760, 130)], (lila, "#5a48a8"), 40)
    lamina([(-60, 1092, -50), (0, 760, 130), (-150, 800, 40)], (luz, lila), 40)
    lamina([(-60, 1092, -50), (-150, 800, 40), (-230, 1010, -80)], (WHITE, lila), 20)
    lamina([(-60, 1092, -50), (110, 790, -100), (-110, 790, -100)], (luz, lila), 34)
    if not v.detras:
        cara = lamina([(-18, 950, 74), (110, 836, 76), (0, 776, 136), (-112, 836, 76)], INK, 60)
        for x, c in ((-46, WHITE), (46, CYAN)):
            q = [v.p(x + a, b, 118 - abs(x + a) * 0.5) for a, b in elipse(0, 852, 24, 15 if x < 0 else 20)]
            cara.append(forma(q, c, 0))
            cara.append(forma([v.p(x + a, b, 118 - abs(x + a) * 0.5) for a, b in elipse(4, 850, 9, 10)], INK if x < 0 else WHITE, 0))
    v.cartel(-230, 1010, -80, [forma([(-14, -10), (14, -10), (10, 20), (-10, 20)], GOLD, 4)], sesgo=22)


def papel_cebolla(v):
    """El protocolo en papel cebolla: cabeza de cebolla llorosa y ropa que se transparenta."""
    hueso, capa_c = "#d8cf9a", "#b8a468"
    for s in (-1, 1):
        pierna(v, s, "#6f6a58", x=56, ancho=(40, 34, 32))
    v.torneado([(480, 100), (380, 150), (250, 178)], (PAPEL, hueso), 5, hondo=0.85, sesgo=-2, alfa=0.72)
    faldon(v, hueso, 480, 340, 104, 150, roto=mixh(hueso, "#a06a90", 0.35))
    t = torso(v, "#a89c68", ancho=(134, 124, 104))
    for h in (650, 600, 550, 510):
        t.raya([(-120, h + 8), (0, h - 12), (120, h + 8)], PAPEL, 7).raya([(-120, h + 8), (0, h - 12), (120, h + 8)], PAPEL, 7, nuca=True)
    t.pega([(-66, 640), (58, 652), (70, 506), (-54, 494)], (WHITE, PAPEL), 5)
    for i in range(5):
        t.raya([(-42, 616 - i * 20), (40 - 16 * (i % 2), 622 - i * 20)], LILAC_D, 6)
    t.pega(elipse(36, 528, 18, 18), MAG, 3)
    cinturon(v, 476, 110)
    m = brazo(v, -1, (214, 570, 10), (240, 440, 70), "#8f8454", (124, 670, 0), (34, 30, 26), PAPEL, hueso, hueso, piel="#c8b878", unas=WHITE)
    m = brazo(v, 1, (226, 600, 20), (236, 740, 90), "#8f8454", (124, 670, 0), (34, 30, 26), PAPEL, hueso, hueso, piel="#c8b878", unas=WHITE, giro=180)
    v.cartel(m[0] + 8, m[1] + 92, 96, [forma([(-70, -100), (62, -112), (76, 50), (-58, 64)], (WHITE, PAPEL), 5, 0.9)] + [linea([(-48, -72 + i * 26), (50 - 22 * (i % 2), -80 + i * 26)], c, 7) for i, c in enumerate((LILAC_D, LILAC_D, MAG, LILAC_D))], ancho=0.45 + 0.55 * abs(math.cos(v.a)), sesgo=-6)
    bufanda(v, "#a04a8a", 700, 132)
    P = [(1150, 14), (1100, 26), (1050, 66), (1000, 130), (930, 172), (850, 176), (790, 134), (750, 66)]
    c = cabeza(v, P, (PAPEL, capa_c), ("#e8dcff", "#8a78b8"))
    for x in (-150, -112, -60, 60, 112, 150):
        for nuca in (False, True):
            c.raya([(x * c.ancho(h) / 176, h) for h in range(1090, 760, -30)], oscuro(capa_c, 0.25) if (x < 0) != nuca else "#6a5a9a", 5, nuca)
    c.pega([(-150, 800), (-172, 860), (-166, 930), (-120, 1010), (-60, 1064), (-92, 960), (-104, 860)], WHITE, 0, alfa=0.4)
    c.ojo(-66, 890, 1.35, ceja=-1, mira=6)
    c.optica(68, 890, 1.0, "#c88aff", "#5a2a8a")
    for x, h in ((-86, 832), (-58, 816), (76, 826)):
        c.pega([(x, h + 26), (x + 15, h), (x, h - 18), (x - 15, h)], CYAN, 3)
    c.pega([(-46, 800), (0, 818), (46, 800), (30, 786), (-30, 786)], INK, 2)
    c.pega([(-18, 802), (18, 802), (14, 790), (-14, 790)], MAG)
    v.puas([((0, 1120, 0), (-70, 1190, 0), 14), ((0, 1120, 0), (14, 1212, -10), 14), ((0, 1120, 0), (76, 1170, 10), 13)], ("#c6ff00", "#4a7a1a"), 5, fondo=20)


def susurro(v):
    """Grabó las voces de la cola: cascos enormes, dedo en los labios y una voz robada en espiral."""
    agua, hondo = "#50c8c8", "#1a6a7a"
    # La cola que habla, como la del protagonista.
    pts = [(0, 440, -60), (110, 330, -120), (230, 300, -110), (300, 400, -80), (270, 510, -60), (200, 500, -60)]
    v.tramo(*curva(pts, (34, 34, 30, 26, 20, 8)), (CYAN, "#1a50a8"), 6, sesgo=-20)
    for i in range(1, 5):
        x, y = v.p(*pts[i])
        v.capa(v.fondo(pts[i][0], pts[i][2]) - 8).append(forma([(x + a, y + b) for a, b in elipse(0, 0, 13, 13)], WHITE, 0))
    for s in (-1, 1):
        pierna(v, s, hondo, x=58, cadera=430, ancho=(56, 40, 36))
    faldon(v, NAVY_L, 450, 300, 112, 140, roto=PURP)
    t = torso(v, hondo, (690, 430), (140, 130, 116))
    t.pega([(-52, 640), (52, 640), (52, 520), (-52, 520)], (LILAC_L, LILAC_D), 5)
    t.pega([(-38, 626), (38, 626), (38, 586), (-38, 586)], NAVY)
    t.raya([(-30, 606), (-18, 616), (-8, 596), (4, 620), (16, 594), (30, 606)], "#c6ff00", 6)
    for x, c in ((-28, "#ff2b3a"), (0, GOLD), (28, CYAN)):
        t.pega(elipse(x, 552, 10, 10), c, 3)
    t.pega([(-60, 640), (60, 640), (44, 520), (-44, 520)], agua, 5, nuca=True)
    cinturon(v, 452, 118)
    brazo(v, -1, (220, 540, 0), (212, 400, 50), hondo, (130, 650, 0), (40, 34, 30), LILAC_L, agua, PURP, piel=agua, unas=WHITE, tam=1.05)
    # Dedo a los labios.
    m = brazo(v, 1, (222, 580, 70), (86, 690, 178), hondo, (130, 650, 0), (40, 34, 30), WHITE, agua, PURP, piel=agua, unas=WHITE, giro=180, tam=0.85, sesgo=60)
    v.tramo([(56, 740, 190), (22, 836, 196)], (17, 14), (claro(agua, 0.4), agua), 5, sesgo=110)
    bufanda(v, MAG, 690, 138)
    P = [(1010, 80), (985, 140), (920, 182), (850, 184), (790, 150), (745, 92), (728, 56)]
    c = cabeza(v, P, (claro(agua, 0.4), "#2a8a98"), ("#d8f4ff", "#5a78c8"))
    grietas(c, 850, 184, "#2a3a78")
    c.ojo(-84, 890, 1.75, ceja=0, mira=10)
    c.raya([(-150, 948), (-100, 962), (-40, 950)], INK, 11)
    c.optica(86, 890, 1.35)
    c.pega(elipse(0, 800, 26, 18), INK, 3)
    c.pega([(-130, 830), (-108, 830), (-116, 812), (-138, 812)], "#2a8a98").pega([(-150, 860), (-132, 860), (-138, 844), (-154, 844)], "#2a8a98")
    # Cascos.
    aro = [(190 * math.cos(math.radians(g)), 890 + 158 * math.sin(math.radians(g)), 0) for g in range(0, 181, 15)]
    v.tramo(aro, [17] * len(aro), (PURP_L, PURP), 6, sesgo=36)
    for s in (-1, 1):
        k = 0.45 + 0.55 * abs(math.sin(v.a))
        v.cartel(194 * s, 890, 0, [forma(elipse(0, 0, 58, 72), (NAVY_L, NAVY), 7), forma(elipse(0, 0, 38, 50), deg(MAG), 4), forma(elipse(0, 0, 16, 22), CYAN, 3)], ancho=k, sesgo=40)
    # La voz robada.
    espiral = [((8 + i * 3.4) * math.cos(i * 0.62), (8 + i * 3.4) * math.sin(i * 0.62)) for i in range(20)]
    v.cartel(-262, 760, 60, [linea(espiral, INK, 22), linea(espiral, CYAN, 11)], sesgo=10)


def frecuencia(v):
    """Afinó la cola: diva de melena rosa que canta facturas a pleno pulmón."""
    rosa, vino = "#e040a8", "#7a1a68"
    for s in (-1, 1):
        zapatilla(v, 66 * s, 34, s, "#8a1f7a", GOLD, 0.9)
    v.torneado([(500, 104), (420, 170), (260, 176), (90, 236)], (rosa, vino), 7, hondo=0.95, sesgo=6)
    # Vestido de recibos: tiras de papel en dos pisos.
    for piso, (h0, h1, r0, r1) in enumerate(((330, 86, 186, 244), (490, 300, 122, 196))):
        for i in range(12):
            g = math.radians(i * 30 + piso * 15)
            d = 0.2
            q = [(r * math.sin(g + e), h, r * math.cos(g + e)) for r, h, e in ((r0, h0, -d), (r0, h0, d), (r1, h1 + 10 * (i % 3), d * 0.8), (r1, h1 - 22, 0), (r1, h1 + 14 * (i % 2), -d * 0.8))]
            if v.fondo(math.sin(g), math.cos(g)) < 0.05:
                continue
            capa = v.capa(60 + piso * 10 + v.fondo(math.sin(g), math.cos(g)))
            tono = (WHITE, "#f0b8d8") if (i + piso) % 2 else (claro(rosa, 0.3), rosa)
            capa.append(forma([v.p(*p) for p in q], tono, 5))
            for k in range(3):
                t = 0.3 + 0.2 * k
                r, h = r0 + (r1 - r0) * t, h0 + (h1 - h0) * t
                capa.append(linea([v.p(r * math.sin(g - 0.1), h, r * math.cos(g - 0.1)), v.p(r * math.sin(g + 0.1 - 0.06 * (k % 2)), h, r * math.cos(g + 0.1 - 0.06 * (k % 2)))], vino, 5))
    t = torso(v, vino, (700, 480), (134, 118, 98))
    t.pega([(-70, 690), (70, 690), (0, 560)], (SKIN, "#b8607a"), 5)
    t.raya([(-96, 600), (0, 540), (96, 600)], GOLD, 9)
    cinturon(v, 500, 106, "#2c2340")
    brazo(v, -1, (250, 620, 10), (300, 760, 60), vino, (128, 670, 0), (38, 32, 28), LILAC_L, rosa, MAG, piel="#d070b0", unas=GOLD, giro=170)
    m = brazo(v, 1, (222, 560, 40), (176, 650, 150), vino, (128, 670, 0), (38, 32, 28), WHITE, rosa, MAG, piel="#d070b0", unas=GOLD, giro=170, sesgo=70)
    v.tramo([(m[0] - 4, 600, 160), (m[0] - 30, 740, 176)], (13, 15), (LILAC_L, LILAC_D), 5, sesgo=120)
    v.cartel(m[0] - 32, 762, 176, [forma(elipse(0, 0, 32, 34), deg(GOLD, 0.2, 0.3), 6), linea([(-22, -8), (22, -8)], GOLD_D, 5), linea([(-22, 8), (22, 8)], GOLD_D, 5)], sesgo=140)
    bufanda(v, "#5a2ab0", 706, 128)
    puas = [(g, 70 + 90 * abs(math.sin(math.radians(g * 1.7))), 120 + 30 * ((g // 30) % 2)) for g in range(-170, 181, 28) if abs(g) > 40]
    melena(v, 960, 146, puas, ("#ff70c8", "#a01f8a"), fondo=-20, ancho=62)
    melena(v, 880, 140, [(g, -190 + 20 * ((g // 30) % 3), 90) for g in range(-165, 166, 30) if abs(g) > 50], ("#ff58b8", "#7a1a78"), fondo=-26, ancho=56)
    c = cabeza(v, CRANEO, ("#f0a0a8", "#c05a88"), (LILAC_L, LILAC_D))
    # Casco de pelo por detrás: de espaldas tapa la cabeza entera.
    v.torneado([(1092, 60), (1060, 124), (980, 160), (890, 164), (800, 146), (740, 100)], ("#ff70c8", "#a01f8a"), 7, z=-46, sesgo=30)
    c.pega([(-150, 940), (-116, 1046), (-50, 1074), (40, 1074), (118, 1046), (150, 950), (96, 1010), (60, 984), (20, 1024), (-30, 984), (-70, 1016), (-110, 968)], ("#ff70c8", "#e040a8"), 6)
    c.optica(66, 950, 0.86, "#ff58e0", "#7a1a78")
    c.pega([(-110, 950), (-66, 966), (-20, 946), (-22, 936), (-66, 948), (-108, 938)], INK)
    for x in (-108, -88, -66, -44):
        c.raya([(x, 944), (x * 1.18 - 4, 912)], INK, 9)
    for x in (30, 54, 80, 104):
        c.raya([(x, 990), (x * 1.12, 1020)], INK, 8)
    # La boca es media cara.
    c.pega([(-74, 890), (-36, 916), (40, 916), (78, 890), (72, 810), (34, 768), (-34, 768), (-70, 810)], "#ff2f6a", 6, True)
    c.pega([(-56, 884), (-28, 900), (30, 900), (58, 884), (54, 816), (26, 786), (-26, 786), (-52, 816)], INK, 0, True)
    c.pega([(-40, 896), (40, 896), (32, 878), (-32, 878)], WHITE)
    c.pega(elipse(0, 806, 32, 20), MAG)
    for s in (-1, 1):
        v.cartel(146 * s, 820, 10, [linea([(0, -30), (0, 10)], GOLD, 7), forma([(0, 4), (22, 34), (0, 66), (-22, 34)], (CYAN, "#0b6a9c") if s > 0 else (GOLD, GOLD_D), 5)], sesgo=30)


def sombrero_seta(v, h, w, color, manchas, alto=170, sesgo=50, laminas="#e8b8d8", hondo=1.0):
    """Sombrero de hongo: láminas por debajo y manchas por arriba."""
    baja = v.torneado([(h + 6, w * 0.98), (h - 26, w * 0.7), (h - 40, w * 0.4)], (laminas, mixh(laminas, PURP, 0.6)), 6, hondo=hondo, sesgo=sesgo - 2)
    for i in range(-5, 6):
        baja.raya([(w * 0.17 * i, h + 2), (w * 0.1 * i, h - 34)], mixh(laminas, PURP, 0.75), 5)
        baja.raya([(w * 0.17 * i, h + 2), (w * 0.1 * i, h - 34)], mixh(laminas, PURP, 0.75), 5, nuca=True)
    s = v.torneado([(h + alto, w * 0.16), (h + alto * 0.93, w * 0.42), (h + alto * 0.68, w * 0.74), (h + alto * 0.34, w * 0.95), (h + 8, w), (h - 12, w * 0.9)], color, 7, hondo=hondo, sesgo=sesgo)
    for x, y, r, c, nuca in manchas:
        s.pega(elipse(x, h + y, r * 1.15, r, n=9), c, 4, nuca=nuca)
    return s


def boletina(v):
    """El micelio: señora hongo cuyo sombrero tiene boca propia y vota en contra."""
    verde, lima = "#2fa868", "#b8e060"
    for s in (-1, 1):
        pierna(v, s, "#1a5a4a", x=54, ancho=(42, 36, 34))
    v.torneado([(490, 100), (420, 160), (330, 196), (290, 190)], (lima, "#1a6a4a"), 6, hondo=0.92, sesgo=0)
    faldon(v, verde, 480, 330, 110, 188, picos=6, roto="#7a2a78", hondo=0.92)
    t = torso(v, "#1a6a58", (690, 460), (126, 112, 98))
    t.pega([(-36, 700), (-104, 690), (20, 480), (72, 480)], (MAG, PURP), 5)
    t.pega(elipse(-40, 640, 24, 24), GOLD, 5).pega(elipse(-40, 640, 11, 11), WHITE)
    for x, h in ((60, 600), (84, 560), (-70, 520)):
        t.pega(elipse(x, h, 13, 11), lima, 3)
    t.pega(elipse(-40, 600, 30, 26), lima, 4, nuca=True).pega(elipse(50, 540, 24, 20), lima, 4, nuca=True)
    cinturon(v, 480, 106)
    brazo(v, -1, (222, 570, 0), (190, 440, 70), "#1a6a58", (118, 660, 0), (36, 32, 28), LILAC_L, verde, lima, piel=verde, unas=PAPEL)
    m = brazo(v, 1, (236, 580, 30), (262, 690, 90), "#1a6a58", (118, 660, 0), (36, 32, 28), WHITE, verde, lima, piel=verde, unas=PAPEL, giro=180)
    v.cartel(m[0] + 6, m[1] + 92, 90, [forma([(-46, -80), (56, -70), (46, 56), (-56, 46)], (WHITE, PAPEL), 5), linea([(-24, -38), (24, 20)], "#ff2b3a", 14), linea([(26, -36), (-26, 16)], "#ff2b3a", 14)], ancho=0.45 + 0.55 * abs(math.cos(v.a)), sesgo=-6)
    bufanda(v, MAG, 690, 122)
    c = cabeza(v, [(960, 116), (900, 128), (830, 122), (770, 88), (738, 52)], ("#c8ee80", "#4a9a50"), (LILAC_L, LILAC_D))
    grietas(c, 810, 128)
    c.ojo(-56, 862, 1.05)
    c.optica(56, 862, 0.88, "#ff58e0", "#7a1a78")
    c.pega([(-34, 800), (0, 812), (36, 804), (20, 782), (-16, 780)], MAG, 4)
    c.raya([(-34, 798), (4, 796), (36, 802)], INK, 5)
    c.pega(elipse(-86, 824, 12, 8), "#e8709a")
    c.pega(elipse(-36, 790, 5, 5), INK)
    s = sombrero_seta(v, 948, 236, ("#c6ff50", "#1f7a4a"), [(-150, 90, 24, "#f6ffd0", False), (166, 60, 22, "#f6ffd0", False), (0, 60, 34, "#f6ffd0", True), (-120, 90, 26, "#f6ffd0", True), (110, 100, 24, "#f6ffd0", True)], 210)
    # La cara del sombrero: vota en contra.
    s.ojo(-58, 1078, 0.95).ojo(60, 1078, 0.95, ceja=-1, mira=-4)
    s.pega([(-104, 1032), (-50, 1020), (0, 1026), (50, 1020), (104, 1036), (70, 972), (0, 958), (-70, 972)], INK, 5)
    for i in range(7):
        x = -78 + i * 24
        s.pega([(x, 1024), (x + 20, 1024), (x + 10, 1000)], PAPEL)
    s.pega(elipse(6, 976, 34, 13), MAG)


def yesquero(v):
    """El hongo más hongo: tres sombreros, sonrisa de campeón y banda de ganador."""
    lima, moho = "#c6e020", "#6a8a1a"
    for s in (-1, 1):
        pierna(v, s, "#4a6a20", x=74, cadera=420, ancho=(66, 54, 44), rodilla=GOLD)
    faldon(v, OLIVE, 440, 300, 140, 170, roto=RUST, hondo=0.9)
    sombrero_seta(v, 446, 196, ("#e0f040", moho), [(-150, 40, 16, PAPEL, False), (120, 60, 18, PAPEL, False), (40, 60, 18, PAPEL, True), (-120, 50, 18, PAPEL, True)], 120, sesgo=20, laminas="#c8a8e8")
    t = torso(v, "#8aa828", (690, 520), (150, 140, 132), hondo=0.9, sesgo=22)
    t.pega([(-150, 690), (-86, 700), (130, 540), (110, 520), (70, 520)], (MAG, MAG_D), 5).pega([(150, 690), (86, 700), (-130, 540), (-70, 520)], (MAG, MAG_D), 5, nuca=True)
    t.raya([(-112, 684), (96, 530)], GOLD, 7)
    t.pega(elipse(44, 606, 34, 34), GOLD, 5).pega(elipse(44, 606, 20, 20), "#fff0a0")
    t.raya([(36, 614), (46, 620), (46, 594)], INK, 7)
    brazo(v, -1, (250, 600, 0), (184, 500, 80), "#6a8a1a", (156, 670, 0), (56, 50, 42), LILAC_L, lima, OLIVE, piel="#9ab828", tam=1.15, giro=-30)
    brazo(v, 1, (262, 680, 10), (250, 830, 50), "#6a8a1a", (156, 670, 0), (58, 52, 42), WHITE, lima, OLIVE, piel="#9ab828", tam=1.15, giro=180)
    bufanda(v, "#e06020", 700, 146)
    c = cabeza(v, [(950, 130), (880, 146), (810, 138), (756, 96), (736, 60)], ("#f0f870", "#8aa020"), (LILAC_L, LILAC_D), sesgo=34)
    grietas(c, 800, 146)
    c.ojo(-62, 880, 1.0)
    c.optica(62, 880, 0.9, BUTANO, "#7a2a08")
    c.pega([(-100, 838), (-50, 824), (50, 824), (100, 842), (78, 776), (34, 758), (-34, 758), (-78, 774)], INK, 4)
    for i in range(6):
        x = -78 + i * 27
        c.pega([(x, 828), (x + 23, 828), (x + 21, 802), (x + 2, 802)], GOLD if i == 1 else PAPEL)
    c.pega(elipse(0, 774, 34, 13), MAG)
    sombrero_seta(v, 934, 208, ("#e8f850", "#7a9a1a"), [(-120, 50, 20, PAPEL, False), (20, 60, 24, PAPEL, False), (140, 40, 17, PAPEL, False), (-60, 60, 24, PAPEL, True), (90, 50, 20, PAPEL, True)], 130, laminas="#c8a8e8")
    sombrero_seta(v, 1048, 140, ("#f6ff70", "#9ab820"), [(-80, 40, 16, PAPEL, False), (76, 46, 15, PAPEL, False), (0, 50, 18, PAPEL, True)], 116, sesgo=60, laminas="#c8a8e8")
    v.puas([((0, 1140, 0), (-34, 1196, 0), 20), ((0, 1140, 0), (8, 1216, 0), 22), ((0, 1140, 0), (42, 1186, 0), 18)], (BUTANO, "#c21f1f"), 5, fondo=70)


def fiador(v):
    """Puso el dinero: tasador con lupas por ojos, balanza y etiquetas en todo."""
    oro, pelo = "#d8a040", "#a8642a"
    for s in (-1, 1):
        pierna(v, s, "#4a2f5a", x=62, ancho=(52, 44, 38))
    # Abrigo largo.
    v.torneado([(640, 150), (460, 160), (250, 216), (220, 206)], ("#8a5a1a", "#3a2030"), 7, hondo=0.86, sesgo=-6)
    t = torso(v, "#5a2a68", ancho=(158, 154, 146), hondo=0.86)
    t.raya([(0, 690), (0, 500)], INK, 5)
    for h in (640, 590, 540):
        t.pega(elipse(18, h, 10, 10), GOLD, 3)
    t.raya([(20, 590), (60, 556), (104, 576)], GOLD, 7)
    for s in (-1, 1):
        t.pega([(s * 156, 700), (s * 70, 712), (s * 58, 590), (s * 92, 460), (s * 150, 460)], (oro, "#7a4a18"), 6)
        t.pega([(s * 70, 712), (s * 26, 640), (s * 62, 580)], claro(oro, 0.3), 5)
    t.pega([(-156, 700), (156, 700), (146, 460), (-146, 460)], (oro, "#7a4a18"), 5, nuca=True)
    t.raya([(0, 690), (0, 460)], "#5a3414", 6, nuca=True)
    cinturon(v, 470, 158, CUERO, hondo=0.88)

    def etiqueta(x, h, z, giro=8):
        g = math.radians(giro)
        q = [(-26, 0), (0, -22), (26, 0), (26, 62), (-26, 62)]
        q = [(a * math.cos(g) - b * math.sin(g), a * math.sin(g) + b * math.cos(g)) for a, b in q]
        v.cartel(x, h, z, [linea([(0, -40), (0, -8)], INK, 5), forma(q, (WHITE, PAPEL), 5), linea([(-12, 24), (12, 26)], "#ff2b3a", 7), linea([(-12, 42), (8, 44)], LILAC_D, 6)], ancho=0.5 + 0.5 * abs(math.cos(v.a)), sesgo=12)

    m = brazo(v, -1, (238, 600, 20), (268, 720, 90), "#8a5a1a", (156, 670, 0), (52, 44, 36), LILAC_L, oro, pelo, piel=pelo, giro=180)
    # Balanza.
    plato = [forma([(-36, 0), (36, 0), (22, 22), (-22, 22)], deg(GOLD), 5)]
    k = 0.4 + 0.6 * abs(math.cos(v.a))
    v.cartel(m[0], m[1] + 60, 96, [linea([(0, 40), (0, -70)], INK, 16), linea([(0, 40), (0, -70)], GOLD, 8), linea([(-86 * k, -44), (86 * k, -84)], INK, 18), linea([(-86 * k, -44), (86 * k, -84)], GOLD, 9), linea([(-86 * k - 20, 24), (-86 * k, -44), (-86 * k + 20, 24)], INK, 4), linea([(86 * k - 20, -18), (86 * k, -84), (86 * k + 20, -18)], INK, 4)], sesgo=8)
    for s, y in ((-1, 26), (1, -16)):
        q = [dict(f, q=[(a + s * 86 * k, b + y) for a, b in f["q"]]) for f in plato]
        if s < 0:
            q.insert(0, forma([(a - 86 * k, b + y - 14) for a, b in elipse(0, 0, 22, 20)], (MAG, MAG_D), 4))
        v.cartel(m[0], m[1] + 60, 98, q, sesgo=10)
    brazo(v, 1, (246, 560, 0), (240, 410, 50), "#8a5a1a", (156, 670, 0), (52, 44, 36), WHITE, oro, pelo, piel=pelo)
    etiqueta(236, 340, 90)
    etiqueta(-110, 420, 120, -10)
    bufanda(v, MAG, 700, 154)
    melena(v, 900, 150, [(-100, 60, 60), (-120, 0, 70), (-95, -60, 50), (150, 70, 50), (-150, 60, 60), (180, 20, 60), (100, 60, 40)], (FUR_L, "#7a3a18"))
    c = cabeza(v, [(1050, 70), (1020, 122), (950, 152), (870, 154), (810, 124), (764, 84), (744, 50)], ("#e8a050", "#8a4a1c"), (claro(GOLD, 0.45), GOLD_D))
    grietas(c, 850, 154, "#5a3414")
    for s in (-1, 1):
        v.puas([((90 * s, 1010, 0), (150 * s, 1130, -10), 34)], ((CREAM, "#a8784a") if s < 0 else (LILAC_L, LILAC_D)), 6, fondo=10)
    hocico(v, 806, "#e8b070", z=118, w=66, gesto=8)
    for s in (-1, 1):
        v.puas([((34 * s, 800, 170), (40 * s, 846, 178), 11)], WHITE, 4, fondo=190 if not v.detras else -190)
    # Gafas de tasar: dos lupas, una mucho mayor.
    c.raya([(-150, 920), (150, 920)], CUERO, 16).raya([(-150, 920), (150, 920)], CUERO, 16, nuca=True)
    for x, r, luz in ((-66, 60, WHITE), (70, 78, CYAN)):
        c.pega(elipse(x, 920, r, r), (GOLD, GOLD_D), 6)
        c.pega(elipse(x, 920, r - 14, r - 14), "#e8f4ff" if luz == WHITE else "#0b6a9c", 3)
        c.pega(elipse(x + 5, 916, r * 0.42, r * 0.46), INK if luz == WHITE else CYAN)
        c.pega(elipse(x + 1, 926, r * 0.14, r * 0.14), WHITE)
        c.pega([(x - r * 0.6, 930), (x - r * 0.3, 920 + r * 0.6), (x - r * 0.1, 920 + r * 0.62), (x - r * 0.5, 920)], WHITE, 0, alfa=0.7)
    c.pega([(-140, 1002), (-20, 976), (-22, 958), (-130, 978)], INK)


def garantia(v):
    """Redactó el contrato: tupé dorado, sonrisa de venta y un reloj que siempre va por el segundo tres."""
    oro, traje = "#f0b52e", "#3a2070"
    for s in (-1, 1):
        pierna(v, s, "#2a1a50", cadera=520, x=50, ancho=(46, 38, 34), suela=GOLD)
    faldon(v, traje, 540, 380, 96, 124, picos=4, roto=GOLD_D)
    t = torso(v, traje, (744, 520), (136, 116, 92), hondo=0.7)
    t.pega([(-44, 744), (44, 744), (0, 600)], WHITE, 5)
    t.pega([(-12, 720), (12, 720), (16, 640), (0, 612), (-16, 640)], (MAG, MAG_D), 4)
    for s in (-1, 1):
        t.pega([(s * 44, 744), (s * 96, 730), (s * 72, 640), (0, 592)], (PURP_L, traje), 5)
    # Banda de contrato, con su letra pequeña.
    t.pega([(-120, 728), (-76, 740), (104, 556), (84, 530)], (WHITE, PAPEL), 5).pega([(120, 728), (76, 740), (-104, 556), (-84, 530)], (WHITE, PAPEL), 5, nuca=True)
    for i in range(5):
        x, h = -84 + i * 34, 706 - i * 34
        t.raya([(x - 8, h - 10), (x + 14, h + 10)], LILAC_D if i != 3 else "#ff2b3a", 6)
    cinturon(v, 540, 98, "#2c2340", hondo=0.74)
    brazo(v, -1, (214, 640, 0), (130, 560, 90), traje, (128, 706, 0), (36, 32, 28), LILAC_L, oro, None, piel="#e0a048", unas=MAG, giro=-50, tam=0.85, sesgo=50)
    m = brazo(v, 1, (230, 680, 20), (250, 810, 90), traje, (128, 706, 0), (36, 32, 28), None, oro, None, piel="#e0a048", unas=MAG, giro=180, tam=0.85)
    # Reloj de tres segundos en la muñeca.
    v.cartel(246, 766, 110, [forma(elipse(0, 0, 44, 44), (GOLD, GOLD_D), 6), forma(elipse(0, 0, 32, 32), WHITE, 3), forma([(0, 0), (0, -32), (22, -23), (31, -4)], "#ff2b3a", 0), linea([(0, 0), (0, -24)], INK, 6), linea([(0, 0), (20, -4)], INK, 6)], ancho=0.6 + 0.4 * abs(math.cos(v.a)), sesgo=30)
    bufanda(v, GOLD, 752, 116, cola=False)
    oreja(v, -122, 940, "#e8b060", tam=0.85)
    oreja(v, 122, 940, LILAC, tam=0.85)
    c = cabeza(v, [(1080, 80), (1040, 120), (960, 130), (890, 118), (830, 82), (796, 44)], ("#f0c070", "#b87030"), (LILAC_L, LILAC_D))
    grietas(c, 900, 130)
    c.ojo(-56, 958, 0.95)
    c.optica(56, 958, 0.86, "#ffd400", "#8a5a00")
    c.pega([(-14, 930), (14, 930), (10, 912), (-10, 912)], oscuro("#b87030", 0.2))
    c.pega([(-80, 902), (-30, 884), (30, 884), (82, 906), (56, 848), (0, 834), (-54, 846)], INK, 4)
    c.pega([(-66, 892), (-28, 879), (28, 879), (68, 894), (48, 862), (0, 850), (-46, 860)], WHITE)
    for x in (-40, -20, 0, 20, 40):
        c.raya([(x, 878), (x * 0.9, 856)], LILAC_D, 4)
    c.pega([(32, 878), (50, 884), (44, 864), (32, 860)], GOLD)
    # Tupé en tres olas.
    v.puas([((-20, 1040, -60), (-60, 960, -190), 60), ((30, 1040, -60), (60, 940, -180), 56)], (oro, GOLD_D), 6, fondo=-60)
    v.casco([(-124, 1010, 20), (-130, 1060, 0), (-60, 1120, 60), (60, 1110, 40), (126, 1060, 0), (118, 1020, 30), (0, 1030, 110), (0, 1050, -110), (-90, 1020, -80), (90, 1020, -80)], (claro(oro, 0.35), GOLD_D), 7, sesgo=36)
    v.casco([(-110, 1070, 60), (-70, 1160, 70), (40, 1190, 90), (150, 1150, 70), (170, 1090, 60), (80, 1066, 120), (-30, 1050, 124)], (claro(oro, 0.55), oro), 7, sesgo=44)
    if not v.detras:
        capa = v.capa(140)
        for d in (0, 30):
            capa.append(linea([v.p(-70 + d, 1086, 110), v.p(-20 + d, 1132 - d * 0.4, 112), v.p(70 + d * 0.6, 1144 - d, 96)], GOLD_D, 6))


def avalista(v):
    """Avaló con su cuerpo: seis brazos distintos, cada uno con su precio de alquiler."""
    teal, chapa = "#2a9a9a", "#4a5a78"
    for s in (-1, 1):
        pierna(v, s, "#2a3050", x=72, cadera=450, ancho=(64, 52, 46), rodilla=BUTANO if s < 0 else LILAC)
    faldon(v, OLIVE, 460, 300, 142, 172, hondo=0.9)
    t = torso(v, teal, (720, 440), (184, 178, 146), hondo=0.86)
    t.pega([(-120, 690), (-10, 700), (-20, 560), (-110, 540)], deg(chapa, 0.3, 0.3), 5)
    t.pega([(20, 660), (120, 640), (110, 520), (30, 510)], (BUTANO, RUST), 5)
    t.raya([(-6, 700), (4, 640), (-10, 590), (6, 520)], INK, 8)
    tornillos(t, [(-104, 670), (-30, 676), (-96, 560), (100, 628), (40, 530)], LILAC_L)
    t.pega([(-110, 690), (110, 690), (90, 520), (-90, 520)], deg(chapa, 0.3, 0.3), 5, nuca=True)
    cinturon(v, 460, 150, CUERO, hondo=0.9)

    def precio(x, h, z, c):
        v.cartel(x, h, z, [linea([(0, -34), (0, 0)], INK, 5), forma([(0, -10), (30, 14), (30, 66), (-30, 66), (-30, 14)], (WHITE, PAPEL), 5), linea([(-14, 30), (14, 30)], c, 8), linea([(-14, 48), (6, 48)], LILAC_D, 6)], ancho=0.5 + 0.5 * abs(math.cos(v.a)), sesgo=34)

    datos = [
        (-1, (290, 800, -50), (330, 960, -20), PURP, (150, 700, -60), 180, None, FUR),
        (1, (300, 790, -50), (380, 930, -20), "#a01f3a", (150, 700, -60), 160, "#e04860", LILAC),
        (-1, (310, 640, 0), (400, 560, 40), "#0a6aa8", (172, 670, 0), 40, "#37a0e0", LILAC_L),
        (1, (310, 620, 0), (392, 700, 50), OLIVE, (172, 670, 0), 130, "#b0c840", GOLD),
        (-1, (250, 540, 40), (232, 400, 90), chapa, (164, 610, 20), 0, None, teal),
        (1, (256, 520, 40), (246, 390, 90), "#a85a10", (164, 610, 20), 0, SKIN, FUR),
    ]
    for s, c, m, color, hombro, giro, piel, hombrera in datos:
        brazo(v, s, c, m, color, hombro, (40, 36, 32), WHITE if s > 0 else LILAC_L, hombrera, None, piel=piel, giro=giro, tam=0.88, sesgo=20)
    precio(-300, 610, 60, "#ff2b3a")
    precio(330, 600, 60, MAG)
    precio(-300, 760, -20, "#0a7fc2")
    bufanda(v, MAG, 716, 172)
    c = cabeza(v, [(1010, 90), (980, 140), (910, 156), (850, 160), (790, 146), (748, 90)], ("#70d0c8", "#1f6a78"), (LILAC_L, LILAC_D))
    grietas(c, 840, 158)
    c.ojo(-66, 912, 1.05)
    c.optica(66, 912, 1.05, "#ff2b3a", "#7a1020")
    # Monóculo con cadena.
    c.raya([(118, 890), (140, 840), (120, 790)], GOLD, 7)
    c.pega([(-96, 838), (-40, 822), (40, 832), (104, 860), (84, 790), (20, 776), (-70, 790)], INK, 4)
    for i in range(6):
        x = -76 + i * 28
        c.pega([(x, 828 + i * 3), (x + 22, 829 + i * 3), (x + 11, 804 + i * 2)], GOLD if i in (1, 4) else PAPEL)
    c.raya([(-130, 860), (-110, 836)], "#1f6a78", 7)
    g = v.torneado([(1100, 104), (1086, 112), (1010, 104)], (NAVY_L, NAVY), 7, sesgo=36)
    g.pega([(-106, 1040), (106, 1040), (104, 1014), (-104, 1014)], MAG).pega([(-106, 1040), (106, 1040), (104, 1014), (-104, 1014)], MAG, nuca=True)
    v.torneado([(1012, 176), (992, 180)], (NAVY_L, NAVY), 7, sesgo=38)


def cartero(v):
    """Trajo las piezas: calavera de madera con gorra, saca llena y cartas que se le escapan."""
    azul, madera = "#3a5aa8", "#a8703a"
    for s in (-1, 1):
        pierna(v, s, "#24305a", x=58, ancho=(46, 40, 36))
    v.torneado([(520, 130), (380, 158), (270, 176)], ("#3a4a90", "#1a1f48"), 6, hondo=0.84, sesgo=-4)
    t = torso(v, azul, ancho=(148, 136, 122), hondo=0.76)
    t.raya([(0, 700), (0, 480)], INK, 6)
    for h in (650, 600, 550):
        t.pega(elipse(-26, h, 11, 11), GOLD, 3).pega(elipse(26, h, 11, 11), GOLD, 3)
    t.pega([(60, 660), (112, 650), (108, 612), (60, 618)], GOLD, 4)
    t.pega([(132, 710), (96, 716), (-124, 510), (-116, 474), (-90, 480)], (CUERO, "#33251a"), 5).pega([(-132, 710), (-96, 716), (124, 510), (90, 480)], (CUERO, "#33251a"), 5, nuca=True)
    cinturon(v, 476, 130, hondo=0.8)
    # La saca, con el último sobre asomando.
    x, z = -196, 20
    k = 0.55 + 0.45 * abs(math.cos(v.a))
    v.cartel(x, 470, z, [
        forma([(-70, -60), (-20, -120), (30, -80), (10, -30)], (WHITE, PAPEL), 5),
        forma([(-10, -50), (30, -130), (84, -100), (60, -30)], (CYAN, "#e8ffff"), 5),
        linea([(24, -104), (44, -84), (72, -96)], "#0b6a9c", 5),
        forma([(-92, -44), (92, -44), (104, 120), (-104, 120)], deg("#8a5a30", 0.15, 0.4), 7),
        forma([(-96, -50), (96, -50), (84, 40), (0, 64), (-84, 40)], deg("#a8703a", 0.15, 0.3), 6),
        forma([(-18, 36), (18, 36), (18, 82), (-18, 82)], GOLD, 5)], ancho=k, sesgo=30)
    brazo(v, -1, (224, 590, -10), (190, 520, 70), azul, (138, 676, 0), (42, 36, 32), None, "#5a7ac8", None, piel=madera, unas=PAPEL, tam=0.85, sesgo=60)
    m = brazo(v, 1, (232, 600, 30), (262, 730, 100), azul, (138, 676, 0), (42, 36, 32), WHITE, "#5a7ac8", PURP, piel=madera, unas=PAPEL, giro=180, tam=0.95)
    sobre = [forma([(-62, -44), (62, -44), (62, 44), (-62, 44)], (WHITE, PAPEL), 5), linea([(-60, -40), (0, 10), (60, -40)], LILAC_D, 6), forma(elipse(0, 8, 13, 13), "#ff2b3a", 3)]
    v.cartel(m[0] + 6, m[1] + 76, 104, sobre, ancho=k, sesgo=-6)
    for x, h, z, g, tam in ((-250, 880, -30, 0.3, 0.6), (258, 990, -40, -0.4, 0.5), (-190, 1040, -60, -0.3, 0.42)):
        hoja = [dict(f, q=[((a * math.cos(g) - b * math.sin(g)) * tam, (a * math.sin(g) + b * math.cos(g)) * tam) for a, b in f["q"]], alpha=0.85) for f in sobre[:2]]
        v.cartel(x, h, z, hoja, sesgo=-10)
    bufanda(v, "#e06020", 704, 144)
    c = cabeza(v, [(1040, 100), (980, 138), (900, 142), (850, 116), (820, 90), (770, 78), (748, 48)], ("#d8a060", "#7a4820"), ("#c0d0ff", "#4a5ab0"))
    for x in (-116, -84, -30):
        c.raya([(x, 1000), (x * 1.06, 930), (x * 0.92, 860)], "#6a3c1a", 5)
    grietas(c, 850, 140, "#2a3478")
    c.pega(elipse(-60, 906, 44, 42), INK).pega(elipse(-54, 904, 15, 15), WHITE).pega(elipse(-52, 903, 7, 7), INK)
    c.pega([(-122, 966), (-16, 942), (-16, 924), (-114, 946)], INK)
    c.optica(60, 906, 0.98)
    c.pega([(0, 874), (20, 838), (4, 844), (-4, 844), (-20, 838)], INK)
    c.pega([(-66, 822), (66, 822), (58, 778), (-58, 778)], INK, 3)
    for i in range(6):
        c.pega([(-56 + i * 19, 818), (-41 + i * 19, 818), (-42 + i * 19, 784), (-55 + i * 19, 784)], PAPEL)
    # Gorra de plato.
    g = v.torneado([(1112, 110), (1090, 168), (1050, 160), (1024, 144), (976, 142)], ("#5a7ae0", "#24387a"), 7, sesgo=38)
    for n in (False, True):
        g.pega([(-146, 1024), (146, 1024), (142, 988), (-142, 988)], NAVY, 4, nuca=n)
    g.pega([(-40, 1080), (40, 1080), (46, 1040), (0, 1006), (-46, 1040)], (GOLD, GOLD_D), 5)
    g.pega([(-24, 1062), (24, 1062), (24, 1034), (-24, 1034)], WHITE, 3)
    v.casco([(-124, 1000, 90), (124, 1000, 90), (-84, 990, 190), (84, 990, 190), (0, 988, 206)], (NAVY_L, INK), 6, sesgo=8)


def paquete(v):
    """Repartió las piezas mal: una caja con patas que se asoma a mirar lo tuyo."""
    carton, cinta = "#c08a50", "#e8c890"
    for s in (-1, 1):
        pierna(v, s, "#4a3a28", x=62, cadera=430, ancho=(48, 42, 38))
    faldon(v, OLIVE, 450, 310, 116, 146)
    t = torso(v, "#6a4a78", (680, 440), (140, 130, 116))
    t.pega([(-88, 640), (-30, 650), (-22, 600), (-58, 568), (-92, 594)], (GOLD, GOLD_D), 5).pega(elipse(-58, 610, 12, 12), INK)
    t.raya([(20, 660), (20, 470)], INK, 5)
    t.pega([(40, 600), (100, 594), (98, 540), (40, 546)], WHITE, 4)
    for i in range(5):
        t.raya([(50 + i * 10, 590), (50 + i * 10, 556)], INK, 4 if i % 2 else 7)
    cinturon(v, 456, 120)

    def caja(cx, cz, x, z, a, b, sesgo, extra=None, giro=0.0):
        lado = (carton, oscuro(carton, 0.45))
        cara = (claro(carton, 0.2), oscuro(carton, 0.15))
        tr = [("poli", [(cx - 26, a, cz + z), (cx + 26, a, cz + z), (cx + 26, a - 46, cz + z), (cx + 10, a - 38, cz + z), (cx - 10, a - 50, cz + z), (cx - 26, a - 40, cz + z)], cinta, 4)]
        at = [("poli", [(cx + 26, a, cz - z), (cx - 26, a, cz - z), (cx - 26, b, cz - z), (cx + 26, b, cz - z)], cinta, 4)]
        r = [("linea", [(cx + x, b + 40, cz + 60 * z / 130), (cx + x, b + 90, cz + 60 * z / 130)], INK, 8), ("linea", [(cx + x, b + 40, cz + 20), (cx + x, b + 90, cz + 20)], INK, 8)]
        i = [("poli", [(cx - x, b + 100, cz - z * 0.5), (cx - x, b + 100, cz + z * 0.4), (cx - x, b + 40, cz + z * 0.4), (cx - x, b + 40, cz - z * 0.5)], WHITE, 4), ("linea", [(cx - x, b + 80, cz - z * 0.4), (cx - x, b + 80, cz + z * 0.3)], INK, 6), ("linea", [(cx - x, b + 62, cz - z * 0.4), (cx - x, b + 62, cz + z * 0.1)], "#ff2b3a", 7)]
        return v.caras([
            ([(cx - x, a, cz - z), (cx + x, a, cz - z), (cx + x, a, cz + z), (cx - x, a, cz + z)], (INK, "#3a2418"), []),
            ([(cx + x, a, cz + z), (cx + x, a, cz - z), (cx + x, b, cz - z), (cx + x, b, cz + z)], lado, r),
            ([(cx - x, a, cz - z), (cx - x, a, cz + z), (cx - x, b, cz + z), (cx - x, b, cz - z)], lado, i),
            ([(cx + x, a, cz - z), (cx - x, a, cz - z), (cx - x, b, cz - z), (cx + x, b, cz - z)], lado, at),
            ([(cx - x, a, cz + z), (cx + x, a, cz + z), (cx + x, b, cz + z), (cx - x, b, cz + z)], cara, (extra or []) + tr)], sesgo=sesgo, fondo=v.fondo(cx, cz))

    # Paquete ajeno, a medio abrir.
    brazo(v, -1, (222, 530, 30), (138, 470, 170), "#7a5a38", (130, 640, 0), (42, 36, 32), LILAC_L, carton, FUR, piel=carton, giro=-40, tam=0.9, sesgo=150)
    brazo(v, 1, (222, 530, 30), (138, 470, 170), "#7a5a38", (130, 640, 0), (42, 36, 32), WHITE, carton, FUR, piel=carton, giro=-40, tam=0.9, sesgo=150)
    caja(0, 176, 104, 56, 560, 400, 170, [("poli", [(-70, 520, 232), (70, 520, 232), (70, 492, 232), (-70, 492, 232)], NAVY, 4), ("poli", [(-34, 514, 232), (-14, 514, 232), (-14, 500, 232), (-34, 500, 232)], CYAN, 0), ("poli", [(14, 514, 232), (34, 514, 232), (34, 500, 232), (14, 500, 232)], CYAN, 0)])
    bufanda(v, MAG, 684, 140)
    # Cabeza de cartón: media cara es una rendija con su ojo, la otra una óptica.
    x, z, a, b = 186, 150, 1010, 740
    f = z
    boca = [("poli", [(-120, 806, f), (-60, 796, f), (0, 802, f), (60, 794, f), (124, 812, f), (100, 768, f), (-96, 766, f)], INK, 4)]
    boca += [("poli", [(-96 + i * 34, 798, f), (-72 + i * 34, 798, f), (-84 + i * 34, 780, f)], PAPEL, 0) for i in range(6)]
    vivo = [("poli", [(-162, 938, f), (-24, 926, f), (-30, 844, f), (-156, 836, f)], INK, 5),
            ("poli", [(p, q, f) for p, q in elipse(-92, 884, 46, 34)], WHITE, 0), ("poli", [(p, q, f) for p, q in elipse(-80, 882, 19, 22)], INK, 0), ("poli", [(p, q, f) for p, q in elipse(-86, 890, 7, 7)], WHITE, 0)]
    robot = [("poli", [(16, 1008, f), (184, 1008, f), (184, 830, f), (30, 836, f)], (LILAC_L, LILAC_D), 5)]
    robot += [("poli", [(p, q, f) for p, q in elipse(98, 890, r, r)], c, 4 if c == NAVY else 0) for r, c in ((52, NAVY), (39, "#0b6a9c"), (29, CYAN), (12, WHITE))]
    robot += [("linea", [(40, 990, f), (76, 960, f), (170, 966, f)], NAVY, 6)]
    caja(0, 0, x, z, a, b, 44, vivo + robot + boca)
    # Solapas abiertas.
    solapa = (cinta, carton)
    for pts, ss in (([(-x, a, z), (-x, a, -z), (-x - 96, a + 66, -z + 14), (-x - 96, a + 66, z - 14)], 1), ([(x, a, z), (x, a, -z), (x + 92, a + 84, -z + 14), (x + 92, a + 84, z - 14)], 1),
                    ([(-x, a, -z), (x, a, -z), (x - 16, a + 104, -z - 40), (-x + 16, a + 104, -z - 40)], -1)):
        capa = v.capa(v.fondo(sum(p[0] for p in pts) / 4, sum(p[2] for p in pts) / 4) * 0.2 + (46 if ss > 0 else (43 if not v.detras else 62)))
        capa.append(forma([v.p(*p) for p in pts], solapa, 6))
    v.puas([((-60, a, -20), (-90, a + 90, -30), 26), ((-10, a, -20), (0, a + 120, -30), 28), ((50, a, -20), (90, a + 84, -30), 26)], (FUR_L, FUR_D), 6, fondo=44.5)


def ultimo_mono(v):
    """Aportó la mitad mono: tu misma cara, pintada de gris robot y con una peluca que no engaña."""
    gris, pintura = "#8a90a0", "#c8ccd8"
    # Cola de mono de verdad, con enchufe atado.
    pts = [(0, 440, -60), (-120, 350, -120), (-240, 330, -110), (-300, 430, -80), (-250, 510, -70)]
    v.tramo(*curva(pts, (26, 26, 24, 22, 18)), (FUR_L, FUR_D), 6, sesgo=-20)
    v.cartel(-246, 536, -70, [linea([(-12, -40), (-12, -10)], INK, 9), linea([(12, -40), (12, -10)], INK, 9), forma([(-28, -16), (28, -16), (22, 26), (-22, 26)], deg(LILAC), 5)], sesgo=-8)
    for s in (-1, 1):
        pierna(v, s, NAVY_L, x=64, cadera=430, ancho=(56, 48, 40))
    faldon(v, OLIVE, 450, 290, 122, 152)
    t = torso(v, gris, (690, 430), (156, 146, 124), hondo=0.8)
    # Pecho de cartón pintado, con el pelo saliendo por las juntas.
    t.pega([(-92, 672), (92, 672), (80, 500), (-80, 500)], (pintura, gris), 6)
    t.pega([(-58, 640), (20, 640), (20, 590), (-58, 590)], NAVY, 4).raya([(-48, 614), (-30, 614), (-20, 630), (-8, 600), (10, 614)], "#c6ff00", 6)
    for x, c in ((46, "#ff2b3a"), (70, GOLD)):
        t.pega(elipse(x, 616, 11, 11), c, 3)
    t.pega([(-80, 540), (-30, 552), (-48, 520), (-20, 506), (-80, 500)], (FUR_L, FUR), 3)
    t.pega([(-110, 672), (110, 672), (90, 500), (-90, 500)], (FUR, FUR_D), 5, nuca=True)
    t.raya([(-80, 640), (80, 560)], pintura, 16, nuca=True).raya([(80, 640), (-80, 560)], pintura, 16, nuca=True)
    cinturon(v, 452, 126)
    for s in (-1, 1):
        brazo(v, s, (236, 500, 0), (250, 330, 50), gris, (150, 650, 0), (52, 46, 42), LILAC_L if s < 0 else WHITE, FUR, FUR, piel=None if s > 0 else "#7a5a48", tam=1.1)
    bufanda(v, MAG, 690, 150)
    oreja(v, -146, 880, SKIN, tam=1.35)
    oreja(v, 146, 880, pintura, tam=1.35)
    c = cabeza(v, [(1010, 80), (980, 130), (910, 152), (840, 150), (780, 120), (742, 70)], (pintura, gris), (LILAC_L, LILAC_D))
    grietas(c, 830, 150)
    # La careta de mono asoma bajo la pintura.
    c.pega([(-118, 926), (-70, 944), (0, 934), (0, 790), (-60, 790), (-108, 850)], (SKIN, SKIN_D), 4, True)
    c.pega([(-146, 860), (-120, 850), (-132, 826), (-104, 812), (-110, 780), (-132, 800)], (FUR_L, FUR), 3)
    c.ojo(-60, 890, 1.0)
    c.pega([(-92, 906), (-28, 910), (-28, 896), (-92, 892)], SKIN_D)
    c.optica(62, 890, 0.92)
    c.pega([(8, 944), (116, 940), (112, 912), (10, 916)], LILAC, 4)
    hocico(v, 806, "#f0bd86", z=108, w=72, alto=50, mitad=LILAC, gesto=-6)
    c.pega([(-150, 950), (150, 950), (120, 1010), (0, 1030), (-120, 1010)], ("#ff58a8", "#a01f6a"))
    # La peluca: rizos con vida propia, torcida.
    rizos, brillo = [], []
    for i in range(26):
        g = i * 2.399
        r = math.sqrt((i + 0.5) / 26)
        x, z = 150 * r * math.sin(g), 140 * r * math.cos(g)
        h = 1010 + 110 * math.sqrt(max(0.0, 1.0 - r * r)) + 10 * (i % 3)
        a, b = v.p(x + 14, h - 0.12 * x, z)
        rizos.append([(a + p, b + q) for p, q in elipse(0, 0, 50, 46, n=14)])
        if i % 2 == 0:
            brillo.append((a, b, v.fondo(x, z) + h * 0.5))
    capa = v.union(rizos, ("#ff70b8", "#b01f78"), 7, fondo=70)
    for a, b, _ in brillo:
        capa.append(linea([(a + 26 * math.cos(t * 0.5) * (1 - t * 0.07), b + 24 * math.sin(t * 0.5) * (1 - t * 0.07)) for t in range(10)], "#8a1a68", 7))
    v.cartel(110, 1010, 130, [forma([(-34, -8), (30, -20), (38, 30), (-26, 42)], (WHITE, PAPEL), 5), linea([(-16, 10), (22, 2)], "#ff2b3a", 7)], ancho=0.5 + 0.5 * abs(math.cos(v.a)), sesgo=10)


TODOS = [ramon, contestador, biela, pliegue_oculto, papel_cebolla, susurro, frecuencia, boletina, yesquero, fiador, garantia, avalista, cartero, paquete, ultimo_mono]


def main():
    args = sys.argv[1:]
    carpeta = Path(args.pop(0)) if args and "/" in args[0] else SALIDA
    for dibujo in TODOS:
        if args and dibujo.__name__ not in args:
            continue
        vistas = {sufijo: Lienzo(giro) for sufijo, giro in GIROS.items()}
        for v in vistas.values():
            dibujo(v)
        ## Los quince miden lo mismo de frente, y cada uno conserva su escala al girar.
        escala = ALTURA / vistas[""].alto()
        if escala > min(v.escala() for v in vistas.values()):
            sys.exit("%s no cabe en el lienzo" % dibujo.__name__)
        for sufijo, v in vistas.items():
            (carpeta / (dibujo.__name__ + sufijo + ".svg")).write_text(v.svg(NOTA, escala), encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
