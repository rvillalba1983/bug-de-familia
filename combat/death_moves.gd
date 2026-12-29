class_name DeathMoves
extends RefCounted
## Coreografía de las doce muertes extrañas. Cada función pinta el instante `t`, en segundos,
## desde cero: el mismo instante sale siempre igual. Tiempos y medidas provisionales.

const WHOLE: Rect2 = Rect2(0.0, 0.0, 1.0, 1.0)
const COLUMNS: int = 4
const ROWS: int = 5
const FIRE: Array[Color] = [Color("#ffe066"), Color("#ff8a1f"), Color("#e0301e")]
const SMOKE: Color = Color("#d8d2e0")
const DUST: Color = Color("#cfc6ba")
const ALL: Array[String] = [
	"trozos", "cohete", "confeti", "congelado", "estatua", "muelle", "apagon", "oxidacion",
	"origami", "burbujas", "prensa", "dispersion",
]

var _s: DeathShapes
var _effect: String
var _color: Color
var _blood: Color
## Altura del personaje: todo se mide con ella.
var _h: float
## Números al azar fijos, para que cada trozo haga siempre lo mismo.
var _dice: PackedFloat32Array = PackedFloat32Array()
var _cells: Array[Array] = []


static func has(effect: String) -> bool:
	return ALL.has(effect)


func _init(shapes: DeathShapes, effect: String, color: Color, blood: Color, own_seed: int) -> void:
	_s = shapes
	_effect = effect
	_color = color
	_blood = blood
	_h = shapes.frame.size.y
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = own_seed
	for index: int in range(400):
		_dice.append(rng.randf())
	_break_up()


func paint(t: float) -> void:
	match _effect:
		"trozos":
			_explode(t)
		"cohete":
			_rocket(t)
		"confeti":
			_balloon(t)
		"congelado":
			_freeze(t)
		"estatua":
			_statue(t)
		"muelle":
			_spring(t)
		"apagon":
			_switch_off(t)
		"oxidacion":
			_rust(t)
		"origami":
			_fold(t)
		"burbujas":
			_echo(t)
		"prensa":
			_press(t)
		"dispersion":
			_scatter(t)


# --- Piezas comunes ---


func _roll(index: int, low: float = 0.0, high: float = 1.0) -> float:
	return lerpf(low, high, _dice[posmod(index, _dice.size())])


static func _step(t: float, from: float, to: float) -> float:
	return clampf((t - from) / (to - from), 0.0, 1.0)


static func _ease(value: float) -> float:
	return value * value * (3.0 - 2.0 * value)


## Corta el dibujo en trozos irregulares que encajan entre sí.
func _break_up() -> void:
	var grid: Array[Vector2] = []
	for row: int in range(ROWS + 1):
		for column: int in range(COLUMNS + 1):
			var spot: Vector2 = Vector2(float(column) / COLUMNS, float(row) / ROWS)
			var at: int = 300 + grid.size() * 2
			if column > 0 and column < COLUMNS:
				spot.x += _roll(at, -0.09, 0.09)
			if row > 0 and row < ROWS:
				spot.y += _roll(at + 1, -0.07, 0.07)
			grid.append(spot)
	for row: int in range(ROWS):
		for column: int in range(COLUMNS):
			var corner: int = row * (COLUMNS + 1) + column
			var cell: Array[Vector2] = [
				grid[corner], grid[corner + 1], grid[corner + COLUMNS + 2], grid[corner + COLUMNS + 1],
			]
			_cells.append(cell)


static func _middle(cell: Array[Vector2]) -> Vector2:
	return (cell[0] + cell[1] + cell[2] + cell[3]) * 0.25


func _body(move: Transform2D, dye: Color = Color.WHITE, level: float = 0.0) -> void:
	_s.part(WHOLE, move, dye, level)


## El cuerpo entero estirado desde los pies.
func _standing(size: Vector2, dye: Color = Color.WHITE, level: float = 0.0, shift: Vector2 = Vector2.ZERO) -> void:
	_body(Transform2D(0.0, size, 0.0, _s.home(Vector2(0.5, 0.5)) * size + shift), dye, level)


## Vuelo de un trozo hasta `floor_y`, con dos botes.
func _throw(from: Vector2, speed: Vector2, floor_y: float, t: float) -> Vector2:
	var pull: float = _h * 9.0
	var at: Vector2 = from
	for bounce: int in range(3):
		var drop: float = maxf(floor_y - at.y, 0.0)
		var fall: float = (-speed.y + sqrt(speed.y * speed.y + 2.0 * pull * drop)) / pull
		if t <= fall:
			return at + speed * t + Vector2(0.0, 0.5 * pull * t * t)
		at = Vector2(at.x + speed.x * fall, floor_y)
		t -= fall
		speed = Vector2(speed.x * 0.5, -(speed.y + pull * fall) * 0.35)
	return at


