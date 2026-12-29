class_name PassageStructures
extends RoomStructures
## Lo que hay a los lados de cada tipo de paso entre zonas y el portal del borde (ADR 0109).
## Las piezas sueltas ocupan un hueco pequeño (unos 100 × 70); el portal, el ancho de la salida.

const STONE: Color = Color("#b3aa9a")
const PIPE: Color = Color("#4f9a78")
const IRON: Color = Color("#4b4a63")
const GUM_PINK: Color = Color("#d8677c")
const CONCRETE: Color = Color("#9a98a6")
const CAVE: Color = Color("#6f6276")
## Fondo del portal y media anchura del hueco por el que se sale.
const GATE_DEEP: float = 56.0
const GAP: float = 66.0
const FLANK: float = 98.0

var _edge: String = "north"
## Partes del portal pendientes de ordenar: borde sur, altura y cómo se dibuja.
var _parts: Array[Array] = []


## `style` es el del corredor; `rect`, la salida; `edge`, el borde del mapa.
func build_gate(style: String, rect: Rect2, edge: String) -> SolidModel:
	size = rect.size
	_edge = edge
	rng.seed = hash(rect)
	call("_gate_" + style)
	_parts.sort_custom(func(one: Array, two: Array) -> bool:
		return one[0] < two[0] if not is_equal_approx(one[0], two[0]) else one[1] < two[1])
	for part: Array in _parts:
		(part[2] as Callable).call()
	return model


# --- Piezas de los lados ---


func _tunel() -> void:
	_pad(Color("#7d7886"), 5.0, true)
	if rng.randf() < 0.45:
		_box(6.0, size.y - 40.0, size.x - 12.0, 24.0, 5.0, 32.0, CONCRETE)
		for stripe: int in range(int((size.x - 20.0) / 26.0)):
			_panel(12.0 + 26.0 * float(stripe), 10.0, 13.0, 20.0, size.y - 16.0, Palette.OBRA)
		_lamp(size.x * 0.5, size.y - 28.0, 34.0, Palette.BUTANO, 37.0)
		return
	for plank: int in range(5):
		_box(_r(6.0, 14.0), size.y - 48.0 + 14.0 * float(plank % 3), size.x - 24.0, 13.0, 5.0 + (11.0 if plank > 2 else 0.0), 11.0, WOOD.darkened(_r(0.1, 0.3)))
	_rock(size.x * 0.7, size.y * 0.4, 24.0, 40.0, CONCRETE)


func _cueva() -> void:
	_rock(size.x * 0.3, size.y * 0.55, size.x * 0.3, _r(44.0, 66.0), CAVE)
	_rock(size.x * 0.68, size.y * 0.5, size.x * 0.32, _r(56.0, 80.0), CAVE.lightened(0.06))
	for spike: int in range(3):
		var at: Vector2 = Vector2(size.x * (0.18 + 0.32 * float(spike)), size.y - _r(10.0, 18.0))
		_tube(at.x, at.y, _r(9.0, 14.0), 0.0, _r(26.0, 48.0), CAVE.lightened(0.16), 0.12, 7)
	var glow: Vector2 = Vector2(size.x * _r(0.4, 0.6), size.y - 8.0)
	_mushroom(glow.x, glow.y, 13.0, 15.0, Palette.CIAN)
	model.add_light(Vector3(glow.x, 18.0, glow.y), 90.0, Palette.CIAN)


func _escalera() -> void:
	_box(2.0, 8.0, size.x - 4.0, size.y - 10.0, 0.0, 20.0, STONE.darkened(0.1), STONE)
	var middle: Vector2 = Vector2(size.x * 0.5, size.y * 0.55)
	match rng.randi_range(0, 2):
		0:
			_box(middle.x - 17.0, middle.y - 14.0, 34.0, 28.0, 20.0, 26.0, STONE.lightened(0.06))
			_tube(middle.x, middle.y, 12.0, 46.0, 16.0, Color("#c0683c"), 1.5, 10)
			_bush(middle.x, middle.y, 17.0, LEAF, 60.0)
		1:
			_tube(middle.x, middle.y, 18.0, 20.0, _r(26.0, 54.0), STONE.lightened(0.1), 0.9, 10)
			_rock(size.x * 0.2, size.y - 18.0, 13.0, 14.0, STONE, 20.0)
		_:
			_lamp(middle.x, middle.y, 56.0, Palette.OBRA, 20.0)


