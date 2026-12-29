class_name Amble
extends RefCounted
## Paseo corto de quien no tiene cuerpo de vecino, como los dibujos con conversación: va a un
## sitio cercano, se queda un rato y va a otro, sin alejarse de donde se le busca (ADR 0091).

const ARRIVED: float = 3.0
const TRIES: int = 6

var home: Vector2
var room: float
var speed: float
## Segundos, como poco y como mucho, que pasa en cada sitio.
var rest: Vector2 = Vector2(3.0, 9.0)

var _nav: NavGrid
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _path: PackedVector2Array = PackedVector2Array()
var _index: int = 0
var _rest_left: float = 0.0


func _init(nav: NavGrid, at: Vector2, new_room: float, new_speed: float, seed_text: String) -> void:
	_nav = nav
	home = at
	room = new_room
	speed = new_speed
	_rng.seed = hash("paseo_" + seed_text)
	_rest_left = _rng.randf_range(0.0, rest.y)


## Mueve al personaje lo que le toque en este fotograma.
func step(node: Node2D, delta: float) -> void:
	if _rest_left > 0.0:
		_rest_left -= delta
		return
	while _index < _path.size() and node.position.distance_to(_path[_index]) <= ARRIVED:
		_index += 1
	if _index < _path.size():
		node.position = node.position.move_toward(_path[_index], speed * delta)
		return
	var goal: Vector2 = near(home)
	_path = _nav.find_walk(node.position, goal)
	_index = 0
	_rest_left = _rng.randf_range(rest.x, rest.y)


## Un sitio libre cerca de ese punto; el mismo punto si no encuentra ninguno.
func near(at: Vector2) -> Vector2:
	for _try: int in range(TRIES):
		var spot: Vector2 = at + Vector2.from_angle(_rng.randf() * TAU) * room * sqrt(_rng.randf())
		if _nav.is_walkable(spot) and _nav.is_clear(at, spot):
			return spot
	return at


func pause() -> float:
	return _rng.randf_range(rest.x, rest.y)
