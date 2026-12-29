class_name Buildings3D
extends Node3D
## Volumen de los edificios a partir de las paredes, fachadas y bloques que ya tiene la zona.
## Todo va en una sola malla; las puertas van aparte porque se abren. Alturas provisionales.

const STRUCTURE_SHADER: Shader = preload("res://view3d/structure.gdshader")
const SHADER: Shader = preload("res://view3d/building.gdshader")
const TALL: Dictionary = {Wall.Kind.SOLID: 3.4, Wall.Kind.LOW: 1.3, Wall.Kind.DOOR: 3.0}
const HOUSE_MIN: float = 110.0
const HOUSE_MAX: float = 240.0
const HOUSE_EXTRA: float = 70.0
const BUILDING_ART_SCALE: float = 0.62
## Casas de relleno fuera del mapa, en dos filas, para que no se vea el borde.
## Provisional: hasta dónde se ve la maleza y cuánto se separan las capas de su dibujo.
const THICKET_SEEN: float = 2600.0
const THICKET_LAYER: float = 0.02
const SKYLINE_ROWS: int = 2
const SKYLINE_GAP: float = 60.0
const SKYLINE_STEP: float = 330.0
const SKYLINE_DEPTH: float = 260.0
const SKYLINE_HEIGHT: float = 200.0

var _zone: ZoneBase
var _tool: SurfaceTool
var _walls: MeshInstance3D
var _doors: Dictionary = {}
var _look: ShaderMaterial
var _structure_look: ShaderMaterial
var _pending: bool = false


func setup(zone: ZoneBase) -> void:
	_zone = zone
	_look = ShaderMaterial.new()
	_look.shader = SHADER
	_walls = MeshInstance3D.new()
	_walls.material_override = _look
	_walls.scale = Vector3.ONE * WorldView.SCALE
	add_child(_walls)
	_structure_look = ShaderMaterial.new()
	_structure_look.shader = STRUCTURE_SHADER
	_build_walls()
	_build_structures()
	_build_facades()
	_build_plants()
	_build_thickets()
	_zone.actors.child_entered_tree.connect(_on_actor_changed)
	_zone.actors.child_exiting_tree.connect(_on_actor_changed)


func set_look(tint: Color, night: bool) -> void:
	for look: ShaderMaterial in [_look, _structure_look]:
		look.set_shader_parameter(&"tint", tint)
		look.set_shader_parameter(&"night", 1.0 if night else 0.0)


func update_doors() -> void:
	for door: Variant in _doors:
		(_doors[door] as MeshInstance3D).visible = is_instance_valid(door) and not (door as Wall).is_open


## Las zonas que cambian para siempre ponen y quitan paredes: se rehace la malla.
func _on_actor_changed(node: Node) -> void:
	if not node is Wall or _pending or not is_inside_tree():
		return
	_pending = true
	(func() -> void:
		_pending = false
		if is_instance_valid(_zone) and _zone.is_inside_tree():
			_build_walls()
	).call_deferred()


func _build_walls() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("tercera_persona")
	_tool = SurfaceTool.new()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for mesh_node: MeshInstance3D in _doors.values():
		mesh_node.queue_free()
	_doors.clear()
	var doors: Array[Wall] = []
	for node: Node in _zone.actors.get_children():
		if node is Wall and TALL.has((node as Wall).kind) and not (node as Wall).is_tree():
			if (node as Wall).kind == Wall.Kind.DOOR:
				doors.append(node)
			elif (node as Wall).model == null:
				_add_wall(node as Wall, rng)
	_add_skyline(rng)
	_walls.mesh = _tool.commit()
	for door: Wall in doors:
		_add_door(door)
	update_doors()


func _add_wall(wall: Wall, rng: RandomNumberGenerator) -> void:
	var height: float = wall.front_height * float(TALL[wall.kind])
	var size: Vector2 = wall.footprint.size
	if wall.kind == Wall.Kind.SOLID and maxf(size.x, size.y) >= HOUSE_MIN:
		_add_houses(wall.footprint, height, HOUSE_EXTRA, rng)
	else:
		var colors: Array[Color] = wall.kind_colors()
		_add_box(wall.footprint, height, colors[0], colors[2])


