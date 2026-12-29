"""Dibuja los objetos de fondo propios de cada zona en art/shared/props/ (ADR 0116).

Uso: python tools/art/objetos_fondo_gen.py [nombre ...]
Mismo estilo, ayudas y proporciones que `objetos_gen.py`. Dónde va cada uno: `tools/objetos_fondo.py`.
"""

import sys

import objetos_gen as o
from objetos_gen import (
    AMARILLO, CIAN, HUESO, INK, LIMA, OUT, ROSA, bloque, bolt, brillo, disc, giro, hierba, line, ojo, oval, poste, rect,
    shape, suelo, tube,
)

ACERO, SOMBRA, MADERA, TRONCO = "#8894B5", "#4C5476", "#C98A52", "#4E2E1C"


# Oficinas, archivos y salas de espera ---------------------------------------------
def dispensador_turnos():
    c = suelo(46, 122, 30, 6) + tube("M46 66V116", ACERO, 6) + shape("M26 114H66L72 122H20Z", "dark") + bloque(18, 18, 48, 48, 10, "pink")
    c += rect(25, 25, 34, 16, "screen", 3, 2.4) + line("M31 29V37M37 29H43V33H37V37H43M49 29H55V37H49M49 33H55", INK, 2.2)
    c += rect(28, 50, 28, 5, "dark", 2, 2) + shape("M32 53H52L55 82L48 78L42 86L36 79L31 84Z", "white", 2.4) + line("M38 60H47M38 66H48M38 72H46", "#6A2BA8", 2)
    return c + brillo("M22 23V56", 2.4, 0.5) + disc(62, 60, 2.6, "yellow", 1.4)


def fila_sillas():
    c = suelo(86, 92, 78, 8) + tube("M12 62H158", SOMBRA, 5) + tube("M24 62L16 90", ACERO, 4) + tube("M146 62L154 90", ACERO, 4) + tube("M85 62V90", ACERO, 4)
    for x, col in ((8, "blue"), (62, "orange"), (116, "blue")):
        c += shape(f"M{x + 6} 50L{x + 3} 12Q{x + 22} 4 {x + 41} 12L{x + 38} 50Z", col) + shape(f"M{x} 50Q{x + 22} 44 {x + 44} 50L{x + 46} 61Q{x + 22} 67 {x - 2} 61Z", col) + brillo(f"M{x + 9} 17Q{x + 18} 12 {x + 26} 12", 2.6, 0.6)
    c += line("M70 22L78 32L72 42", INK, 2.4) + giro(shape("M124 44H146V58H124Z", "white", 2.2) + line("M128 49H142M128 53H138", "#6A2BA8", 1.8), -8, 134, 50)
    return c + line("M20 24L34 34M34 24L20 34", "#064873", 2.4)


def reloj_pie():
    c = suelo(48, 154, 38, 7) + bloque(16, 62, 52, 82, 11, "wood") + bloque(10, 138, 64, 14, 12, "rust") + rect(25, 72, 34, 58, "dark", 3, 2.6)
    c += tube("M42 74L50 112", AMARILLO, 2.4) + disc(51, 116, 9, "yellow", 2.6) + brillo("M46 112Q48 109 52 109", 2, 0.9)
    c += shape("M10 60Q8 14 42 8Q80 14 78 60Z", "wood") + disc(43, 38, 21, "bone") + disc(43, 38, 2.6, INK, 0) + line("M43 38L31 29M43 38L56 33", INK, 3.2)
    for x, y in ((43, 21), (60, 38), (43, 55), (26, 38)):
        c += line(f"M{x} {y}l0.1 0", ROSA, 4.4)
    # El cuco se cansó de esperar.
    return c + tube("M62 14Q74 2 82 12", ACERO, 2) + disc(86, 14, 6, "pink", 2.2) + shape("M91 12L99 15L91 18Z", "yellow", 1.8) + disc(87, 12.6, 1.2, INK, 0)


def pila_carpetas():
    c = suelo(62, 118, 50, 8)
    for i, (x, y, w, col) in enumerate(((12, 100, 88, "blue"), (18, 86, 80, "yellow"), (10, 72, 86, "pink"), (20, 58, 78, "green"), (14, 44, 82, "orange"), (24, 30, 70, "purple"))):
        c += bloque(x, y, w, 14, 10, col, 2.8) + rect(x + 6, y + 3, w - 18, 7, "white", 1, 1.6) + line(f"M{x + 12} {y + 6.5}H{x + 34 + i * 3}", INK, 1.8)
    c += giro(shape("M34 10H76V28H34Z", "white", 2.6) + line("M40 16H70M40 21H62", "#6A2BA8", 2), 7, 55, 20)
    return c + shape("M94 46L112 42L116 60L100 66Z", "bone", 2.2) + shape("M100 116L118 108L124 116L108 122Z", "bone", 2.2)


def escalera_biblioteca():
    c = suelo(56, 172, 44, 8) + tube("M30 12L12 166", MADERA, 5) + tube("M72 12L92 166", MADERA, 5)
    for i in range(7):
        y, d = 30 + i * 20, i * 2.4
        c += shape(f"M{29 - d} {y}H{73 + d}V{y + 7}H{29 - d}Z", "wood", 2.6) + line(f"M{34 - d} {y + 2}H{64 + d}", MADERA, 1.6, 0.7)
    c += disc(12, 168, 6, "dark", 2.6) + disc(92, 168, 6, "dark", 2.6) + disc(12, 168, 2, "steel", 0) + disc(92, 168, 2, "steel", 0)
    c += shape("M34 16L62 10L64 24L36 30Z", "pink", 2.6) + line("M39 19L58 15", HUESO, 2) + shape("M36 60L52 58V69H36Z", "blue", 2.4) + shape("M52 56L60 55L64 69H54Z", "yellow", 2.4)
    return c + tube("M70 50Q88 60 80 92", ROSA, 2)


def carrito_libros():
    c = suelo(74, 112, 60, 8) + tube("M16 20V98", ACERO, 4) + tube("M126 14V98", ACERO, 4)
    for y in (52, 94):
        c += bloque(14, y, 104, 8, 12, "steel", 2.8)
        x = 20
        for i, col in enumerate(("pink", "blue", "yellow", "green", "purple", "orange", "bone", "rust", "blue")):
            h = 26 + (i * 7 + y) % 10
            w = 8 + (i * 5) % 5
            if x + w < 116 and not (y == 94 and i == 5):
                c += rect(x, y - h, w, h, col, 1, 2.2) + line(f"M{x + 2.4} {y - h + 7}H{x + w - 2.4}", HUESO, 1.8)
            x += w + 1
    for x in (22, 112):
        c += disc(x, 109, 6.5, "dark", 2.6) + disc(x, 109, 2.2, "steel", 0)
    return c + tube("M126 14Q140 12 140 24", ROSA, 3.4)


def urna():
    c = suelo(58, 116, 46, 8) + bloque(14, 42, 74, 70, 16, "screen") + shape("M14 42l16 -9.6h74l-16 9.6Z", "steel") + shape("M42 39L50 34.6H78L70 39Z", INK, 1)
    for x, y, a in ((22, 88, -12), (42, 84, 8), (58, 92, -5), (34, 98, 14), (62, 78, 20)):
        c += giro(shape(f"M{x} {y}h20v13h-20Z", "white", 2) + line(f"M{x + 5} {y + 4}l4 5l6 -7", ROSA, 2), a, x + 10, y + 6)
    c += giro(shape("M44 8H72V36H44Z", "white", 2.6) + line("M50 15L66 28M66 15L50 28", ROSA, 3), 8, 58, 24)
    return c + brillo("M21 50V74", 3.4, 0.9) + rect(70, 54, 12, 14, "yellow", 2, 2.4) + line("M76 59V63", INK, 2.4)


