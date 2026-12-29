class_name ZoneDecor
extends Node2D
## Decoración fija del suelo de una zona: hierbas, chatarra, grietas, charcos y las
## sombras alargadas de los edificios. Es solo dibujo: no choca, no se recoge ni se
## convierte. Va en mallas por cuadrícula, así que solo se dibuja lo que está en pantalla.
## Usa semilla propia por zona para no tocar el generador de la partida (ADR 0058).

const CHUNK: float = 1000.0
const SHADOW_COLOR: Color = Color(0.06, 0.02, 0.12, 0.34)
## Provisionales: grupos por zona de 4000 × 4000 y piezas de cada grupo.
const CLUSTERS: int = 260
const CLUSTER_MIN: int = 3
const CLUSTER_MAX: int = 8
const CLUSTER_SPREAD: float = 150.0
const FULL_AREA: float = 16000000.0
## Hueco libre alrededor de lo que se usa o se recoge, para no confundirlo con decorado.
const CLEAR_RADIUS: float = 70.0
const GLOW_RADIUS: float = 95.0
const RIM_STEP: float = 46.0
const PUDDLE_GAP: float = 260.0
const POOL_SIDES: int = 16

## Piezas de cada bioma; las repetidas salen más.
const KINDS: Dictionary = {
	"bosque": ["grass", "grass", "grass", "fern", "mushroom", "pebbles", "puddle"],
	"ciudad": ["crack", "crack", "crack", "litter", "pebbles", "scrap", "puddle", "grass"],
	"barro": ["scrap", "scrap", "tracks", "pebbles", "puddle", "grass", "stain"],
	"taller": ["scrap", "scrap", "stain", "stain", "cable", "crack", "puddle"],
	"mercado": ["litter", "litter", "planks", "stain", "pebbles", "crack", "grass", "puddle"],
	"archivo": ["litter", "litter", "litter", "crack", "stain", "cable", "puddle"],
	"colmena": ["cells", "cells", "mushroom", "puddle", "fern", "stain"],
	"piedra": ["pebbles", "pebbles", "crack", "crack", "bones", "grass", "puddle"],
}
const UPRIGHT: Array[String] = ["grass", "fern", "mushroom"]
const GRASS: Dictionary = {
	"bosque": Color("#1f8a5c"), "ciudad": Color("#4b7a5a"), "barro": Color("#8a7a3a"),
	"mercado": Color("#a08a3c"), "colmena": Color("#7fae2a"), "piedra": Color("#7d8468"),
}
## Tierra de los caminos entre zonas.
const TRAIL: Dictionary = {
	"bosque": Color("#6a5238"), "ciudad": Color("#5d5265"), "barro": Color("#8a6a4a"),
	"taller": Color("#6b5a4c"), "mercado": Color("#8c6a48"), "archivo": Color("#7d6c58"),
	"colmena": Color("#6e6238"), "piedra": Color("#8a7768"),
}

## Puntos de luz del suelo (charcos y setas) para los halos de la noche:
## diccionarios con `at`, `radius` y `color`.
var lights: Array[Dictionary] = []
var shadows: Node2D
## Hierbas y setas: en tercera persona se ponen de pie en vez de pintarse en el suelo.
var upright: Node2D

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _chunks: Dictionary = {}
var _upright_chunks: Dictionary = {}
## Sitio, tipo y estado del azar de cada planta, para repetir su forma suelta.
var _plants: Array[Dictionary] = []
var _batch: PolyBatch
var _biome: String = "ciudad"
var _puddles: Array[Vector2] = []