func _puff(at: Vector2, radius: float, color: Color, age: float) -> void:
	if age > 0.0 and age < 1.0:
		_s.ball(at, radius * (0.4 + age), Color(color, 1.0 - age * age))


func _boom(center: Vector2, t: float, size: float, color: Color) -> void:
	if t < 0.0 or t > 0.45:
		return
	var grow: float = _step(t, 0.0, 0.14)
	if t < 0.24:
		_s.burst(center, size * (0.4 + grow * 0.8), color)
	_s.ring(center, Vector2.ONE * size * (0.4 + t * 3.2), _h * 0.08 * (1.0 - t / 0.45), Color(1.0, 1.0, 1.0, 1.0 - t / 0.45))


## Montón de polvo en el suelo, con sus grumos.
func _heap(size: float, color: Color) -> void:
	if size <= 0.0:
		return
	var wide: float = _h * 0.5 * size
	_s.puddle(Vector2.ZERO, wide * 1.25, Color(color.darkened(0.35), 0.8))
	var outline: PackedVector2Array = PackedVector2Array()
	for index: int in range(9):
		var turn: float = PI + PI * index / 8.0
		outline.append(Vector2(cos(turn) * wide, sin(turn) * _h * 0.3 * size * _roll(60 + index, 0.8, 1.15)))
	_s.inked_poly(outline, color)
	for index: int in range(8):
		var at: Vector2 = Vector2(_roll(70 + index, -0.8, 0.8) * wide, -_roll(80 + index, 0.0, 0.14) * _h * size)
		_s.oval(at, Vector2.ONE * _h * 0.03, color.darkened(0.3) if index % 2 == 0 else color.lightened(0.25))


## Se deshace en polvo de arriba abajo, desde el segundo `start`.
func _crumble(t: float, start: float, dye: Color, level: float) -> void:
	_heap(_ease(_step(t, start + 0.3, start + 1.5)), dye)
	for index: int in range(_cells.size()):
		var cell: Array[Vector2] = _cells[index]
		var middle: Vector2 = _middle(cell)
		@warning_ignore("integer_division")
		var row: int = index / COLUMNS
		var begin: float = start + row * 0.2 + _roll(index, 0.0, 0.16)
		var home: Vector2 = _s.home(middle)
		var gone: float = _step(t, begin, begin + 0.55)
		if gone >= 1.0:
			continue
		var at: Vector2 = home
		if gone > 0.0:
			at = _throw(home, Vector2(_roll(index + 20, -0.5, 0.5), -0.3) * _h, 0.0, t - begin)
			_puff(at + Vector2(0.0, -_h * 0.05), _h * 0.1, dye.lightened(0.2), gone)
		_s.shard(cell, middle, Transform2D(gone * _roll(index + 40, -2.0, 2.0), Vector2.ONE * (1.0 - gone * 0.6), 0.0, at), dye, level)


# --- Las doce ---


func _explode(t: float) -> void:
	var center: Vector2 = _s.home(Vector2(0.5, 0.5))
	if t < 0.4:
		var swell: float = _ease(t / 0.4)
		var shake: Vector2 = Vector2(sin(t * 90.0), cos(t * 73.0)) * _h * 0.05 * swell
		_standing(Vector2.ONE + Vector2(0.45, 0.25) * swell, FIRE[2], swell * 0.7, shake)
		return
	var after: float = t - 0.4
	_s.puddle(Vector2.ZERO, _h * 0.85 * _ease(_step(after, 0.05, 0.6)), _blood)
	for index: int in range(12):
		var way: Vector2 = Vector2(_roll(index + 100, -2.6, 2.6), _roll(index + 120, -4.6, -1.6)) * _h
		var at: Vector2 = _throw(center, way, _roll(index + 140, -0.18, 0.4) * _h, after)
		_s.ball(at, _h * _roll(index + 160, 0.03, 0.07), _blood)
	for index: int in range(_cells.size()):
		var middle: Vector2 = _middle(_cells[index])
		var push: Vector2 = (middle - Vector2(0.5, 0.75)) * Vector2(5.0, 4.5) * _h
		push += Vector2(_roll(index, -1.2, 1.2), _roll(index + 20, -2.4, -0.6)) * _h
		var at: Vector2 = _throw(_s.home(middle), push, _roll(index + 40, -0.2, 0.42) * _h, after)
		var spin: float = _roll(index + 60, -9.0, 9.0) * minf(after, 1.3)
		_s.shard(_cells[index], middle, Transform2D(spin, Vector2.ONE * 1.1, 0.0, at))
	_boom(center, after, _h * 1.15, FIRE[0])


