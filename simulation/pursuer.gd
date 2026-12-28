class_name Pursuer
extends RefCounted
## Tu doble: se monta con las piezas que dejas atrás y te sigue de zona en zona (ADR 0070).
##
## Solo lleva las cuentas: qué piezas tiene, cuántas veces lo has vencido y cuánto tarda en
## volver a alcanzarte. Quien lo saca a la calle y decide qué recoge es `ZoneDouble`.

enum Stage { SCRAPS, WATCHER, HUNTER, WHOLE }

## Valores provisionales, a ajustar al probar. En segundos de mundo.
const FIRST_WAIT: float = 60.0
const FOLLOW_WAIT: float = 20.0
const RETRY_WAIT: float = 180.0
const REST_WAIT: float = 420.0
const WATCHER_PARTS: int = 3
const HUNTER_PARTS: int = 5
## Piezas tuyas que guarda sin ponérselas.
const MAX_STASH: int = 8

## Ranura -> pieza que lleva puesta.
var parts: Dictionary = {}
## Piezas tuyas que ya no le caben.
var stash: Array[BodyPiece] = []
var beaten: int = 0
var left: float = 0.0


func stage() -> Stage:
	if parts.size() < WATCHER_PARTS:
		return Stage.SCRAPS
	if parts.size() < HUNTER_PARTS:
		return Stage.WATCHER
	return Stage.HUNTER if parts.size() < ModularBody.Slot.size() else Stage.WHOLE


func is_ready() -> bool:
	return stage() != Stage.SCRAPS and left <= 0.0


## Una pieza que era tuya. Si no tiene hueco para ella, la guarda.
func take_yours(piece: BodyPiece) -> void:
	if not _wear(piece) and (stash.size() < MAX_STASH or not piece.rare.is_empty()):
		stash.append(piece)


## Una pieza de un muerto: solo le interesa si le falta. Devuelve si se la ha quedado.
func take_scrap(piece: BodyPiece) -> bool:
	return _wear(piece)


func missing() -> Array[ModularBody.Slot]:
	var result: Array[ModularBody.Slot] = []
	for slot: int in ModularBody.Slot.values():
		if not parts.has(slot):
			result.append(slot as ModularBody.Slot)
	return result


func advance(seconds: float) -> void:
	if stage() != Stage.SCRAPS:
		left = maxf(left - seconds, 0.0)


## Se desmonta y empieza de cero. Devuelve lo que llevaba, primero lo mejor.
func fall_apart() -> Array[BodyPiece]:
	var loot: Array[BodyPiece] = stash.duplicate()
	for slot: int in parts:
		loot.append(parts[slot])
	loot.sort_custom(func(a: BodyPiece, b: BodyPiece) -> bool:
		return a.level + (10 if not a.rare.is_empty() else 0) > b.level + (10 if not b.rare.is_empty() else 0)
	)
	parts.clear()
	stash.clear()
	beaten += 1
	left = REST_WAIT
	return loot


## El cuerpo con el que se dibuja: solo lo que ha recogido.
func build_body() -> ModularBody:
	var data: Dictionary = {}
	for slot: int in ModularBody.Slot.values():
		data[str(slot)] = {"equipped": parts[slot].to_dict() if parts.has(slot) else null, "spares": []}
	return ModularBody.from_dict(data)


func to_dict() -> Dictionary:
	var worn: Dictionary = {}
	for slot: int in parts:
		worn[str(slot)] = (parts[slot] as BodyPiece).to_dict()
	return {
		"parts": worn, "beaten": beaten, "left": left,
		"stash": stash.map(func(piece: BodyPiece) -> Dictionary: return piece.to_dict()),
	}


func restore(data: Dictionary) -> void:
	beaten = int(data.get("beaten", 0))
	left = float(data.get("left", 0.0))
	for key: String in data.get("parts", {}):
		var piece: BodyPiece = BodyPiece.from_dict(data["parts"][key])
		if piece != null and ModularBody.kind_of(int(key) as ModularBody.Slot) == piece.kind:
			parts[int(key)] = piece
	for saved: Dictionary in data.get("stash", []):
		var piece: BodyPiece = BodyPiece.from_dict(saved)
		if piece != null:
			stash.append(piece)


func _wear(piece: BodyPiece) -> bool:
	for slot: ModularBody.Slot in missing():
		if ModularBody.kind_of(slot) == piece.kind:
			var was_formed: bool = stage() != Stage.SCRAPS
			parts[slot] = piece
			if not was_formed and stage() != Stage.SCRAPS:
				left = maxf(left, FIRST_WAIT)
			return true
	return false
