class_name HaloBatch
extends RefCounted
## Junta halos de luz en una malla que se suma al dibujo con una sola llamada.
## Sustituye al resplandor del motor, que obliga a procesar la pantalla entera.

const TEXTURE_SIZE: int = 128

static var _texture: GradientTexture2D
static var _material: CanvasItemMaterial

var _vertices: PackedVector2Array = PackedVector2Array()
var _uvs: PackedVector2Array = PackedVector2Array()
var _colors: PackedColorArray = PackedColorArray()


func add(at: Vector2, radius: float, color: Color) -> void:
	for corner: Vector2 in [
		Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0),
		Vector2(0.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0),
	]:
		_vertices.append(at + (corner * 2.0 - Vector2.ONE) * radius)
		_uvs.append(corner)
		_colors.append(color)


func build() -> MeshInstance2D:
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_TEX_UV] = _uvs
	arrays[Mesh.ARRAY_COLOR] = _colors
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var node: MeshInstance2D = MeshInstance2D.new()
	node.mesh = mesh
	node.texture = texture()
	node.material = additive()
	return node


static func texture() -> GradientTexture2D:
	if _texture == null:
		var gradient: Gradient = Gradient.new()
		gradient.set_color(0, Color.WHITE)
		gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
		gradient.add_point(0.4, Color(1.0, 1.0, 1.0, 0.36))
		_texture = GradientTexture2D.new()
		_texture.gradient = gradient
		_texture.width = TEXTURE_SIZE
		_texture.height = TEXTURE_SIZE
		_texture.fill = GradientTexture2D.FILL_RADIAL
		_texture.fill_from = Vector2(0.5, 0.5)
		_texture.fill_to = Vector2(1.0, 0.5)
	return _texture


static func additive() -> CanvasItemMaterial:
	if _material == null:
		_material = CanvasItemMaterial.new()
		_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _material
