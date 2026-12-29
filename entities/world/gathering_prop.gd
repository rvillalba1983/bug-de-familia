class_name GatheringProp
extends Node2D
## Lo que hay en medio de una reunión: las bolas de petanca, la mesa de dominó, la hoguera...
## (ADR 0091). Es solo dibujo, hecho por código con la paleta del juego: ni choca ni se usa.

const SEEN: float = 1300.0
## Los vecinos son pequeños: lo que usan, también.
const SIZE: float = 0.8
const FLIGHT_TIME: float = 0.75
const FLIGHT_START: float = 0.45
const HAND: Vector2 = Vector2(0.0, -16.0)
const FADE: float = 0.6
const BALLS: int = 6
const LINE: float = 1.6
const WOOD: Color = Color("#8a5a3c")
const WOOD_DARK: Color = Color("#5c3826")

var kind: String = ""

var _viewer: Node2D
var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _since: float = 10.0
var _time: float = 0.0
var _count: int = 0
var _cheering: bool = false
var _balls: Array[Vector2] = []
var _shape_seed: int = 0


func setup(new_kind: String, at: Vector2, viewer: Node2D) -> void:
	kind = new_kind
	position = at
	scale = Vector2.ONE * SIZE
	_viewer = viewer
	_shape_seed = absi(int(at.x * 7.0 + at.y * 13.0))


## Le toca a quien está en `from`; `to` es el siguiente. Las dos, vistas desde el centro.
func play(from: Vector2, to: Vector2, cheering: bool) -> void:
	_from = from / SIZE
	_to = to / SIZE
	_since = 0.0
	_count += 1
	_cheering = cheering
	if kind == "petanca" and not cheering:
		if _balls.size() >= BALLS:
			_balls.clear()
		var turn: float = float((_count * 137 + _shape_seed) % 360)
		_balls.append(Vector2.from_angle(deg_to_rad(turn)) * Vector2(15.0, 9.0) * (0.5 + float(_count % 3) * 0.3))


## Se recoge y desaparece.
func finish() -> void:
	set_process(false)
	var fade: Tween = create_tween()
	fade.tween_property(self, "modulate:a", 0.0, FADE)
	fade.tween_callback(queue_free)


func _process(delta: float) -> void:
	_time += delta
	_since += delta
	if Engine.get_process_frames() % 2 == 0 and global_position.distance_to(_viewer.global_position) < SEEN:
		queue_redraw()


func _draw() -> void:
	match kind:
		"petanca": _draw_petanca()
		"domino": _draw_domino()
		"urna": _draw_ballot()
		"sombrero": _draw_passed("sombrero", 16.0)
		"mapa": _draw_map()
		"notas": _draw_notes()
		"subasta": _draw_auction()
		"paquete": _draw_passed("paquete", 18.0)
		"reparacion": _draw_repair()
		"radio": _draw_radio()
		"hoguera": _draw_fire()


## Punto de un objeto que vuela en arco; `share` va de 0 a 1.
static func arc(from: Vector2, to: Vector2, share: float, height: float) -> Vector2:
	return from.lerp(to, share) - Vector2(0.0, sin(share * PI) * height)


func _flight() -> float:
	return clampf((_since - FLIGHT_START) / FLIGHT_TIME, 0.0, 1.0)


func _shadow(at: Vector2, radius: float) -> void:
	draw_set_transform(at, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2.ZERO, radius, Color(0.0, 0.0, 0.0, 0.28))
	draw_set_transform(Vector2.ZERO)


func _ball(at: Vector2, radius: float, color: Color) -> void:
	draw_circle(at, radius + LINE, Palette.INK)
	draw_circle(at, radius, color)
	draw_circle(at - Vector2(radius, radius) * 0.35, radius * 0.3, color.lightened(0.6))


func _box(area: Rect2, color: Color) -> void:
	draw_rect(area.grow(LINE), Palette.INK)
	draw_rect(area, color)


