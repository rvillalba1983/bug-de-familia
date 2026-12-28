class_name Overlay3D
extends CanvasLayer
## Avisos sobre la tercera persona: bocadillos, teclas E y Q, vida, golpes y selección.
## Los que ya existen en la zona se dibujan aquí, en el punto de la pantalla que les toca.

const FLOATING: StringName = &"floating_notice"
const NOTICE_RANGE: float = 1100.0
const BAR_RANGE: float = 900.0
const KEY_SCALE: float = 1.7
const SIGN_SCALE: float = 1.1
## En 2D los bocadillos flotan muy por encima de la cabeza; aquí basta con menos.
const BUBBLE_LIFT: float = 0.65
const RING_POINTS: int = 28
const BAR: Vector2 = Vector2(64.0, 8.0)

var _zone: ZoneBase
var _camera: OrbitCamera
var _canvas: Control
## Avisos que ahora se dibujan aquí.
var _held: Dictionary = {}
var _grounded: Dictionary = {}


func setup(zone: ZoneBase, camera: OrbitCamera) -> void:
	_zone = zone
	_camera = camera
	## Por debajo de todos los paneles.
	layer = 1
	visible = false
	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_paint)
	add_child(_canvas)


## Lo que no forma parte del cuerpo de nadie.
static func is_notice(node: Node) -> bool:
	return node.is_in_group(FLOATING) or node is Convertible or node is Selectable


func set_on(on: bool) -> void:
	visible = on
	var marks: Array[Node] = get_tree().get_nodes_in_group(SelectionSystem.GROUP)
	for node: Node in marks + get_tree().get_nodes_in_group(Convertible.GROUP):
		var mark: CanvasItem = node as CanvasItem
		RenderingServer.canvas_item_set_visible(mark.get_canvas_item(), mark.visible and not on)
	if on:
		return
	for held: Dictionary in [_held, _grounded]:
		for item: Variant in held:
			if is_instance_valid(item):
				ActorCells.give_back(item as CanvasItem)
		held.clear()


func update() -> void:
	for node: Node in get_tree().get_nodes_in_group(FLOATING):
		if node is CanvasItem and _zone.is_ancestor_of(node):
			_place(node as CanvasItem)
	for held: Dictionary in [_held, _grounded]:
		for item: Variant in held.keys():
			if not is_instance_valid(item):
				held.erase(item)
	_canvas.queue_redraw()


func _place(item: CanvasItem) -> void:
	var rid: RID = item.get_canvas_item()
	if not _held.has(item):
		_held[item] = true
		RenderingServer.canvas_item_set_parent(rid, _canvas.get_canvas_item())
	var spot: Dictionary = _spot_of(item)
	var ground: Vector2 = spot["at"]
	var top: Vector3 = WorldView.to_3d(ground, spot["height"])
	var near: bool = ground.distance_to(_zone.player.global_position) < NOTICE_RANGE
	var shown: bool = item.visible and near and not _camera.is_position_behind(top)
	RenderingServer.canvas_item_set_visible(rid, shown)
	if not shown:
		return
	var screen: Vector2 = _camera.unproject_position(top)
	var size: Vector2 = Vector2.ONE
	if item is SpeechBubble:
		size = (item as SpeechBubble).pop_scale()
	elif item is KeyHint:
		size *= KEY_SCALE
	elif item is Control:
		size *= minf(_unit_pixels(top), SIGN_SCALE)
		screen -= (item as Control).size * 0.5 * size
	else:
		size *= _unit_pixels(top)
	RenderingServer.canvas_item_set_transform(rid, Transform2D(0.0, size, 0.0, screen))


## Sitio en el suelo y altura de un aviso, que en 2D es solo un punto más arriba.
func _spot_of(item: CanvasItem) -> Dictionary:
	if item is KeyHint and (item as KeyHint).target() != null:
		var used: Interactable = (item as KeyHint).target()
		return {"at": used.global_position, "height": used.art_height() + KeyHint.GAP}
	if item is Control:
		return {"at": (item as Control).get_global_rect().get_center(), "height": 60.0}
	var host: Node2D = item.get_parent() as Node2D
	var own: Node2D = item as Node2D
	if host == null or host == _zone.actors or host == _zone.ground:
		return {"at": own.global_position, "height": 0.0}
	var lift: float = BUBBLE_LIFT if item is SpeechBubble else 1.0
	return {"at": host.global_position, "height": -own.position.y * lift}


## Píxeles de pantalla que mide una unidad de la zona a esa distancia.
func _unit_pixels(spot: Vector3) -> float:
	var up: Vector2 = _camera.unproject_position(spot + Vector3.UP * WorldView.SCALE * 10.0)
	return _camera.unproject_position(spot).distance_to(up) * 0.1


