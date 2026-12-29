class_name StructureKit
extends RefCounted
## Piezas comunes con las que se montan las estructuras de las zonas (ADR 0108).
## Las coordenadas van desde la esquina de arriba a la izquierda de la huella.

## Lo que puede asomar por encima del borde de atrás sin esconder a quien pasa por allí.
const OVERHANG: float = 38.0
const WOOD: Color = Color("#a8683a")
const PAPER: Color = Color("#f3ead6")
const STEEL: Color = Color("#9aa6c4")
const EARTH: Color = Color("#9a6b43")
const LEAF: Color = Color("#3f9a63")
const SKIN: Color = Color("#d9b48a")
const CAPS: Array[Color] = [Color("#e2563f"), Color("#8f5bd0"), Color("#e8a531"), Color("#3fae8a"), Color("#d9508f")]
const CLOTHS: Array[Color] = [Color("#d9503f"), Color("#e0a52c"), Color("#3f8fc0"), Color("#4fa860"), Color("#a655b0")]

var model: SolidModel = SolidModel.new()
var size: Vector2
var index: int = 0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func build(style: StringName, area: Rect2, order: int) -> SolidModel:
	size = area.size
	index = order
	rng.seed = hash(area)
	call("_" + style)
	model.limit_overhang(OVERHANG + 6.0)
	return model


func _r(from: float, to: float) -> float:
	return rng.randf_range(from, to)


func _pick(list: Array) -> Variant:
	return list[rng.randi_range(0, list.size() - 1)]


## Parte un largo en trozos desiguales de entre `least` y `most`: [principio, ancho].
func _split(total: float, least: float, most: float) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var at: float = 0.0
	while at < total - 1.0:
		var step: float = minf(_r(least, most), total - at)
		if total - at - step < least:
			step = total - at
		result.append(Vector2(at, step))
		at += step
	return result


## Rectángulo de bordes irregulares, para tierra y roca.
func _rough(area: Rect2, step: float = 95.0, jitter: float = 13.0) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var marks: PackedVector2Array = SolidModel.corners(area)
	var middle: Vector2 = area.get_center()
	for side: int in range(4):
		var from: Vector2 = marks[side]
		var to: Vector2 = marks[(side + 1) % 4]
		var parts: int = maxi(1, int(from.distance_to(to) / step))
		for part: int in range(parts):
			var point: Vector2 = from.lerp(to, float(part) / float(parts))
			var cut: float = jitter if part > 0 else jitter * 1.6
			points.append(point + (middle - point).normalized() * _r(0.0, cut))
	return points


## Suelo propio de la estructura: enseña por dónde no se pasa.
func _pad(color: Color, height: float = 7.0, rough: bool = false) -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, size)
	model.add_prism(_rough(area) if rough else SolidModel.corners(area), 0.0, height, color.darkened(0.2), color)


func _box(x: float, y: float, w: float, d: float, z: float, h: float, color: Color, cap: Color = Color.TRANSPARENT) -> void:
	model.add_box(Rect2(x, y, w, d), z, h, color, cap)


func _panel(x: float, z: float, w: float, h: float, y: float, color: Color, glow: float = 0.0, ink: bool = false) -> void:
	model.add_panel(Rect2(x, z, w, h), y, color, glow, ink)


func _tube(x: float, y: float, radius: float, z: float, h: float, color: Color, taper: float = 1.0, sides: int = 10) -> void:
	model.add_prism(SolidModel.oval(Vector2(x, y), Vector2(radius, radius * 0.8), sides), z, h, color, color.lightened(0.1), Vector2.ONE * taper, Vector2.ZERO, true)


func _crate(x: float, y: float, side: float, z: float = 0.0, color: Color = WOOD) -> void:
	_box(x, y, side, side * 0.8, z, side * 0.8, color, color.lightened(0.12))
	var front: float = y + side * 0.8
	_panel(x + side * 0.1, z + side * 0.1, side * 0.8, side * 0.13, front, color.darkened(0.25))
	_panel(x + side * 0.1, z + side * 0.56, side * 0.8, side * 0.13, front, color.darkened(0.25))


func _parcel(x: float, y: float, w: float, h: float, z: float) -> void:
	var color: Color = Color("#c99a5e").lerp(Color("#a8743f"), rng.randf())
	_box(x, y, w, w * 0.8, z, h, color, color.lightened(0.14))
	_panel(x + w * 0.42, z, w * 0.16, h, y + w * 0.8, Color("#e9d7a8"))
	_panel(x + w * 0.08, z + h * 0.25, w * 0.24, h * 0.35, y + w * 0.8, PAPER)


