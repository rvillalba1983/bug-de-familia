class_name RoomStructures
extends StructureKit
## Estructuras de las zonas de interior: archivos, salas de espera, talleres y aparatos (ADR 0108).

const CABINET: Array[Color] = [Color("#7f9a8c"), Color("#a88a5c"), Color("#7d8fb0"), Color("#b07a6a")]
const TILE: Color = Color("#b8c6cf")


## Archivo de las Esquinas: archivadores y estanterías interminables, con cajones que asoman.
func _archivo() -> void:
	_pad(Color("#7a5a48"), 6.0)
	for part: Vector2 in _split(size.x, 130.0, 200.0):
		var x: float = part.x + 3.0
		var w: float = part.y - 6.0
		for pile: Vector2 in _split(w, 44.0, 70.0):
			if rng.randf() < 0.75:
				_paper_pile(x + pile.x + 4.0, 26.0, 36.0, _r(16.0, 48.0), 6.0)
		if rng.randf() < 0.55:
			_drawers(x, 78.0, w, 60.0, _r(86.0, 104.0))
		else:
			_folders(x, 78.0, w, 60.0, _r(92.0, 110.0))


func _drawers(x: float, y: float, w: float, d: float, h: float) -> void:
	var color: Color = _pick(CABINET)
	_box(x, y, w, d, 6.0, h, color, color.lightened(0.12))
	var columns: int = maxi(2, int(w / 52.0))
	var wide: float = w / float(columns)
	var tall: float = h / 3.0
	for column: int in range(columns):
		for row: int in range(3):
			var left: float = x + wide * float(column) + 4.0
			var z: float = 6.0 + tall * float(row) + 3.0
			var front: float = y + d
			if rng.randf() < 0.13:
				_box(left, front, wide - 8.0, 14.0, z, tall - 6.0, color.lightened(0.1), PAPER)
				front += 14.0
			else:
				_panel(left, z, wide - 8.0, tall - 6.0, front, color.darkened(0.14), 0.0, true)
			_panel(left + wide * 0.22, z + tall * 0.42, wide * 0.4, 9.0, front + 0.8, PAPER)
			_panel(left + wide * 0.32, z + tall * 0.2, wide * 0.2, 4.0, front + 0.8, Palette.OBRA)
	if rng.randf() < 0.6:
		_paper_pile(x + _r(4.0, w - 50.0), y + 12.0, 40.0, _r(10.0, 24.0), 6.0 + h)


func _folders(x: float, y: float, w: float, d: float, h: float) -> void:
	_box(x, y, w, d, 6.0, h, WOOD.darkened(0.15), WOOD)
	for row: int in range(3):
		var z: float = 11.0 + (h - 4.0) / 3.0 * float(row)
		var tall: float = (h - 4.0) / 3.0 - 6.0
		_panel(x + 5.0, z, w - 10.0, tall, y + d, Color("#4a2c2a"), 0.0, true)
		var at: float = x + 8.0
		while at < x + w - 16.0:
			var thick: float = _r(7.0, 14.0)
			_panel(at, z, thick - 1.5, tall * _r(0.66, 0.96), y + d + 0.8, _pick(CLOTHS) if rng.randf() < 0.6 else PAPER)
			at += thick if rng.randf() < 0.9 else thick + 14.0


## La Antecámara: salas de espera con butacas, plantas, relojes y columnas con su turno.
func _antecamara() -> void:
	if size.x < 145.0 and size.y < 200.0:
		_waiting_column()
		return
	_pad(Color("#6f86a0"), 6.0)
	var number: int = 0
	for part: Vector2 in _split(size.y - 10.0, 128.0, 168.0):
		var y: float = part.x + 10.0
		_box(size.x * 0.5 - 13.0, y, 26.0, part.y, 6.0, 64.0 if number > 0 else 44.0, TILE, Color("#dce6ea"))
		if number % 4 == 2:
			_plant_pot(30.0, y + part.y * 0.55)
			_plant_pot(size.x - 30.0, y + part.y * 0.55)
		else:
			for x: float in [10.0, size.x - 54.0]:
				var seat: Color = _pick(CLOTHS)
				for chair: float in [0.1, 0.54]:
					_armchair(x, y + part.y * chair + 8.0, seat)
		if y + part.y > size.y - 4.0:
			_clock(size.x * 0.5, size.y - 2.0, 48.0)
		number += 1


