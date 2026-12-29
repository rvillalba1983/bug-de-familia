class_name LandStructures
extends StructureKit
## Estructuras de las zonas de campo: roca, tierra, setas, dientes, cera y papel (ADR 0108).

const RED_ROCK: Array[Color] = [Color("#a4552f"), Color("#c8733c"), Color("#dd9150"), Color("#eab06c")]
const GREY_ROCK: Array[Color] = [Color("#7d7f8e"), Color("#989aa3"), Color("#b4b3b2")]
const HILL: Array[Color] = [Color("#7a5a35"), Color("#5f8a43"), Color("#74a550")]
const FIELD: Array[Color] = [Color("#8d7350"), Color("#a88d5f"), Color("#bfa873")]
const GUM: Color = Color("#d8677c")
const ENAMEL: Color = Color("#f2e6cb")
const GOLD: Color = Color("#eab22f")
const WAX: Array[Color] = [Color("#d99a2b"), Color("#e8b445"), Color("#c4832a")]
const FOLDS: Array[Color] = [Color("#e0d8bd"), Color("#b9c6de"), Color("#deb9a2"), Color("#bdb2dc")]


## Cañón del Eco: mesetas de roca a vetas y bocas de piedra que devuelven la voz.
func _canon() -> void:
	if size.x < 400.0:
		_mountain(Rect2(Vector2.ZERO, size), size.y * 0.62, RED_ROCK[0], RED_ROCK[2])
		_rock(size.x * 0.2, size.y - 26.0, 30.0, 34.0, RED_ROCK[1])
		_echo_mouth(size.x * 0.74, size.y - 40.0, 0.0)
		return
	var top: Rect2 = _terraces(4 if minf(size.x, size.y) > 380.0 else 3, 26.0, 46.0, RED_ROCK)
	var level: float = 104.0 if minf(size.x, size.y) > 380.0 else 78.0
	_weather(top, level, RED_ROCK[3])
	_scatter(top.grow(-34.0), 190.0, func(at: Vector2) -> void:
		var kind: float = rng.randf()
		if kind < 0.45:
			_rock(at.x, at.y, _r(34.0, 62.0), _r(40.0, 84.0), RED_ROCK[2], level)
		elif kind < 0.72:
			_echo_mouth(at.x, at.y, level)
		elif kind < 0.84:
			_cactus(at.x, at.y, level)
	)
	var x: float = 70.0
	while x < size.x - 60.0:
		_rock(x, size.y - _r(12.0, 20.0), _r(15.0, 26.0), _r(18.0, 34.0), RED_ROCK[1])
		x += _r(110.0, 210.0)


func _echo_mouth(x: float, y: float, z: float) -> void:
	_rock(x, y, 52.0, 82.0, RED_ROCK[1], z)
	model.add_disc(Vector3(x, z + 32.0, y + 34.0), Vector2(22.0, 17.0), Palette.INK)
	model.add_disc(Vector3(x, z + 25.0, y + 34.6), Vector2(11.0, 6.0), Color("#c2455c"), 0.0, false)


func _cactus(x: float, y: float, z: float) -> void:
	_tube(x, y, 11.0, z, 58.0, LEAF, 0.85, 8)
	model.add_rod(Vector3(x, z + 26.0, y), Vector3(x + 24.0, z + 30.0, y), 11.0, LEAF)
	model.add_rod(Vector3(x + 24.0, z + 26.0, y), Vector3(x + 24.0, z + 50.0, y), 11.0, LEAF)


## Atajo de las Esporas: laderas con raíces y setas enormes.
func _atajo() -> void:
	var top: Rect2 = _terraces(3, 24.0, 40.0, HILL)
	_weather(top, 72.0, HILL[2])
	_scatter(top.grow(-14.0), 118.0, func(at: Vector2) -> void:
		if rng.randf() < 0.6:
			_mushroom(at.x, at.y, _r(26.0, 50.0), _r(34.0, 66.0), _pick(CAPS), 72.0)
		else:
			_bush(at.x, at.y, _r(20.0, 34.0), HILL[2].darkened(0.1), 72.0)
	)
	var x: float = 40.0
	while x < size.x - 40.0:
		var front: float = size.y - 10.0
		if rng.randf() < 0.5:
			model.add_rod(Vector3(x, 40.0, front - 40.0), Vector3(x + _r(-20.0, 20.0), 0.0, front + 4.0), 9.0, EARTH.darkened(0.25))
		else:
			_mushroom(x, front - 8.0, _r(11.0, 18.0), _r(12.0, 22.0), _pick(CAPS))
		x += _r(60.0, 120.0)


