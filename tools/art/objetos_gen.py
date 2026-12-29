"""Dibuja los objetos sueltos del juego en art/shared/props/ (ADR 0117).

Uso: python tools/art/objetos_gen.py [nombre ...]
Dibujo propio en SVG, con las formas y degradados de `rare_pieces_gen.py`. Cada objeto lleva
su alto en unidades del mundo (un vecino mide unas 36 y el protagonista, unas 53). El SVG sale
a `DENSIDAD` píxeles por unidad y `PropArt` deduce de ahí el tamaño: no se repite en el código.
"""

import math
import re
import sys

import rare_pieces_gen as base
from rare_pieces_gen import INK, OUT, SHINE, bolt, disc, line, shape, tube

DENSIDAD = 3
base.GRADIENTS.update({
    "screen": ("#B4F9FF", "#00E5FF", "#0786A8"),
    "lime": ("#EEFF9A", "#C6FF00", "#6E9400"),
    "wood": ("#C98A52", "#8A5A34", "#4E2E1C"),
    "white": ("#FFFFFF", "#ECE9F2", "#A9A4BC"),
    "tea": ("#FFC27A", "#D9701E", "#8A3A10"),
})
CLAROS = {nombre: tonos[0] for nombre, tonos in base.GRADIENTS.items()}
OSCUROS = {nombre: tonos[2] for nombre, tonos in base.GRADIENTS.items()}
CIAN, ROSA, AMARILLO, LIMA, HUESO = "#00E5FF", "#FF1F8F", "#FFD400", "#C6FF00", "#FFF8E6"


def oval(x, y, rx, ry, fill, width=3.2):
    paint = f"url(#{fill})" if fill in base.GRADIENTS else fill
    borde = f'stroke="{INK}" stroke-width="{width}"' if width else ""
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{paint}" {borde}/>'


_fondo = 0.0


def suelo(x, y, rx, ry=None):
    global _fondo
    _fondo = max(_fondo, y + (ry or rx * 0.2))
    return oval(x, y, rx, ry or rx * 0.2, INK, 0).replace("/>", ' opacity="0.42"/>')


def rect(x, y, w, h, fill, r=4, width=3.2):
    r = min(r, w / 2, h / 2)
    return shape(
        f"M{x + r} {y}H{x + w - r}Q{x + w} {y} {x + w} {y + r}V{y + h - r}Q{x + w} {y + h} {x + w - r} {y + h}"
        f"H{x + r}Q{x} {y + h} {x} {y + h - r}V{y + r}Q{x} {y} {x + r} {y}Z", fill, width)


def bloque(x, y, w, h, fondo, fill, width=3.2):
    """Caja con volumen: frente, tapa clara y costado oscuro hacia la derecha."""
    dx, dy = fondo, fondo * 0.6
    return (
        shape(f"M{x} {y}l{dx} {-dy}h{w}l{-dx} {dy}Z", CLAROS.get(fill, fill), width)
        + shape(f"M{x + w} {y}l{dx} {-dy}v{h}l{-dx} {dy}Z", OSCUROS.get(fill, fill), width)
        + shape(f"M{x} {y}h{w}v{h}h{-w}Z", fill, width)
    )


def giro(cuerpo, grados, x=60, y=60):
    return f'<g transform="rotate({grados} {x} {y})">{cuerpo}</g>'


def brillo(d, ancho=3, alfa=0.75):
    return line(d, SHINE, ancho, alfa)


def ojo(x, y, r=5, iris=CIAN, mira=0):
    return disc(x, y, r, HUESO, 2) + f'<circle cx="{x + mira}" cy="{y}" r="{r * 0.5}" fill="{INK}"/><circle cx="{x + mira - r * 0.15}" cy="{y - r * 0.2}" r="{r * 0.2}" fill="{iris}"/>'


def nota(x, y, color):
    return line(f"M{x} {y}V{y - 13}L{x + 8} {y - 10}", INK, 5) + line(f"M{x} {y}V{y - 13}L{x + 8} {y - 10}", color, 2.2) + disc(x - 3, y, 4, color, 2)


# Mobiliario y piezas de misión -------------------------------------------------
def caja():
    c = suelo(64, 108, 52) + bloque(12, 44, 80, 62, 20, "wood")
    c += line("M12 64H92M12 86H92", INK, 2.4) + line("M34 47V104M70 47V104", "#4E2E1C", 1.6, 0.6)
    c += shape("M12 44H22V106H12ZM82 44H92V106H82Z", "rust") + shape("M22 96L74 48L82 48V56L30 106H22Z", "wood", 2.6)
    for x, y in ((17, 51), (17, 99), (87, 51), (87, 99)):
        c += bolt(x, y, 3)
    return c + shape("M42 62L62 58L64 76L44 80Z", "bone", 2.2) + line("M48 66L58 64M48 72L60 69", ROSA, 2.2) + brillo("M36 38L98 36", 2.4, 0.5)


def caja_rota():
    c = suelo(75, 66, 66, 9) + shape("M14 62L20 30L58 38L62 62Z", "wood") + line("M18 46L60 50", INK, 2.2)
    c += shape("M52 64L70 16L84 20L72 64Z", "wood") + line("M66 34L76 38", INK, 2) + shape("M78 64L92 30L126 24L132 62Z", "wood") + line("M86 46L130 42", INK, 2.2)
    c += shape("M8 66L44 54L48 62L14 74Z", "rust", 2.8) + shape("M86 70L136 58L140 66L94 78Z", "rust", 2.8)
    c += bolt(16, 68, 2.8) + bolt(132, 63, 2.8) + line("M30 40L36 58M106 34L104 56", "#4E2E1C", 1.8, 0.7)
    return c + shape("M60 70L74 64L82 72L66 78Z", "bone", 2) + line("M100 28L106 18M70 16L66 8", INK, 3)


def terminal():
    c = suelo(44, 122, 34, 7) + bloque(20, 70, 40, 52, 10, "blue") + rect(26, 78, 28, 5, "dark", 2, 1.8)
    c += shape("M14 66L20 56H66L74 62L64 74H18Z", "steel") + "".join(disc(26 + i * 10, 65, 2.8, col, 1.4) for i, col in enumerate(("pink", "yellow", "lime", "bone")))
    c += bloque(10, 14, 54, 42, 11, "steel") + rect(16, 20, 42, 30, "screen", 5, 2.6)
    c += line("M22 28H42M22 35H50M22 42H34", INK, 2.6) + brillo("M53 25V40", 2.2, 0.6)
    c += tube("M60 112Q74 116 78 124", ROSA, 2) + line("M40 8L44 0", INK, 3) + disc(45, 1, 3, "pink", 1.6)
    return c + line("M28 92H48M28 99H48M28 106H48", INK, 2.4)


