class_name ThirdPersonView
extends Node3D
## Segunda vista de la partida, en 3D y desde detrás del protagonista (ADR 0084).
## Solo lee la zona 2D y la dibuja de otra forma: ni mueve, ni decide, ni guarda nada.

## Capas de dibujo de la zona. En 3D la cámara 2D solo enseña los paneles.
const LAYER_PANELS: int = 1
const LAYER_GROUND: int = 2
const LAYER_STANDING: int = 4
const LAYER_ALL: int = 0xFFFFFFFF
const TONE_SECONDS: float = 1.0
## Margen, en píxeles, para acertar con el ratón a un personaje.
const PICK_MARGIN: float = 26.0

var zone: ZoneBase
var camera: OrbitCamera
var crowd: Crowd3D
var overlay: Overlay3D
var is_on: bool = false

var _sky: Sky3D
var _ground: Ground3D
var _buildings: Buildings3D
var _hero: Hero3D
var _still: ActorCells
var _moving: ActorCells
var _rain: Rain3D
var _tone: Color = Color.TRANSPARENT
var _tone_left: float = 0.0


func setup(new_zone: ZoneBase) -> void:
	zone = new_zone
	name = "TerceraPersona"
	process_mode = Node.PROCESS_MODE_ALWAYS
	## Después de que la partida haya colocado a todos.
	process_priority = 1000


func _ready() -> void:
	_sort_layers()
	camera = OrbitCamera.new()
	add_child(camera)
	camera.setup(zone)
	camera.ordered.connect(_on_ordered)
	_sky = Sky3D.new()
	add_child(_sky)
	_ground = Ground3D.new()
	add_child(_ground)
	_ground.setup(zone)
	_buildings = Buildings3D.new()
	add_child(_buildings)
	_buildings.setup(zone)
	_hero = Hero3D.new()
	add_child(_hero)
	_hero.setup(zone)
	_still = ActorCells.new()
	add_child(_still)
	_still.setup(false)
	_moving = ActorCells.new()
	add_child(_moving)
	_moving.setup(true)
	crowd = Crowd3D.new()
	add_child(crowd)
	crowd.setup(zone, _moving)
	overlay = Overlay3D.new()
	add_child(overlay)
	overlay.setup(zone, camera)
	_rain = Rain3D.new()
	add_child(_rain)
	for node: Node in zone.actors.get_children():
		_sort_actor(node)
	zone.actors.child_entered_tree.connect(_sort_later)
	visible = false


## Al irse la zona se va todo con ella: solo hay que devolver la pantalla.
func _exit_tree() -> void:
	if not is_on:
		return
	is_on = false
	WorldView.third = null
	var viewport: Viewport = get_viewport()
	viewport.canvas_cull_mask = LAYER_ALL
	viewport.disable_3d = false


## El suelo se sigue pintando en 2D; lo que está de pie, no.
func _sort_layers() -> void:
	zone.visibility_layer = LAYER_GROUND
	zone.actors.visibility_layer = LAYER_STANDING
	zone.atmosphere.halos().visibility_layer = LAYER_STANDING
	zone.decor.upright.visibility_layer = LAYER_STANDING
	for node: Node in zone.find_children("*", "GPUParticles2D", true, false):
		(node as CanvasItem).visibility_layer = LAYER_STANDING


func _sort_later(node: Node) -> void:
	_sort_actor.call_deferred(node)


## Quién se dibuja como edificio, como vecino, como aviso o en una casilla.
func _sort_actor(node: Variant) -> void:
	if not is_instance_valid(node) or not node is Node2D:
		return
	var item: Node2D = node
	if item is Player or item is Thicket or item is ZoneStructure or item is PassageGate or item is BuildingFacade or Overlay3D.is_notice(item):
		return
	if item is GPUParticles2D or item is DespliegueCeroAmbient or item is FestivalDecor:
		return
	if item is Guard:
		if Figure3D.draws_itself(item as Guard):
			_moving.add(item)
	elif item is Wall:
		if (item as Wall).is_tree():
			_still.add(item)
	elif item is Interactable or item is Sprite2D or item is WorldProp or item is OldSign:
		_still.add(item)
	else:
		_moving.add(item)


func set_on(on: bool) -> void:
	if on == is_on:
		return
	is_on = on
	visible = on
	WorldView.third = self if on else null
	for cells: ActorCells in [_still, _moving]:
		cells.set_on(on)
	crowd.set_on(on)
	_hero.set_on(on)
	overlay.set_on(on)
	camera.release()
	_show_in_viewport(on)
	if on:
		camera.make_current()
		_tone_left = 0.0
		_process(0.0)
	else:
		_ground.stop()
		camera.clear_current(false)


