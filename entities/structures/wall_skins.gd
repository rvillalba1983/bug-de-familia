class_name WallSkins
extends StructureKit
## Muros de los recintos (ADR 0111): cada misión levanta el suyo con lo que pega con su historia.
## Una huella es una tira de casillas de 40, a lo ancho o a lo largo.

const TILE: float = 40.0
const BRICKS: Array[Color] = [Color("#b5533c"), Color("#a4663e"), Color("#8f5a6a")]
const METAL: Array[Color] = [Color("#7f8aa8"), Color("#a86a3c"), Color("#5f7f8c"), Color("#b08a3e")]
const CURTAIN: Color = Color("#b3263f")
const STONE: Color = Color("#8d8aa0")
const CHARCOAL: Color = Color("#39324a")
const DOOR_HEIGHT: float = 50.0
const DOOR_WARNING: Color = Color("#ffc72e")
## Color de la puerta de cada muro, para que destaque sin salirse de su sitio.
const DOORS: Dictionary = {
	"seto": Color("#b8743c"), "roca": Color("#a8683a"), "nieve": Color("#c0563c"), "papel": Color("#4f7fb0"),
	"archivador": Color("#c98a3a"), "caja": Color("#d9702e"), "tabla": Color("#3f8f8a"), "ladrillo": Color("#4d8a6a"),
	"chatarra": Color("#d8902c"), "seta": Color("#a8683a"), "panal": Color("#a34f28"), "diente": Color("#d8566c"),
	"hueso": Color("#6f5a9a"), "lapida": Color("#4e6f88"), "lona": Color("#b5572f"), "telon": Color("#5a3f9a"),
	"altavoz": Color("#c43f7c"), "azulejo": Color("#3f8fa8"), "tubo": Color("#d0a02c"), "engranaje": Color("#b8553a"),
	"obra": Color("#4a6fa8"),
}

var skin: String = ""


## Llama a `put` con la esquina de cada casilla, de atrás hacia delante.
func _tiles(put: Callable) -> void:
	for row: int in range(maxi(1, roundi(size.y / TILE))):
		for column: int in range(maxi(1, roundi(size.x / TILE))):
			put.call(Vector2(column, row) * TILE)


## Cuerpo seguido de toda la tira, para que no se vean huecos entre casillas.
func _body(h: float, color: Color, cap: Color = Color.TRANSPARENT, inset: float = 0.0) -> void:
	_box(inset, inset, size.x - inset * 2.0, size.y - inset * 2.0, 0.0, h, color, cap)


func _seto() -> void:
	_body(34.0, LEAF.darkened(0.28), LEAF.darkened(0.1), 2.0)
	_tiles(func(at: Vector2) -> void:
		var tone: Color = LEAF.lightened(_r(0.0, 0.14))
		_bush(at.x + 20.0, at.y + 20.0, _r(22.0, 26.0), tone, _r(26.0, 34.0))
		if rng.randf() < 0.35:
			var flower: Color = _pick(CAPS)
			model.add_disc(Vector3(at.x + _r(8.0, 32.0), _r(14.0, 44.0), at.y + 40.0), Vector2(5.0, 5.0), flower, 0.0, true, 7)
	)


func _roca() -> void:
	_body(20.0, STONE.darkened(0.3), STONE.darkened(0.15), 3.0)
	_tiles(func(at: Vector2) -> void:
		_rock(at.x + 20.0, at.y + 20.0, _r(23.0, 28.0), _r(46.0, 78.0), STONE.lerp(EARTH, _r(0.0, 0.45)))
	)


func _nieve() -> void:
	_body(22.0, Color("#8fa9c9"), Color("#dfeaf6"), 2.0)
	_tiles(func(at: Vector2) -> void:
		_rock(at.x + 20.0, at.y + 20.0, _r(22.0, 27.0), _r(44.0, 70.0), Color("#c3d6ea"))
		model.add_dome(at + Vector2(20.0, 18.0), Vector2(17.0, 12.0), _r(40.0, 56.0), 14.0, Color("#f4f8ff"), 8)
	)