func _puente() -> void:
	model.add_prism(_rough(Rect2(Vector2.ZERO, size), 40.0, 9.0), 0.0, 10.0, EARTH.darkened(0.25), LEAF.darkened(0.12))
	for reed: int in range(9):
		var at: Vector2 = Vector2(_r(12.0, size.x - 12.0), 14.0 + (size.y - 24.0) * float(reed) / 9.0)
		var top: float = _r(38.0, 62.0)
		model.add_rod(Vector3(at.x, 8.0, at.y), Vector3(at.x + _r(-7.0, 7.0), top, at.y), 3.4, LEAF.lightened(0.05), false)
		if reed % 2 == 0:
			_tube(at.x, at.y, 5.0, top - 12.0, 19.0, Color("#7a4a2c"), 0.8, 7)
	if rng.randf() < 0.5:
		_rock(size.x * 0.7, size.y - 16.0, 18.0, 20.0, CONCRETE)
	else:
		_tube(size.x * 0.3, size.y - 14.0, 9.0, 0.0, 44.0, WOOD, 0.9, 8)
		_tube(size.x * 0.3, size.y - 14.0, 10.5, 28.0, 7.0, Color("#ecd9a6"), 1.0, 8)


func _tuberia() -> void:
	_pad(Color("#5f6b5a"), 5.0, true)
	if rng.randf() < 0.5:
		model.add_rod(Vector3(4.0, 24.0, size.y * 0.55), Vector3(size.x - 4.0, 24.0, size.y * 0.55), 34.0, PIPE)
		for ring: float in [0.14, 0.86]:
			model.add_rod(Vector3(size.x * ring - 6.0, 24.0, size.y * 0.55), Vector3(size.x * ring + 6.0, 24.0, size.y * 0.55), 44.0, PIPE.darkened(0.2))
		_gear(size.x * 0.5, size.y * 0.62, 62.0, 17.0, Color("#d8412f"))
		return
	for barrel: int in range(3):
		var at: Vector2 = Vector2(size.x * [0.28, 0.72, 0.5][barrel], size.y * [0.42, 0.46, 0.74][barrel])
		_tube(at.x, at.y, 19.0, 5.0, 40.0, [PIPE, Palette.OXIDO, Palette.OBRA][barrel], 1.0, 11)
		_tube(at.x, at.y, 20.0, 20.0, 5.0, Palette.INK, 1.0, 11)
		model.add_decal(SolidModel.oval(at, Vector2(12.0, 9.0), 10), 45.0, Color("#9fe03a"), 0.7)


