class_name RainView
extends GPUParticles2D
## Cortina de lluvia ácida que acompaña a la cámara. Solo es visual (`AcidRain` pone la regla).

const AHEAD: float = 700.0
const DRIFT: float = 80.0

var follow: Node2D


func _init() -> void:
	var process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(1200.0, 20.0, 0.0)
	process.direction = Vector3(-0.22, 1.0, 0.0)
	process.spread = 2.0
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = 1100.0
	process.initial_velocity_max = 1500.0
	process.color = Color(Palette.ACIDO, 0.45)
	process.set_particle_flag(ParticleProcessMaterial.PARTICLE_FLAG_ALIGN_Y_TO_VELOCITY, true)
	process_material = process
	texture = _streak()
	amount = 100
	lifetime = 1.1
	local_coords = true
	visibility_rect = Rect2(-1400.0, -200.0, 2800.0, 2000.0)
	emitting = false
	z_index = 10


func _process(_delta: float) -> void:
	if is_instance_valid(follow):
		global_position = follow.global_position + Vector2(DRIFT, -AHEAD)


func _streak() -> GradientTexture2D:
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var streak: GradientTexture2D = GradientTexture2D.new()
	streak.gradient = gradient
	streak.width = 3
	streak.height = 30
	streak.fill = GradientTexture2D.FILL_RADIAL
	streak.fill_from = Vector2(0.5, 0.5)
	streak.fill_to = Vector2(1.0, 0.5)
	return streak
