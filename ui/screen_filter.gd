class_name ScreenFilter
extends CanvasLayer
## Acabado común del mundo y niebla de la pausa táctica, siempre por debajo de la interfaz.
##
## Leer la pantalla entera en cada fotograma costaba más de una cuarta parte del dibujo, así
## que el filtro completo (grano, brillo, niebla) solo se pone en la pausa o con el contraste
## alto. Jugando queda la viñeta, que es una malla y solo pinta los bordes (ADR 0058).

const SHADER: Shader = preload("res://ui/screen_filter.gdshader")
const FADE_TIME: float = 0.2
## Como la viñeta del shader, pero solo en las esquinas: pinta la quinta parte de la pantalla.
const VIGNETTE_ALPHA: float = 0.28
const VIGNETTE_FROM: float = 0.5
const VIGNETTE_TO: float = 0.95
const VIGNETTE_CELLS: Vector2i = Vector2i(32, 18)

var material: ShaderMaterial

var _strength: float = 0.0
var _rect: ColorRect
var _vignette: Control
var _vignette_mesh: ArrayMesh


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 1


func _ready() -> void:
	_vignette_mesh = _build_vignette()
	_vignette = Control.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.draw.connect(_draw_vignette)
	add_child(_vignette)
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	material = ShaderMaterial.new()
	material.shader = SHADER
	_rect.material = material
	add_child(_rect)
	apply_settings()


func apply_settings() -> void:
	material.set_shader_parameter(&"grain", 0.0 if GameSettings.reduce_motion else 0.035)
	material.set_shader_parameter(&"contrast", 1.28 if GameSettings.high_contrast else 1.0)
	_update_visibility()


func _set_strength(value: float) -> void:
	_strength = value
	material.set_shader_parameter(&"strength", value)
	_update_visibility()


func _update_visibility() -> void:
	_rect.visible = _strength > 0.001 or GameSettings.high_contrast
	_vignette.visible = not _rect.visible


func _draw_vignette() -> void:
	_vignette.draw_mesh(_vignette_mesh, null, Transform2D(0.0, _vignette.size, 0.0, Vector2.ZERO))


## Malla de 1 × 1 con más negro hacia las esquinas; el centro no lleva nada que pintar.
static func _build_vignette() -> ArrayMesh:
	var batch: PolyBatch = PolyBatch.new()
	var cell: Vector2 = Vector2.ONE / Vector2(VIGNETTE_CELLS)
	for x: int in range(VIGNETTE_CELLS.x):
		for y: int in range(VIGNETTE_CELLS.y):
			var at: Vector2 = Vector2(x, y) * cell
			var corners: PackedVector2Array = PackedVector2Array([
				at, at + Vector2(cell.x, 0.0), at + cell, at + Vector2(0.0, cell.y),
			])
			var colors: PackedColorArray = PackedColorArray()
			var strongest: float = 0.0
			for corner: Vector2 in corners:
				var alpha: float = VIGNETTE_ALPHA * smoothstep(VIGNETTE_FROM, VIGNETTE_TO, corner.distance_to(Vector2(0.5, 0.5)))
				strongest = maxf(strongest, alpha)
				colors.append(Color(0.0, 0.0, 0.0, alpha))
			if strongest > 0.004:
				batch.add_polygon(corners, colors)
	return batch.build()


func set_shown(shown: bool) -> void:
	create_tween().tween_method(_set_strength, _strength, 1.0 if shown else 0.0, FADE_TIME)
