#!/usr/bin/env python3
"""Motor de figuras del estilo del protagonista: volúmenes sencillos que giran y salen en SVG.

Una figura se describe una sola vez, en unidades de la hoja de diseño (unos 1100 de alto,
origen entre los pies, `h` hacia arriba, `z` hacia quien mira), y cada vista la gira. Así la
nuca, el perfil y las diagonales salen del mismo dibujo. Trazo, colores, manos y ojos son los
de `protagonist_gen.py`. Lo usa `progenitores_gen.py`."""
import math

from protagonist_gen import CREAM, CYAN, INK, NAVY, WHITE, cr, hand, mixh, tuft

ESCALA = 0.485
ANCHO, ALTO, PIES = 512, 560, 520
## Cuánto baja en pantalla lo que está más cerca: la cámara mira desde arriba.
CAIDA = 0.16
GIROS = {"": 0.0, "_se": 32.0, "_e": 64.0, "_ne": 142.0, "_n": 180.0}


def talla(h):
    """Piernas cortas y cabeza grande, como el protagonista: se encoge de la cintura abajo."""
    return h * 0.76 if h < 450.0 else h - 108.0


def elipse(x, h, rx, rh, giro=0.0, n=18):
    r = math.radians(giro)
    puntos = []
    for i in range(n):
        a = i * math.tau / n
        u, v = rx * math.cos(a), rh * math.sin(a)
        puntos.append((x + u * math.cos(r) - v * math.sin(r), h + u * math.sin(r) + v * math.cos(r)))
    return puntos


def curva(puntos, anchos, n=5):
    """Pasa una curva suave por los puntos 3D; devuelve puntos y anchos para `tramo`."""
    q, a = [], []
    for i in range(len(puntos) - 1):
        cerca = [puntos[max(i - 1, 0)], puntos[i], puntos[i + 1], puntos[min(i + 2, len(puntos) - 1)]]
        for s in range(n):
            t = s / n
            q.append(tuple(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3) for p0, p1, p2, p3 in zip(*cerca)))
            a.append(anchos[i] + (anchos[i + 1] - anchos[i]) * t)
    return q + [puntos[-1]], a + [anchos[-1]]


def envolvente(puntos):
    puntos = sorted(set(puntos))
    if len(puntos) < 3:
        return puntos

    def media(lista):
        salida = []
        for p in lista:
            while len(salida) > 1 and (
                (salida[-1][0] - salida[-2][0]) * (p[1] - salida[-2][1])
                - (salida[-1][1] - salida[-2][1]) * (p[0] - salida[-2][0])
            ) <= 0:
                salida.pop()
            salida.append(p)
        return salida[:-1]

    return media(puntos) + media(puntos[::-1])