def atril():
    c = suelo(56, 124, 40, 7) + shape("M34 58H80L88 118H26Z", "wood") + line("M42 66L38 112M72 66L76 112", TRONCO, 1.8, 0.7) + shape("M18 44L94 34L98 52L22 62Z", "rust")
    c += giro(shape("M34 26H76V48H34Z", "white", 2.4) + line("M39 32H70M39 37H66M39 42H60", "#6A2BA8", 2), -7, 56, 38)
    c += tube("M88 40Q100 24 86 12", ACERO, 2.6) + shape("M78 4L92 8L88 20L76 16Z", "dark", 2.6) + brillo("M82 8L88 10", 2, 0.8)
    # El escudo del orador: un hongo con corbata.
    return c + shape("M42 86Q43 70 57 70Q71 70 72 86Z", "pink", 2.6) + shape("M50 86H64L62 100H52Z", "bone", 2.4) + disc(51, 80, 2.4, HUESO, 0) + disc(63, 79, 2.8, HUESO, 0) + shape("M55 88H59L61 97L57 102L53 97Z", "blue", 1.4)


def megafono_seta():
    c = suelo(56, 122, 34, 7) + shape("M40 62Q48 58 62 62L70 116Q54 124 34 116Z", "bone") + line("M46 74L44 106M58 72L61 108", "#BFA27C", 2.2)
    c += shape("M8 62Q8 16 52 14Q98 16 98 62Q52 74 8 62Z", "pink") + shape("M14 63Q52 74 92 63Q74 78 52 78Q28 78 14 63Z", "bone", 2.6)
    for x, y, r in ((32, 38, 8), (62, 28, 6), (80, 48, 7), (50, 54, 5)):
        c += oval(x, y, r, r * 0.75, HUESO, 2)
    c += shape("M60 88L98 68L106 110L64 102Z", "yellow") + oval(103, 89, 8, 22, "orange", 2.8) + oval(103, 89, 3.4, 12, "dark", 1.6) + brillo("M66 91L88 80", 2.6, 0.8)
    return c + brillo("M18 48Q24 26 44 21", 3.4, 0.6) + ojo(46, 88, 4.4) + ojo(56, 87, 4.4) + line("M112 78L122 72M114 89H126M112 100L122 106", AMARILLO, 3)


# Caminos y viajes --------------------------------------------------------------------
def senal_confusa():
    c = suelo(66, 172, 28, 6) + poste(64, 8, 170, 11)
    for y, a, col, izq in ((18, -6, "wood", 1), (46, 5, "tea", 0), (74, -4, "rust", 1), (102, 7, "wood", 0)):
        f = f"M14 {y}H92V{y + 21}H14L2 {y + 10}Z" if izq else f"M36 {y}H112L126 {y + 10}L112 {y + 21}H36Z"
        x = 20 if izq else 42
        c += giro(shape(f, col) + line(f"M{x + 4} {y + 8}H{x + 52}M{x + 10} {y + 14}H{x + 40}", HUESO, 3) + bolt(64, y + 10, 2.6), a, 64, y + 10)
    return c + shape("M54 2Q56 -8 66 -8Q76 -6 72 2L78 6H50Z", "purple", 2.6) + hierba(50, 170) + hierba(82, 171)


def maletas():
    c = suelo(66, 112, 58, 8) + bloque(8, 62, 84, 44, 12, "rust") + rect(24, 62, 9, 44, "yellow", 1, 2.4) + rect(68, 62, 9, 44, "yellow", 1, 2.4) + tube("M40 60Q40 50 50 50Q60 50 60 60", TRONCO, 3.4)
    c += bloque(24, 24, 58, 32, 10, "blue") + tube("M44 20Q46 10 54 10Q62 10 62 20", INK, 1) + shape("M34 32L48 30L50 42L36 44Z", "pink", 2) + disc(66, 40, 7, "yellow", 2.2) + line("M62 40H70", INK, 2)
    c += shape("M98 108Q92 74 108 68Q124 72 124 108Q110 114 98 108Z", "green") + line("M103 80H119", INK, 2.6) + tube("M104 70Q108 58 116 70", "#17703F", 2.6)
    return c + shape("M84 98L108 96L104 110L80 112Z", "pink", 2.2) + brillo("M14 68V96", 2.6, 0.4) + brillo("M29 29H52", 2.4, 0.6)


def bici_rota():
    rueda = lambda x: line(f"M{x - 28} 82A28 28 0 1 1 {x + 28} 82A28 28 0 1 1 {x - 28} 82", INK, 8) + line(f"M{x - 28} 82A28 28 0 1 1 {x + 28} 82A28 28 0 1 1 {x - 28} 82", SOMBRA, 3.4) + line(f"M{x - 25} 82H{x + 25}M{x} 57V107M{x - 18} 64L{x + 18} 100M{x + 18} 64L{x - 18} 100", ACERO, 1.4) + disc(x, 82, 4, "steel", 2)
    c = suelo(80, 112, 68, 7) + rueda(36)
    # La de delante, doblada como un taco.
    c += line("M104 100Q96 62 118 56Q148 58 140 92Q132 78 122 92Q112 116 104 100Z", INK, 8) + line("M104 100Q96 62 118 56Q148 58 140 92Q132 78 122 92Q112 116 104 100Z", SOMBRA, 3.4)
    c += tube("M36 82L62 44H104L72 82H36M62 44L72 82M100 32L118 78", ROSA, 4.4) + shape("M46 34Q60 28 76 34L72 42H54Z", "dark", 2.6) + tube("M62 44V38", ACERO, 3) + tube("M100 32Q94 20 82 24M100 32Q112 22 118 28", ACERO, 3.4)
    c += disc(72, 82, 8, "yellow", 2.6) + line("M72 82L80 94M76 96H86", INK, 3.4) + shape("M112 22L134 18L138 38L116 42Z", "tea", 2.8) + line("M114 28L136 24", ROSA, 2.4)
    return c + line("M88 104Q80 96 72 92", INK, 2.4)


def semaforo():
    c = suelo(48, 172, 30, 7) + tube("M46 96V164", SOMBRA, 7) + shape("M28 160H64L70 172H22Z", "dark") + bloque(20, 14, 48, 84, 10, "dark")
    for y, col, luz in ((30, "pink", 1), (56, "yellow", 1), (82, "lime", 1)):
        c += disc(44, y, 11, col, 2.8) + shape(f"M31 {y - 3}Q34 {y - 15} 44 {y - 15}Q55 {y - 15} 57 {y - 3}Q44 {y - 12} 31 {y - 3}Z", "steel", 2) + brillo(f"M38 {y - 1}Q40 {y - 5} 44 {y - 5}", 2.2, 0.9)
    c += tube("M20 40Q4 50 14 74", CIAN, 2) + shape("M36 118L60 114L64 134L40 138Z", "white", 2.6) + line("M43 122L58 120M44 128L56 126", ROSA, 2.4)
    # Un nido: las tres luces a la vez, y nadie protesta.
    return c + shape("M22 12Q44 24 74 8Q70 -4 48 0Q26 0 22 12Z", "wood", 2.8) + line("M28 8L44 12M50 4L66 8", MADERA, 2) + oval(42, 0, 6, 7, "white", 2.2) + oval(55, -1, 6, 7, "bone", 2.2)


def conos():
    def cono(x, y, k):
        return shape(f"M{x - 26 * k} {y}H{x + 26 * k}L{x + 22 * k} {y - 9 * k}H{x - 22 * k}Z", "rust", 2.8) + shape(f"M{x - 17 * k} {y - 9 * k}L{x - 5 * k} {y - 64 * k}H{x + 5 * k}L{x + 17 * k} {y - 9 * k}Z", "orange") + shape(f"M{x - 13.6 * k} {y - 24 * k}L{x - 10.6 * k} {y - 38 * k}H{x + 10.6 * k}L{x + 13.6 * k} {y - 24 * k}Z", "white", 2.2) + brillo(f"M{x - 5 * k} {y - 44 * k}L{x - 3 * k} {y - 58 * k}", 2.4, 0.7)
    c = suelo(74, 96, 64, 8) + cono(36, 90, 1) + cono(90, 78, 0.8) + giro(cono(112, 88, 0.8), 80, 112, 80)
    return c + line("M36 28Q64 46 90 28", INK, 6) + line("M36 28Q64 46 90 28", AMARILLO, 3)


