class_name ZoneAtmosphere
extends Node2D
## Ambiente visual de una zona: tono propio según la hora real y halos de luz de noche.
## Solo es visual: no influye en las reglas del juego. Los halos son mallas que se suman
## al dibujo, sin luces 2D ni resplandor de pantalla (ADR 0058).

const NIGHT_START: int = 21
const NIGHT_END: int = 8
const CHECK_SECONDS: float = 30.0
const DAY_COLOR: Color = Color.WHITE
## Provisional: lo bastante oscuro para ambientar sin perder de vista a los enemigos.
const NIGHT_COLOR: Color = Color(0.64, 0.6, 0.88)
## Hora y tono, en orden. De 21 a 8 siempre se ve de noche, igual que en las reglas.
const HOURS: Array[Array] = [
	[0.0, NIGHT_COLOR], [7.0, NIGHT_COLOR], [8.0, Color(1.0, 0.84, 0.86)],
	[10.0, DAY_COLOR], [17.0, DAY_COLOR], [19.5, Color(1.0, 0.86, 0.72)],
	[21.0, NIGHT_COLOR], [24.0, NIGHT_COLOR],
]
## Matiz propio de cada bioma, suave para no restar lectura. Provisional.
const GRADES: Dictionary = {
	"bosque": Color(0.96, 1.0, 0.95), "ciudad": Color(0.98, 0.96, 1.0),
	"barro": Color(1.0, 0.97, 0.92), "taller": Color(0.95, 0.98, 1.0),
	"mercado": Color(1.0, 0.98, 0.93), "archivo": Color(1.0, 0.98, 0.95),
	"colmena": Color(0.99, 1.0, 0.91), "piedra": Color(0.98, 0.98, 1.0),
}
const HALO_Z: int = 5
const HALO_ALPHA: float = 0.42
const HALO_CHUNK: float = 1000.0
## De noche no hay sol: las sombras alargadas casi desaparecen.
const NIGHT_SHADOW: float = 0.35

## Hora local, con decimales si se quieren tonos continuos.
var hour_source: Callable = func() -> float:
	var now: Dictionary = Time.get_time_dict_from_system()
	return float(now["hour"]) + float(now["minute"]) / 60.0
var grade: Color = Color.WHITE

var _tint: CanvasModulate
var _halos: Node2D
## Sombras fijas de la zona, que se aclaran de noche.
var _shadows: Node2D
var _check_left: float = 0.0


func _ready() -> void:
	_tint = CanvasModulate.new()
	add_child(_tint)
	_halos = Node2D.new()
	_halos.z_index = HALO_Z
	_halos.z_as_relative = false
	add_child(_halos)
	_apply_hour()


func _process(delta: float) -> void:
	_check_left -= delta
	if _check_left <= 0.0:
		_check_left = CHECK_SECONDS
		_apply_hour()


func is_night() -> bool:
	var hour: int = int(hour_source.call())
	return hour >= NIGHT_START or hour < NIGHT_END


## Tono de la hora, con el matiz del bioma.
func tone() -> Color:
	return _tint.color


func halos() -> Node2D:
	return _halos


## Halos de sitios fijos: diccionarios con `at`, `radius` y `color`.
func add_lights(lights: Array[Dictionary]) -> void:
	var chunks: Dictionary = {}
	for light: Dictionary in lights:
		var key: Vector2i = Vector2i((light["at"] as Vector2) / HALO_CHUNK)
		if not chunks.has(key):
			chunks[key] = HaloBatch.new()
		(chunks[key] as HaloBatch).add(light["at"], light["radius"], Color(light["color"], HALO_ALPHA))
	for key: Vector2i in chunks:
		_halos.add_child((chunks[key] as HaloBatch).build())


func add_eyes(source: Callable) -> void:
	var eyes: EyeGlow = EyeGlow.new()
	eyes.guards = source
	_halos.add_child(eyes)


func set_shadows(shadows: Node2D) -> void:
	_shadows = shadows
	_apply_hour()


static func color_at(hour: float) -> Color:
	for index: int in range(1, HOURS.size()):
		var until: float = HOURS[index][0]
		if hour <= until:
			var from: float = HOURS[index - 1][0]
			return (HOURS[index - 1][1] as Color).lerp(HOURS[index][1], (hour - from) / (until - from))
	return NIGHT_COLOR


func _apply_hour() -> void:
	var night: bool = is_night()
	_tint.color = color_at(float(hour_source.call())) * grade
	_halos.visible = night
	if _shadows != null:
		_shadows.modulate.a = NIGHT_SHADOW if night else 1.0