func _picture(art: String, at: Vector2, height: float) -> void:
	var size: Vector2 = Vector2(height * PropArt.texture(art).get_size().aspect(), height)
	draw_texture_rect(PropArt.texture(art), Rect2(at - Vector2(size.x * 0.5, size.y), size), false)


func _draw_petanca() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.6))
	draw_circle(Vector2.ZERO, 30.0, Color(Palette.HUESO, 0.16))
	draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 28, Color(Palette.HUESO, 0.4), 1.5)
	draw_set_transform(Vector2.ZERO)
	_ball(Vector2.ZERO, 2.2, Palette.OBRA)
	for index: int in range(_balls.size()):
		var at: Vector2 = _balls[index]
		if index == _balls.size() - 1 and not _cheering:
			if _since < FLIGHT_START:
				continue
			_shadow((_from + Vector2(0.0, 4.0)).lerp(at, _flight()), 3.5)
			at = arc(_from + HAND, at, _flight(), 26.0)
		_ball(at, 3.6, Palette.HIERRO if index % 2 == 0 else Palette.BUTANO)


func _draw_table(half: Vector2, height: float) -> void:
	_shadow(Vector2(0.0, 3.0), half.x * 1.1)
	for side: float in [-1.0, 1.0]:
		_box(Rect2(side * (half.x - 5.0) - 1.5, -height, 3.0, height + half.y * 0.6), WOOD_DARK)
	draw_set_transform(Vector2(0.0, -height), 0.0, Vector2(half.x, half.y))
	draw_circle(Vector2.ZERO, 1.08, Palette.INK)
	draw_circle(Vector2.ZERO, 1.0, WOOD)
	draw_set_transform(Vector2.ZERO)


func _draw_domino() -> void:
	_draw_table(Vector2(25.0, 14.0), 9.0)
	var laid: int = 1 + _count % 9
	for index: int in range(laid):
		var at: Vector2 = Vector2(-15.0 + float(index % 5) * 7.2, -13.0 + float(index / 5) * 6.0)
		## La última ficha cae de golpe.
		if index == laid - 1:
			at.y -= maxf(0.0, 9.0 * (1.0 - _since / 0.35))
		_box(Rect2(at, Vector2(5.4, 3.2)), Palette.HUESO)
		draw_line(at + Vector2(2.7, 0.0), at + Vector2(2.7, 3.2), Palette.INK, 0.8)


func _draw_ballot() -> void:
	_draw_table(Vector2(19.0, 10.0), 8.0)
	_box(Rect2(-9.0, -26.0, 18.0, 16.0), Palette.MOHO)
	draw_rect(Rect2(-5.0, -24.5, 10.0, 2.0), Palette.INK)
	draw_rect(Rect2(-6.0, -20.0, 12.0, 7.0), Palette.HUESO)
	draw_line(Vector2(-3.0, -16.5), Vector2(-0.5, -14.5), Palette.ROSA, 1.6)
	draw_line(Vector2(-0.5, -14.5), Vector2(4.0, -19.0), Palette.ROSA, 1.6)
	if _since > FLIGHT_START and _flight() < 1.0 and not _cheering:
		var at: Vector2 = arc(_from + HAND, Vector2(0.0, -26.0), _flight(), 14.0)
		_box(Rect2(at - Vector2(3.0, 2.0), Vector2(6.0, 4.0)), Color.WHITE)


## Un objeto que pasa de mano en mano.
func _draw_passed(art: String, height: float) -> void:
	var share: float = _flight()
	var at: Vector2 = (_from * 0.72).lerp(_to * 0.72, share)
	_shadow(at + Vector2(0.0, 3.0), 7.0)
	draw_set_transform(arc(_from * 0.72 + HAND * 0.6, _to * 0.72 + HAND * 0.6, share, 22.0), sin(share * PI) * 0.5)
	_picture(art, Vector2(0.0, height * 0.5), height)
	draw_set_transform(Vector2.ZERO)


