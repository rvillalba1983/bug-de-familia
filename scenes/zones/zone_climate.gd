class_name ZoneClimate
extends Node
## Lo que una zona le hace al protagonista mientras está dentro, leído de la sección `climate`
## de `data/zones/<id>.json` (ADR 0061). Dos tipos, según la decisión P-04:
## - `wear`: {pieces}. Desgasta brazos o piernas para siempre: `arms`, `legs`, `metal`,
##   `soft` (lo que no es de metal) o `all`. Bajo techo o conversando no desgasta.
## - `mute`: las IAs callan y sus ventajas no cuentan. Al salir vuelven.
##
## Los dos llevan `label`, que se lee siempre arriba, y `remark`, lo que dice el protagonista.

const WEAR: String = "wear"
const MUTE: String = "mute"
const ARMS: String = "arms"
const LEGS: String = "legs"
const METAL: String = "metal"
const SOFT: String = "soft"
const ALL: String = "all"

## Valores provisionales, a ajustar al probar. Una pieza nueva aguanta casi media hora.
const WEAR_PER_SECOND: float = 0.06
const TICK: float = 1.0
## La zona nunca se lleva la última pierna: quedarse sin ellas es morir.
const LAST_LEG: float = 5.0
const REMARK_DELAY: float = 3.0
const LABEL_AT: Vector2 = Vector2(760.0, 186.0)
const LABEL_SIZE: int = 26

var level: ZoneBase
var spec: Dictionary = {}
var label: Label

var _tick_left: float = TICK
var _remark_left: float = REMARK_DELAY
var _shelters: Array[Rect2] = []


func build() -> void:
	if spec["kind"] == MUTE:
		level.ai.team.zone_silence = true
		return
	_shelters.append_array(level.indoor_rects())
	if level.zone_hazards != null:
		_shelters.append_array(level.zone_hazards.awnings)


func build_interface() -> void:
	label = LevelHud.make_label(level.hud, str(spec["label"]), LABEL_AT, LABEL_SIZE)


func _physics_process(delta: float) -> void:
	if _remark_left > 0.0:
		_remark_left -= delta
		if _remark_left <= 0.0:
			level.ai.enqueue_protagonist(str(spec["remark"]))
	if spec["kind"] != WEAR:
		return
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left = TICK
		if not _is_safe():
			wear(TICK)


func wear(seconds: float) -> void:
	var body: ModularBody = level.player.body
	for value: int in ModularBody.Slot.values():
		var slot: ModularBody.Slot = value as ModularBody.Slot
		var piece: BodyPiece = body.equipped(slot)
		if piece == null or not affects(piece):
			continue
		if piece.kind == BodyPiece.Kind.LEG and body.leg_count() == 1 and piece.durability <= LAST_LEG:
			continue
		body.wear_piece(slot, WEAR_PER_SECOND * seconds)


## La cabeza queda fuera: perderla sin repuesto también es morir.
func affects(piece: BodyPiece) -> bool:
	if piece.kind == BodyPiece.Kind.HEAD:
		return false
	match str(spec["pieces"]):
		ARMS:
			return piece.kind == BodyPiece.Kind.ARM
		LEGS:
			return piece.kind == BodyPiece.Kind.LEG
		METAL:
			return piece.metallic
		SOFT:
			return not piece.metallic
		_:
			return true


func _is_safe() -> bool:
	if level.player.body.context == ModularBody.Context.INTERACTING:
		return true
	var feet: Vector2 = level.player.global_position
	return _shelters.any(func(shelter: Rect2) -> bool: return shelter.has_point(feet))
