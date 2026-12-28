class_name ZoneVotes
extends Node
## Tus IAs votan en las decisiones gordas (ADR 0077). Ignorarlas mucho acaba en huelga; hacerles
## caso, en un favor.

const DATA_PATH: String = "res://data/ai/votes.json"
const WAIT: String = "esperar"

## Valores provisionales, a ajustar al probar.
const IGNORED_LIMIT: int = 2
const HEEDED_LIMIT: int = 2
const MAX_FAVOURS: int = 2
const STRIKE_TIME: float = 90.0
const SCREAM_RANGE: float = 620.0
const SCREAM_STUN: float = 3.5

var level: ZoneBase
## Voto de cada IA activa en la decisión que hay delante.
var ballot: Dictionary = {}

var _data: Dictionary = {}
var _tags: Array[String] = []
var _was_fighting: bool = false
var _was_striking: bool = false


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	level.investigation.annotate = annotate
	level.investigation.option_chosen.connect(_on_chosen)


func team() -> AiTeam:
	return level.ai.team


## Qué se decide con esa respuesta. Vacío si no es una decisión gorda.
func tag_of(option: Dictionary) -> String:
	for flag: String in option["sets"]:
		if InvestigationDirector.OUTCOMES.has(flag):
			return flag
		if _data["options"].has(flag):
			return str(_data["options"][flag])
	return ""


## Convoca la votación si hace falta y devuelve quién vota cada respuesta.
func annotate(options: Array) -> Array:
	var tags: Array[String] = []
	for option: Dictionary in options:
		var tag: String = tag_of(option)
		if not tag.is_empty() and not tags.has(tag):
			tags.append(tag)
	if tags.is_empty():
		return []
	_call_vote(tags)
	return options.map(func(option: Dictionary) -> String:
		var tag: String = tag_of(option)
		var names: Array = ballot.keys().filter(func(id: String) -> bool: return not tag.is_empty() and ballot[id] == tag) \
			.map(func(id: String) -> String: return str(team().ais[id]["name"]))
		return "" if names.is_empty() else tr("VOTE_FOR") % ", ".join(names)
	)


func _call_vote(tags: Array[String]) -> void:
	if tags == _tags and not ballot.is_empty():
		return
	_tags = tags
	ballot.clear()
	for id: String in team().speakers():
		for choice: String in _data["ais"][id]["order"]:
			if tags.has(choice) or choice == WAIT:
				ballot[id] = choice
				break
	if ballot.is_empty():
		return
	level.show_notice(str(_data["call"]))
	for id: String in ballot:
		var is_favourite: bool = ballot[id] == _data["ais"][id]["order"][0]
		level.ai.say_as(id, str(_data["ais"][id]["line"]) if is_favourite else _pick(_data["lines"][ballot[id]]))


## Lo más votado, o vacío si hay empate.
func winner() -> String:
	var votes: Dictionary = {}
	for id: String in ballot:
		votes[ballot[id]] = int(votes.get(ballot[id], 0)) + 1
	var best: String = ""
	var tied: bool = false
	for tag: String in votes:
		if best.is_empty() or votes[tag] > votes[best]:
			best = tag
			tied = false
		elif votes[tag] == votes[best]:
			tied = true
	return "" if tied else best


func _on_chosen(option: Dictionary) -> void:
	var tag: String = tag_of(option)
	if tag.is_empty() or ballot.is_empty():
		return
	var wanted: String = winner()
	ballot.clear()
	_tags.clear()
	# Esperar es una opinión, no una orden: decidir algo entonces no ofende a nadie.
	if wanted.is_empty() or wanted == WAIT:
		return
	if wanted == tag:
		_heed()
	else:
		_ignore()


func _heed() -> void:
	var ais: AiTeam = team()
	ais.ignored = 0
	ais.heeded += 1
	if ais.heeded < HEEDED_LIMIT:
		level.ai.say_custom(_pick(_data["heeded"]))
		return
	ais.heeded = 0
	ais.favours = mini(ais.favours + 1, MAX_FAVOURS)
	level.show_notice(str(_data["favour"]))


func _ignore() -> void:
	var ais: AiTeam = team()
	ais.heeded = 0
	ais.ignored += 1
	if ais.ignored < IGNORED_LIMIT:
		level.ai.say_custom(_pick(_data["ignored"]))
		return
	ais.ignored = 0
	ais.strike_left = STRIKE_TIME
	level.show_notice(str(_data["strike"]))
	level.gags.want(&"huelga", level.player)


func _physics_process(_delta: float) -> void:
	var striking: bool = team().strike_left > 0.0
	if _was_striking and not striking:
		level.show_notice(str(_data["strike_end"]))
	_was_striking = striking
	var fighting: bool = level.is_in_combat()
	if fighting and not _was_fighting and team().favours > 0 and not team().speakers().is_empty():
		_scream()
	_was_fighting = fighting


## El favor: gritan todas a la vez y aturden a quien te ataca de cerca.
func _scream() -> void:
	team().favours -= 1
	for enemy: Guard in level.guards():
		if enemy.state == Guard.State.ALERT and enemy.global_position.distance_to(level.player.global_position) <= SCREAM_RANGE:
			enemy.stun(SCREAM_STUN)
	level.show_notice(str(_data["favour_used"]))


func _pick(lines: Array) -> String:
	return str(lines[randi() % lines.size()])
