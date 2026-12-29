class_name Armchair3D
extends Node3D
## Sillón con palomitas desde el que el protagonista ve una batalla (ADR 0118).
## Todo está hecho aquí con formas de Godot. En metros; quien se sienta mira hacia +X.

enum Mood { EAT, CHEER, JUMP, SULK }

const CLOTH: Color = Color("#c2304f")
const CLOTH_LIGHT: Color = Color("#e0506a")
const PATCH: Color = Color("#ffd400")
const WOOD: Color = Color("#5a3a24")
const RUG: Color = Color("#3b2a6b")
const RUG_EDGE: Color = Color("#00c2d8")
const CORN: Color = Color("#fff2c0")
const STRIPES: int = 12
const INK_WIDTH: float = 0.022
const SEAT_TOP: float = 0.52
## Lo que baja el dibujo para que la cadera quede en el asiento.
const HERO_DROP: float = 0.72
const HERO_AT: Vector3 = Vector3(-0.02, 0.0, 0.12)
const BUCKET_AT: Vector3 = Vector3(0.42, SEAT_TOP + 0.2, 0.4)
const CORN_COUNT: int = 34
const BURST: int = 46
const HOP: float = 0.32
const HOP_RATE: float = 11.0

var mood: Mood = Mood.EAT
## Altura a la que está ahora por los botes.
var lift: float = 0.0

var _time: float = 0.0
var _bucket: Node3D
var _burst: CPUParticles3D


func _init() -> void:
	name = "Sillon"
	_build_rug()
	_build_seat()
	_build_bucket()
	_build_burst()


## `real` son segundos de verdad: a x4 no se mueve cuatro veces más deprisa.
func advance(real: float) -> void:
	_time += real
	var beat: float = absf(sin(_time * HOP_RATE * 0.5))
	lift = beat * HOP if mood == Mood.JUMP else 0.0
	if mood == Mood.CHEER:
		lift = beat * HOP * 0.25
	_bucket.position = BUCKET_AT + Vector3(0.0, lift * 0.8, 0.0)
	_bucket.rotation.z = sin(_time * HOP_RATE) * (0.22 if mood == Mood.JUMP else 0.03)


func throw_popcorn() -> void:
	_burst.restart()


## Sitio del dibujo del protagonista, de cara a la cámara.
func hero_transform(face: Basis) -> Transform3D:
	return Transform3D(face, global_transform * HERO_AT + Vector3.UP * (SEAT_TOP - HERO_DROP + lift))


func head() -> Vector3:
	return global_transform * HERO_AT + Vector3.UP * (SEAT_TOP + 1.05 + lift)


func pose() -> Dictionary:
	return pose_of(mood, _time)


## Postura sentada: come palomitas, anima, salta o se enfurruña.
static func pose_of(what: Mood, time: float) -> Dictionary:
	var made: Dictionary = ProtagonistArt.pose_for({})
	var kick: float = sin(time * 9.0) * (0.22 if what == Mood.JUMP else 0.06)
	var parts: Dictionary = {"leg_left": -1.2 + kick, "leg_right": -1.0 - kick}
	var wave: float = sin(time * HOP_RATE)
	match what:
		Mood.EAT:
			## Del cubo a la boca y vuelta.
			var bite: float = 0.5 - 0.5 * cos(time * 3.4)
			parts["arm_main_right"] = lerpf(-0.2, 0.35, bite)
			parts["arm_main_left"] = lerpf(-0.9, -2.3, bite)
			parts["head"] = 0.05 * sin(time * 6.8)
		Mood.CHEER:
			parts["arm_main_left"] = 1.7 + wave * 0.35
			parts["arm_extra_left"] = 0.35 * wave
			parts["arm_extra_right"] = -0.35 * wave
			parts["head"] = 0.09 * wave
		Mood.JUMP:
			parts["arm_main_left"] = 2.1 + wave * 0.3
			parts["arm_main_right"] = -2.1 + wave * 0.3
			parts["arm_extra_left"] = 0.5 + 0.3 * wave
			parts["arm_extra_right"] = -0.5 + 0.3 * wave
			parts["head"] = 0.14 * wave
		Mood.SULK:
			parts["arm_main_left"] = -0.8
			parts["arm_main_right"] = 0.5
			parts["head"] = 0.24 + 0.03 * sin(time * 2.0)
	made["parts"] = parts
	return made


func _build_rug() -> void:
	_disc(1.5, 0.02, RUG_EDGE)
	_disc(1.38, 0.03, RUG)


func _disc(radius: float, height: float, color: Color) -> void:
	var shape: CylinderMesh = CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	var node: MeshInstance3D = Card3D.with_mesh(shape, _paint(color))
	node.position.y = 0.03
	add_child(node)