## Paso de las Nueve: puerto de piedra con sus nueve escalones, contados y numerados.
func _paso() -> void:
	var top: Rect2 = _terraces(2, 27.0, 30.0, GREY_ROCK)
	_weather(top, 54.0, GREY_ROCK[1])
	# La sierra: picos nevados que se tapan unos a otros, y pinos en la falda.
	for part: Vector2 in _split(top.size.x, 170.0, 290.0):
		var deep: float = top.size.y * _r(0.72, 0.9)
		var base: Rect2 = Rect2(top.position.x + part.x - 14.0, top.position.y, part.y + 28.0, deep)
		base = base.intersection(Rect2(0.0, 0.0, size.x, size.y))
		_mountain(base, minf(base.get_center().y + 20.0, _r(110.0, 190.0)), GREY_ROCK[0].lerp(GREY_ROCK[1], rng.randf()), Color("#f4f6fb"), 52.0)
	var x: float = top.position.x + 20.0
	while x < top.end.x - 20.0:
		if rng.randf() < 0.7:
			_pine(x, top.end.y - _r(4.0, 22.0), 54.0)
		else:
			_rock(x, top.end.y - 10.0, _r(18.0, 28.0), _r(20.0, 34.0), GREY_ROCK[1], 54.0)
		x += _r(52.0, 100.0)
	if size.x < 340.0 or size.y < 240.0:
		return
	var left: float = size.x * _r(0.3, 0.6)
	var wide: float = 110.0
	for step: int in range(9):
		var y: float = size.y - 72.0 + float(step) * 7.8
		_box(left, y, wide, 8.0, 0.0, 57.0 - float(step) * 6.0, Color("#c9c4b4"), Color("#e4dfcd"))
	_sign(left + wide + 14.0, size.y - 8.0, 46.0, 34.0, 28.0, Palette.OBRA)


func _pine(x: float, y: float, z: float) -> void:
	_tube(x, y, 7.0, z, 18.0, EARTH.darkened(0.3), 0.9, 6)
	for level: int in range(3):
		var radius: float = 30.0 - 8.0 * float(level)
		model.add_prism(SolidModel.oval(Vector2(x, y), Vector2(radius, radius * 0.75), 8), z + 14.0 + 20.0 * float(level), 30.0, Color("#2c7a5c"), Color("#4aa57c"), Vector2(0.12, 0.12))


## Valle de las Esquinas: bancales cortados a escuadra, con huertos en ángulo recto.
func _valle() -> void:
	var top: Rect2 = _terraces(3, 25.0, 34.0, FIELD, true)
	var ground: Rect2 = top
	_weather(top, 75.0, FIELD[2])
	if ground.size.x < 130.0:
		_right_hut(ground.get_center() - Vector2(36.0, 26.0))
		return
	var crops: Array[Color] = [Color("#6fae3f"), Color("#d8a93a"), Color("#4c9a74"), Color("#b4603f")]
	for part: Vector2 in _split(ground.size.x, 120.0, 210.0):
		var plot: Rect2 = Rect2(ground.position.x + part.x + 7.0, ground.position.y, part.y - 14.0, ground.size.y)
		var crop: Color = _pick(crops)
		if rng.randf() < 0.22:
			_right_hut(plot.position + Vector2(12.0, plot.size.y * 0.3))
			continue
		model.add_decal(SolidModel.corners(plot), 75.0, EARTH.darkened(0.2), 0.0, true)
		var y: float = plot.position.y + 10.0
		while y < plot.end.y - 16.0:
			_box(plot.position.x + 7.0, y, plot.size.x - 14.0, 13.0, 75.0, 13.0, crop, crop.lightened(0.15))
			y += 28.0


