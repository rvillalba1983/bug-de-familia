class_name Hero3D
extends Node3D
## El protagonista en tercera persona: su mismo dibujo, girado según desde dónde se le mira.

const PIXELS: int = 512
const ZOOM: float = 9.0
const FEET_AT: float = 440.0
const SEAT_FACING: Vector2 = Vector2(1.0, 1.0)

## Sillón en el que está sentado, o null si está de pie en la zona (ADR 0118).
var chair: Armchair3D

var _zone: ZoneBase
var _view: SubViewport
var _canvas: Node2D
var _card: MeshInstance3D


func setup(zone: ZoneBase) -> void:
	_zone = zone
	_view = SubViewport.new()
	_view.size = Vector2i(PIXELS, PIXELS)
	_view.transparent_bg = true
	_view.disable_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_canvas = Node2D.new()
	_canvas.position = Vector2(PIXELS * 0.5, FEET_AT)
	_canvas.scale = Vector2.ONE * ZOOM
	_canvas.draw.connect(_paint)
	_view.add_child(_canvas)
	_card = Card3D.node(_view.get_texture(), Vector2.ONE * PIXELS / ZOOM, FEET_AT / PIXELS)
	add_child(_card)


func set_on(on: bool) -> void:
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED


func update(face: Basis) -> void:
	_card.transform = Transform3D(face, WorldView.to_3d(_zone.player.global_position))
	if chair != null:
		_card.transform = chair.hero_transform(face)
	_card.visible = _zone.player.visible
	_canvas.modulate = _zone.player.modulate
	_canvas.queue_redraw()


func _paint() -> void:
	if chair != null:
		_zone.player.draw_seated(_canvas, SEAT_FACING, chair.pose())
		return
	_zone.player.draw_on(_canvas, _zone.player.facing.rotated(-OrbitCamera.heading()))
