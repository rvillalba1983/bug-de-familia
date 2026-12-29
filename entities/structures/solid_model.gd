class_name SolidModel
extends RefCounted
## Cuerpos sencillos (cajas, prismas, bolas) descritos una sola vez y dibujados en las dos
## vistas: de lado y desde arriba en 2D, y como malla en tercera persona (ADR 0108).
## Los puntos son (x, altura, y): `y` crece hacia abajo en la pantalla, como en la zona.
## Se dibujan en el orden en que se añaden: primero lo de atrás y lo de abajo.

const INK_WIDTH: float = 2.4
## Cuánto se oscurece un cuerpo junto al suelo.
const FOOT_SHADE: float = 0.2
const FOOT_HEIGHT: float = 46.0
const LIGHT: Vector3 = Vector3(-0.4, 0.78, 0.48)
## Una cara así de grande no lleva tinta en 3D: no es un rectángulo.
const NO_EDGE: float = 100000.0
const LIFT: float = 1.2

## Caras: puntos en sentido horario vistas desde fuera, color, brillo de noche y tinta.
var _faces: Array[Dictionary] = []
## Halos de noche: `at` (en el suelo de la pantalla 2D), `radius` y `color`.
var lights: Array[Dictionary] = []


func face_count() -> int:
	return _faces.size()


## Cuerpo entre dos contornos con el mismo número de puntos, en sentido horario desde arriba.
func add_loft(base: PackedVector3Array, top: PackedVector3Array, color: Color, cap: Color, ink: bool = true, glow: float = 0.0) -> void:
	var count: int = base.size()
	for index: int in range(count):
		var next: int = (index + 1) % count
		_add_face(PackedVector3Array([base[index], base[next], top[next], top[index]]), color, glow, ink)
	_add_face(top, cap, glow, ink)


## Prisma de suelo a techo; `taper` encoge el techo hacia su centro y `lean` lo desplaza.
func add_prism(outline: PackedVector2Array, z: float, height: float, color: Color, cap: Color, taper: Vector2 = Vector2.ONE, lean: Vector2 = Vector2.ZERO, ink: bool = true, glow: float = 0.0) -> void:
	var center: Vector2 = Vector2.ZERO
	for point: Vector2 in outline:
		center += point / float(outline.size())
	var base: PackedVector3Array = PackedVector3Array()
	var top: PackedVector3Array = PackedVector3Array()
	for point: Vector2 in outline:
		var high: Vector2 = center + (point - center) * taper + lean
		base.append(Vector3(point.x, z, point.y))
		top.append(Vector3(high.x, z + height, high.y))
	add_loft(base, top, color, cap, ink, glow)


func add_box(area: Rect2, z: float, height: float, color: Color, cap: Color = Color.TRANSPARENT, glow: float = 0.0) -> void:
	add_prism(corners(area), z, height, color, color if cap.a == 0.0 else cap, Vector2.ONE, Vector2.ZERO, true, glow)


## Media bola o bola entera achatada, por anillos.
func add_dome(center: Vector2, reach: Vector2, z: float, height: float, color: Color, sides: int = 10) -> void:
	var ring: PackedVector3Array = _ring(center, reach, z, sides)
	for step: int in range(1, 4):
		var turn: float = PI * 0.5 * float(step) / 3.4
		var next: PackedVector3Array = _ring(center, reach * cos(turn), z + height * sin(turn), sides)
		add_loft(ring, next, color, color.lightened(0.08), false)
		ring = next
	_outline_ring(center, reach, z, height, sides)


## Palo entre dos puntos cualesquiera.
func add_rod(from: Vector3, to: Vector3, width: float, color: Color, ink: bool = true) -> void:
	var way: Vector3 = (to - from).normalized()
	var side: Vector3 = way.cross(Vector3.BACK if absf(way.y) > 0.7 else Vector3.UP).normalized() * width * 0.5
	var other: Vector3 = way.cross(side.normalized()).normalized() * width * 0.5
	var base: PackedVector3Array = PackedVector3Array()
	var top: PackedVector3Array = PackedVector3Array()
	for offset: Vector3 in [-side - other, side - other, side + other, -side + other]:
		base.append(from + offset)
		top.append(to + offset)
	add_loft(base, top, color, color.lightened(0.1), ink)


