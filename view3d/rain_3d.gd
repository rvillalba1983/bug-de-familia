class_name Rain3D
extends GPUParticles3D
## Lluvia ácida alrededor de la cámara en tercera persona. Solo es visual, como `RainView`.

const BOX: Vector3 = Vector3(11.0, 0.5, 11.0)
const HEIGHT: float = 9.0
const DROPS: int = 420
const DROP: Vector2 = Vector2(0.025, 0.7)


func _init() -> void:
	var fall: ParticleProcessMaterial = ParticleProcessMaterial.new()
	fall.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	fall.emission_box_extents = BOX
	fall.direction = Vector3(-0.12, -1.0, 0.0)
	fall.spread = 1.0
	fall.gravity = Vector3.ZERO
	fall.initial_velocity_min = 16.0
	fall.initial_velocity_max = 20.0
	process_material = fall
	var drop: QuadMesh = QuadMesh.new()
	drop.size = DROP
	var look: StandardMaterial3D = StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	look.albedo_color = Color(Palette.ACIDO.lightened(0.35), 0.55)
	drop.material = look
	draw_pass_1 = drop
	amount = DROPS
	lifetime = 0.6
	local_coords = false
	visibility_aabb = AABB(Vector3(-20.0, -20.0, -20.0), Vector3(40.0, 40.0, 40.0))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emitting = false


func follow(at: Vector2, tree: SceneTree) -> void:
	emitting = tree.get_nodes_in_group(RainView.GROUP).any(func(rain: Node) -> bool: return (rain as RainView).emitting)
	position = WorldView.to_3d(at) + Vector3.UP * HEIGHT
