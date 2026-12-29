#!/usr/bin/env python3
"""Dibuja a los seis jefes de zona a partir de su raza (ADR 0089).

Cada jefe es el dibujo de su raza con otro color y objetos propios, en un lienzo mayor. Las cinco
vistas salen de las cinco de la raza: lo que cuelga por la espalda tapa el cuerpo al verlo de
espaldas, y lo del pecho solo se ve de frente.

Uso: python3 tools/art/jefes_gen.py
Origen: dibujado con código por Claude sobre art/shared/*.svg. Sin servicios externos.
"""
import colorsys
import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2] / "art" / "shared"
VIEWS = ("", "_se", "_e", "_ne", "_n")
SIDE = 640
SHIFT = (64, 128)
INK = "#1B0E2A"
MID = SIDE / 2
EYES = ("#FFD400", "#00E5FF")


def tone(hex_color, hue, sat, light, clear):
    """Lleva un color al tono dado. La tinta, los ojos y lo más claro que `clear` no cambian."""
    if hex_color.upper() in EYES:
        return hex_color
    r, g, b = (int(hex_color[i:i + 2], 16) / 255 for i in (1, 3, 5))
    _, l, _ = colorsys.rgb_to_hls(r, g, b)
    if l < 0.17 or l > clear:
        return hex_color
    out = colorsys.hls_to_rgb(hue / 360, min(l * light, 0.9), sat)
    return "#" + "".join("%02X" % round(c * 255) for c in out)


def shape(d, fill, width=7):
    return ('<path d="%s" fill="%s" stroke="%s" stroke-width="%s" stroke-linejoin="round" '
            'stroke-linecap="round"/>' % (d, fill, INK, width))


def poly(points, fill, width=7):
    return shape("M" + "L".join("%.0f %.0f" % p for p in points) + "Z", fill, width)


def disc(x, y, r, fill, width=6):
    return '<circle cx="%.0f" cy="%.0f" r="%.0f" fill="%s" stroke="%s" stroke-width="%s"/>' % (
        x, y, r, fill, INK, width)


def line(d, color, width):
    """Trazo de color con borde de tinta."""
    body = '<path d="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"/>'
    return body % (d, INK, width + 10) + body % (d, color, width)


def burst(x, y, inner, outer, spikes, fill, start=0.0):
    points = []
    for i in range(spikes * 2):
        r = outer if i % 2 == 0 else inner
        a = start + math.pi * i / spikes - math.pi / 2
        points.append((x + r * math.cos(a), y + r * math.sin(a)))
    return poly(points, fill)


def crown(x, base, wide, tall, fill, gem):
    half = wide / 2
    points = [(x - half, base), (x - half - 14, base - tall * 0.8), (x - half * 0.5, base - tall * 0.45),
              (x, base - tall), (x + half * 0.5, base - tall * 0.45), (x + half + 14, base - tall * 0.8), (x + half, base)]
    tips = [points[1], points[3], points[5]]
    return poly(points, fill) + "".join(disc(px, py, 11, gem, 5) for px, py in tips) + "".join(
        disc(x + k * half * 0.55, base - 14, 7, gem, 4) for k in (-1, 0, 1))


def perpetuo(view):
    """Oro viejo, capa roja, corona sobre la boina y banda de presidente."""
    cape = shape("M190 268Q70 420 52 606L150 580L230 612L320 584L410 612L490 580L588 606Q570 420 450 268Z", "#D3123F")
    trim = line("M66 590L150 566L230 596L320 568L410 596L490 566L574 590", "#FFF3C4", 12)
    top = crown(MID, 158, 190, 118, "#00E5A8", "#FF1F8F")
    sash = line("M226 322L396 486", "#FF1F8F", 26) + line("M226 322L396 486", "#FFF3C4", 6)
    medals = "".join(burst(x, y, 9, 20, 7, "#00E5A8") for x, y in ((400, 330), (430, 368), (392, 384)))
    return cape + trim, top, sash + medals, ""


def mayoria(view):
    """Azul eléctrico, con su coro de setas menores y papeletas a favor."""
    def fan(x, y, size, cap):
        return (shape("M%d %dq%d %d 0 %dh%dq%d %d 0 %dZ" % (x - size * 0.4, y, -8, size, size * 1.6, size * 0.8, 8, -size, -size * 1.6), "#FFF3C4")
                + shape("M%d %dQ%d %d %d %dZ" % (x - size, y + 6, x, y - size * 2, x + size, y + 6), cap)
                + ("" if view in ("_n", "_ne") else disc(x - size * 0.18, y + size * 0.5, 7, INK, 0) + disc(x + size * 0.22, y + size * 0.5, 7, INK, 0)))
    choir = fan(80, 300, 56, "#FFD400") + fan(560, 300, 56, "#FFD400") + fan(66, 470, 48, "#FF6A00") + fan(574, 470, 48, "#FF6A00")
    pole = line("M320 170V36", "#FFD400", 10)
    vote = poly([(210, 14), (430, 14), (430, 118), (210, 118)], "#FFF3C4") + line("M262 66L304 98L384 34", "#00C853", 18)
    return "", pole + vote, "", choir


