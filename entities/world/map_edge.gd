class_name MapEdge
extends RefCounted
## Terreno en penumbra alrededor del mapa, para que el borde no enseñe el vacío.
## Solo pinta por fuera del suelo: no se dibuja dos veces ningún píxel del mapa.

## Un múltiplo del lado de las texturas de suelo (512), para que la trama case.
const MARGIN: float = 512.0
const SHADE: float = 0.6


static func paint(canvas: CanvasItem, texture: Texture2D, area: Rect2, tint: Color = Color.WHITE) -> void:
	for strip: Rect2 in strips(area):
		canvas.draw_texture_rect(texture, strip, true, tint.darkened(SHADE))


static func strips(area: Rect2) -> Array[Rect2]:
	var wide: float = area.size.x + MARGIN * 2.0
	return [
		Rect2(area.position - Vector2(MARGIN, MARGIN), Vector2(wide, MARGIN)),
		Rect2(area.position.x - MARGIN, area.end.y, wide, MARGIN),
		Rect2(area.position.x - MARGIN, area.position.y, MARGIN, area.size.y),
		Rect2(area.end.x, area.position.y, MARGIN, area.size.y),
	]