def buzon():
    c = suelo(52, 132, 30, 7) + tube("M50 78V126", SOMBRA, 6) + shape("M34 124H66L72 132H28Z", "dark") + shape("M14 78V36Q14 12 38 12H70Q92 12 92 36V78Z", "yellow") + shape("M14 78V36Q14 12 36 12Q58 14 58 38V78Z", "tea")
    c += rect(21, 38, 30, 7, "dark", 2, 2.2) + shape("M23 42L48 40L50 60L26 62Z", "white", 2.4) + shape("M28 44L42 26L52 42Z", "bone", 2.2) + line("M31 50H44M31 55H40", "#6A2BA8", 2)
    c += tube("M80 40V18", ROSA, 3) + shape("M80 14L98 18L80 26Z", "pink", 2.4) + shape("M58 60L76 58L78 74L60 76Z", "blue", 2.2) + brillo("M66 18Q82 18 85 32", 3, 0.7)
    return c + shape("M20 122L38 116L42 126L26 131Z", "white", 2.2) + shape("M66 128L86 122L88 131L72 136Z", "bone", 2.2)


def barrera():
    c = suelo(92, 104, 82, 7) + bloque(8, 50, 26, 50, 9, "blue") + disc(21, 42, 8, "orange", 2.6) + brillo("M17 39Q19 36 22 36", 2.2, 0.9) + bloque(154, 74, 16, 26, 7, "steel")
    c += giro(rect(16, 58, 160, 14, "white", 4) + "".join(shape(f"M{24 + i * 30} 58h15l-6 14h-15Z", "pink", 1.8) for i in range(5)) + disc(96, 65, 9, "yellow", 2.6) + line("M92 61L100 69M100 61L92 69", INK, 2.6), -5, 21, 66)
    return c + line("M13 62H28M13 70H28M13 78H24", "#5CC4F2", 2.4) + tube("M60 66V84", INK, 1) + shape("M48 82H72V98H48Z", "bone", 2.4) + line("M53 88H67M53 93H63", INK, 2)


def garita():
    c = suelo(62, 176, 54, 9) + bloque(16, 44, 78, 126, 16, "blue")
    c += shape("M16 150L56 110H78L20 168H16Z", "white", 2.2) + shape("M58 170L94 134V150L74 170Z", "white", 2.2) + rect(28, 58, 52, 42, "dark", 4) + shape("M28 100Q30 78 44 76H64Q78 78 80 100Z", "rust", 2.6) + disc(54, 68, 11, "steel", 2.6) + line("M46 67H50M58 67H62", INK, 3) + line("M50 74H58", INK, 2)
    c += shape("M22 102H88V110H22Z", "wood", 2.8) + shape("M6 46L30 16H92L116 36L98 46Z", "pink") + line("M36 20L26 44M54 18L52 44M72 18L78 44", "#A00B58", 2.4) + tube("M62 16V-4", ACERO, 3) + shape("M64 -4L88 2L64 10Z", "yellow", 2.4)
    return c + brillo("M34 20H60", 3, 0.5) + line("M66 82L74 74M72 84L78 78", CIAN, 2.4)


# Campo, monte y setas ------------------------------------------------------------------
def seta_farol():
    c = '<circle cx="52" cy="48" r="50" fill="#00E5FF" opacity=".16"/>' + suelo(54, 118, 34, 7) + shape("M44 56Q52 52 62 56L68 114Q54 122 38 114Z", "bone") + line("M49 68L46 104M58 68L61 106", "#BFA27C", 2.2)
    c += shape("M8 58Q10 12 52 10Q96 12 98 58Q52 72 8 58Z", "screen") + shape("M14 60Q52 72 92 60Q78 74 53 74Q28 74 14 60Z", "bone", 2.6)
    for x, y, r in ((30, 36, 7), (60, 26, 6), (78, 44, 8), (50, 50, 5)):
        c += oval(x, y, r, r * 0.75, "#EFFFFF", 0)
    c += shape("M76 88Q78 72 92 72Q106 74 106 88Q92 94 76 88Z", "lime", 2.6) + shape("M88 91H97L99 116H86Z", "bone", 2.6) + brillo("M17 46Q24 24 42 18", 3.4, 0.9)
    return c + hierba(30, 116) + hierba(76, 117)


def cairn():
    c = suelo(60, 118, 48, 8)
    for x, y, rx, ry, col in ((60, 104, 44, 14, "steel"), (56, 82, 34, 12, "bone"), (64, 63, 27, 11, "steel"), (58, 45, 20, 10, "bone"), (62, 29, 14, 8, "steel")):
        c += shape(f"M{x - rx} {y}Q{x - rx * .9} {y - ry * 1.1} {x - rx * .2} {y - ry}Q{x + rx * .8} {y - ry * 1.2} {x + rx} {y - ry * .1}Q{x + rx * .95} {y + ry} {x + rx * .1} {y + ry}Q{x - rx * .9} {y + ry * 1.1} {x - rx} {y}Z", col) + brillo(f"M{x - rx * .7} {y - ry * .35}Q{x - rx * .5} {y - ry * .7} {x - rx * .1} {y - ry * .65}", 2.6, 0.5)
    # Una oreja: aquí las piedras escuchan.
    c += shape("M64 21Q58 2 72 0Q86 2 80 16Q76 26 68 24Z", "skin", 2.8) + line("M68 14Q67 6 73 6Q79 8 74 15", "#B07F62", 2.6)
    return c + line("M24 104L36 100M78 108L92 104", SOMBRA, 2) + hierba(18, 116) + hierba(104, 117)


def costillar():
    c = suelo(86, 104, 78, 9) + line("M10 96Q80 78 160 94", INK, 15) + line("M10 96Q80 78 160 94", HUESO, 9)
    for i, x in enumerate((34, 58, 82, 106, 128)):
        h = (52, 68, 74, 64, 46)[i]
        d = f"M{x} 90Q{x - 20} {92 - h * .7} {x + 6} {92 - h}Q{x + 20} {90 - h} {x + 24} {98 - h * .8}"
        c += line(d, INK, 12) + line(d, "#F6E7C8", 7) + line(d, "#FFFFFF", 1.8, 0.7)
    c += shape("M144 88Q142 66 160 64Q178 66 176 84L168 96L150 98Z", "bone") + disc(156, 79, 4.4, INK, 0) + disc(168, 78, 4, INK, 0) + line("M154 91V97M160 91V97M166 89V95", INK, 2.2)
    return c + hierba(46, 104) + hierba(118, 105) + line("M96 60l6 4l5 -5", ROSA, 2.4)


def bocina():
    """Trompa de los Ecos, plantada en el suelo para que no se vaya con el sonido."""
    c = suelo(62, 126, 40, 7) + tube("M52 122Q42 88 60 66", "#B87A00", 10) + shape("M20 124Q28 108 54 108Q78 110 82 124Z", "steel")
    c += shape("M50 70Q56 42 34 20L104 4Q104 46 74 76Q60 84 50 70Z", "yellow") + '<g transform="rotate(-13 69 12)">' + oval(69, 12, 37, 11, "orange") + oval(69, 12, 27, 6.5, "dark", 2.4) + "</g>"
    c += brillo("M58 64Q64 44 54 28", 4, 0.8) + line("M74 70Q92 46 95 22", "#B87A00", 3) + line("M24 4L16 -4M62 -8L60 -18M108 -6L116 -14", CIAN, 3.2)
    return c + bolt(34, 118, 3) + bolt(70, 118, 3) + tube("M50 96Q30 92 24 108", ROSA, 2)


def muneco_nieve():
    c = suelo(62, 126, 44, 8) + disc(60, 98, 28, "white") + disc(60, 60, 20, "white") + brillo("M42 88Q46 78 56 75", 3.4, 0.9) + '<path d="M66 122Q86 116 86 98Q82 112 66 122Z" fill="#A9B4D4" opacity=".6"/>'
    c += line("M38 66L14 48M20 53L12 60M82 66L106 52M98 56L108 62", INK, 7) + line("M38 66L14 48M20 53L12 60M82 66L106 52M98 56L108 62", "#8A5A34", 3)
    c += ojo(52, 55, 4.6) + disc(68, 55, 4, "yellow", 2) + line("M65 52L71 58M71 52L65 58", INK, 1.6) + shape("M58 60L80 66L59 68Z", "orange", 2.2) + line("M50 70Q58 76 66 71", INK, 2.4)
    c += shape("M42 74Q60 84 78 74L80 82Q60 92 40 82Z", "pink", 2.6) + shape("M70 80L80 78L86 102L76 104Z", "pink", 2.6) + shape("M42 42L46 18H76L78 40Q60 48 42 42Z", "steel") + shape("M34 40Q60 52 88 38L86 46Q60 56 36 48Z", "steel", 2.6)
    return c + disc(58, 96, 3, "dark", 0) + disc(58, 108, 3, "dark", 0) + bolt(50, 30, 2.4) + bolt(70, 29, 2.4)