def consola():
    c = suelo(62, 100, 52, 9) + bloque(14, 62, 84, 38, 12, "purple")
    c += shape("M10 60L22 36H104L112 54L98 64H12Z", "steel") + shape("M28 40H66L62 54H22Z", "screen", 2.4) + line("M32 49L38 44L44 50L50 43L58 47", INK, 2.2)
    for i, col in enumerate(("pink", "yellow", "lime", "pink", "blue", "yellow")):
        c += disc(75 + (i % 3) * 11, 43 + (i // 3) * 10, 3.4, col, 1.6)
    c += tube("M94 38V22", "#8894B5", 3) + disc(94, 18, 5.5, "pink", 2.4) + rect(24, 72, 30, 18, "dark", 3, 2.4) + line("M29 77H49M29 81H49M29 85H49", "#8894B5", 1.6)
    return c + disc(78, 82, 9, "bone", 2.6) + line("M78 82L83 77", ROSA, 2.6) + brillo("M30 38H60", 2, 0.7)


def objetivo():
    """Observador de los Ecos: una lente que mira desde su trípode."""
    c = suelo(46, 116, 34, 7) + tube("M46 60L24 114", "#8894B5", 3.4) + tube("M46 60L70 114", "#8894B5", 3.4) + tube("M46 60V110", "#4C5476", 3.4)
    c += shape("M38 50H56L58 66H36Z", "dark") + bloque(16, 22, 44, 32, 10, "purple")
    c += disc(36, 38, 17, "steel") + disc(36, 38, 12, "dark", 2.4) + disc(36, 38, 7.5, "screen", 2) + disc(36, 38, 3, INK, 0) + brillo("M29 32Q32 28 37 28", 2.6, 0.9)
    return c + tube("M58 14Q64 4 72 8", ROSA, 2) + disc(73, 9, 3.4, "lime", 1.8) + disc(56, 27, 2.6, "pink", 1.4)


def generador():
    c = suelo(66, 110, 58) + bloque(12, 46, 88, 58, 16, "rust") + rect(18, 100, 14, 8, "dark", 2, 2.4) + rect(80, 100, 14, 8, "dark", 2, 2.4)
    c += rect(19, 54, 36, 40, "dark", 4, 2.6) + line("M24 61H50M24 68H50M24 75H50M24 82H50M24 88H50", "#8894B5", 2.4)
    c += disc(77, 72, 17, "yellow") + disc(77, 72, 12, "bone", 2) + shape("M80 61L69 74H76L73 84L85 70H78Z", "orange", 1.8)
    c += rect(36, 16, 13, 28, "steel", 3) + shape("M33 12H52V19H33Z", "steel", 2.6) + shape("M36 10Q32 2 41 -4Q41 2 47 0Q52 6 48 11Z", "screen", 2.2)
    c += tube("M100 88Q120 90 116 106", ROSA, 2.6) + shape("M64 36Q64 24 78 24Q92 24 92 36", "none", 5) + bolt(17, 51, 2.8) + bolt(95, 51, 2.8) + brillo("M30 41H60", 2.6, 0.5)
    return c + line("M88 96L94 90", "#5F2418", 2.4)


def antena():
    c = suelo(48, 176, 34, 7) + tube("M48 40L24 172", "#A866E0", 3.6) + tube("M48 40L72 172", "#6A2BA8", 3.6) + tube("M48 24V170", "#8894B5", 4)
    c += line("M40 84H56M35 112H61M30 140H66M40 84L61 112M56 84L35 112M35 112L66 140M61 112L30 140", INK, 4) + line("M40 84H56M35 112H61M30 140H66M40 84L61 112M56 84L35 112M35 112L66 140M61 112L30 140", "#A9B4D4", 1.6)
    c += tube("M18 52H78", "#00E5FF", 3) + tube("M26 38H70", "#00E5FF", 3)
    c += shape("M52 66Q50 88 74 92Q90 76 78 58Z", "steel") + oval(68, 74, 17, 8, "white", 2.6).replace("<ellipse", '<ellipse transform="rotate(52 68 74)"') + tube("M69 74L84 68", "#FF6A00", 2)
    c += disc(48, 18, 8, "pink") + brillo("M44 15Q46 12 49 12", 2.2, 0.9)
    return c + tube("M26 172Q40 150 50 160Q60 170 62 176", "#FFD400", 2)


def camara():
    c = suelo(44, 118, 24, 6) + tube("M44 60V114", "#8894B5", 5) + shape("M30 110H58L62 118H26Z", "dark") + shape("M36 54H54L51 68H39Z", "rust")
    c += bloque(12, 26, 54, 28, 10, "blue") + shape("M8 22L20 13H82L68 24H8Z", "steel")
    c += disc(28, 41, 12, "steel") + disc(28, 41, 7.5, "dark", 2) + disc(28, 41, 3.6, ROSA, 0) + brillo("M22 36Q25 32 29 32", 2.2, 0.9)
    return c + disc(56, 34, 3, "pink", 1.6) + line("M50 44H61M50 48H58", INK, 2.2) + tube("M64 50Q76 58 46 74", "#FFD400", 1.8)


def panel():
    """Archivador con teclado: lo usan de archivo, de tablón y de cuadro de mandos."""
    c = suelo(48, 118, 40, 7) + bloque(12, 22, 58, 94, 12, "steel") + rect(19, 30, 44, 22, "screen", 4, 2.6) + line("M25 37H49M25 44H42", INK, 2.6) + brillo("M58 34V46", 2.2, 0.6)
    for fila in range(3):
        for col in range(3):
            c += disc(28 + col * 13, 63 + fila * 11, 3.9, ("pink", "yellow", "lime")[(fila + col) % 3], 1.8)
    c += rect(19, 94, 44, 16, "blue", 2, 2.4) + rect(33, 100, 16, 4, "bone", 2, 1.6) + shape("M42 94L46 86L64 88L62 94Z", "bone", 2)
    return c + bolt(16.5, 26, 2.2) + bolt(65.5, 26, 2.2) + brillo("M22 18H66", 2.2, 0.6)


def contestador():
    c = suelo(62, 110, 48) + bloque(18, 66, 76, 40, 12, "purple") + shape("M24 66Q26 34 62 34Q98 34 102 58L92 66Z", "blue") + disc(60, 52, 13, "bone") + disc(60, 52, 5, "dark", 2)
    for i in range(6):
        c += f'<circle cx="{60 + 9 * [1, .5, -.5, -1, -.5, .5][i]}" cy="{52 + 9 * [0, .87, .87, 0, -.87, -.87][i]}" r="2" fill="{INK}"/>'
    c += shape("M8 36Q8 10 62 10Q116 10 116 36Q108 46 94 38Q92 28 62 28Q32 28 30 38Q16 46 8 36Z", "pink") + brillo("M22 24Q38 16 62 16", 3, 0.7)
    c += rect(28, 74, 34, 12, "screen", 3, 2.4) + line("M33 80H50", INK, 2.4) + disc(74, 80, 4, "yellow", 1.8) + disc(85, 80, 4, "lime", 1.8) + line("M28 96H84", INK, 3)
    return c + tube("M100 92Q116 96 108 104Q98 110 112 114", ROSA, 2.4)


def robot_apagado():
    c = suelo(70, 104, 62, 10) + shape("M12 66Q8 92 24 98L40 94L38 62Z", "blue") + shape("M128 66Q132 92 116 98L100 94L102 62Z", "blue") + disc(20, 98, 8, "dark", 2.8) + disc(120, 98, 8, "dark", 2.8)
    c += shape("M32 56Q70 46 108 56L112 98Q70 110 28 98Z", "steel") + rect(48, 66, 44, 26, "rust", 4) + line("M54 74L66 84M66 74L54 84", INK, 3) + disc(80, 79, 6, "bone", 2.2) + line("M80 79L77 75", ROSA, 2.2)
    cabeza = shape("M40 50Q36 14 70 12Q104 14 100 50Q70 60 40 50Z", "steel") + rect(47, 27, 46, 17, "dark", 7, 2.8) + line("M54 31L62 40M62 31L54 40M78 31L86 40M86 31L78 40", ROSA, 3) + brillo("M50 22Q58 17 68 17", 3)
    cabeza += tube("M70 12Q72 2 82 6", "#8894B5", 2.4) + disc(84, 7, 4, "pink", 2)
    c += giro(cabeza, -9, 70, 50)
    return c + shape("M84 92L104 90L106 100L88 102Z", "dark", 2.4) + tube("M36 60Q26 48 34 40", AMARILLO, 2) + tube("M34 64Q20 56 22 48", CIAN, 2) + line("M96 58L102 66L97 70", INK, 2.2)


def guardado():
    c = oval(80, 74, 72, 18, "#00E5FF", 0).replace("/>", ' opacity="0.22"/>') + f'<ellipse cx="80" cy="74" rx="70" ry="17" fill="none" stroke="{CIAN}" stroke-width="3.4" opacity="0.8"/><ellipse cx="80" cy="74" rx="50" ry="11.5" fill="none" stroke="{ROSA}" stroke-width="2.6" opacity="0.8"/>'
    c += shape("M54 74Q54 82 80 82Q106 82 106 74L100 64H60Z", "dark") + oval(80, 64, 20, 6, "steel") + shape("M73 34H87L91 62H69Z", "steel") + line("M74 46H86M73 54H87", INK, 2.4)
    return c + disc(80, 23, 15, "lime") + disc(80, 23, 8, "bone", 2) + disc(80, 23, 3, ROSA, 0) + brillo("M70 18Q74 11 81 11", 3, 0.9) + bolt(62, 74, 2.8) + bolt(98, 74, 2.8)


def mirador():
    c = suelo(100, 164, 84, 11)
    for x in (34, 146):
        c += shape(f"M{x} 92H{x + 12}V164H{x}Z", "wood")
    c += tube("M46 156L146 104", "#8A5A34", 5) + tube("M46 104L146 156", "#8A5A34", 5) + shape("M18 80L34 68H176L182 80V96H18Z", "wood") + line("M18 82H180M62 70L56 94M106 70L104 94M148 70L150 94", INK, 2.4)
    c += tube("M28 78V44", "#8A5A34", 4) + tube("M172 78V44", "#8A5A34", 4) + tube("M26 54H174", "#C98A52", 4)
    c += shape("M14 38L40 10H162L188 38L176 44H24Z", "rust") + line("M56 12L46 42M82 12L78 43M108 12L110 43M134 12L142 42", INK, 2.6) + brillo("M46 16H92", 3, 0.4)
    c += tube("M100 10V-14", "#8894B5", 3) + shape("M102 -14L136 -6L102 4Z", "pink", 2.8)
    c += shape("M86 60L122 52L126 62L90 70Z", "steel") + disc(124, 57, 7, "screen", 2.6) + tube("M100 66V78", "#4C5476", 3.4)
    return c + tube("M66 96V164", "#C98A52", 3.4) + tube("M84 96V164", "#C98A52", 3.4) + line("M66 108H84M66 122H84M66 136H84M66 150H84", INK, 6) + line("M66 108H84M66 122H84M66 136H84M66 150H84", "#C98A52", 2.6)


def toldo():
    """Lona tendida, vista desde arriba: también se estira para cubrir los refugios."""
    c = ""
    for i in range(8):
        c += f'<rect x="{8 + i * 28}" y="8" width="28" height="104" fill="{(ROSA, HUESO)[i % 2]}" opacity="0.62"/>'
    c += f'<path d="M8 8H232V60H8Z" fill="#FFFFFF" opacity="0.16"/><path d="M8 60H232V112H8Z" fill="{INK}" opacity="0.2"/>' + line("M8 60H232", INK, 2.6, 0.7) + brillo("M14 57H226", 1.8, 0.4)
    onda = "M8 112" + "".join("q7 9 14 0" for _ in range(16))
    c += shape(onda + "V8H8Z", "none", 4) + shape("M150 78L176 74L180 94L154 98Z", "purple", 2.4) + line("M154 80L158 96M172 76L176 92", HUESO, 1.6)
    for x, y in ((8, 8), (232, 8), (8, 112), (232, 112)):
        c += disc(x, y, 6, "wood", 2.6) + disc(x, y, 2, INK, 0)
    return c


def grieta():
    c = f'<path d="M30 52Q18 34 44 26Q60 6 80 20Q112 20 104 46Q116 70 90 78Q70 96 48 82Q18 82 30 52Z" fill="{INK}" opacity="0.26"/>'
    c += shape("M70 8L56 30L66 38L48 56L60 62L46 92L70 66L60 58L78 42L66 32L78 12Z", "#0B0714", 2.6) + line("M56 30L36 22M48 56L26 60M60 62L88 74M78 42L100 34L106 24", INK, 3.4)
    c += line("M67 22L63 30M68 42L56 55M62 66L54 80", ROSA, 2.2, 0.9)
    for x, y, r in ((34, 40, 6), (90, 56, 7), (40, 76, 5), (84, 24, 5), (98, 66, 4)):
        c += shape(f"M{x - r} {y + r * .4}L{x - r * .3} {y - r * .8}L{x + r} {y - r * .3}L{x + r * .6} {y + r * .8}Z", "steel", 2.2)
    return c


def objeto_perdido():
    c = suelo(60, 104, 44) + shape("M20 100Q6 66 38 48L82 46Q114 64 100 100Q60 110 20 100Z", "orange") + shape("M40 46Q26 26 46 22Q60 28 76 20Q94 26 82 46Q60 54 40 46Z", "orange")
    c += line("M38 47Q60 56 84 46", INK, 7.4) + line("M38 47Q60 56 84 46", "#FFD400", 3.4) + tube("M82 47Q100 44 98 58", AMARILLO, 2)
    c += line("M34 62Q26 78 32 92M84 60Q94 74 90 92M52 28L54 42M70 26L68 42", "#A83A10", 2.6, 0.8) + shape("M44 66L74 62L78 86L48 90Z", "bone", 2.6)
    c += line("M55 72Q56 66 62 67Q68 69 63 75L62 79", INK, 3.2) + disc(62.5, 84, 1.6, INK, 0) + shape("M50 24Q44 8 56 4L62 26Z", "purple", 2.4)
    return c + brillo("M24 74Q28 60 40 54", 3, 0.5)


# Pruebas de los casos ------------------------------------------------------------
def sombrero():
    c = suelo(60, 82, 50, 8) + oval(60, 70, 52, 13, "rust") + shape("M30 66Q28 24 42 18Q52 24 62 18Q80 14 86 30L92 66Q60 78 30 66Z", "rust")
    c += shape("M29 54Q60 66 91 54L92 66Q60 78 30 66Z", "yellow", 2.8) + line("M42 18Q52 34 80 22", "#5F2418", 2.8) + bolt(42, 63, 2.6) + bolt(78, 63, 2.6)
    return c + shape("M58 58L72 57L72 71L59 72Z", "steel", 2.2) + brillo("M36 48Q35 32 42 25", 3, 0.5) + shape("M74 62Q92 34 104 30Q104 48 80 66Z", "blue", 2.4)


def acta():
    hoja = shape("M22 14H76L94 32V106H22Z", "white") + shape("M76 14L94 32H76Z", "steel", 2.6) + line("M34 30H64M34 42H82M34 53H82M34 64H78M34 75H62", "#6A2BA8", 3.2)
    hoja += disc(76, 88, 11, "pink", 2.6) + disc(76, 88, 6, "#A00B58", 0) + shape("M70 97L66 112L74 106L78 98Z", "pink", 2.2) + line("M34 94Q42 84 46 94T58 92", INK, 2.4)
    return suelo(62, 108, 42, 6) + giro(shape("M20 18H88V108H20Z", "bone"), 6, 56, 62) + giro(hoja, -5, 58, 60) + disc(46, 101, 0.1, INK, 0)


def aceite():
    c = shape("M10 40Q20 16 60 20Q88 4 122 18Q158 20 150 42Q140 62 100 56Q66 70 36 58Q2 58 10 40Z", "#150A22", 2.6)
    c += '<path d="M34 38Q46 26 70 30Q58 42 40 46Z" fill="#6A2BA8"/><path d="M46 36Q56 30 66 32Q58 38 48 40Z" fill="#FF1F8F" opacity=".8"/><path d="M96 34Q114 24 132 32Q122 42 102 44Z" fill="#0A7FC2"/><path d="M104 35Q114 30 124 33Q116 38 108 39Z" fill="#C6FF00" opacity=".75"/>'
    return c + brillo("M66 24Q80 18 96 18", 2.6, 0.7) + oval(24, 66, 6, 3, "#150A22", 0) + oval(142, 58, 5, 2.6, "#150A22", 0) + shape("M70 50L84 46L88 52L76 56Z", "steel", 2)


def placa():
    c = suelo(62, 96, 46, 7) + shape("M16 26L100 18L106 84L20 92Z", "#4E2E1C", 3.2) + shape("M12 22L96 14L102 80L16 88Z", "yellow") + shape("M20 29L89 22L94 73L23 80Z", "none", 1.8)
    for x, y in ((19, 28), (90, 21), (95, 74), (22, 81)):
        c += bolt(x, y, 3.2)
    return c + line("M34 42L78 38M35 54L82 50M36 66L62 64", INK, 4.4) + brillo("M24 33L40 31", 3, 0.8) + line("M84 58L90 66L84 72", "#8A5A00", 2.4) + shape("M70 60Q76 56 80 61Q78 68 73 67Z", "rust", 1.6)


def etiqueta():
    c = suelo(60, 94, 44, 7) + shape("M16 58L46 24L104 18L108 78L52 90Z", "bone") + shape("M44 27L104 21L105 36L34 43Z", "pink", 2.4)
    c += disc(35, 58, 6, "steel", 2.4) + disc(35, 58, 2.4, INK, 0) + tube("M35 58Q14 70 18 48Q20 34 6 32", ROSA, 2.2)
    for i, ancho in enumerate((3, 1.6, 4, 2, 3, 1.6, 4.4, 2)):
        c += line(f"M{54 + i * 6} {50 - i * 0.5}L{55 + i * 6} {66 - i * 0.5}", INK, ancho)
    return c + line("M56 76L92 72", "#6A2BA8", 3.2)


def soldadura():
    c = suelo(64, 90, 56, 7) + shape("M10 34L62 26L60 84L12 88Z", "steel") + shape("M66 26L118 32L116 86L64 84Z", "blue") + bolt(20, 42) + bolt(20, 78) + bolt(108, 42) + bolt(108, 78)
    c += line("M64 22Q54 32 65 40Q76 50 63 58Q52 68 65 76Q72 82 64 90", INK, 13) + line("M64 22Q54 32 65 40Q76 50 63 58Q52 68 65 76Q72 82 64 90", "#FF6A00", 8) + line("M64 22Q54 32 65 40Q76 50 63 58Q52 68 65 76Q72 82 64 90", "#FFEE7A", 3)
    return c + line("M30 50L46 48M30 58L42 57", "#4C5476", 2.6) + line("M78 14L84 6M52 16L46 8M66 12V2", AMARILLO, 3) + brillo("M18 36L46 32", 2.6)


def restos_fiesta():
    c = suelo(80, 98, 72, 10) + tube("M8 34Q44 62 84 40Q120 22 152 44", "#6A2BA8", 1.8)
    for x, y, col in ((26, 45, "yellow"), (52, 50, "pink"), (80, 42, "screen"), (108, 32, "lime"), (134, 34, "orange")):
        c += shape(f"M{x - 9} {y}H{x + 9}L{x} {y + 17}Z", col, 2.4)
    c += giro(shape("M20 96L38 58L56 96Q38 102 20 96Z", "pink") + line("M27 84L48 80M32 73L44 70", HUESO, 3) + disc(38, 57, 5, "yellow", 2), -14, 38, 90)
    c += shape("M72 84Q92 78 114 84L110 102Q92 106 76 102Z", "white") + oval(93, 83, 21, 5, "tea", 2.6) + shape("M118 98L132 74L142 78L132 102Z", "blue", 2.6) + oval(137, 76, 6, 3.4, "dark", 2)
    for x, y, col in ((62, 98, CIAN), (12, 92, LIMA), (148, 96, ROSA), (66, 74, AMARILLO), (116, 66, CIAN), (104, 108, AMARILLO)):
        c += f'<rect x="{x}" y="{y}" width="6" height="4" fill="{col}" transform="rotate({x * 7 % 90} {x} {y})"/>'
    return c


def paquete():
    c = suelo(62, 104, 46) + bloque(14, 48, 76, 54, 18, "tea") + shape("M46 48L64 37H76L58 48V102H46Z", "bone", 2.6)
    c += line("M14 74L46 74M58 74L90 74", ROSA, 3.4) + shape("M52 40Q30 20 36 36Q42 44 56 42Q78 22 78 34Q74 44 56 42Z", "pink", 2.6)
    return c + shape("M64 78L84 78V94H64Z", "white", 2.2) + line("M68 83H80M68 88H76", INK, 2)


def banco():
    c = suelo(86, 88, 74, 8)
    for x in (20, 130):
        c += tube(f"M{x} 14V84M{x} 54L{x + 14} 84", "#4C5476", 4.4)
    c += shape("M8 12L150 8L151 20L9 24Z", "wood") + shape("M8 28L150 25L151 36L9 40Z", "wood") + shape("M6 56L20 46H160L152 56Z", "tea") + shape("M6 56H152V64H6Z", "wood") + shape("M152 56L160 46V54L152 64Z", "#4E2E1C", 2.6)
    c += line("M14 51H156", "#8A3A10", 1.8, 0.8) + line("M30 17L70 15M90 31L130 29", "#4E2E1C", 1.8, 0.7) + bolt(20, 17, 2.6) + bolt(130, 14, 2.6) + bolt(20, 33, 2.6) + bolt(130, 31, 2.6)
    return c + shape("M96 38L126 40L122 52L92 50Z", "white", 2.4) + line("M100 43L118 44M99 47L112 48", "#6A2BA8", 2)


def tablon():
    c = suelo(64, 126, 46, 6) + tube("M22 20V124", "#8A5A34", 5) + tube("M106 20V124", "#8A5A34", 5) + shape("M4 20L16 4H112L124 20Z", "rust") + rect(12, 20, 104, 66, "wood", 3) + rect(19, 27, 90, 52, "tea", 2, 2.4)
    for x, y, a, col in ((24, 31, -4, "white"), (52, 30, 3, "yellow"), (80, 32, -2, "white"), (30, 55, 5, "pink"), (60, 56, -5, "white"), (84, 58, 6, "lime")):
        c += giro(shape(f"M{x} {y}H{x + 21}V{y + 20}H{x}Z", col, 2) + line(f"M{x + 4} {y + 8}H{x + 17}M{x + 4} {y + 13}H{x + 13}", INK, 1.8) + disc(x + 10, y + 1, 2.2, "pink", 1), a, x + 10, y + 10)
    return c + brillo("M22 9H70", 2.4, 0.5)


# Lo que pinta `PrankProp`: bromas, fama, entierros y culto ------------------------
def poste(x, y0, y1, ancho=9):
    return shape(f"M{x - ancho / 2} {y0}L{x} {y0 - 5}L{x + ancho / 2} {y0}V{y1}H{x - ancho / 2}Z", "wood") + line(f"M{x - 1} {y0 + 6}V{y1 - 6}", "#4E2E1C", 1.6, 0.7)


def hierba(x, y):
    return line(f"M{x} {y}l-6 -11M{x} {y}l0 -14M{x} {y}l7 -10", INK, 5) + line(f"M{x} {y}l-6 -11M{x} {y}l0 -14M{x} {y}l7 -10", "#2FBF71", 2.4)


def cartel_broma():
    c = suelo(64, 128, 28, 6) + poste(60, 12, 126, 11) + giro(shape("M6 26L108 20L122 46L110 74L8 72L14 48Z", "bone") + line("M24 36H92M24 48H76M24 60H88", "#6A2BA8", 5) + bolt(60, 28, 3) + bolt(60, 68, 3) + shape("M84 54Q94 46 100 56Q98 68 88 66Z", "pink", 2.2), -3, 60, 48)
    return c + shape("M42 88L82 84L84 96L44 100Z", "wood", 2.8) + hierba(46, 126) + hierba(76, 127)


def cartel_busca():
    c = suelo(56, 158, 28, 6) + poste(56, 6, 156, 11) + giro(shape("M8 14L104 10L106 118L94 122L88 116L10 120Z", "bone") + shape("M88 116L94 122L106 118L104 104Z", "tea", 2.4) + rect(20, 42, 72, 58, "tea", 2, 2.4), 2, 56, 66)
    # La foto se parece poco, pero los cuatro brazos ayudan.
    for d in ("M46 86Q30 78 27 62", "M66 86Q82 78 86 62", "M44 92Q32 94 27 88", "M68 92Q80 94 86 88"):
        c += tube(d, "#6A2BA8", 4)
    c += shape("M42 100Q42 82 56 82Q71 82 72 100Z", "purple", 2.6) + shape("M42 64Q40 46 56 46Q73 46 72 64Q70 82 57 82Q44 82 42 64Z", "lime", 2.8) + shape("M44 54L42 38L52 46L58 35L63 46L72 40L70 55Q56 46 44 54Z", "orange", 2.4)
    c += ojo(50, 64, 4.4) + disc(64, 63, 6, "screen", 2) + disc(64, 63, 2, INK, 0) + line("M49 74L64 72M53 71V76M59 70V75", INK, 2.4) + line("M30 109H82", ROSA, 4.4) + bolt(56, 15, 3)
    return c + hierba(40, 157) + hierba(72, 158)


def ropa(x, y, tipo, color, claro):
    if tipo == "camisa":
        r = shape(f"M{x - 16} {y}L{x - 26} {y + 16}L{x - 16} {y + 22}L{x - 13} {y + 17}L{x - 14} {y + 46}Q{x} {y + 52} {x + 14} {y + 46}L{x + 13} {y + 17}L{x + 16} {y + 22}L{x + 26} {y + 16}L{x + 16} {y}Q{x} {y + 10} {x - 16} {y}Z", color, 2.8)
        r += line(f"M{x} {y + 14}V{y + 42}", INK, 1.8) + line(f"M{x - 8} {y + 24}L{x - 7} {y + 40}", claro, 2.4, 0.7)
    elif tipo == "calzon":
        r = shape(f"M{x - 17} {y}H{x + 17}L{x + 20} {y + 34}Q{x + 11} {y + 38} {x + 3} {y + 34}L{x} {y + 18}L{x - 3} {y + 34}Q{x - 11} {y + 38} {x - 20} {y + 34}Z", color, 2.8)
        r += "".join(disc(x + a, y + b, 2.6, HUESO, 0) for a, b in ((-10, 12), (9, 10), (-12, 26), (12, 25), (0, 9)))
    else:
        r = shape(f"M{x - 12} {y}H{x + 12}L{x + 10} {y + 58}L{x + 3} {y + 52}L{x - 2} {y + 60}L{x - 11} {y + 54}Z", color, 2.8) + line(f"M{x - 9} {y + 14}H{x + 9}M{x - 9} {y + 26}H{x + 9}M{x - 9} {y + 38}H{x + 9}", claro, 3.4)
    for a in (-10, 10):
        r += rect(x + a - 2, y - 6, 4, 11, "yellow", 1, 1.6)
    return r


def tendedero(lleno=True):
    c = suelo(18, 108, 20, 5) + suelo(166, 108, 20, 5) + poste(14, 12, 106, 9) + poste(162, 12, 106, 9) + tube("M2 20H26", "#8A5A34", 4) + tube("M150 20H174", "#8A5A34", 4)
    cuerda = "M14 21Q88 40 162 21"
    c += line(cuerda, INK, 5) + line(cuerda, HUESO, 2)
    c += ropa(46, 28, "camisa", "pink", "#FFB6DA")
    if lleno:
        c += ropa(92, 31, "calzon", "screen", "#B4F9FF") + ropa(130, 28, "bufanda", "lime", "#6A2BA8")
    return c + hierba(24, 107) + hierba(154, 107)


def tendedero_vacio():
    return tendedero(False)


def lapida():
    c = suelo(62, 104, 56, 9) + shape("M10 100Q14 84 40 84H88Q112 86 114 100Q92 110 60 110Q24 110 10 100Z", "rust")
    c += shape("M28 92L30 34Q34 10 58 10Q84 10 88 34L90 92Z", "steel") + shape("M88 34L90 92L98 88L95 36Q90 14 66 9Q84 14 88 34Z", "#4C5476", 2.6)
    c += line("M59 24V52M48 34H70", INK, 6.4) + line("M59 24V52M48 34H70", "#C9D3EA", 2.2) + line("M42 64H76M47 74H70", INK, 3.2) + line("M34 40L40 48L36 56M84 74L78 82L82 90", INK, 2.2) + brillo("M36 32Q40 18 54 16", 3, 0.7)
    c += line("M18 100V82M104 102V84", "#17703F", 4)
    for x, y, col in ((18, 78, "pink"), (104, 80, "yellow")):
        c += "".join(disc(x + a, y + b, 4.4, col, 1.8) for a, b in ((-5, 0), (5, 0), (0, -5), (0, 5))) + disc(x, y, 3, HUESO, 1.4)
    return c + hierba(34, 100) + hierba(84, 102)


def alijo():
    c = shape("M6 40Q10 14 62 12Q116 14 118 40Q112 62 62 64Q10 62 6 40Z", "rust") + shape("M20 40Q24 24 62 22Q100 24 104 40Q98 54 62 56Q24 54 20 40Z", "#2A1410", 2.6)
    c += shape("M44 40L48 28L84 26L88 38L84 50L48 52Z", "wood", 2.6) + shape("M44 40L88 38L87 43L45 45Z", "steel", 2) + rect(61, 37, 9, 10, "yellow", 2, 2)
    c += giro(shape("M10 26L98 46L96 54L8 34Z", "pink", 2.8), 3, 60, 40) + giro(shape("M18 54L106 24L108 32L20 62Z", "pink", 2.8), 3, 60, 40)
    for x, y, r in ((14, 56, 5), (110, 54, 6), (104, 16, 4.4), (24, 14, 5)):
        c += shape(f"M{x - r} {y + r * .5}L{x - r * .2} {y - r * .8}L{x + r} {y}L{x + r * .4} {y + r * .8}Z", "tea", 2)
    return c


def quiosco():
    c = suelo(92, 182, 82, 10) + bloque(18, 96, 128, 82, 20, "blue") + rect(26, 104, 112, 40, "dark", 2, 2.8)
    for i, col in enumerate(("white", "bone", "white", "yellow")):
        x = 30 + i * 27
        c += shape(f"M{x} 108H{x + 22}V140H{x}Z", col, 2.2) + line(f"M{x + 4} 114H{x + 18}", INK, 3.6) + rect(x + 4, 119, 14, 9, ("pink", "screen", "lime", "orange")[i], 1, 1.4) + line(f"M{x + 4} 133H{x + 18}M{x + 4} 137H{x + 13}", "#8894B5", 1.6)
    c += shape("M12 144H152L146 154H18Z", "wood", 2.8)
    for i, (x, col) in enumerate(((28, "white"), (62, "yellow"), (98, "white"))):
        c += shape(f"M{x} 158H{x + 28}V174H{x}Z", col, 2.2) + line(f"M{x + 4} 163H{x + 24}M{x + 4} 168H{x + 18}", INK, 2)
    c += shape("M4 96L22 52H150L176 84L158 96Z", "pink")
    for i in range(5):
        a, b = 34 + i * 26, 22 + i * 29
        c += shape(f"M{a} 52H{a + 13}L{b + 14} 96H{b}Z", "bone", 1.8)
    c += "".join(shape(f"M{4 + i * 14} 96q7 12 14 0Z", ("pink", "bone")[i % 2], 2.2) for i in range(11)) + brillo("M28 57H140", 2.6, 0.4)
    c += tube("M58 52V40", "#8894B5", 4) + tube("M120 52V40", "#8894B5", 4) + bloque(42, 14, 94, 28, 8, "yellow")
    return c + shape("M136 60L158 58L166 74L146 78Z", "white", 2) + line("M144 65L156 64M147 71L159 70", INK, 2)


def altar():
    c = suelo(80, 166, 74, 10) + '<circle cx="78" cy="70" r="62" fill="#FFD400" opacity=".2"/>'
    for i in range(9):
        c += giro(shape("M73 38L78 6L83 38Z", "yellow", 2.4), -88 + i * 22, 78, 78)
    c += bloque(12, 142, 124, 22, 14, "steel") + bloque(34, 114, 80, 26, 12, "steel") + shape("M40 114L54 105H114L102 114V130L95 122L88 132L80 122L72 132L64 122L56 132L48 122L40 130Z", "purple", 2.8) + line("M46 118H98", AMARILLO, 2.6)
    for x, alto in ((22, 26), (126, 20), (14, 14)):
        c += shape(f"M{x - 6} {140 - alto}H{x + 6}V141H{x - 6}Z", "bone", 2.6) + line(f"M{x - 3} {141 - alto}v7", HUESO, 3) + shape(f"M{x} {120 - alto}Q{x + 9} {132 - alto} {x} {139 - alto}Q{x - 9} {132 - alto} {x} {120 - alto}Z", "orange", 2) + oval(x, 134 - alto, 2.4, 3.6, "#FFEE7A", 0)
    c += line("M24 154H60M70 154H76", INK, 2.6)
    for x, y, col in ((92, 156, "pink"), (106, 158, "yellow"), (120, 155, "screen")):
        c += disc(x, y, 5, col, 2) + disc(x, y, 1.8, HUESO, 0)
    return c


# Objetos con manías ---------------------------------------------------------------
def altavoz():
    c = suelo(58, 110, 40) + bloque(20, 26, 58, 82, 14, "steel") + disc(49, 82, 20, "dark") + disc(49, 82, 13, "blue", 2.4) + disc(49, 82, 5, "dark", 2) + disc(49, 46, 11, "dark", 2.8) + disc(49, 46, 4.5, "blue", 1.8)
    c += disc(28, 34, 3, "lime", 1.6) + brillo("M34 74Q38 66 45 65", 3, 0.7)
    # La mordaza: por eso solo suena silencio.
    return c + shape("M14 62L88 56L98 50V60L88 68L14 74Z", "pink", 2.8) + line("M22 68L80 62", "#A00B58", 2) + shape("M88 58L106 50L100 62L108 72L90 66Z", "pink", 2.6)


def anillo():
    c = suelo(60, 100, 36, 6) + line("M60 98A28 27 0 1 1 60.1 98", INK, 16) + line("M60 98A28 27 0 1 1 60.1 98", "#FFD400", 10) + line("M37 60Q42 48 54 45M84 84Q78 94 68 96", "#FFF6B8", 3.4) + line("M36 80Q42 92 54 96", "#B87A00", 3)
    c += shape("M42 32L50 18H72L80 32L61 54Z", "screen") + line("M42 32H80M50 18L54 32L61 54L68 32L72 18", INK, 2) + brillo("M49 28L53 22", 3, 0.9)
    return c + ojo(52, 82, 5) + ojo(68, 82, 5) + line("M54 93Q60 88 66 93", INK, 2.4) + shape("M94 40Q102 52 94 56Q86 52 94 40Z", "screen", 2.2)


def bateria():
    c = suelo(60, 108, 32) + shape("M32 30V96Q60 110 88 96V30Z", "lime") + shape("M32 52Q60 64 88 52V80Q60 92 32 80Z", "dark") + oval(60, 30, 28, 9, "lime") + shape("M50 18V28Q60 32 70 28V18Z", "steel") + oval(60, 18, 10, 4, "steel", 2.6)
    c += shape("M66 56L48 74H59L54 88L74 69H62Z", "yellow", 2.2) + brillo("M39 40V48M39 88V94", 3.4, 0.8)
    # Manos que aplauden.
    return c + giro(shape("M6 46Q4 34 12 34L22 42L24 54L12 60Z", "skin", 2.6), 10, 14, 46) + giro(shape("M114 46Q116 34 108 34L98 42L96 54L108 60Z", "skin", 2.6), -10, 106, 46) + line("M32 62L22 54M88 62L98 54", INK, 4) + line("M10 26L6 18M20 24L22 15M110 26L114 18M100 24L98 15", AMARILLO, 2.8)


def batidora():
    c = suelo(60, 110, 36) + shape("M34 82H84L92 108H26Z", "blue") + disc(59, 96, 7, "yellow", 2.6) + line("M59 96V91", INK, 2.4) + disc(77, 97, 3, "pink", 1.6) + disc(41, 97, 3, "lime", 1.6)
    c += shape("M32 26H86L78 82H40Z", "white") + shape("M36 48Q48 42 60 48T82 48L78 80H40Z", "green", 2.4) + shape("M50 78L58 70L68 78L59 74Z", "steel", 2) + disc(52, 60, 3, "lime", 1.2) + disc(68, 66, 2.6, "lime", 1.2)
    c += tube("M85 36Q104 38 98 56Q94 66 82 66", "#8894B5", 4) + rect(28, 16, 62, 12, "dark", 4) + rect(50, 9, 18, 8, "steel", 3, 2.6) + brillo("M41 36L45 66", 3.4, 0.9)
    return c + line("M52 88H66", INK, 0.1) + shape("M45 6Q59 -4 73 6L70 13H48Z", "pink", 2.4)


def boligrafo():
    b = shape("M18 52H86V68H18Z", "blue") + shape("M86 52L106 58V62L86 68Z", "steel") + line("M106 60H112", INK, 4) + shape("M66 51H76V69H66Z", "yellow", 2.4) + shape("M8 54H18V66H8Z", "pink", 2.8) + shape("M16 46H50Q54 46 54 50H20V54H16Z", "steel", 2.2) + brillo("M24 57H60", 2.8, 0.7)
    return suelo(58, 92, 46, 6) + giro(b, 24, 60, 64) + line("M100 98q8 -8 12 0t10 -2", CIAN, 2.4, 0.55)


def bufanda():
    c = suelo(62, 92, 52, 9) + shape("M16 58Q14 34 58 34Q104 34 104 60Q102 82 60 82Q18 82 16 58ZM40 57Q42 66 60 66Q80 66 80 58Q78 50 60 50Q42 50 40 57Z", "orange").replace("<path", '<path fill-rule="evenodd"')
    for d in ("M24 44L42 52", "M44 36L50 50", "M74 36L70 50", "M96 44L78 53", "M20 70L42 62", "M100 72L79 62"):
        c += line(d, "#FFD400", 5)
    c += shape("M58 66L84 62L98 98L72 104Z", "orange") + line("M66 80L90 74M70 92L94 86", AMARILLO, 5) + line("M74 104L76 112M82 102L84 110M90 100L93 108", INK, 4)
    return c + line("M34 26q-6 -8 0 -14t0 -12M60 24q-6 -8 0 -14t0 -12M86 26q-6 -8 0 -14t0 -12", "#FF86C4", 3.2, 0.75)


def cable():
    c = suelo(62, 92, 50, 9) + tube("M26 40Q8 60 34 74Q66 90 84 70Q98 50 70 44Q42 42 46 62Q52 80 90 86", "#6A2BA8", 5)
    c += giro(rect(8, 22, 26, 20, "steel", 4) + rect(12, 8, 18, 15, "yellow", 2, 2.8) + line("M17 13V18M25 13V18", INK, 3), -24, 22, 30)
    c += giro(rect(86, 76, 22, 20, "steel", 4) + rect(107, 79, 14, 14, "white", 2, 2.8) + rect(111, 82, 4, 3, INK, 0, 0) + rect(111, 88, 4, 3, INK, 0, 0), 14, 96, 86)
    return c + line("M78 26A14 8 0 1 1 100 32", ROSA, 3) + shape("M104 24L102 38L92 32Z", "pink", 1.8)


def cafetera():
    c = suelo(60, 112, 42) + bloque(20, 94, 66, 14, 12, "dark") + bloque(66, 34, 20, 60, 12, "steel") + bloque(18, 14, 68, 24, 12, "pink") + rect(24, 20, 26, 11, "screen", 3, 2.2) + disc(62, 26, 4, "yellow", 1.8) + disc(75, 26, 4, "lime", 1.8) + shape("M38 38H52L49 46H41Z", "dark", 2.6)
    c += shape("M24 52H66L62 92H28Z", "white") + shape("M26 66H64L62 90H28Z", "tea", 2.2) + tube("M65 60Q78 64 70 80L63 82", "#4C5476", 3.4) + brillo("M31 58L33 84", 3, 0.9)
    # La bolsita de té, colgando.
    return c + line("M40 52Q34 62 42 68", INK, 1.8) + shape("M14 60H26V74H14Z", "lime", 2.2) + line("M26 64Q32 54 38 52", INK, 1.8) + line("M17 65H23M17 69H21", INK, 1.6)


def calcetin(x, color, dx=1):
    m = lambda a: x + a * dx
    return shape(f"M{m(-13)} 22H{m(13)}V66Q{m(26)} 70 {m(36)} 78Q{m(44)} 96 {m(24)} 98H{m(2)}Q{m(-14)} 96 {m(-13)} 78Z", color)


def calcetines():
    c = suelo(62, 102, 52, 8) + calcetin(74, "blue") + calcetin(26, "pink")
    c += rect(10, 16, 32, 13, "bone", 4, 2.8) + rect(58, 16, 32, 13, "bone", 4, 2.8) + line("M15 38H37M15 47H37M63 38H85M63 47H85", AMARILLO, 4.4) + ojo(27, 62, 5, ROSA, 1.6) + ojo(75, 62, 5, CIAN, -1.6) + line("M22 73Q27 77 32 73M70 73Q75 77 80 73", INK, 2.2)
    return c + shape("M50 18Q38 6 45 2Q49 1 50 6Q51 1 55 2Q62 6 50 18Z", "pink", 2.2)


def camara_fotos():
    c = suelo(62, 102, 48) + bloque(14, 42, 82, 56, 12, "blue") + shape("M38 42L44 28H72L78 42Z", "steel") + rect(80, 28, 14, 8, "pink", 3, 2.6) + rect(20, 48, 14, 9, "yellow", 2, 2.2)
    c += disc(57, 72, 22, "steel") + disc(57, 72, 15, "dark", 2.6) + disc(57, 72, 9, "screen", 2.2) + brillo("M46 64Q50 58 57 58", 3.2, 0.9) + line("M14 88H34M80 88H96", INK, 2.4)
    # Goma de borrar pegada al objetivo.
    return c + giro(shape("M70 78H100V92H70Z", "pink", 2.6) + shape("M70 78H82V92H70Z", "white", 2.4), -28, 85, 85) + oval(104, 100, 3, 2, "pink", 0) + oval(112, 104, 2.4, 1.6, "pink", 0)


def cepillo():
    b = shape("M8 58Q8 52 16 52L72 54L74 66L16 68Q8 68 8 60Z", "blue") + shape("M72 53L108 50Q114 58 108 68L74 67Z", "white") + "".join(shape(f"M{78 + i * 7} 50L{77 + i * 7} 34H{83 + i * 7}L{84 + i * 7} 50Z", ("screen", "bone")[i % 2], 1.8) for i in range(4))
    b += shape("M76 34Q86 24 92 30Q102 22 106 34Z", "white", 2) + disc(44, 60, 4.4, "lime", 1.8) + line("M22 60H34", INK, 3) + brillo("M18 56H60", 2, 0.7)
    return suelo(62, 92, 48, 7) + giro(b, 10, 60, 60) + line("M24 14V38L32 31L16 20M24 14L32 21L16 32", INK, 6) + line("M24 14V38L32 31L16 20M24 14L32 21L16 32", CIAN, 2.8)


def cinturon():
    c = suelo(62, 92, 50, 9) + shape("M20 54Q20 34 62 34Q106 34 106 58Q104 84 60 82L34 78L36 66L60 69Q90 70 92 58Q90 47 62 47Q34 47 34 56L34 74L20 72Z", "purple")
    c += line("M28 50Q34 40 62 40Q96 41 99 58", "#C99AF2", 1.8, 0.8) + "".join(disc(x, y, 2.4, INK, 0) for x, y in ((60, 76), (72, 75), (84, 72)))
    return c + rect(14, 60, 28, 28, "yellow", 4) + rect(21, 67, 14, 14, "dark", 2, 2.4) + line("M28 74H46", INK, 6) + line("M28 74H46", "#FFEE7A", 2.8) + shape("M40 72L58 98L48 104L32 86Z", "purple", 2.8) + brillo("M18 65H34", 2.4, 0.8)


def corbata():
    b = shape("M48 14H72L68 32H52Z", "purple") + shape("M52 32H68L82 84L60 108L38 84Z", "pink") + line("M49 46L70 40M45 62L74 54M41 78L78 68M48 92L80 82", HUESO, 4.6)
    b += shape("M68 20Q92 14 92 30Q92 44 72 34", "none", 6) + line("M68 20Q92 14 92 30Q92 44 72 34", "#A866E0", 3) + ojo(55, 23, 3.4) + ojo(65, 23, 3.4)
    return suelo(62, 104, 36, 7) + giro(b, 8, 60, 60)


def cuchara():
    b = oval(60, 32, 19, 24, "steel") + oval(60, 32, 12, 17, "white", 0) + shape("M56 55H64L67 104Q60 112 53 104Z", "steel") + brillo("M50 26Q52 16 58 14", 3, 0.9)
    b += line("M60 66H67M60 74H67M60 82H67M60 90H67", ROSA, 2.4) + ojo(54, 30, 4) + ojo(66, 30, 4) + line("M54 42Q60 36 66 42", INK, 2.6)
    return suelo(60, 106, 28, 6) + giro(b, 14, 60, 60) + shape("M88 42Q96 54 88 58Q80 54 88 42Z", "screen", 2.2)


def dron():
    c = suelo(60, 108, 34, 6)
    for x in (18, 102):
        c += line(f"M60 62L{x} 46", INK, 8) + line(f"M60 62L{x} 46", "#8894B5", 3.6) + rect(x - 5, 38, 10, 12, "dark", 2, 2.4) + oval(x, 36, 22, 4.6, "lime", 2.4)
    c += shape("M38 52Q60 42 82 52L78 80Q60 90 42 80Z", "steel") + disc(60, 68, 11, "dark", 2.8) + disc(60, 68, 5.5, "screen", 1.8) + brillo("M44 56Q52 50 60 50", 2.8)
    # Un yunque atado: así solo baja.
    return c + line("M60 82V90", INK, 3.4) + shape("M36 90H80L88 94L70 98L72 106H46L48 98Q36 98 36 90Z", "dark", 2.8) + disc(74, 55, 2.6, "pink", 1.4)


def espejo():
    c = suelo(58, 116, 34, 6) + shape("M52 88H66L70 114H48Z", "wood") + oval(59, 50, 38, 46, "yellow") + oval(59, 50, 29, 37, "screen", 2.8)
    c += '<path d="M40 30Q48 18 62 17L42 62Q32 48 40 30Z" fill="#fff" opacity=".55"/>' + shape("M44 60Q46 46 59 46Q72 46 74 60L78 78Q60 92 41 78Z", "purple", 0).replace("/>", ' opacity=".55"/>') + disc(59, 44, 11, "#6A2BA8", 0).replace("/>", ' opacity=".55"/>')
    c += "".join(disc(x, y, 3.4, "pink", 1.6) for x, y in ((59, 8.5), (25.5, 50), (92.5, 50), (59, 91.5)))
    return c + base.sparkle(92, 16, 11) + base.sparkle(20, 84, 8)


def fax():
    c = suelo(64, 104, 52) + bloque(12, 58, 88, 42, 14, "steel") + shape("M34 52L40 18H78L82 52Z", "white") + line("M46 28H72M45 36H74M44 44H66", "#6A2BA8", 2.8) + shape("M26 58L34 49H92L84 58Z", "dark", 2.6)
    c += "".join(disc(24 + (i % 3) * 11, 70 + (i // 3) * 12, 3.6, col, 1.6) for i, col in enumerate(("yellow", "bone", "pink", "bone", "lime", "bone")))
    # El portal por donde se van los folios.
    return c + disc(78, 79, 17, "dark") + line("M78 66A13 13 0 1 1 65 79A10 10 0 1 0 78 69A8 8 0 1 1 71 79", ROSA, 3) + disc(78, 79, 4, CIAN, 0) + shape("M70 88L88 92L82 104L66 98Z", "bone", 2)


def gafas():
    c = suelo(60, 88, 50, 7) + line("M14 54Q4 40 18 26M106 54Q116 40 104 26", INK, 8) + line("M14 54Q4 40 18 26M106 54Q116 40 104 26", "#FFD400", 4)
    c += disc(35, 62, 23, "yellow") + disc(35, 62, 16, "screen", 2.6) + disc(85, 62, 23, "yellow") + disc(85, 62, 16, "screen", 2.6) + line("M57 58Q60 52 63 58", INK, 8) + line("M57 58Q60 52 63 58", "#FFD400", 4)
    c += line("M35 62V51M35 62L43 66", INK, 3.4) + line("M94 62H76M82 55L75 62L82 69", INK, 3.4)
    return c + brillo("M24 56Q26 50 31 48M74 56Q76 50 81 48", 3, 0.9)


def grapadora_aire():
    c = suelo(60, 98, 50) + bloque(12, 82, 84, 12, 10, "steel") + giro(shape("M14 62H90Q98 62 98 70V78H14Z", "pink") + brillo("M22 67H70", 3, 0.7), -20, 18, 76) + disc(20, 74, 8, "yellow") + disc(20, 74, 3, "dark", 1.6)
    for x, y, a in ((92, 24, 20), (108, 38, 50), (76, 14, -10)):
        c += giro(line(f"M{x - 5} {y + 6}V{y - 3}H{x + 5}V{y + 6}", INK, 6) + line(f"M{x - 5} {y + 6}V{y - 3}H{x + 5}V{y + 6}", "#C9D3EA", 2.6), a, x, y)
    return c


def grapadora_vacio():
    c = suelo(60, 98, 50) + bloque(12, 84, 84, 10, 10, "steel") + shape("M12 56Q14 48 26 48H88Q100 50 102 64V72H12Z", "blue") + rect(16, 70, 82, 8, "steel", 2, 2.6) + disc(24, 64, 8, "yellow") + disc(24, 64, 3, "dark", 1.6) + brillo("M34 54H78", 3, 0.7)
    # Un agujerito negro entre las dos mordazas.
    return c + oval(82, 81, 17, 8, "#0B0714", 2.6) + line("M70 81Q82 74 94 81Q84 88 76 82", "#A866E0", 2.4) + oval(82, 81, 3, 1.6, CIAN, 0) + shape("M44 48L48 38H60L62 48Z", "white", 2.2)


def guante(x, dx, color):
    m = lambda a: x + a * dx
    dedos = "".join(shape(f"M{m(a - 5)} {58}V{y}Q{m(a)} {y - 8} {m(a + 5)} {y}V58Z", color, 2.8) for a, y in ((-13, 30), (-3, 22), (7, 24), (16, 34)))
    return dedos + shape(f"M{m(-19)} 52H{m(22)}V82Q{m(2)} 92 {m(-17)} 82Z", color) + shape(f"M{m(-17)} 66Q{m(-32)} 62 {m(-30)} 50Q{m(-22)} 46 {m(-16)} 56Z", color, 2.8) + rect(m(-17) if dx > 0 else m(20), 82, 37, 16, "bone", 4, 2.8)


def guantes():
    c = suelo(62, 104, 52, 8) + giro(guante(92, -1, "purple"), 8, 92, 70) + giro(guante(36, 1, "blue"), -6, 36, 70)
    c += giro(shape("M34 52H64V60H34Z", "yellow", 2.4) + shape("M64 52L74 56L64 60Z", "bone", 2) + shape("M28 52H34V60H28Z", "pink", 2), 30, 40, 56)
    return c + line("M22 90H46M80 91H102", ROSA, 3) + brillo("M24 60V74", 3, 0.6)


def impresora():
    c = suelo(64, 106, 52) + shape("M34 42L38 10H84L88 42Z", "white") + bloque(14, 48, 88, 46, 14, "steel") + shape("M28 46L36 40H94L88 46Z", "dark", 2.4) + rect(26, 72, 64, 8, "dark", 3, 2.4)
    c += shape("M32 77H84L90 108H26Z", "white") + line("M40 86H76M39 94H70M38 101H78", CIAN, 2.6, 0.4) + disc(26, 58, 4, "lime", 1.8) + disc(38, 58, 4, "pink", 1.8) + rect(58, 53, 34, 11, "screen", 3, 2.2) + line("M64 59H80", INK, 2.2)
    return c + brillo("M44 18H70", 2.6, 0.9)


def lampara():
    c = suelo(60, 112, 34) + oval(60, 104, 27, 9, "dark") + tube("M60 100V62", "#8894B5", 5) + shape("M38 18H82L100 66Q60 78 20 66Z", "yellow") + line("M50 20L44 69M70 20L76 69", "#B87A00", 2.4, 0.7) + shape("M21 62Q60 75 99 62L101 68Q60 81 19 68Z", "orange", 2.6)
    # Se tapa los ojos: no quiere gente.
    return c + line("M46 46Q52 50 57 46M63 46Q68 50 74 46", INK, 3.4) + line("M55 58Q60 54 65 58", INK, 2.8) + tube("M74 70Q82 82 76 92", "#4C5476", 1.6) + disc(76, 94, 3.4, "pink", 1.6) + brillo("M40 24L34 50", 3.4, 0.8)


def mando():
    b = bloque(38, 12, 38, 92, 9, "dark", 3) + disc(57, 24, 5.4, "pink", 2) + disc(57, 46, 13, "steel", 2.6) + line("M57 37V55M48 46H66", INK, 2.6)
    b += "".join(disc(47 + (i % 3) * 10, 68 + (i // 3) * 11, 3.7, col, 1.6) for i, col in enumerate(("yellow", "bone", "lime", "bone", "yellow", "bone", "lime", "bone", "yellow"))) + rect(45, 98, 24, 4, "bone", 1, 0)
    # Una oreja: hay que gritarle.
    return suelo(62, 106, 34, 7) + giro(b + shape("M84 40Q102 30 104 48Q104 60 94 64Q90 74 84 68Z", "skin", 2.8) + line("M89 46Q98 42 97 52Q92 54 92 60", "#B07F62", 2.6), 14, 60, 60)


def mesa():
    c = suelo(66, 108, 54, 8) + shape("M22 64H32L30 108H22Z", "wood") + shape("M96 44H106L108 106H100Z", "wood") + shape("M44 60H52L50 96H44Z", "wood", 2.6) + shape("M84 44H91L94 94H88Z", "wood", 2.6)
    c += shape("M8 58L30 42L116 22L110 40Z", "wood") + shape("M8 58L110 40V48L8 68Z", "rust") + line("M26 50L112 30M44 46L30 56", "#4E2E1C", 1.8, 0.8) + brillo("M34 44L96 29", 2.2, 0.5)
    c += ojo(48, 57, 0.1) + line("M36 58Q40 62 44 57M60 54Q64 58 68 53", HUESO, 2.6) + shape("M42 66Q48 76 42 80Q36 76 42 66Z", "screen", 2)
    return c + giro(shape("M10 40H32Q32 54 21 54Q10 54 10 40Z", "white", 2.6) + tube("M32 43Q41 42 33 50", "#ECE9F2", 1.8) + oval(21, 40, 11, 3, "tea", 2), -14, 21, 46) + shape("M7 58Q3 74 8 82Q13 74 11 60Z", "tea", 2)


def microondas():
    c = suelo(66, 102, 54) + bloque(10, 44, 92, 52, 16, "white") + rect(17, 51, 56, 38, "dark", 4) + oval(45, 80, 22, 5.5, "steel", 2.2) + disc(45, 68, 11, "orange", 2.4) + disc(45, 68, 5, "yellow", 0) + '<circle cx="45" cy="68" r="20" fill="#FF6A00" opacity=".25"/>'
    c += line("M23 58L27 62M23 82L27 78M67 58L63 62M67 82L63 78", CIAN, 2.6) + rect(79, 51, 17, 9, "screen", 2, 2) + "".join(disc(83 + (i % 2) * 9, 67 + (i // 2) * 8, 2.8, col, 1.4) for i, col in enumerate(("bone", "yellow", "bone", "bone"))) + rect(79, 82, 17, 7, "pink", 2, 2)
    return c + rect(18, 94, 10, 6, "dark", 1, 2.2) + rect(84, 94, 10, 6, "dark", 1, 2.2) + brillo("M24 56L34 56", 2.6, 0.7)


def nevera():
    c = suelo(56, 154, 42, 7) + bloque(16, 24, 62, 126, 14, "white") + line("M16 72H78", INK, 3.6) + line("M78 72L92 63", INK, 2.6) + rect(66, 46, 7, 20, "steel", 3, 2.4) + rect(66, 82, 7, 32, "steel", 3, 2.4)
    c += line("M22 36L36 41M58 36L44 41", INK, 4.6) + ojo(31, 47, 6.5, CIAN, 1) + ojo(50, 47, 6.5, CIAN, 1) + line("M32 62Q41 56 50 62", INK, 3.4)
    c += shape("M24 86L46 82L49 104L27 108Z", "yellow", 2.2) + line("M31 92L42 90M32 98L44 96", INK, 2) + disc(35, 85, 3, "pink", 1.4) + shape("M34 122Q28 116 34 114Q38 118 42 114Q48 116 42 122L38 127Z", "pink", 1.8)
    return c + brillo("M22 80V140M26 20H80", 2.4, 0.8) + rect(20, 148, 12, 5, "dark", 1, 2.2) + rect(62, 148, 12, 5, "dark", 1, 2.2)


def pantalla():
    c = suelo(62, 108, 42) + oval(60, 102, 28, 7, "steel") + shape("M52 78H68L72 101H48Z", "steel") + bloque(10, 20, 94, 60, 8, "dark") + rect(17, 27, 80, 46, "screen", 3, 2.4)
    c += shape("M57 64Q34 46 44 36Q53 32 57 42Q61 32 70 36Q80 46 57 64Z", "pink", 2.6) + base.sparkle(28, 38, 7) + base.sparkle(84, 56, 7) + '<path d="M17 30Q17 27 20 27H46L26 73H20Q17 73 17 70Z" fill="#fff" opacity=".3"/>'
    return c + disc(98, 76, 1.8, LIMA, 0) + shape("M70 77L92 73L95 86L73 90Z", "yellow", 2) + line("M76 81L88 79", INK, 1.8)


def papelera():
    c = suelo(60, 110, 34) + shape("M28 36L38 106Q60 114 82 106L92 36Z", "steel") + line("M42 46L48 104M60 48V108M78 46L72 104", "#4C5476", 4) + oval(60, 36, 34, 11, "dark") + oval(60, 34, 34, 11, "none", 4)
    c += shape("M44 32L40 18L54 10L64 20L74 14L80 30Q62 40 44 32Z", "white", 2.6) + line("M54 10L56 28M64 20L68 32", "#A9A4BC", 2.2) + giro(shape("M92 8L104 4L110 16L98 22Z", "white", 2.4), 12, 100, 12)
    # Escupe lo que le echas.
    return c + ojo(50, 62, 5.6, ROSA, 1) + ojo(70, 62, 5.6, ROSA, 1) + line("M44 53L55 57M76 53L65 57", INK, 3.4) + shape("M48 78Q60 72 74 78Q70 92 60 92Q50 92 48 78Z", "#2A0F1C", 2.6) + shape("M54 84Q62 80 70 86Q74 100 66 100Q58 100 54 90Z", "pink", 2.2)


def par_gps():
    c = suelo(62, 102, 52, 8) + calcetin(76, "purple") + calcetin(26, "green") + rect(10, 16, 32, 13, "bone", 4, 2.8) + rect(60, 16, 32, 13, "bone", 4, 2.8) + line("M15 38H37M15 47H37M65 38H87M65 47H87", HUESO, 3.4)
    for x, col in ((27, "pink"), (77, "yellow")):
        c += shape(f"M{x} 84Q{x - 13} 66 {x} 60Q{x + 13} 66 {x} 84Z", col, 2.4) + disc(x, 69, 3.6, HUESO, 1.6)
    return c + tube("M36 18Q42 4 50 8", "#8894B5", 2) + disc(51, 8, 3.4, "lime", 1.8)


def paraguas_abierto():
    c = suelo(62, 112, 42, 7) + tube("M64 60L56 104Q52 116 42 108", "#8A5A34", 4.4) + shape("M10 66Q10 16 60 12Q112 14 114 64Q104 54 92 64Q80 52 64 62Q50 52 36 64Q22 56 10 66Z", "pink") + line("M60 12Q38 32 36 64M60 12Q64 34 64 62M60 12Q90 32 92 64", INK, 2.6)
    c += shape("M60 12Q38 32 36 64Q50 52 64 62Q64 34 60 12Z", "purple", 2.8) + line("M60 12V4", INK, 5) + brillo("M20 48Q24 30 40 22", 3.4, 0.7)
    return c + disc(98, 22, 9, "yellow", 2.4) + line("M98 6V9M112 22H116M109 11L112 8M109 33L112 36", AMARILLO, 3)


def paraguas_rebelde():
    """Vuelto del revés por el viento, y encantado."""
    c = suelo(60, 112, 30, 6) + tube("M60 46V100Q60 112 48 108Q42 104 44 98", "#8A5A34", 4.4) + shape("M60 62Q24 58 8 14Q22 22 32 14Q42 26 60 16Q78 26 88 14Q98 22 112 14Q96 58 60 62Z", "orange") + line("M60 62Q38 44 32 14M60 62V16M60 62Q82 44 88 14", INK, 2.8)
    c += line("M8 14L4 6M32 14L31 5M60 16V6M88 14L89 5M112 14L116 6", INK, 3.4) + shape("M60 62Q82 44 88 14Q78 26 60 16Z", "yellow", 2.8)
    return c + ojo(48, 40, 5.4, ROSA) + ojo(72, 40, 5.4, ROSA) + line("M41 32L53 36M79 32L67 36", INK, 3.2) + line("M52 51L58 48L62 52L68 48", INK, 2.8)


def plato():
    c = suelo(60, 94, 50, 9) + oval(60, 76, 50, 19, "white") + oval(60, 74, 34, 11, "bone", 2.4) + line("M16 74Q24 62 44 59M104 74Q98 64 84 60", "#0A7FC2", 2.6, 0.7) + brillo("M36 72Q44 66 56 65", 3, 0.95)
    c += "".join(disc(x, y, r, "#D8FBFF", 1.8) for x, y, r in ((86, 72, 6), (94, 64, 4.4), (80, 63, 3.6)))
    return c + nota(34, 46, "#FF1F8F") + nota(66, 36, "#FFD400") + base.sparkle(98, 44, 9)


def raton():
    c = suelo(60, 100, 42) + tube("M92 66Q116 58 106 38Q98 24 112 12", "#4C5476", 3) + shape("M12 82Q14 48 58 46Q98 46 98 78Q98 98 60 98Q14 98 12 82Z", "steel") + line("M42 48Q46 64 34 78M14 76Q38 84 98 74", INK, 2.6) + shape("M32 56Q36 50 40 54L36 68Q30 72 28 66Z", "pink", 2.2)
    # Orejas, bigotes y patas: huye de verdad.
    c += disc(52, 42, 10, "pink") + disc(72, 42, 10, "pink") + ojo(20, 74, 4.4, ROSA, -1.4) + line("M8 84L-2 82M9 89L0 92", INK, 2.4) + brillo("M56 56Q74 54 84 62", 3)
    return c + line("M30 98L24 106M50 99L46 108M72 99L78 108M88 95L96 104", INK, 5) + line("M106 88H118M104 96H114", CIAN, 3, 0.8)


def reloj_pulsera():
    b = shape("M44 6H76L74 34H46Z", "purple") + shape("M46 84H74L76 114H44Z", "purple") + line("M60 92V93M60 100V101M60 108V109", INK, 5) + line("M52 12V28M68 12V28", "#C99AF2", 1.8, 0.8) + rect(88, 54, 9, 12, "yellow", 2, 2.6) + disc(60, 60, 30, "yellow") + disc(60, 60, 22, "white", 2.6)
    b += "".join(line(d, INK, 2.8) for d in ("M60 42V46", "M60 74V78", "M42 60H46", "M74 60H78")) + line("M60 60L50 50", INK, 3.6) + line("M60 60L73 53", ROSA, 3) + disc(60, 60, 3, INK, 0) + brillo("M38 48Q44 38 54 35", 3, 0.8)
    return suelo(62, 108, 34, 7) + giro(b, 16, 60, 60) + shape("M100 26Q108 38 100 42Q92 38 100 26Z", "screen", 2.2)


def reloj_despertador():
    c = suelo(60, 110, 38) + line("M36 92L26 108M84 92L94 108", INK, 9) + line("M36 92L26 108M84 92L94 108", "#8894B5", 4) + shape("M20 40Q14 18 40 18L46 26Z", "yellow") + shape("M100 40Q106 18 80 18L74 26Z", "yellow") + line("M60 26V14M52 13H68", INK, 5)
    c += disc(60, 64, 38, "pink") + disc(60, 64, 29, "white", 2.8) + brillo("M30 48Q38 34 52 30", 3.4, 0.7)
    for i in range(7):
        a = math.tau * i / 7 - math.pi / 2
        c += disc(round(60 + 22 * math.cos(a), 1), round(64 + 22 * math.sin(a), 1), 2.6, INK, 0)
    return c + line("M60 64V48", INK, 4.4) + line("M60 64L73 70", INK, 4.4) + line("M60 64L48 74", ROSA, 2.4) + disc(60, 64, 4, "yellow", 2)


def router():
    c = suelo(64, 100, 52) + tube("M26 60L16 20", "#4C5476", 4) + tube("M98 52L110 16", "#4C5476", 4) + disc(16, 18, 4.6, "pink", 2.2) + disc(110, 14, 4.6, "pink", 2.2) + bloque(12, 64, 86, 30, 16, "dark")
    c += "".join(disc(24 + i * 11, 79, 3.6, col, 1.6) for i, col in enumerate(("lime", "yellow", "pink", "lime"))) + rect(68, 73, 24, 12, "screen", 2, 2) + line("M73 79H80M84 79H87", INK, 2.4)
    for r in (9, 18, 27):
        d = f"M{62 - r} {48 - r * 0.3}Q62 {48 - r * 1.25} {62 + r} {48 - r * 0.3}"
        c += line(d, INK, 7) + line(d, LIMA, 3.4)
    return c + disc(62, 49, 4, "lime", 2)


def sarten():
    c = suelo(56, 96, 46, 9) + shape("M88 66L122 50Q128 56 122 62L92 78Z", "orange") + disc(119, 56, 2.4, INK, 0) + shape("M8 64Q10 94 50 94Q90 94 94 64Z", "dark") + oval(51, 64, 43, 17, "steel") + oval(51, 64, 35, 12, "dark", 2.4)
    c += shape("M24 63Q28 52 46 55Q62 48 74 58Q82 68 66 71Q50 78 36 71Q24 72 24 63Z", "white", 2.4) + oval(49, 61, 10, 6.4, "yellow", 2.2) + brillo("M44 59Q47 56 51 57", 2.2, 0.9)
    return c + line("M30 40q-7 -8 0 -15t0 -14M52 36q-7 -8 0 -15t0 -14M74 40q-7 -8 0 -15t0 -14", "#F6E7C8", 3.6, 0.7)


def silla_oficina():
    c = suelo(58, 126, 42, 8)
    for x, y in ((22, 116), (40, 122), (76, 122), (94, 116)):
        c += line(f"M58 102L{x} {y - 6}", INK, 8) + line(f"M58 102L{x} {y - 6}", "#8894B5", 3.6) + disc(x, y, 5.6, "dark", 2.4)
    c += tube("M58 78V104", "#8894B5", 6) + tube("M84 42Q98 52 88 70", "#4C5476", 4) + shape("M26 12Q28 4 58 4Q88 4 90 12L84 58Q58 66 32 58Z", "purple") + line("M36 40Q58 46 80 40", INK, 2.4) + brillo("M34 18Q44 11 58 11", 3, 0.6)
    c += shape("M18 68Q58 54 98 68L94 82Q58 92 22 82Z", "purple") + tube("M24 48Q8 52 20 68", "#4C5476", 4)
    return c + ojo(46, 26, 5.4) + ojo(70, 26, 5.4)


def silla():
    c = suelo(58, 116, 42, 7) + tube("M34 66V6", "#C98A52", 6) + tube("M86 62V4", "#C98A52", 6) + shape("M32 12H88V24H32Z", "wood", 2.8) + shape("M32 34H88V44H32Z", "wood", 2.8) + tube("M88 72L96 98", "#8A5A34", 6) + tube("M36 74L46 98", "#8A5A34", 6)
    c += shape("M14 78L34 62H98L86 78Z", "tea") + shape("M14 78H86V87H14Z", "wood") + shape("M86 78L98 62V71L86 87Z", "#4E2E1C") + line("M34 66L24 76M56 64L48 76M78 64L70 76", "#8A3A10", 1.8, 0.8)
    # Echa a andar: zapatillas en las patas.
    c += tube("M20 86L12 104", "#8A5A34", 6) + tube("M78 86L82 104", "#8A5A34", 6)
    for x, y in ((2, 104), (74, 104), (40, 94), (90, 94)):
        c += shape(f"M{x} {y}Q{x + 8} {y - 6} {x + 14} {y}Q{x + 24} {y + 2} {x + 22} {y + 10}H{x}Z", "pink", 2.4) + line(f"M{x + 1} {y + 9}H{x + 21}", HUESO, 2)
    return c


def sombrero_invisible():
    c = suelo(60, 92, 50, 8) + f'<path d="M34 58Q34 90 60 92Q86 90 86 58Z" fill="#B4F9FF" opacity=".28"/>' + line("M36 66Q38 90 60 92Q82 90 84 66", CIAN, 2.4, 0.7).replace("/>", ' stroke-dasharray="4 7"/>')
    c += oval(60, 52, 54, 13, "pink") + shape("M30 50Q28 12 60 10Q92 12 90 50Q60 62 30 50Z", "pink") + shape("M29 40Q60 52 91 40V50Q60 62 30 50Z", "purple", 2.6) + shape("M76 44Q92 26 90 8Q104 24 86 48Z", "screen", 2.4) + brillo("M37 34Q38 20 50 16", 3.4, 0.7)
    return c + ojo(50, 74, 4.6) + ojo(70, 74, 4.6)


def teclado():
    c = suelo(66, 94, 56, 8) + shape("M20 46H112L122 82H8Z", "steel") + shape("M8 82H122V90H8Z", "#4C5476")
    for fila in range(3):
        y = 51 + fila * 8
        x0, x1 = 23 - fila * 2.6, 109 + fila * 2.6
        ancho = (x1 - x0) / 9
        for col in range(9):
            tono = ("pink" if (fila, col) == (0, 0) else "yellow" if (fila, col) == (2, 8) else "white")
            c += rect(round(x0 + col * ancho, 1), y, round(ancho - 1.6, 1), 6, tono, 1.4, 1.2)
    c += rect(38, 75, 54, 5.4, "screen", 2, 1.6)
    # Lo que piensas.
    return c + shape("M46 20Q44 6 60 8Q72 0 82 10Q96 10 92 22Q92 32 78 30Q66 36 58 30Q46 32 46 20Z", "white", 2.6) + disc(64, 39, 3, "white", 1.8) + line("M58 20H60M68 20H70M78 20H80", ROSA, 5)


def telefono():
    c = suelo(64, 104, 48) + shape("M16 98L26 58H96L108 98Z", "green") + shape("M16 98H108V104H16Z", "#17703F") + "".join(rect(43 + (i % 3) * 14, 64 + (i // 3) * 10, 10, 7, ("bone", "yellow", "pink")[(i * 2) % 3], 2, 1.8) for i in range(9))
    c += rect(38, 46, 8, 12, "dark", 2, 2.4) + rect(78, 46, 8, 12, "dark", 2, 2.4) + shape("M8 48Q6 24 60 24Q116 24 114 48Q104 58 92 48Q88 40 60 40Q34 40 30 48Q18 58 8 48Z", "lime") + brillo("M22 36Q36 30 56 30", 3, 0.8)
    return c + tube("M16 54Q2 64 10 72Q20 78 8 86Q4 94 18 96", "#17703F", 2.4) + line("M100 10L104 16M110 14L108 20M90 8L92 14", ROSA, 3)


def tenedor():
    b = "".join(shape(f"M{x} 40V10Q{x + 3.4} 4 {x + 6.8} 10V40Z", "steel", 2.6) for x in (40, 51, 62, 73)) + shape("M38 34H82Q84 58 66 60L68 104Q60 112 52 104L54 60Q36 58 38 34Z", "steel") + ojo(52, 45, 4.4) + ojo(68, 45, 4.4) + brillo("M58 66V98", 2.6, 0.8)
    return suelo(60, 106, 28, 6) + giro(b, 12, 60, 60) + shape("M68 22Q42 6 54 -4Q64 -8 69 4Q76 -8 86 -2Q94 10 68 22Z", "pink", 2.8) + brillo("M56 2Q58 -2 62 -1", 2.4, 0.9)


def tostador():
    """El de horno, con media tostada quemada."""
    c = suelo(64, 102, 52) + bloque(10, 46, 90, 48, 14, "rust") + rect(17, 53, 58, 34, "dark", 4) + shape("M27 60Q24 56 30 56H46V82H27Z", "bone", 2.2) + shape("M46 56H62Q68 56 65 60V82H46Z", "#2A1410", 2.2) + line("M20 84H72", "#FF6A00", 3) + line("M20 57H72", "#FF6A00", 2, 0.8)
    c += disc(87, 60, 5, "yellow", 2) + disc(87, 74, 5, "bone", 2) + line("M87 60V56M87 74L90 71", INK, 2) + rect(81, 83, 12, 4, "lime", 2, 1.6) + rect(16, 92, 10, 7, "dark", 1, 2.2) + rect(84, 92, 10, 7, "dark", 1, 2.2)
    return c + line("M66 34q-7 -7 0 -13t0 -13M80 32q-6 -6 0 -11t0 -11", "#5A5670", 4, 0.8) + brillo("M28 41H70", 2.6, 0.5)


def tostada(x, y, color, dorso):
    return shape(f"M{x} {y + 30}V{y + 12}Q{x - 6} {y} {x + 8} {y}H{x + 22}Q{x + 36} {y} {x + 30} {y + 12}V{y + 30}Z", color, 2.8) + line(f"M{x + 7} {y + 9}H{x + 22}", dorso, 2.6, 0.8)


def tostadora():
    c = suelo(62, 104, 46) + tostada(24, 14, "bone", "#BFA27C") + tostada(60, 8, "#3A1C12", "#6A2A20") + shape("M12 60Q12 40 32 40H86Q108 40 108 60V92H12Z", "steel") + oval(59, 45, 37, 6, "dark", 2.6)
    c += shape("M12 80H108V96H12Z", "rust") + disc(88, 68, 7, "yellow", 2.4) + line("M88 68V63", INK, 2.4) + rect(108, 60, 9, 7, "dark", 2, 2.4) + brillo("M20 60Q22 50 34 49", 3.4) + rect(20, 95, 12, 6, "dark", 1, 2.2) + rect(86, 95, 12, 6, "dark", 1, 2.2)
    return c + line("M26 64H70M26 71H62", "#4C5476", 2.6)


def tostadora_filosofica():
    c = suelo(62, 106, 46) + tostada(44, 10, "tea", "#8A3A10") + shape("M12 62Q12 40 32 40H86Q108 40 108 62V96H12Z", "purple") + oval(59, 44, 36, 6, "dark", 2.6) + shape("M44 40V26H74V40Q59 45 44 40Z", "tea", 2.6)
    c += line("M54 22Q54 15 60 16Q66 18 61 24L60 27", INK, 3) + disc(60, 32, 1.8, INK, 0) + ojo(44, 62, 8, CIAN, 1.4) + ojo(74, 62, 8, CIAN, 1.4) + line("M34 51Q42 46 50 51M68 50Q76 45 84 49", INK, 3.6)
    # Barba blanca de pensador.
    return c + shape("M30 76Q44 72 59 78Q74 72 88 76Q90 100 74 98Q66 110 59 102Q50 110 44 98Q28 100 30 76Z", "white", 2.8) + line("M46 84L48 94M59 86V96M72 84L70 94", "#A9A4BC", 2.2) + line("M53 80Q59 84 65 80", INK, 2.6) + rect(108, 62, 9, 7, "yellow", 2, 2.4)


def vaso():
    c = suelo(58, 108, 32) + shape("M30 24H88L80 104Q59 112 38 104Z", "#D8FBFF").replace("/>", ' fill-opacity=".55"/>') + shape("M32 40Q46 32 59 40T86 40L80 103Q59 110 38 103Z", "screen", 2.4) + oval(59, 24, 29, 8, "#D8FBFF", 3.2).replace("/>", ' fill-opacity=".6"/>')
    c += "".join(disc(x, y, r, "#D8FBFF", 1.4) for x, y, r in ((50, 66, 4), (66, 56, 3), (62, 82, 5), (48, 90, 2.6))) + brillo("M38 46L43 92", 4, 0.9)
    # Rebosa siempre.
    return c + shape("M84 24Q98 26 94 48Q92 58 88 48L85 32Z", "screen", 2.4) + shape("M94 66Q101 78 94 82Q87 78 94 66Z", "screen", 2) + shape("M30 24Q18 26 22 42Q26 50 29 38Z", "screen", 2.4) + oval(92, 104, 16, 4.4, "screen", 2)


def zapatilla_casa():
    c = suelo(62, 102, 52) + shape("M8 80Q10 98 24 98H100Q114 98 112 82Z", "rust") + shape("M10 82Q8 54 40 46Q56 44 62 60L70 74Q96 68 112 82Q60 92 10 82Z", "blue") + shape("M62 60Q76 46 100 58Q110 66 112 82Q92 70 70 74Z", "dark", 2.6)
    c += "".join(line(d, "#5CC4F2", 2.2, 0.8) for d in ("M20 66L34 80", "M30 56L50 78", "M46 50L58 70", "M20 78L38 54", "M36 82L54 56")) + "".join(disc(x, y, 6, "bone", 2.2) for x, y in ((56, 48), (64, 56), (68, 66))) + ojo(24, 70, 0.1)
    return c + bloque(80, 36, 26, 18, 6, "steel", 2.6) + rect(83, 39, 20, 12, "screen", 2, 1.8) + shape("M93 50Q87 42 93 41Q99 42 93 50Z", "pink", 1.4) + tube("M100 32Q102 18 110 20", "#8894B5", 2) + disc(111, 20, 3.4, "pink", 1.8)


def zapatilla_deporte():
    c = suelo(62, 100, 52) + shape("M10 48Q22 56 34 44L50 40Q62 62 86 66Q112 70 112 84L10 86Z", "lime") + shape("M8 82Q60 88 113 80Q116 96 104 98H18Q8 96 8 82Z", "white") + shape("M86 66Q112 70 112 82L88 84Q82 74 86 66Z", "blue", 2.8) + shape("M10 48Q22 56 34 44L38 60Q22 66 10 62Z", "pink", 2.8)
    c += line("M50 50L62 44M56 58L70 52M66 64L80 58", INK, 6) + line("M50 50L62 44M56 58L70 52M66 64L80 58", HUESO, 3) + shape("M26 76Q46 80 66 70Q52 88 30 84Z", "purple", 2.2) + line("M20 97V92M36 98V93M52 98V93M68 98V93M84 98V93", INK, 2.6)
    return c + tube("M24 46V24", "#8894B5", 2.6) + disc(24, 20, 7, "pink", 2.4) + disc(24, 20, 2.6, HUESO, 0) + line("M10 14Q4 22 10 30M38 14Q44 22 38 30", CIAN, 3)


def zapatos():
    def uno(x, y, color):
        z = shape(f"M{x} {y}L{x + 24} {y - 2}Q{x + 34} {y + 14} {x + 58} {y + 18}Q{x + 72} {y + 24} {x + 68} {y + 36}H{x}Z", color) + shape(f"M{x - 2} {y + 34}H{x + 70}V{y + 40}H{x + 20}V{y + 46}H{x - 2}Z", "dark", 2.6)
        z += oval(x + 12, y, 13, 4, "dark", 2.4) + line(f"M{x + 26} {y + 8}L{x + 36} {y + 4}M{x + 32} {y + 14}L{x + 44} {y + 10}", HUESO, 2.6) + brillo(f"M{x + 48} {y + 23}Q{x + 58} {y + 24} {x + 62} {y + 30}", 2.8)
        return z + ojo(x + 50, y + 16, 4.6, ROSA, 1.4) + ojo(x + 60, y + 19, 4.2, ROSA, 1.4)
    return suelo(66, 104, 54) + giro(uno(44, 32, "purple"), -10, 70, 50) + uno(10, 58, "rust")


# nombre: (ancho, alto, alto en el mundo, dibujo). Los pequeños se exageran para que se vean.
OBJETOS = {
    "caja": (118, 114, 31, caja), "caja_rota": (150, 84, 22, caja_rota), "terminal": (86, 128, 42, terminal), "consola": (120, 108, 34, consola),
    "objetivo": (84, 122, 38, objetivo), "generador": (126, 118, 46, generador), "antena": (96, 184, 96, antena), "camara": (88, 126, 44, camara),
    "panel": (92, 124, 44, panel), "contestador": (124, 118, 34, contestador), "robot_apagado": (140, 112, 42, robot_apagado),
    "guardado": (160, 94, 36, guardado), "mirador": (200, 178, 96, mirador), "toldo": (240, 122, 56, toldo), "grieta": (124, 98, 34, grieta),
    "objeto_perdido": (120, 112, 26, objeto_perdido), "sombrero": (120, 92, 18, sombrero), "acta": (116, 116, 24, acta), "aceite": (160, 72, 24, aceite),
    "placa": (118, 104, 22, placa), "etiqueta": (118, 104, 21, etiqueta), "soldadura": (128, 98, 28, soldadura), "restos_fiesta": (160, 118, 35, restos_fiesta),
    "banco": (170, 96, 32, banco), "tablon": (130, 132, 48, tablon), "paquete": (118, 112, 25, paquete),
    "cartel_broma": (126, 134, 47, cartel_broma), "cartel_busca": (112, 164, 62, cartel_busca), "tendedero": (184, 114, 48, tendedero), "tendedero_vacio": (184, 114, 48, tendedero_vacio),
    "lapida": (122, 112, 36, lapida), "alijo": (124, 68, 22, alijo), "quiosco": (180, 192, 78, quiosco), "altar": (156, 176, 66, altar),
    "altavoz_que_solo_reproduce_silencio": (116, 118, 32, altavoz), "anillo_que_se_agranda_cuando_estas_nervioso": (120, 108, 19, anillo),
    "bateria_que_se_carga_con_aplausos": (120, 114, 25, bateria), "batidora_que_solo_bate_en_silencio": (120, 118, 28, batidora),
    "boligrafo_que_solo_escribe_en_invisible": (122, 106, 24, boligrafo), "bufanda_que_se_calienta_cuando_mientes": (122, 116, 25, bufanda),
    "cable_usb_que_solo_funciona_si_lo_giras_3_veces": (126, 106, 22, cable), "cafetera_que_solo_hace_te": (112, 122, 29, cafetera),
    "calcetines_que_se_emparejan_solos": (122, 112, 21, calcetines), "camara_que_borra_lo_que_fotografia": (120, 112, 23, camara_fotos),
    "cepillo_de_dientes_con_bluetooth": (122, 102, 23, cepillo), "cinturon_que_se_afloja_cuando_comes": (122, 108, 23, cinturon),
    "corbata_que_se_anuda_sola": (120, 114, 24, corbata), "cuchara_que_mide_la_tristeza": (112, 114, 23, cuchara),
    "drone_que_solo_vuela_hacia_abajo": (126, 116, 30, dron), "espejo_que_te_hace_mas_guapo": (112, 124, 36, espejo),
    "fax_que_envia_a_otra_dimension": (124, 114, 27, fax), "gafas_que_ven_el_futuro_pero_solo_el_pasado": (120, 96, 20, gafas),
    "grapadora_que_grapas_en_el_aire": (124, 106, 22, grapadora_aire), "grapadora_que_solo_grapa_en_el_vacio": (118, 106, 22, grapadora_vacio),
    "guantes_que_escriben_lo_que_dices": (126, 114, 22, guantes), "impresora_que_solo_imprime_en_invisible": (124, 116, 30, impresora),
    "lampara_que_se_apaga_cuando_hay_gente": (120, 120, 32, lampara), "mando_a_distancia_que_solo_funciona_si_gritas": (120, 114, 23, mando),
    "mesa_que_se_inclina_cuando_estas_triste": (124, 114, 37, mesa), "microondas_que_solo_calienta_en_el_centro": (124, 110, 29, microondas),
    "nevera_que_te_juzga_por_lo_que_comes": (102, 160, 54, nevera), "pantalla_que_muestra_lo_que_quieres_ver_no_lo_que_hay": (120, 116, 32, pantalla),
    "papelera_que_te_devuelve_lo_que_tiras": (120, 118, 29, papelera), "par_de_calcetines_con_gps_integrado": (124, 112, 21, par_gps),
    "paraguas_que_solo_abre_cuando_no_llueve": (124, 120, 36, paraguas_abierto), "paraguas_rebelde": (120, 120, 36, paraguas_rebelde),
    "plato_que_se_limpia_solo_pero_solo_si_le_cantas": (120, 106, 24, plato), "raton_de_ordenador_que_huye": (124, 116, 22, raton),
    "reloj_de_pulsera_que_marca_la_hora_en_la_que_deberias_haber_llegado": (120, 123, 24, reloj_pulsera), "reloj_que_marca_la_hora_en_base_7": (120, 116, 26, reloj_despertador),
    "router_que_solo_conecta_a_redes_inventadas": (126, 110, 24, router), "sarten_que_cocina_sola": (130, 106, 26, sarten),
    "silla_de_oficina_que_se_mueve_sola": (116, 134, 41, silla_oficina), "silla_que_se_mueve_sola": (120, 122, 37, silla),
    "sombrero_que_te_hace_invisible_a_los_que_no_te_quieren": (120, 102, 21, sombrero_invisible), "teclado_que_escribe_lo_que_piensas": (130, 104, 24, teclado),
    "telefono_que_solo_llama_a_numeros_inventados": (124, 114, 24, telefono), "tenedor_que_solo_pincha_lo_que_te_gusta": (112, 114, 23, tenedor),
    "tostador_que_solo_tuesta_por_un_lado": (120, 110, 26, tostador), "tostadora_que_solo_tuesta_por_un_lado": (122, 110, 25, tostadora),
    "tostadora_filosofica": (122, 114, 28, tostadora_filosofica), "vaso_que_nunca_se_vacia": (116, 116, 24, vaso),
    "zapatilla_de_andar_por_casa_con_gps": (122, 110, 22, zapatilla_casa), "zapatilla_gps": (122, 108, 21, zapatilla_deporte),
    "zapatos_que_te_llevan_donde_quieren": (128, 112, 23, zapatos),
}
# Lo que asoma por arriba del lienzo.
ARRIBA = {"mirador": 24, "silla_que_se_mueve_sola": 7, "generador": 6, "tenedor_que_solo_pincha_lo_que_te_gusta": 10, "terminal": 4, "batidora_que_solo_bate_en_silencio": 4, "bufanda_que_se_calienta_cuando_mientes": 8}


def montar(nombre: str) -> str:
    ancho, alto, mundo, dibujo = OBJETOS[nombre]
    global _fondo
    _fondo = 0.0
    cuerpo = dibujo()
    arriba = ARRIBA.get(nombre, 2)
    total = alto + arriba
    escala = mundo * DENSIDAD / total
    # Nada toca el borde: la zona repite sus texturas y saldría una raya al otro lado.
    total = max(total, arriba + _fondo + 3)
    usados = "".join(parte + "</linearGradient>" for parte in base.defs().replace("<defs>", "").split("</linearGradient>")[:-1] if re.search(r"url\(#%s\)" % re.search(r'id="(\w+)"', parte).group(1), cuerpo))
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{round((ancho + 12) * escala)}" height="{round(total * escala)}" '
        f'viewBox="-6 {-arriba} {ancho + 12} {total}"><defs>{usados}</defs>{cuerpo}</svg>\n'
    )


if __name__ == "__main__":
    for objeto in sys.argv[1:] or OBJETOS:
        (OUT / f"{objeto}.svg").write_text(montar(objeto), encoding="utf-8")
    print(len(sys.argv[1:] or OBJETOS), "objetos")