class Lienzo:
    def __init__(self, giro):
        self.a = math.radians(giro)
        self.capas = []
        self.detras = math.cos(self.a) < -0.1

    def girar(self, x, z):
        c, s = math.cos(self.a), math.sin(self.a)
        return x * c + z * s, z * c - x * s

    def p(self, x, h, z=0.0):
        """Punto del cuerpo a unidades de pantalla (x, y hacia abajo) sin escalar."""
        u, w = self.girar(x, z)
        return (u, CAIDA * w - talla(h))

    def fondo(self, x, z):
        return self.girar(x, z)[1]

    def capa(self, fondo):
        formas = []
        self.capas.append((fondo, len(self.capas), formas))
        return formas

    # Volúmenes -----------------------------------------------------------------
    def torneado(self, perfil, color, borde=6, x=0.0, z=0.0, hondo=1.0, mitades=None, sesgo=0.0, alfa=1.0):
        return Torneado(self, perfil, color, borde, x, z, hondo, mitades, sesgo, alfa)

    def casco(self, puntos, color, borde=6, sesgo=0.0, fondo=None):
        """Volumen convexo: el contorno de sus puntos."""
        if fondo is None:
            fondo = sum(self.fondo(q[0], q[2]) for q in puntos) / len(puntos)
        capa = self.capa(fondo + sesgo)
        capa.append(forma(envolvente([self.p(*q) for q in puntos]), color, borde))
        return capa

    def caras(self, caras, sesgo=0.0, fondo=0.0):
        """Caras planas [(puntos3d, color, detalles)]: solo se ven las que miran a cámara."""
        capa = self.capa(fondo + sesgo)
        for puntos, color, detalles in caras:
            plano = [self.p(*q) for q in puntos]
            area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(plano, plano[1:] + plano[:1]))
            if area < 300.0:
                continue
            capa.append(forma(plano, color, 6))
            for tipo, pts, c, g in detalles:
                q = [self.p(*r) for r in pts]
                capa.append(linea(q, c, g) if tipo == "linea" else forma(q, c, g))
        return capa

    def cartel(self, x, h, z, formas, ancho=1.0, sesgo=0.0):
        """Dibujo plano pegado a un punto; `ancho` lo estrecha si es una lámina."""
        u, y = self.p(x, h, z)
        capa = self.capa(self.fondo(x, z) + sesgo)
        for f in formas:
            q = dict(f)
            q["q"] = [(u + a * ancho, y + b) for a, b in f["q"]]
            capa.append(q)
        return capa

    def union(self, poligonos, color, borde=6, fondo=0.0, alfa=1.0):
        """Varios polígonos con un solo contorno."""
        capa = self.capa(fondo)
        ys = [y for q in poligonos for _, y in q]
        for q in poligonos:
            capa.append(forma(q, INK, borde, alfa=alfa))
        for q in poligonos:
            f = forma(q, color, 0, alfa=alfa)
            f["y"] = (min(ys), max(ys))
            capa.append(f)
        return capa

    def tramo(self, puntos, anchos, color, borde=6, sesgo=0.0, fondo=None):
        """Miembro que pasa por puntos 3D, con su ancho en cada uno."""
        q = [self.p(*r) for r in puntos]
        trozos = []
        for i in range(len(q) - 1):
            (ax, ay), (bx, by) = q[i], q[i + 1]
            largo = math.hypot(bx - ax, by - ay) or 1.0
            nx, ny = -(by - ay) / largo, (bx - ax) / largo
            a, b = anchos[i], anchos[i + 1]
            trozos.append([(ax + nx * a, ay + ny * a), (bx + nx * b, by + ny * b), (bx - nx * b, by - ny * b), (ax - nx * a, ay - ny * a)])
            if i:
                trozos.append([(ax + a * math.cos(t * math.tau / 10), ay + a * math.sin(t * math.tau / 10)) for t in range(10)])
        if fondo is None:
            fondo = sum(self.fondo(r[0], r[2]) for r in puntos) / len(puntos)
        return self.union(trozos, color, borde, fondo + sesgo)

    def puas(self, puas, color, borde=6, fondo=0.0, alfa=1.0):
        """Mechones: [(base3d, punta3d, ancho)] con un solo contorno."""
        q = []
        for base, punta, ancho in puas:
            (ax, ay), (bx, by) = self.p(*base), self.p(*punta)
            largo = math.hypot(bx - ax, by - ay) or 1.0
            nx, ny = -(by - ay) / largo * ancho, (bx - ax) / largo * ancho
            q.append([(ax + nx, ay + ny), (bx, by), (ax - nx, ay - ny)])
        return self.union(q, color, borde, fondo, alfa)

    # Salida ----------------------------------------------------------------------
    def escala(self):
        """La mayor que cabe en el lienzo sin pasar de `ESCALA`."""
        k = ESCALA
        for f in (f for capa in self.capas for f in capa[2]):
            g = f["w"] / 2 if "line" in f else f["o"]
            for a, b in f["q"]:
                k = min(k, (ANCHO / 2 - 4) / max(abs(a) + g, 1.0), (PIES - 4) / max(g - b, 1.0))
        return k

    def alto(self):
        """De los pies a lo más alto del dibujo, sin escalar."""
        return max((f["w"] / 2 if "line" in f else f["o"]) - b for capa in self.capas for f in capa[2] for _, b in f["q"])

    def svg(self, nota, k=ESCALA):
        formas = [f for _, _, capa in sorted(self.capas, key=lambda c: (c[0], c[1])) for f in capa]
        defs, cuerpo, grados = [], [], {}
        for f in formas:
            q = [(ANCHO / 2 + a * k, PIES + b * k) for a, b in f["q"]]
            puntos = " ".join("%g,%g" % (round(a, 1), round(b, 1)) for a, b in q)
            if "line" in f:
                cuerpo.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="%g" stroke-linejoin="round" stroke-linecap="round"/>' % (puntos, f["line"], round(f["w"] * k, 1)))
                continue
            color = f["fill"]
            if f.get("grad"):
                y0, y1 = f.get("y") or (min(b for _, b in f["q"]), max(b for _, b in f["q"]))
                clave = (f["grad"], round(PIES + y0 * k), round(PIES + y1 * k))
                if clave not in grados:
                    grados[clave] = "g%d" % len(grados)
                    defs.append('<linearGradient id="%s" gradientUnits="userSpaceOnUse" x1="0" y1="%d" x2="0" y2="%d"><stop offset="0" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>' % (grados[clave], clave[1], clave[2], *clave[0]))
                color = "url(#%s)" % grados[clave]
            extra = ' stroke="%s" stroke-width="%g" stroke-linejoin="round"' % (f.get("tinta", INK), round(f["o"] * 2 * k, 1)) if f["o"] else ""
            if f["alpha"] != 1.0:
                extra += ' opacity="%g"' % f["alpha"]
            cuerpo.append('<polygon points="%s" fill="%s"%s/>' % (puntos, color, extra))
        return '<!-- %s -->\n<svg xmlns="http://www.w3.org/2000/svg" width="256" height="280" viewBox="0 0 512 560">\n<defs>%s</defs>\n%s\n</svg>\n' % (nota, "".join(defs), "\n".join(cuerpo))


