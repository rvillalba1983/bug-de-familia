class_name StrangeDeath3D
extends MeshInstance3D
## Una muerte extraña vista en tercera persona: los mismos triángulos que en 2D, puestos de pie
## y mirando a la cámara. Lo que está en el suelo se tumba.

const SHADER: Shader = preload("res://view3d/death_3d.gdshader")
## Separación del suelo, para que las manchas no parpadeen.
const LIFT: float = 0.03

var _guard: Guard
var _shown: int = -1


func setup(guard: Guard) -> void:
	_guard = guard
	var look: ShaderMaterial = ShaderMaterial.new()
	look.shader = SHADER
	look.set_shader_parameter(&"tex", guard.visual.strange.texture)
	Card3D.follow_tone(look)
	material_override = look
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh = ArrayMesh.new()


func follow(face: Basis) -> void:
	transform = Transform3D(face, WorldView.to_3d(_guard.global_position))
	var death: StrangeDeath = _guard.visual.strange
	if death.version != _shown:
		_shown = death.version
		_rebuild(death.shapes)


func _rebuild(shapes: DeathShapes) -> void:
	var made: ArrayMesh = mesh as ArrayMesh
	made.clear_surfaces()
	if shapes.points.is_empty():
		return
	var spots: PackedVector3Array = PackedVector3Array()
	spots.resize(shapes.points.size())
	for index: int in range(spots.size()):
		var at: Vector2 = shapes.points[index] * WorldView.SCALE
		## Por debajo de los pies ya es suelo, hacia la cámara.
		var height: float = 0.0 if shapes.flat[index] == 1 else maxf(-at.y, 0.0)
		spots[index] = Vector3(at.x, height + LIFT, at.y + height)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = spots
	arrays[Mesh.ARRAY_TEX_UV] = shapes.uvs
	arrays[Mesh.ARRAY_COLOR] = shapes.colors
	made.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