## Lámina plana con cualquier forma: carteles, telas, cristales. Se ve por los dos lados.
## `hide_2d` es para las que desde arriba quedan de espaldas.
func add_sheet(points: PackedVector3Array, color: Color, glow: float = 0.0, ink: bool = true, hide_2d: bool = false) -> void:
	var face: Dictionary = {"points": points, "color": color, "glow": glow, "ink": ink, "sheet": true}
	if hide_2d:
		face["only_3d"] = true
	_faces.append(face)


## Hoja de un cuerpo cerrado: se sombrea según mira y solo se ve por fuera.
func add_leaf(points: PackedVector3Array, color: Color) -> void:
	_add_face(points, color, 0.0, true)


## Rectángulo pegado a una cara que mira al sur, en el plano `y`; `area` es (x, altura).
func add_panel(area: Rect2, y: float, color: Color, glow: float = 0.0, ink: bool = false) -> void:
	add_sheet(_upright(corners(area), y + LIFT), color, glow, ink)


## Lo mismo en la cara que mira al norte: desde arriba no se ve, así que solo va en 3D.
func add_back_panel(area: Rect2, y: float, color: Color, glow: float = 0.0) -> void:
	_faces.append({"points": _upright(corners(area), y - LIFT), "color": color, "glow": glow, "ink": false, "sheet": true, "only_3d": true})


## Disco de pie que mira al sur.
func add_disc(center: Vector3, reach: Vector2, color: Color, glow: float = 0.0, ink: bool = true, sides: int = 12) -> void:
	add_sheet(_upright(oval(Vector2(center.x, center.y), reach, sides), center.z + LIFT), color, glow, ink)


## Mancha tumbada sobre una superficie a la altura `z`.
func add_decal(points: PackedVector2Array, z: float, color: Color, glow: float = 0.0, ink: bool = false) -> void:
	var flat: PackedVector3Array = PackedVector3Array()
	for point: Vector2 in points:
		flat.append(Vector3(point.x, z + LIFT, point.y))
	add_sheet(flat, color, glow, ink)


func add_light(at: Vector3, radius: float, color: Color) -> void:
	lights.append({"at": Vector2(at.x, at.z - at.y), "up": at.y, "radius": radius, "color": color})


static func corners(area: Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y),
	])