func _verja() -> void:
	_pad(Color("#6a6670"), 8.0)
	var y: float = size.y * 0.62
	if rng.randf() < 0.35:
		_box(size.x * 0.5 - 22.0, y - 8.0, 44.0, 16.0, 8.0, 40.0, STONE.darkened(0.08))
		model.add_prism(SolidModel.oval(Vector2(size.x * 0.5, y), Vector2(22.0, 8.0), 10), 48.0, 11.0, STONE, STONE.lightened(0.1), Vector2(0.5, 1.0))
		_panel(size.x * 0.5 - 13.0, 32.0, 26.0, 4.0, y + 8.0, Palette.INK)
		_bush(16.0, y + 8.0, 15.0, LEAF.darkened(0.25), 8.0)
		_bush(size.x - 18.0, y + 8.0, 17.0, LEAF.darkened(0.25), 8.0)
		return
	for post: float in [9.0, size.x - 9.0]:
		_box(post - 8.0, y - 8.0, 16.0, 16.0, 8.0, 50.0, STONE.darkened(0.12), STONE)
		model.add_dome(Vector2(post, y), Vector2(9.0, 7.0), 58.0, 12.0, STONE, 8)
	for rail: float in [18.0, 44.0]:
		model.add_rod(Vector3(16.0, rail, y), Vector3(size.x - 16.0, rail, y), 4.0, IRON)
	var x: float = 26.0
	while x < size.x - 20.0:
		model.add_rod(Vector3(x, 8.0, y), Vector3(x, 56.0, y), 4.0, IRON)
		model.add_sheet(PackedVector3Array([Vector3(x - 5.0, 55.0, y + 2.0), Vector3(x + 5.0, 55.0, y + 2.0), Vector3(x, 67.0, y + 2.0)]), IRON.lightened(0.15))
		x += 12.0


func _boca() -> void:
	model.add_prism(_rough(Rect2(Vector2.ZERO, size), 40.0, 9.0), 0.0, 16.0, GUM_PINK.darkened(0.22), GUM_PINK, Vector2(0.9, 0.9))
	var count: int = 2 if size.x < 112.0 else 3
	var wide: float = (size.x - 20.0) / float(count)
	for number: int in range(count):
		var tone: Color = Color("#eab22f") if rng.randf() < 0.15 else Color("#f2e6cb").darkened(_r(0.0, 0.14))
		_tooth(12.0 + wide * float(number), size.y * _r(0.3, 0.42), wide - 6.0, size.y * 0.42, _r(38.0, 60.0), tone, 15.0)


func _cinta() -> void:
	_pad(Color("#77706a"), 5.0)
	match rng.randi_range(0, 2):
		0:
			_crate(8.0, size.y * 0.3, 40.0, 5.0)
			_crate(size.x - 50.0, size.y * 0.36, 36.0, 5.0)
			_crate(size.x * 0.5 - 22.0, size.y * 0.3, 32.0, 37.0, WOOD.lightened(0.1))
		1:
			_box(12.0, size.y * 0.3, size.x - 24.0, size.y * 0.42, 5.0, 38.0, Palette.BUTANO.darkened(0.1))
			_gear(size.x * 0.34, size.y * 0.74, 26.0, 17.0, STEEL)
			_panel(size.x * 0.6, 18.0, 20.0, 15.0, size.y * 0.72, Color("#4be08a"), 1.0, true)
			_tube(size.x * 0.75, size.y * 0.45, 9.0, 43.0, 26.0, IRON, 1.0, 8)
		_:
			_robot_head(12.0, size.y * 0.42, 36.0, 5.0, _pick(TownStructures.SCRAP), true)
			_robot_head(size.x - 46.0, size.y * 0.36, 34.0, 5.0, _pick(TownStructures.SCRAP))


func _pasillo() -> void:
	_pad(Color("#8f98aa"), 6.0)
	match rng.randi_range(0, 2):
		0:
			_plant_pot(size.x * 0.27, size.y * 0.6)
			_plant_pot(size.x * 0.73, size.y * 0.6)
		1:
			_armchair(6.0, size.y * 0.5 - 14.0, _pick(CLOTHS))
			_armchair(size.x - 50.0, size.y * 0.5 - 14.0, _pick(CLOTHS))
		_:
			for post: float in [0.16, 0.84]:
				_tube(size.x * post, size.y * 0.66, 11.0, 6.0, 5.0, Color("#eab22f"), 0.8, 10)
				_tube(size.x * post, size.y * 0.66, 4.0, 11.0, 40.0, Color("#eab22f"), 1.0, 7)
				model.add_dome(Vector2(size.x * post, size.y * 0.66), Vector2(7.0, 6.0), 50.0, 9.0, Color("#eab22f"), 8)
			var low: Vector3 = Vector3(size.x * 0.5, 30.0, size.y * 0.66)
			for post: float in [0.16, 0.84]:
				model.add_rod(Vector3(size.x * post, 46.0, size.y * 0.66), low, 6.0, Color("#b52f45"))


