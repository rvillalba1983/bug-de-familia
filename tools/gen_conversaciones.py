# -*- coding: utf-8 -*-
"""Genera las conversaciones de P-42 en data/conversation/live_<especie>.json.

Cada especie tiene un banco en tools/conversaciones/<especie>.py con 15 temas y
10 aperturas. De cada tema salen 10 conversaciones, así que cada especie queda con 150.

Norma (ADR 0090): el vecino abre con una afirmación y el jugador responde con frases
propias de ese tema. Cada pregunta del jugador va escrita junto a su respuesta (`talk`),
de modo que ninguna etiqueta genérica («Sí», «Vale», «Sigue») puede quedar descolgada.
Un nodo sin opciones es un final: el juego añade «Cambiar de tema» y «Me largo.».

Claves de cada tema: `talk` son cinco parejas [pregunta, respuesta], en el orden en que
se pueden preguntar; `jab` es una pulla del jugador y `angry` lo que provoca; `compliment`
es un elogio del jugador y `praise` cómo se agradece; `offer` y `gift` son el regalo de
una pieza; `battle` es una queja contra la raza rival.

Uso:
	python tools/gen_conversaciones.py              # escribe los seis JSON
	python tools/gen_conversaciones.py --validar    # solo comprueba los bancos
	python tools/gen_conversaciones.py --especie eco
"""
import importlib.util
import json
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BANCOS = os.path.join(RAIZ, "tools", "conversaciones")
OUT = os.path.join(RAIZ, "data", "conversation")

SPECIES = ["jubilado", "mohocrata", "plegado", "eco", "grux", "manada"]
VARIANTES = 10
TEMAS = 15
LARGO_MAXIMO = 160
PREGUNTAS = 5
ETIQUETA_MAXIMA = 70


def cargar_banco(especie):
	ruta = os.path.join(BANCOS, "%s.py" % especie)
	if not os.path.isfile(ruta):
		raise SystemExit("falta el banco %s" % ruta)
	spec = importlib.util.spec_from_file_location("banco_%s" % especie, ruta)
	modulo = importlib.util.module_from_spec(spec)
	spec.loader.exec_module(modulo)
	return modulo


def validar_banco(especie, banco):
	"""Devuelve la lista de problemas del banco. Vacía si todo está bien."""
	fallos = []
	if banco.SPECIES != especie:
		fallos.append("SPECIES es %r y debería ser %r" % (banco.SPECIES, especie))
	aberturas = getattr(banco, "OPENERS", [])
	if not isinstance(aberturas, list) or len(aberturas) != VARIANTES:
		fallos.append("OPENERS debe tener %d líneas" % VARIANTES)
	temas = getattr(banco, "TOPICS", [])
	if not isinstance(temas, list) or len(temas) != TEMAS:
		fallos.append("TOPICS debe tener %d temas" % TEMAS)
	claves_texto = [
		"jab", "angry", "compliment", "praise", "offer", "gift", "battle",
	]
	for nombre in ("NO_GIFT", "CALM", "PEACE", "PLAN"):
		if len(getattr(banco, nombre, [])) < 2:
			fallos.append("%s necesita al menos dos líneas" % nombre)
	vistos = set()
	for indice, tema in enumerate(temas):
		if not isinstance(tema, dict):
			fallos.append("el tema %d no es un diccionario" % indice)
			continue
		charla = tema.get("talk")
		if not isinstance(charla, list) or len(charla) != PREGUNTAS:
			fallos.append("el tema %d necesita talk con %d parejas" % (indice, PREGUNTAS))
			continue
		for pregunta, respuesta in charla:
			fallos.append(_revisar_texto(indice, "talk", respuesta, vistos))
			if not pregunta.endswith("?") or len(pregunta) > ETIQUETA_MAXIMA:
				fallos.append("tema %d: pregunta mal escrita: %s" % (indice, pregunta))
		if not str(tema.get("offer", "")).endswith("?"):
			fallos.append("tema %d: offer debe acabar en pregunta" % indice)
		for clave in claves_texto:
			fallos.append(_revisar_texto(indice, clave, tema.get(clave), vistos))
	for linea in aberturas:
		fallos.append(_revisar_texto(-1, "OPENERS", linea, vistos))
	if len(set(aberturas)) != len(aberturas):
		fallos.append("OPENERS tiene líneas repetidas")
	return [fallo for fallo in fallos if fallo]