## Caseta sin una sola curva, con la escuadra al lado para demostrarlo.
func _right_hut(at: Vector2) -> void:
	_box(at.x, at.y, 72.0, 50.0, 75.0, 46.0, Color("#d8c9a4"))
	_box(at.x - 4.0, at.y - 4.0, 80.0, 58.0, 121.0, 8.0, Color("#b4603f"))
	_panel(at.x + 9.0, 75.0, 20.0, 31.0, at.y + 50.0, Color("#6a4630"), 0.0, true)
	_panel(at.x + 42.0, 92.0, 18.0, 18.0, at.y + 50.0, Color("#ffd873"), 0.8, true)
	_set_square(at.x + 50.0, at.y + 66.0, 75.0)


## Escuadra de medir los noventa grados, apoyada de pie.
func _set_square(x: float, y: float, z: float) -> void:
	model.add_sheet(PackedVector3Array([Vector3(x, z, y), Vector3(x + 66.0, z, y), Vector3(x, z + 66.0, y)]), Palette.OBRA, 0.0, true)
	model.add_sheet(PackedVector3Array([Vector3(x + 13.0, z + 11.0, y + 1.5), Vector3(x + 38.0, z + 11.0, y + 1.5), Vector3(x + 13.0, z + 36.0, y + 1.5)]), Palette.INK)


## Camino de los Dientes: encías con muelas enormes, alguna de oro y alguna mellada.
func _camino() -> void:
	model.add_prism(_rough(Rect2(Vector2.ZERO, size), 80.0, 20.0), 0.0, 22.0, GUM.darkened(0.2), GUM, Vector2(0.93, 0.96))
	var inner: Rect2 = Rect2(22.0, 46.0, size.x - 44.0, size.y - 74.0)
	var rows: int = maxi(1, int(inner.size.y / 165.0))
	var deep: float = inner.size.y / float(rows)
	for row: int in range(rows):
		var columns: int = 2 if (row + index) % 2 == 0 else 3
		var wide: float = inner.size.x / float(columns)
		for column: int in range(columns):
			var x: float = inner.position.x + wide * float(column) + 9.0
			var y: float = inner.position.y + deep * float(row) + deep * 0.24
			model.add_dome(Vector2(x + wide * 0.45, y + deep * 0.36), Vector2(wide * 0.52, deep * 0.38), 20.0, 22.0, GUM.lightened(0.08))
			var kind: float = rng.randf()
			if kind < 0.12:
				_tooth(x, y, wide - 18.0, deep * 0.6, _r(92.0, 112.0), GOLD, 22.0)
			elif kind < 0.24:
				_stump(x, y, wide - 18.0, deep * 0.6)
			else:
				_tooth(x, y, wide - 18.0, deep * 0.6, _r(88.0, 122.0), ENAMEL.darkened(_r(0.0, 0.12)), 22.0)


## Muela partida, con caries y un cartelito de peaje.
func _stump(x: float, y: float, w: float, d: float) -> void:
	var outline: PackedVector2Array = _rough(Rect2(x, y, w, d), 40.0, 12.0)
	model.add_prism(outline, 22.0, 34.0, ENAMEL.darkened(0.16), ENAMEL.darkened(0.05))
	model.add_decal(SolidModel.oval(Vector2(x + w * 0.5, y + d * 0.5), Vector2(w, d) * 0.24, 9), 56.0, Color("#6a4630"))
	_box(x + w * 0.3, y + d - 6.0, w * 0.4, 7.0, 26.0, 24.0, Palette.OBRA)