func _draw_map() -> void:
	## Se abre y se cierra por los pliegues, y nunca queda igual.
	var folds: int = 5
	var open: float = 0.72 + 0.28 * sin(_time * 1.3)
	var width: float = 62.0 * open / float(folds)
	_shadow(Vector2(0.0, 4.0), 32.0)
	for index: int in range(folds):
		var left: float = (float(index) - float(folds) * 0.5) * width
		var low: float = 5.0 * (1.2 - open) * (1.0 if index % 2 == 0 else -1.0)
		var sheet: PackedVector2Array = [
			Vector2(left, -13.0 + low), Vector2(left + width, -13.0 - low),
			Vector2(left + width, 13.0 - low), Vector2(left, 13.0 + low),
		]
		draw_colored_polygon(sheet, Palette.HUESO if index % 2 == 0 else Palette.HUESO.darkened(0.18))
		sheet.append(sheet[0])
		draw_polyline(sheet, Palette.INK, LINE)
	var trail: PackedVector2Array = PackedVector2Array()
	for index: int in range(7):
		trail.append(Vector2((float(index) - 3.0) * width * 0.7, sin(float(index) * 1.7 + float(_shape_seed % 7)) * 7.0))
	draw_polyline(trail, Palette.ROSA, 1.8)
	_ball(trail[_count % trail.size()], 2.4, Palette.ROSA)


func _note(at: Vector2, color: Color) -> void:
	_ball(at, 3.0, color)
	draw_line(at + Vector2(2.8, 0.0), at + Vector2(2.8, -11.0), Palette.INK, 1.8)
	draw_line(at + Vector2(2.8, -11.0), at + Vector2(7.5, -8.0), Palette.INK, 1.8)


## Notas que suben desde quien canta o desde la radio.
func _rising_notes(from: Vector2, count: int) -> void:
	for index: int in range(count):
		var share: float = fmod(_time * 0.45 + float(index) / float(count), 1.0)
		var at: Vector2 = from + Vector2(sin(share * 7.0 + float(index)) * 9.0, -share * 46.0)
		var color: Color = Palette.NEONES[index % Palette.NEONES.size()]
		draw_set_transform(at, 0.0, Vector2.ONE * minf(1.0, (1.0 - share) * 3.0))
		_note(Vector2.ZERO, color)
	draw_set_transform(Vector2.ZERO)


func _draw_notes() -> void:
	## Un atril y las voces que se van sumando.
	_shadow(Vector2(0.0, 2.0), 8.0)
	draw_line(Vector2(0.0, 0.0), Vector2(0.0, -16.0), Palette.INK, 3.0)
	_box(Rect2(-9.0, -27.0, 18.0, 11.0), Palette.HUESO)
	for line: int in range(3):
		draw_line(Vector2(-7.0, -24.5 + line * 3.0), Vector2(7.0, -24.5 + line * 3.0), Palette.HIERRO_OSCURO, 0.8)
	_rising_notes(_from + Vector2(0.0, -30.0), 3)
	_rising_notes(_to + Vector2(0.0, -30.0), 2)


func _draw_auction() -> void:
	_shadow(Vector2(0.0, 3.0), 17.0)
	_box(Rect2(-13.0, -13.0, 26.0, 15.0), WOOD)
	draw_line(Vector2(-13.0, -6.0), Vector2(13.0, -6.0), WOOD_DARK, 1.4)
	var goods: Array[String] = ["sombrero", "terminal", "objeto_perdido", "acta", "antena"]
	@warning_ignore("integer_division")
	var piece: String = goods[(_count / Gathering.CHEER_EVERY + _shape_seed) % goods.size()]
	_picture(piece, Vector2(0.0, -13.0 - (3.0 * absf(sin(_since * 9.0)) if _cheering else 0.0)), 22.0)
	## La puja sube encima de quien levanta la mano.
	if not _cheering and _since < 1.6:
		var at: Vector2 = _from + Vector2(-9.0, -31.0 - _since * 6.0)
		var bid: String = "%d" % (_count % 5 * 3 + 3)
		draw_string_outline(ThemeDB.fallback_font, at, bid, HORIZONTAL_ALIGNMENT_CENTER, 18.0, 13, 5, Palette.INK)
		draw_string(ThemeDB.fallback_font, at, bid, HORIZONTAL_ALIGNMENT_CENTER, 18.0, 13, Palette.OBRA)


