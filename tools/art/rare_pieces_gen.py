"""Dibuja las piezas raras del suelo (rara_r0N.svg) y las únicas de los jefes (rara_b0N.svg)
en art/shared/props/ (ADR 0085 y 0111).

Uso: python tools/art/rare_pieces_gen.py
Dibujo propio en SVG con formas y degradados, sin filtros ni texto, para importarlo en Godot.
"""

from pathlib import Path

OUT = Path(__file__).resolve().parents[2] / "art" / "shared" / "props"
INK = "#1B0E2A"
SHINE = "#FFFFFF"

GRADIENTS = {
    "steel": ("#C9D3EA", "#8894B5", "#4C5476"),
    "dark": ("#5A5670", "#35304A", "#1E1830"),
    "yellow": ("#FFEE7A", "#FFD400", "#B87A00"),
    "orange": ("#FFA75A", "#FF6A00", "#A83A10"),
    "rust": ("#D8734A", "#A8482A", "#5F2418"),
    "blue": ("#5CC4F2", "#0A7FC2", "#064873"),
    "pink": ("#FF86C4", "#FF1F8F", "#A00B58"),
    "bone": ("#FFF8E6", "#F6E7C8", "#BFA27C"),
    "skin": ("#FFE3C8", "#EBBE98", "#B07F62"),
    "green": ("#7FE3AC", "#2FBF71", "#17703F"),
    "purple": ("#A866E0", "#6A2BA8", "#3A1463"),
}


def defs() -> str:
    parts = []
    for name, (light, mid, dark) in GRADIENTS.items():
        parts.append(
            f'<linearGradient id="{name}" x1="0" y1="0" x2="0.35" y2="1">'
            f'<stop offset="0" stop-color="{light}"/><stop offset="0.45" stop-color="{mid}"/>'
            f'<stop offset="1" stop-color="{dark}"/></linearGradient>'
        )
    parts.append(
        '<radialGradient id="aura" cx="0.5" cy="0.5" r="0.5">'
        '<stop offset="0" stop-color="#FFE14A" stop-opacity="0.75"/>'
        '<stop offset="0.55" stop-color="#FFE14A" stop-opacity="0.28"/>'
        '<stop offset="1" stop-color="#FFE14A" stop-opacity="0"/></radialGradient>'
    )
    return f"<defs>{''.join(parts)}</defs>"


def shape(d: str, fill: str, width: float = 3.2) -> str:
    paint = f"url(#{fill})" if fill in GRADIENTS else fill
    return f'<path d="{d}" fill="{paint}" stroke="{INK}" stroke-width="{width}" stroke-linejoin="round"/>'


def disc(x: float, y: float, r: float, fill: str, width: float = 3.0) -> str:
    paint = f"url(#{fill})" if fill in GRADIENTS else fill
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{paint}" stroke="{INK}" stroke-width="{width}"/>'


def line(d: str, color: str, width: float, opacity: float = 1.0) -> str:
    return (
        f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" opacity="{opacity}" '
        'stroke-linecap="round" stroke-linejoin="round"/>'
    )


def tube(d: str, color: str, width: float) -> str:
    """Trazo con contorno y brillo: cables, cadenas y muelles."""
    return line(d, INK, width + 5) + line(d, color, width) + line(d, SHINE, width * 0.25, 0.55)


def bolt(x: float, y: float, r: float = 3.6) -> str:
    return disc(x, y, r, "steel", 1.8) + line(f"M{x - r * 0.5} {y + r * 0.4}L{x + r * 0.5} {y - r * 0.4}", INK, 1.4)


def cables(x: float, y: float, way: int) -> str:
    """Los tres cables del arrancón, hacia un lado."""
    out = ""
    for color, dy, reach in (("#00E5FF", -9, 17), ("#FF1F8F", 1, 21), ("#FFD400", 11, 15)):
        out += tube(f"M{x} {y + dy * 0.4}Q{x + way * reach * 0.6} {y + dy * 0.3} {x + way * reach} {y + dy}", color, 2.6)
        out += line(f"M{x + way * reach} {y + dy}l{way * 4} 1.5", "#FF9A3C", 2.2)
    return out


