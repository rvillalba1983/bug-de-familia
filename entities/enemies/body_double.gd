class_name BodyDouble
extends Guard
## El doble hecho con tus piezas: pelea como un guardia, pero se dibuja como tú (ADR 0070).

const TINT: Color = Color(0.72, 0.62, 0.86)
const TAIL: Color = Color("#8a5cff")
const WALK_RATE: float = 0.055
const BAR: Rect2 = Rect2(-32.0, -104.0, 64.0, 7.0)

var body: ModularBody
var full_health: float = MAX_HEALTH

var _walk: float = 0.0
var _fallen_for: float = 0.0


## Llamar antes de `setup`. `hurt` multiplica el daño de sus golpes.
func make(new_body: ModularBody, new_health: float, hurt: float) -> void:
	body = new_body
	full_health = new_health
	health = new_health
	self_modulate = TINT
	attack.weapon = attack.weapon.duplicate()
	attack.weapon["damage"] = float(attack.weapon["damage"]) * hurt


func _physics_process(delta: float) -> void:
	super(delta)
	_walk += velocity.length() * delta * WALK_RATE
	if is_down():
		_fallen_for += delta
	if _near_screen():
		queue_redraw()


func _draw() -> void:
	var pose: Dictionary = ProtagonistArt.pose_for({
		"running": is_alert() and velocity != Vector2.ZERO, "dead": is_down(), "elapsed": _fallen_for,
	})
	ProtagonistArt.draw(
		self, Vector2.from_angle(detector.facing_angle), 1.0, body, TAIL, false, _walk, Vector2.ONE, "", pose
	)
	visual._draw_windup()
	if not is_down() and health < full_health:
		draw_rect(BAR, Color(0.0, 0.0, 0.0, 0.6))
		draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * health / full_health, BAR.size.y)), GuardVisual.COLOR_ALERT)