## Montaña con laderas y cresta; `peak` es el color de la cumbre: nieve, óxido o arena.
func _mountain(area: Rect2, h: float, color: Color, peak: Color, z: float = 0.0) -> void:
	var middle: Vector2 = area.get_center()
	var tip: Vector2 = middle + Vector2(_r(-0.12, 0.12) * area.size.x, _r(-0.04, 0.1) * area.size.y)
	var sides: int = 9
	var jag: PackedFloat32Array = PackedFloat32Array()
	for _side: int in range(sides):
		jag.append(_r(0.74, 1.08))
	var below: PackedVector3Array = PackedVector3Array()
	var steps: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(0.74, 0.3), Vector2(0.45, 0.66), Vector2(0.08, 1.0)]
	for level: int in range(steps.size()):
		var ring: PackedVector3Array = PackedVector3Array()
		var spots: PackedVector2Array = SolidModel.oval(Vector2.ZERO, area.size * 0.56, sides)
		for side: int in range(sides):
			var at: Vector2 = middle.lerp(tip, steps[level].y) + spots[side] * jag[side] * steps[level].x * (_r(0.72, 1.18) if level > 0 else 1.0)
			at = at.clamp(area.position, area.end)
			ring.append(Vector3(at.x, z + h * steps[level].y * (_r(0.8, 1.14) if level < 3 else 1.0), at.y))
		if level > 0:
			var tone: Color = peak if level == 3 else color.lightened(0.07 * float(level - 1))
			model.add_loft(below, ring, tone, tone, level == 3)
		below = ring


## Peñasco: base ancha, hombro y punta torcida.
func _rock(x: float, y: float, radius: float, h: float, color: Color, z: float = 0.0) -> void:
	var middle: Vector2 = Vector2(x, y)
	var rings: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var lean: Vector2 = Vector2(_r(-0.2, 0.2), _r(-0.12, 0.04)) * radius
	for point: Vector2 in SolidModel.oval(Vector2.ZERO, Vector2(radius, radius * 0.72), 8):
		var far: Vector2 = point * _r(0.84, 1.12)
		var levels: Array[Vector2] = [middle + far, middle + far * _r(0.86, 1.0) + lean * 0.3, middle + far * _r(0.4, 0.62) + lean]
		for ring: int in range(3):
			var high: float = [0.0, h * _r(0.42, 0.62), h][ring]
			rings[ring].append(Vector3(levels[ring].x, z + high, levels[ring].y))
	model.add_loft(rings[0], rings[1], color, color, false)
	model.add_loft(rings[1], rings[2], color.lightened(0.07), color.lightened(0.18))


func _bush(x: float, y: float, radius: float, color: Color = LEAF, z: float = 0.0) -> void:
	model.add_dome(Vector2(x, y), Vector2(radius, radius * 0.7), z, radius * 0.95, color)
	model.add_dome(Vector2(x - radius * 0.4, y + radius * 0.3), Vector2(radius, radius * 0.7) * 0.6, z, radius * 0.62, color.lightened(0.1), 8)


func _mushroom(x: float, y: float, radius: float, h: float, cap: Color, z: float = 0.0) -> void:
	_tube(x, y, radius * 0.34, z, h, Color("#efe0c2"), 0.8, 8)
	model.add_dome(Vector2(x, y), Vector2(radius, radius * 0.72), z + h * 0.88, radius * 0.72, cap)
	for spot: Vector2 in [Vector2(-0.45, 0.34), Vector2(0.12, 0.5), Vector2(0.52, 0.2)]:
		var at: Vector2 = Vector2(x, y) + spot * radius
		model.add_disc(Vector3(at.x, z + h * 0.88 + radius * 0.42, y + radius * 0.6), Vector2(radius * 0.12, radius * 0.1), Palette.HUESO, 0.0, false, 7)


## Diente con dos puntas y raíz ancha.
func _tooth(x: float, y: float, w: float, d: float, h: float, color: Color, z: float = 0.0) -> void:
	var outline: PackedVector2Array = SolidModel.oval(Vector2(x + w * 0.5, y + d * 0.5), Vector2(w, d) * 0.54, 10)
	model.add_prism(outline, z, h * 0.62, color.darkened(0.08), color, Vector2(1.08, 1.04), Vector2.ZERO, true)
	for side: float in [0.27, 0.73]:
		var bump: PackedVector2Array = SolidModel.oval(Vector2(x + w * side, y + d * 0.5), Vector2(w * 0.28, d * 0.46), 8)
		model.add_prism(bump, z + h * 0.62, h * 0.38, color, color.lightened(0.25), Vector2(0.5, 0.5), Vector2.ZERO, true)
	model.add_disc(Vector3(x + w * 0.3, z + h * 0.38, y + d * 1.02), Vector2(w * 0.07, h * 0.16), Color(1, 1, 1, 0.75), 0.0, false, 8)


