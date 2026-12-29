class_name ZoneShortMissions
extends Node
## Lo que las misiones cortas (ADR 0110) añaden al caso: condiciones para entrar en un recinto y
## consecuencias de la decisión final. Lo demás son datos que ya entienden el caso y los retos.
##
## Condiciones (`when` en objetos y respuestas): «night», «day», «crouch», «still» (quieto un
## rato), «spare» (llevar repuesto) y «piece:raza» (llevar puesta una pieza de esa raza).

const PIECE: String = "piece:"
## Provisional: segundos sin moverse para que cuente como estar quieto.
const STILL_TIME: float = 3.0
const STILL_STEP: float = 1.5
const REPAIR: float = 35.0

var level: ZoneBase

var _still: float = 0.0
var _last_feet: Vector2 = Vector2.INF


func build() -> void:
	level.investigation.option_chosen.connect(_on_option_chosen)
	level.investigation.flags_changed.connect(_note_heard)


func _physics_process(delta: float) -> void:
	var feet: Vector2 = level.player.global_position
	_still = _still + delta if feet.distance_to(_last_feet) < STILL_STEP else 0.0
	_last_feet = feet


## Primera condición que falla, o vacío si se cumplen todas.
func first_unmet(conditions: Array) -> String:
	for condition: String in conditions:
		if not _is_met(condition):
			return condition
	return ""


func _is_met(condition: String) -> bool:
	match condition:
		"night":
			return level.is_night()
		"day":
			return not level.is_night()
		"crouch":
			return level.player.is_crouching
		"still":
			return _still >= STILL_TIME
		"spare":
			return level.player.body.spare_count() > 0
	if condition.begins_with(PIECE):
		return _wears_piece_of(condition.trim_prefix(PIECE))
	push_error("ZoneShortMissions: condición desconocida %s" % condition)
	return false


func _wears_piece_of(race: String) -> bool:
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = level.player.body.equipped(slot as ModularBody.Slot)
		if piece != null and (piece.origin == race or piece.memory.get("race", "") == race):
			return true
	return false


## Quien te cuenta el problema te deja la misión apuntada (P-32).
func _note_heard() -> void:
	for entry: Dictionary in level.zone_challenges.case_data["challenges"]:
		if not entry.has("heard") or level.zone_challenges.is_done(entry["id"]):
			continue
		if level.investigation.has_flag(entry["heard"]):
			level.investigation.set_known(entry["id"])


func _on_option_chosen(option: Dictionary) -> void:
	if not option.has("ending"):
		return
	var ending: Dictionary = option["ending"]
	var standing: Dictionary = ending["standing"]
	for race: String in standing:
		level.live_world.sim.change_standing(race, float(standing[race]))
	if ending["piece"]:
		_give_piece(standing)
	if level.zone_manager != null:
		level.zone_manager.deeds.note(Deeds.ERRAND, level.zone_definition().id, "", str(ending["mission"]))


## La pieza es de la raza que más te lo agradece; si no te cabe, sirve para repararte.
func _give_piece(standing: Dictionary) -> void:
	var race: String = level.zone_definition().active_species()[0]
	for other: String in standing:
		if float(standing[other]) > float(standing.get(race, 0.0)):
			race = other
	var piece: BodyPiece = level.reward_battle_piece(race)
	if piece == null:
		level.player.body.repair_worst(REPAIR)
		level.show_notice(tr("ERRAND_REPAIR"))
	else:
		level.show_notice(tr("ERRAND_PIECE") % piece.label)