func _build_seat() -> void:
	for x: float in [-0.5, 0.5]:
		for z: float in [-0.6, 0.6]:
			_box(Vector3(0.12, 0.14, 0.12), Vector3(x, 0.09, z), WOOD)
	_box(Vector3(1.25, 0.24, 1.4), Vector3(0.0, 0.26, 0.0), CLOTH)
	_box(Vector3(1.1, 0.16, 0.98), Vector3(0.08, SEAT_TOP - 0.08, 0.0), CLOTH_LIGHT)
	var back: Node3D = _box(Vector3(0.3, 1.3, 1.36), Vector3(-0.66, 0.92, 0.0), CLOTH)
	back.rotation.z = 0.14
	_roll(0.17, 1.36, Vector3(-0.75, 1.57, 0.0), Vector3(PI * 0.5, 0.0, 0.0), CLOTH_LIGHT)
	for side: float in [-1.0, 1.0]:
		_box(Vector3(1.2, 0.42, 0.24), Vector3(0.02, 0.5, side * 0.64), CLOTH)
		_roll(0.16, 1.24, Vector3(0.03, 0.74, side * 0.64), Vector3(0.0, 0.0, PI * 0.5), CLOTH_LIGHT)
	_box(Vector3(0.3, 0.24, 0.02), Vector3(-0.2, 0.46, 0.77), PATCH)
	_build_cup()


## Refresco en el brazo del sillón.
func _build_cup() -> void:
	var cup: Node3D = _roll(0.07, 0.2, Vector3(-0.2, 0.99, 0.66), Vector3.ZERO, Color("#00c2d8"))
	var straw: Node3D = _roll(0.012, 0.22, Vector3(0.02, 0.18, 0.0), Vector3(0.0, 0.0, -0.25), Color.WHITE)
	straw.reparent(cup, false)


func _build_bucket() -> void:
	_bucket = Node3D.new()
	_bucket.position = BUCKET_AT
	add_child(_bucket)
	var shape: CylinderMesh = CylinderMesh.new()
	shape.top_radius = 0.25
	shape.bottom_radius = 0.17
	shape.height = 0.4
	shape.radial_segments = STRIPES * 2
	shape.rings = 0
	var look: StandardMaterial3D = _paint(Color.WHITE)
	look.albedo_texture = _stripes()
	look.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_outlined(shape, look, _bucket)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = CORN_COUNT
	var grain: SphereMesh = _grain()
	var looks: Array[StandardMaterial3D] = [_paint(CORN), _paint(CORN.darkened(0.12)), _paint(PATCH.lightened(0.4))]
	for index: int in range(CORN_COUNT):
		var spot: Vector2 = Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 0.23
		var node: MeshInstance3D = Card3D.with_mesh(grain, looks[index % looks.size()])
		node.position = Vector3(spot.x, 0.31 - spot.length() * 0.5 + rng.randf() * 0.04, spot.y)
		_bucket.add_child(node)


func _build_burst() -> void:
	_burst = CPUParticles3D.new()
	_burst.emitting = false
	_burst.one_shot = true
	_burst.amount = BURST
	_burst.lifetime = 1.3
	_burst.explosiveness = 0.92
	_burst.mesh = _grain()
	_burst.material_override = _paint(CORN)
	_burst.direction = Vector3(0.25, 1.0, 0.0)
	_burst.spread = 32.0
	_burst.initial_velocity_min = 2.4
	_burst.initial_velocity_max = 5.0
	_burst.position = BUCKET_AT + Vector3(0.0, 0.25, 0.0)
	add_child(_burst)


func _grain() -> SphereMesh:
	var grain: SphereMesh = SphereMesh.new()
	grain.radius = 0.04
	grain.height = 0.07
	grain.radial_segments = 7
	grain.rings = 4
	return grain


## Rayas rojas y blancas; la fila de abajo es la que usan las tapas del cilindro.
func _stripes() -> ImageTexture:
	var image: Image = Image.create_empty(STRIPES, 2, false, Image.FORMAT_RGB8)
	for x: int in range(STRIPES):
		image.set_pixel(x, 0, Color("#e02840") if x % 2 == 0 else Color.WHITE)
		image.set_pixel(x, 1, CORN)
	return ImageTexture.create_from_image(image)


func _box(size: Vector3, at: Vector3, color: Color) -> Node3D:
	var shape: BoxMesh = BoxMesh.new()
	shape.size = size
	var node: Node3D = _outlined(shape, _paint(color), self)
	node.position = at
	return node


func _roll(radius: float, length: float, at: Vector3, turn: Vector3, color: Color) -> Node3D:
	var shape: CylinderMesh = CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = length
	shape.radial_segments = 20
	shape.rings = 0
	var node: Node3D = _outlined(shape, _paint(color), self)
	node.position = at
	node.rotation = turn
	return node


## La forma y, detrás, otra algo mayor vuelta del revés que le hace de trazo.
func _outlined(shape: PrimitiveMesh, look: Material, host: Node3D) -> Node3D:
	var node: MeshInstance3D = Card3D.with_mesh(shape, look)
	host.add_child(node)
	var ink: StandardMaterial3D = StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = Palette.INK
	ink.cull_mode = BaseMaterial3D.CULL_FRONT
	var border: MeshInstance3D = Card3D.with_mesh(shape, ink)
	var size: Vector3 = shape.get_aabb().size
	border.scale = Vector3.ONE + Vector3.ONE * INK_WIDTH * 2.0 / size
	node.add_child(border)
	return node


func _paint(color: Color) -> StandardMaterial3D:
	var look: StandardMaterial3D = StandardMaterial3D.new()
	look.albedo_color = color
	look.roughness = 1.0
	look.metallic_specular = 0.0
	return look
