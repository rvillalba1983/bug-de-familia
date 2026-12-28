class_name EyeGlow
extends Node2D
## Brillo de los ojos de los robots de noche, todos en un único dibujo.

const ROBOTS: Array[String] = ["jubilado_hierro"]
const RADIUS: float = 15.0
const COLOR: Color = Color(Palette.CIAN, 0.85)
const REFRESH_SECONDS: float = 0.5
const SCREEN_MARGIN: float = 60.0
## Ojo de cian en cada vista de `GuardVisual`, en fracciones del dibujo desde los pies.
## De espaldas (nordeste y norte) no se ve.
const EYES: Array[Vector2] = [Vector2(0.121, -0.7), Vector2(0.109, -0.7), Vector2(0.129, -0.7)]

## Devuelve los guardias de la zona.
var guards: Callable

var _robots: Array[Guard] = []
var _refresh_left: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	material = HaloBatch.additive()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_refresh_left -= delta
	if _refresh_left <= 0.0:
		_refresh_left = REFRESH_SECONDS
		_find_robots()
	queue_redraw()


func _find_robots() -> void:
	_robots.clear()
	for guard: Guard in guards.call():
		if ROBOTS.has(guard.visual.rig_folder.get_file()):
			_robots.append(guard)


func _draw() -> void:
	var screen: Rect2 = (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(SCREEN_MARGIN)
	for guard: Variant in _robots:
		if not is_instance_valid(guard) or not screen.has_point(guard.global_position):
			continue
		var eye: Variant = eye_of(guard)
		if eye == null:
			continue
		var side: Vector2 = Vector2.ONE * RADIUS
		draw_texture_rect(HaloBatch.texture(), Rect2(guard.global_position + (eye as Vector2) - side, side * 2.0), false, COLOR)


## Posición del ojo respecto a los pies, o null si no se ve.
static func eye_of(guard: Guard) -> Variant:
	if guard.is_down() or not guard.visible:
		return null
	var facing: Vector2 = Vector2.from_angle(guard.detector.facing_angle)
	var view: int = GuardVisual.view_for(facing)
	if view >= EYES.size():
		return null
	var height: float = GuardVisual.ART_HEIGHT * CharacterScale.value * guard.visual.individual_scale
	var eye: Vector2 = EYES[view] * height
	if GuardVisual.is_mirrored(facing):
		eye.x = -eye.x
	return eye