def trineo():
    c = suelo(82, 96, 72, 8) + tube("M12 60Q-2 84 22 90H146", ACERO, 4) + tube("M36 90V68M84 90V68M128 90V68", "#8A5A34", 4)
    c += shape("M16 60L34 50H156L142 62Z", "wood") + shape("M16 60H142V69H16Z", "rust", 2.8) + line("M56 51L42 60M86 51L74 60M116 51L106 60", TRONCO, 2.2)
    c += bloque(54, 26, 40, 28, 9, "tea") + line("M54 38H94", ROSA, 3) + shape("M104 54Q98 26 116 22Q136 26 132 54Q118 60 104 54Z", "purple") + tube("M108 28Q116 18 126 28", AMARILLO, 2.2) + brillo("M61 31H82", 2.4, 0.5)
    return c + tube("M16 58Q0 44 6 26", ROSA, 2.4) + oval(30, 92, 14, 4, "#FFFFFF", 0) + oval(116, 93, 18, 4, "#FFFFFF", 0)


def banderin_cumbre():
    c = suelo(54, 150, 40, 8) + shape("M10 148Q18 118 40 116Q58 108 74 122Q94 124 100 148Q56 158 10 148Z", "steel") + shape("M20 128Q34 112 52 114Q72 110 88 130Q74 124 66 132Q54 122 44 132Q34 124 20 128Z", "white", 2.4)
    c += tube("M54 118V10", MADERA, 4.4) + disc(54, 8, 5, "yellow", 2.4) + shape("M56 16Q78 8 90 20Q102 28 116 18L108 48Q92 56 82 46Q70 38 56 46Z", "pink") + shape("M72 24L90 28L84 40L66 36Z", "white", 2)
    c += line("M72 24L78 33L90 28", INK, 1.8) + line("M54 60L38 72M54 60L70 72", INK, 4) + line("M54 60L38 72M54 60L70 72", HUESO, 1.6)
    return c + shape("M24 140L34 134L40 142L30 147Z", "bone", 2) + brillo("M62 20Q74 14 82 19", 2.6, 0.7)


def tarro_miel():
    c = suelo(58, 116, 44, 8) + shape("M18 42Q8 60 12 90Q18 114 56 114Q96 114 102 90Q106 60 94 42Z", "tea") + shape("M17 60Q56 72 97 60Q104 86 92 102Q74 114 40 110Q14 104 17 60Z", "yellow", 2.4)
    c += shape("M14 28H98V44H14Z", "wood") + oval(56, 28, 42, 9, "wood") + shape("M30 44Q30 62 38 62Q45 62 44 44Z", "yellow", 2.4) + shape("M66 44Q66 76 74 76Q82 76 80 44Z", "yellow", 2.4)
    c += tube("M64 26L88 -8", MADERA, 4) + giro("".join(oval(62, 20 + i * 6, 12 - abs(i - 1) * 2, 4, "wood", 2.2) for i in range(3)), 34, 62, 26)
    # La miel opina.
    return c + ojo(46, 84, 5.4) + ojo(66, 84, 5.4) + line("M49 97Q57 91 65 97", INK, 2.8) + brillo("M22 56V84", 4, 0.8) + shape("M104 106Q112 100 120 108Q116 116 104 114Z", "yellow", 2.2)


def colmena_pie():
    c = suelo(58, 132, 40, 8) + tube("M36 100L26 128", "#8A5A34", 5) + tube("M80 100L90 128", "#8A5A34", 5)
    for i, (y, w) in enumerate(((84, 45), (66, 48), (48, 42), (32, 31), (18, 18))):
        c += shape(f"M{58 - w} {y}Q{58 - w - 5} {y + 10} {58 - w + 3} {y + 20}H{58 + w - 3}Q{58 + w + 5} {y + 10} {58 + w} {y}Q58 {y - 9} {58 - w} {y}Z", "yellow" if i % 2 else "tea") + brillo(f"M{58 - w + 6} {y + 4}Q{58 - w * .4} {y - 1} 58 {y - 1}", 2.4, 0.5)
    c += oval(58, 88, 12, 10, "dark", 2.8) + ojo(54, 87, 3.4) + ojo(63, 87, 3.4)
    for x, y in ((18, 26), (104, 44), (108, 92)):
        c += oval(x + 3, y - 6, 5, 3.6, "#DFFBFF", 1.6) + oval(x, y, 7, 4.8, "yellow", 2) + line(f"M{x - 1} {y - 4}V{y + 4}M{x + 3} {y - 3.6}V{y + 3.6}", INK, 2)
    return c + hierba(14, 130) + hierba(102, 131)


# Papel, dientes y sonido ------------------------------------------------------------------
def barco_papel():
    c = suelo(76, 90, 64, 8) + shape("M76 8L112 62H40Z", "white") + shape("M76 8L84 62H40Z", "steel", 2.4) + shape("M6 46L44 60H108L146 44L122 86H30Z", "white") + shape("M6 46L44 60L76 86H30Z", "bone", 2.6) + line("M44 60L76 86L108 60", INK, 2.4)
    c += line("M92 40L98 52M94 68H116M98 75H112", "#6A2BA8", 2.4, 0.8) + tube("M76 8V-10", MADERA, 2.4) + shape("M78 -10L98 -4L78 3Z", "pink", 2.4)
    return c + ojo(54, 70, 4.6) + '<path d="M12 88Q28 82 40 90T72 90T104 90T138 88" fill="none" stroke="#00E5FF" stroke-width="3" opacity=".7"/>'


def grulla_papel():
    c = suelo(76, 108, 50, 7) + shape("M62 66L14 14L44 28L92 72Z", "pink") + shape("M80 70L118 4L124 40L98 78Z", "pink") + shape("M62 66L44 28L92 72L78 96Z", "bone", 2.8) + shape("M56 72L92 66L104 84L78 100Z", "white")
    c += shape("M58 76L22 60L10 74L22 70L62 96Z", "white") + shape("M22 60L4 66L10 74Z", "orange", 2.4) + ojo(23, 66, 3) + shape("M98 78L142 62L100 96L78 100Z", "white") + line("M92 66L78 100M118 4L98 78", INK, 2.2)
    return c + tube("M72 98V106M86 97V106", ACERO, 2.4) + brillo("M24 20L48 42", 2.4, 0.6) + line("M108 70L124 66", "#6A2BA8", 2.2)


def silla_dentista():
    c = suelo(74, 128, 54, 9) + shape("M44 120H102L110 130H36Z", "dark") + tube("M74 88V120", ACERO, 9) + shape("M88 14Q104 8 110 22L98 70L78 74Z", "screen") + shape("M96 4Q112 -2 118 12Q114 22 100 22Q90 16 96 4Z", "screen", 2.8)
    c += shape("M32 74Q36 64 52 66L94 68Q104 72 100 84L52 90Q32 90 32 74Z", "screen") + shape("M34 80L10 106L18 114L48 90Z", "screen") + tube("M66 66Q58 54 76 52", ACERO, 3.4)
    c += tube("M112 60Q138 54 130 24Q124 4 100 -8Q80 -14 66 0", ACERO, 3) + shape("M46 2L74 -6L80 8L52 16Z", "yellow", 2.8) + '<path d="M54 16L78 9L92 60L46 62Z" fill="#FFEE7A" opacity=".28"/>'
    c += bloque(112, 66, 28, 8, 7, "steel", 2.6) + line("M118 60V52M126 60V48M133 60V54", INK, 2.6) + shape("M118 64L124 56L132 64Z", "white", 1.8)
    return c + brillo("M94 22L88 52", 3, 0.8) + line("M56 78H84", "#0786A8", 2.4)


