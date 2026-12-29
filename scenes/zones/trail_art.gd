class_name TrailArt
extends RefCounted
## Suelo de los pasos entre zonas que no son senderos (ADR 0109): vías, tablones, escalones,
## alfombra, cinta... Sigue la curva del camino, de fuera del mapa hacia dentro.

## Los pasos que se meten bajo techo se oscurecen al llegar al borde.
const DARK: Array[String] = ["tunel", "cueva", "tuberia", "boca", "cinta", "pasillo"]
const DARK_LENGTH: float = 150.0
const FADE_LENGTH: float = 110.0
const STEP: float = 13.0

var _batch: PolyBatch
var _rng: RandomNumberGenerator
var _line: PackedVector2Array = PackedVector2Array()


func paint(batch: PolyBatch, line: PackedVector2Array, style: String, rng: RandomNumberGenerator) -> void:
	_batch = batch
	_rng = rng
	_line = _even(line)
	call("_" + style)
	if DARK.has(style):
		_mouth_shade()


## Los mismos sitios, a distancias iguales.
func _even(line: PackedVector2Array) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array([line[0]])
	var left: float = STEP
	for index: int in range(line.size() - 1):
		var from: Vector2 = line[index]
		var long: float = from.distance_to(line[index + 1])
		while left <= long:
			result.append(from.lerp(line[index + 1], left / long))
			left += STEP
		left -= long
	return result


func _side(index: int) -> Vector2:
	var before: Vector2 = _line[maxi(index - 1, 0)]
	var after: Vector2 = _line[mini(index + 1, _line.size() - 1)]
	return (after - before).normalized().orthogonal()


func _fade(index: int) -> float:
	return clampf(float(_line.size() - 1 - index) * STEP / FADE_LENGTH, 0.0, 1.0)


func _ribbon(half: float, color: Color, rough: float = 0.0, shift: float = 0.0) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var widths: PackedFloat32Array = PackedFloat32Array()
	var colors: PackedColorArray = PackedColorArray()
	for index: int in range(_line.size()):
		points.append(_line[index] + _side(index) * shift)
		widths.append(half * _rng.randf_range(1.0 - rough, 1.0 + rough))
		colors.append(Color(color, color.a * _fade(index)))
	_batch.add_ribbon(points, widths, colors)


## Pieza atravesada: tablón, traviesa o escalón, con su borde de tinta.
func _plank(index: int, half: float, thick: float, color: Color, twist: float = 0.0) -> void:
	var side: Vector2 = _side(index).rotated(twist)
	var ahead: Vector2 = side.orthogonal() * thick * 0.5
	var at: Vector2 = _line[index]
	for layer: Array in [[2.2, Palette.INK], [0.0, color]]:
		var grown: Vector2 = side * (half + float(layer[0]))
		var deep: Vector2 = ahead + ahead.normalized() * float(layer[0])
		_batch.add_fan(at, PackedVector2Array([at - grown - deep, at + grown - deep, at + grown + deep, at - grown + deep]), layer[1])


func _solid_until() -> int:
	return _line.size() - 5


func _tunel() -> void:
	_ribbon(62.0, Color("#6d6878", 0.9), 0.1)
	_ribbon(48.0, Color("#8a8492", 0.7), 0.14)
	for index: int in range(1, _solid_until(), 2):
		_plank(index, 37.0, 11.0, Color("#7a4f35").darkened(_rng.randf_range(0.0, 0.2)), _rng.randf_range(-0.05, 0.05))
	for shift: float in [-24.0, 24.0]:
		_ribbon(5.0, Palette.INK, 0.0, shift)
		_ribbon(3.0, Color("#c3cbdd"), 0.0, shift)


func _cueva() -> void:
	_ribbon(74.0, Color("#3d3446", 0.75), 0.16)
	_ribbon(52.0, Color("#564a5c", 0.8), 0.18)
	for index: int in range(2, _solid_until(), 2):
		var at: Vector2 = _line[index] + _side(index) * _rng.randf_range(-52.0, 52.0)
		if _rng.randf() < 0.3:
			_batch.add_fan(at, _oval(at, Vector2(5.0, 4.0)), Palette.CIAN)
			_batch.add_fan(at, _oval(at, Vector2(12.0, 9.0)), Color(Palette.CIAN, 0.22))
		else:
			_batch.add_fan(at, _oval(at, Vector2(8.0, 5.5) * _rng.randf_range(0.6, 1.4)), Color("#75677c"))


func _escalera() -> void:
	_ribbon(66.0, Color("#6f6a66", 0.6), 0.08)
	var tone: Color = Color("#cfc7b4")
	for index: int in range(1, _solid_until(), 2):
		var light: float = 0.14 * float((index / 2) % 2)
		_plank(index, 56.0 + _rng.randf_range(-3.0, 3.0), 22.0, tone.darkened(light + _rng.randf_range(0.0, 0.08)))
		var side: Vector2 = _side(index)
		var edge: Vector2 = side.orthogonal() * 8.0
		_batch.add_line(_line[index] - side * 53.0 + edge, _line[index] + side * 53.0 + edge, tone.darkened(0.42), 5.0)
		if _rng.randf() < 0.3:
			var crack: Vector2 = _line[index] + side * _rng.randf_range(-40.0, 40.0)
			_batch.add_line(crack - edge, crack + edge + side * 6.0, tone.darkened(0.5), 2.0)


