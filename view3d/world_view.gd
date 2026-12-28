class_name WorldView
extends RefCounted
## Paso entre la partida, que siempre ocurre en 2D, y la vista con la que se mira (ADR 0084).
## Quien necesite el ratón o un punto de la pantalla pregunta aquí y no a la cámara 2D.

## Metros de la escena 3D por unidad de la zona.
const SCALE: float = 0.04
const FAR_AWAY: float = 4000.0

## Vista en tercera persona encendida, o null con la vista de siempre.
static var third: ThirdPersonView


## Punto de la zona, a `height` unidades del suelo, en la escena 3D.
static func to_3d(at: Vector2, height: float = 0.0) -> Vector3:
	return Vector3(at.x, height, at.y) * SCALE


## Lo que señala el ratón, en coordenadas de la zona.
static func mouse(node: CanvasItem) -> Vector2:
	if third != null:
		return third.point_at(node.get_viewport().get_mouse_position())
	return node.get_global_mouse_position()


## Punto de la pantalla donde se ve un sitio de la zona. Lo que queda detrás cae fuera.
static func to_screen(viewport: Viewport, at: Vector2) -> Vector2:
	if third == null:
		return viewport.get_canvas_transform() * at
	var spot: Vector3 = to_3d(at)
	var shown: Vector2 = third.camera.unproject_position(spot)
	if not third.camera.is_position_behind(spot):
		return shown
	var center: Vector2 = viewport.get_visible_rect().get_center()
	var away: Vector2 = center - shown
	return center + Vector2(away.x, absf(away.y)).normalized() * FAR_AWAY


## Las teclas de moverse van con la cámara: adelante es siempre hacia el fondo.
static func steer(input: Vector2) -> Vector2:
	return input if third == null else input.rotated(OrbitCamera.heading())