# --- Portal: `u` va a lo ancho de la salida y `v`, desde el borde del mapa hacia dentro ---


func _spot(u: float, v: float) -> Vector2:
	var middle: Vector2 = size * 0.5
	match _edge:
		"north":
			return Vector2(middle.x + u, v)
		"south":
			return Vector2(middle.x - u, size.y - v)
		"west":
			return Vector2(v, middle.y - u)
	return Vector2(size.x - v, middle.y + u)


func _area(u: float, v: float, wide: float, deep: float) -> Rect2:
	var one: Vector2 = _spot(u, v)
	return Rect2(one, Vector2.ZERO).expand(_spot(u + wide, v + deep))


func _part(area: Rect2, z: float, draw: Callable) -> void:
	_parts.append([area.end.y, z, draw])


func _slab(u: float, v: float, wide: float, deep: float, z: float, h: float, color: Color, cap: Color = Color.TRANSPARENT) -> void:
	var area: Rect2 = _area(u, v, wide, deep)
	_part(area, z, func() -> void: model.add_box(area, z, h, color, cap))


## Algo redondo o suelto en un punto del portal. `put` recibe el centro.
func _stand(u: float, v: float, z: float, put: Callable) -> void:
	var at: Vector2 = _spot(u, v)
	_parts.append([at.y + 14.0, z, put.bind(at)])


## Cartelón o cortina que mira hacia dentro del mapa: `low` y `high` son alturas.
func _hang(u: float, wide: float, v: float, low: float, high: float, color: Color, glow: float = 0.0) -> void:
	var from: Vector2 = _spot(u, v)
	var to: Vector2 = _spot(u + wide, v)
	var sheet: PackedVector3Array = PackedVector3Array([
		Vector3(from.x, low, from.y), Vector3(to.x, low, to.y), Vector3(to.x, high, to.y), Vector3(from.x, high, from.y),
	])
	# En el borde sur se ve por detrás: desde arriba lo taparía el propio portal.
	var is_back: bool = _edge == "south"
	_parts.append([maxf(from.y, to.y) + 0.5, low, func() -> void: model.add_sheet(sheet, color, glow, not is_back, is_back)])


func _gate_sendero() -> void:
	pass


func _gate_tunel() -> void:
	for side: float in [-1.0, 1.0]:
		_slab(GAP if side > 0.0 else -GAP - FLANK, 0.0, FLANK, GATE_DEEP, 0.0, 46.0, CONCRETE, CONCRETE.lightened(0.1))
		_stand(side * (GAP + 22.0), GATE_DEEP * 0.5, 46.0, func(at: Vector2) -> void: _lamp(at.x, at.y, 14.0, Palette.BUTANO, 46.0))
	_slab(-GAP - 14.0, 0.0, 2.0 * GAP + 28.0, 30.0, 46.0, 18.0, CONCRETE.lightened(0.05))
	for stripe: int in range(5):
		_hang(-GAP + 4.0 + 27.0 * float(stripe), 14.0, 31.0, 48.0, 61.0, Palette.OBRA)
	_hang(-GAP, 2.0 * GAP, 3.0, 0.0, 46.0, Palette.INK)