def sparkle(x: float, y: float, r: float) -> str:
    k = r * 0.22
    return (
        f'<path d="M{x} {y - r}L{x + k} {y - k}L{x + r} {y}L{x + k} {y + k}L{x} {y + r}'
        f'L{x - k} {y + k}L{x - r} {y}L{x - k} {y - k}Z" fill="#FFF8D0"/>'
    )


def hook() -> str:
    """r01, Gancho de Grúa Despechada."""
    body = cables(28, 78, -1)
    body += shape("M26 66L58 56L66 82L32 94Q22 88 26 66Z", "yellow")
    for x in (34, 44, 54):
        body += f'<path d="M{x} {94 - (x - 32) * 0.36}l5 -2l4 -30l-5 1.6Z" fill="{INK}" opacity="0.85"/>'
    body += disc(66, 67, 14, "steel") + disc(66, 67, 6, "dark", 2.4)
    body += tube("M74 60Q84 52 92 56", "#8894B5", 6)
    body += shape("M88 46L104 42L108 58L92 62Z", "rust")
    hooked = "M100 52Q124 54 124 78Q122 100 101 99Q84 97 84 82"
    body += line(hooked, INK, 17) + line(hooked, "#7C87A8", 10.5) + line("M103 51Q121 56 120 78Q117 94 101 95", "#E4EAF8", 2.6, 0.9)
    body += shape("M76 86L84 70L93 85Z", "steel", 2.8)
    # Corazón roto: la grúa sigue despechada.
    body += shape("M47 70Q41 62 37 69Q35 76 46 84Q58 74 55 67Q51 62 47 70Z", "pink", 2.4)
    body += line("M47 70L44 75L49 77L46 83", INK, 2)
    return body


def fist() -> str:
    """r02, Puño que Vuelve Tarde."""
    body = line("M8 56H26M4 70H22M10 84H26", "#F6E7C8", 3.4, 0.8)
    body += shape("M30 56L62 50L64 92L30 88Q24 72 30 56Z", "blue")
    body += shape("M22 60L32 57L33 87L23 83Q18 72 22 60Z", "orange", 2.8)
    body += shape("M56 46L70 44L73 97L58 95Z", "yellow")
    body += bolt(64, 54) + bolt(66, 87)
    body += shape("M70 48Q88 36 110 42Q124 48 123 72Q122 94 106 98Q84 102 72 94Z", "steel")
    for y in (55, 68, 81):
        body += line(f"M96 {y}Q108 {y - 3} 121 {y + 1}", INK, 2.6)
    body += shape("M78 66Q92 58 104 66Q108 75 100 80Q88 84 78 80Z", "steel", 2.8)
    body += line("M84 50Q98 42 110 48", SHINE, 3, 0.75)
    body += disc(46, 71, 10, "bone", 2.6) + line("M46 71V64.5M46 71L51 74", INK, 2.2)
    body += tube("M108 40Q112 28 102 24", "#FF1F8F", 2.4) + disc(101, 23, 4, "pink", 2.2)
    return body


def spring() -> str:
    """r03, Muelle de Colchón Viudo."""
    body = cables(70, 16, 1)
    body += shape("M48 14L84 12L88 30L46 32Z", "purple") + bolt(56, 23) + bolt(78, 21)
    coils = [(46, 90, 38), (44, 92, 50), (46, 90, 62), (44, 92, 74), (46, 90, 86)]
    for left, right, y in coils:
        body += line(f"M{right - 6} {y - 7}Q{(left + right) / 2} {y - 12} {left + 6} {y - 1}", "#3A3F5E", 5)
    for left, right, y in coils:
        body += tube(f"M{left} {y - 3}Q{(left + right) / 2} {y + 9} {right} {y - 6}", "#AEB9D6", 5)
    body += shape("M28 90Q30 84 42 86L104 84Q114 86 114 94L112 104Q70 114 30 106Z", "bone")
    for x in (40, 54, 68, 82, 96):
        body += line(f"M{x} 88L{x - 1} 107", "#0A7FC2", 3, 0.65)
    # Lazo de luto.
    body += shape("M70 97L57 90L57 104ZM70 97L83 90L83 104Z", "dark", 2.4) + disc(70, 97, 4, "dark", 2.2)
    return body