func _papel() -> void:
	_body(24.0, PAPER.darkened(0.25), PAPER.darkened(0.1), 2.0)
	_tiles(func(at: Vector2) -> void: _paper_pile(at.x + 1.0, at.y + 4.0, 38.0, _r(44.0, 76.0), 0.0))


func _archivador() -> void:
	var color: Color = _pick(RoomStructures.CABINET)
	_tiles(func(at: Vector2) -> void:
		var h: float = 62.0 + _r(0.0, 12.0)
		var tone: Color = color.lightened(_r(0.0, 0.08))
		_box(at.x, at.y, TILE, TILE, 0.0, h, tone, tone.lightened(0.14))
		for drawer: int in range(3):
			var z: float = 4.0 + h / 3.0 * float(drawer)
			_panel(at.x + 4.0, z, 32.0, h / 3.0 - 5.0, at.y + TILE, tone.darkened(0.16), 0.0, true)
			_panel(at.x + 12.0, z + 6.0, 16.0, 6.0, at.y + TILE + 0.8, PAPER)
		if rng.randf() < 0.3:
			_paper_pile(at.x + 5.0, at.y + 8.0, 28.0, _r(8.0, 18.0), h)
	)


func _caja() -> void:
	_tiles(func(at: Vector2) -> void:
		var h: float = _r(30.0, 38.0)
		_parcel(at.x + 1.0, at.y + 5.0, 38.0, h, 0.0)
		if rng.randf() < 0.75:
			_parcel(at.x + _r(2.0, 8.0), at.y + 7.0, _r(27.0, 32.0), _r(20.0, 30.0), h)
	)


func _tabla() -> void:
	_tiles(func(at: Vector2) -> void:
		for plank: int in range(2):
			var tone: Color = WOOD.lerp(Color("#7d5a48"), _r(0.0, 0.8))
			var h: float = _r(52.0, 72.0)
			_box(at.x + 20.0 * float(plank) + 0.5, at.y + 8.0, 19.0, 26.0, 0.0, h, tone, tone.lightened(0.15))
			for nail: float in [16.0, 42.0]:
				_panel(at.x + 20.0 * float(plank) + 8.0, nail, 4.0, 4.0, at.y + 34.0, Palette.INK)
	)


func _ladrillo() -> void:
	var color: Color = _pick(BRICKS)
	_body(58.0, color, color.darkened(0.2))
	_tiles(func(at: Vector2) -> void:
		_box(at.x + 2.0, at.y + 2.0, 36.0, 36.0, 58.0, _r(5.0, 12.0), color.darkened(0.12), color.lightened(0.16))
		if at.y + TILE < size.y - 1.0:
			return
		for row: int in range(4):
			_panel(at.x + (4.0 if row % 2 == 0 else 20.0), 5.0 + 13.0 * float(row), 16.0, 8.0, size.y, color.lightened(_r(0.05, 0.2)))
		if size.x > 100.0 and int(at.x / TILE) % 3 == 1:
			_windows(at.x, TILE, 20.0, 24.0, size.y, 0.0, WOOD.darkened(0.3))
	)


func _chatarra() -> void:
	_body(22.0, Color("#5f4a44"), Color("#7a5f50"), 2.0)
	_tiles(func(at: Vector2) -> void:
		var tone: Color = _pick(METAL)
		var h: float = _r(34.0, 48.0)
		_box(at.x + _r(0.0, 5.0), at.y + _r(2.0, 7.0), _r(30.0, 36.0), 30.0, 0.0, h, tone, tone.lightened(0.14))
		match rng.randi_range(0, 3):
			0:
				_robot_head(at.x + 7.0, at.y + 8.0, 25.0, h, _pick(METAL), rng.randf() < 0.4)
			1:
				_gear(at.x + 20.0, at.y + 26.0, h + 10.0, 15.0, _pick(METAL))
			2:
				_robot_arm(Vector3(at.x + 20.0, h - 6.0, at.y + 20.0), Vector3(at.x + _r(6.0, 34.0), h + 28.0, at.y + 20.0), 9.0, _pick(METAL))
			_:
				_box(at.x + 6.0, at.y + 8.0, 27.0, 22.0, h, _r(10.0, 22.0), _pick(METAL))
	)