func _armchair(x: float, y: float, color: Color) -> void:
	_box(x, y - 6.0, 44.0, 12.0, 6.0, 40.0, color.darkened(0.1))
	_box(x, y + 6.0, 44.0, 32.0, 6.0, 17.0, color, color.lightened(0.14))
	for arm: float in [0.0, 36.0]:
		_box(x + arm, y + 4.0, 8.0, 34.0, 6.0, 26.0, color.darkened(0.16))


func _clock(x: float, y: float, z: float) -> void:
	model.add_disc(Vector3(x, z, y), Vector2(17.0, 17.0), Palette.HUESO)
	model.add_sheet(PackedVector3Array([Vector3(x - 1.5, z, y + 2.0), Vector3(x + 1.5, z, y + 2.0), Vector3(x + 1.0, z + 12.0, y + 2.0), Vector3(x - 1.0, z + 12.0, y + 2.0)]), Palette.INK, 0.0, false)
	model.add_sheet(PackedVector3Array([Vector3(x, z - 1.5, y + 2.0), Vector3(x + 9.0, z - 1.0, y + 2.0), Vector3(x + 9.0, z + 1.0, y + 2.0), Vector3(x, z + 1.5, y + 2.0)]), Palette.ROSA, 0.0, false)


func _plant_pot(x: float, y: float) -> void:
	_tube(x, y, 17.0, 6.0, 22.0, Color("#c0683c"), 1.14, 9)
	for way: float in [-0.9, -0.45, 0.0, 0.45, 0.9]:
		var tip: Vector3 = Vector3(x + 28.0 * sin(way), 28.0 + 38.0 * cos(way), y + 3.0)
		model.add_sheet(PackedVector3Array([Vector3(x - 4.0, 27.0, y), tip, Vector3(x + 4.0, 27.0, y)]), LEAF.lightened(0.14 * absf(way)))


func _waiting_column() -> void:
	_box(0.0, 0.0, size.x, size.y, 0.0, 18.0, _pick(CLOTHS), Color("#d8dfe2"))
	_box(size.x * 0.27, size.y * 0.32, size.x * 0.46, size.y * 0.4, 18.0, 74.0, TILE, Color("#e8eff1"))
	var front: float = size.y * 0.72
	_panel(size.x * 0.5 - 22.0, 58.0, 44.0, 24.0, front, Palette.INK, 0.0, true)
	for digit: float in [-15.0, -3.0, 9.0]:
		_panel(size.x * 0.5 + digit, 63.0, 7.0, 14.0, front + 0.8, Color("#ff4a3d"), 1.0)
	model.add_light(Vector3(size.x * 0.5, 66.0, front), 70.0, Color("#ff4a3d"))
	_panel(size.x * 0.5 - 8.0, 32.0, 16.0, 13.0, front, Palette.OBRA, 0.0, true)


## La Instalación Anterior: despachos con mamparas, ordenadores viejos y cajas caducadas.
func _instalacion() -> void:
	_pad(Color("#7f9298"), 6.0)
	if size.x >= size.y:
		for part: Vector2 in _split(size.x, 130.0, 180.0):
			_box(part.x + 4.0, 34.0, part.y - 8.0, 14.0, 6.0, 62.0, Color("#93b5b0"), Color("#c5dad6"))
			_desk(part.x + 12.0, 74.0, part.y - 40.0)
		return
	for part: Vector2 in _split(size.y - 8.0, 100.0, 122.0):
		var y: float = part.x + 8.0
		_box(8.0, y + 24.0, size.x - 16.0, 12.0, 6.0, 52.0, Color("#93b5b0"), Color("#c5dad6"))
		if rng.randf() < 0.68:
			_desk(12.0, y + 52.0, size.x - 26.0)
		else:
			for box: int in range(4):
				_parcel(14.0 + 58.0 * float(box % 2), y + 54.0, 44.0, 30.0, 6.0 + 30.0 * float(floori(box * 0.5)))
			_panel(24.0, 14.0, 26.0, 9.0, y + 54.0 + 36.0, Color("#c8324a"))