def skate() -> str:
    """r04, Patín sin Freno ni Remordimiento."""
    body = line("M4 92H18M2 104H20M8 80H18", "#F6E7C8", 3.4, 0.8)
    body += cables(44, 14, -1)
    body += shape("M38 12L74 8L76 24L40 28Z", "orange")
    body += shape("M38 26L77 22L80 50Q98 54 114 64Q122 74 116 84L36 86Q32 60 38 26Z", "pink")
    body += shape("M35 74Q76 78 118 73Q122 80 116 88L36 89Z", "bone", 2.8)
    body += shape("M84 52Q104 54 115 66Q110 72 96 72Q86 66 84 52Z", "bone", 2.6)
    for y in (32, 41, 50):
        body += line(f"M60 {y + 3}L82 {y - 2}", INK, 5.4) + line(f"M60 {y + 3}L82 {y - 2}", "#FFF8E6", 2.6)
    body += shape("M46 36L58 48L50 50L57 64L40 50L48 47Z", "yellow", 2.4)
    body += shape("M38 88H114L108 96H44Z", "steel", 2.8)
    for x in (48, 66, 88, 106):
        body += disc(x, 101, 9, "blue") + disc(x, 101, 3.4, "yellow", 1.8)
    return body


def megaphone() -> str:
    """r05, Cabeza de Megafonía."""
    body = cables(48, 100, -1)
    body += shape("M44 88L70 86L72 108Q56 114 42 106Z", "dark")
    body += shape("M34 40Q50 26 72 34L76 84Q56 98 36 86Q28 62 34 40Z", "steel")
    body += line("M40 44Q50 34 64 37", SHINE, 3, 0.75)
    body += disc(47, 56, 8.5, "dark", 2.6) + disc(47, 56, 4, "#00E5FF", 1.4) + disc(64, 54, 6, "dark", 2.6) + disc(64, 54, 2.6, "#FF1F8F", 1.2)
    body += line("M37 45L55 48M59 47L70 43", INK, 3.6)
    body += shape("M66 62L112 34Q126 60 116 98L68 80Z", "orange")
    body += '<ellipse cx="115" cy="66" rx="12" ry="33" fill="url(#rust)" stroke="#1B0E2A" stroke-width="3.2"/>'
    body += '<ellipse cx="116" cy="66" rx="7" ry="23" fill="#2A0F1C"/>' + disc(114, 66, 6, "yellow", 2.4)
    body += line("M76 62L106 44", SHINE, 3, 0.6)
    body += tube("M50 32Q44 18 52 12", "#8894B5", 2.6) + disc(53, 11, 4.6, "pink", 2.4)
    body += line("M131 52Q136 66 131 80", "#FFF8E6", 3.4, 0.9)
    return body


def mannequin() -> str:
    """r06, Cabeza de Maniquí."""
    body = shape("M56 84L86 84L90 106Q72 114 52 106Z", "skin")
    body += shape("M50 101Q71 109 92 101L94 110Q71 119 48 110Z", "steel", 2.8)
    body += shape("M42 48Q42 14 72 14Q102 14 101 50Q100 78 74 94Q46 80 42 48Z", "skin")
    body += f'<path d="M88 22Q99 32 98 52Q96 74 75 91Q92 62 88 22Z" fill="#8A5A4C" opacity="0.45"/>'
    # Sin ojos: solo las cuencas lisas.
    body += line("M52 50Q59 45 66 50M78 50Q85 45 92 50", "#A87258", 3)
    body += line("M72 50L69 64L75 66", "#A87258", 2.8)
    body += shape("M64 75Q68 72 72 74Q76 72 81 75Q73 82 64 75Z", "pink", 1.8)
    body += line("M52 32Q58 21 70 20", SHINE, 3.6, 0.8)
    body += line("M90 20L84 31L91 37L86 45", INK, 2.6)
    # Peluca que se ha ido resbalando.
    body += shape("M36 40Q34 6 72 5Q100 4 106 28Q92 18 78 22Q58 22 50 34Q48 54 38 62Q28 54 36 40Z", "purple")
    body += line("M44 38Q46 16 72 11M54 26Q66 14 88 14", "#C99AF2", 2.6, 0.8)
    body += tube("M96 58Q108 62 106 74", "#FFD400", 1.8) + shape("M99 73L113 71L115 84L101 87Z", "bone", 2.2)
    body += line("M103 77L111 76M104 81L110 80", "#FF1F8F", 1.8)
    return body