def _revisar_texto(indice, clave, linea, vistos):
	donde = "tema %d, %s" % (indice, clave) if indice >= 0 else clave
	if not isinstance(linea, str):
		return "%s: no es texto (%r)" % (donde, linea)
	if not linea.strip():
		return "%s: línea vacía" % donde
	if len(linea) > LARGO_MAXIMO:
		return "%s: %d caracteres (máximo %d): %s" % (donde, len(linea), LARGO_MAXIMO, linea)
	if linea != linea.strip():
		return "%s: espacios al principio o al final: %r" % (donde, linea)
	if "  " in linea:
		return "%s: espacios dobles: %r" % (donde, linea)
	if "\n" in linea or "\t" in linea:
		return "%s: salto de línea o tabulador" % donde
	if clave != "OPENERS":
		if linea in vistos:
			return "%s: repetida: %s" % (donde, linea)
		vistos.add(linea)
	return ""


def opcion(etiqueta, siguiente="", accion=""):
	opt = {"label": etiqueta, "next": siguiente}
	if accion:
		opt["action"] = accion
	return opt


def nodo(texto, *opciones):
	return {"text": texto, "options": list(opciones)}


# Nombres propios que abren frase y conservan la mayúscula tras los dos puntos.
PROPIOS = ("Abuela", "Don", "Doña", "Santa", "San")


def abrir(apertura, frase):
	"""Une la muletilla con la frase; tras dos puntos sigue en minúscula."""
	inicio = next(i for i, letra in enumerate(frase) if letra.isalpha())
	if apertura.endswith(":") and frase.split()[0] not in PROPIOS:
		frase = frase[:inicio] + frase[inicio].lower() + frase[inicio + 1:]
	return "%s %s" % (apertura, frase)


class Charla:
	"""Monta los nodos de una conversación a partir de un tema del banco."""

	def __init__(self, banco, indice, variante):
		self.banco = banco
		self.tema = banco.TOPICS[indice]
		self.turno = indice + variante
		self.apertura = banco.OPENERS[variante]
		self.nodos = {}

	def frase(self, nombre):
		lineas = getattr(self.banco, nombre)
		return lineas[self.turno % len(lineas)]

	def cadena(self, abre, sigue, lados):
		"""Abre con una respuesta del tema y encadena las preguntas de `sigue`.

		`lados` dice en qué paso se puede soltar una pulla, un elogio o pedir una pieza.
		"""
		charla = self.tema["talk"]
		textos = [abrir(self.apertura, charla[abre][1])] + [charla[i][1] for i in sigue]
		for paso, texto in enumerate(textos):
			opciones = []
			if paso < len(sigue):
				opciones.append(opcion(charla[sigue[paso]][0], "n%d" % (paso + 1)))
			siguiente = list(opciones)
			for lado in lados.get(paso, []):
				opciones.append(getattr(self, lado)(siguiente))
			self.nodos["root" if paso == 0 else "n%d" % paso] = nodo(texto, *opciones)
		return self.nodos

	def pulla(self, _siguiente):
		self.nodos["pulla"] = nodo(self.tema["angry"],
			opcion("Perdona, me he pasado.", "calma"),
			opcion("Y te lo repito en la cara. (Pegarle)", "", "hit"))
		self.nodos["calma"] = nodo(self.frase("CALM"))
		return opcion(self.tema["jab"], "pulla", "insult")

	def elogio(self, siguiente):
		self.nodos["elogio"] = nodo(self.tema["praise"], *siguiente)
		return opcion(self.tema["compliment"], "elogio", "praise")

	def pieza(self, _siguiente):
		self.regalo("oferta")
		return opcion("¿No te sobrará alguna pieza?", "oferta")

	def regalo(self, clave):
		self.nodos[clave] = nodo(self.tema["offer"],
			opcion("Sí, gracias.", "regalo", "gift_piece"),
			opcion("No, gracias. Quédatela tú.", "rechazo"))
		self.nodos["regalo"] = nodo(self.tema["gift"])
		self.nodos["rechazo"] = nodo(self.frase("NO_GIFT"))
		return self.nodos

	def queja(self, con_plan):
		"""Queja contra la raza rival: se puede calentar, enfriar o preguntar."""
		salidas = [
			opcion("Vamos. ¡A por ellos!", "", "provoke_battle"),
			opcion("Déjalos en paz, anda.", "paz"),
		]
		tercera = opcion("¿Y qué propones?", "plan")
		if not con_plan:
			pregunta, respuesta = self.tema["talk"][0]
			tercera = opcion("Mejor cambiemos de asunto. " + pregunta, "n1")
			self.nodos["n1"] = nodo(respuesta)
		else:
			self.nodos["plan"] = nodo(self.frase("PLAN"), *salidas)
		self.nodos["root"] = nodo(abrir(self.apertura, self.tema["battle"]), *salidas, tercera)
		self.nodos["paz"] = nodo(self.frase("PEACE"))
		return self.nodos


