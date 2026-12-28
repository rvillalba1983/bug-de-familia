class_name RainView
extends GPUParticles2D
## Cortina de lluvia ácida que acompaña a la cámara. Solo es visual (`AcidRain` pone la regla).

## Nace justo por encima de la pantalla con el zoom más alejado, para no gastar gotas fuera.
const GROUP: StringName = &"rain_view"
const AHEAD: float = 430.0
const DRIFT: float = 90.0
const HALF_WIDTH: float = 780.0
const DROPS: int = 220
const STREAK: Vector2i = Vector2i(5, 64)

var follow: Node2D


func _init() -> void:
	var process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(HALF_WIDTH, 20.0, 0.0)
	process.direction = Vector3(-0.22, 1.0, 0.0)
	process.spread = 2.0
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = 1100.0
	process.initial_velocity_max = 1500.0
	process.color = Color(Palette.ACIDO.lightened(0.35), 1.0)
	process.set_particle_flag(ParticleProcessMaterial.PARTICLE_FLAG_ALIGN_Y_TO_VELOCITY, true)
	process_material = process
	texture = _streak()
	amount = DROPS
	lifetime = 0.8
	local_coords = true
	visibility_rect = Rect2(-1100.0, -100.0, 2200.0, 1400.0)
	emitting = false
	z_index = 10
	add_to_group(GROUP)


func _process(_delta: float) -> void:
	if not emitting:
		return
	## En los bordes del mapa la cámara se para y el jugador no está en el centro.
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera != null:
		global_position = camera.get_screen_center_position() + Vector2(DRIFT, -AHEAD)
	elif is_instance_valid(follow):
		global_position = follow.global_position + Vector2(DRIFT, -AHEAD)


func _streak() -> GradientTexture2D:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var streak: GradientTexture2D = GradientTexture2D.new()
	streak.gradient = gradient
	streak.width = STREAK.x
	streak.height = STREAK.y
	streak.fill = GradientTexture2D.FILL_RADIAL
	streak.fill_from = Vector2(0.5, 0.5)
	streak.fill_to = Vector2(1.0, 0.5)
	return streak