func _show_in_viewport(on: bool) -> void:
	var viewport: Viewport = get_viewport()
	viewport.canvas_cull_mask = LAYER_PANELS if on else LAYER_ALL
	viewport.disable_3d = not on


func _unhandled_input(event: InputEvent) -> void:
	if is_on and _hero.chair == null and camera.handle(event):
		get_viewport().set_input_as_handled()


func _on_ordered(screen: Vector2) -> void:
	if zone.can_process():
		zone.orders.order_at(point_at(screen))


func _process(delta: float) -> void:
	if not is_on:
		return
	_check_tone(delta)
	camera.follow(delta)
	var center: Vector2 = camera.center()
	var face: Basis = Basis(Vector3.UP, -OrbitCamera.heading())
	_ground.follow(center)
	_buildings.update_doors()
	_hero.update(face)
	_still.update(face, center)
	_moving.update(face, center)
	crowd.update(face, center)
	overlay.update()
	_lay_flat_things()
	_rain.follow(center, get_tree())


## Sienta al protagonista en un sillón: se dibuja allí, no donde está en la zona (ADR 0118).
func sit(chair: Armchair3D) -> void:
	stand_up()
	add_child(chair)
	_hero.chair = chair
	crowd.show_player_blob = false
	camera.release()
	camera.center_view(false)


func stand_up() -> void:
	if _hero.chair == null:
		return
	_hero.chair.queue_free()
	_hero.chair = null
	crowd.show_player_blob = true
	camera.center_view(true)


## La sombra que va por libre y los adornos de las fiestas van tumbados en el suelo.
func _lay_flat_things() -> void:
	for node: Node in zone.player.get_children():
		if node is RogueShadow:
			overlay.lay_down(node as Node2D)
	for node: Node in zone.actors.get_children():
		if node is FestivalDecor:
			overlay.lay_down(node as Node2D)


func _check_tone(delta: float) -> void:
	_tone_left -= delta
	if _tone_left > 0.0:
		return
	_tone_left = TONE_SECONDS
	var night: bool = zone.atmosphere.is_night()
	_sky.apply(night, GameSettings.shadows_3d)
	if zone.atmosphere.tone() == _tone:
		return
	_tone = zone.atmosphere.tone()
	Card3D.set_tint(_tone)
	_buildings.set_look(_tone, night)
	_ground.refresh_far()


## Sitio de la zona que hay bajo un punto de la pantalla: quien se vea ahí o, si no, el suelo.
func point_at(screen: Vector2) -> Vector2:
	var body: Node2D = _body_at(screen)
	if body != null:
		return body.global_position
	var way: Vector3 = camera.ray_through(screen)
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(camera.global_position, way)
	if hit == null:
		## Al cielo: lo más lejos posible en esa dirección.
		return zone.player.global_position + Vector2(way.x, way.z).normalized() * Crowd3D.SEEN
	return Vector2((hit as Vector3).x, (hit as Vector3).z) / WorldView.SCALE


func _body_at(screen: Vector2) -> Node2D:
	var best: Node2D = null
	var best_distance: float = INF
	for node: Node in get_tree().get_nodes_in_group(SelectionSystem.GROUP) + get_tree().get_nodes_in_group(Interactable.GROUP):
		var item: Node2D = node as Node2D
		if item == null or not zone.is_ancestor_of(item):
			continue
		var height: float = (item as Selectable).reach_up if item is Selectable else 0.0
		if item is Interactable:
			if (item as Interactable).used or (item as Interactable).is_pickup():
				continue
			height = (item as Interactable).art_height()
		var feet: Vector3 = WorldView.to_3d(item.global_position)
		if height <= 0.0 or camera.is_position_behind(feet):
			continue
		var low: Vector2 = camera.unproject_position(feet)
		var high: Vector2 = camera.unproject_position(WorldView.to_3d(item.global_position, height))
		var gap: float = screen.distance_to(Geometry2D.get_closest_point_to_segment(screen, low, high))
		var depth: float = item.global_position.distance_to(zone.player.global_position)
		if gap <= minf(PICK_MARGIN, low.distance_to(high) * 0.45 + 4.0) and depth < best_distance:
			best = item
			best_distance = depth
	return best
