class_name CameraShot
extends RefCounted
## Plano prestado de la cámara en tercera persona (ADR 0086): mira a otro o desde otro sitio.
## No toca el giro ni la distancia del jugador, que vuelven solos al terminar.

const LOWEST: float = 0.25
const TOO_CLOSE: float = 0.5

var target: Node2D
## Sitio que se mira, contado desde los pies del objetivo.
var offset: Vector2 = Vector2.ZERO
var height: float = OrbitCamera.FOCUS_HEIGHT
var yaw: float = 0.0
## Negativo: desde abajo.
var pitch: float = 0.2
var distance: float = 6.0
var roll: float = 0.0
## La cámara se queda clavada en `spot` y solo gira.
var is_fixed: bool = false
var spot: Vector3 = Vector3.ZERO
## Recibe los segundos que lleva y cambia lo que haga falta.
var evolve: Callable = Callable()

var _age: float = 0.0


func _init(new_target: Node2D) -> void:
	target = new_target


## Giro que deja la cámara detrás de quien mira hacia `forward`.
static func yaw_behind(forward: Vector2) -> float:
	return forward.angle() + PI * 0.5


func is_valid() -> bool:
	return is_instance_valid(target)


func center() -> Vector2:
	return target.global_position + offset


func advance(delta: float) -> void:
	_age += delta
	if evolve.is_valid():
		evolve.call(_age)


## Coloca la cámara. `reach_of` dice cuánto se puede alejar sin atravesar una pared.
func aim(camera: Camera3D, reach_of: Callable) -> void:
	var focus: Vector3 = WorldView.to_3d(center(), height)
	if is_fixed:
		_look_from_spot(camera, focus)
	else:
		var back: Vector2 = Vector2.DOWN.rotated(yaw)
		var full: float = distance * cos(pitch) / WorldView.SCALE
		var reach: float = float(reach_of.call(center(), back, full)) * WorldView.SCALE
		camera.position = focus + Vector3(back.x, 0.0, back.y) * reach + Vector3.UP * sin(pitch) * distance
		camera.position.y = maxf(camera.position.y, LOWEST)
	camera.look_at(focus)
	if roll != 0.0:
		camera.rotate_object_local(Vector3.BACK, roll)


func _look_from_spot(camera: Camera3D, focus: Vector3) -> void:
	camera.position = spot
	var away: Vector2 = Vector2(focus.x - spot.x, focus.z - spot.z)
	if away.length() < TOO_CLOSE:
		camera.position.y = focus.y + 1.0
		camera.position += Vector3(0.0, 0.0, TOO_CLOSE).rotated(Vector3.UP, -yaw)
	else:
		yaw = yaw_behind(away)