## Cementerio de Robots: tumbas de chapa con flores, velas y algún brazo que asoma.
func _cementerio() -> void:
	var stone: Color = _pick([Color("#8d93a8"), Color("#a39a92"), Color("#7f9a94")])
	model.add_prism(_rough(Rect2(Vector2.ZERO, size), 60.0, 9.0), 0.0, 8.0, EARTH.darkened(0.3), Color("#7c6c55"))
	_box(24.0, 96.0, size.x - 48.0, size.y - 122.0, 6.0, 16.0, stone.darkened(0.1), stone)
	_box(18.0, 62.0, size.x - 36.0, 32.0, 6.0, 14.0, stone.darkened(0.2))
	var kind: int = index % 4
	var middle: float = size.x * 0.5
	if kind == 0:
		_box(38.0, 66.0, size.x - 76.0, 22.0, 20.0, 64.0, stone)
		model.add_prism(SolidModel.oval(Vector2(middle, 77.0), Vector2(size.x * 0.5 - 38.0, 11.0), 10), 84.0, 16.0, stone, stone.lightened(0.12), Vector2(0.5, 1.0))
	elif kind == 1:
		_gear(middle, 78.0, 62.0, 40.0, stone.lightened(0.08))
	elif kind == 2:
		_robot_head(middle - 36.0, 58.0, 72.0, 20.0, stone.lightened(0.1))
	else:
		# Una pila gastada, por si alguien le tiene fe a la recarga.
		_tube(middle, 77.0, 26.0, 20.0, 66.0, stone, 1.0, 12)
		_tube(middle, 77.0, 26.4, 62.0, 14.0, Color("#c8324a"), 1.0, 12)
		_tube(middle, 77.0, 9.0, 86.0, 9.0, STEEL, 1.0, 8)
	if kind != 1 and kind != 2:
		_panel(middle - 22.0, 44.0, 44.0, 6.0, 89.0, Palette.INK)
		_panel(middle - 14.0, 32.0, 28.0, 5.0, 89.0, Palette.INK)
	if rng.randf() < 0.45:
		_robot_arm(Vector3(middle + 16.0, 18.0, 176.0), Vector3(middle + _r(-4.0, 30.0), 66.0, 170.0), 13.0, _pick([Palette.OXIDO, STEEL, Palette.OBRA]))
	for candle: float in [38.0, size.x - 38.0]:
		_tube(candle, 112.0, 6.0, 22.0, 15.0, Palette.HUESO, 0.9, 7)
		model.add_disc(Vector3(candle, 42.0, 113.0), Vector2(4.0, 7.0), Palette.BUTANO, 1.0, false, 7)
	model.add_light(Vector3(38.0, 40.0, 112.0), 60.0, Palette.BUTANO)
	for flower: int in range(5):
		var at: Vector2 = Vector2(middle - 30.0 + 15.0 * float(flower), size.y - 46.0 + _r(-7.0, 7.0))
		model.add_rod(Vector3(at.x, 22.0, at.y), Vector3(at.x + _r(-4.0, 4.0), 38.0, at.y), 3.0, LEAF, false)
		model.add_dome(at, Vector2(8.0, 7.0), 36.0, 9.0, _pick(CAPS), 7)


## Colmena Fúngica: celdas de cera llenas de miel y repisas de hongos.
func _colmena() -> void:
	_pad(WAX[2].darkened(0.25), 8.0, true)
	var step: float = 62.0
	var rows: int = maxi(1, int((size.y - 34.0) / (step * 0.74)))
	var columns: int = maxi(1, int((size.x - 8.0) / step))
	var wide: float = (size.x - 8.0) / (float(columns) + (0.5 if rows > 1 else 0.0))
	var deep: float = (size.y - 26.0) / float(rows)
	for row: int in range(rows):
		for column: int in range(columns):
			var at: Vector2 = Vector2(4.0 + wide * (float(column) + 0.5 + 0.5 * float(row % 2)), 24.0 + deep * (float(row) + 0.5))
			var high: float = minf(_r(44.0, 96.0), at.y - deep * 0.5 + OVERHANG)
			var wax: Color = _pick(WAX)
			var cell: PackedVector2Array = _hexagon(at, Vector2(wide * 0.56, deep * 0.62))
			model.add_prism(cell, 6.0, high, wax, wax.lightened(0.18))
			var full: bool = rng.randf() < 0.55
			model.add_decal(_hexagon(at, Vector2(wide * 0.38, deep * 0.42)), high + 6.0, Color("#ffb21f") if full else Color("#6b3d16"), 0.7 if full else 0.0, true)
			if full and rng.randf() < 0.3:
				model.add_light(Vector3(at.x, high, at.y), 80.0, Color("#ffb21f"))
			if rng.randf() < 0.2:
				_mushroom(at.x + _r(-8.0, 8.0), at.y + deep * 0.2, _r(16.0, 27.0), _r(14.0, 30.0), _pick(CAPS), high + 6.0)