func _rocket(t: float) -> void:
	var feet: Rect2 = Rect2(0.0, 0.84, 1.0, 0.16)
	var rest: Rect2 = Rect2(0.0, 0.0, 1.0, 0.84)
	var launch: float = 0.7
	var after: float = maxf(t - launch, 0.0)
	_s.puddle(Vector2.ZERO, _h * 0.5 * _step(t, 0.2, launch + 0.2), Color(Palette.INK, 0.65))
	_s.part(feet, Transform2D(0.0, _s.home(feet.get_center())))
	var rise: float = _h * (2.2 * after + 9.0 * after * after)
	var sway: float = sin(after * 9.0) * _h * 0.16 * minf(after * 3.0, 1.0)
	for index: int in range(26):
		var born: float = launch - 0.45 + index * 0.06
		var up: float = maxf(born - launch, 0.0)
		var at: Vector2 = Vector2(sin(up * 9.0) * _h * 0.16 * minf(up * 3.0, 1.0), -_h * (2.2 * up + 9.0 * up * up))
		if born < launch:
			at.x += _roll(index, -0.7, 0.7) * _h * _step(t, born, born + 0.5)
		_puff(at, _h * _roll(index + 30, 0.12, 0.24), SMOKE, _step(t, born, born + 1.1))
	if after < 1.5:
		var tremble: float = sin(t * 95.0) * _h * 0.03 if after <= 0.0 else 0.0
		var at: Vector2 = Vector2(sway + tremble, -rise)
		var burn: float = _step(t, 0.25, launch)
		for index: int in range(3):
			var flame: float = _h * (0.55 - index * 0.15) * burn * (1.0 + 0.25 * sin(t * 60.0 + index))
			var wide: float = _h * (0.2 - index * 0.05)
			var base: Vector2 = at + _s.home(Vector2(0.5, 0.82))
			_s.poly([base + Vector2(-wide, 0.0), base + Vector2(wide, 0.0), base + Vector2(0.0, flame)], FIRE[2 - index])
		_s.part(rest, Transform2D(sin(after * 9.0) * 0.18, Vector2(1.0 - 0.1 * burn, 1.0 + 0.12 * burn), 0.0, at + _s.home(rest.get_center())))


func _balloon(t: float) -> void:
	var pop: float = 1.1
	var lift: float = _h * 0.55 * _ease(_step(t, 0.35, pop))
	var center: Vector2 = Vector2(0.0, -_h * 0.6 - lift)
	if t < pop:
		var air: float = _ease(_step(t, 0.0, pop)) + 0.05 * sin(t * 22.0)
		_body(Transform2D(sin(t * 6.0) * 0.1, Vector2(1.0 + air * 1.35, 1.0 + air * 0.55), 0.0, _s.home(Vector2(0.5, 0.5)) - Vector2(0.0, lift + air * _h * 0.25)), _color, air * 0.35)
		return
	var after: float = t - pop
	## La piel cae desinflada, meciéndose.
	var fall: float = _ease(_step(after, 0.0, 1.1))
	var skin: Vector2 = Vector2(sin(after * 5.0) * _h * 0.35 * (1.0 - fall), lerpf(center.y, -_h * 0.09, fall))
	_body(Transform2D(sin(after * 7.0) * 0.4 * (1.0 - fall), Vector2(1.45, 0.24), 0.25, skin), _color, 0.35)
	for index: int in range(70):
		var way: Vector2 = Vector2(_roll(index, -3.0, 3.0), _roll(index + 70, -4.4, 0.6)) * _h
		var drag: float = (1.0 - exp(-after * 3.2)) / 3.2
		var at: Vector2 = center + way * drag + Vector2(sin(after * 6.0 + index) * _h * 0.07, after * after * _h * 0.7)
		var land: float = _roll(index + 140, -0.3, 0.5) * _h
		var side: Vector2 = Vector2.from_angle(after * 8.0 + index) if at.y < land else Vector2.from_angle(index)
		at.y = minf(at.y, land)
		var size: float = _h * _roll(index + 210, 0.035, 0.07)
		var tall: Vector2 = side.orthogonal() * size * 0.6
		var color: Color = Color.from_hsv(_roll(index + 33), 0.85, 1.0)
		_s.poly([at + side * size + tall, at - side * size + tall, at - side * size - tall, at + side * size - tall], color)
	_boom(center, after, _h * 1.2, _color)


