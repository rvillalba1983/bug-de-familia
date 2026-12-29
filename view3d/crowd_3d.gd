class_name Crowd3D
extends Node3D
## Todos los vecinos en tercera persona. Las piezas de todos salen de la misma hoja, así que
## se dibujan en una sola llamada; las sombras redondas, en otra.

const PIECES: int = 1500
const BLOBS: int = 260
const SEEN: float = 1600.0
const PIECE_GAP: float = 0.012
const BLOB_RADIUS: float = 0.62
const BLOB_COLOR: Color = Color(0.06, 0.02, 0.12, 0.42)
const FLASH_GAIN: float = 2.0
## Caja que cubre cualquier zona, para que no se descarte el dibujo.
const BOUNDS: AABB = AABB(Vector3(-10.0, -5.0, -10.0), Vector3(400.0, 40.0, 400.0))

## Sentado en el sillón, el protagonista no pisa el suelo.
var show_player_blob: bool = true

var _zone: ZoneBase
var _cells: ActorCells
var _pieces: MultiMesh
var _blobs: MultiMesh
var _stash: Node2D
var _figures: Dictionary = {}
var _piece_count: int = 0
var _blob_count: int = 0
var _sheet: Vector2


func setup(zone: ZoneBase, live_cells: ActorCells) -> void:
	_zone = zone
	_cells = live_cells
	_sheet = PieceAtlas.texture().get_size()
	var corner: QuadMesh = QuadMesh.new()
	corner.size = Vector2.ONE
	corner.center_offset = Vector3(0.5, -0.5, 0.0)
	_pieces = _batch(corner, PIECES, true, Card3D.look(PieceAtlas.texture(), true))
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = BLOB_RADIUS
	disc.bottom_radius = BLOB_RADIUS
	disc.height = 0.004
	disc.rings = 0
	disc.radial_segments = 20
	var dark: StandardMaterial3D = StandardMaterial3D.new()
	dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dark.albedo_color = BLOB_COLOR
	_blobs = _batch(disc, BLOBS, false, dark)
	_stash = Node2D.new()
	_stash.visible = false
	add_child(_stash)


func _batch(shape: Mesh, count: int, colored: bool, look: Material) -> MultiMesh:
	var batch: MultiMesh = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = colored
	batch.use_custom_data = colored
	batch.mesh = shape
	batch.instance_count = count
	batch.visible_instance_count = 0
	var node: MultiMeshInstance3D = MultiMeshInstance3D.new()
	node.multimesh = batch
	node.material_override = look
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = BOUNDS
	add_child(node)
	return batch


## Cuántos vecinos se están dibujando; lo usan las pruebas.
func drawn() -> int:
	return _blob_count - int(show_player_blob)


func set_on(on: bool) -> void:
	for figure: Figure3D in _figures.values():
		if on:
			figure.wake()
		else:
			figure.rest()


func update(face: Basis, center: Vector2) -> void:
	_piece_count = 0
	_blob_count = 0
	if show_player_blob:
		_add_blob(_zone.player.global_position, 1.0)
	for child: Node in _zone.actors.get_children():
		var guard: Guard = child as Guard
		if guard != null and not Figure3D.draws_itself(guard):
			_update_guard(guard, face, center)
	for guard: Variant in _figures.keys():
		if not is_instance_valid(guard):
			(_figures[guard] as Figure3D).free_all()
			_figures.erase(guard)
	_pieces.visible_instance_count = _piece_count
	_blobs.visible_instance_count = _blob_count


func _update_guard(guard: Guard, face: Basis, center: Vector2) -> void:
	if not _figures.has(guard):
		_figures[guard] = Figure3D.new(guard, _stash)
	var figure: Figure3D = _figures[guard]
	if not guard.visible or guard.global_position.distance_squared_to(center) > SEEN * SEEN:
		figure.rest()
		return
	figure.wake()
	if guard.visual.strange != null:
		figure.show_strange(self, face)
		return
	_add_blob(guard.global_position, guard.visual.individual_scale)
	_show_load(guard, figure, face)
	var facing: Vector2 = Vector2.from_angle(guard.detector.facing_angle).rotated(-OrbitCamera.heading())
	var view: int = GuardVisual.view_for(facing)
	var mirrored: bool = GuardVisual.is_mirrored(facing)
	if Figure3D.has_rig(guard):
		_add_pieces(guard, figure.pieces(view, mirrored), face)
	else:
		_show_flat(guard, figure, view, mirrored, face)