func _desk(x: float, y: float, w: float) -> void:
	_box(x, y, w, 40.0, 6.0, 27.0, WOOD.lightened(0.1), Color("#d9b98a"))
	_panel(x + 6.0, 10.0, 30.0, 18.0, y + 40.0, WOOD.darkened(0.2), 0.0, true)
	var screen: float = x + w * 0.5 - 18.0
	_box(screen, y + 6.0, 38.0, 24.0, 33.0, 30.0, Color("#d8cfb6"))
	var works: bool = rng.randf() < 0.5
	_panel(screen + 5.0, 39.0, 28.0, 19.0, y + 30.0, Color("#4be08a") if works else Color("#2f3c44"), 1.0 if works else 0.0, true)
	if works:
		model.add_light(Vector3(screen + 19.0, 46.0, y + 30.0), 60.0, Color("#4be08a"))
	if w > 80.0:
		_paper_pile(x + 4.0, y + 8.0, 24.0, _r(6.0, 22.0), 33.0)


## Lonja de los Dientes: mostradores de empeño con vitrinas y columnas con un diente encima.
func _lonja() -> void:
	if size.x < 200.0:
		var stone: Color = Color("#cdb7a2")
		_box(0.0, 0.0, size.x, size.y, 0.0, 14.0, stone.darkened(0.12), stone)
		_box(16.0, 20.0, size.x - 32.0, size.y - 36.0, 14.0, 10.0, stone)
		_tube(size.x * 0.5, size.y * 0.52, 34.0, 24.0, 38.0, stone.lightened(0.1), 0.86, 12)
		_box(size.x * 0.5 - 37.0, size.y * 0.52 - 28.0, 74.0, 56.0, 62.0, 9.0, stone)
		_tooth(size.x * 0.5 - 24.0, size.y * 0.52 - 17.0, 48.0, 34.0, 32.0, Color("#eab22f") if index % 2 == 0 else Palette.HUESO, 71.0)
		return
	_pad(Color("#7c4a55"), 6.0)
	for part: Vector2 in _split(size.x, 130.0, 190.0):
		var x: float = part.x + 3.0
		var w: float = part.y - 6.0
		_safe_or_shelf(x, w)
		_box(x, 98.0, w, 54.0, 6.0, 30.0, WOOD.darkened(0.08), WOOD.lightened(0.08))
		_panel(x + 7.0, 11.0, w - 14.0, 20.0, 152.0, WOOD.darkened(0.3), 0.0, true)
		_box(x + 5.0, 102.0, w - 10.0, 42.0, 36.0, 6.0, Color("#8a2f48"))
		var teeth: int = int((w - 30.0) / 34.0)
		for number: int in range(teeth):
			var kind: float = rng.randf()
			var at: float = x + 16.0 + 34.0 * float(number)
			if kind < 0.66:
				_tooth(at, 114.0, 21.0, 16.0, 24.0, Color("#eab22f") if kind < 0.24 else Palette.HUESO, 42.0)
			elif kind < 0.86:
				model.add_disc(Vector3(at + 10.0, 52.0, 120.0), Vector2(10.0, 10.0), Color("#eab22f"))


func _safe_or_shelf(x: float, w: float) -> void:
	if rng.randf() < 0.5:
		var steel: Color = Color("#6f7f9c")
		_box(x + 10.0, 40.0, w - 20.0, 38.0, 6.0, 74.0, steel, steel.lightened(0.15))
		model.add_disc(Vector3(x + w * 0.5, 56.0, 78.0), Vector2(17.0, 17.0), STEEL.lightened(0.15))
		for spoke: float in [0.0, 1.05, 2.1]:
			var way: Vector3 = Vector3(cos(spoke), sin(spoke), 0.0) * 13.0
			model.add_rod(Vector3(x + w * 0.5, 56.0, 81.0) - way, Vector3(x + w * 0.5, 56.0, 81.0) + way, 4.0, Palette.OBRA, false)
		return
	_box(x + 4.0, 42.0, w - 8.0, 34.0, 6.0, 72.0, WOOD.darkened(0.2))
	var at: float = x + 12.0
	while at < x + w - 34.0:
		_parcel(at, 46.0, 24.0, _r(14.0, 24.0), 78.0)
		_panel(at, 46.0, 22.0, 24.0, 76.0, _pick(CLOTHS), 0.0, true)
		_panel(at, 14.0, 22.0, 24.0, 76.0, _pick(CLOTHS), 0.0, true)
		at += 32.0


