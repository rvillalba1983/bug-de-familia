class_name LoosePiece
extends RefCounted
## Dibuja una pieza del cuerpo suelta: arrancada, tumbada en el suelo y con los cables fuera.
##
## Usa las mismas formas que lleva puestas el protagonista, así que lo que se ve en el suelo es
## lo que luego se lleva (ADR 0085). Cada aspecto se calcula una vez y se pinta en una llamada.

const COLOR_RIM: Color = Color("#f6e7c8")
const COLOR_SHADOW: Color = Color(0.05, 0.02, 0.09, 0.32)
const COLOR_OIL: Color = Color(0.07, 0.03, 0.12, 0.4)
const COLOR_SOCKET: Color = Color("#8894b5")
const COLOR_COPPER: Color = Color("#ff9a3c")
const CABLES: Array[Color] = [Color("#00e5ff"), Color("#ff1f8f"), Color("#ffd400")]
## Largo de la pieza en el altar, en unidades de mundo.
const LENGTH: float = 74.0
## En el suelo se ven a la mitad (decisión del director del 28-dic).
const GROUND_SCALE: float = 0.5
const GROUND_HEIGHT: float = 28.0
const RIM: float = 1.7
const OUTLINE: float = 1.8
## Lo tumbado se ve algo aplastado desde la cámara del juego.
const FLATTEN: float = 0.88
const SHADOW_SHIFT: Vector2 = Vector2(7.0, 5.0)
const OVAL_POINTS: int = 20
const SLOTS: Dictionary = {
	BodyPiece.Kind.HEAD: ModularBody.Slot.HEAD,
	BodyPiece.Kind.ARM: ModularBody.Slot.ARM_MAIN_LEFT,
	BodyPiece.Kind.LEG: ModularBody.Slot.LEG_LEFT,
}
## Giro al caer, y por dónde se arrancó: punto del recuadro de la pieza y hacia dónde salen los cables.
const FALLEN: Dictionary = {
	BodyPiece.Kind.HEAD: {"turn": -0.45, "stump": Vector2(0.62, 0.96), "out": Vector2(0.1, 1.0)},
	BodyPiece.Kind.ARM: {"turn": 0.3, "stump": Vector2(0.98, 0.1), "out": Vector2(1.0, -0.25)},
	BodyPiece.Kind.LEG: {"turn": 0.5, "stump": Vector2(0.74, 0.02), "out": Vector2(0.15, -1.0)},
}
## De pie, para el altar: la mano hacia arriba.
const UPRIGHT_TURN: Dictionary = {BodyPiece.Kind.HEAD: 0.0, BodyPiece.Kind.ARM: 2.65, BodyPiece.Kind.LEG: 0.0}

static var _meshes: Dictionary = {}


## Aspecto de una pieza sin dueño: siempre el mismo para el mismo sitio, sin gastar azar.
static func variant_for(kind: BodyPiece.Kind, source: String) -> int:
	return 1 + posmod(hash(source), int(BodyPiece.VISUAL_VARIANTS[kind]) - 1)


## Tumbada, con el origen del nodo en el suelo, justo debajo.
static func draw_fallen(canvas: CanvasItem, kind: BodyPiece.Kind, variant: int) -> void:
	canvas.draw_mesh(_mesh(kind, variant, false), null, Transform2D(0.0, Vector2.ONE * GROUND_SCALE, 0.0, Vector2.ZERO))


## De pie y limpia, con la base en `base`.
static func draw_upright(canvas: CanvasItem, kind: BodyPiece.Kind, variant: int, base: Vector2) -> void:
	canvas.draw_mesh(_mesh(kind, variant, true), null, Transform2D(0.0, base))


static func _mesh(kind: BodyPiece.Kind, variant: int, upright: bool) -> ArrayMesh:
	var key: String = "%d/%d/%s" % [kind, variant, upright]
	if not _meshes.has(key):
		_meshes[key] = _build(kind, variant, upright)
	return _meshes[key]