func _add_pieces(guard: Guard, sprites: Array, face: Basis) -> void:
	var origin: Vector3 = WorldView.to_3d(guard.global_position)
	var root: Node2D = guard.visual.rig_root
	var bend: Transform2D = root.transform if root != null else Transform2D.IDENTITY
	var color: Color = _color_of(guard)
	var depth: float = 0.0
	for sprite: Sprite2D in sprites:
		if _piece_count >= PIECES:
			return
		var flat: Transform2D = bend * sprite.global_transform
		var size: Vector2 = sprite.region_rect.size
		var right: Vector3 = Vector3(flat.x.x, -flat.x.y, 0.0) * size.x * WorldView.SCALE
		var up: Vector3 = Vector3(-flat.y.x, flat.y.y, 0.0) * size.y * WorldView.SCALE
		var shift: Vector3 = Vector3(flat.origin.x * WorldView.SCALE, -flat.origin.y * WorldView.SCALE, depth)
		_pieces.set_instance_transform(_piece_count, Transform3D(face * Basis(right, up, Vector3.BACK), origin + face * shift))
		var corner: Vector2 = sprite.region_rect.position / _sheet
		_pieces.set_instance_custom_data(_piece_count, Color(corner.x, corner.y, size.x / _sheet.x, size.y / _sheet.y))
		_pieces.set_instance_color(_piece_count, color)
		_piece_count += 1
		depth += PIECE_GAP


func _show_load(guard: Guard, figure: Figure3D, face: Basis) -> void:
	var art: String = guard.visual.carried
	if art != figure.load_art:
		figure.load_art = art
		if figure.load_card != null:
			figure.load_card.queue_free()
			figure.load_card = null
		if not art.is_empty():
			var drawing: Texture2D = PropArt.texture(art)
			var height: float = GuardVisual.LOAD_HEIGHT
			figure.load_card = Card3D.node(drawing, Vector2(height * drawing.get_size().aspect(), height))
			add_child(figure.load_card)
	if figure.load_card != null:
		figure.load_card.visible = true
		figure.load_card.transform = Transform3D(face, WorldView.to_3d(guard.global_position, guard.visual.load_height()))


## Mismo color que en la partida, con el destello de los golpes.
static func _color_of(guard: Guard) -> Color:
	var color: Color = guard.visual.tint()
	var root: Node2D = guard.visual.rig_root
	if root == null:
		return color
	var look: ShaderMaterial = root.material as ShaderMaterial
	if look != null:
		var flash: float = float(look.get_shader_parameter(&"flash"))
		color = Color(color.r + flash * FLASH_GAIN, color.g + flash * FLASH_GAIN, color.b + flash * FLASH_GAIN)
	color.a = root.modulate.a
	return color


func _show_flat(guard: Guard, figure: Figure3D, view: int, mirrored: bool, face: Basis) -> void:
	var views: Array[Texture2D] = guard.visual.art_views
	var art: Texture2D = views[mini(view, views.size() - 1)]
	if art == null:
		return
	var height: float = guard.visual.art_height()
	if figure.flat == null:
		figure.flat = Card3D.node(art, Vector2(height * art.get_size().aspect(), height), GuardVisual.ART_FEET)
		add_child(figure.flat)
	figure.flat.visible = true
	var look: ShaderMaterial = figure.flat.material_override
	if look.get_shader_parameter(&"tex") != art:
		look.set_shader_parameter(&"tex", art)
	look.set_shader_parameter(&"mul", guard.visual.tint())
	## La misma postura que en 2D, con el eje vertical al revés.
	var bend: Transform2D = BodyPose.of(guard)
	var hop: float = -bend.origin.y
	var side: float = -1.0 if mirrored else 1.0
	var swell: Vector2 = guard.visual.bend
	var pose: Basis = face * Basis(
		Vector3(bend.x.x, -bend.x.y, 0.0) * side * swell.x, Vector3(-bend.y.x, bend.y.y, 0.0) * swell.y, Vector3.BACK
	)
	if guard.is_down():
		pose = face * Basis(Vector3.BACK, PI * 0.5)
		hop = height * 0.2
	figure.flat.transform = Transform3D(pose, WorldView.to_3d(guard.global_position, hop))


func _add_blob(at: Vector2, size: float) -> void:
	if _blob_count < BLOBS:
		var flat: Basis = Basis.from_scale(Vector3(size, 1.0, size))
		_blobs.set_instance_transform(_blob_count, Transform3D(flat, WorldView.to_3d(at, 0.6)))
		_blob_count += 1