## Talleres de Abuela RAM: bancos con vecinos a medio montar, y prensas y tornos.
func _taller() -> void:
	_pad(Color("#7d6a58"), 6.0)
	if size.x > size.y:
		for part: Vector2 in _split(size.x, 150.0, 210.0):
			_tool_wall(part.x + 6.0, part.y - 12.0)
			_workbench(part.x + 5.0, 66.0, part.y - 10.0)
		return
	var number: int = index
	for part: Vector2 in _split(size.y - 6.0, 175.0, 240.0):
		match number % 3:
			0:
				_press(part.x, part.y)
			1:
				_belt(part.x, part.y)
			_:
				_lathe(part.x, part.y)
		number += 1


func _tool_wall(x: float, w: float) -> void:
	_box(x, 36.0, w, 12.0, 6.0, 66.0, Color("#8f9a6a"), Color("#b5bf90"))
	var at: float = x + 14.0
	while at < x + w - 16.0:
		var long: float = _r(18.0, 30.0)
		_panel(at, 62.0 - long, 5.0, long, 48.0, WOOD.darkened(0.2))
		_panel(at - 5.0, 58.0, 15.0, 8.0, 48.4, STEEL)
		at += _r(22.0, 32.0)


func _workbench(x: float, y: float, w: float) -> void:
	for leg: float in [x + 4.0, x + w - 14.0]:
		_box(leg, y + 44.0, 10.0, 14.0, 0.0, 30.0, WOOD.darkened(0.3))
	_box(x, y, w, 60.0, 26.0, 10.0, WOOD, WOOD.lightened(0.14))
	var color: Color = _pick(TownStructures.SCRAP)
	match rng.randi_range(0, 3):
		0:
			_box(x + 26.0, y + 14.0, 62.0, 32.0, 36.0, 20.0, color)
			_robot_head(x + 92.0, y + 16.0, 34.0, 36.0, color, rng.randf() < 0.4)
			_robot_arm(Vector3(x + 30.0, 42.0, y + 50.0), Vector3(x + 2.0, 46.0, y + 52.0), 10.0, color)
		1:
			_gear(x + 34.0, y + 30.0, 58.0, 22.0, Palette.OBRA)
			_memory_stick(x + 66.0, y + 20.0, 36.0)
			_memory_stick(x + 66.0, y + 42.0, 36.0)
		2:
			_box(x + 24.0, y + 18.0, 26.0, 20.0, 36.0, 24.0, Palette.AZUL)
			_box(x + 56.0, y + 18.0, 14.0, 20.0, 36.0, 24.0, Palette.AZUL)
			model.add_rod(Vector3(x + 50.0, 50.0, y + 28.0), Vector3(x + 88.0, 50.0, y + 28.0), 7.0, STEEL)
			_crate(x + w - 48.0, y + 14.0, 34.0, 36.0, Palette.OXIDO)
		_:
			for part: int in range(3):
				_robot_head(x + 14.0 + 42.0 * float(part), y + 18.0, 30.0, 36.0, _pick(TownStructures.SCRAP), rng.randf() < 0.3)


func _memory_stick(x: float, y: float, z: float) -> void:
	_box(x, y, 66.0, 7.0, z, 25.0, Color("#2f8f5b"))
	for chip: int in range(4):
		_panel(x + 6.0 + 15.0 * float(chip), z + 10.0, 10.0, 10.0, y + 7.0, Palette.INK)
	_panel(x + 3.0, z, 60.0, 4.0, y + 7.0, Palette.OBRA)


