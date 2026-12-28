class_name ZoneShadow
extends Node
## Tu sombra va por libre (ADR 0080): de noche señala cosas escondidas, saluda a quien no debe
## y a veces te delata.

const DATA_PATH: String = "res://data/world/shadow.json"
const SECRET_KINDS: Array[Interactable.Kind] = [
	Interactable.Kind.EVIDENCE, Interactable.Kind.PICKUP_ARM, Interactable.Kind.PICKUP_LEG, Interactable.Kind.PICKUP_RARE,
]

## Valores provisionales, a ajustar al probar.
const WAIT_MIN: float = 18.0
const WAIT_MAX: float = 34.0
const GESTURE_TIME: float = 4.5
const POINT_RANGE: float = 1600.0
const TOO_NEAR: float = 140.0
const GREET_RANGE: float = 420.0
const SNITCH_RANGE: float = 650.0
const SNITCH_CHANCE: float = 0.3
const SIZE: float = 0.75
const POINT_CHANCE: float = 0.55

var level: ZoneBase
var manager: Node
var figure: RogueShadow

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _bubble: SpeechBubble
var _wait: float = WAIT_MIN
var _left: float = 0.0


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	figure = RogueShadow.new()
	figure.show_behind_parent = true
	figure.scale = Vector2.ONE * SIZE
	figure.visible = false
	level.player.add_child(figure)
	_bubble = SpeechBubble.new()
	_bubble.position = Vector2(76.0, 12.0)
	_bubble.visible = false
	level.player.add_child(_bubble)


func _physics_process(delta: float) -> void:
	figure.visible = level.is_night() and not level.player.body.is_dead
	if not figure.visible:
		figure.gesture = RogueShadow.Gesture.NONE
		return
	if figure.gesture != RogueShadow.Gesture.NONE:
		_left -= delta
		if _left <= 0.0:
			figure.gesture = RogueShadow.Gesture.NONE
		return
	_wait -= delta
	if _wait <= 0.0 and level.zone_fame.is_calm():
		_wait = _rng.randf_range(WAIT_MIN, WAIT_MAX)
		act()


## Hace lo primero que se pueda, según el azar.
func act() -> void:
	var guard: Guard = _nearest_guard()
	if guard != null and not level.player.is_crouching and _rng.randf() < SNITCH_CHANCE:
		snitch(guard)
	elif _rng.randf() < POINT_CHANCE and point():
		return
	elif not greet():
		_start(RogueShadow.Gesture.MOCK, Vector2.RIGHT)
		_say("mock")


## Señala lo escondido más cercano. Devuelve si había algo.
func point() -> bool:
	var feet: Vector2 = level.player.global_position
	var target: Interactable
	for item: Interactable in _secrets():
		var gap: float = item.global_position.distance_to(feet)
		if gap > TOO_NEAR and gap < POINT_RANGE and (target == null or gap < target.global_position.distance_to(feet)):
			target = item
	if target == null:
		return false
	var aim: Vector2 = feet.direction_to(target.global_position)
	_start(RogueShadow.Gesture.POINT, aim)
	level.show_notice(_pick("point") % _data["directions"][posmod(roundi(aim.angle() / (PI / 4.0)), 8)])
	return true


func greet() -> bool:
	var near: Array[String] = level.live_world.citizens_near(level.player.global_position, GREET_RANGE)
	if near.is_empty():
		return false
	var citizen: Guard = level.live_world.citizens[near[0]]
	_start(RogueShadow.Gesture.GREET, level.player.global_position.direction_to(citizen.global_position))
	_say("greet")
	return true


## El guardia va a mirar donde estás, pero aún no te ha visto: da tiempo a irse.
func snitch(guard: Guard) -> void:
	_start(RogueShadow.Gesture.SNITCH, level.player.global_position.direction_to(guard.global_position))
	_say("snitch")
	guard.investigate(level.player.global_position)
	level.show_notice(str(_data["snitch_notice"]))


func _start(gesture: RogueShadow.Gesture, aim: Vector2) -> void:
	figure.aim = aim
	figure.gesture = gesture
	_left = GESTURE_TIME
	if gesture != RogueShadow.Gesture.SNITCH:
		level.gags.play(&"sombra", level.player)
	if not manager.oddities.has("shadow"):
		manager.oddities["shadow"] = true
		level.ai.say_custom(str(_data["ais_first"]))


## Lo que queda por encontrar en la zona, incluido lo que esconden los recuerdos de las piezas.
func _secrets() -> Array[Interactable]:
	var found: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		var item: Interactable = node as Interactable
		if item == null or item.used or not SECRET_KINDS.has(item.kind) or not level.is_ancestor_of(item):
			continue
		var prop: PrankProp = item.get_node_or_null("Dibujo") as PrankProp
		if prop == null or prop.kind == PrankProp.Kind.STASH:
			found.append(item)
	return found


func _nearest_guard() -> Guard:
	var feet: Vector2 = level.player.global_position
	var nearest: Guard
	for guard: Guard in level.guards():
		if guard.passive or guard.is_down() or guard.is_alert() or guard.state == Guard.State.STUNNED:
			continue
		var gap: float = guard.global_position.distance_to(feet)
		if gap <= SNITCH_RANGE and (nearest == null or gap < nearest.global_position.distance_to(feet)):
			nearest = guard
	return nearest


func _say(key: String) -> void:
	_bubble.say(_pick(key), RogueShadow.INK, GESTURE_TIME)


func _pick(key: String) -> String:
	var lines: Array = _data[key]
	return str(lines[_rng.randi_range(0, lines.size() - 1)])
