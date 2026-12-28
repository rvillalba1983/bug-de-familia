class_name GameSettings
extends RefCounted
## Opciones del jugador. Se guardan aparte de la partida.

const PATH: String = "user://opciones.cfg"
const TEXT_SCALES: Array[float] = [1.0, 1.25, 1.5]
const VOLUMES: Array[float] = [1.0, 0.5, 0.0]
const FRAME_LIMIT: int = 30

static var path: String = PATH
static var text_scale: float = 1.0
static var reduce_motion: bool = false
static var high_contrast: bool = false
static var music_volume: float = 0.7
static var voice_volume: float = 1.0
static var limit_30_fps: bool = false
## Vista con la que se juega: la de siempre o la tercera persona (ADR 0084).
static var third_person: bool = false
static var shadows_3d: bool = true
## Situaciones que se quedan con la cámara unos segundos (ADR 0086).
static var camera_gags: bool = true
static var _loaded: bool = false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK:
		return
	text_scale = float(file.get_value("opciones", "texto", 1.0))
	reduce_motion = bool(file.get_value("opciones", "temblores", false))
	high_contrast = bool(file.get_value("opciones", "contraste", false))
	music_volume = float(file.get_value("opciones", "musica", 0.7))
	voice_volume = float(file.get_value("opciones", "voces", 1.0))
	limit_30_fps = bool(file.get_value("opciones", "limite_30", false))
	third_person = bool(file.get_value("opciones", "tercera_persona", false))
	shadows_3d = bool(file.get_value("opciones", "sombras_3d", true))
	camera_gags = bool(file.get_value("opciones", "bromas_camara", true))
	apply_frame_limit()


static func save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.set_value("opciones", "texto", text_scale)
	file.set_value("opciones", "temblores", reduce_motion)
	file.set_value("opciones", "contraste", high_contrast)
	file.set_value("opciones", "musica", music_volume)
	file.set_value("opciones", "voces", voice_volume)
	file.set_value("opciones", "limite_30", limit_30_fps)
	file.set_value("opciones", "tercera_persona", third_person)
	file.set_value("opciones", "sombras_3d", shadows_3d)
	file.set_value("opciones", "bromas_camara", camera_gags)
	var result: Error = file.save(path)
	if result != OK:
		push_error("No se han podido guardar las opciones en %s: %s" % [path, error_string(result)])


## Vuelve a los valores de fábrica; lo usan las pruebas.
static func reset() -> void:
	text_scale = 1.0
	reduce_motion = false
	high_contrast = false
	music_volume = 0.7
	voice_volume = 1.0
	limit_30_fps = false
	third_person = false
	shadows_3d = true
	camera_gags = true
	_loaded = true


static func apply_frame_limit() -> void:
	Engine.max_fps = FRAME_LIMIT if limit_30_fps else 0


static func font_size(base: int) -> int:
	return roundi(float(base) * text_scale)


static func cycle(values: Array[float], current: float) -> float:
	var index: int = values.find(current)
	return values[(index + 1) % values.size()]
