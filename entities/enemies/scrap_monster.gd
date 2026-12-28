class_name ScrapMonster
extends Guard
## En lo que se convierte el bichito (ADR 0083): pelea como un guardia, con demasiadas bocas.

const INK: Color = Color("#140f1e")
const FLESH: Color = Color("#7d9a2c")
const GUM: Color = Color("#c2264f")
const TOOTH: Color = Color("#fff3c4")
const LUMPS: Array[Vector3] = [
	Vector3(0.0, -52.0, 44.0), Vector3(-36.0, -34.0, 27.0), Vector3(35.0, -40.0, 30.0),
	Vector3(-20.0, -92.0, 24.0), Vector3(24.0, -88.0, 19.0),
]
## Bocas: x, y y radio.
const MOUTHS: Array[Vector3] = [Vector3(2.0, -46.0, 24.0), Vector3(36.0, -40.0, 14.0), Vector3(-20.0, -90.0, 12.0)]
const EYES: Array[Vector3] = [
	Vector3(-16.0, -76.0, 10.0), Vector3(8.0, -84.0, 6.0), Vector3(26.0, -94.0, 9.0), Vector3(-40.0, -40.0, 7.0),
]
## Cuánto más grande que un vecino es.
const BULK: float = 1.3
const BAR: Rect2 = Rect2(-32.0, -92.0, 64.0, 7.0)

var color: Color = Color.WHITE

var _time: float = 0.0


func make(new_color: Color, new_health: float) -> void:
	color = new_color
	full_health = new_health
	health = new_health


func _physics_process(delta: float) -> void:
	super(delta)
	_time += delta
	if _near_screen():
		queue_redraw()


func _draw() -> void:
	var flat: float = 0.35 if is_down() else 1.0
	var size: float = CharacterScale.value * BULK
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35) * size)
	draw_circle(Vector2.ZERO, 58.0, Color(0.0, 0.0, 0.0, 0.35))
	var pulse: float = 0.0 if is_down() else sin(_time * 7.0) * 0.05
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0 + pulse, (1.0 - pulse) * flat) * size)
	for leg: float in [-34.0, -12.0, 14.0, 36.0]:
		var step: float = sin(_time * 12.0 + leg) * 7.0 if velocity != Vector2.ZERO else 0.0
		draw_line(Vector2(leg * 0.7, -26.0), Vector2(leg + step, 0.0), INK, 15.0)
		draw_line(Vector2(leg * 0.7, -26.0), Vector2(leg + step, -1.0), FLESH.darkened(0.3), 7.0)
	for side: float in [-1.0, 1.0]:
		var claw: Vector2 = Vector2(side * 78.0, -62.0 + sin(_time * 9.0 + side) * 12.0)
		draw_line(Vector2(side * 38.0, -52.0), claw, INK, 17.0)
		draw_line(Vector2(side * 38.0, -52.0), claw, color.darkened(0.2), 9.0)
		for nail: float in [-10.0, 0.0, 10.0]:
			draw_line(claw, claw + Vector2(side * 18.0, nail), INK, 7.0)
			draw_line(claw, claw + Vector2(side * 16.0, nail), TOOTH, 3.0)
	for lump: Vector3 in LUMPS:
		draw_circle(Vector2(lump.x, lump.y), lump.z + 5.0, INK)
	for index: int in range(LUMPS.size()):
		draw_circle(Vector2(LUMPS[index].x, LUMPS[index].y), LUMPS[index].z, FLESH if index % 2 == 0 else FLESH.lerp(color, 0.55))
	for index: int in range(MOUTHS.size()):
		_draw_mouth(MOUTHS[index], absf(sin(_time * 6.0 + index)))
	for eye: Vector3 in EYES:
		draw_circle(Vector2(eye.x, eye.y), eye.z + 3.0, INK)
		draw_circle(Vector2(eye.x, eye.y), eye.z, Color("#ffe14a"))
		draw_circle(Vector2(eye.x, eye.y) + Vector2.from_angle(detector.facing_angle) * eye.z * 0.4, eye.z * 0.4, INK)
	draw_set_transform(Vector2.ZERO)
	visual._draw_windup()
	if not is_down():
		draw_rect(BAR, Color(0.0, 0.0, 0.0, 0.6))
		draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * health / full_health, BAR.size.y)), GuardVisual.COLOR_ALERT)


func _draw_mouth(mouth: Vector3, open: float) -> void:
	var at: Vector2 = Vector2(mouth.x, mouth.y)
	var gape: float = mouth.z * lerpf(0.35, 0.8, open)
	var lips: PackedVector2Array = PackedVector2Array()
	for step: int in range(16):
		lips.append(at + Vector2.from_angle(TAU * step / 16.0) * Vector2(mouth.z, gape))
	draw_colored_polygon(lips, GUM)
	lips.append(lips[0])
	draw_polyline(lips, INK, 5.0)
	for tooth: int in range(4):
		var x: float = mouth.z * (-0.6 + 0.4 * tooth)
		draw_line(at + Vector2(x, -gape * 0.8), at + Vector2(x + 2.0, -gape * 0.1), TOOTH, mouth.z * 0.2)
		draw_line(at + Vector2(x + 3.0, gape * 0.8), at + Vector2(x + 1.0, gape * 0.2), TOOTH, mouth.z * 0.2)