## Tierra pisada de un camino, de fuera del mapa hacia dentro, donde se va perdiendo.
## Se llama antes que `scatter`, para que quede debajo de todo.
func add_trail(trail: PackedVector2Array, biome: String) -> void:
	_rng.seed = hash(trail)
	_batch = _chunk_at(trail[trail.size() / 2])
	var last: int = trail.size() - 1
	var line: PackedVector2Array = trail.duplicate()
	line.append(trail[last] + (trail[last] - trail[last - 1]).limit_length(60.0) + Vector2(_rng.randf_range(-20.0, 20.0), 0.0))
	line.append(line[last + 1] + (trail[last] - trail[last - 1]).normalized() * 90.0)
	line = _smooth(line)
	var earth: Color = TRAIL[biome]
	for layer: Array in [[70.0, earth.darkened(0.3), 0.45], [50.0, earth, 0.75], [22.0, earth.lightened(0.12), 0.6]]:
		var widths: PackedFloat32Array = PackedFloat32Array()
		var colors: PackedColorArray = PackedColorArray()
		for index: int in range(line.size()):
			var fade: float = clampf(float(line.size() - 1 - index) / float(line.size()) * 4.0, 0.0, 1.0)
			widths.append(float(layer[0]) * _rng.randf_range(0.76, 1.16) * lerpf(0.55, 1.0, fade))
			colors.append(Color(layer[1] as Color, float(layer[2]) * fade))
		_batch.add_ribbon(line, widths, colors)
	for index: int in range(2, line.size() - 6):
		var side: Vector2 = (line[index + 1] - line[index]).normalized().orthogonal()
		for way: float in [-1.0, 1.0]:
			if _rng.randf() < 0.45:
				_rock(line[index] + side * way * _rng.randf_range(50.0, 74.0), _rng.randf_range(4.0, 10.0), Palette.HIERRO_OSCURO.lerp(Palette.HUESO, _rng.randf_range(0.1, 0.35)))
			if _rng.randf() < 0.5:
				var hollow: Vector2 = line[index] + side * way * _rng.randf_range(4.0, 36.0)
				_batch.add_fan(hollow, _blob(hollow, _rng.randf_range(7.0, 17.0), 8, 0.5), Color(earth.darkened(0.3), 0.35))


## Curva suave que pasa por los mismos puntos.
func _smooth(points: PackedVector2Array) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	for index: int in range(points.size() - 1):
		var before: Vector2 = points[maxi(index - 1, 0)]
		var after: Vector2 = points[mini(index + 2, points.size() - 1)]
		for step: int in range(3):
			result.append(points[index].cubic_interpolate(points[index + 1], before, after, float(step) / 3.0))
	result.append(points[points.size() - 1])
	return result


## `keep_out` son rectángulos sin decoración y `points`, lo que se usa o se recoge.
func scatter(
	zone_id: String, biome: String, area: Rect2, keep_out: Array[Rect2], points: Array[Vector2]
) -> void:
	_rng.seed = hash("decorado_" + zone_id)
	_biome = biome
	var kinds: Array = KINDS[biome]
	for _index: int in range(int(float(CLUSTERS) * area.get_area() / FULL_AREA)):
		var center: Vector2 = _random_in(area)
		## Cada grupo repite pocas piezas: así se lee como un sitio y no como ruido.
		var main: String = kinds[_rng.randi_range(0, kinds.size() - 1)]
		for _piece: int in range(_rng.randi_range(CLUSTER_MIN, CLUSTER_MAX)):
			var kind: String = main if _rng.randf() < 0.6 else str(kinds[_rng.randi_range(0, kinds.size() - 1)])
			var at: Vector2 = center + Vector2.from_angle(_rng.randf() * TAU) * CLUSTER_SPREAD * _rng.randf()
			if area.grow(-30.0).has_point(at) and _is_free(at, keep_out, points):
				if UPRIGHT.has(kind):
					_plants.append({"at": at, "kind": kind, "state": _rng.state})
				_batch = _chunk_at(at, _upright_chunks if UPRIGHT.has(kind) else _chunks)
				call("_" + kind, at)


## Cada planta por separado, con el origen en su base. Se calcula solo si se pide.
func standing_plants() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var state: int = _rng.state
	var lit: int = lights.size()
	for plant: Dictionary in _plants:
		_rng.state = plant["state"]
		_batch = PolyBatch.new()
		call("_" + str(plant["kind"]), Vector2.ZERO)
		result.append({"at": plant["at"], "shape": _batch})
	lights.resize(lit)
	_rng.state = state
	_batch = null
	return result