func _gate_cueva() -> void:
	for rock: Array in [[-138.0, 26.0, 46.0, 62.0], [138.0, 24.0, 46.0, 70.0], [-92.0, 30.0, 34.0, 54.0], [94.0, 32.0, 34.0, 48.0]]:
		_stand(rock[0], rock[1], 0.0, func(at: Vector2) -> void: _rock(at.x, at.y, rock[2], rock[3], CAVE))
	_hang(-GAP, 2.0 * GAP, 3.0, 0.0, 50.0, Palette.INK)
	_slab(-GAP - 16.0, 0.0, 2.0 * GAP + 32.0, 26.0, 46.0, 24.0, CAVE, CAVE.lightened(0.12))
	for spike: int in range(5):
		var u: float = -52.0 + 26.0 * float(spike)
		var from: Vector2 = _spot(u, 24.0)
		var low: float = _r(16.0, 30.0)
		_parts.append([from.y + 3.0, 40.0, func() -> void: model.add_loft(_disc_ring(from, 2.0, low), _disc_ring(from, 9.0, 48.0), CAVE.lightened(0.1), CAVE, true)])
	for glow: float in [-104.0, 108.0]:
		_stand(glow, GATE_DEEP + 2.0, 0.0, func(at: Vector2) -> void:
			_mushroom(at.x, at.y, 13.0, 14.0, Palette.CIAN)
			model.add_light(Vector3(at.x, 18.0, at.y), 100.0, Palette.CIAN)
		)


func _disc_ring(at: Vector2, radius: float, z: float) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	for point: Vector2 in SolidModel.oval(at, Vector2(radius, radius * 0.8), 7):
		result.append(Vector3(point.x, z, point.y))
	return result


func _gate_escalera() -> void:
	for side: float in [-1.0, 1.0]:
		_slab(GAP if side > 0.0 else -GAP - FLANK, 0.0, FLANK, GATE_DEEP - 14.0, 0.0, 38.0, STONE.darkened(0.08), STONE)
		_slab(side * (GAP + 18.0) - 18.0, GATE_DEEP - 36.0, 36.0, 36.0, 0.0, 52.0, STONE.lightened(0.06))
		_stand(side * (GAP + 18.0), GATE_DEEP - 18.0, 52.0, func(at: Vector2) -> void: model.add_dome(at, Vector2(15.0, 12.0), 52.0, 24.0, Color("#eab22f"), 10))
	for step: int in range(5):
		_slab(-GAP, 0.0, 2.0 * GAP, 52.0 - 10.0 * float(step), 7.0 * float(step), 7.0, STONE.lightened(0.04 * float(step % 2)), STONE.lightened(0.16))


func _gate_puente() -> void:
	for side: float in [-1.0, 1.0]:
		for deep: float in [10.0, GATE_DEEP]:
			_stand(side * 58.0, deep, 0.0, func(at: Vector2) -> void:
				_tube(at.x, at.y, 11.0, 0.0, 62.0, WOOD.darkened(0.1), 0.9, 9)
				_tube(at.x, at.y, 13.0, 40.0, 9.0, Color("#ecd9a6"), 1.0, 9)
				_tube(at.x, at.y, 12.0, 62.0, 6.0, WOOD.darkened(0.3), 0.6, 9)
			)
	for side: float in [-1.0, 1.0]:
		var near: Vector2 = _spot(side * 58.0, GATE_DEEP)
		var far: Vector2 = _spot(side * 58.0, 10.0)
		for z: float in [28.0, 46.0]:
			_parts.append([maxf(near.y, far.y) + 13.0, z, func() -> void: model.add_rod(Vector3(far.x, z, far.y), Vector3(near.x, z, near.y), 5.0, Color("#ecd9a6"))])
	_slab(-70.0, 5.0, 140.0, 9.0, 66.0, 11.0, WOOD)


func _gate_tuberia() -> void:
	for side: float in [-1.0, 1.0]:
		_slab(GAP + 10.0 if side > 0.0 else -GAP - FLANK, 0.0, FLANK - 10.0, GATE_DEEP - 10.0, 0.0, 42.0, Color("#8a5a48"), Color("#a87058"))
		for row: int in range(3):
			_hang((GAP + 14.0 if side > 0.0 else -GAP - FLANK + 6.0) + 9.0 * float(row % 2), FLANK - 34.0, GATE_DEEP - 9.0, 8.0 + 12.0 * float(row), 11.0 + 12.0 * float(row), Color("#5f3a30"))
	# El tubo: dos aros octogonales, uno en el borde y otro más ancho en la boca.
	_ring_of_pipe(0.0, 40.0, 76.0, PIPE)
	_ring_of_pipe(36.0, 20.0, 84.0, PIPE.darkened(0.18))
	_hang(-GAP, 2.0 * GAP, 3.0, 0.0, 50.0, Palette.INK)