func _seta() -> void:
	_body(12.0, Color("#6a4a5e"), Color("#8a6478"), 3.0)
	_tiles(func(at: Vector2) -> void:
		var cap: Color = _pick(CAPS)
		_mushroom(at.x + 20.0 + _r(-3.0, 3.0), at.y + 18.0, _r(20.0, 25.0), _r(32.0, 50.0), cap)
		if rng.randf() < 0.5:
			_mushroom(at.x + _r(6.0, 34.0), at.y + 34.0, 10.0, 15.0, cap.lightened(0.15))
	)


func _panal() -> void:
	var honey: Color = Color("#e5a52a")
	_body(56.0, honey.darkened(0.12), honey.lightened(0.18))
	_tiles(func(at: Vector2) -> void:
		model.add_dome(at + Vector2(20.0, 20.0), Vector2(18.0, 15.0), 56.0, 14.0, honey.lightened(0.1), 8)
		if at.y + TILE < size.y - 1.0:
			return
		for cell: Vector2 in [Vector2(11.0, 14.0), Vector2(30.0, 14.0), Vector2(20.0, 30.0), Vector2(11.0, 46.0), Vector2(30.0, 46.0)]:
			var full: bool = rng.randf() < 0.45
			model.add_disc(Vector3(at.x + cell.x, cell.y, size.y), Vector2(8.0, 8.0), Color("#ffd86a") if full else Color("#8a5416"), 0.5 if full else 0.0, true, 6)
	)


func _diente() -> void:
	_body(16.0, Color("#c4586a"), Color("#dc7585"), 1.0)
	_tiles(func(at: Vector2) -> void:
		var gold: bool = rng.randf() < 0.14
		_tooth(at.x + 3.0, at.y + 6.0, 34.0, 28.0, _r(48.0, 66.0), Color("#e8b23a") if gold else PAPER.darkened(_r(0.0, 0.12)), 12.0)
	)


func _hueso() -> void:
	_body(14.0, Color("#6f6478"), Color("#8d8296"), 3.0)
	_tiles(func(at: Vector2) -> void:
		var lean: float = _r(-7.0, 7.0)
		var tone: Color = PAPER.darkened(_r(0.02, 0.16))
		var top: Vector3 = Vector3(at.x + 20.0 + lean, _r(56.0, 72.0), at.y + 20.0)
		model.add_rod(Vector3(at.x + 20.0, 8.0, at.y + 20.0), top, 13.0, tone)
		for knob: float in [-7.0, 7.0]:
			model.add_dome(Vector2(top.x + knob, at.y + 20.0), Vector2(9.0, 8.0), top.y - 5.0, 14.0, tone, 8)
	)
	for z: float in [24.0, 44.0]:
		if size.x > TILE:
			model.add_rod(Vector3(4.0, z, 24.0), Vector3(size.x - 4.0, z, 24.0), 7.0, PAPER.darkened(0.2))


func _lapida() -> void:
	_body(16.0, STONE.darkened(0.2), STONE, 2.0)
	_tiles(func(at: Vector2) -> void:
		if int((at.x + at.y) / TILE) % 2 == 0:
			var tone: Color = STONE.lightened(_r(0.04, 0.2))
			_box(at.x + 5.0, at.y + 12.0, 30.0, 14.0, 16.0, _r(28.0, 40.0), tone, tone.lightened(0.12))
			_panel(at.x + 18.0, 28.0, 4.0, 18.0, at.y + 26.0, Palette.INK)
			_panel(at.x + 12.0, 37.0, 16.0, 4.0, at.y + 26.0, Palette.INK)
			return
		for bar: float in [7.0, 20.0, 33.0]:
			model.add_rod(Vector3(at.x + bar, 14.0, at.y + 20.0), Vector3(at.x + bar, 60.0, at.y + 20.0), 4.5, CHARCOAL)
			model.add_dome(Vector2(at.x + bar, at.y + 20.0), Vector2(5.0, 4.0), 58.0, 9.0, STONE.lightened(0.2), 6)
		model.add_rod(Vector3(at.x, 46.0, at.y + 20.0), Vector3(at.x + TILE, 46.0, at.y + 20.0), 4.0, CHARCOAL)
	)