static func _hexagon(center: Vector2, reach: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for corner: int in range(6):
		points.append(center + Vector2.from_angle(TAU * (float(corner) + 0.5) / 6.0) * reach)
	return points


## Cumbre de los Pliegues: picos de papel sellado, uno contra otro.
func _cumbre() -> void:
	_pad(FOLDS[1].darkened(0.18), 8.0)
	if size.x >= size.y:
		for part: Vector2 in _split(size.x, 110.0, 190.0):
			_paper_peak(Rect2(part.x, 26.0, part.y, size.y - 30.0), _r(70.0, 124.0))
	else:
		for part: Vector2 in _split(size.y, 105.0, 170.0):
			_paper_peak(Rect2(4.0, part.x + 8.0, size.x - 8.0, part.y - 6.0), _r(64.0, 108.0))


func _paper_peak(area: Rect2, high: float) -> void:
	var paper: Color = _pick(FOLDS)
	var tip: Vector2 = Vector2(area.position.x + area.size.x * _r(0.32, 0.68), area.position.y + area.size.y * _r(0.42, 0.6))
	var rise: float = minf(high, tip.y + OVERHANG)
	var marks: PackedVector2Array = SolidModel.corners(area)
	var peak: Vector3 = Vector3(tip.x, rise, tip.y)
	# Cada cara se dobla por la mitad: una hoja en claro y otra en sombra.
	for side: int in range(4):
		var from: Vector3 = Vector3(marks[side].x, 6.0, marks[side].y)
		var to: Vector3 = Vector3(marks[(side + 1) % 4].x, 6.0, marks[(side + 1) % 4].y)
		var fold: Vector3 = from.lerp(to, _r(0.35, 0.65))
		model.add_leaf(PackedVector3Array([from, fold, peak]), paper)
		model.add_leaf(PackedVector3Array([fold, to, peak]), paper.darkened(0.1))
	if rng.randf() < 0.4:
		var at: Vector3 = Vector3(tip.x, 0.0, area.end.y).lerp(peak, 0.36)
		model.add_disc(Vector3(at.x, at.y + 6.0, at.z + 4.0), Vector2(13.0, 11.0), Color("#c8324a"), 0.0, true, 10)
	elif rng.randf() < 0.5:
		model.add_rod(peak, peak + Vector3(0.0, 24.0, 0.0), 3.5, WOOD)
		model.add_sheet(PackedVector3Array([peak + Vector3(0.0, 24.0, 0.0), peak + Vector3(24.0, 17.0, 0.0), peak + Vector3(0.0, 9.0, 0.0)]), _pick(CLOTHS))


## Sendero del Pliegue: las casas del medio, dobladas en papel y con su buzón y su seto.
func _sendero() -> void:
	_pad(HILL[1], 7.0, true)
	if size.x > size.y:
		for part: Vector2 in _split(size.x, 150.0, 200.0):
			_paper_house(part.x + 20.0, 34.0, part.y - 60.0, size.y - 60.0)
			_bush(part.x + part.y - 22.0, size.y - 30.0, 22.0)
		return
	for part: Vector2 in _split(size.y, 165.0, 215.0):
		_bush(24.0, part.x + 40.0, 22.0)
		_bush(size.x - 26.0, part.x + 46.0, 24.0, LEAF.darkened(0.12))
		_paper_house(26.0, part.x + 52.0, size.x - 56.0, 62.0)
		var bed: float = part.x + 146.0
		while bed < part.x + part.y - 4.0 and bed < size.y - 12.0:
			for flower: int in range(5):
				var at: Vector2 = Vector2(22.0 + (size.x - 44.0) * float(flower) / 4.0 + _r(-6.0, 6.0), bed)
				model.add_rod(Vector3(at.x, 7.0, at.y), Vector3(at.x, 18.0, at.y), 3.0, LEAF, false)
				model.add_dome(at, Vector2(8.0, 6.0), 16.0, 9.0, _pick(CAPS), 7)
			bed += 24.0
		_box(size.x - 27.0, part.x + 118.0, 5.0, 5.0, 0.0, 26.0, WOOD)
		_box(size.x - 35.0, part.x + 114.0, 21.0, 13.0, 26.0, 15.0, _pick(CLOTHS))


func _paper_house(x: float, y: float, w: float, d: float) -> void:
	var paper: Color = _pick(FOLDS)
	var roof: Color = _pick(CLOTHS)
	_box(x, y, w, d, 5.0, 50.0, paper)
	var area: Rect2 = Rect2(x - 6.0, y - 5.0, w + 12.0, d + 10.0)
	model.add_prism(SolidModel.corners(area), 55.0, 40.0, roof, roof.lightened(0.1), Vector2(1.0, 0.03))
	_panel(x + w * 0.5 - 11.0, 5.0, 22.0, 32.0, y + d, roof.darkened(0.3), 0.0, true)
	for side: float in [0.16, 0.84]:
		_panel(x + w * side - 9.0, 23.0, 18.0, 17.0, y + d, Color("#ffd873"), 0.8, true)
	model.add_light(Vector3(x + w * 0.5, 30.0, y + d), 85.0, Color("#ffd873"))


## Asamblea de las Esporas: gradas de madera con delegados seta y sus papeletas.
func _asamblea() -> void:
	_pad(Color("#6d7a3c"), 8.0, true)
	var wood: Color = Color("#8f5f3a")
	if size.x >= size.y:
		_box(8.0, 34.0, size.x - 16.0, 44.0, 6.0, 40.0, wood)
		_seats(Vector2(40.0, 58.0), Vector2(size.x - 40.0, 58.0), 46.0)
		_box(8.0, 78.0, size.x - 16.0, 48.0, 6.0, 18.0, wood.lightened(0.08))
		_seats(Vector2(72.0, 104.0), Vector2(size.x - 60.0, 104.0), 24.0)
		return
	for part: Vector2 in _split(size.y - 20.0, 90.0, 130.0):
		var y: float = part.x + 16.0
		_box(size.x * 0.5 - 24.0, y, 48.0, part.y - 6.0, 6.0, 40.0, wood)
		for x: float in [8.0, size.x * 0.5 + 24.0]:
			_box(x, y + 8.0, size.x * 0.5 - 32.0, part.y - 14.0, 6.0, 18.0, wood.lightened(0.08))
		_mushroom(size.x * 0.5, y + part.y * 0.36, _r(20.0, 27.0), _r(18.0, 30.0), _pick(CAPS), 46.0)
		if rng.randf() < 0.75:
			_mushroom(28.0, y + part.y * 0.62, _r(14.0, 19.0), _r(14.0, 22.0), _pick(CAPS), 24.0)
		if rng.randf() < 0.75:
			_mushroom(size.x - 28.0, y + part.y * 0.62, _r(14.0, 19.0), _r(14.0, 22.0), _pick(CAPS), 24.0)
		if rng.randf() < 0.3:
			_ballot(size.x * 0.5 - 14.0, y + part.y - 38.0, 46.0)


func _seats(from: Vector2, to: Vector2, z: float) -> void:
	var count: int = maxi(1, int(from.distance_to(to) / 74.0))
	for number: int in range(count + 1):
		var at: Vector2 = from.lerp(to, float(number) / float(count))
		if rng.randf() < 0.16:
			_ballot(at.x - 14.0, at.y - 10.0, z)
		else:
			_mushroom(at.x, at.y, _r(18.0, 27.0), _r(17.0, 32.0), _pick(CAPS), z)


func _ballot(x: float, y: float, z: float) -> void:
	_box(x, y, 30.0, 24.0, z, 30.0, PAPER)
	_panel(x + 7.0, z + 11.0, 16.0, 5.0, y + 24.0, Palette.MOHO_OSCURO)
	_box(x + 9.0, y + 9.0, 13.0, 4.0, z + 30.0, 12.0, Color.WHITE)
