class_name Sky3D
extends Node3D
## Sol, cielo y niebla de la vista en tercera persona, según la hora de la zona.

const SUN_TURN: Vector3 = Vector3(-0.95, 0.65, 0.0)
const SHADOW_DISTANCE: float = 70.0
const FOG: float = 0.0035
## Provisionales: arriba, horizonte, luz de relleno, sol y fuerza de cada una.
const DAY: Array = [Color("#3a6fb5"), Color("#f0b9a0"), Color("#cfc8e8"), Color("#fff0d8"), 0.75, 0.85]
const NIGHT: Array = [Color("#120a2a"), Color("#5a2a7a"), Color("#8f86c8"), Color("#9fa8ff"), 1.0, 0.55]

var _sun: DirectionalLight3D
var _air: Environment
var _sky: ProceduralSkyMaterial


func _init() -> void:
	_sun = DirectionalLight3D.new()
	_sun.rotation = SUN_TURN
	_sun.directional_shadow_max_distance = SHADOW_DISTANCE
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(_sun)
	_sky = ProceduralSkyMaterial.new()
	_sky.ground_bottom_color = Palette.INK
	_air = Environment.new()
	_air.background_mode = Environment.BG_SKY
	_air.sky = Sky.new()
	_air.sky.sky_material = _sky
	_air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_air.fog_enabled = true
	_air.fog_density = FOG
	_air.fog_sky_affect = 0.0
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = _air
	add_child(world)


func apply(night: bool, shadows: bool) -> void:
	var look: Array = NIGHT if night else DAY
	_sky.sky_top_color = look[0]
	_sky.sky_horizon_color = look[1]
	_sky.ground_horizon_color = look[1]
	_air.fog_light_color = look[1]
	_air.ambient_light_color = look[2]
	_air.ambient_light_energy = look[4]
	_sun.light_color = look[3]
	_sun.light_energy = look[5]
	_sun.shadow_enabled = shadows
