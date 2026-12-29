class_name NeighbourWhispers
extends Node
## Los vecinos cuchichean en su idioma inventado cuando pasas cerca y cuando hablan contigo (ADR 0088).

## Valores provisionales, a ajustar al probar.
const NEAR: float = 260.0
const EARSHOT: float = 620.0
const LOOK_INTERVAL: float = 0.35
const GAP_MIN: float = 0.8
const GAP_MAX: float = 2.4
## Lo que tarda un mismo vecino en volver a cuchichear al pasar.
const REST_MIN: float = 9.0
const REST_MAX: float = 18.0
const MURMURS: int = 3
## Diez decibelios menos que al principio: se oyen la mitad (director, 29-dic).
const MURMUR_DB: float = -16.0
const TALK_DB: float = -13.0
const PITCH_MIN: float = 0.94
const PITCH_MAX: float = 1.08

var level: ZoneBase

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _murmurs: Array[AudioStreamPlayer2D] = []
## A quién sigue cada murmullo.
var _speakers: Array[Node2D] = []
var _talk: AudioStreamPlayer2D
var _resting: Dictionary = {}
var _clock: float = 0.0
var _next_look: float = 0.0
var _take: int = 0


func _ready() -> void:
	_rng.randomize()
	_take = _rng.randi_range(0, 99)
	AudioMixer.ensure_buses()
	for _index: int in range(MURMURS):
		_murmurs.append(_new_player(MURMUR_DB))
		_speakers.append(null)
	_talk = _new_player(TALK_DB)
	# La conversación detiene el juego, pero no la voz de quien te habla.
	_talk.process_mode = Node.PROCESS_MODE_ALWAYS
	level.investigation.spoke.connect(talk)
	level.live_world.dialogue.spoke.connect(talk)
	level.live_world.spoke.connect(murmur)


func _physics_process(delta: float) -> void:
	_clock += delta
	_follow()
	if _clock >= _next_look:
		_next_look = _clock + LOOK_INTERVAL
		_look_around()


## Habla contigo: se le oye por encima de los demás.
func talk(id: String, at: Vector2) -> void:
	_talk.global_position = at
	_play(_talk, id)


## Un vecino cuchichea donde está. Si ya hablan bastantes, se calla.
func murmur(id: String, who: Node2D) -> void:
	for index: int in range(MURMURS):
		if _murmurs[index].playing:
			continue
		_resting[id] = _clock + _rng.randf_range(REST_MIN, REST_MAX)
		_speakers[index] = who
		_murmurs[index].global_position = who.global_position
		_play(_murmurs[index], id)
		return


func _look_around() -> void:
	if _speakers.all(func(who: Variant) -> bool: return who != null):
		return
	var world: LiveWorld = level.live_world
	var here: Vector2 = level.player.global_position
	var chosen: String = ""
	var best: float = NEAR
	for id: String in world.citizens:
		var guard: Guard = world.free_citizen(id)
		if guard == null or float(_resting.get(id, 0.0)) > _clock:
			continue
		var distance: float = here.distance_to(guard.global_position)
		if distance < best:
			best = distance
			chosen = id
	if chosen.is_empty():
		return
	var who: Guard = world.citizens[chosen]
	# A través de una pared no se oye un cuchicheo.
	if Detector.ray_end(here, who.global_position, who.get_world_2d(), PhysicsLayers.WALLS) != who.global_position:
		_resting[chosen] = _clock + GAP_MAX
		return
	murmur(chosen, who)
	_next_look = _clock + _rng.randf_range(GAP_MIN, GAP_MAX)


## El sonido va con quien habla, y se corta si cae o se pone en guardia.
func _follow() -> void:
	for index: int in range(MURMURS):
		var who: Variant = _speakers[index]
		if not _murmurs[index].playing:
			_speakers[index] = null
		elif not is_instance_valid(who) or who is Guard and ((who as Guard).is_down() or (who as Guard).is_alert()):
			_murmurs[index].stop()
			_speakers[index] = null
		else:
			_murmurs[index].global_position = (who as Node2D).global_position


func _play(player: AudioStreamPlayer2D, id: String) -> void:
	_take += 1
	player.stream = VoiceBank.whisper(id, _take)
	player.pitch_scale = _rng.randf_range(PITCH_MIN, PITCH_MAX)
	player.play()


func _new_player(volume: float) -> AudioStreamPlayer2D:
	var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	player.bus = AudioMixer.BUS_VOICES
	player.max_distance = EARSHOT
	player.attenuation = 1.5
	player.volume_db = volume
	add_child(player)
	return player
