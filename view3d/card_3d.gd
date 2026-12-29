class_name Card3D
extends RefCounted
## Dibujos planos de pie: material y malla comunes a todo lo que se ve como un cartón.

const SHADER: Shader = preload("res://view3d/card.gdshader")

## Tono de la hora, igual para todos los cartones.
static var _all: Array[WeakRef] = []
static var _tint: Color = Color.WHITE


static func look(texture: Texture2D, instanced: bool = false) -> ShaderMaterial:
	var made: ShaderMaterial = ShaderMaterial.new()
	made.shader = SHADER
	made.set_shader_parameter(&"tex", texture)
	made.set_shader_parameter(&"inst", instanced)
	follow_tone(made)
	return made


## Se apunta al tono de la hora.
static func follow_tone(made: ShaderMaterial) -> void:
	made.set_shader_parameter(&"tint", _tint)
	_all.append(weakref(made))


static func set_tint(color: Color) -> void:
	_tint = color
	_all = _all.filter(func(ref: WeakRef) -> bool: return ref.get_ref() != null)
	for ref: WeakRef in _all:
		(ref.get_ref() as ShaderMaterial).set_shader_parameter(&"tint", color)


## Cartón de `size` unidades; `feet` es la altura del suelo dentro del dibujo, desde arriba.
static func node(texture: Texture2D, size: Vector2, feet: float = 1.0) -> MeshInstance3D:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = size * WorldView.SCALE
	quad.center_offset = Vector3(0.0, (feet - 0.5) * size.y * WorldView.SCALE, 0.0)
	return with_mesh(quad, look(texture))


static func with_mesh(shape: Mesh, material: Material) -> MeshInstance3D:
	var made: MeshInstance3D = MeshInstance3D.new()
	made.mesh = shape
	made.material_override = material
	made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return made