## Los bloques cerrados dejan de ser un cuadrado negro: borde roto, cascotes y tejado.
func add_block(block: Rect2, accent: Color) -> void:
	_batch = _chunk_at(block.get_center())
	var roof: Color = Color("#2b2440")
	_batch.add_rect(block, Palette.INK)
	_batch.add_rect(block.grow(-10.0), roof)
	_batch.add_rect(block.grow(-26.0), roof.darkened(0.3))
	var inner: Rect2 = block.grow(-60.0)
	for _index: int in range(int(block.get_area() / 26000.0)):
		var size: Vector2 = Vector2(_rng.randf_range(34.0, 90.0), _rng.randf_range(26.0, 56.0))
		var box: Rect2 = Rect2(_random_in(Rect2(inner.position, inner.size - size)), size)
		_batch.add_rect(Rect2(box.position + LongShadow.REACH * 30.0, box.size), Color(Palette.INK, 0.6))
		_batch.add_rect(box, roof.lightened(_rng.randf_range(0.06, 0.2)))
		_batch.add_rect_outline(box, Palette.INK, 2.5)
		if _rng.randf() < 0.35:
			var tube: Rect2 = Rect2(box.position + Vector2(6.0, box.size.y - 11.0), Vector2(box.size.x - 12.0, 5.0))
			_batch.add_rect(tube, accent)
			lights.append({"at": tube.get_center(), "radius": GLOW_RADIUS * 0.8, "color": accent})
	var around: float = 2.0 * (block.size.x + block.size.y)
	for step: int in range(int(around / RIM_STEP)):
		var at: Vector2 = _on_border(block, (float(step) + _rng.randf()) * RIM_STEP)
		_rock(at, _rng.randf_range(9.0, 21.0), roof.lightened(_rng.randf_range(0.12, 0.32)))


## Sombras de lo que está en pie: diccionarios con `footprint` y `height`.
## Se recortan entre sí para que dos sombras juntas no se oscurezcan el doble.
func cast_shadows(casters: Array[Dictionary]) -> void:
	shadows = Node2D.new()
	var placed: Array[PackedVector2Array] = []
	var chunks: Dictionary = {}
	for caster: Dictionary in casters:
		var pieces: Array[PackedVector2Array] = [LongShadow.outline(caster["footprint"], float(caster["height"]))]
		var bounds: Rect2 = _bounds_of(pieces[0])
		for other: PackedVector2Array in placed:
			if not _bounds_of(other).intersects(bounds):
				continue
			var left: Array[PackedVector2Array] = []
			for piece: PackedVector2Array in pieces:
				for part: PackedVector2Array in Geometry2D.clip_polygons(piece, other):
					if not Geometry2D.is_polygon_clockwise(part):
						left.append(part)
			pieces = left
		var key: Vector2i = Vector2i(bounds.get_center() / CHUNK)
		if not chunks.has(key):
			chunks[key] = PolyBatch.new()
		for piece: PackedVector2Array in pieces:
			placed.append(piece)
			(chunks[key] as PolyBatch).add_polygon(piece, PackedColorArray([SHADOW_COLOR]))
	_mount(chunks, shadows)
	add_child(shadows)


func finish() -> void:
	_mount(_chunks, self)
	upright = Node2D.new()
	add_child(upright)
	_mount(_upright_chunks, upright)
	_chunks.clear()
	_upright_chunks.clear()
	_batch = null


func _mount(chunks: Dictionary, parent: Node2D) -> void:
	for key: Vector2i in chunks:
		var batch: PolyBatch = chunks[key]
		if batch.is_empty():
			continue
		var node: MeshInstance2D = MeshInstance2D.new()
		node.mesh = batch.build()
		parent.add_child(node)


func _chunk_at(at: Vector2, chunks: Dictionary = _chunks) -> PolyBatch:
	var key: Vector2i = Vector2i(at / CHUNK)
	if not chunks.has(key):
		chunks[key] = PolyBatch.new()
	return chunks[key]


static func _bounds_of(points: PackedVector2Array) -> Rect2:
	var bounds: Rect2 = Rect2(points[0], Vector2.ZERO)
	for point: Vector2 in points:
		bounds = bounds.expand(point)
	return bounds


func _random_in(area: Rect2) -> Vector2:
	return area.position + Vector2(_rng.randf() * area.size.x, _rng.randf() * area.size.y)


static func _is_free(at: Vector2, keep_out: Array[Rect2], points: Array[Vector2]) -> bool:
	for rect: Rect2 in keep_out:
		if rect.has_point(at):
			return false
	for point: Vector2 in points:
		if at.distance_squared_to(point) < CLEAR_RADIUS * CLEAR_RADIUS:
			return false
	return true