def cepillo_gigante():
    c = suelo(66, 164, 30, 7) + shape("M52 66L74 62L82 150Q72 166 58 154Z", "pink") + line("M62 82L68 142", "#FFB6DA", 5) + shape("M42 6Q58 -6 72 6L78 64Q62 74 46 66Z", "pink")
    c += "".join(shape(f"M{42 + i * .6} {8 + i * 11}L{18 + i * .8} {5 + i * 11}L{18 + i * .8} {14 + i * 11}L{43 + i * .6} {18 + i * 11}Z", ("white", "screen")[i % 2], 2.2) for i in range(5))
    c += shape("M16 0Q8 -10 18 -12Q24 -22 34 -12Q46 -14 42 -2Q30 6 16 0Z", "white", 2.4) + line("M22 -6Q30 -12 38 -6", CIAN, 3)
    return c + brillo("M64 12L68 48", 3, 0.7) + shape("M34 158Q40 146 60 150Q84 146 96 160Q66 170 34 158Z", "rust", 2.8) + hierba(38, 162)


def vaso_dentadura():
    c = suelo(54, 116, 38, 7) + shape("M16 20H92L82 112H26Z", "#D9FBFF") + shape("M19 42H89L82 112H26Z", "screen", 2.4) + oval(54, 20, 38, 8, "#EFFFFF")
    c += shape("M30 72Q32 54 54 54Q76 54 78 72Q66 80 54 78Q42 80 30 72Z", "pink", 2.8) + shape("M32 84Q42 90 54 88Q66 90 76 84Q74 102 54 104Q34 102 32 84Z", "pink", 2.8)
    for i in range(5):
        c += rect(35 + i * 8, 70, 7.4, 9, "white", 2, 1.8) + rect(35 + i * 8, 83, 7.4, 8, "white", 2, 1.8)
    c += rect(59, 70, 7.4, 9, "yellow", 2, 1.8)
    for x, y, r in ((34, 48, 3), (70, 34, 2.6), (78, 58, 3.4), (46, 34, 2.4)):
        c += disc(x, y, r, "#FFFFFF", 1.2)
    return c + brillo("M24 30L31 96", 4, 0.9) + tube("M76 20L92 -8", ROSA, 3)


def diapason():
    c = suelo(58, 156, 38, 8) + bloque(22, 126, 62, 26, 13, "wood") + oval(52, 139, 14, 6, "dark", 2.4)
    c += line("M38 8V66Q38 84 58 84Q78 84 78 66V8M58 84V122", INK, 17) + line("M38 8V66Q38 84 58 84Q78 84 78 66V8M58 84V122", ACERO, 11) + line("M35 12V66Q36 78 48 82M75 12V62M55 90V118", "#E4EAF8", 3, 0.9)
    for d in ("M22 14Q12 30 22 46", "M12 8Q-2 30 12 52", "M94 14Q104 30 94 46", "M104 8Q118 30 104 52"):
        c += line(d, CIAN, 3.2, 0.85)
    return c


def gong():
    c = suelo(74, 132, 58, 8) + poste(20, 14, 128, 10) + poste(128, 14, 128, 10) + shape("M4 16L16 4H132L144 16V24H4Z", "rust") + tube("M52 24L58 40M96 24L90 40", ROSA, 2.4)
    c += disc(74, 74, 40, "yellow") + disc(74, 74, 31, "tea", 2.4) + disc(74, 74, 13, "yellow", 2.6) + brillo("M43 62Q50 44 66 39", 4, 0.9) + line("M92 92L102 100M90 98L96 106", "#8A3A10", 2.6)
    c += tube("M104 118L134 88", MADERA, 3.4) + disc(102, 120, 8, "pink", 2.8)
    return c + shape("M12 126H30L34 134H8Z", "wood", 2.6) + shape("M118 126H138L142 134H114Z", "wood", 2.6)


def gramofono():
    c = suelo(62, 128, 46, 8) + bloque(16, 90, 70, 32, 15, "wood") + oval(56, 86, 30, 9, "dark") + oval(56, 86, 9, 3, "pink", 1.8) + rect(26, 100, 48, 14, "tea", 2, 2.2) + tube("M100 104H112V94", ACERO, 3)
    c += tube("M76 84Q94 70 78 58", "#B87A00", 5) + shape("M80 62Q66 56 62 44L10 40Q14 2 58 -4Q98 0 104 30Q100 54 80 62Z", "purple") + oval(38, 22, 34, 25, "pink") + oval(36, 23, 20, 14, "dark", 2.6)
    for d in ("M16 10L28 16M10 34L20 30M42 -2L40 10M64 6L54 14M62 40L52 32", ):
        c += line(d, "#A00B58", 2.6)
    return c + brillo("M76 4Q92 10 95 26", 3.4, 0.7) + o.nota(4, 0, CIAN) + o.nota(-1, 62, AMARILLO)


# Cementerio, chatarra y taller ---------------------------------------------------------------
def corona_flores():
    c = suelo(60, 128, 38, 7) + tube("M34 62L20 124", "#8A5A34", 4) + tube("M86 62L100 124", "#8A5A34", 4) + line("M60 88A32 32 0 1 1 60.1 88", INK, 24) + line("M60 88A32 32 0 1 1 60.1 88", "#17703F", 18) + line("M36 36Q46 26 62 27", "#7FE3AC", 3, 0.8)
    for i, col in enumerate(("pink", "yellow", "white", "orange", "pink", "screen", "yellow", "white")):
        x, y = 60 + 32 * o.math.cos(i * 0.785), 56 + 32 * o.math.sin(i * 0.785)
        c += "".join(disc(x + a, y + b, 4.4, col, 1.6) for a, b in ((-4, 0), (4, 0), (0, -4), (0, 4))) + disc(x, y, 2.6, "yellow", 1.2)
    return c + shape("M20 82L100 74L104 94L24 102Z", "purple", 2.8) + line("M34 92H52M58 90H74M80 88H92", HUESO, 3) + shape("M24 102L12 96L20 90ZM104 94L116 82L102 82Z", "purple", 2.4)


def farol():
    c = '<circle cx="46" cy="38" r="44" fill="#FFD400" opacity=".18"/>' + suelo(48, 168, 30, 7) + tube("M46 66V160", "#35304A", 6) + shape("M30 156H62L70 168H22Z", "dark") + shape("M36 100H56L52 108H40Z", "dark", 2.6)
    c += shape("M24 22H68L60 62H32Z", "yellow") + line("M46 22V62M28 40H64", INK, 2.6) + shape("M18 22L46 0L74 22Z", "dark") + disc(46, -2, 4, "steel", 2.2) + shape("M30 62H62L58 70H34Z", "dark", 2.6) + oval(46, 46, 5, 9, "#FFFFFF", 0)
    return c + tube("M46 82Q70 78 66 94", "#35304A", 3) + shape("M58 94H76L74 108L67 104L60 108Z", "pink", 2.4) + brillo("M31 28L35 54", 2.6, 0.8) + hierba(26, 167)


def ataud_robot():
    c = suelo(82, 100, 72, 9) + shape("M8 62L34 44H132L154 60L132 92H34Z", "dark") + shape("M18 62L38 50H128L144 60L128 84H38Z", "purple", 2.6)
    c += shape("M34 58Q36 40 54 40Q72 42 72 60Q70 74 54 74Q36 74 34 58Z", "steel") + rect(40, 51, 27, 10, "dark", 4, 2.4) + line("M44 53L50 59M50 53L44 59M57 53L63 59M63 53L57 59", ROSA, 2.4) + shape("M74 52H118L126 62L118 76H74Z", "blue") + tube("M80 58Q96 66 112 58", ACERO, 3) + disc(86, 68, 4, "yellow", 1.8)
    # La tapa, a medio cerrar: nadie está seguro del todo.
    c += giro(shape("M18 26L40 12H136L158 24L136 40H40Z", "wood") + line("M80 16V34M70 22H92", HUESO, 4) + bolt(46, 25, 2.8) + bolt(132, 25, 2.8), -5, 88, 26) + line("M150 40V56", INK, 4)
    return c + disc(24, 92, 5, "pink", 2) + hierba(148, 98)