static func oval(center: Vector2, reach: Vector2, sides: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(sides):
		points.append(center + Vector2.from_angle(TAU * (float(index) + 0.5) / float(sides)) * reach)
	return points


## Halos de noche con el origen puesto en `at`.
func lights_at(at: Vector2) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for light: Dictionary in lights:
		var placed: Dictionary = light.duplicate()
		placed["at"] = at + light["at"]
		result.append(placed)
	return result


## Lo que ocupa el dibujo 2D, con el origen de los puntos en la esquina de arriba.
func drawn_bounds() -> Rect2:
	var result: Rect2 = Rect2()
	for index: int in range(_faces.size()):
		var points: PackedVector3Array = _faces[index]["points"]
		if index == 0:
			result.position = _flat(points[0])
		for point: Vector3 in points:
			result = result.expand(_flat(point))
	return result


## Encoge las alturas lo justo para que nada asome más de `most` por detrás de la huella:
## si no, escondería lo que hay al otro lado.
func limit_overhang(most: float) -> void:
	var fit: float = 1.0
	for face: Dictionary in _faces:
		for point: Vector3 in face["points"]:
			if point.y > 1.0:
				fit = minf(fit, (point.z + most) / point.y)
	if fit >= 1.0:
		return
	for face: Dictionary in _faces:
		var points: PackedVector3Array = face["points"]
		for index: int in range(points.size()):
			points[index].y *= fit
		face["points"] = points
	for light: Dictionary in lights:
		light["at"].y += float(light["up"]) * (1.0 - fit)


func build_2d() -> ArrayMesh:
	var batch: PolyBatch = PolyBatch.new()
	for face: Dictionary in _faces:
		if face.has("only_3d"):
			continue
		var points: PackedVector3Array = face["points"]
		var shown: PackedVector2Array = PackedVector2Array()
		for point: Vector3 in points:
			shown.append(_flat(point))
		var turn: float = _turn_of(shown)
		if absf(turn) < 1.0 or (turn < 0.0 and not face.has("sheet")):
			continue
		var shade: float = 1.0 if face.has("sheet") else _shade(points)
		var color: Color = face["color"]
		for index: int in range(1, shown.size() - 1 if color.a > 0.0 else 1):
			for corner: int in [0, index, index + 1]:
				batch.add_vertex(shown[corner], _lit(color, shade, points[corner].y, face["glow"]))
		if face["ink"]:
			shown.append(shown[0])
			batch.add_polyline(shown, Palette.INK, INK_WIDTH)
	return batch.build()


## Añade el volumen a una malla 3D. `rise` estira las alturas: en 2D van encogidas.
func build_3d(tool: SurfaceTool, at: Vector2, rise: float) -> void:
	for face: Dictionary in _faces:
		if face.has("only_2d"):
			continue
		var points: PackedVector3Array = PackedVector3Array()
		for point: Vector3 in face["points"]:
			points.append(Vector3(at.x + point.x, point.y * rise, at.y + point.z))
		var normal: Vector3 = _normal(points)
		if normal == Vector3.ZERO:
			continue
		_emit(tool, points, normal, face)
		if face.has("sheet"):
			points.reverse()
			_emit(tool, points, -normal, face)


func _emit(tool: SurfaceTool, points: PackedVector3Array, normal: Vector3, face: Dictionary) -> void:
	var color: Color = face["color"]
	## El canal alfa lleva el brillo: `structure.gdshader` lo lee al revés.
	color.a = 1.0 - float(face["glow"])
	var is_quad: bool = points.size() == 4 and bool(face["ink"])
	var size: Vector2 = Vector2(points[0].distance_to(points[1]), points[1].distance_to(points[2])) if is_quad else Vector2(NO_EDGE, NO_EDGE)
	var marks: Array[Vector2] = [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]
	tool.set_normal(normal)
	tool.set_color(color)
	tool.set_uv2(size)
	for index: int in range(1, points.size() - 1):
		for corner: int in [0, index, index + 1]:
			tool.set_uv(marks[corner] if is_quad else size * 0.5)
			tool.add_vertex(points[corner])


func _add_face(points: PackedVector3Array, color: Color, glow: float, ink: bool) -> void:
	_faces.append({"points": points, "color": color, "glow": glow, "ink": ink})


## Tinta alrededor de una bola: la silueta, no cada anillo. Solo hace falta en 2D.
func _outline_ring(center: Vector2, reach: Vector2, z: float, height: float, sides: int) -> void:
	var half: PackedVector3Array = PackedVector3Array()
	for index: int in range(sides + 1):
		var way: Vector2 = Vector2.from_angle(PI * float(index) / float(sides))
		half.append(Vector3(center.x + way.x * reach.x, z, center.y + way.y * reach.y))
	for index: int in range(1, sides):
		var way: Vector2 = Vector2.from_angle(PI + PI * float(index) / float(sides))
		half.append(Vector3(center.x + way.x * reach.x, z - way.y * height, center.y + way.y * reach.y * 0.4))
	_faces.append({"points": half, "color": Color.TRANSPARENT, "glow": 0.0, "ink": true, "sheet": true, "only_2d": true})


static func _ring(center: Vector2, reach: Vector2, z: float, sides: int) -> PackedVector3Array:
	var points: PackedVector3Array = PackedVector3Array()
	for point: Vector2 in oval(center, reach, sides):
		points.append(Vector3(point.x, z, point.y))
	return points


static func _upright(points: PackedVector2Array, y: float) -> PackedVector3Array:
	var result: PackedVector3Array = PackedVector3Array()
	for point: Vector2 in points:
		result.append(Vector3(point.x, point.y, y))
	return result


static func _flat(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z - point.y)


static func _turn_of(points: PackedVector2Array) -> float:
	var total: float = 0.0
	for index: int in range(points.size()):
		total += points[index].cross(points[(index + 1) % points.size()])
	return total


static func _normal(points: PackedVector3Array) -> Vector3:
	var total: Vector3 = Vector3.ZERO
	for index: int in range(1, points.size() - 1):
		total -= (points[index] - points[0]).cross(points[index + 1] - points[0])
	return total.normalized()


static func _shade(points: PackedVector3Array) -> float:
	return 0.66 + 0.46 * maxf(_normal(points).dot(LIGHT), 0.0)


static func _lit(color: Color, shade: float, height: float, glow: float) -> Color:
	var foot: float = FOOT_SHADE * (1.0 - clampf(height / FOOT_HEIGHT, 0.0, 1.0))
	var strength: float = lerpf(shade * (1.0 - foot), 1.0, glow)
	return Color(minf(color.r * strength, 1.0), minf(color.g * strength, 1.0), minf(color.b * strength, 1.0), color.a)