static func _build(kind: BodyPiece.Kind, variant: int, upright: bool) -> ArrayMesh:
	var shapes: Array = ProtagonistArt.piece_shapes(SLOTS[kind], kind, variant)
	var bounds: Rect2 = _bounds(shapes, Transform2D.IDENTITY)
	var pose: Dictionary = FALLEN[kind]
	var zoom: float = LENGTH / bounds.size.length()
	var turn: float = UPRIGHT_TURN[kind] if upright else pose["turn"]
	# Unas caen hacia un lado y otras hacia el otro.
	var mirror: float = -1.0 if not upright and variant % 2 == 1 else 1.0
	var flat: float = 1.0 if upright else FLATTEN
	var place: Transform2D = (
		Transform2D(0.0, Vector2(mirror, flat), 0.0, Vector2.ZERO) * Transform2D(turn, Vector2(zoom, zoom), 0.0, Vector2.ZERO)
	)
	var laid: Rect2 = _bounds(shapes, place)
	place.origin = -Vector2(laid.get_center().x, laid.end.y)
	var batch: PolyBatch = PolyBatch.new()
	if not upright:
		_add_ground(batch, shapes, place, Rect2(laid.position + place.origin, laid.size))
	var stump: Vector2 = place * (bounds.position + bounds.size * (pose["stump"] as Vector2))
	var out: Vector2 = place.basis_xform(pose["out"] as Vector2).normalized()
	if not upright:
		_add_cables(batch, stump, out, variant)
	for shape: Dictionary in shapes:
		if shape.has("outline"):
			batch.add_polyline(place * (shape["outline"] as PackedVector2Array), COLOR_RIM, OUTLINE + RIM * 2.0)
	for shape: Dictionary in shapes:
		_add_shape(batch, shape, place, zoom)
	return batch.build()


static func _add_shape(batch: PolyBatch, shape: Dictionary, place: Transform2D, zoom: float) -> void:
	if shape.has("line"):
		batch.add_polyline(place * (shape["line"] as PackedVector2Array), shape["color"] as Color, maxf((shape["width"] as float) * zoom, 1.0))
		return
	batch.add_polygon(place * (shape["points"] as PackedVector2Array), shape["colors"] as PackedColorArray)
	if (shape["width"] as float) > 0.0:
		batch.add_polyline(place * (shape["outline"] as PackedVector2Array), Palette.INK, OUTLINE)


## Mancha de aceite, sombra con la forma de la pieza y tornillos perdidos.
static func _add_ground(batch: PolyBatch, shapes: Array, place: Transform2D, laid: Rect2) -> void:
	var middle: Vector2 = Vector2(0.0, laid.get_center().y + laid.size.y * 0.25)
	_add_oval(batch, middle, Vector2(laid.size.x * 0.46, laid.size.y * 0.3), COLOR_OIL)
	var points: PackedVector2Array = PackedVector2Array()
	for shape: Dictionary in shapes:
		if shape.has("points"):
			points.append_array(place * (shape["points"] as PackedVector2Array))
	var hull: PackedVector2Array = Geometry2D.convex_hull(points)
	hull.remove_at(hull.size() - 1)
	batch.add_polygon(Transform2D(0.0, SHADOW_SHIFT) * hull, PackedColorArray([COLOR_SHADOW]))
	for bolt: Vector2 in [Vector2(-0.62, 0.1), Vector2(0.56, 0.42), Vector2(0.2, 0.6)]:
		var at: Vector2 = laid.get_center() + bolt * laid.size
		_add_oval(batch, at, Vector2(4.6, 3.9), Palette.INK)
		_add_oval(batch, at + Vector2(-0.4, -0.5), Vector2(3.0, 2.4), COLOR_SOCKET)
		_add_oval(batch, at + Vector2(-0.4, -0.5), Vector2(1.2, 1.0), Palette.INK)


## Por donde se arrancó: un casquillo de metal y tres cables con el cobre al aire.
static func _add_cables(batch: PolyBatch, stump: Vector2, out: Vector2, variant: int) -> void:
	var side: Vector2 = out.orthogonal()
	for index: int in range(CABLES.size()):
		var spread: float = float(index - 1)
		var reach: float = 9.0 + 3.0 * float((variant + index) % 3)
		var points: PackedVector2Array = PackedVector2Array()
		for step: int in range(7):
			var ratio: float = step / 6.0
			var bend: float = spread * (3.0 + 7.0 * ratio) + sin(ratio * PI * 1.6 + index) * 2.0
			points.append(stump + out * reach * ratio + side * bend + Vector2(0.0, 4.0 * ratio * ratio))
		batch.add_polyline(points, Palette.INK, 5.4)
		batch.add_polyline(points, CABLES[index], 2.6)
		var tip: Vector2 = points[6] - points[5]
		batch.add_line(points[6], points[6] + tip * 1.6, Palette.INK, 4.2)
		batch.add_line(points[6], points[6] + tip * 1.4, COLOR_COPPER, 2.0)


static func _add_oval(batch: PolyBatch, center: Vector2, radius: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(OVAL_POINTS):
		points.append(center + Vector2.from_angle(TAU * index / OVAL_POINTS) * radius)
	batch.add_fan(center, points, color)


static func _bounds(shapes: Array, place: Transform2D) -> Rect2:
	var bounds: Rect2 = Rect2()
	var first: bool = true
	for shape: Dictionary in shapes:
		for point: Vector2 in place * (shape["points" if shape.has("points") else "line"] as PackedVector2Array):
			bounds = Rect2(point, Vector2.ZERO) if first else bounds.expand(point)
			first = false
	return bounds