def pliegue(view):
    """Negro con costuras de fuego y ocho alas de papel."""
    wings = ""
    for i in range(8):
        a = math.radians(-172 + i * (164 / 7))
        tip = (MID + 306 * math.cos(a), 372 + 340 * math.sin(a))
        left = (MID + 120 * math.cos(a - 0.2), 372 + 120 * math.sin(a - 0.2))
        right = (MID + 120 * math.cos(a + 0.2), 372 + 120 * math.sin(a + 0.2))
        wings += poly([(MID, 400), left, tip], "#FF3D00") + poly([(MID, 400), tip, right], "#FFC400")
    eight = "" if view in ("_n", "_ne") else line(
        "M320 424C290 398 290 372 320 372C350 372 350 398 320 424C284 454 284 488 320 488C356 488 356 454 320 424", "#FFC400", 12)
    return wings, "", eight, ""


def usura(view):
    """Fucsia, con corona de oro, collar de monedas y sacos."""
    head = MID + (17 if view == "_e" else 0)
    sacks = "".join(shape("M%d 610q-70 -120 18 -166l-22 -34h84l-22 34q88 46 18 166Z" % x, "#4C2A12") + disc(x + 38, 530, 26, "#FFD400") for x in (52, 508))
    rays = burst(MID, 330, 200, 300, 16, "#00C2A8")
    coins = "".join(disc(MID + k * 27, 374 - abs(k) * 7, 15, "#FFD400") for k in range(-3, 4))
    return sacks, crown(head, 262, 150, 150, "#FFD400", "#00E5FF"), coins, rays


def palabra(view):
    """Carmesí, rodeado de ondas, con bocinas a los lados de la cabeza."""
    rings = "".join(line("M%d %dA%d %d 0 0 1 %d %d" % (MID - r, 380, r, r, MID + r, 380), c, 16)
                    for r, c in ((290, "#FFD400"), (240, "#FF6A00"), (190, "#FFF3C4")))
    horns = "".join(poly([(MID + s * 70, 330), (MID + s * 190, 250), (MID + s * 214, 420), (MID + s * 70, 372)], "#FFD400")
                    + shape("M%d 250q%d 85 %d 170" % (MID + s * 190, s * 44, s * 24), "#6A2BA8") for s in (-1, 1))
    bang = poly([(290, 70), (350, 70), (336, 190), (304, 190)], "#FFF3C4") + disc(MID, 226, 20, "#FFF3C4")
    return "", bang, "", rings + horns


def carrito(view):
    """Violeta, montado en el carro de la compra que manda, con sirena y banderas."""
    basket = poly([(40, 330), (600, 330), (548, 540), (92, 540)], "#8894B5")
    mesh = "".join(line("M%d 340L%d 530" % (70 + k * 100, 112 + k * 83), "#DDE4F5", 5) for k in range(6)) + line("M64 432H576", "#DDE4F5", 5)
    flags = "".join(line("M%d 340V120" % x, "#FFD400", 8) + poly([(x, 112), (x + s * 92, 146), (x, 186)], "#FF6A00") for x, s in ((74, -0.6), (566, 0.6)))
    wheels = "".join(disc(x, 584, 36, "#2B2140") + disc(x, 584, 14, "#FFD400") for x in (130, 510))
    head = MID + (37 if view == "_e" else 0)
    siren = burst(head, 214, 62, 112, 12, "#FFD400") + shape("M%d 268v-52a50 50 0 0 1 100 0v52Z" % (head - 50), "#FF1744") + line("M%d 268h132" % (head - 66), "#8894B5", 14)
    return flags + basket + mesh + wheels, siren, "", ""


# Raza: archivo de origen, tono, saturación, brillo, hasta qué claridad se tiñe y objetos.
BOSSES = {
    "jubilado": ("jubilado_hierro", 46, 0.95, 1.05, 0.86, perpetuo),
    "mohocrata": ("mohocrata", 214, 0.95, 1.0, 0.86, mayoria),
    "plegado": ("plegado", 262, 0.5, 0.26, 0.97, pliegue),
    "grux": ("grux", 316, 0.85, 0.92, 0.86, usura),
    "eco": ("eco", 348, 0.88, 0.68, 0.94, palabra),
    "manada": ("manada", 276, 0.8, 1.0, 0.86, carrito),
}


def main():
    for race, (base, hue, sat, light, clear, things) in BOSSES.items():
        for view in VIEWS:
            text = (ROOT / (base + view + ".svg")).read_text(encoding="utf-8")
            text = re.sub(r"#[0-9A-Fa-f]{6}\b", lambda m: tone(m.group(0), hue, sat, light, clear), text)
            start = text.index(">", text.index("<svg")) + 1
            body = text[start:text.rindex("</svg>")]
            behind, top, chest, always = things(view)
            group = '<g transform="translate(%d %d)">%s</g>' % (*SHIFT, body)
            layers = [group, behind, top] if view in ("_n", "_ne") else [behind, group, chest if view != "_e" else "", top]
            head = '<svg xmlns="http://www.w3.org/2000/svg" width="480" height="480" viewBox="0 0 %d %d">' % (SIDE, SIDE)
            (ROOT / ("jefe_%s%s.svg" % (race, view))).write_text(head + always + "".join(layers) + "</svg>\n", encoding="utf-8")


if __name__ == "__main__":
    main()