func _freeze(t: float) -> void:
	var crack: float = 1.25
	var cold: float = _step(t, 0.0, 0.55)
	var pose: Transform2D = Transform2D(-0.22, Vector2.ONE, 0.0, _s.home(Vector2(0.5, 0.5)))
	var ice: Color = _color
	_s.puddle(Vector2.ZERO, _h * (0.35 + 0.45 * _ease(_step(t, crack, crack + 1.2))) * cold, Color(ice.darkened(0.15), 0.85))
	var wide: float = _h * 0.5
	var block: PackedVector2Array = PackedVector2Array([
		Vector2(-wide, 0.0), Vector2(-wide * 1.05, -_h * 0.75), Vector2(-wide * 0.55, -_h * 1.12),
		Vector2(wide * 0.6, -_h * 1.08), Vector2(wide * 1.08, -_h * 0.7), Vector2(wide * 0.95, 0.0),
	])
	if t < crack:
		var shiver: float = sin(t * 80.0) * 0.05 * (1.0 - cold)
		_body(pose.rotated_local(shiver), ice, cold * 0.8)
		if cold < 1.0:
			return
		_s.inked_poly(block, Color(ice, 0.5))
		_s.line(block[1] + Vector2(_h * 0.1, _h * 0.1), Vector2(-wide * 0.75, -_h * 0.2), _h * 0.05, Color(1.0, 1.0, 1.0, 0.9))
		_s.line(block[3] + Vector2(-_h * 0.05, _h * 0.12), block[3] + Vector2(_h * 0.05, _h * 0.35), _h * 0.04, Color(1.0, 1.0, 1.0, 0.9))
		var split: float = _step(t, 0.8, crack)
		var last: Vector2 = Vector2(_h * 0.1, -_h * 1.05)
		for index: int in range(6):
			if split * 6.0 <= index:
				break
			var next: Vector2 = Vector2(_roll(index, -0.32, 0.32), -1.05 + 0.175 * (index + 1)) * _h
			_s.line(last, next, _h * 0.05, Palette.INK)
			_s.line(next, next + Vector2(_roll(index + 9, -0.3, 0.3), 0.12) * _h, _h * 0.03, Palette.INK)
			last = next
		return
	var after: float = t - crack
	for index: int in range(_cells.size()):
		var middle: Vector2 = _middle(_cells[index])
		var from: Vector2 = pose * ((middle - Vector2(0.5, 0.5)) * _s.frame.size)
		var way: Vector2 = Vector2((middle.x - 0.5) * 3.4 + _roll(index, -0.5, 0.5), _roll(index + 20, -1.6, 0.0)) * _h
		var at: Vector2 = _throw(from, way, _roll(index + 40, -0.12, 0.36) * _h, after)
		var turn: float = -0.22 + _roll(index + 60, -5.0, 5.0) * minf(after, 0.9)
		var move: Transform2D = Transform2D(turn, at)
		var chip: PackedVector2Array = PackedVector2Array()
		for corner: Vector2 in _cells[index]:
			chip.append(move * ((corner - middle) * _s.frame.size * 1.25))
		_s.inked_poly(chip, Color(ice, 0.55))
		_s.shard(_cells[index], middle, move, ice, 0.7)
	_boom(Vector2(0.0, -_h * 0.5), after, _h * 0.9, Color.WHITE)


func _statue(t: float) -> void:
	var stone: float = _step(t, 0.0, 0.7)
	## La piedra sube desde los pies.
	var plinth: float = _ease(_step(t, 0.4, 0.8))
	if t < 1.6:
		var line_at: float = 1.0 - stone
		var up: Vector2 = Vector2(0.0, -_h * 0.16 * plinth)
		var top: Rect2 = Rect2(0.0, 0.0, 1.0, line_at)
		var bottom: Rect2 = Rect2(0.0, line_at, 1.0, stone)
		if plinth > 0.0:
			var half: float = _h * 0.42
			_s.inked_poly([Vector2(-half, 0.0), Vector2(half, 0.0), Vector2(half * 0.85, up.y), Vector2(-half * 0.85, up.y)], _color.darkened(0.2))
		if line_at > 0.0:
			_s.part(top, Transform2D(0.0, _s.home(top.get_center()) + up))
		if stone > 0.0:
			_s.part(bottom, Transform2D(0.0, _s.home(bottom.get_center()) + up), _color, 1.0)
		if t > 0.8 and t < 1.3:
			## Un destello, que para eso es un monumento.
			var shine: float = sin((t - 0.8) / 0.5 * PI) * _h * 0.3
			var at: Vector2 = _s.home(Vector2(0.75, 0.15)) + up
			_s.line(at - Vector2(shine, 0.0), at + Vector2(shine, 0.0), _h * 0.05, Color.WHITE)
			_s.line(at - Vector2(0.0, shine), at + Vector2(0.0, shine), _h * 0.05, Color.WHITE)
		return
	_crumble(t, 1.6, _color, 1.0)
	## La cabeza sobrevive y acaba encima del montón.
	var head: Rect2 = Rect2(0.1, 0.0, 0.8, 0.4)
	var drop: float = t - 1.75
	var start: Vector2 = _s.home(head.get_center())
	var place: Vector2 = start if drop <= 0.0 else _throw(start, Vector2(0.12, -0.8) * _h, -_h * 0.34, drop)
	_s.part(head, Transform2D(0.45 * _step(drop, 0.0, 0.7), place), _color, 1.0)


