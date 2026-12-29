class_name AiBrawler
extends Guard
## Una IA que se ha salido de tu cabeza para pegarte (ADR 0103): su fantasma, con puños.

const INK: Color = Color("#140a1e")
const HALF: float = 34.0
const TOP: float = 104.0
const BAR: Rect2 = Rect2(-32.0, -132.0, 64.0, 7.0)

var color: Color = Color.WHITE
var face: Dictionary = {}

var _time: float = 0.0


## Llamar antes de añadirla a la zona. Pega flojo: quiere desahogarse, no matarte.
func make(ai_id: String, new_color: Color, new_health: float, hurt: float) -> void:
	color = new_color
	face = AiFace.face_of(ai_id)
	full_health = new_health
	health = new_health
	attack.weapon = attack.weapon.duplicate()
	attack.weapon["damage"] = float(attack.weapon["damage"]) * hurt


func _physics_process(delta: float) -> void:
	super(delta)
	_time += delta
	if _near_screen():
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 34.0, Color(0.0, 0.0, 0.0, 0.3))
	var size: float = CharacterScale.value
	var bob: Vector2 = Vector2.ZERO if is_down() else Vector2(0.0, sin(_time * 5.0) * 5.0 - 8.0)
	draw_set_transform(bob, 0.0, Vector2(1.0, 0.3 if is_down() else 1.0) * size)
	var sheet: PackedVector2Array = PackedVector2Array()
	for step: int in range(17):
		var angle: float = PI + PI * step / 16.0
		sheet.append(Vector2(cos(angle) * HALF, HALF - TOP + sin(angle) * HALF))
	for step: int in range(13):
		var part: float = step / 12.0
		sheet.append(Vector2(lerpf(HALF, -HALF, part), -8.0 + sin(part * TAU * 2.5 + _time * 6.0) * 6.0))
	draw_colored_polygon(sheet, color.lightened(0.25))
	sheet.append(sheet[0])
	draw_polyline(sheet, INK, 5.0)
	var toward: Vector2 = Vector2.from_angle(detector.facing_angle)
	for side: float in [-1.0, 1.0]:
		var swing: float = maxf(sin(_time * 11.0 + side * PI * 0.5), 0.0) * 20.0 if is_alert() else 0.0
		var fist: Vector2 = Vector2(side * (HALF + 14.0), -44.0) + toward * swing
		draw_line(Vector2(side * HALF * 0.9, -52.0), fist, INK, 13.0)
		draw_line(Vector2(side * HALF * 0.9, -52.0), fist, color, 7.0)
		draw_circle(fist, 14.0, INK)
		draw_circle(fist, 10.0, color.lightened(0.45))
	draw_set_transform(bob + Vector2(0.0, (HALF - TOP) * size), 0.0, Vector2.ONE * size * 0.62)
	if not is_down():
		AiFace.draw_eyes(self, Vector2.ZERO, face, _time)
	draw_set_transform(Vector2.ZERO)
	visual._draw_windup()
	if not is_down():
		draw_rect(BAR, Color(0.0, 0.0, 0.0, 0.6))
		draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * health / full_health, BAR.size.y)), GuardVisual.COLOR_ALERT)