## Media caña hecha de tablas rectas alrededor del hueco, abierta por abajo.
func _ring_of_pipe(v: float, deep: float, radius: float, color: Color) -> void:
	var angles: int = 6
	for part: int in range(angles):
		var one: Vector2 = Vector2.from_angle(PI * float(part) / float(angles)) * Vector2(radius, 64.0)
		var two: Vector2 = Vector2.from_angle(PI * float(part + 1) / float(angles)) * Vector2(radius, 64.0)
		var middle: Vector2 = (one + two) * 0.5
		var from: Vector2 = _spot(middle.x, v)
		var to: Vector2 = _spot(middle.x, v + deep)
		_parts.append([maxf(from.y, to.y) + middle.y * 0.1, middle.y, func() -> void: model.add_rod(Vector3(from.x, middle.y, from.y), Vector3(to.x, middle.y, to.y), 30.0, color.lightened(0.05 * float(part % 2)))])


func _gate_verja() -> void:
	for side: float in [-1.0, 1.0]:
		_slab(side * (GAP + 20.0) - 20.0, 4.0, 40.0, 40.0, 0.0, 56.0, STONE.darkened(0.1), STONE)
		_stand(side * (GAP + 20.0), 24.0, 56.0, func(at: Vector2) -> void: _lamp(at.x, at.y, 20.0, Palette.ACIDO, 56.0))
		var wall: float = GAP + 40.0 if side > 0.0 else -GAP - FLANK
		_slab(wall, 14.0, FLANK - 40.0, 18.0, 0.0, 34.0, STONE.darkened(0.18), STONE.darkened(0.05))
		# Las hojas, abiertas hacia dentro.
		for bar: int in range(5):
			var at: Vector2 = _spot(side * (GAP - 4.0), 14.0 + 10.0 * float(bar))
			_parts.append([at.y, 0.0, func() -> void: model.add_rod(Vector3(at.x, 0.0, at.y), Vector3(at.x, 48.0, at.y), 4.5, IRON)])
		var low: Vector2 = _spot(side * (GAP - 4.0), 12.0)
		var high: Vector2 = _spot(side * (GAP - 4.0), 58.0)
		_parts.append([maxf(low.y, high.y) + 1.0, 40.0, func() -> void: model.add_rod(Vector3(low.x, 40.0, low.y), Vector3(high.x, 40.0, high.y), 5.0, IRON)])
	var ends: Array[Vector2] = [_spot(-GAP, 20.0), _spot(0.0, 20.0), _spot(GAP, 20.0)]
	for half: int in range(2):
		var from: Vector3 = Vector3(ends[half].x, 58.0 if half == 0 else 72.0, ends[half].y)
		var to: Vector3 = Vector3(ends[half + 1].x, 72.0 if half == 0 else 58.0, ends[half + 1].y)
		_parts.append([maxf(from.z, to.z) + 30.0, 60.0, func() -> void: model.add_rod(from, to, 7.0, IRON)])