func _press(y: float, d: float) -> void:
	var wide: float = size.x - 60.0
	_box(30.0, y + 50.0, wide, d - 84.0, 6.0, 26.0, Color("#4f6f8c"), Color("#7b9ab5"))
	for post: float in [34.0, size.x - 58.0]:
		_box(post, y + 66.0, 24.0, 30.0, 32.0, 62.0, Palette.OBRA)
	_box(26.0, y + 60.0, wide + 8.0, 42.0, 88.0 if y > 20.0 else 72.0, 22.0, Palette.OBRA)
	_tube(size.x * 0.5, y + 92.0, 20.0, 58.0, 32.0, STEEL, 1.0, 10)
	_box(size.x * 0.5 - 40.0, y + 78.0, 80.0, 34.0, 46.0, 13.0, Palette.HIERRO_OSCURO)
	_box(size.x * 0.5 - 26.0, y + 84.0, 52.0, 26.0, 32.0, 12.0, _pick(TownStructures.SCRAP))
	for stripe: int in range(int(wide / 40.0)):
		_panel(36.0 + 40.0 * float(stripe), 12.0, 20.0, 12.0, y + d - 34.0, Palette.OBRA)


## Cinta por la que pasan cabezas pendientes de cuerpo.
func _belt(y: float, d: float) -> void:
	_box(24.0, y + 60.0, size.x - 48.0, 66.0, 6.0, 26.0, Palette.HIERRO, Color("#4b4560"))
	for roller: int in range(int((size.x - 60.0) / 26.0)):
		model.add_disc(Vector3(40.0 + 26.0 * float(roller), 19.0, y + 126.0), Vector2(8.0, 8.0), STEEL, 0.0, true, 8)
	for part: int in range(maxi(1, int((size.x - 60.0) / 62.0))):
		_robot_head(36.0 + 62.0 * float(part), y + 78.0, 38.0, 32.0, _pick(TownStructures.SCRAP), rng.randf() < 0.35)
	if d > 195.0:
		_crate(34.0, y + d - 46.0, 40.0)
		_gear(size.x - 70.0, y + d - 26.0, 28.0, 26.0, Palette.OXIDO)


func _lathe(y: float, d: float) -> void:
	_box(26.0, y + 58.0, size.x - 52.0, d - 104.0, 6.0, 32.0, Color("#5f8f74"), Color("#8ab89c"))
	_box(26.0, y + 64.0, 66.0, 46.0, 38.0, 44.0, Color("#5f8f74"), Color("#8ab89c"))
	model.add_disc(Vector3(59.0, 60.0, y + 110.0), Vector2(17.0, 17.0), STEEL)
	model.add_rod(Vector3(92.0, 56.0, y + 88.0), Vector3(size.x - 60.0, 56.0, y + 88.0), 17.0, STEEL.lightened(0.1))
	_box(size.x - 66.0, y + 70.0, 32.0, 36.0, 38.0, 32.0, Palette.OXIDO)
	for curl: int in range(5):
		_rock(_r(40.0, size.x - 40.0), y + d - 28.0, 11.0, 8.0, STEEL)


## El Enchufe: una toma de corriente gigante, sus patas y las pistas que salen de ella.
func _el_enchufe() -> void:
	if size.x > 600.0 and size.y > 300.0:
		_socket()
	elif size.x < 120.0:
		_pad(Color("#2c8a62"), 6.0)
		_tube(size.x * 0.5, size.y * 0.56, 33.0, 6.0, 58.0, Palette.AZUL if index % 2 == 0 else Palette.OXIDO, 1.0, 12)
		_panel(size.x * 0.5 - 8.0, 6.0, 9.0, 58.0, size.y * 0.56 + 25.0, Palette.HUESO)
		model.add_decal(SolidModel.oval(Vector2(size.x * 0.5, size.y * 0.56), Vector2(24.0, 18.0), 12), 64.0, STEEL)
	else:
		_circuit()


