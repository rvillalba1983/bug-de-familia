class_name AiPortrait
extends Node2D
## Retrato pequeño de una IA para las ventanas: su color, sus ojos y su boca.

const RADIUS: float = 50.0
const INK: Color = Color("#140a1e")

var id: String = ""
var color: Color = Color.WHITE

var _time: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS + 6.0, INK)
	draw_circle(Vector2.ZERO, RADIUS, color)
	var face: Dictionary = AiFace.face_of(id)
	draw_set_transform(Vector2(0.0, -8.0), 0.0, Vector2(0.8, 0.8))
	AiFace.draw_eyes(self, Vector2.ZERO, face, _time)
	draw_set_transform(Vector2.ZERO)
	var bend: float = float(face.get("smile", 0.0)) * 12.0
	var mouth: PackedVector2Array = PackedVector2Array()
	for step: int in range(9):
		var x: float = float(step) / 4.0 - 1.0
		mouth.append(Vector2(x * 20.0, 24.0 + bend * (1.0 - x * x)))
	draw_polyline(mouth, INK, 5.0)