func _spring(t: float) -> void:
	var waist: float = 0.6
	var legs: Rect2 = Rect2(0.0, waist, 1.0, 1.0 - waist)
	var trunk: Rect2 = Rect2(0.0, 0.0, 1.0, waist)
	var out: float = t - 0.3
	if out < 0.0:
		_standing(Vector2(1.0 + t * 0.9, 1.0 - t * 1.4))
		return
	var calm: float = exp(-out * 1.15)
	var tall: float = _h * (0.75 + 1.35 * calm * sin(out * 11.0 + 0.4))
	tall = maxf(tall, _h * 0.08)
	var lean: float = 0.3 * (1.0 - calm) + 0.75 * calm * sin(out * 6.0)
	var base: Vector2 = _s.home(Vector2(0.5, waist))
	var tip: Vector2 = base + Vector2(sin(lean), -cos(lean)) * tall
	_s.puddle(Vector2.ZERO, _h * 0.38, Color(Palette.INK, 0.4))
	_s.part(legs, Transform2D(0.0, _s.home(legs.get_center())))
	var along: Vector2 = tip - base
	var side: Vector2 = along.normalized().orthogonal() * _h * 0.17
	for layer: int in range(2):
		var last: Vector2 = base
		for index: int in range(1, 12):
			var next: Vector2 = base + along * (index / 11.0)
			if index < 11:
				next += side * (1.0 if index % 2 == 0 else -1.0)
			_s.line(last, next, _h * (0.13 if layer == 0 else 0.06), Palette.INK if layer == 0 else _color)
			last = next
	_s.part(trunk, Transform2D(lean * 1.2, tip + Vector2(sin(lean * 1.2), -cos(lean * 1.2)) * _s.frame.size.y * waist * 0.42))
	_boom(base, out, _h * 0.6, FIRE[0])


func _switch_off(t: float) -> void:
	var center: Vector2 = Vector2(0.0, -_h * 0.5)
	## El cable que tenía enchufado a saber dónde.
	var cable: float = _step(t, 0.95, 1.4)
	if cable > 0.0:
		_s.puddle(Vector2.ZERO, _h * 0.55, Color(Palette.INK, 0.6 * cable))
		var last: Vector2 = Vector2(-_h * 0.6, 0.0)
		for index: int in range(1, 17):
			if index / 16.0 > cable:
				break
			var next: Vector2 = Vector2(-0.6 + index * 0.075, sin(index * 0.8) * 0.13) * _h
			_s.line(last, next, _h * 0.09, Palette.INK)
			last = next
		if cable >= 1.0:
			var at: Vector2 = last + Vector2(_h * 0.12, 0.0)
			for prong: float in [-0.07, 0.07]:
				_s.line(at, at + Vector2(0.25, prong) * _h, _h * 0.05, Palette.OBRA)
			_s.ball(at, _h * 0.12, _color)
			_s.ball(Vector2(-_h * 0.62, 0.0), _h * 0.1, _blood)
	if t < 0.35:
		## Mala recepción: el cuerpo se ve en franjas que bailan.
		for index: int in range(8):
			var band: Rect2 = Rect2(0.0, index / 8.0, 1.0, 1.0 / 8.0)
			var slip: float = sin(t * 70.0 + index * 2.4) * _h * 0.22 * _step(t, 0.0, 0.2)
			_s.part(band, Transform2D(0.0, _s.home(band.get_center()) + Vector2(slip, 0.0)), _color, _step(t, 0.1, 0.35))
		return
	var thin: float = _ease(_step(t, 0.35, 0.6))
	var narrow: float = _ease(_step(t, 0.72, 1.0))
	if narrow < 1.0:
		var half: Vector2 = Vector2(_h * lerpf(0.4, 1.7, thin) * (1.0 - narrow), _h * lerpf(0.5, 0.035, thin))
		_s.oval(center, half * Vector2(1.15, 1.6), Color(Palette.CIAN, 0.45))
		if thin < 1.0:
			_body(Transform2D(0.0, Vector2(lerpf(1.0, 3.4, thin), lerpf(1.0, 0.05, thin)), 0.0, center), Color.WHITE * 1.0, 1.0)
		_s.poly([center - half, center + Vector2(half.x, -half.y), center + half, center + Vector2(-half.x, half.y)], Color(1.0, 1.0, 1.0, thin))
	var dot: float = _step(t, 0.95, 1.9)
	if t > 0.9 and dot < 1.0:
		_s.oval(center, Vector2.ONE * _h * 0.22 * (1.0 - dot), Color(Palette.CIAN, 0.6))
		_s.oval(center, Vector2.ONE * _h * 0.12 * (1.0 - dot), Color.WHITE)