func _add_door(door: Wall) -> void:
	if door.model != null:
		_doors[door] = _raise(door.model, door.footprint.position, ZoneStructure.RISE)
		return
	_tool = SurfaceTool.new()
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var colors: Array[Color] = door.kind_colors()
	_add_box(door.footprint, door.front_height * float(TALL[door.kind]), colors[0], colors[2])
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = _tool.commit()
	node.material_override = _look
	node.scale = _walls.scale
	add_child(node)
	_doors[door] = node


## Trocea un bloque largo en casas distintas, como hace la pared 2D.
func _add_houses(area: Rect2, height: float, extra: float, rng: RandomNumberGenerator) -> void:
	var wide: bool = area.size.x >= area.size.y
	var total: float = maxf(area.size.x, area.size.y)
	var at: float = 0.0
	while at < total - 1.0:
		var step: float = minf(rng.randf_range(HOUSE_MIN, HOUSE_MAX), total - at)
		if total - at - step < HOUSE_MIN:
			step = total - at
		var scheme: Array = Wall.BLOCK_SCHEMES[rng.randi_range(0, Wall.BLOCK_SCHEMES.size() - 1)]
		var house: Rect2 = Rect2(area.position + Vector2(at, 0.0), Vector2(step, area.size.y))
		if not wide:
			house = Rect2(area.position + Vector2(0.0, at), Vector2(area.size.x, step))
		_add_box(house, height + rng.randf() * extra, scheme[0], scheme[2])
		at += step


func _add_skyline(rng: RandomNumberGenerator) -> void:
	var inner: Rect2 = Rect2(Vector2.ZERO, _zone.world_size()).merge(_zone.floor_rect().grow(SKYLINE_GAP))
	for row: int in range(SKYLINE_ROWS):
		var edge: Rect2 = inner.grow(row * SKYLINE_STEP)
		var deep: Vector2 = Vector2(SKYLINE_DEPTH, SKYLINE_DEPTH)
		var long: Vector2 = Vector2(edge.size.x + 2.0 * SKYLINE_DEPTH, SKYLINE_DEPTH)
		var height: float = SKYLINE_HEIGHT + row * SKYLINE_DEPTH
		for side: Rect2 in [
			Rect2(edge.position - deep, long),
			Rect2(Vector2(edge.position.x - deep.x, edge.end.y), long),
			Rect2(Vector2(edge.position.x - deep.x, edge.position.y), Vector2(deep.x, edge.size.y)),
			Rect2(Vector2(edge.end.x, edge.position.y), Vector2(deep.x, edge.size.y)),
		]:
			_add_houses(side, height, SKYLINE_DEPTH, rng)


func _add_box(area: Rect2, height: float, front: Color, roof: Color) -> void:
	var near: Vector3 = Vector3(area.position.x, 0.0, area.position.y)
	var far: Vector3 = Vector3(area.end.x, 0.0, area.end.y)
	var up: Vector3 = Vector3.UP * height
	var across: Vector3 = Vector3(area.size.x, 0.0, 0.0)
	var along: Vector3 = Vector3(0.0, 0.0, area.size.y)
	var side: Color = front.darkened(0.12)
	_add_face(Vector3(near.x, 0.0, far.z), across, up, front)
	_add_face(Vector3(far.x, 0.0, near.z), -across, up, front)
	_add_face(far, -along, up, side)
	_add_face(near, along, up, side)
	_add_face(Vector3(near.x, height, far.z), across, -along, roof)


func _add_face(corner: Vector3, right: Vector3, up: Vector3, color: Color) -> void:
	var size: Vector2 = Vector2(right.length(), up.length())
	_tool.set_normal(right.cross(up).normalized())
	_tool.set_color(color)
	_tool.set_uv2(size)
	for part: Vector2 in [Vector2.ZERO, Vector2.ONE, Vector2(1, 0), Vector2.ZERO, Vector2(0, 1), Vector2.ONE]:
		_tool.set_uv(part * size)
		_tool.add_vertex(corner + right * part.x + up * part.y)


