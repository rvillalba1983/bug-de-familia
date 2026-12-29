class_name ZoneTraits
extends Node
## Lo que distingue a cada raza (ADR 0101): sus sentidos y su manía.
##
## - Los Mohócratas votan tres veces antes de atacar y de día persiguen más despacio.
## - Los Ecos se debilitan si nadie hace ruido.
## - Los Plegados mojados no pueden desplegarse: ni pegan ni corren.
## - La Manada solo gira a la derecha.
## Los robos de los Grux están en `ZoneGrux` y la noche de los Jubilados, en `ZoneBase`.

const DATA_PATH: String = "res://data/world/species_traits.json"

## Valores provisionales, a ajustar al probar.
const CHECK_INTERVAL: float = 0.25
const VOTE_TIME: float = 0.75
const VOTES: int = 3
const REJECT_CHANCE: float = 0.25
const VOTE_REST: float = 20.0
const DAY_SPEED: float = 0.85
const QUIET_AFTER: float = 5.0
const QUIET_SPEED: float = 0.55
const QUIET_HURT: float = 0.5
const QUIET_ALPHA: float = 0.45
const SOAK_TIME: float = 3.0
const SOAK_SPEED: float = 0.6
const SOAK_TINT: Color = Color(0.62, 0.76, 1.0)
const REMARK_CHANCE: float = 0.02
const HEAR_RANGE: float = 620.0

## Las pruebas lo apagan para que una pelea no dependa de una votación.
static var auto_votes: bool = true

var level: ZoneBase

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _known: Dictionary = {}
## Votaciones en curso: guardia -> {left, count, result}.
var _voting: Dictionary = {}
var _vote_rest: Dictionary = {}
## Segundos de ruido que le quedan a cada Eco y de humedad a cada Plegado.
var _noise_left: Dictionary = {}
var _wet_left: Dictionary = {}
var _bubbles: Dictionary = {}
var _check_left: float = 0.0


static func data_of(species: String) -> Dictionary:
	return DataFile.load_dictionary(DATA_PATH).get(species, {})


func _ready() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	level.noise_bus.noise_emitted.connect(_on_noise)


func _physics_process(delta: float) -> void:
	_tick_votes(delta)
	_check_left -= delta
	if _check_left > 0.0:
		return
	_check_left = CHECK_INTERVAL
	check(CHECK_INTERVAL)


func check(delta: float) -> void:
	var day: bool = not level.is_night()
	for enemy: Guard in level.guards():
		if not _known.has(enemy):
			_meet(enemy)
		if enemy.is_down():
			continue
		match enemy.detector.faction:
			"mohocrata":
				enemy.trait_speed = DAY_SPEED if day and enemy.is_alert() else 1.0
			"eco":
				_tick_echo(enemy, delta)
			"plegado":
				_tick_wet(enemy, delta)


## Un jefe tiene su propio truco, y el doble no es de ninguna raza.
func _meet(enemy: Guard) -> void:
	_known[enemy] = true
	enemy.tree_exiting.connect(_forget.bind(enemy))
	var species: String = enemy.detector.faction
	if not _data.has(species):
		return
	apply_senses(enemy, _data[species]["senses"])
	if level.id_of_guard(enemy) == ZoneBoss.ID:
		return
	enemy.only_right = species == "manada"
	if species == "mohocrata":
		enemy.alert_started.connect(_on_alert.bind(enemy))
		enemy.attacked.connect(_cancel_vote.bind(enemy))
	elif species == "eco":
		_noise_left[enemy] = QUIET_AFTER


static func apply_senses(enemy: Guard, senses: Dictionary) -> void:
	enemy.detector.view_range *= float(senses["view"])
	enemy.detector.half_angle *= float(senses["angle"])
	enemy.detector.smell_range = float(senses["smell"])
	enemy.hearing = float(senses["hearing"])
	enemy.wall_hearing = float(senses["wall_hearing"])


func _forget(enemy: Guard) -> void:
	for book: Dictionary in [_known, _voting, _vote_rest, _noise_left, _wet_left, _bubbles]:
		book.erase(enemy)


## Si le has pegado tú primero no hay nada que votar.
func _on_alert(enemy: Guard) -> void:
	if not auto_votes or enemy.passive or enemy.health < enemy.full_health:
		return
	if float(_vote_rest.get(enemy, 0.0)) > Time.get_ticks_msec() / 1000.0:
		return
	start_vote(enemy, _rng.randf() >= REJECT_CHANCE)


