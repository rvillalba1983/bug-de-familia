class_name Gathering
extends RefCounted
## Unos cuantos vecinos reunidos para hacer algo juntos (ADR 0091): quién hay, dónde se pone
## cada uno y a quién le toca. No elige a nadie ni crea nodos: de eso se ocupa `DailyLife`.

## Valores provisionales, a ajustar al probar.
const RADIUS: Vector2 = Vector2(56.0, 42.0)
const BEAT: float = 2.4
const CHEER_EVERY: int = 5
const ARRIVED: float = 14.0
## Hueco sin nadie delante de lo que hay en medio, para que se vea.
const FRONT_GAP: float = 1.5

var activity: Dictionary = {}
var center: Vector2 = Vector2.ZERO
var species: String = ""
## Por identificador: su sitio en la reunión.
var places: Dictionary = {}
var prop: GatheringProp
var time_left: float = 0.0
## A quién le ha tocado la última vez.
var actor: String = ""

var _beats: int = 0
var _beat_left: float = 0.0


## Los `count` sitios de una reunión, según cómo se coloca la gente en ella.
static func spots(layout: String, at: Vector2, count: int) -> Array[Vector2]:
	var result: Array[Vector2] = []
	for index: int in range(count):
		var angle: float
		match layout:
			"fila":
				## Todos al mismo lado, como quien espera su turno.
				angle = PI + lerpf(-0.75, 0.75, float(index) / float(maxi(count - 1, 1)))
			"publico":
				## El primero, a un lado y de cara a los demás.
				var row: float = float(index - 1) / float(maxi(count - 2, 1))
				angle = 0.0 if index == 0 else PI + lerpf(-1.15, 1.15, row)
			_:
				var share: float = (float(index) + 0.5) / float(count)
				angle = PI * 0.5 + lerpf(FRONT_GAP * 0.5, TAU - FRONT_GAP * 0.5, share)
		result.append(at + Vector2.from_angle(angle) * RADIUS)
	return result


## Pasa el tiempo. Devuelve si ya toca cambiar de turno.
func advance(delta: float) -> bool:
	time_left -= delta
	_beat_left -= delta
	return _beat_left <= 0.0


## Le toca al siguiente de los que ya han llegado. Falso si aún está solo.
func next_turn(present: Array[String]) -> bool:
	if present.size() < 2:
		return false
	_beat_left = BEAT
	_beats += 1
	actor = present[_beats % present.size()]
	if activity.has("host") and actor == places.keys()[0]:
		actor = present[(present.find(actor) + 1) % present.size()]
	return true


func is_cheering() -> bool:
	return _beats > 0 and _beats % CHEER_EVERY == 0


## Lo que hace cada uno en este momento.
func gesture_of(id: String) -> StringName:
	if is_cheering():
		return StringName(str(activity["cheer"]))
	if activity.has("host") and id == places.keys()[0]:
		return StringName(str(activity["host"]))
	return StringName(str(activity["turn" if id == actor else "rest"]))