def baton() -> str:
    """b01, Bastón de Mando Vitalicio."""
    body = tube("M26 100L96 34", "#C98A52", 8) + line("M34 89L46 78M58 67L70 56", "#FFD400", 8)
    body += disc(103, 27, 13, "yellow") + shape("M92 20L90 5L98 12L104 2L109 12L118 7L114 21Z", "yellow", 2.8) + disc(104, 28, 5, "pink", 2)
    body += cables(20, 74, -1) + shape("M20 66L50 54L60 76L34 90Q18 84 20 66Z", "steel") + bolt(32, 72)
    body += shape("M50 54Q66 42 82 50Q92 58 84 72Q74 86 60 78Z", "steel")
    for x, y in ((64, 49), (72, 54), (79, 60)):
        body += line(f"M{x} {y}Q{x + 8} {y + 5} {x + 6} {y + 13}", INK, 2.6)
    return body + shape("M92 60L118 54L122 78L96 84Z", "bone", 2.6) + line("M98 66L114 62M99 73L112 70", "#6A2BA8", 2.6) + line("M54 58Q64 50 74 52", SHINE, 2.6, 0.7)


def majority_hat() -> str:
    """b02, Sombrero de Mayoría Absoluta."""
    body = cables(64, 100, 1) + shape("M52 78H88L86 104Q70 112 54 104Z", "bone") + line("M60 88Q70 94 80 88", INK, 2.6)
    body += disc(61, 82, 4.4, "yellow", 2) + disc(78, 82, 5.4, "yellow", 2) + disc(61, 82, 1.6, INK, 0) + disc(78, 82, 2, INK, 0)
    body += shape("M14 70Q16 22 70 18Q124 22 126 70Q98 82 70 80Q42 82 14 70Z", "pink") + shape("M18 71Q44 80 70 78Q98 80 122 71L112 80Q70 92 28 80Z", "bone", 2.6)
    for x, y, r in ((36, 48, 8), (104, 46, 9), (90, 28, 5), (50, 28, 5)):
        body += disc(x, y, r, "yellow", 2.4)
    # La papeleta entra sola: siempre sale que sí.
    body += shape("M50 44H90V50H50Z", "dark", 2.6) + shape("M58 46L60 8L84 10L82 46Z", "bone", 2.6) + line("M64 26L70 33L79 18", "#2FBF71", 5)
    return body + line("M24 54Q30 34 48 28", SHINE, 3.4, 0.6)


def folded_leg() -> str:
    """b03, Pierna del Octavo Pliegue."""
    body = cables(62, 14, -1)
    folds = [(44, 12, 96, 24), (96, 24, 46, 40), (46, 40, 98, 54), (98, 54, 48, 70), (48, 70, 94, 84)]
    for index, (x0, y0, x1, y1) in enumerate(folds):
        body += shape(f"M{x0} {y0}L{x1} {y1}L{x1} {y1 + 15}L{x0} {y0 + 15}Z", "bone" if index % 2 == 0 else "purple", 2.8)
    body += shape("M50 88L96 84L122 100L118 108H48Z", "bone") + shape("M96 84L122 100L88 100Z", "purple", 2.4) + line("M54 100H86", "#BFA27C", 2.4)
    for y in (27, 58):
        body += f'<path d="M54 {y - 4}L88 {y + 4}" stroke="#0A7FC2" stroke-width="2" stroke-dasharray="5 4"/>'
    return body + shape("M56 72L66 68L70 78L60 81Z", "pink", 2) + line("M50 17L82 24", SHINE, 2.6, 0.8)