## Rueda dentada de pie, mirando al sur.
func _gear(x: float, y: float, z: float, radius: float, color: Color) -> void:
	for tooth: int in range(8):
		var way: Vector2 = Vector2.from_angle(TAU * float(tooth) / 8.0)
		var from: Vector3 = Vector3(x + way.x * radius * 0.7, z + way.y * radius * 0.7, y)
		model.add_rod(from, from + Vector3(way.x, way.y, 0.0) * radius * 0.42, radius * 0.3, color.darkened(0.1))
	model.add_disc(Vector3(x, z, y + radius * 0.16), Vector2(radius, radius) * 0.84, color)
	model.add_disc(Vector3(x, z, y + radius * 0.2), Vector2(radius, radius) * 0.34, Palette.INK)


func _robot_head(x: float, y: float, side: float, z: float, color: Color, awake: bool = false) -> void:
	_box(x, y, side, side * 0.7, z, side * 0.78, color, color.lightened(0.15))
	var front: float = y + side * 0.7
	for eye: float in [0.28, 0.72]:
		model.add_disc(Vector3(x + side * eye, z + side * 0.46, front), Vector2(side, side) * 0.13, Palette.CIAN if awake else Color("#2a2140"), 0.9 if awake else 0.0)
	_panel(x + side * 0.25, z + side * 0.14, side * 0.5, side * 0.1, front, Color("#2a2140"))
	model.add_rod(Vector3(x + side * 0.5, z + side * 0.78, y + side * 0.35), Vector3(x + side * 0.6, z + side * 1.08, y + side * 0.35), side * 0.08, STEEL)


## Brazo suelto con su mano de pinza.
func _robot_arm(from: Vector3, to: Vector3, thick: float, color: Color) -> void:
	model.add_rod(from, to, thick, color)
	var way: Vector3 = (to - from).normalized()
	for turn: float in [-0.5, 0.5]:
		model.add_rod(to, to + (way + Vector3(turn, 0.25 * absf(turn), 0.0)) * thick * 1.3, thick * 0.45, STEEL)


func _paper_pile(x: float, y: float, w: float, h: float, z: float) -> void:
	var at: float = z
	while at < z + h:
		var thick: float = _r(5.0, 10.0)
		var color: Color = PAPER.darkened(_r(0.0, 0.16)) if rng.randf() < 0.8 else _pick(CLOTHS)
		_box(x + _r(-3.0, 3.0), y + _r(-2.0, 2.0), w, w * 0.7, at, thick, color)
		at += thick


func _lamp(x: float, y: float, h: float, color: Color, z: float = 0.0) -> void:
	_tube(x, y, 9.0, z, 8.0, Palette.HIERRO_OSCURO, 0.8, 8)
	model.add_rod(Vector3(x, z, y), Vector3(x, z + h, y), 5.0, Palette.HIERRO_OSCURO)
	model.add_dome(Vector2(x, y), Vector2(13.0, 10.0), z + h - 4.0, 16.0, color, 8)
	model.add_disc(Vector3(x, z + h + 2.0, y + 11.0), Vector2(8.0, 7.0), color.lightened(0.5), 1.0, false, 8)
	model.add_light(Vector3(x, z + h, y), 95.0, color)


func _sign(x: float, y: float, w: float, z: float, h: float, color: Color, strokes: int = 2) -> void:
	for leg: float in [0.2, 0.8]:
		model.add_rod(Vector3(x + w * leg, 0.0, y), Vector3(x + w * leg, z, y), 6.0, WOOD.darkened(0.3))
	_box(x, y - 4.0, w, 8.0, z, h, color)
	for line: int in range(strokes):
		var level: float = z + h * (float(strokes - line) / float(strokes + 1)) - 2.0
		_panel(x + w * 0.12, level, w * _r(0.45, 0.76), 5.0, y + 4.0, Palette.INK)


## Toldo a rayas inclinado hacia el sur.
func _awning(x: float, y: float, w: float, d: float, z: float, drop: float, color: Color) -> void:
	var stripes: int = maxi(3, int(w / 34.0))
	var step: float = w / float(stripes)
	for stripe: int in range(stripes):
		var left: float = x + step * float(stripe)
		var tone: Color = color if stripe % 2 == 0 else Palette.HUESO
		model.add_sheet(PackedVector3Array([
			Vector3(left, z, y), Vector3(left + step, z, y),
			Vector3(left + step, z - drop, y + d), Vector3(left, z - drop, y + d),
		]), tone)
		model.add_sheet(PackedVector3Array([
			Vector3(left, z - drop, y + d), Vector3(left + step, z - drop, y + d),
			Vector3(left + step * 0.5, z - drop - 13.0, y + d + 1.0),
		]), tone.darkened(0.1))