func _rust(t: float) -> void:
	var start: float = 1.2
	if t >= start:
		_crumble(t, start, _color, 1.0)
		return
	for index: int in range(_cells.size()):
		var middle: Vector2 = _middle(_cells[index])
		var begin: float = _roll(index, 0.0, 0.7)
		var level: float = _step(t, begin, begin + 0.3)
		_s.shard(_cells[index], middle, Transform2D(sin(t * 60.0) * 0.03, _s.home(middle)), _color, level)
		if level > 0.2:
			## Escamas que se van soltando.
			var flake: Vector2 = _throw(_s.home(middle), Vector2(_roll(index + 20, -0.8, 0.8), -0.6) * _h, _roll(index + 40, -0.05, 0.2) * _h, t - begin)
			_s.oval(flake, Vector2.ONE * _h * 0.045, _color.darkened(0.2))


func _fold(t: float) -> void:
	var pale: float = _step(t, 0.0, 0.4)
	var paper: Color = _color
	var down: float = _step(t, 0.4, 0.8)
	var across: float = _step(t, 0.8, 1.15)
	if t < 1.15:
		var middle: Vector2 = _s.home(Vector2(0.5, 0.5))
		var half: Vector2 = _s.frame.size * 0.5
		var back: float = clampf(pale * 1.4, 0.0, 1.0)
		var left: float = -half.x
		var right: float = half.x * cos(across * PI)
		## La hoja: se dobla hacia abajo y luego de lado.
		var top: float = -half.y * cos(down * PI)
		if back > 0.0 and across <= 0.0:
			_s.inked_poly([middle + Vector2(left, 0.0), middle + Vector2(right, 0.0), middle + Vector2(right, half.y), middle + Vector2(left, half.y)], Color(paper, back))
			if absf(top) > 1.0:
				_s.inked_poly([middle + Vector2(left, top), middle + Vector2(right, top), middle + Vector2(right, 0.0), middle + Vector2(left, 0.0)], Color(paper.darkened(0.12 * down), back))
		if across <= 0.0:
			var lower: Rect2 = Rect2(0.0, 0.5, 1.0, 0.5)
			var upper: Rect2 = Rect2(0.0, 0.0, 1.0, 0.5)
			if down < 0.5:
				_s.part(lower, Transform2D(0.0, _s.home(lower.get_center())), paper, pale * 0.5)
				_s.part(upper, Transform2D(0.0, Vector2(1.0, cos(down * PI)), 0.0, middle + Vector2(0.0, top * 0.5)), paper, pale * 0.5)
			return
		_s.inked_poly([middle + Vector2(left, 0.0), middle, middle + Vector2(0.0, half.y), middle + Vector2(left, half.y)], paper)
		if absf(right) > 1.0:
			_s.inked_poly([middle, middle + Vector2(right, 0.0), middle + Vector2(right, half.y), middle + Vector2(0.0, half.y)], paper.darkened(0.12))
		return
	## Avión de papel: una vuelta entera y de morros al suelo.
	var fly: float = _step(t, 1.15, 2.9)
	var at: Vector2 = _flight(fly)
	var way: Vector2 = _flight(minf(fly + 0.01, 1.0)) - _flight(maxf(fly - 0.01, 0.0))
	var move: Transform2D = Transform2D(way.angle() if fly < 1.0 else 1.05, at)
	if fly >= 1.0:
		_s.puddle(at + Vector2(_h * 0.12, _h * 0.3), _h * 0.22, Color(Palette.INK, 0.4))
	var size: float = _h * 0.5
	var nose: Vector2 = move * Vector2(size, 0.0)
	var keel: Vector2 = move * Vector2(-size * 0.7, size * 0.35)
	var tail: Vector2 = move * Vector2(-size * 0.7, 0.0)
	_s.inked_poly([nose, tail, keel], paper.darkened(0.25))
	_s.inked_poly([nose, move * Vector2(-size * 0.9, -size * 0.55), tail], paper)


