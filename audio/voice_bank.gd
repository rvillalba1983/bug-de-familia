class_name VoiceBank
extends RefCounted
## Voces grabadas: 40 acentos humanos con palabras inventadas (ADR 0087).

const LIBRARY_PATH: String = "res://data/audio/library.json"
const CLIP: String = "res://audio/voices/%s_%s_%d.ogg"
const NORMAL: String = "voz"
const WHISPER: String = "susurro"

static var _voices: Dictionary = {}
static var _loaded: Dictionary = {}


## ¿Tiene voz normal? Solo las IAs y el protagonista.
static func has_voice(id: String) -> bool:
	return (_library()["normal"] as Dictionary).has(id)


## Voz normal de una IA. Cada toma dice otra cosa.
static func normal(id: String, take: int) -> AudioStream:
	return _clip(_library()["normal"][id], NORMAL, take % int(_library()["normal_takes"]))


## Susurro de un vecino, siempre con su mismo acento.
static func whisper(id: String, take: int) -> AudioStream:
	return _clip(accent_of(id), WHISPER, take % int(_library()["whisper_takes"]))


static func accent_of(id: String) -> String:
	var accents: Array = _library()["whispers"]
	return accents[absi(id.hash()) % accents.size()]


static func _clip(accent: String, kind: String, take: int) -> AudioStream:
	var path: String = CLIP % [accent, kind, take]
	if not _loaded.has(path):
		_loaded[path] = load(path)
	return _loaded[path]


static func _library() -> Dictionary:
	if _voices.is_empty():
		_voices = DataFile.load_dictionary(LIBRARY_PATH)["voices"]
	return _voices
