class_name BlablaVoice
extends AudioStreamPlayer
## Voz de "blabla": cada IA y el protagonista hablan con su acento, en palabras inventadas (ADR 0087).
## Quien no tiene voz grabada suena con un tono sintetizado. No usa red.
##
## P-29: además del tono, cada IA tiene un timbre (radio, eco, distorsión).
## El timbre se aplica con el bus de voz: el filtro lo pone `AudioMixer`.

const MIX_RATE: int = 22050
const SYLLABLES: int = 6
const SYLLABLE_SECONDS: float = 0.09
## La radio se desajusta un poco al hablar.
const RADIO_JITTER_MIN: float = 0.86
const RADIO_JITTER_MAX: float = 1.14
## Provisionales. El tono apenas mueve la voz grabada: si no, deja de sonar a persona.
const VOLUME: float = -5.0
const PITCH_WEIGHT: float = 0.3
const PITCH_MIN: float = 0.88
const PITCH_MAX: float = 1.18

var _fallback: AudioStreamWAV
var _take: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1234
	_fallback = _build_stream()
	stream = _fallback
	volume_db = VOLUME
	AudioMixer.ensure_buses()
	bus = AudioMixer.BUS_VOICES


## Con key usa la voz grabada de esa IA; sin ella, el tono sintetizado.
## El timbre decide el bus (y con él, el filtro) y el ajuste de tono.
func speak(pitch: float, key: String = "", timbre: String = AudioMixer.TIMBRE_NORMAL) -> void:
	bus = AudioMixer.bus_for_timbre(timbre)
	playback_type = AudioMixer.playback_for(bus)
	var ajuste: float = pitch
	if timbre == AudioMixer.TIMBRE_RADIO:
		ajuste = pitch * _rng.randf_range(RADIO_JITTER_MIN, RADIO_JITTER_MAX)
	if VoiceBank.has_voice(key):
		_take += 1
		stream = VoiceBank.normal(key, _take)
		pitch_scale = clampf(pow(ajuste, PITCH_WEIGHT), PITCH_MIN, PITCH_MAX)
	else:
		stream = _fallback
		pitch_scale = ajuste
	play()


func _build_stream() -> AudioStreamWAV:
	var samples: int = int(MIX_RATE * SYLLABLE_SECONDS)
	var data: PackedByteArray = PackedByteArray()
	data.resize(samples * SYLLABLES)
	var tones: Array[float] = [190.0, 240.0, 170.0, 260.0, 205.0, 150.0]
	for syllable: int in range(SYLLABLES):
		for index: int in range(samples):
			var time: float = float(index) / MIX_RATE
			var envelope: float = sin(PI * float(index) / samples)
			var wave: float = sign(sin(TAU * tones[syllable] * time)) * envelope * 0.5
			data.encode_s8(syllable * samples + index, int(wave * 127.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = MIX_RATE
	wav.data = data
	return wav
