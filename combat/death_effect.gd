class_name DeathEffect
extends Node2D
## Chispas del protagonista al perder una pieza o al morir (P-51). Solo dibujan: no tocan
## reglas ni colisiones. Las muertes extrañas de los habitantes son `StrangeDeath`.

const PULL: float = 260.0
const LIFE_MIN: float = 0.8
const LIFE_MAX: float = 1.3
## Cuántas chispas y a qué velocidad.
const KINDS: Dictionary = {"chispas_miembro": [6, 110.0], "muerte_protagonista": [10, 130.0]}

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _particles: Array[Dictionary] = []


func _ready() -> void:
	add_to_group(Overlay3D.FLOATING)


func play(effect: String, color: Color) -> void:
	_rng.seed = hash(effect) + int(global_position.x + global_position.y * 10.0)
	var speed: float = KINDS[effect][1]
	for index: int in range(int(KINDS[effect][0])):
		_particles.append({
			"pos": Vector2(0.0, -20.0),
			"vel": Vector2.from_angle(_rng.randf_range(-PI, 0.0)) * _rng.randf_range(speed * 0.4, speed),
			"size": _rng.randf_range(3.0, 7.0),
			"color": color,
			"life": _rng.randf_range(LIFE_MIN, LIFE_MAX),
		})


func _process(delta: float) -> void:
	var alive: Array[Dictionary] = []
	for spark: Dictionary in _particles:
		spark["life"] = float(spark["life"]) - delta
		if float(spark["life"]) <= 0.0:
			continue
		var speed: Vector2 = spark["vel"]
		speed.y += PULL * delta
		spark["vel"] = speed
		spark["pos"] = (spark["pos"] as Vector2) + speed * delta
		alive.append(spark)
	_particles = alive
	queue_redraw()
	if _particles.is_empty():
		set_process(false)


func _draw() -> void:
	for spark: Dictionary in _particles:
		var side: Vector2 = Vector2.ONE * float(spark["size"])
		draw_rect(Rect2((spark["pos"] as Vector2) - side * 0.5, side), spark["color"])
