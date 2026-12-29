class_name ActorCells
extends Node3D
## Objetos y personajes que se dibujan solos (cajas, árboles, terminales, drones, bichito...),
## puestos de pie. Mientras dura la vista, cada uno se dibuja en una casilla de una imagen
## común en vez de en la zona. La imagen de lo quieto solo se repite cuando algo cambia.

const CELL: int = 300
## Píxeles por unidad del dibujo dentro de la casilla.
const ZOOM: float = 1.5
## Lo pequeño llena su casilla: el doble de fino sin gastar más memoria (ADR 0111).
const ZOOM_SMALL: float = 3.0
const SMALL: Vector2 = Vector2(94.0, 82.0)
## Altura de los pies dentro de la casilla, desde arriba.
const FEET: float = 0.86
const TREE_CENTER: Vector2 = Vector2(22.0, -22.0)
const SPARE: int = 6
const SEEN: float = 2600.0
const LIVE_SEEN: float = 1600.0

## Lo animado se redibuja siempre que haya algo cerca.
var live: bool = false

var _view: SubViewport
var _look: ShaderMaterial
var _grid: int = 0
## Por objeto: casilla, recorte 2D y cartón 3D.
var _slots: Dictionary = {}
var _free: Array[int] = []
var _dirty: bool = true
var _on: bool = false


func setup(is_live: bool) -> void:
	live = is_live
	_view = SubViewport.new()
	_view.transparent_bg = true
	_view.disable_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_look = Card3D.look(_view.get_texture())


func has(item: Node2D) -> bool:
	return _slots.has(item)


func count() -> int:
	return _slots.size()


func add(item: Node2D) -> void:
	if _slots.has(item):
		return
	if _free.is_empty():
		_grow()
	var clip: Control = Control.new()
	clip.clip_contents = true
	clip.size = Vector2(CELL, CELL)
	_view.add_child(clip)
	var card: MeshInstance3D = Card3D.with_mesh(null, _look)
	add_child(card)
	_slots[item] = {"cell": _free.pop_front(), "clip": clip, "card": card, "zoom": _zoom_of(item)}
	_place(_slots[item])
	for drawn: CanvasItem in _drawn_parts(item):
		drawn.draw.connect(_mark)
	if _on:
		_borrow(item)
	_dirty = true


func _mark() -> void:
	_dirty = true


## Lo que se dibuja con el objeto. Los avisos van por encima de todo, en `Overlay3D`.
func _drawn_parts(item: Node2D) -> Array[CanvasItem]:
	var parts: Array[CanvasItem] = [item]
	for node: Node in item.find_children("*", "CanvasItem", true, false):
		if not Overlay3D.is_notice(node):
			parts.append(node)
	return parts


func _grow() -> void:
	var before: int = _grid
	_grid = maxi(ceili(sqrt(float(before * before + SPARE))), before + 1)
	_view.size = Vector2i.ONE * CELL * _grid
	for index: int in range(before * before, _grid * _grid):
		_free.append(index)
	for slot: Dictionary in _slots.values():
		_place(slot)
	_dirty = true


func _place(slot: Dictionary) -> void:
	var cell: int = slot["cell"]
	@warning_ignore("integer_division")
	var corner: Vector2 = Vector2(cell % _grid, cell / _grid)
	(slot["clip"] as Control).position = corner * CELL
	(slot["card"] as MeshInstance3D).mesh = _quad(Rect2(corner / _grid, Vector2.ONE / _grid), slot["zoom"])


static func _zoom_of(item: Node2D) -> float:
	var size: Vector2 = Vector2.INF
	if item is Interactable:
		size = (item as Interactable).drawn_size()
	elif item is WorldProp:
		size = (item as WorldProp).drawn_size()
	elif item is PetanqueMine:
		size = PetanqueMine.ART_RECT.size
	return ZOOM_SMALL if size.x <= SMALL.x and size.y <= SMALL.y else ZOOM


func _quad(area: Rect2, zoom: float) -> ArrayMesh:
	var side: float = CELL / zoom * WorldView.SCALE
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2(0, 1)]:
		tool.set_uv(area.position + part * area.size)
		tool.add_vertex(Vector3((part.x - 0.5) * side, (FEET - part.y) * side, 0.0))
	return tool.commit()


func set_on(on: bool) -> void:
	if on == _on:
		return
	_on = on
	for item: Variant in _slots:
		if not is_instance_valid(item):
			continue
		if on:
			_borrow(item as Node2D)
		else:
			give_back(item as CanvasItem)
	_dirty = on
	if not on:
		_view.render_target_update_mode = SubViewport.UPDATE_DISABLED


## Cambia dónde se dibuja el objeto, sin moverlo de sitio en el árbol ni en la partida.
func _borrow(item: Node2D) -> void:
	var clip: Control = _slots[item]["clip"]
	RenderingServer.canvas_item_set_parent(item.get_canvas_item(), clip.get_canvas_item())
	## Los anillos de selección y de convertir los pinta `Overlay3D`.
	for child: Node in item.get_children():
		if child is Selectable or child is Convertible:
			RenderingServer.canvas_item_set_visible((child as CanvasItem).get_canvas_item(), false)
	_settle(item)


func _settle(item: Node2D) -> void:
	var zoom: float = _slots[item]["zoom"]
	var at: Vector2 = Vector2(0.5, FEET) * CELL - _foot_of(item) * zoom
	var turned: Transform2D = Transform2D(item.rotation, item.scale * zoom, item.skew, at)
	RenderingServer.canvas_item_set_transform(item.get_canvas_item(), turned)


static func give_back(item: CanvasItem) -> void:
	if not item.is_inside_tree():
		return
	var parent: CanvasItem = item.get_parent() as CanvasItem
	var home: RID = parent.get_canvas_item() if parent != null else item.get_canvas()
	RenderingServer.canvas_item_set_parent(item.get_canvas_item(), home)
	RenderingServer.canvas_item_set_transform(item.get_canvas_item(), item.get_transform())
	RenderingServer.canvas_item_set_visible(item.get_canvas_item(), item.visible)


## Punto del dibujo que pisa el suelo. Las imágenes sueltas se centran en su sitio.
static func _foot_of(item: Node2D) -> Vector2:
	if item is Wall:
		return Vector2(TREE_CENTER.x, 0.0)
	if item is Sprite2D and (item as Sprite2D).centered:
		return Vector2(0.0, (item as Sprite2D).get_rect().size.y * 0.5 * item.scale.y)
	return Vector2.ZERO


func update(face: Basis, center: Vector2) -> void:
	var near: bool = false
	for item: Variant in _slots.keys():
		var slot: Dictionary = _slots[item]
		var card: MeshInstance3D = slot["card"]
		if not is_instance_valid(item):
			_drop(item, slot)
			continue
		var node: Node2D = item
		var close: bool = node.global_position.distance_to(center) < SEEN
		card.visible = close and node.is_inside_tree() and node.visible
		if not card.visible:
			continue
		near = near or node.global_position.distance_to(center) < LIVE_SEEN
		var ground: Vector2 = node.global_position + (TREE_CENTER if node is Wall else Vector2.ZERO)
		card.transform = Transform3D(face, WorldView.to_3d(ground))
		if live or slot.get("at", Vector2.INF) != node.position:
			slot["at"] = node.position
			_settle(node)
	if _dirty or (live and near):
		_dirty = false
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _drop(item: Variant, slot: Dictionary) -> void:
	(slot["card"] as Node).queue_free()
	(slot["clip"] as Node).queue_free()
	_free.append(slot["cell"])
	_slots.erase(item)
	_dirty = true