func _puente() -> void:
	_ribbon(132.0, Color("#27546b", 0.55), 0.1)
	_ribbon(116.0, Color("#2f8fa8", 0.8), 0.1)
	_ribbon(98.0, Color("#37a5b8", 0.6), 0.16)
	for index: int in range(2, _solid_until(), 3):
		var at: Vector2 = _line[index] + _side(index) * _rng.randf_range(58.0, 100.0) * (1.0 if _rng.randf() < 0.5 else -1.0)
		_batch.add_line(at, at + Vector2(_rng.randf_range(16.0, 32.0), 0.0), Color("#c9f2f0", 0.75), 2.6)
	for index: int in range(0, _solid_until()):
		if _rng.randf() < 0.05:
			continue
		var wood: Color = Color("#a56b3e").lerp(Color("#7d5a44"), _rng.randf())
		_plank(index, 40.0 + _rng.randf_range(-5.0, 6.0), 9.5, wood, _rng.randf_range(-0.07, 0.07))
	for shift: float in [-36.0, 36.0]:
		_ribbon(2.2, Color("#ecd9a6"), 0.0, shift)
		for index: int in range(2, _solid_until(), 6):
			var post: Vector2 = _line[index] + _side(index) * shift
			_batch.add_fan(post, _oval(post, Vector2(8.0, 7.0)), Palette.INK)
			_batch.add_fan(post, _oval(post, Vector2(5.6, 4.8)), Color("#c98c55"))


func _tuberia() -> void:
	_ribbon(66.0, Color("#4d5a4a", 0.8), 0.1)
	_ribbon(50.0, Color("#7fb52e", 0.85), 0.2)
	for index: int in range(3, _solid_until(), 5):
		_plank(index, 42.0, 40.0, Color("#8b96a8"))
		for bar: float in [-26.0, -13.0, 0.0, 13.0, 26.0]:
			var at: Vector2 = _line[index] + _side(index) * bar
			var along: Vector2 = _side(index).orthogonal() * 14.0
			_batch.add_line(at - along, at + along, Color("#2d3b2c"), 5.0)
	for index: int in range(2, _solid_until(), 3):
		var bubble: Vector2 = _line[index] + _side(index) * _rng.randf_range(-50.0, 50.0)
		_batch.add_fan(bubble, _oval(bubble, Vector2(6.0, 5.0)), Color("#c6f25a"))


func _verja() -> void:
	_ribbon(66.0, Color("#5d5862", 0.75), 0.1)
	for index: int in range(1, _solid_until(), 2):
		for column: float in [-42.0, -14.0, 14.0, 42.0]:
			if _rng.randf() < 0.1:
				continue
			var at: Vector2 = _line[index] + _side(index) * (column + (7.0 if index % 4 == 1 else -7.0))
			var stone: Vector2 = Vector2(_rng.randf_range(11.0, 14.0), _rng.randf_range(9.0, 12.0))
			_batch.add_fan(at, _oval(at, stone + Vector2(2.2, 2.2)), Palette.INK)
			_batch.add_fan(at, _oval(at, stone), Color("#a19cab").darkened(_rng.randf_range(0.0, 0.25)))


func _boca() -> void:
	_ribbon(66.0, Palette.INK)
	_ribbon(63.0, Color("#c24a63"), 0.03)
	_ribbon(50.0, Color("#e0687e"), 0.05)
	_ribbon(3.5, Color("#a5364f"))
	for index: int in range(2, _solid_until()):
		for side: float in [-1.0, 1.0]:
			var at: Vector2 = _line[index] + _side(index) * side * _rng.randf_range(14.0, 50.0)
			_batch.add_fan(at, _oval(at, Vector2(4.0, 3.2)), Color("#f29aa9"))


func _cinta() -> void:
	_ribbon(58.0, Palette.INK)
	_ribbon(55.0, Palette.OBRA)
	_ribbon(45.0, Color("#3f3a52"))
	for index: int in range(1, _solid_until(), 2):
		var side: Vector2 = _side(index)
		_batch.add_line(_line[index] - side * 44.0, _line[index] + side * 44.0, Color("#55506e"), 3.0)
	for index: int in range(4, _solid_until(), 6):
		var out: Vector2 = (_line[index - 1] - _line[index]).normalized()
		var side: Vector2 = _side(index) * 24.0
		_batch.add_polyline(PackedVector2Array([_line[index] - side, _line[index] + out * 18.0, _line[index] + side]), Palette.OBRA, 8.0)


func _pasillo() -> void:
	_ribbon(72.0, Color("#c9ced8", 0.9))
	for index: int in range(1, _solid_until(), 3):
		var side: Vector2 = _side(index)
		_batch.add_line(_line[index] - side * 71.0, _line[index] + side * 71.0, Color("#8d95a6"), 2.5)
	_ribbon(48.0, Palette.INK)
	_ribbon(45.0, Color("#b52f45"))
	for shift: float in [-37.0, 37.0]:
		_ribbon(2.6, Color("#f0bd3c"), 0.0, shift)
	for index: int in range(4, _solid_until(), 6):
		_batch.add_fan(_line[index], _oval(_line[index], Vector2(10.0, 8.0), 4), Color("#d9566a"))


func _mouth_shade() -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var widths: PackedFloat32Array = PackedFloat32Array()
	var colors: PackedColorArray = PackedColorArray()
	for index: int in range(mini(_line.size(), int(DARK_LENGTH / STEP))):
		points.append(_line[index])
		widths.append(74.0)
		colors.append(Color(Palette.INK, 0.96 * (1.0 - float(index) * STEP / DARK_LENGTH)))
	_batch.add_ribbon(points, widths, colors)


func _oval(center: Vector2, reach: Vector2, sides: int = 9) -> PackedVector2Array:
	return SolidModel.oval(center, reach, sides)