def forma(q, color, borde=5, alfa=1.0, tinta=INK):
    grad = color if isinstance(color, tuple) else None
    return dict(q=q, fill=color, o=borde, grad=grad, alpha=alfa, tinta=tinta)


def linea(q, color, grosor):
    return dict(q=q, line=color, w=grosor)


class Torneado:
    """Volumen de revolución. Los detalles se pegan a su piel y giran con él."""

    def __init__(self, v, perfil, color, borde, x, z, hondo, mitades, sesgo, alfa):
        self.v, self.perfil, self.x, self.z = v, sorted(perfil, reverse=True), x, z
        self.e = math.sqrt(math.cos(v.a) ** 2 + (hondo * math.sin(v.a)) ** 2)
        self.capa = v.capa(v.fondo(x, z) + sesgo)
        self.u, w = v.girar(x, z)
        self.y = CAIDA * w
        hs = [h for h, _ in self.perfil]
        der = [(self.u + self.e * a, self.y - talla(h)) for h, a in self.perfil]
        izq = [(self.u - self.e * a, self.y - talla(h)) for h, a in self.perfil]
        self.capa.append(forma(izq + der[::-1], color if mitades is None else mitades[0], borde, alfa))
        if mitades is not None:
            lado = self._lado(0.0, math.pi)
            if lado is not None:
                g = forma(lado, mitades[1], 0, alfa)
                g["y"] = (self.y - talla(hs[0]), self.y - talla(hs[-1]))
                self.capa.append(g)
            if abs(math.sin(v.a)) < 0.9:
                corte = [self.punto(0.0, h, v.detras) for h in hs]
                self.capa.append(linea(corte, INK, 7))
            self.capa.append(dict(forma(izq + der[::-1], "none", borde), fill="none"))

    def _lado(self, a0, a1):
        """Trozo visible de la piel entre dos ángulos del cuerpo."""
        a = self.v.a
        izq, der = -math.pi / 2, math.pi / 2
        for vuelta in (-math.tau, 0.0, math.tau):
            d, f = max(izq, a0 + a + vuelta), min(der, a1 + a + vuelta)
            if f - d > 0.05:
                s0, s1 = math.sin(d) * self.e, math.sin(f) * self.e
                return [(self.u + s0 * w, self.y - talla(h)) for h, w in self.perfil] + [(self.u + s1 * w, self.y - talla(h)) for h, w in self.perfil[::-1]]
        return None

    def ancho(self, h):
        p = self.perfil
        if h >= p[0][0]:
            return p[0][1]
        for (h1, w1), (h0, w0) in zip(p, p[1:]):
            if h >= h0:
                return w0 + (w1 - w0) * (h - h0) / ((h1 - h0) or 1.0)
        return p[-1][1]

    def _angulo(self, x, h, nuca):
        w = max(self.ancho(h), 1.0)
        ang = math.asin(max(-1.0, min(1.0, x / w)))
        if nuca:
            ang = math.pi - ang
        a = ang + self.v.a
        return w, math.atan2(math.sin(a), math.cos(a))

    def punto(self, x, h, nuca=False):
        w, a = self._angulo(x, h, nuca)
        a = max(-math.pi / 2, min(math.pi / 2, a))
        return (self.u + self.e * w * math.sin(a), self.y - talla(h))

    def _visible(self, puntos, nuca):
        dentro = [abs(self._angulo(x, h, nuca)[1]) < math.pi / 2 for x, h in puntos]
        return sum(dentro) >= len(dentro) * 0.3

    def pega(self, puntos, color, borde=0, suave=False, nuca=False, alfa=1.0):
        if self._visible(puntos, nuca):
            q = cr(puntos) if suave else puntos
            self.capa.append(forma([self.punto(x, h, nuca) for x, h in q], color, borde, alfa))
        return self

    def raya(self, puntos, color, grosor, nuca=False):
        vistos = [(x, h) for x, h in puntos if abs(self._angulo(x, h, nuca)[1]) < math.pi / 2]
        if len(vistos) > 1:
            self.capa.append(linea([self.punto(x, h, nuca) for x, h in vistos], color, grosor))
        return self

    # Rasgos de la familia ----------------------------------------------------------
    def ojo(self, x, h, r=1.0, ceja=1, mira=4, iris=INK, blanco=WHITE):
        """El ojo vivo del protagonista, con su ceja de mal genio."""
        self.pega(elipse(x, h, 32 * r, 25 * r, -8), INK)
        self.pega(elipse(x, h - 1, 23 * r, 17 * r, -8), blanco)
        self.pega(elipse(x + mira, h - 2, 11 * r, 13 * r), iris)
        self.pega(elipse(x + mira - 3, h + 3, 4 * r, 4 * r), WHITE)
        if ceja:
            s = ceja
            self.pega([(x - 62 * s * r, h + 38 * r), (x - 5 * s * r, h + 36 * r), (x + 48 * s * r, h + 14 * r), (x + 46 * s * r, h - 2 * r), (x - 12 * s * r, h + 16 * r), (x - 56 * s * r, h + 20 * r)], INK)
        return self

    def optica(self, x, h, r=1.0, luz=CYAN, fondo="#0b6a9c"):
        """El ojo mecánico que brilla."""
        self.pega(elipse(x, h, 62 * r, 58 * r), luz, alfa=0.22)
        self.pega(elipse(x, h, 46 * r, 42 * r), NAVY, 4)
        self.pega(elipse(x, h, 34 * r, 31 * r), fondo)
        self.pega(elipse(x, h, 25 * r, 23 * r), luz)
        self.pega(elipse(x, h, 11 * r, 10 * r), WHITE)
        return self


def mano(v, x, h, z, lado=1, giro=0.0, tam=1.0, piel=None, unas=CREAM, sesgo=0.0):
    """La manaza con garras del protagonista, con otra piel si hace falta."""
    formas = []
    for f in hand(0, 0, lado, giro):
        g = dict(f)
        g["q"] = [(a * tam, b * tam) for a, b in f["q"]]
        g["o"] = f["o"]
        if piel is not None:
            tono = {CREAM: unas, NAVY: mixh(piel, INK, 0.35)}.get(f["fill"], piel)
            if f["o"] == 0:
                tono = mixh(piel, WHITE, 0.45)
            g["fill"] = tono
            g["grad"] = (mixh(piel, WHITE, 0.18), mixh(piel, INK, 0.3)) if f["grad"] else None
        elif f["fill"] == CREAM:
            g["fill"] = unas
        formas.append(g)
    return v.cartel(x, h, z, formas, sesgo=sesgo)


def fleco(ancho, alto, claro, oscuro, n=6):
    """Fleco de pelo o tela rota, centrado, para colgarlo con `cartel`."""
    f = tuft(-ancho / 2, 0, ancho, alto, claro, oscuro, n)
    return f
