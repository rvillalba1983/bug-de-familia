class_name Decoy
extends Node2D
## Holograma, clon o corrillo de seguidores de Lumi: hace ruido de vez en cuando y atrae miradas.

const NOISE_RADIUS: float = 360.0
const NOISE_INTERVAL: float = 2.2
const SPREAD: float = 46.0
const COLOR_HOLOGRAM: Color = Color(0.2, 0.9, 1.0, 0.65)
const COLOR_FOLLOWER: Color = Color("#ffb0dc")
const COLOR_PHONE: Color = Color("#fff36a")
const FOLLOWER_SIZE: float = 38.0
## Rayas que barren el holograma de arriba abajo.
const SCANS: int = 4

## Si es mayor que 0, dibuja a ese número de seguidores en vez del holograma.
var followers: int = 0

var _left: float = 0.0
var _next_noise: float = 0.0
var _bus: NoiseBus
var _clock: float = 0.0


func setup(at: Vector2, duration: float, bus: NoiseBus) -> void:
	position = at
	_left = duration
	_bus = bus


func _process(delta: float) -> void:
	_left -= delta
	_clock += delta
	if _left <= 0.0:
		queue_free()
		return
	_next_noise -= delta
	if _next_noise <= 0.0:
		_next_noise = NOISE_INTERVAL
		_bus.emit_noise(global_position, NOISE_RADIUS)
	queue_redraw()


func _draw() -> void:
	if followers > 0:
		## Todos por detrás del pie del corro: en tercera persona, lo de delante se hundiría.
		for index: int in range(followers):
			var angle: float = TAU * float(index) / float(followers) + _clock * 0.4
			_draw_follower((Vector2.from_angle(angle) - Vector2(0.0, 1.0)) * Vector2(SPREAD, SPREAD * 0.55), index)
		return
	var flicker: float = 0.7 + 0.3 * sin(_clock * 18.0)
	var color: Color = Color(COLOR_HOLOGRAM, COLOR_HOLOGRAM.a * flicker)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 18.0, Color(COLOR_HOLOGRAM, 0.25))
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 28, color, 2.0)
	draw_set_transform(Vector2.ZERO)
	_draw_hero(color)
	for scan: int in range(SCANS):
		var y: float = -fposmod(_clock * 30.0 + float(scan) * 13.0, 52.0)
		draw_line(Vector2(-15.0, y), Vector2(15.0, y), Color(1.0, 1.0, 1.0, 0.35 * flicker), 1.0)


## Tu silueta de luz, con los cuatro brazos y la cresta.
func _draw_hero(color: Color) -> void:
	var sway: float = sin(_clock * 3.0) * 1.5
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * 4.0, -20.0), Vector2(side * 6.0, -2.0), color, 5.0)
		draw_line(Vector2(side * 6.0, -2.0), Vector2(side * 10.0, -1.0), color, 4.0)
		draw_polyline(PackedVector2Array([Vector2(side * 7.0, -33.0), Vector2(side * 15.0, -29.0 + sway), Vector2(side * 17.0, -20.0 + sway)]), color, 4.0)
		draw_polyline(PackedVector2Array([Vector2(side * 7.0, -28.0), Vector2(side * 12.0, -20.0 - sway), Vector2(side * 11.0, -12.0 - sway)]), color, 3.4)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8.0, -36.0), Vector2(8.0, -36.0), Vector2(6.0, -18.0), Vector2(-6.0, -18.0),
	]), color)
	draw_circle(Vector2(0.0, -43.0), 6.5, color)
	for spike: int in range(4):
		var x: float = -4.5 + float(spike) * 3.0
		draw_line(Vector2(x, -47.0), Vector2(x * 1.6, -54.0), color, 2.6)


## Vecinos de todas las razas, encandilados y con el móvil en alto.
func _draw_follower(at: Vector2, index: int) -> void:
	var bob: float = sin(_clock * 7.0 + float(index)) * 2.0
	draw_set_transform(at, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 9.0, Color(0.0, 0.0, 0.0, 0.3))
	draw_set_transform(Vector2.ZERO)
	var art: Texture2D = PropArt.texture(PropArt.CHARACTER_ART[index % PropArt.CHARACTER_ART.size()])
	var area: Rect2 = Rect2(at + Vector2(-FOLLOWER_SIZE * 0.5, -FOLLOWER_SIZE + bob), Vector2.ONE * FOLLOWER_SIZE)
	draw_texture_rect(art, area, false, COLOR_FOLLOWER)
	var phone: Rect2 = Rect2(at + Vector2(11.0, -31.0 + bob), Vector2(3.6, 6.0))
	draw_rect(phone.grow(1.1), Palette.INK)
	draw_rect(phone, COLOR_PHONE)
