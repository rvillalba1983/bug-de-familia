class_name WorldProp
extends Node2D
## Objeto del decorado que solo existe para verse y, si acaso, convertirse.

const SHADOW_SHARE: float = 0.4

var _texture: Texture2D
var _size: Vector2


func setup(art: String, at: Vector2) -> void:
	_texture = PropArt.texture(art)
	_size = PropArt.natural_size(_texture)
	position = at


func drawn_size() -> Vector2:
	return _size


func _draw() -> void:
	var shadow: float = _size.x * SHADOW_SHARE
	draw_set_transform_matrix(LongShadow.blob(shadow))
	CircleDot.draw(self, Vector2.ZERO, shadow, Color(0.0, 0.0, 0.0, 0.3))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(_texture, Rect2(Vector2(-_size.x * 0.5, -_size.y), _size), false)