func _socket() -> void:
	_pad(Color("#2c8a62"), 6.0)
	var plate: Rect2 = Rect2(34.0, 40.0, size.x - 68.0, size.y - 66.0)
	_box(plate.position.x, plate.position.y, plate.size.x, plate.size.y, 6.0, 44.0, Color("#e6dcc6"), Color("#f7f0de"))
	var middle: Vector2 = plate.get_center()
	var reach: Vector2 = Vector2(plate.size.y * 0.42, plate.size.y * 0.37)
	model.add_prism(SolidModel.oval(middle, reach, 26), 50.0, 14.0, Color("#d6cab0"), Color("#efe6d0"))
	model.add_decal(SolidModel.oval(middle, reach * 0.88, 26), 64.0, Color("#cfc2a6"), 0.0, true)
	for side: float in [-0.42, 0.42]:
		var hole: Vector2 = middle + Vector2(reach.x * side, 0.0)
		model.add_decal(SolidModel.oval(hole, Vector2(33.0, 28.0), 16), 66.0, STEEL, 0.0, true)
		model.add_decal(SolidModel.oval(hole, Vector2(23.0, 19.0), 14), 67.5, Palette.INK)
		model.add_decal(SolidModel.oval(hole, Vector2(9.0, 7.0), 9), 69.0, Palette.CIAN, 1.0)
		model.add_light(Vector3(hole.x, 66.0, hole.y), 150.0, Palette.CIAN)
	for clip: float in [-1.0, 1.0]:
		_box(middle.x - 20.0, middle.y + reach.y * 0.8 * clip - 12.0, 40.0, 24.0, 64.0, 16.0, Palette.OBRA)
	for corner: Vector2 in [Vector2(0.06, 0.1), Vector2(0.94, 0.1), Vector2(0.06, 0.9), Vector2(0.94, 0.9)]:
		var at: Vector2 = plate.position + plate.size * corner
		_tube(at.x, at.y, 15.0, 50.0, 6.0, STEEL, 1.0, 12)
		model.add_decal(SolidModel.corners(Rect2(at.x - 10.0, at.y - 2.0, 20.0, 4.0)), 57.0, Palette.INK)
	for led: int in range(6):
		_panel(plate.position.x + 60.0 + 30.0 * float(led), 22.0, 14.0, 10.0, plate.end.y, Palette.NEONES[led % 4], 1.0, true)


## Pista de cobre con sus condensadores, resistencias y chivatos.
func _circuit() -> void:
	_pad(Color("#2c8a62"), 10.0)
	var flat: bool = size.x >= size.y
	var long: float = size.x if flat else size.y
	var across: float = size.y if flat else size.x
	for lane: float in [0.2, 0.36, 0.86]:
		var area: Rect2 = Rect2(8.0, across * lane, long - 16.0, 6.0)
		if not flat:
			area = Rect2(across * lane, 8.0, 6.0, long - 16.0)
		model.add_decal(SolidModel.corners(area), 10.0, Color("#e8a04a"))
	for part: Vector2 in _split(long - 24.0, 80.0, 115.0):
		var at: Vector2 = Vector2(12.0 + part.x + part.y * 0.5, across * 0.6)
		if not flat:
			at = Vector2(across * 0.5, 28.0 + part.x + part.y * 0.5)
		match rng.randi_range(0, 3):
			0:
				_tube(at.x, at.y, 24.0, 10.0, 52.0, _pick([Palette.AZUL, Palette.BERENJENA, Palette.OXIDO]), 1.0, 11)
				model.add_decal(SolidModel.oval(at, Vector2(17.0, 13.0), 11), 62.0, STEEL)
			1:
				var body: Color = Color("#d9b98a")
				model.add_rod(Vector3(at.x - 40.0, 26.0, at.y), Vector3(at.x + 40.0, 26.0, at.y), 5.0, STEEL)
				model.add_rod(Vector3(at.x - 26.0, 26.0, at.y), Vector3(at.x + 26.0, 26.0, at.y), 24.0, body)
				for band: int in range(3):
					_panel(at.x - 17.0 + 12.0 * float(band), 14.5, 6.0, 23.0, at.y + 12.0, CLOTHS[(band + index) % CLOTHS.size()])
			2:
				_box(at.x - 34.0, at.y - 22.0, 68.0, 44.0, 14.0, 17.0, Color("#4d4568"), Color("#655c86"))
				for pin: int in range(5):
					_panel(at.x - 30.0 + 13.0 * float(pin), 6.0, 7.0, 9.0, at.y + 22.0, STEEL)
				model.add_decal(SolidModel.oval(at + Vector2(-23.0, 10.0), Vector2(5.0, 4.0), 8), 31.0, Palette.HUESO)
			_:
				var glow: Color = _pick(Palette.NEONES)
				_tube(at.x, at.y, 15.0, 10.0, 16.0, glow, 1.0, 9)
				model.add_dome(at, Vector2(15.0, 12.0), 26.0, 17.0, glow, 9)
				model.add_light(Vector3(at.x, 30.0, at.y), 90.0, glow)


