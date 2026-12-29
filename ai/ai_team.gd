class_name AiTeam
extends RefCounted
## Quién está activa, cuántos tokens le quedan y a quién se ha perdido.

const DATA_PATH: String = "res://data/ai/personalities.json"
const ACTIVE_COUNT: int = 3
## Valores provisionales: ver docs/adr/0004-ias-e-investigacion.md.
const MAX_TOKENS: float = 100.0
const COST_PER_EFFORT: float = 0.5
## Una IA agotada no vuelve hasta recargarla mucho: decisión del 8-nov.
const WAKE_THRESHOLD: float = 24.0
const DISCARD_RECHARGE: float = 4.0
const OFFENDED_MUTE_TIME: float = 20.0

var ais: Dictionary = {}
var pairs: Array = []
var active: Array = []
var tokens: Dictionary = {}
var lost: Array = []
var offenses: Dictionary = {}
var muted: Dictionary = {}
## Retos de las IAs ganados y perdidos en esta partida (ADR 0068).
var dares_won: int = 0
var dares_lost: int = 0
## La zona calla a todas mientras se está dentro (ADR 0061). No se guarda: lo pone la zona.
var zone_silence: bool = false
## Votaciones (ADR 0077): veces seguidas que se las ha ignorado o hecho caso, favores que deben y
## segundos que quedan de huelga.
var ignored: int = 0
var heeded: int = 0
var favours: int = 0
var strike_left: float = 0.0
var silenced: bool:
	get:
		return zone_silence or strike_left > 0.0


func _init() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if not data is Dictionary:
		push_error("Datos ilegibles en %s" % DATA_PATH)
		return
	ais = data["ais"]
	pairs = data["pairs"]


func start(rng: RandomNumberGenerator) -> void:
	active.clear()
	lost.clear()
	offenses.clear()
	muted.clear()
	dares_won = 0
	dares_lost = 0
	_set_votes({})
	for id: String in ais:
		tokens[id] = MAX_TOKENS
	while active.size() < ACTIVE_COUNT and active.size() < ais.size():
		_activate_random(rng)


func has_active(id: String) -> bool:
	return active.has(id)


func can_speak(id: String) -> bool:
	return not silenced and active.has(id) and float(muted.get(id, 0.0)) <= 0.0


func speakers() -> Array:
	return active.filter(can_speak)


## Gasta tokens al hablar. Sin tokens se duerme y entra otra.
func spend(id: String, rng: RandomNumberGenerator) -> void:
	var factor: float = float(ais[id].get("token_factor", 1.0))
	tokens[id] = maxf(float(tokens[id]) - COST_PER_EFFORT * float(ais[id]["effort"]) * factor, 0.0)
	if float(tokens[id]) <= 0.0:
		active.erase(id)
		_activate_random(rng)


func tick(delta: float) -> void:
	strike_left = maxf(strike_left - delta, 0.0)
	for id: String in muted.keys():
		muted[id] = maxf(float(muted[id]) - delta, 0.0)


## Da un poco de tokens a la IA dormida con menos. Lo que exceda se pierde.
func recharge_sleeping(rng_for_wake: RandomNumberGenerator = null) -> String:
	var best: String = ""
	for id: String in ais:
		if not active.has(id) and not lost.has(id):
			if best.is_empty() or float(tokens[id]) < float(tokens[best]):
				best = id
	if not best.is_empty():
		tokens[best] = minf(float(tokens[best]) + DISCARD_RECHARGE, MAX_TOKENS)
		if rng_for_wake != null and active.size() < ACTIVE_COUNT:
			_activate_random(rng_for_wake)
	return best


## Si el próximo enfado es el último que aguanta.
func is_last_straw(id: String) -> bool:
	return int(offenses.get(id, 0)) + 1 >= int(ais[id]["tolerance"])


## Se le pasa el enfado tras pegarse contigo: le queda el último aviso.
func forgive(id: String) -> void:
	offenses[id] = maxi(int(ais[id]["tolerance"]) - 1, 0)
	muted.erase(id)


## Suma un enfado grave. Devuelve true si la IA se pierde para siempre.
func offend(id: String, rng: RandomNumberGenerator) -> bool:
	offenses[id] = int(offenses.get(id, 0)) + 1
	muted[id] = OFFENDED_MUTE_TIME
	if int(offenses[id]) < int(ais[id]["tolerance"]):
		return false
	lose(id, rng)
	return true


## Pérdida definitiva, también por una pelea física con ella.
func lose(id: String, rng: RandomNumberGenerator) -> void:
	if not lost.has(id):
		lost.append(id)
	active.erase(id)
	_activate_random(rng)


func to_dict() -> Dictionary:
	return {
		"active": active, "tokens": tokens, "lost": lost, "offenses": offenses,
		"dares_won": dares_won, "dares_lost": dares_lost,
		"votes": {"ignored": ignored, "heeded": heeded, "favours": favours, "strike_left": strike_left},
	}


func restore(data: Dictionary, rng: RandomNumberGenerator) -> void:
	if data.is_empty() or not data.get("tokens") is Dictionary:
		start(rng)
		return
	active = (data["active"] as Array).duplicate()
	tokens = (data["tokens"] as Dictionary).duplicate()
	lost = (data["lost"] as Array).duplicate()
	offenses = (data["offenses"] as Dictionary).duplicate()
	dares_won = int(data.get("dares_won", 0))
	dares_lost = int(data.get("dares_lost", 0))
	muted.clear()
	_set_votes(data.get("votes", {}))


func _set_votes(data: Dictionary) -> void:
	ignored = int(data.get("ignored", 0))
	heeded = int(data.get("heeded", 0))
	favours = int(data.get("favours", 0))
	strike_left = float(data.get("strike_left", 0.0))


func count_dare(won: bool) -> void:
	if won:
		dares_won += 1
	else:
		dares_lost += 1


func _activate_random(rng: RandomNumberGenerator) -> void:
	var options: Array = []
	for id: String in ais:
		if not active.has(id) and not lost.has(id) and float(tokens[id]) >= WAKE_THRESHOLD:
			options.append(id)
	if not options.is_empty():
		active.append(options[rng.randi_range(0, options.size() - 1)])