func _flight(fly: float) -> Vector2:
	var start: Vector2 = _s.home(Vector2(0.3, 0.7))
	var turn: float = TAU * _step(fly, 0.2, 0.7)
	var loop: Vector2 = Vector2(sin(turn), cos(turn) - 1.0) * _h * 0.75
	## Vuelve casi al sitio: los restos se convierten donde cayó.
	var glide: Vector2 = Vector2(sin(fly * PI * 0.85) * 1.6, -sin(fly * PI) * 0.6) * _h
	return start.lerp(Vector2(0.0, -_h * 0.3), fly) + glide + loop


func _echo(t: float) -> void:
	for index: int in range(3):
		var spread: float = _h * (0.35 + index * 0.3) * _ease(_step(t, 0.5 + index * 0.4, 1.7 + index * 0.4))
		if spread > 0.0:
			_s.lie(true)
			_s.ring(Vector2.ZERO, Vector2(spread, spread * 0.42), _h * 0.05, Color(_color, 0.9 - index * 0.2))
			_s.lie(false)
	## Tres copias que salen del cuerpo, cada una más grande y más floja.
	for copy: int in range(3, -1, -1):
		var born: float = copy * 0.45
		var life: float = _step(t, born, born + 1.3)
		if life >= 1.0 or (copy > 0 and life <= 0.0):
			continue
		var alpha: float = (1.0 - life) * (1.0 if copy == 0 else 0.7)
		var size: float = 1.0 + life * (0.15 if copy == 0 else 0.9)
		for index: int in range(12):
			var band: Rect2 = Rect2(0.0, index / 12.0, 1.0, 1.0 / 12.0)
			var wave: float = sin(t * 14.0 - index * 0.9) * _h * 0.16 * minf(life * 2.5, 1.0)
			var at: Vector2 = _s.home(band.get_center()) * size + Vector2(wave, 0.0)
			_s.part(band, Transform2D(0.0, Vector2.ONE * size, 0.0, at), Color(_color, alpha), 0.3 + life * 0.7)
	for index: int in range(14):
		var born: float = 0.3 + _roll(index, 0.0, 1.3)
		var life: float = _step(t, born, born + 1.4)
		if life <= 0.0 or life >= 1.0:
			continue
		var at: Vector2 = Vector2(_roll(index + 20, -0.5, 0.5) + sin(t * 5.0 + index) * 0.08, -_roll(index + 40, 0.1, 0.9) - life * 1.3) * _h
		var radius: float = _h * _roll(index + 60, 0.06, 0.14) * minf(life * 5.0, 1.0)
		_s.ring(at, Vector2.ONE * radius, _h * 0.035, Color(_color, 1.0 - life * life))
		_s.oval(at - Vector2.ONE * radius * 0.35, Vector2.ONE * radius * 0.22, Color(1.0, 1.0, 1.0, 1.0 - life))


func _press(t: float) -> void:
	var side: float = _h * 0.52
	var push: float = _ease(_step(t, 0.35, 0.6))
	var squeeze: float = _ease(_step(t, 0.7, 0.95))
	var away: float = _ease(_step(t, 1.05, 1.35))
	var steel: Color = Palette.HIERRO
	if t < 1.05:
		var size: Vector2 = Vector2(1.0 + push * 0.4, 1.0 - push * 0.45)
		size = size.lerp(Vector2(side / _s.frame.size.x, side / _s.frame.size.y), squeeze)
		var tremble: float = sin(t * 85.0) * _h * 0.03 * (1.0 if t < 0.35 else 0.0)
		_body(Transform2D(0.0, size, 0.0, Vector2(tremble, -_s.frame.size.y * size.y * 0.47)), _color, squeeze * 0.4)
	else:
		var hop: float = t - 1.05
		var at: Vector2 = _throw(Vector2(0.0, -side * 0.5), Vector2(0.9, -2.6) * _h, -side * 0.5, hop)
		var spin: float = TAU * _ease(_step(hop, 0.0, 0.6))
		_s.puddle(Vector2(at.x, side * 0.05), side * 0.8, Color(Palette.INK, 0.45))
		_cube(Transform2D(spin, at), side)
	## Los topes de la prensa: uno de arriba y dos de los lados.
	if t < 1.35:
		var top: float = lerpf(-_h * 2.4, -_h * 0.52, push) - away * _h * 2.0
		var gap: float = lerpf(_h * 1.7, side * 0.5, squeeze) + away * _h * 1.6
		var fade: Color = Color(steel, 1.0 - away)
		_plate(Vector2(-_h * 0.55, top - _h * 0.28), Vector2(_h * 1.1, _h * 0.28), fade)
		_plate(Vector2(-_h * 0.1, top - _h * 1.2), Vector2(_h * 0.2, _h * 0.92), fade)
		for way: float in [-1.0, 1.0]:
			var inner: float = gap * way
			_plate(Vector2(minf(inner, inner + way * _h * 0.25), -_h * 0.62), Vector2(_h * 0.25, _h * 0.62), Color(fade, fade.a * _step(t, 0.55, 0.65)))