func _lona() -> void:
	var color: Color = _pick(CLOTHS)
	_tiles(func(at: Vector2) -> void:
		for half: int in range(2):
			var tone: Color = color if half == 0 else Palette.HUESO
			_box(at.x + 20.0 * float(half), at.y + 6.0, 20.0, 28.0, 0.0, 54.0, tone, tone.lightened(0.1))
			var left: float = at.x + 20.0 * float(half)
			model.add_sheet(PackedVector3Array([Vector3(left, 56.0, at.y + 36.0), Vector3(left + 20.0, 56.0, at.y + 36.0), Vector3(left + 10.0, 42.0, at.y + 36.0)]), tone.darkened(0.16))
	)
	for post: Vector2 in [Vector2(6.0, size.y - 8.0), Vector2(size.x - 6.0, size.y - 8.0)]:
		model.add_rod(Vector3(post.x, 0.0, post.y), Vector3(post.x, 74.0, post.y), 7.0, WOOD)
		model.add_dome(post, Vector2(7.0, 6.0), 72.0, 10.0, Palette.OBRA, 7)


func _telon() -> void:
	_tiles(func(at: Vector2) -> void:
		for fold: int in range(2):
			var x: float = at.x + 10.0 + 20.0 * float(fold)
			_tube(x, at.y + 20.0, 12.0, 0.0, 62.0, CURTAIN.darkened(0.12 * float(fold)), 0.92, 8)
	)
	_box(0.0, 6.0, size.x, size.y - 12.0, 60.0, 9.0, Color("#d9a63a"), Color("#f0c763"))
	_tiles(func(at: Vector2) -> void:
		if at.y + TILE >= size.y - 1.0:
			model.add_disc(Vector3(at.x + 20.0, 58.0, size.y - 6.0), Vector2(6.0, 8.0), Color("#f0c763"), 0.0, true, 8)
	)


func _altavoz() -> void:
	_tiles(func(at: Vector2) -> void:
		var h: float = _r(56.0, 74.0)
		_box(at.x + 1.0, at.y + 3.0, 38.0, 34.0, 0.0, h, CHARCOAL, CHARCOAL.lightened(0.16))
		var glow: Color = _pick(Palette.NEONES)
		model.add_disc(Vector3(at.x + 20.0, 18.0, at.y + 37.0), Vector2(14.0, 14.0), Color("#6b6488"))
		model.add_disc(Vector3(at.x + 20.0, 18.0, at.y + 38.0), Vector2(6.0, 6.0), glow, 0.7)
		model.add_disc(Vector3(at.x + 20.0, 44.0, at.y + 37.0), Vector2(9.0, 9.0), Color("#6b6488"))
	)


func _azulejo() -> void:
	var tone: Color = RoomStructures.TILE
	_body(34.0, tone, Color("#e4edf0"))
	_tiles(func(at: Vector2) -> void:
		_box(at.x + 4.0, at.y + 14.0, 32.0, 10.0, 34.0, 30.0, Color("#8fc7cf"), Color("#d8f0f2"))
		if at.y + TILE < size.y - 1.0:
			return
		for row: int in range(2):
			for column: int in range(2):
				var dark: bool = (row + column) % 2 == 0
				_panel(at.x + 2.0 + 19.0 * float(column), 3.0 + 15.0 * float(row), 17.0, 13.0, size.y, Color("#5fa3a8") if dark else Color("#eef5f6"))
	)


