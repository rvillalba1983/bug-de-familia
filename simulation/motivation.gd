class_name Motivation
extends RefCounted
## Elige la actividad por puntuación. No siempre gana lo sensato (rareza).

const FLEE_FEAR: float = 60.0
const WEIRD_CHANCE: float = 0.012
const WHIM: float = 30.0


static func choose(sim: WorldSim, npc: NpcState, festival_today: bool) -> String:
	var scores: Dictionary = {
		"huir": npc.emotion("miedo") * (1.0 if npc.emotion("miedo") >= FLEE_FEAR else 0.2),
		"llorar": npc.emotion("tristeza") * 0.8,
		"cotillear": 0.0,
		"fiesta": 0.0,
		"trabajar": 30.0 + npc.trait_value("ambicion") * 0.1,
	}
	if sim.rumors.fresh_news(sim, npc) >= 0:
		scores["cotillear"] = 40.0 + npc.trait_value("sociabilidad") * 0.4
	if festival_today:
		scores["fiesta"] = 55.0 + npc.trait_value("sociabilidad") * 0.2
	if sim.rng.randf() < WEIRD_CHANCE * npc.trait_value("rareza") / 50.0:
		return "rarezas"
	var best: String = "trabajar"
	for key: String in scores:
		if float(scores[key]) > float(scores[best]):
			best = key
	return best


## Lo que más le apetece hacer por su cuenta (ADR 0114), con cuántas ganas. `options` trae
## solo lo que ahora es posible: {tipo: true}. `whim` es el capricho del momento, de 0 a 1.
static func pursue(npc: NpcState, options: Dictionary, whim: Callable) -> Dictionary:
	var scores: Dictionary = {
		"visitar": npc.trait_value("sociabilidad") * 0.6 + npc.emotion("alegria") * 0.3,
		"encarar": npc.trait_value("agresividad") * 0.55 + npc.emotion("ira") * 0.6,
		"paces": npc.trait_value("empatia") * 0.7,
		"regalar": npc.trait_value("generosidad") * 0.65,
		"reclutar": npc.trait_value("ambicion") * 0.6,
		"investigar": (npc.trait_value("curiosidad") + npc.trait_value("suspicacia")) * 0.45 + npc.emotion("intriga") * 0.4,
		"espiar": npc.trait_value("suspicacia") * 0.62,
	}
	var best: Dictionary = {"kind": "", "score": 0.0}
	for kind: String in scores:
		if options.has(kind):
			var score: float = float(scores[kind]) + float(whim.call()) * WHIM
			if score > float(best["score"]):
				best = {"kind": kind, "score": score}
	return best