## Las estructuras de cada zona, con el mismo modelo que las dibuja en 2D. Una malla por
## estructura: así la cámara descarta las que no ve.
func _build_structures() -> void:
	for node: Node in _zone.actors.get_children():
		if node is ZoneStructure:
			var structure: ZoneStructure = node
			_raise(structure.model, structure.footprint.position, structure.rise())
		elif node is PassageGate:
			_raise((node as PassageGate).model, (node as PassageGate).corner, PassageGate.RISE)
		elif node is Wall and (node as Wall).model != null and (node as Wall).kind != Wall.Kind.DOOR:
			_raise((node as Wall).model, (node as Wall).footprint.position, ZoneStructure.RISE)
		elif node is Thicket and (node as Thicket).model != null:
			var piece: Thicket = node
			var shape: MeshInstance3D = _raise(piece.model, piece.footprint.position, ZoneStructure.RISE)
			shape.visibility_range_end = THICKET_SEEN * WorldView.SCALE
			piece.tree_exiting.connect(shape.queue_free)


func _raise(model: SolidModel, at: Vector2, rise: float) -> MeshInstance3D:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	model.build_3d(tool, at, rise)
	var shape: MeshInstance3D = MeshInstance3D.new()
	shape.mesh = tool.commit()
	shape.material_override = _structure_look
	shape.scale = _walls.scale
	add_child(shape)
	return shape


## Los dibujos de las fachadas van pegados al volumen.
func _build_facades() -> void:
	for node: Node in _zone.actors.get_children():
		if node is BuildingFacade:
			var facade: BuildingFacade = node
			var size: Vector2 = Vector2(facade.art_rect.size.x, facade.art_rect.size.y * BUILDING_ART_SCALE)
			var front: MeshInstance3D = Card3D.node(facade.texture, size)
			var base: Vector2 = facade.position + Vector2(facade.art_rect.get_center().x, facade.art_rect.end.y + 2.0)
			front.position = WorldView.to_3d(base)
			add_child(front)


## Hierbas, helechos y setas de pie, en dos planos cruzados.
func _build_plants() -> void:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var empty: bool = true
	for plant: Dictionary in _zone.decor.standing_plants():
		var shape: PolyBatch = plant["shape"]
		var at: Vector2 = plant["at"]
		for turn: float in [0.4, 0.4 + PI * 0.5]:
			for index: int in range(shape.all_points().size()):
				if shape.point_colors()[index].a < 0.9:
					continue
				var point: Vector2 = shape.all_points()[index]
				tool.set_color(shape.point_colors()[index])
				tool.add_vertex(Vector3(at.x + point.x * cos(turn), index * 0.002 - point.y, at.y + point.x * sin(turn)))
				empty = false
	if empty:
		return
	var look: StandardMaterial3D = StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.vertex_color_is_srgb = true
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = _zone.atmosphere.tone()
	var plants: MeshInstance3D = Card3D.with_mesh(tool.commit(), look)
	plants.name = "Plantas"
	plants.scale = _walls.scale
	add_child(plants)


## La maleza de los caminos gira sola hacia la cámara, con el mismo dibujo que en 2D.
func _build_thickets() -> void:
	var look: StandardMaterial3D = StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.vertex_color_is_srgb = true
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	look.billboard_keep_scale = true
	## Pegada a la cámara se deshace, para no tapar al protagonista.
	look.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	look.distance_fade_min_distance = 110.0 * WorldView.SCALE
	look.distance_fade_max_distance = 240.0 * WorldView.SCALE
	look.albedo_color = _zone.atmosphere.tone()
	for node: Node in _zone.actors.get_children():
		if not node is Thicket or (node as Thicket).model != null:
			continue
		var thicket: Thicket = node
		var tool: SurfaceTool = SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points: PackedVector2Array = thicket.shape.all_points()
		var colors: PackedColorArray = thicket.shape.point_colors()
		for index: int in range(points.size()):
			if colors[index].a < 0.9:
				continue
			tool.set_color(colors[index])
			## Lo dibujado después queda un pelo más cerca: si no, las capas parpadean.
			tool.add_vertex(Vector3(points[index].x, -points[index].y, float(index) * THICKET_LAYER))
		var card: MeshInstance3D = Card3D.with_mesh(tool.commit(), look)
		card.scale = _walls.scale
		card.position = WorldView.to_3d(thicket.footprint.get_center())
		card.visibility_range_end = THICKET_SEEN * WorldView.SCALE
		thicket.tree_exiting.connect(card.queue_free)
		add_child(card)