## Ventanas repartidas por la cara sur y, para la tercera persona, por la norte.
func _windows(x: float, w: float, z: float, h: float, south: float, north: float, frame: Color) -> void:
	var count: int = maxi(1, int(w / 58.0))
	var step: float = w / float(count)
	for number: int in range(count):
		var left: float = x + step * (float(number) + 0.5) - 13.0
		var lit: bool = rng.randf() < 0.45
		var glass: Color = _pick(Palette.NEONES) if lit else Color("#33416b")
		_panel(left - 3.0, z - 3.0, 32.0, h + 6.0, south, frame)
		_panel(left, z, 26.0, h, south + 0.7, glass, 0.9 if lit else 0.0)
		_panel(left + 11.5, z, 3.0, h, south + 1.4, frame)
		model.add_back_panel(Rect2(left - 3.0, z - 3.0, 32.0, h + 6.0), north, frame)
		model.add_back_panel(Rect2(left, z, 26.0, h), north - 0.7, glass, 0.9 if lit else 0.0)
		if lit:
			model.add_light(Vector3(left + 13.0, z, south), 62.0, glass)


## Escalones de tierra o roca, cada uno metido hacia dentro. Lo de atrás no tapa el paso.
func _terraces(levels: int, rise: float, inset: float, colors: Array, square: bool = false) -> Rect2:
	var area: Rect2 = Rect2(Vector2.ZERO, size)
	var last: Rect2 = area
	for level: int in range(levels):
		var base: float = rise * float(level)
		var north: float = maxf(area.position.y, base + rise - OVERHANG)
		var shape: Rect2 = Rect2(area.position.x, north, area.size.x, area.end.y - north)
		if shape.size.x < 70.0 or shape.size.y < 50.0:
			break
		area = shape
		var color: Color = colors[level % colors.size()]
		var outline: PackedVector2Array = SolidModel.corners(area) if square else _rough(area)
		var narrow: Vector2 = Vector2.ONE - Vector2(18.0, 14.0) / area.size
		if square:
			narrow = Vector2.ONE
		# Dos capas por escalón: la veta de abajo, más oscura.
		model.add_prism(outline, base, rise, color, color.lightened(0.1), narrow)
		var band: float = rise * 0.5
		if not square and shape.size.x > 160.0:
			for _crack: int in range(int(shape.size.x / 120.0)):
				var x: float = area.position.x + _r(24.0, area.size.x - 24.0)
				_panel(x, base + band * _r(0.2, 0.7), _r(18.0, 48.0), 4.0, area.end.y - 5.0, color.darkened(0.32))
		last = area
		area = area.grow_individual(-inset, -inset * 0.5, -inset, -inset * _r(0.8, 1.3))
	return last.grow_individual(-16.0, -10.0, -16.0, -18.0)


## Manchas, grietas y piedrecitas en lo alto de un terreno, para que no quede liso.
func _weather(area: Rect2, z: float, color: Color) -> void:
	_scatter(area, 105.0, func(at: Vector2) -> void:
		var kind: float = rng.randf()
		if kind < 0.42:
			var patch: Vector2 = Vector2(_r(24.0, 58.0), _r(12.0, 28.0))
			var spot: Vector2 = at.clamp(area.position + patch, (area.end - patch).max(area.position + patch))
			var outline: PackedVector2Array = PackedVector2Array()
			for point: Vector2 in SolidModel.oval(spot, patch, 9):
				outline.append(spot + (point - spot) * _r(0.74, 1.0))
			model.add_decal(outline, z, color.darkened(0.09) if rng.randf() < 0.6 else color.lightened(0.12))
		elif kind < 0.72:
			var turn: Vector2 = Vector2.from_angle(_r(-0.7, 0.7)) * _r(14.0, 24.0)
			for step: int in range(2):
				var from: Vector2 = at + turn * float(step)
				var to: Vector2 = from + turn.rotated(0.5 - float(step))
				model.add_decal(PackedVector2Array([from - Vector2(0.0, 2.2), to, from + Vector2(0.0, 2.2)]), z, color.darkened(0.38))
		else:
			for pebble: int in range(3):
				var spot: Vector2 = at + Vector2(15.0 * float(pebble), _r(-7.0, 7.0))
				model.add_decal(SolidModel.oval(spot, Vector2(5.0, 3.6) * _r(0.6, 1.3), 6), z, color.darkened(0.26))
	)


## Reparte cosas por una superficie de atrás hacia delante. `put` recibe el punto.
func _scatter(area: Rect2, spacing: float, put: Callable) -> void:
	if area.size.x <= 0.0 or area.size.y <= 0.0:
		return
	var rows: int = maxi(1, int(area.size.y / (spacing * 0.8)))
	var columns: int = maxi(1, int(area.size.x / spacing))
	var cell: Vector2 = area.size / Vector2(columns, rows)
	for row: int in range(rows):
		for column: int in range(columns):
			put.call(area.position + (Vector2(column, row) + Vector2(_r(0.25, 0.75), _r(0.3, 0.7))) * cell)
