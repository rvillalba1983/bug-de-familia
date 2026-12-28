class_name Ground3D
extends MeshInstance3D
## Suelo de la tercera persona: el mismo suelo 2D de la zona, con sus conos, minas y marcas.
## Una imagen del mapa entero sirve de fondo y otra, nítida, sigue al jugador.

const SHADER: Shader = preload("res://view3d/ground.gdshader")
## Capas de dibujo que son suelo: la general y la de la propia zona.
const LAYERS: int = 3
const FAR_PIXELS: int = 2048
const NEAR_PIXELS: int = 1024
const NEAR_SIDE: float = 1200.0

var _near: SubViewport
var _far: SubViewport
var _near_camera: Camera2D
var _look: ShaderMaterial
var _odd: bool = false


func setup(zone: ZoneBase) -> void:
	var world: Vector2 = zone.world_size()
	_far = _view(zone, FAR_PIXELS, world * 0.5, world.x)
	_near = _view(zone, NEAR_PIXELS, zone.player.global_position, NEAR_SIDE)
	_near_camera = _near.get_child(0)
	_look = ShaderMaterial.new()
	_look.shader = SHADER
	_look.set_shader_parameter(&"far_tex", _far.get_texture())
	_look.set_shader_parameter(&"near_tex", _near.get_texture())
	_look.set_shader_parameter(&"near_size", NEAR_SIDE)
	_look.set_shader_parameter(&"far_size", world.x)
	_look.set_shader_parameter(&"far_at", world * 0.5)
	mesh = _plane(world)
	material_override = _look
	scale = Vector3.ONE * WorldView.SCALE
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _view(zone: ZoneBase, side: int, center: Vector2, span: float) -> SubViewport:
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(side, side)
	view.world_2d = zone.get_world_2d()
	view.canvas_cull_mask = LAYERS
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(view)
	var camera: Camera2D = Camera2D.new()
	camera.position = center
	camera.zoom = Vector2.ONE * float(side) / span
	view.add_child(camera)
	camera.make_current()
	return view


func _plane(world: Vector2) -> ArrayMesh:
	var tool: SurfaceTool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for corner: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2.ZERO, Vector2.ONE, Vector2(0, 1)]:
		tool.add_vertex(Vector3(corner.x * world.x, 0.0, corner.y * world.y))
	return tool.commit()


## Repite la imagen de fondo, por ejemplo cuando cambia la hora.
func refresh_far() -> void:
	_far.render_target_update_mode = SubViewport.UPDATE_ONCE


func stop() -> void:
	_near.render_target_update_mode = SubViewport.UPDATE_DISABLED


## Se redibuja un fotograma de cada dos: el suelo cambia despacio y es lo más caro.
func follow(at: Vector2) -> void:
	_odd = not _odd
	if not _odd:
		return
	_near.render_target_update_mode = SubViewport.UPDATE_ONCE
	_near_camera.position = at
	_look.set_shader_parameter(&"near_at", at)