func _tubo() -> void:
	var color: Color = _pick([Color("#3f8f6a"), Color("#c0683c"), Color("#5f7fb8")])
	for level: int in range(3):
		var z: float = 10.0 + 20.0 * float(level)
		var tone: Color = color.lightened(0.09 * float(level))
		if size.x >= size.y:
			model.add_rod(Vector3(0.0, z, 20.0), Vector3(size.x, z, 20.0), 19.0, tone)
		else:
			model.add_rod(Vector3(20.0, z, 0.0), Vector3(20.0, z, size.y), 19.0, tone)
	_tiles(func(at: Vector2) -> void:
		if int((at.x + at.y) / TILE) % 3 != 0:
			return
		_box(at.x + 9.0, at.y + 6.0, 22.0, 28.0, 0.0, 64.0, color.darkened(0.3), color.darkened(0.12))
		model.add_disc(Vector3(at.x + 20.0, 40.0, at.y + 34.0), Vector2(9.0, 9.0), Color("#e0523f"))
	)


func _engranaje() -> void:
	_body(30.0, Color("#6c5b52"), Color("#8b766a"), 1.0)
	_tiles(func(at: Vector2) -> void:
		var tone: Color = _pick(METAL)
		_box(at.x + 5.0, at.y + 8.0, 30.0, 20.0, 30.0, _r(8.0, 18.0), tone.darkened(0.2))
		_gear(at.x + 20.0, at.y + 32.0, _r(30.0, 46.0), _r(15.0, 19.0), tone)
	)


func _obra() -> void:
	var orange: Color = Color("#f0802a")
	_tiles(func(at: Vector2) -> void:
		_box(at.x + 1.0, at.y + 8.0, 38.0, 22.0, 0.0, 10.0, CHARCOAL, CHARCOAL.lightened(0.15))
		_box(at.x + 2.0, at.y + 14.0, 36.0, 10.0, 10.0, 42.0, Palette.HUESO, orange)
		for stripe: int in range(3):
			var x: float = at.x + 2.0 + 12.0 * float(stripe)
			model.add_sheet(PackedVector3Array([Vector3(x, 50.0, at.y + 25.0), Vector3(x + 7.0, 50.0, at.y + 25.0), Vector3(x + 12.0, 30.0, at.y + 25.0), Vector3(x + 5.0, 30.0, at.y + 25.0)]), orange, 0.0, false)
		if int((at.x + at.y) / TILE) % 3 == 0:
			var lamp: Color = Color("#ffb52e")
			model.add_dome(at + Vector2(20.0, 19.0), Vector2(8.0, 7.0), 52.0, 13.0, lamp, 8)
			model.add_light(Vector3(at.x + 20.0, 58.0, at.y + 20.0), 60.0, lamp)
	)


## La puerta del recinto: hojas con marco y pomo, algo más baja que el muro.
func _puerta() -> void:
	var color: Color = DOORS[skin]
	var wide: bool = size.x >= size.y
	var leaves: int = maxi(1, roundi((size.x if wide else size.y) / TILE))
	for leaf: int in range(leaves):
		var at: Vector2 = Vector2(TILE * float(leaf), 9.0) if wide else Vector2(9.0, TILE * float(leaf))
		var area: Vector2 = Vector2(TILE, 22.0) if wide else Vector2(22.0, TILE)
		_box(at.x + 1.0, at.y + 1.0, area.x - 2.0, area.y - 2.0, 0.0, DOOR_HEIGHT, color, color.lightened(0.2))
		if wide:
			_panel(at.x + 7.0, 7.0, TILE - 14.0, 15.0, at.y + 21.0, color.darkened(0.22), 0.0, true)
			_panel(at.x + 7.0, 27.0, TILE - 14.0, 15.0, at.y + 21.0, color.darkened(0.22), 0.0, true)
			model.add_disc(Vector3(at.x + (32.0 if leaf % 2 == 0 else 8.0), 24.5, at.y + 22.0), Vector2(4.0, 4.0), DOOR_WARNING, 0.6)
	var bar: Vector2 = Vector2(size.x, 26.0) if wide else Vector2(26.0, size.y)
	_box(0.0 if wide else 7.0, 7.0 if wide else 0.0, bar.x, bar.y, DOOR_HEIGHT, 8.0, DOOR_WARNING, DOOR_WARNING.lightened(0.25))