def construir(banco, indice, variante):
	"""Devuelve los nodos de la conversación del tema y la variante dados."""
	charla = Charla(banco, indice, variante)
	if variante == 0:
		return charla.cadena(0, [1, 2, 3], {1: ["elogio"], 3: ["pulla"]})
	if variante == 1:
		return charla.cadena(1, [0, 2, 3], {0: ["pulla"], 2: ["elogio"]})
	if variante == 2:
		return charla.cadena(2, [0, 1, 3, 4], {4: ["elogio"]})
	if variante == 3:
		return charla.regalo("root")
	if variante == 4:
		return charla.cadena(0, [1, 2], {0: ["elogio", "pulla"]})
	if variante == 5:
		return charla.queja(False)
	if variante == 6:
		return charla.cadena(3, [0, 1, 2, 4], {0: ["elogio"], 3: ["pulla"]})
	if variante == 7:
		return charla.cadena(4, [0, 1, 2], {0: ["elogio", "pulla"]})
	if variante == 8:
		return charla.cadena(0, [1, 2, 3, 4], {2: ["elogio"], 4: ["pieza"]})
	return charla.queja(True)


def generar(especie, banco):
	conversaciones = []
	prefijo = especie[:4]
	for indice_tema, tema in enumerate(banco.TOPICS):
		for variante in range(VARIANTES):
			numero = indice_tema * VARIANTES + variante
			conversaciones.append({
				"id": "%s_%03d" % (prefijo, numero),
				"nodes": construir(banco, indice_tema, variante),
			})
	return {"species": especie, "conversations": conversaciones}


def main() -> int:
	solo_validar = "--validar" in sys.argv
	especies = SPECIES
	if "--especie" in sys.argv:
		especies = [sys.argv[sys.argv.index("--especie") + 1]]
		os.makedirs(OUT, exist_ok=True)
	fallos = {}
	bancos = {}
	for especie in especies:
		banco = cargar_banco(especie)
		bancos[especie] = banco
		problemas = validar_banco(especie, banco)
		if problemas:
			fallos[especie] = problemas
	if fallos:
		for especie, problemas in fallos.items():
			for problema in problemas:
				print("ERROR %s: %s" % (especie, problema))
		print("Bancos con errores: %s" % ", ".join(sorted(fallos)))
		return 1
	print("Bancos válidos: %s" % ", ".join(especies))
	if solo_validar:
		return 0
	for especie in especies:
		datos = generar(especie, bancos[especie])
		ruta = os.path.join(OUT, "live_%s.json" % especie)
		with open(ruta, "w", encoding="utf-8", newline="\n") as mano:
			json.dump(datos, mano, ensure_ascii=False, indent=2)
			mano.write("\n")
		print("escrito %s (%d conversaciones)" % (ruta, len(datos["conversations"])))
	return 0


if __name__ == "__main__":
	sys.exit(main())