## Cámara de Resonancia: torres de altavoces y timbres enormes que se contestan.
func _camara() -> void:
	if size.x > 220.0:
		_pad(Color("#4a7f8c"), 8.0)
		_box(30.0, 60.0, size.x - 60.0, size.y - 92.0, 8.0, 24.0, WOOD.darkened(0.1), WOOD.lightened(0.08))
		var at: Vector2 = Vector2(size.x * 0.5, size.y * 0.52)
		model.add_dome(at, Vector2(92.0, 70.0), 32.0, 82.0, Color("#e3ab35"), 16)
		_tube(at.x, at.y, 12.0, 106.0, 16.0, STEEL, 1.0, 9)
		model.add_disc(Vector3(at.x - 34.0, 76.0, at.y + 52.0), Vector2(9.0, 18.0), Color(1, 1, 1, 0.7), 0.0, false, 9)
		model.add_rod(Vector3(size.x - 38.0, 32.0, at.y + 40.0), Vector3(size.x - 62.0, 78.0, at.y + 26.0), 9.0, STEEL)
		model.add_dome(Vector2(size.x - 62.0, at.y + 26.0), Vector2(16.0, 12.0), 70.0, 22.0, Palette.OXIDO, 9)
		return
	_pad(Color("#4a7f8c"), 8.0)
	var w: float = size.x - 44.0
	var tall: float = 98.0
	match index % 3:
		0:
			_tower(22.0, 56.0, w, tall)
		1:
			for pipe: int in range(5):
				var high: float = 52.0 + 13.0 * float(2 - absi(pipe - 2)) + 14.0
				_tube(30.0 + (size.x - 60.0) * float(pipe) / 4.0, 76.0, 14.0, 8.0, high, Color("#d9a441"), 1.0, 9)
				model.add_disc(Vector3(30.0 + (size.x - 60.0) * float(pipe) / 4.0, 28.0, 88.0), Vector2(7.0, 4.0), Palette.INK, 0.0, false, 8)
			_box(16.0, 96.0, size.x - 32.0, 44.0, 8.0, 18.0, WOOD, WOOD.lightened(0.1))
		_:
			_tower(16.0, 60.0, w * 0.5, tall * 0.94)
			_tower(28.0 + w * 0.5, 72.0, w * 0.5, tall * 0.76)


func _tower(x: float, y: float, w: float, h: float) -> void:
	_box(x, y, w, 62.0, 8.0, h, Color("#5a5794"), Color("#7f7cbc"))
	var front: float = y + 62.0
	for cone: Vector2 in [Vector2(0.28, 0.4), Vector2(0.74, 0.25)]:
		var radius: float = minf(w * 0.4, h * cone.y * 0.62)
		model.add_disc(Vector3(x + w * 0.5, 8.0 + h * cone.x, front), Vector2(radius, radius), Palette.CIAN if cone.x < 0.5 else Palette.ROSA, 0.25, true, 16)
		model.add_disc(Vector3(x + w * 0.5, 8.0 + h * cone.x, front + 0.7), Vector2(radius, radius) * 0.72, Color("#33305c"), 0.0, true, 14)
		model.add_disc(Vector3(x + w * 0.5, 8.0 + h * cone.x, front + 1.4), Vector2(radius, radius) * 0.28, Palette.HUESO, 0.0, true, 9)