func start_vote(enemy: Guard, approved: bool) -> void:
	_vote_rest[enemy] = Time.get_ticks_msec() / 1000.0 + VOTE_REST
	enemy.hold_time = VOTE_TIME * (VOTES + 1)
	_voting[enemy] = {"left": 0.0, "count": 0, "approved": approved}


func is_voting(enemy: Guard) -> bool:
	return _voting.has(enemy)


func _tick_votes(delta: float) -> void:
	for enemy: Guard in _voting.keys():
		if not enemy.is_alert():
			_cancel_vote(enemy)
			continue
		var vote: Dictionary = _voting[enemy]
		vote["left"] -= delta
		if vote["left"] > 0.0:
			continue
		vote["left"] = VOTE_TIME
		var count: int = vote["count"]
		if count < VOTES - 1 or (count < VOTES and vote["approved"]):
			say(enemy, _data["mohocrata"]["votes"][count])
			vote["count"] = count + 1
			continue
		_cancel_vote(enemy)
		if not vote["approved"]:
			say(enemy, _pick("mohocrata", "rejected"))
			enemy.lure(enemy.global_position)


func _cancel_vote(enemy: Guard) -> void:
	_voting.erase(enemy)
	enemy.hold_time = 0.0


## Cualquier ruido les da cuerpo, también el de tus pasos.
func _on_noise(origin: Vector2, radius: float) -> void:
	for enemy: Guard in _noise_left:
		if enemy.global_position.distance_to(origin) <= radius * enemy.hearing:
			_noise_left[enemy] = QUIET_AFTER


func is_faded(enemy: Guard) -> bool:
	return _noise_left.has(enemy) and float(_noise_left[enemy]) <= 0.0


func _tick_echo(enemy: Guard, delta: float) -> void:
	if not _noise_left.has(enemy):
		return
	_noise_left[enemy] = maxf(float(_noise_left[enemy]) - delta, 0.0)
	var faded: bool = is_faded(enemy)
	enemy.trait_speed = QUIET_SPEED if faded else 1.0
	enemy.trait_hurt = QUIET_HURT if faded else 1.0
	enemy.modulate.a = QUIET_ALPHA if faded else 1.0
	if faded and enemy.is_alert():
		_remark(enemy, "eco", "faded")


func is_soaked(enemy: Guard) -> bool:
	return float(_wet_left.get(enemy, 0.0)) > 0.0


func _tick_wet(enemy: Guard, delta: float) -> void:
	if level.id_of_guard(enemy) == ZoneBoss.ID:
		return
	var was: bool = is_soaked(enemy)
	_wet_left[enemy] = SOAK_TIME if _in_water(enemy.global_position) else maxf(float(_wet_left.get(enemy, 0.0)) - delta, 0.0)
	var wet: bool = is_soaked(enemy)
	if wet != was:
		enemy.can_strike = not wet
		enemy.trait_speed = SOAK_SPEED if wet else 1.0
		enemy.modulate = SOAK_TINT if wet else Color.WHITE
	if wet:
		_remark(enemy, "plegado", "soaked")


func _in_water(at: Vector2) -> bool:
	if level.zone_changes != null and level.zone_changes.in_water(at):
		return true
	var rain: AcidRain = level.zone_hazards.rain if level.zone_hazards != null else null
	if rain == null or not rain.raining:
		return false
	return not rain.shelters.any(func(roof: Rect2) -> bool: return roof.has_point(at))


func _remark(enemy: Guard, species: String, key: String) -> void:
	if _rng.randf() < REMARK_CHANCE * (6.0 if enemy.is_alert() else 1.0):
		say(enemy, _pick(species, key))


func _pick(species: String, key: String) -> String:
	var lines: Array = _data[species][key]
	return lines[_rng.randi_range(0, lines.size() - 1)]


## Bocadillo propio: los vigilantes no tienen el de los vecinos.
func say(enemy: Guard, text: String) -> void:
	if enemy.global_position.distance_to(level.player.global_position) > HEAR_RANGE:
		return
	if not _bubbles.has(enemy):
		var bubble: SpeechBubble = SpeechBubble.new()
		bubble.position = Vector2(0.0, -120.0)
		bubble.visible = false
		enemy.add_child(bubble)
		_bubbles[enemy] = bubble
	(_bubbles[enemy] as SpeechBubble).say(text, Color.BLACK, 1.8)