def seizing_hand() -> str:
    """b04, Mano Embargadora."""
    body = cables(24, 80, -1) + shape("M20 64L52 56L56 90L24 96Q14 80 20 64Z", "green") + shape("M46 52L60 50L66 94L52 96Z", "yellow") + bolt(54, 60) + bolt(58, 86)
    body += shape("M60 54Q82 44 92 56L94 86Q82 98 64 92Z", "green")
    for d in ("M84 50Q102 34 116 44L112 54Q102 48 94 60Z", "M90 62Q112 54 124 66L118 75Q108 68 94 74Z", "M90 76Q108 76 116 90L107 96Q100 86 88 88Z"):
        body += shape(d, "green", 2.8)
    body += shape("M66 56Q64 34 80 30L88 38Q78 44 82 58Z", "green", 2.8)
    for x, y in ((112, 45), (119, 67), (109, 90)):
        body += shape(f"M{x} {y}L{x + 12} {y + 3}L{x + 2} {y + 9}Z", "bone", 2)
    body += disc(104, 26, 11, "yellow") + line("M104 20V32M100 23H108M100 29H108", INK, 2.4)
    # El precinto del embargo.
    return body + shape("M62 64L90 60L92 78L66 82Z", "pink", 2.6) + line("M68 70L86 67M70 76L84 74", "#FFF8E6", 2.8) + line("M68 54Q76 50 84 52", SHINE, 2.6, 0.7)


def last_word() -> str:
    """b05, Cabeza de la Última Palabra."""
    body = cables(50, 104, -1) + shape("M50 86H78L80 106Q64 114 48 106Z", "dark") + shape("M30 50Q30 16 64 14Q98 16 98 50Q98 88 64 92Q30 88 30 50Z", "blue")
    body += line("M40 40Q46 24 62 22", SHINE, 3.6, 0.8) + disc(50, 46, 7.5, "bone", 2.6) + disc(50, 46, 3, INK, 0) + line("M70 47Q77 41 84 47", INK, 3.6) + line("M42 34L56 38M70 36L86 32", INK, 4)
    body += shape("M44 62Q64 56 86 62Q84 84 65 84Q46 84 44 62Z", "#2A0F1C", 3) + shape("M48 63Q64 59 82 63L80 68H50Z", "bone", 1.8) + shape("M56 80Q64 70 76 79Q66 86 56 80Z", "pink", 1.8)
    body += disc(29, 52, 7, "steel", 2.8) + disc(99, 52, 7, "steel", 2.8)
    # La última palabra es un punto.
    body += shape("M96 6H128Q134 6 134 13V28Q134 35 126 35H112L100 44L102 34Q92 34 92 27V13Q92 6 96 6Z", "bone", 2.8) + disc(113, 21, 5, "pink", 2)
    return body


def cart_wheel() -> str:
    """b06, Rueda Buena del Carrito Alfa."""
    body = line("M6 74H22M2 88H20M8 102H24", "#F6E7C8", 3.4, 0.8) + cables(62, 14, -1)
    body += shape("M56 12L88 8L90 26L58 30Z", "orange") + bolt(66, 20) + bolt(81, 18) + shape("M58 30L90 26L104 76L90 82L80 50L68 52L62 86L48 82Z", "steel") + line("M64 36L56 74", SHINE, 2.8, 0.7)
    body += disc(76, 80, 30, "dark") + disc(76, 80, 20, "yellow", 2.8) + disc(76, 80, 8, "steel", 2.6)
    for d in ("M76 72V61M76 88V99M68 80H57M84 80H95", "M70 74L63 67M82 86L89 93M82 74L89 67M70 86L63 93"):
        body += line(d, INK, 2.8)
    body += line("M52 66Q58 56 70 53", SHINE, 3.2, 0.7) + tube("M90 14Q108 12 108 26", "#FF1F8F", 2.6)
    return body + shape("M100 26L116 24L118 40L108 46L99 40Z", "bone", 2.4) + line("M105 32H112M108 32V39", INK, 2.4)


PIECES = {
    "r01": hook, "r02": fist, "r03": spring, "r04": skate, "r05": megaphone, "r06": mannequin,
    "b01": baton, "b02": majority_hat, "b03": folded_leg, "b04": seizing_hand, "b05": last_word, "b06": cart_wheel,
}


def build(piece: str) -> str:
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="280" height="248" viewBox="0 0 140 124">'
        f'{defs()}<ellipse cx="70" cy="66" rx="70" ry="58" fill="url(#aura)"/>'
        f'<ellipse cx="76" cy="110" rx="50" ry="9" fill="{INK}" opacity="0.45"/>'
        f"{PIECES[piece]()}{sparkle(20, 28, 8)}{sparkle(126, 22, 6)}{sparkle(128, 108, 5)}</svg>\n"
    )


if __name__ == "__main__":
    for name in PIECES:
        (OUT / f"rara_{name}.svg").write_text(build(name), encoding="utf-8")
        print(f"rara_{name}.svg")