def coche_prensado():
    c = suelo(76, 112, 64, 9) + bloque(10, 34, 104, 74, 24, "blue") + line("M10 52Q40 46 62 54T114 50M10 72Q36 80 66 70T114 76M10 92Q50 86 78 94T114 92", INK, 3) + line("M12 56Q40 50 62 58M12 76Q36 84 66 74", "#5CC4F2", 2.4, 0.8)
    c += disc(30, 62, 9, "bone", 2.8) + disc(30, 62, 4, "yellow", 1.8) + line("M24 58L30 62L27 68", INK, 1.8) + shape("M50 58L92 56L96 68L54 70Z", "steel", 2.6) + line("M58 60L60 68M68 59L70 68M78 59L80 67", INK, 2.4)
    c += giro(shape("M70 78H106V90H70Z", "yellow", 2.6) + line("M76 84H82M86 84H92M96 84H100", INK, 3), -6, 88, 84) + disc(28, 96, 11, "dark") + disc(28, 96, 4, "steel", 2) + shape("M114 50L138 36V56L114 70Z", "rust", 2.6)
    return c + tube("M96 32Q100 10 86 6", ROSA, 2.6) + shape("M44 28L66 16L88 24L70 31Z", "screen", 2.6) + line("M54 24L74 22", INK, 1.8)


def bidones():
    def bidon(x, y, col, claro):
        return shape(f"M{x} {y}V{y + 54}Q{x + 20} {y + 64} {x + 40} {y + 54}V{y}Z", col) + oval(x + 20, y, 20, 7, col) + line(f"M{x} {y + 18}Q{x + 20} {y + 28} {x + 40} {y + 18}M{x} {y + 37}Q{x + 20} {y + 47} {x + 40} {y + 37}", INK, 2.8) + brillo(f"M{x + 7} {y + 10}V{y + 50}", 3.4, 0.6) + disc(x + 26, y - 1, 3, "dark", 1.4)
    c = suelo(74, 112, 64, 9) + bidon(46, 14, "orange", 0) + bidon(12, 46, "rust", 0) + bidon(76, 48, "blue", 0)
    c += shape("M24 74L34 60L44 74Z", "yellow", 2.4) + line("M34 65V69", INK, 2.6) + shape("M90 82Q96 66 102 82Q102 90 96 90Q90 90 90 82Z", "lime", 2.2)
    return c + shape("M104 108Q120 100 136 110Q128 120 108 116Z", "#150A22", 2.4) + line("M114 110Q120 107 126 110", ROSA, 2.4)


def grua_iman():
    c = suelo(74, 158, 56, 9) + shape("M20 146H96L106 158H12Z", "dark") + bloque(34, 104, 42, 42, 12, "yellow") + rect(41, 111, 28, 18, "screen", 3, 2.4) + shape("M34 138L46 146H34ZM54 138L66 146H54L42 138Z", INK, 1)
    c += line("M52 104L40 14L120 22", INK, 14) + line("M52 104L40 14L120 22", AMARILLO, 8) + line("M44 34L58 90M42 18L112 26", INK, 1.8) + tube("M118 24V56", SOMBRA, 2.4)
    c += shape("M98 58Q98 50 118 50Q138 50 138 58V68H98Z", "pink") + shape("M98 68H138L134 74H102Z", "steel", 2.4) + giro(shape("M104 80L126 76L130 92L108 96Z", "rust", 2.6), 8, 116, 86) + tube("M130 76Q142 84 134 98", ACERO, 3) + disc(112, 104, 5, "steel", 2.2)
    return c + line("M92 80L86 86M144 74L150 78", CIAN, 2.8) + bolt(24, 152, 2.8) + bolt(92, 152, 2.8)


def bobina_cable():
    c = suelo(66, 114, 54, 9) + shape("M40 14H92V110H40Z", "pink") + "".join(line(f"M{46 + i * 7} 16V108", "#A00B58", 2.2) for i in range(7)) + oval(92, 62, 18, 50, "wood") + oval(38, 62, 24, 51, "wood")
    c += line("M38 13V111M16 42Q38 52 60 42M16 82Q38 72 60 82", TRONCO, 2.4, 0.8) + oval(38, 62, 9, 19, "dark", 2.8) + bolt(38, 28, 3) + bolt(38, 96, 3) + bolt(22, 62, 3) + bolt(54, 62, 3)
    return c + tube("M88 104Q112 118 122 100Q128 86 138 96", ROSA, 4.4) + shape("M134 90L146 88L148 102L136 104Z", "dark", 2.2) + line("M148 92H154M149 99H155", ACERO, 2.8)


def banco_trabajo():
    c = suelo(86, 108, 76, 9) + shape("M16 52H28V106H16ZM136 52H148V106H136Z", "wood") + bloque(28, 78, 106, 8, 6, "rust", 2.6) + shape("M4 44L22 32H168L152 44Z", "wood") + shape("M4 44H152V54H4Z", "rust")
    c += shape("M16 40V22H34V28H44V22H54V40Z", "blue", 2.8) + tube("M14 28H4", ACERO, 2.6) + giro(shape("M78 30H112V37H78Z", "wood", 2.4) + shape("M106 22H120V44H106Z", "steel", 2.6), -10, 98, 34)
    c += disc(138, 30, 9, "yellow", 2.6) + disc(138, 30, 3.4, "dark", 1.6) + "".join(line(f"M138 30m{11 * o.math.cos(a * .785):.1f} {11 * o.math.sin(a * .785):.1f}l0.1 0", AMARILLO, 5) for a in range(8))
    c += bloque(44, 62, 30, 16, 6, "pink", 2.4) + rect(88, 66, 24, 12, "steel", 2, 2.4) + tube("M62 40Q70 24 80 38", ROSA, 2)
    return c + brillo("M24 35H70", 2.4, 0.4) + line("M36 60H60", TRONCO, 2)


def maquina_coser():
    """Abuela RAM también zurce."""
    c = suelo(70, 122, 56, 8) + tube("M26 78L16 118M114 78L124 118M20 104H120", "#35304A", 4) + shape("M46 100H94L98 110H42Z", "dark", 2.8) + shape("M8 68L22 58H134L122 68Z", "wood") + shape("M8 68H122V78H8Z", "rust", 2.8)
    c += shape("M26 60V20Q28 10 44 10H100Q112 12 112 24V60H92V34H48V44H34V60Z", "dark") + line("M58 22H88", AMARILLO, 3.4) + disc(116, 28, 12, "steel") + disc(116, 28, 4, "dark", 1.8) + tube("M38 44V56", ACERO, 2.4)
    c += rect(62, 0, 12, 10, "pink", 2, 2.4) + tube("M68 2Q46 -8 38 16", ROSA, 1.6) + shape("M4 62Q24 52 44 60L58 64Q40 78 26 92Q14 88 10 74Z", "blue", 2.6) + line("M14 66Q28 60 46 64", HUESO, 2)
    return c + brillo("M34 24Q36 16 46 16", 2.6, 0.7) + line("M18 82l6 -2M24 74l6 -2", HUESO, 2)


# Reparto, mercado y laboratorio ------------------------------------------------------------------
def palet():
    c = suelo(80, 112, 68, 9)
    for x in (12, 62, 112):
        c += bloque(x, 96, 20, 12, 8, "wood", 2.6)
    c += shape("M8 92L30 80H152L136 92Z", "wood") + shape("M8 92H136V98H8Z", "tea", 2.6)
    for x, y, w, h, col in ((16, 54, 46, 34, "tea"), (66, 58, 50, 30, "bone"), (28, 20, 44, 32, "bone"), (76, 26, 38, 30, "tea")):
        c += bloque(x, y, w, h, 10, col, 2.8) + line(f"M{x + w / 2} {y}V{y + h}", ROSA, 3) + rect(x + 4, y + h - 13, 13, 9, "white", 1, 1.6)
    return c + '<path d="M14 88V48L26 40V14L40 6H128V80L118 90Z" fill="#B4F9FF" opacity=".18"/>' + line("M20 78Q60 62 122 76M24 44Q66 30 122 40", "#EFFFFF", 2.2, 0.7) + line("M44 32l8 8M52 32l-8 8", INK, 2.4)