func _draw_repair() -> void:
	_shadow(Vector2(0.0, 2.0), 20.0)
	var kick: float = sin(_since * 40.0) * 1.6 if _since < 0.6 else 0.0
	_picture("robot_apagado", Vector2(kick, 8.0), 36.0)
	if _since > 0.4 and _since < 0.9:
		for index: int in range(7):
			var way: Vector2 = Vector2.from_angle(float(index) * 0.9 + float(_count)) * (6.0 + (_since - 0.4) * 46.0)
			draw_line(Vector2(0.0, -12.0) + way * 0.6, Vector2(0.0, -12.0) + way, Palette.OBRA, 2.0)


func _draw_radio() -> void:
	var beat: float = absf(sin(_time * 6.0))
	_shadow(Vector2(0.0, 2.0), 17.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0 + beat * 0.05, 1.0 - beat * 0.06))
	draw_line(Vector2(9.0, -17.0), Vector2(16.0, -32.0), Palette.INK, 2.0)
	_box(Rect2(-15.0, -18.0, 30.0, 18.0), Palette.BERENJENA)
	for side: float in [-7.5, 7.5]:
		_ball(Vector2(side, -8.0), 4.4 + beat, Palette.HIERRO_OSCURO)
		draw_circle(Vector2(side, -8.0), 1.8, Palette.CIAN)
	draw_rect(Rect2(-4.0, -16.0, 8.0, 2.6), Palette.ACIDO)
	draw_set_transform(Vector2.ZERO)
	_rising_notes(Vector2(0.0, -22.0), 4)


func _draw_fire() -> void:
	var flicker: float = sin(_time * 11.0) * 0.5 + sin(_time * 17.0) * 0.5
	var glow: float = 88.0 + flicker * 5.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.7))
	draw_texture_rect(HaloBatch.texture(), Rect2(-glow, -glow, glow * 2.0, glow * 2.0), false, Color(Palette.BUTANO, 0.5))
	draw_set_transform(Vector2.ZERO)
	_box(Rect2(-10.0, -15.0, 20.0, 17.0), Palette.OXIDO_OSCURO)
	draw_line(Vector2(-10.0, -8.0), Vector2(10.0, -8.0), Palette.INK, 1.5)
	for layer: Array in [[Palette.BUTANO, 1.0], [Palette.OBRA, 0.62], [Color.WHITE, 0.3]]:
		var size: float = layer[1]
		var flame: PackedVector2Array = [Vector2(-9.0 * size, -15.0)]
		for index: int in range(5):
			var x: float = lerpf(-7.0, 7.0, float(index) / 4.0) * size
			var tall: float = (24.0 if index % 2 == 1 else 13.0) + sin(_time * 13.0 + float(index) * 2.1) * 4.0
			flame.append(Vector2(x + flicker * 1.5, -15.0 - tall * size))
		flame.append(Vector2(9.0 * size, -15.0))
		draw_colored_polygon(flame, layer[0])
	for index: int in range(4):
		var share: float = fmod(_time * 0.6 + float(index) * 0.25, 1.0)
		draw_circle(Vector2(sin(share * 9.0 + float(index) * 2.0) * 9.0, -30.0 - share * 40.0), 1.5 * (1.0 - share), Palette.OBRA)