static func _on_border(block: Rect2, distance: float) -> Vector2:
	var left: float = fposmod(distance, 2.0 * (block.size.x + block.size.y))
	if left < block.size.x:
		return block.position + Vector2(left, 0.0)
	left -= block.size.x
	if left < block.size.y:
		return Vector2(block.end.x, block.position.y + left)
	left -= block.size.y
	if left < block.size.x:
		return block.end - Vector2(left, 0.0)
	return Vector2(block.position.x, block.end.y - (left - block.size.x))


func _blob(center: Vector2, radius: float, sides: int = 9, flat: float = 0.62) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(sides):
		var reach: float = radius * _rng.randf_range(0.72, 1.12)
		points.append(center + Vector2.from_angle(TAU * float(index) / float(sides)) * Vector2(reach, reach * flat))
	return points


## Contorno de líquido: curvo y sin picos, para que no parezca una piedra ni un objeto.
func _pool(center: Vector2, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var first: float = _rng.randf() * TAU
	var second: float = _rng.randf() * TAU
	for index: int in range(POOL_SIDES):
		var angle: float = TAU * float(index) / float(POOL_SIDES)
		var reach: float = radius * (0.86 + 0.12 * sin(angle * 2.0 + first) + 0.08 * sin(angle * 3.0 + second))
		points.append(center + Vector2.from_angle(angle) * Vector2(reach, reach * 0.55))
	return points


## Relleno con contorno. El contorno es la misma forma algo mayor por debajo: la mitad de
## triángulos que una línea alrededor.
func _outlined(center: Vector2, points: PackedVector2Array, color: Color, width: float = 2.0) -> void:
	var edge: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		edge.append(point + (point - center).normalized() * width)
	_batch.add_fan(center, edge, Palette.INK)
	_batch.add_fan(center, points, color)


func _rock(at: Vector2, radius: float, color: Color) -> void:
	_batch.add_fan(at + LongShadow.REACH * radius, _blob(at + LongShadow.REACH * radius, radius, 7), SHADOW_COLOR)
	_outlined(at, _blob(at, radius, 7, 0.75), color)
	_batch.add_line(at + Vector2(-radius * 0.45, -radius * 0.25), at + Vector2(radius * 0.15, -radius * 0.42), color.lightened(0.3), 2.0)


func _grass(at: Vector2) -> void:
	var color: Color = GRASS.get(_biome, Palette.MOHO_OSCURO)
	_batch.add_fan(at + Vector2(7.0, 3.0), _blob(at + Vector2(7.0, 3.0), 15.0, 7, 0.36), SHADOW_COLOR)
	for index: int in range(_rng.randi_range(5, 8)):
		var lean: float = (float(index) - 3.0) * 4.5 + _rng.randf_range(-3.0, 3.0)
		var root: Vector2 = at + Vector2(lean * 0.45, _rng.randf_range(-2.0, 2.0))
		var tip: Vector2 = at + Vector2(lean * 1.5, -_rng.randf_range(15.0, 32.0))
		var shade: Color = color.lightened(_rng.randf_range(0.0, 0.25)) if index % 2 == 0 else color.darkened(0.25)
		_batch.add_triangle(root + Vector2(-2.8, 0.0), tip, root + Vector2(2.8, 0.0), shade.darkened(0.3), shade)


func _fern(at: Vector2) -> void:
	var color: Color = (GRASS.get(_biome, Palette.MOHO) as Color).lerp(Palette.BERENJENA, 0.3)
	for index: int in range(7):
		var way: Vector2 = Vector2.from_angle(TAU * float(index) / 7.0 + _rng.randf_range(-0.2, 0.2))
		var tip: Vector2 = at + way * Vector2(1.0, 0.62) * _rng.randf_range(20.0, 34.0)
		var side: Vector2 = way.orthogonal() * 5.5
		var middle: Vector2 = at.lerp(tip, 0.5)
		_batch.add_triangle(at, middle + side, tip, color.darkened(0.35), color)
		_batch.add_triangle(at, tip, middle - side, color.darkened(0.45), color.darkened(0.18))


func _mushroom(at: Vector2) -> void:
	var color: Color = Palette.NEONES[_rng.randi_range(0, Palette.NEONES.size() - 1)].lerp(Palette.BERENJENA, 0.45)
	for index: int in range(_rng.randi_range(2, 4)):
		var foot: Vector2 = at + Vector2(float(index) * 13.0 - 16.0, _rng.randf_range(-6.0, 6.0))
		var high: float = _rng.randf_range(9.0, 17.0)
		var wide: float = _rng.randf_range(6.0, 11.0)
		_batch.add_fan(foot + Vector2(6.0, 2.0), _blob(foot + Vector2(6.0, 2.0), wide, 7, 0.36), SHADOW_COLOR)
		_batch.add_rect(Rect2(foot.x - 2.0, foot.y - high, 4.0, high), Palette.HUESO.darkened(0.25))
		_outlined(foot - Vector2(0.0, high), _blob(foot - Vector2(0.0, high), wide, 8, 0.6), color, 1.6)
	lights.append({"at": at - Vector2(0.0, 10.0), "radius": GLOW_RADIUS * 0.75, "color": color})


func _puddle(at: Vector2) -> void:
	for other: Vector2 in _puddles:
		if at.distance_squared_to(other) < PUDDLE_GAP * PUDDLE_GAP:
			return
	_puddles.append(at)
	var neon: Color = Palette.NEONES[_rng.randi_range(0, Palette.NEONES.size() - 1)]
	var radius: float = _rng.randf_range(30.0, 58.0)
	var edge: PackedVector2Array = _pool(at, radius)
	var middle: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in edge:
		middle.append(at.lerp(point, 0.72))
	_outlined(at, edge, neon.lerp(Palette.MORA, 0.72), 2.5)
	_batch.add_fan(at, middle, neon.lerp(Palette.MORA, 0.55))
	for shine: float in [-0.26, -0.12]:
		var from: Vector2 = at + Vector2(-0.42 - shine, shine) * radius
		_batch.add_line(from, from + Vector2(radius * 0.4, 0.0), Color(Palette.HUESO, 0.4), 2.2)
	lights.append({"at": at, "radius": GLOW_RADIUS, "color": neon})


func _crack(at: Vector2) -> void:
	var point: Vector2 = at
	var line: PackedVector2Array = PackedVector2Array([point])
	var way: float = 1.0 if _rng.randf() < 0.5 else -1.0
	for step: int in range(_rng.randi_range(4, 7)):
		point += Vector2(_rng.randf_range(4.0, 24.0) * way, _rng.randf_range(-6.0, 20.0))
		line.append(point)
		if step == 2:
			var twig: Vector2 = point + Vector2(-way * _rng.randf_range(10.0, 22.0), _rng.randf_range(10.0, 24.0))
			_batch.add_line(point, twig, Color(Palette.INK, 0.6), 1.8)
	_batch.add_polyline(line, Color(Palette.INK, 0.75), 2.6)


func _pebbles(at: Vector2) -> void:
	for _index: int in range(_rng.randi_range(2, 5)):
		var spot: Vector2 = at + Vector2(_rng.randf_range(-26.0, 26.0), _rng.randf_range(-16.0, 16.0))
		_rock(spot, _rng.randf_range(4.0, 11.0), Palette.HIERRO_OSCURO.lerp(Palette.HUESO, _rng.randf_range(0.05, 0.35)))


func _scrap(at: Vector2) -> void:
	var metal: Color = Palette.HIERRO_OSCURO if _rng.randf() < 0.5 else Palette.OXIDO
	var turn: Transform2D = Transform2D(_rng.randf() * TAU, at)
	var half: Vector2 = Vector2(_rng.randf_range(12.0, 24.0), _rng.randf_range(7.0, 13.0))
	var plate: PackedVector2Array = turn * PackedVector2Array([
		-half, Vector2(half.x * 0.6, -half.y), Vector2(half.x, 0.0), half, Vector2(-half.x, half.y * 0.7),
	])
	_batch.add_fan(at + Vector2(5.0, 4.0), Transform2D(0.0, Vector2(5.0, 4.0)) * plate, SHADOW_COLOR)
	_outlined(at, plate, metal)
	_batch.add_line(turn * Vector2(-half.x * 0.6, 0.0), turn * Vector2(half.x * 0.5, 0.0), metal.lightened(0.3), 2.0)
	var pipe: Vector2 = at + Vector2(_rng.randf_range(-26.0, 26.0), _rng.randf_range(10.0, 20.0))
	var end: Vector2 = pipe + Vector2.from_angle(_rng.randf_range(-0.6, 0.6)) * _rng.randf_range(18.0, 34.0)
	_batch.add_line(pipe, end, Palette.INK, 8.0)
	_batch.add_line(pipe, end, Palette.HIERRO.darkened(0.2), 4.0)


func _cable(at: Vector2) -> void:
	var color: Color = Palette.MORA if _rng.randf() < 0.6 else Palette.OXIDO_OSCURO
	var line: PackedVector2Array = PackedVector2Array()
	var phase: float = _rng.randf() * TAU
	var slope: float = _rng.randf_range(-0.5, 0.5)
	for index: int in range(12):
		var x: float = float(index) * 11.0 - 60.0
		line.append(at + Vector2(x, x * slope + sin(phase + float(index) * 0.75) * 11.0))
	_batch.add_polyline(line, Palette.INK, 6.5)
	_batch.add_polyline(line, color.lightened(0.15), 3.0)


func _stain(at: Vector2) -> void:
	var radius: float = _rng.randf_range(20.0, 48.0)
	_batch.add_fan(at, _pool(at, radius), Color(Palette.INK, 0.28))
	_batch.add_fan(at, _pool(at, radius * 0.6), Color(Palette.INK, 0.3))


func _tracks(at: Vector2) -> void:
	var way: Vector2 = Vector2.from_angle(_rng.randf_range(-0.7, 0.7))
	for index: int in range(9):
		var middle: Vector2 = at + way * (float(index) * 14.0 - 60.0)
		for lane: float in [-13.0, 13.0]:
			var spot: Vector2 = middle + way.orthogonal() * lane
			_batch.add_line(spot - way.orthogonal() * 5.0, spot + way.orthogonal() * 5.0, Color(Palette.INK, 0.42), 6.0)


func _litter(at: Vector2) -> void:
	for _index: int in range(_rng.randi_range(2, 4)):
		var spot: Vector2 = at + Vector2(_rng.randf_range(-30.0, 30.0), _rng.randf_range(-20.0, 20.0))
		var turn: Transform2D = Transform2D(_rng.randf() * TAU, spot)
		var half: Vector2 = Vector2(9.0, 6.5) * _rng.randf_range(0.7, 1.15)
		var paper: Color = Palette.HUESO.darkened(_rng.randf_range(0.12, 0.38))
		_outlined(spot, turn * PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]), paper, 1.5)
		_batch.add_line(turn * Vector2(-half.x * 0.6, -1.0), turn * Vector2(half.x * 0.6, -1.0), Color(Palette.INK, 0.5), 1.4)