def carretilla():
    c = suelo(62, 128, 50, 8) + tube("M34 8L58 112", ROSA, 5) + tube("M54 4L80 108", ROSA, 5) + line("M40 34L62 28M47 62L69 56", INK, 7) + line("M40 34L62 28M47 62L69 56", ROSA, 3) + tube("M34 8Q20 4 16 14M54 4Q44 -8 34 -2", "#35304A", 4)
    c += shape("M56 112L104 98L110 106L60 122Z", "steel") + giro(bloque(66, 66, 40, 34, 9, "tea") + line("M66 80H106", CIAN, 3) + bloque(70, 38, 30, 26, 8, "yellow") + ojo(80, 50, 4) + ojo(91, 50, 4), -14, 86, 84)
    return c + disc(58, 116, 11, "dark") + disc(58, 116, 4, "steel", 2) + brillo("M50 110Q53 106 58 106", 2.2, 0.7)


def balanza():
    c = suelo(74, 126, 40, 8) + shape("M44 118H104L112 128H36Z", "wood") + tube("M74 28V116", "#B87A00", 6) + disc(74, 20, 8, "yellow", 2.8) + giro(tube("M16 32H132", AMARILLO, 5), 9, 74, 32)
    c += line("M18 24L4 60M18 24L34 60", INK, 2.4) + line("M130 41L114 86M130 41L148 86", INK, 2.4) + shape("M0 60H40Q36 78 20 78Q4 78 0 60Z", "yellow") + shape("M110 86H152Q148 104 131 104Q114 104 110 86Z", "yellow")
    # Una muela pesa más que tres billetes.
    c += shape("M118 86Q112 64 124 64Q131 69 138 64Q150 66 144 86L138 82L131 76L124 82Z", "white", 2.6) + brillo("M121 72V80", 2.4, 0.9) + giro(shape("M8 46H32V58H8Z", "green", 2.2) + disc(20, 52, 3, "lime", 1.4), -8, 20, 52)
    return c + brillo("M56 122H88", 2.4, 0.4)


def caja_fuerte():
    c = suelo(64, 112, 54, 9) + bloque(12, 30, 84, 74, 18, "steel") + rect(16, 104, 14, 7, "dark", 2, 2.4) + rect(78, 104, 14, 7, "dark", 2, 2.4) + rect(21, 39, 66, 56, "blue", 4, 2.8)
    c += disc(48, 67, 16, "steel") + disc(48, 67, 9, "dark", 2.4) + line("M48 67L54 60", ROSA, 3) + "".join(line(f"M48 67m{13 * o.math.cos(a * .785):.1f} {13 * o.math.sin(a * .785):.1f}l0.1 0", INK, 2.8) for a in range(8))
    c += tube("M76 56V80M70 68H82", AMARILLO, 3) + bolt(26, 44, 2.6) + bolt(26, 90, 2.6) + shape("M38 18Q36 2 48 2Q54 6 60 2Q72 4 68 18L60 14L54 10L46 14Z", "white", 2.4)
    return c + brillo("M18 35H60", 2.6, 0.6) + shape("M92 86L116 82L118 98L96 102Z", "yellow", 2.2) + line("M100 90L112 88M101 95L110 93", INK, 2)


def carrito_compra():
    c = suelo(68, 116, 52, 8) + tube("M10 12H24L42 84H112", ROSA, 4) + shape("M28 28H124L110 72H40Z", "#D9E2F5", 3) + line("M31 39H121M34 50H117M37 61H114M46 28L52 72M64 28L67 72M82 28V72M100 28L96 72", SOMBRA, 2.2)
    c += shape("M44 28Q42 8 58 10Q70 10 68 28Z", "green", 2.8) + shape("M70 28V4H88V28Z", "yellow", 2.8) + line("M74 12H84", INK, 2.4) + shape("M92 28L98 6L112 10L108 28Z", "pink", 2.8) + ojo(56, 20, 3.6)
    c += tube("M44 84L40 100M106 84L110 100", ACERO, 3.4)
    for x in (40, 110):
        c += disc(x, 108, 7.5, "dark", 2.8) + disc(x, 108, 2.4, "steel", 0)
    return c + shape("M4 6H20V16H4Z", "dark", 2.4) + brillo("M36 32L44 66", 2.6, 0.7)


def cesta_fruta():
    c = suelo(62, 104, 52, 8) + "".join(disc(x, y, r, col, 2.8) + brillo(f"M{x - r * .5} {y - r * .1}Q{x - r * .4} {y - r * .5} {x} {y - r * .55}", 2.4, 0.8) for x, y, r, col in ((34, 44, 14, "pink"), (62, 34, 16, "orange"), (90, 44, 14, "lime"), (48, 52, 12, "yellow"), (76, 52, 12, "purple")))
    c += shape("M8 56H116L102 100H22Z", "tea") + line("M12 68H112M16 80H108M20 91H104", "#8A3A10", 2.4) + line("M32 58L38 98M50 58L52 98M68 58V98M86 58L82 98M102 58L94 98", "#8A3A10", 2) + shape("M4 50H120V60H4Z", "wood", 2.8)
    c += line("M62 18Q64 8 72 6", INK, 4) + shape("M66 12Q78 2 86 10Q78 20 66 12Z", "green", 2.2) + ojo(56, 34, 3.8) + ojo(68, 34, 3.8)
    return c + giro(shape("M40 70H84V90H40Z", "white", 2.6) + line("M46 77H78M46 84H66", ROSA, 3), -4, 62, 80)


def tanque_probeta():
    c = suelo(56, 164, 46, 9) + bloque(12, 130, 76, 28, 13, "steel") + shape("M20 26H84V130H20Z", "#C9FBFF") + shape("M20 42Q36 36 52 42T84 42V130H20Z", "lime", 2.4) + bloque(14, 12, 72, 16, 12, "steel")
    # Dentro flota alguien que todavía no ha terminado de salir.
    c += shape("M38 74Q36 56 52 56Q68 56 66 74Q64 86 52 86Q40 86 38 74Z", "skin", 2.6) + shape("M42 90Q52 84 62 90L60 114Q52 120 44 114Z", "purple", 2.6) + tube("M42 94Q30 98 32 108M62 94Q74 90 72 82", "#EBBE98", 3) + line("M45 71H50M55 71H60", INK, 2.8) + tube("M52 56Q48 40 58 28", ROSA, 2)
    for x, y, r in ((30, 60, 3.4), (74, 54, 2.8), (32, 118, 2.6), (74, 110, 3.6), (66, 122, 2.4)):
        c += disc(x, y, r, "#EFFFFF", 1.4)
    c += "".join(disc(24 + i * 13, 144, 4, col, 1.8) for i, col in enumerate(("pink", "yellow", "lime"))) + line("M62 140H80M62 148H76", INK, 2.6)
    return c + brillo("M27 34V122", 4.4, 0.9) + tube("M98 24Q114 50 104 140", ACERO, 3)


def torre_servidores():
    c = suelo(54, 146, 42, 8) + bloque(14, 18, 62, 124, 14, "dark")
    for i in range(6):
        y = 25 + i * 19
        c += rect(20, y, 50, 14, "steel", 2, 2.2) + line(f"M26 {y + 5}H44M26 {y + 9}H44", INK, 2) + disc(54, y + 7, 2.8, ("lime", "pink", "yellow")[i % 3], 1.4) + disc(63, y + 7, 2.8, ("screen", "lime", "pink")[i % 3], 1.4)
    c += tube("M70 32Q88 44 70 70M70 51Q96 72 70 108", CIAN, 2.4) + tube("M70 89Q84 100 86 140", ROSA, 2.4)
    return c + shape("M22 14Q30 -6 40 4Q50 -10 58 6Q72 0 70 16Q46 22 22 14Z", "#6A6780", 2.4) + brillo("M18 24V134", 2.2, 0.5) + shape("M24 66H44V80H24Z", "yellow", 2.2) + line("M28 71H40M28 75H36", INK, 1.8)