## Dibujos tumbados que cuelgan de un personaje: se pintan con el suelo.
func lay_down(item: Node2D) -> void:
	var rid: RID = item.get_canvas_item()
	if not _grounded.has(item):
		_grounded[item] = true
		RenderingServer.canvas_item_set_parent(rid, _zone.ground.get_canvas_item())
	RenderingServer.canvas_item_set_transform(rid, item.global_transform)


func _paint() -> void:
	var center: Vector2 = _zone.player.global_position
	for child: Node in _zone.actors.get_children():
		var guard: Guard = child as Guard
		if guard == null or guard.is_down() or guard.global_position.distance_to(center) > BAR_RANGE:
			continue
		_paint_windup(guard)
		if guard.health < guard.full_health and not Figure3D.draws_itself(guard):
			_paint_health(guard)
	for node: Node in get_tree().get_nodes_in_group(Convertible.GROUP):
		if (node as Convertible).highlighted:
			_paint_convertible(node as Convertible)
	var chosen: Selectable = _zone.selection.current
	if is_instance_valid(chosen):
		_paint_choice(chosen)


func _paint_health(guard: Guard) -> void:
	var top: Vector3 = WorldView.to_3d(guard.global_position, guard.visual.art_height() + 14.0)
	if _camera.is_position_behind(top):
		return
	var bar: Rect2 = Rect2(_camera.unproject_position(top) - BAR * 0.5, BAR)
	_canvas.draw_rect(bar.grow(3.0), Palette.INK)
	bar.size.x *= guard.health / guard.full_health
	_canvas.draw_rect(bar, GuardVisual.COLOR_ALERT)


## El golpe que se prepara: su alcance en el suelo, o la línea de tiro.
func _paint_windup(guard: Guard) -> void:
	var attack: GuardAttack = guard.attack
	if attack.windup_left <= 0.0:
		return
	if not attack.is_ranged():
		_paint_ring(guard.global_position, float(attack.weapon["range"]), GuardVisual.COLOR_WINDUP)
		return
	var from: Vector3 = WorldView.to_3d(guard.global_position, 30.0)
	var to: Vector3 = WorldView.to_3d(attack.aim_point, 30.0)
	if not _camera.is_position_behind(from) and not _camera.is_position_behind(to):
		var aim: PackedVector2Array = [_camera.unproject_position(from), _camera.unproject_position(to)]
		_canvas.draw_line(aim[0], aim[1], GuardVisual.COLOR_WINDUP, 4.0)


func _paint_convertible(mark: Convertible) -> void:
	_paint_ring(mark.global_position, Convertible.RADIUS, Convertible.COLOR_HIGHLIGHT)
	var side: Vector2 = Vector2.RIGHT.rotated(OrbitCamera.yaw) * (Convertible.RADIUS + KeyHint.SIZE)
	var spot: Vector3 = WorldView.to_3d(mark.global_position + side, 20.0)
	if _camera.is_position_behind(spot):
		return
	_canvas.draw_set_transform(_camera.unproject_position(spot), 0.0, Vector2.ONE * KEY_SCALE)
	KeyHint.draw_key(_canvas, Vector2.ZERO, "Q")
	_canvas.draw_set_transform(Vector2.ZERO)


func _paint_choice(chosen: Selectable) -> void:
	_paint_ring(chosen.global_position, Selectable.RADIUS, Selectable.COLOR_RING)
	var guard: Guard = chosen.get_parent() as Guard
	var tall: float = guard.visual.art_height() if guard != null else chosen.reach_up
	var top: Vector3 = WorldView.to_3d(chosen.global_position, tall + 30.0)
	if chosen.hint_key == "" or _camera.is_position_behind(top):
		return
	var at: Vector2 = _camera.unproject_position(top) - Vector2(Selectable.HINT_WIDTH * 0.5, 0.0)
	var font: Font = ThemeDB.fallback_font
	var text: String = tr(chosen.hint_key)
	var middle: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
	var width: float = Selectable.HINT_WIDTH
	_canvas.draw_string_outline(font, at, text, middle, width, Selectable.HINT_SIZE, Selectable.HINT_OUTLINE, Color.BLACK)
	_canvas.draw_string(font, at, text, middle, width, Selectable.HINT_SIZE, Selectable.COLOR_RING)


func _paint_ring(center: Vector2, radius: float, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(RING_POINTS + 1):
		var spot: Vector3 = WorldView.to_3d(center + Vector2.from_angle(TAU * index / RING_POINTS) * radius, 1.0)
		if _camera.is_position_behind(spot):
			return
		points.append(_camera.unproject_position(spot))
	_canvas.draw_polyline(points, color, 4.0, true)
