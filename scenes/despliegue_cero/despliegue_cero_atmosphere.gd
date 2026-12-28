class_name DespliegueCeroAtmosphere
extends ZoneAtmosphere
## Ambiente de la beta: lo común a todas las zonas más farolas, esporas y lluvia ácida.

const LAMPS: Array[Vector2] = [
	Vector2(1500.0, 760.0), Vector2(1900.0, 1020.0), Vector2(2200.0, 820.0),
	Vector2(1500.0, 1700.0), Vector2(1900.0, 1860.0), Vector2(2120.0, 1560.0),
	Vector2(1700.0, 1320.0), Vector2(2450.0, 1320.0),
]
const FLICKER_LOW: float = 0.35
const LAMP_ALPHA: float = 0.5
const LAMP_RADIUS: float = 280.0

var player: Player

var _lamps: Array[MeshInstance2D] = []
var _rain: RainView
var _neon_time: float = 0.0


func _ready() -> void:
	super()
	for index: int in range(LAMPS.size()):
		var halo: HaloBatch = HaloBatch.new()
		halo.add(LAMPS[index], LAMP_RADIUS, Palette.NEONES[index % Palette.NEONES.size()])
		var lamp: MeshInstance2D = halo.build()
		lamp.modulate.a = LAMP_ALPHA
		_halos.add_child(lamp)
		_lamps.append(lamp)
	add_child(_build_spores())
	_rain = RainView.new()
	_rain.follow = player
	add_child(_rain)


func _process(delta: float) -> void:
	super(delta)
	if _halos.visible:
		_flicker_neons(delta)


## Las farolas chisporrotean de vez en cuando.
func _flicker_neons(delta: float) -> void:
	_neon_time += delta
	for index: int in range(_lamps.size()):
		var beat: float = sin(_neon_time * (3.0 + float(index) * 0.7) + float(index))
		var dip: bool = beat > 0.97 and not GameSettings.reduce_motion
		_lamps[index].modulate.a = LAMP_ALPHA * (FLICKER_LOW if dip else 1.0)


func set_raining(value: bool) -> void:
	_rain.emitting = value


func _build_spores() -> GPUParticles2D:
	var area: Rect2 = DespliegueCeroLayout.south_quarter
	var process: ParticleProcessMaterial = ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(area.size.x * 0.5, area.size.y * 0.5, 0.0)
	process.gravity = Vector3(0.0, -8.0, 0.0)
	process.direction = Vector3(1.0, -0.3, 0.0)
	process.spread = 180.0
	process.initial_velocity_min = 4.0
	process.initial_velocity_max = 22.0
	process.scale_min = 0.04
	process.scale_max = 0.14
	process.color = Palette.ACIDO
	var particles: GPUParticles2D = GPUParticles2D.new()
	particles.process_material = process
	particles.texture = HaloBatch.texture()
	particles.amount = 45
	particles.lifetime = 9.0
	particles.preprocess = 9.0
	particles.visibility_rect = Rect2(-area.size * 0.6, area.size * 1.2)
	particles.position = area.get_center()
	return particles