def enchufe_gigante():
    c = suelo(66, 124, 48, 8) + shape("M26 70Q24 44 58 42Q94 44 92 70L88 96Q60 106 30 96Z", "bone") + shape("M44 100H74L70 118H48Z", "steel") + tube("M59 116Q60 130 88 122Q118 112 128 124", "#35304A", 6)
    c += shape("M36 46V12Q36 6 42 6Q48 6 48 12V44ZM70 44V12Q70 6 76 6Q82 6 82 12V46Z", "yellow") + brillo("M40 14V36M74 14V36", 2.6, 0.9) + ojo(47, 68, 6) + ojo(72, 68, 6) + line("M50 85Q59 79 68 85", INK, 3)
    return c + line("M16 24L26 30L20 36L30 44M104 22L94 30L100 36L90 42", AMARILLO, 3.6) + brillo("M32 62Q34 52 46 49", 3, 0.8) + line("M52 104H66M52 110H65", INK, 2)


# La primera ciudad ----------------------------------------------------------------------------------
def barricada():
    c = suelo(88, 104, 78, 9)
    for x, y in ((8, 82), (50, 84), (94, 82), (30, 62), (74, 62)):
        c += shape(f"M{x} {y + 10}Q{x - 2} {y} {x + 12} {y}H{x + 36}Q{x + 48} {y} {x + 46} {y + 10}Q{x + 48} {y + 20} {x + 36} {y + 20}H{x + 12}Q{x - 2} {y + 20} {x} {y + 10}Z", "tea" if x % 4 else "bone", 2.8) + line(f"M{x + 10} {y + 7}H{x + 34}", "#8A5A34", 1.8, 0.7)
    c += tube("M22 64L64 10M64 64L24 10", MADERA, 5) + shape("M44 34L150 24L154 38L46 48Z", "wood") + line("M54 41L144 32", TRONCO, 2) + tube("M8 26Q26 14 44 28T84 22T124 18T160 26", ACERO, 1.8) + "".join(line(f"M{x} {y}l6 6M{x + 6} {y}l-6 6", INK, 2.4) for x, y in ((18, 16), (60, 24), (100, 14), (138, 16)))
    return c + shape("M112 34L142 30L146 56L116 60Z", "white", 2.6) + line("M121 39L137 51M136 37L122 53", ROSA, 3.6) + disc(150, 96, 7, "steel", 2.4)


def bolas_petanca():
    c = suelo(66, 74, 60, 8) + "".join(disc(x, y, r, "steel") + line(f"M{x - r * .8} {y + r * .2}Q{x} {y + r * .7} {x + r * .8} {y + r * .2}M{x - r * .6} {y + r * .55}Q{x} {y + r} {x + r * .6} {y + r * .55}", SOMBRA, 2) + brillo(f"M{x - r * .55} {y - r * .2}Q{x - r * .4} {y - r * .6} {x} {y - r * .65}", 3, 0.9) for x, y, r in ((30, 52, 18), (96, 54, 16), (64, 36, 17)))
    c += disc(62, 68, 7, "pink", 2.4) + tube("M112 72L130 44", MADERA, 3) + shape("M124 30L142 34L136 50L120 46Z", "yellow", 2.6)
    return c + line("M10 80L24 76M108 82L124 78", MADERA, 2.4, 0.7)


def mesa_domino():
    c = suelo(74, 104, 60, 8) + tube("M74 54V98", SOMBRA, 7) + shape("M50 96H98L106 104H42Z", "dark") + oval(74, 46, 66, 18, "wood") + oval(74, 42, 66, 18, "tea") + oval(74, 42, 54, 13, "green", 2.4)
    for x, y, a in ((44, 40, -8), (62, 36, 6), (80, 42, -4), (98, 38, 80), (62, 48, 12)):
        c += giro(rect(x - 9, y - 4.5, 18, 9, "white", 2, 1.8) + line(f"M{x} {y - 4}V{y + 4}", INK, 1.4) + line(f"M{x - 5} {y}l0.1 0M{x + 4} {y - 1.6}l0.1 0M{x + 6} {y + 1.6}l0.1 0", INK, 2.4), a, x, y)
    c += shape("M108 34V14H126V34Q117 39 108 34Z", "steel", 2.6) + oval(117, 14, 9, 3.4, "dark", 2) + tube("M126 18Q136 22 126 28", ACERO, 2.4)
    c += shape("M6 100V72H34V100M6 72L10 48H30L34 72Z", "rust", 2.8) + brillo("M26 34Q44 28 62 27", 2.4, 0.5)
    return c


FONDO = {
    "dispensador_turnos": (80, 126, 42, dispensador_turnos), "fila_sillas": (172, 98, 30, fila_sillas), "reloj_pie": (100, 160, 62, reloj_pie),
    "pila_carpetas": (126, 124, 36, pila_carpetas), "escalera_biblioteca": (108, 178, 72, escalera_biblioteca), "carrito_libros": (144, 118, 38, carrito_libros),
    "urna": (112, 122, 36, urna), "atril": (108, 130, 42, atril), "megafono_seta": (128, 128, 42, megafono_seta),
    "senal_confusa": (128, 178, 72, senal_confusa), "maletas": (128, 118, 34, maletas), "bici_rota": (152, 118, 36, bici_rota),
    "semaforo": (100, 178, 76, semaforo), "conos": (156, 104, 25, conos), "buzon": (104, 138, 42, buzon), "barrera": (182, 110, 34, barrera),
    "garita": (124, 184, 84, garita), "seta_farol": (110, 124, 48, seta_farol), "cairn": (114, 124, 44, cairn), "costillar": (180, 112, 42, costillar),
    "bocina": (122, 132, 52, bocina), "muneco_nieve": (118, 132, 42, muneco_nieve), "trineo": (166, 104, 32, trineo),
    "banderin_cumbre": (120, 158, 64, banderin_cumbre), "tarro_miel": (122, 122, 34, tarro_miel), "colmena_pie": (120, 138, 48, colmena_pie),
    "barco_papel": (152, 98, 38, barco_papel), "grulla_papel": (148, 114, 40, grulla_papel), "silla_dentista": (148, 134, 52, silla_dentista),
    "cepillo_gigante": (108, 170, 66, cepillo_gigante), "vaso_dentadura": (108, 122, 34, vaso_dentadura), "diapason": (120, 162, 60, diapason),
    "gong": (150, 138, 56, gong), "gramofono": (118, 134, 46, gramofono), "corona_flores": (120, 134, 42, corona_flores), "farol": (98, 174, 76, farol),
    "ataud_robot": (166, 108, 38, ataud_robot), "coche_prensado": (144, 120, 42, coche_prensado), "bidones": (142, 120, 40, bidones),
    "grua_iman": (156, 166, 80, grua_iman), "bobina_cable": (156, 122, 42, bobina_cable), "banco_trabajo": (172, 116, 40, banco_trabajo),
    "maquina_coser": (140, 128, 42, maquina_coser), "palet": (156, 120, 46, palet), "carretilla": (122, 134, 46, carretilla),
    "balanza": (154, 134, 46, balanza), "caja_fuerte": (124, 120, 38, caja_fuerte), "carrito_compra": (130, 122, 38, carrito_compra),
    "cesta_fruta": (126, 112, 32, cesta_fruta), "tanque_probeta": (118, 172, 70, tanque_probeta), "torre_servidores": (100, 152, 60, torre_servidores),
    "enchufe_gigante": (134, 132, 44, enchufe_gigante), "barricada": (170, 112, 36, barricada), "bolas_petanca": (146, 84, 20, bolas_petanca),
    "mesa_domino": (146, 112, 36, mesa_domino),
}
ARRIBA = {
    "senal_confusa": 12, "semaforo": 10, "garita": 8, "bocina": 20, "tarro_miel": 14, "barco_papel": 13, "silla_dentista": 18, "cepillo_gigante": 24,
    "vaso_dentadura": 14, "gramofono": 18, "farol": 10, "carretilla": 10, "torre_servidores": 8, "maquina_coser": 9, "bici_rota": 2,
}

if __name__ == "__main__":
    o.OBJETOS.update(FONDO)
    o.ARRIBA.update(ARRIBA)
    for objeto in sys.argv[1:] or FONDO:
        (OUT / f"{objeto}.svg").write_text(o.montar(objeto), encoding="utf-8")
    print(len(sys.argv[1:] or FONDO), "objetos de fondo")
