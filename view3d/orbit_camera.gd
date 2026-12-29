class_name OrbitCamera
extends Camera3D
## Cámara detrás del protagonista: gira arrastrando con el botón derecho y no atraviesa paredes.
## Un clic derecho sin arrastrar sigue siendo la orden de siempre. Valores provisionales.

signal ordered(screen: Vector2)

const FOCUS_HEIGHT: float = 48.0
const NEAR_PLANE: float = 0.1
const FAR_PLANE: float = 260.0
## Alto del plano cercano: equivale a 62 grados de campo de visión.
const FRUSTUM: float = 0.12017
const DISTANCE_MIN: float = 4.0
const DISTANCE_MAX: float = 14.0
const DISTANCE_STEP: float = 0.8
const PITCH_MIN: float = 0.05
const PITCH_MAX: float = 1.2
const TURN_SPEED: float = 0.005
const DRAG_START: float = 8.0
const WALL_GAP: float = 14.0
const CLOSEST: float = 40.0
const FOLLOW_SPEED: float = 1.4
const SHAKE_SCALE: float = 0.012

## Se conserva al cambiar de zona o de vista.
static var yaw: float = 0.0
static var pitch: float = 0.3
static var distance: float = 8.5
## Plano prestado, o null cuando la cámara es del jugador (ADR 0086).
static var shot: CameraShot = null

var zone: ZoneBase
var dragging: bool = false

var _pressed: bool = false
var _pressed_at: Vector2 = Vector2.ZERO
var _reach: float = -1.0
var _flat_camera: CameraZoom


func setup(new_zone: ZoneBase) -> void:
	zone = new_zone
	for child: Node in zone.player.get_children():
		if child is CameraZoom:
			_flat_camera = child
	center_view(true)


## El protagonista queda en el centro del hueco que dejan los paneles de la izquierda, si están.
func center_view(with_panels: bool) -> void:
	var shift: float = _flat_camera.screen_shift if _flat_camera != null and with_panels else 0.0
	var height: float = zone.get_viewport_rect().size.y
	set_frustum(FRUSTUM, Vector2(-shift / height * FRUSTUM, 0.0), NEAR_PLANE, FAR_PLANE)


## Giro con el que se está viendo la escena, sea del jugador o de un plano prestado.
static func heading() -> float:
	return yaw if shot == null else shot.yaw


## Sitio de la zona que se está mirando.
func center() -> Vector2:
	return zone.player.global_position if shot == null or not shot.is_valid() else shot.center()


## Píxeles que tapan los paneles de la izquierda.
func covered_left() -> float:
	return 0.0 if _flat_camera == null else absf(_flat_camera.screen_shift) * 2.0


## Devuelve si el suceso era para la cámara.
func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"zoom_in"):
		distance = maxf(distance - DISTANCE_STEP, DISTANCE_MIN)
	elif event.is_action_pressed(&"zoom_out"):
		distance = minf(distance + DISTANCE_STEP, DISTANCE_MAX)
	elif event.is_action_pressed(&"move_to"):
		_pressed = true
		dragging = false
		_pressed_at = (event as InputEventMouse).position if event is InputEventMouse else Vector2.ZERO
	elif event.is_action_released(&"move_to") and _pressed:
		_pressed = false
		if not dragging:
			ordered.emit(_pressed_at)
		dragging = false
	elif event is InputEventMouseMotion and _pressed:
		_drag(event as InputEventMouseMotion)
	else:
		return false
	return true


func _drag(motion: InputEventMouseMotion) -> void:
	if not dragging and motion.position.distance_to(_pressed_at) < DRAG_START:
		return
	dragging = true
	if shot != null:
		return
	yaw = wrapf(yaw + motion.relative.x * TURN_SPEED, -PI, PI)
	pitch = clampf(pitch + motion.relative.y * TURN_SPEED, PITCH_MIN, PITCH_MAX)


## Dirección que sale de un punto de la pantalla. `project_ray_normal` no tiene en cuenta que
## el centro está desplazado, así que se deshace la proyección entera.
func ray_through(screen: Vector2) -> Vector3:
	var part: Vector2 = screen / get_viewport().get_visible_rect().size
	var near_point: Vector4 = Vector4(part.x * 2.0 - 1.0, 1.0 - part.y * 2.0, -1.0, 1.0)
	var local: Vector4 = get_camera_projection().inverse() * near_point
	return (global_basis * (Vector3(local.x, local.y, local.z) / local.w)).normalized()


func release() -> void:
	_pressed = false
	dragging = false


func follow(delta: float) -> void:
	if shot != null and shot.is_valid():
		shot.advance(delta)
		shot.aim(self, free_reach)
		_reach = -1.0
		_shake()
		return
	var player: Player = zone.player
	## Si anda solo hacia donde se le ha mandado, la cámara se va poniendo detrás.
	if player.has_path() and not dragging and player.velocity != Vector2.ZERO:
		yaw = lerp_angle(yaw, player.facing.angle() + PI * 0.5, minf(delta * FOLLOW_SPEED, 1.0))
	var at: Vector2 = player.global_position
	var back: Vector2 = Vector2.DOWN.rotated(yaw)
	var length: float = distance * _far_look()
	var wanted: float = free_reach(at, back, length * cos(pitch) / WorldView.SCALE)
	## Hacia una pared se acerca de golpe; al soltarse, se aleja con suavidad.
	_reach = wanted if _reach < 0.0 or wanted < _reach else lerpf(_reach, wanted, minf(delta * 6.0, 1.0))
	var full: float = length * cos(pitch) / WorldView.SCALE
	var lift: float = sin(pitch) * length * clampf(_reach / full, 0.35, 1.0)
	var focus: Vector3 = WorldView.to_3d(at, FOCUS_HEIGHT)
	position = focus + Vector3(back.x, 0.0, back.y) * _reach * WorldView.SCALE + Vector3.UP * lift
	look_at(focus)
	_shake()


## Las piezas que alejan la cámara 2D también alejan esta.
func _far_look() -> float:
	if _flat_camera == null:
		return 1.0
	return maxf(CameraZoom.MIN_ZOOM / _flat_camera.zoom.x, 1.0)


func free_reach(at: Vector2, back: Vector2, reach: float) -> float:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(at, at + back * reach, PhysicsLayers.WALLS)
	var space: PhysicsDirectSpaceState2D = zone.get_world_2d().direct_space_state
	for _tree: int in range(4):
		var hit: Dictionary = space.intersect_ray(query)
		if hit.is_empty():
			return reach
		var wall: Wall = hit["collider"] as Wall
		if wall == null or not wall.is_tree():
			return maxf(at.distance_to(hit["position"]) - WALL_GAP, CLOSEST)
		query.exclude = query.exclude + [hit["rid"]]
	return reach


func _shake() -> void:
	if _flat_camera == null or _flat_camera.shaking() <= 0.0:
		return
	var push: Vector2 = Vector2.from_angle(randf() * TAU) * _flat_camera.shaking() * SHAKE_SCALE
	position += basis * Vector3(push.x, push.y, 0.0)