func _planks(at: Vector2) -> void:
	for index: int in range(_rng.randi_range(2, 4)):
		var turn: Transform2D = Transform2D(_rng.randf_range(-0.7, 0.7), at + Vector2(_rng.randf_range(-12.0, 12.0), float(index) * 9.0))
		var half: Vector2 = Vector2(_rng.randf_range(18.0, 32.0), 3.8)
		var wood: Color = Palette.OXIDO.lerp(Palette.HUESO, _rng.randf_range(0.05, 0.35)).darkened(0.15)
		_outlined(turn.origin, turn * PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)]), wood, 1.8)


func _cells(at: Vector2) -> void:
	var color: Color = Palette.OBRA.lerp(Palette.OXIDO_OSCURO, _rng.randf_range(0.45, 0.7))
	for index: int in range(_rng.randi_range(3, 7)):
		var middle: Vector2 = at + Vector2(float(index % 3) * 27.0 + float((index / 3) % 2) * 13.5, float(index / 3) * 17.0)
		var points: PackedVector2Array = PackedVector2Array()
		for corner: int in range(6):
			points.append(middle + Vector2.from_angle(TAU * (float(corner) + 0.5) / 6.0) * Vector2(14.5, 10.5))
		_outlined(middle, points, color.darkened(_rng.randf_range(0.0, 0.35)))


func _bones(at: Vector2) -> void:
	for _index: int in range(_rng.randi_range(1, 3)):
		var from: Vector2 = at + Vector2(_rng.randf_range(-18.0, 18.0), _rng.randf_range(-12.0, 12.0))
		var to: Vector2 = from + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(14.0, 24.0)
		_batch.add_line(from, to, Palette.INK, 7.0)
		for end: Vector2 in [from, to]:
			_outlined(end, _blob(end, 4.6, 7, 0.9), Palette.HUESO.darkened(0.15), 1.4)
		_batch.add_line(from, to, Palette.HUESO.darkened(0.15), 3.6)
