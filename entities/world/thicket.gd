class_name Thicket
extends StaticBody2D
## Maleza que estrecha un camino entre zonas (ADR 0107): rocas, matorral y restos del lugar.
## Choca y entra en `_all_blockers()`. Su origen es el borde de abajo de la huella, para el
## orden de dibujo. Va en una sola malla y su forma depende solo de dónde está.

const TALL: Vector2 = Vector2(62.0, 96.0)
## Lo que asoma por los lados de la huella: así no se ve una hilera de cajas.
const OVERHANG: float = 22.0
const LEAF: Dictionary = {
	"bosque": Color("#1c6e55"), "ciudad": Color("#4d6b4a"), "barro": Color("#776a34"),
	"taller": Color("#5d6340"), "mercado": Color("#8a7434"), "archivo": Color("#6b6a55"),
	"colmena": Color("#6b8f2a"), "piedra": Color("#6d7159"),
}
## Dónde se amontona basura entre la maleza.
const JUNK: Array[String] = ["ciudad", "taller", "barro", "archivo", "mercado"]

var footprint: Rect2
## El dibujo, que la tercera persona pone de pie.
var shape: PolyBatch = PolyBatch.new()
## Con volumen propio si no es maleza; si lo es, null.
var model: SolidModel

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


## `style` es el tipo de paso (ADR 0109): fuera de los senderos no hay maleza, sino lo suyo.
func setup(area: Rect2, biome: String, style: String = "sendero") -> void:
	footprint = area
	position = Vector2(area.get_center().x, area.end.y)
	collision_layer = PhysicsLayers.WALLS
	collision_mask = 0
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = area.size
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = box
	collider.position = Vector2(0.0, -area.size.y * 0.5)
	add_child(collider)
	_rng.seed = hash(area)
	var drawing: MeshInstance2D = MeshInstance2D.new()
	if style == "sendero":
		_grow(area.size, LEAF[biome], JUNK.has(biome))
		drawing.mesh = shape.build()
	else:
		model = PassageStructures.new().build(StringName(style), area, 0)
		drawing.mesh = model.build_2d()
		drawing.position = Vector2(-area.size.x * 0.5, -area.size.y)
	add_child(drawing)


func _grow(size: Vector2, leaf: Color, has_junk: bool) -> void:
	var half: float = size.x * 0.5
	var shade: Vector2 = Vector2(16.0, 2.0)
	shape.add_fan(shade, _blob(shade, Vector2(half + OVERHANG, size.y * 0.5), 12), Color(Palette.INK, 0.34))
	var tall: float = _rng.randf_range(TALL.x, TALL.y)
	# De atrás hacia delante: matorral, trastos, rocas y hierba.
	for index: int in range(5):
		var side: float = lerpf(-half, half, float(index) / 4.0) + _rng.randf_range(-8.0, 8.0)
		var high: float = tall * (1.0 - 0.45 * absf(side) / maxf(half, 1.0))
		_bush(Vector2(side, -high * 0.55), Vector2(half * 0.42 + 12.0, high * 0.5), leaf.darkened(0.12 + 0.08 * (index % 2)))
	if has_junk:
		_plank(Vector2(_rng.randf_range(-half, half) * 0.5, -tall * 0.35))
	for _index: int in range(_rng.randi_range(2, 3)):
		var radius: float = _rng.randf_range(15.0, 26.0)
		_rock(Vector2(_rng.randf_range(-half, half), -radius * 0.45), radius)
	_bush(Vector2(_rng.randf_range(-half, half) * 0.7, -15.0), Vector2(30.0, 20.0), leaf)
	for _index: int in range(4):
		_tuft(Vector2(_rng.randf_range(-half - OVERHANG, half + OVERHANG), _rng.randf_range(-3.0, 4.0)), leaf.lightened(0.18))


func _blob(center: Vector2, reach: Vector2, sides: int, rough: float = 0.14) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(sides):
		var way: Vector2 = Vector2.from_angle(TAU * float(index) / float(sides))
		points.append(center + way * reach * _rng.randf_range(1.0 - rough, 1.0 + rough))
	return points


func _outlined(center: Vector2, points: PackedVector2Array, color: Color) -> void:
	var edge: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		edge.append(point + (point - center).normalized() * 3.0)
	shape.add_fan(center, edge, Palette.INK)
	shape.add_fan(center, points, color)


## Bola de hojas con el borde a picos, luz arriba y ramitas secas.
func _bush(center: Vector2, reach: Vector2, color: Color) -> void:
	_outlined(center, _blob(center, reach, 17, 0.17), color)
	var lit: Vector2 = center + Vector2(-reach.x * 0.16, -reach.y * 0.24)
	shape.add_fan(lit, _blob(lit, reach * 0.62, 13, 0.2), color.lightened(0.12))
	for _index: int in range(5):
		var at: Vector2 = center + Vector2(_rng.randf_range(-0.6, 0.6), _rng.randf_range(-0.55, 0.45)) * reach
		shape.add_line(at, at + Vector2(_rng.randf_range(-7.0, 7.0), -8.0), color.darkened(0.42), 2.4)


func _rock(at: Vector2, radius: float) -> void:
	var color: Color = Palette.HIERRO_OSCURO.lerp(Palette.HUESO, _rng.randf_range(0.1, 0.3))
	_outlined(at, _blob(at, Vector2(radius, radius * 0.8), 8), color)
	shape.add_line(at + Vector2(-radius * 0.5, -radius * 0.3), at + Vector2(radius * 0.2, -radius * 0.5), color.lightened(0.28), 2.6)


## Tabla podrida o chapa clavada de cualquier manera.
func _plank(at: Vector2) -> void:
	var turn: Transform2D = Transform2D(_rng.randf_range(-1.1, 1.1), at)
	var half: Vector2 = Vector2(_rng.randf_range(30.0, 46.0), 7.0)
	var color: Color = Palette.OXIDO.lerp(Palette.BERENJENA, _rng.randf_range(0.25, 0.6))
	_outlined(at, turn * PackedVector2Array([-half, Vector2(half.x * 0.9, -half.y), half, Vector2(-half.x, half.y * 0.6)]), color)
	shape.add_line(turn * Vector2(-half.x * 0.7, 0.0), turn * Vector2(half.x * 0.6, 1.0), color.darkened(0.35), 2.0)


func _tuft(at: Vector2, color: Color) -> void:
	for index: int in range(5):
		var lean: float = (float(index) - 2.0) * 5.0
		var tip: Vector2 = at + Vector2(lean * 1.6, -_rng.randf_range(14.0, 28.0))
		shape.add_triangle(at + Vector2(lean * 0.5 - 2.6, 0.0), tip, at + Vector2(lean * 0.5 + 2.6, 0.0), color.darkened(0.35), color)