func _gate_boca() -> void:
	for side: float in [-1.0, 1.0]:
		_slab(GAP if side > 0.0 else -GAP - FLANK, 0.0, FLANK, GATE_DEEP, 0.0, 30.0, GUM_PINK.darkened(0.12), GUM_PINK)
		for molar: float in [24.0, 70.0]:
			_stand(side * (GAP + molar), 30.0, 30.0, func(at: Vector2) -> void: _tooth(at.x - 19.0, at.y - 15.0, 38.0, 30.0, 36.0, Color("#f2e6cb"), 29.0))
	_hang(-GAP, 2.0 * GAP, 3.0, 0.0, 50.0, Color("#5a1a2c"))
	_slab(-GAP - 10.0, 0.0, 2.0 * GAP + 20.0, 28.0, 50.0, 16.0, GUM_PINK, GUM_PINK.lightened(0.1))
	for fang: int in range(4):
		var from: Vector2 = _spot(-48.0 + 32.0 * float(fang), 24.0)
		var tone: Color = Color("#eab22f") if fang == 1 else Color("#f2e6cb")
		_parts.append([from.y + 5.0, 45.0, func() -> void: model.add_loft(_disc_ring(from, 4.0, 22.0), _disc_ring(from, 14.0, 51.0), tone, tone, true)])


func _gate_cinta() -> void:
	var paint: Color = Palette.BUTANO.darkened(0.08)
	for side: float in [-1.0, 1.0]:
		_slab(GAP if side > 0.0 else -GAP - FLANK, 0.0, FLANK, GATE_DEEP, 0.0, 48.0, paint, paint.lightened(0.14))
		_hang(GAP + 16.0 if side > 0.0 else -GAP - 60.0, 44.0, GATE_DEEP + 1.0, 14.0, 36.0, Color("#3f3a52"))
		_hang(GAP + 22.0 if side > 0.0 else -GAP - 54.0, 14.0, GATE_DEEP + 2.0, 20.0, 30.0, Color("#4be08a"), 1.0)
		_stand(side * (GAP + 66.0), 26.0, 48.0, func(at: Vector2) -> void:
			_tube(at.x, at.y, 13.0, 48.0, 22.0, IRON, 1.0, 9)
			_tube(at.x, at.y, 16.0, 68.0, 6.0, IRON.lightened(0.15), 1.0, 9)
		)
	_slab(-GAP - 6.0, 0.0, 2.0 * GAP + 12.0, 34.0, 46.0, 20.0, Palette.OBRA)
	_hang(-GAP, 2.0 * GAP, 3.0, 0.0, 46.0, Palette.INK)
	for strip: int in range(7):
		_hang(-GAP + 3.0 + 18.6 * float(strip), 15.0, 32.0, _r(8.0, 16.0), 47.0, Color("#6b6488") if strip % 2 == 0 else Color("#58517a"))


func _gate_pasillo() -> void:
	var marble: Color = Color("#d5d2cc")
	for side: float in [-1.0, 1.0]:
		_slab(GAP if side > 0.0 else -GAP - FLANK, 0.0, FLANK, GATE_DEEP - 10.0, 0.0, 50.0, marble.darkened(0.08), marble)
		_slab(side * (GAP + 7.0) - 7.0, 0.0, 14.0, GATE_DEEP - 4.0, 0.0, 58.0, Color("#eab22f"))
		_stand(side * (GAP + 52.0), GATE_DEEP + 2.0, 0.0, func(at: Vector2) -> void: _plant_pot(at.x, at.y))
		# Puertas del ascensor, a medio abrir.
		_slab(side * (GAP - 17.0) - 17.0, 8.0, 34.0, 8.0, 0.0, 48.0, STEEL.lightened(0.1))
	_hang(-GAP, 2.0 * GAP, 3.0, 0.0, 48.0, Palette.INK)
	_slab(-GAP - 14.0, 0.0, 2.0 * GAP + 28.0, 30.0, 48.0, 18.0, marble.darkened(0.04))
	_hang(-24.0, 48.0, 31.0, 51.0, 63.0, Palette.INK)
	for digit: float in [-15.0, -3.0, 9.0]:
		_hang(digit, 7.0, 32.0, 53.0, 61.0, Color("#ff4a3d"), 1.0)
	_stand(0.0, 34.0, 54.0, func(at: Vector2) -> void: model.add_light(Vector3(at.x, 54.0, at.y), 80.0, Color("#ff4a3d")))