func _plate(corner: Vector2, size: Vector2, color: Color) -> void:
	if color.a > 0.0:
		_s.inked_poly([corner, corner + Vector2(size.x, 0.0), corner + size, corner + Vector2(0.0, size.y)], color)


## Cubo de chatarra con cara de dado y el personaje estrujado dentro.
func _cube(move: Transform2D, side: float) -> void:
	var half: float = side * 0.5
	var deep: Vector2 = Vector2(0.38, -0.3) * side
	var corners: Array[Vector2] = [Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]
	_s.inked_poly([move * corners[0], move * (corners[0] + deep), move * (corners[1] + deep), move * corners[1]], _color.lightened(0.25))
	_s.inked_poly([move * corners[1], move * (corners[1] + deep), move * (corners[2] + deep), move * corners[2]], _color.darkened(0.35))
	_s.inked_poly([move * corners[0], move * corners[1], move * corners[2], move * corners[3]], _color)
	var inside: Rect2 = Rect2(0.12, 0.05, 0.76, 0.9)
	var fit: Vector2 = Vector2(side, side) / (_s.frame.size * inside.size) * 0.96
	_s.part(inside, move * Transform2D(0.0, fit, 0.0, Vector2.ZERO), _color, 0.3)
	for spot: Vector2 in [Vector2(-0.28, -0.28), Vector2(0.28, -0.28), Vector2.ZERO, Vector2(-0.28, 0.28), Vector2(0.28, 0.28)]:
		_s.oval(move * (spot * side), Vector2.ONE * side * 0.09, Palette.INK)
		_s.oval(move * (spot * side), Vector2.ONE * side * 0.06, Palette.HUESO)


func _scatter(t: float) -> void:
	var split: float = 0.45
	if t < split:
		## Por dentro ya se están peleando por salir.
		var stir: float = t / split
		_standing(Vector2(1.0 + sin(t * 45.0) * 0.22 * stir, 1.0 + cos(t * 38.0) * 0.16 * stir), _color, stir * 0.3)
		return
	var after: float = t - split
	_puff(Vector2(0.0, -_h * 0.4), _h * 0.55, SMOKE, _step(after, 0.0, 0.7))
	for index: int in range(7):
		var small: float = _roll(index, 0.36, 0.5)
		var lane: float = lerpf(-0.35, 0.45, index / 6.0) * _h
		var speed: float = _roll(index + 10, 2.0, 3.6) * _h
		var hop: float = absf(sin(after * 13.0 + index * 1.3))
		var at: Vector2 = Vector2(after * speed, lane * _step(after, 0.0, 0.3))
		var turn: float = sin(after * 13.0 + index) * 0.25
		var alpha: float = 1.0 - _step(after, 2.0, 2.4)
		if index == 3:
			## Siempre hay una que tropieza, y ahí se queda.
			at.x = minf(at.x, _h * 1.2)
			alpha = 1.0
			if at.x >= _h * 1.2:
				hop = 0.0
				turn = PI * 0.5
		if alpha <= 0.0:
			continue
		var height: float = _s.frame.size.y * small
		_s.puddle(at, height * 0.3, Color(Palette.INK, 0.35 * alpha))
		var lift: float = height * (0.45 if turn < 1.0 else 0.22)
		_body(Transform2D(turn, Vector2.ONE * small, 0.0, at - Vector2(0.0, lift + hop * _h * 0.22)), Color(_color if index % 2 == 0 else Color.WHITE, alpha), 0.25 if index % 2 == 0 else 0.0)
