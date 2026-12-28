class_name ZoneFame
extends Node
## Fama del protagonista en la zona (ADR 0074): apunta sus hazañas, le ponen motes, le cantan,
## cuelgan carteles de «se busca» y, si se pasa, lo llevan a juicio.

const DATA_PATH: String = "res://data/world/fame.json"

## Valores provisionales, a ajustar al probar.
const POSTER_AT: float = 3.0
const TRIAL_AT: float = 6.0
const POSTERS: int = 2
const POSTER_RELIEF: float = 1.0
const RUN_PENALTY: float = 2.0
const RUN_STANDING: float = -4.0
const FREED_STANDING: float = 4.0
const HUNTERS: int = 3
const TRIAL_FIRST_WAIT: float = 45.0
const TRIAL_RETRY: float = 180.0
const BAILIFF_RANGE: float = 130.0
const BAILIFF_ORDER: float = 1.0
const TALK_MIN: float = 25.0
const TALK_MAX: float = 45.0
const HEAR_RANGE: float = 520.0
const SONG_CHANCE: float = 0.45
const SONG_LINE_TIME: float = 3.0
const FORCED_WEAR: float = 30.0
const MIN_DURABILITY: float = 15.0
const TRAITOR_MUTE: float = 60.0

## Las pruebas y las capturas lo apagan para que nadie las cite a juicio.
static var auto_trial: bool = true

var level: ZoneBase
var deeds: Deeds
var posters: Array[Interactable] = []
var screen: TrialScreen
## Quien viene a entregarte la citación.
var bailiff: String = ""

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _data: Dictionary = {}
var _trial_left: float = TRIAL_FIRST_WAIT
var _order_left: float = 0.0
var _talk_left: float = TALK_MIN
var _singer: String = ""
var _verse: int = 0
var _verse_left: float = 0.0


static func titles() -> Array:
	return DataFile.load_dictionary(DATA_PATH)["titles"]


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	_rng.randomize()
	level.conversion.converted.connect(func(_id: String) -> void: deeds.note(Deeds.CONVERTED, _zone_id()))
	level.investigation.flags_changed.connect(_check_flags)
	level.zone_manager.wars.called_off.connect(_on_war_off)
	if level.dares != null:
		level.dares.ended.connect(_on_dare_ended)
	deeds.noted.connect(_on_noted)
	_check_flags()
	_hang_posters()


## Ha muerto un vecino a manos del protagonista, no en una batalla.
func on_kill(npc: NpcState) -> void:
	deeds.note(Deeds.KILLED, _zone_id(), npc.species, npc.name)
	deeds.accuse(npc.species, 1.0)


func _on_dare_ended(id: String, won: bool) -> void:
	deeds.note(Deeds.DARE if won else Deeds.DARE_LOST, _zone_id(), "", id)


func _on_war_off(_war: Dictionary) -> void:
	deeds.note(Deeds.WAR_STOPPED, _zone_id())


## Los finales y los jefes son marcas del caso: cada una se apunta una sola vez.
func _check_flags() -> void:
	for outcome: String in InvestigationDirector.OUTCOMES:
		if level.investigation.has_flag(outcome):
			deeds.note_once(outcome, _zone_id())
	for flag: String in [ZoneBoss.BEATEN, ZoneBoss.CONVINCED]:
		if level.investigation.has_flag(flag):
			deeds.note_once(Deeds.BOSS, _zone_id(), flag)


## El mote más merecido: el que más se pasa de lo que pide. Vacío si aún no hay.
func title() -> Dictionary:
	var best: Dictionary = {}
	var best_share: float = 0.0
	for entry: Dictionary in _data["titles"]:
		var share: float = INF
		for kind: String in entry["needs"]:
			share = minf(share, float(deeds.count(kind)) / float(entry["needs"][kind]))
		if share >= 1.0 and share > best_share:
			best = entry
			best_share = share
	return best


func name_of_fame() -> String:
	return str(title().get("name", _data["poster"]["unknown"]))


func _on_noted(_deed: Dictionary) -> void:
	var now: Dictionary = title()
	if now.is_empty() or deeds.title == now["id"]:
		return
	deeds.title = now["id"]
	level.show_notice(tr("FAME_TITLE") % now["name"])
	level.ai.say_custom(now["remark"])


func _physics_process(delta: float) -> void:
	_sing(delta)
	_talk_left -= delta
	if _talk_left <= 0.0:
		_talk_left = _rng.randf_range(TALK_MIN, TALK_MAX)
		_recognise()
	_trial_left = maxf(_trial_left - delta, 0.0)
	if not bailiff.is_empty():
		_send_bailiff(delta)
	elif auto_trial and _trial_left <= 0.0 and is_calm() and not wanted_by().is_empty():
		call_bailiff(wanted_by())


func is_calm() -> bool:
	return not level.is_in_combat() and level.investigation.current_node.is_empty() and screen == null \
		and not level.player.body.is_dead and (level.battles == null or level.battles.phase == BattleDirector.Phase.NONE)


## La raza de esta zona que más ganas te tiene, si ya da para juicio.
func wanted_by() -> String:
	var worst: String = ""
	for race: String in level.zone_definition().active_species():
		if deeds.wanted(race) >= TRIAL_AT and (worst.is_empty() or deeds.wanted(race) > deeds.wanted(worst)):
			worst = race
	return worst


func call_bailiff(race: String) -> bool:
	bailiff = _nearest(race)
	if bailiff.is_empty():
		_trial_left = TRIAL_RETRY
		return false
	level.show_notice(tr("TRIAL_COMING"))
	_order_left = 0.0
	return true


func _send_bailiff(delta: float) -> void:
	var guard: Guard = _citizen(bailiff)
	if guard == null or not is_calm():
		bailiff = ""
		_trial_left = TRIAL_RETRY * 0.25
		return
	_order_left -= delta
	if _order_left <= 0.0:
		_order_left = BAILIFF_ORDER
		guard.investigate(level.player.global_position)
	if guard.global_position.distance_to(level.player.global_position) <= BAILIFF_RANGE:
		var race: String = _npc(bailiff).species
		bailiff = ""
		open_trial(race)


func open_trial(race: String) -> void:
	var crimes: int = ceili(deeds.wanted(race))
	screen = TrialScreen.new()
	level.add_child(screen)
	level.pause.begin_modal()
	screen.answered.connect(_on_summons.bind(race))
	screen.finished.connect(_on_verdict)
	screen.summon(Trial.new(race, crimes, level.ai.team.active, _rng), level.ai.team.ais, crimes)


func _on_summons(goes: bool, race: String) -> void:
	if goes:
		screen.begin()
		return
	_close()
	deeds.accuse(race, RUN_PENALTY)
	level.live_world.sim.change_standing(race, RUN_STANDING)
	level.show_notice(tr("TRIAL_RUN"))
	var hunters: int = 0
	for id: String in level.live_world.citizens_near(level.player.global_position, INF, race):
		if hunters >= HUNTERS:
			break
		_citizen(id).set_passive(false)
		hunters += 1


func _on_verdict(verdict: String) -> void:
	var trial: Trial = screen.trial
	_close()
	deeds.forgive(trial.race)
	deeds.note(verdict, _zone_id(), trial.race)
	if trial.caught_traitor:
		level.ai.team.muted[trial.traitor] = TRAITOR_MUTE
	match verdict:
		Trial.FREED:
			level.live_world.sim.change_standing(trial.race, FREED_STANDING)
			level.reward_battle_piece(trial.race)
		Trial.FINED:
			_seize_spare()
		Trial.GUILTY:
			_wear_everything()
	for poster: Interactable in posters:
		if is_instance_valid(poster):
			poster.queue_free()
	posters.clear()
	level.autosave()


func _close() -> void:
	screen.queue_free()
	screen = null
	_trial_left = TRIAL_RETRY
	level.pause.end_modal()


func _seize_spare() -> void:
	var body: ModularBody = level.player.body
	var slots: Array = ModularBody.Slot.values().filter(
		func(slot: int) -> bool: return not body.spares(slot as ModularBody.Slot).is_empty()
	)
	if not slots.is_empty():
		var slot: ModularBody.Slot = slots[_rng.randi_range(0, slots.size() - 1)]
		body.discard_spare(slot, _rng.randi_range(0, body.spares(slot).size() - 1))


## Los trabajos forzosos gastan, pero nunca llegan a romper nada.
func _wear_everything() -> void:
	var body: ModularBody = level.player.body
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = body.equipped(slot as ModularBody.Slot)
		if piece != null and piece.durability > MIN_DURABILITY:
			body.wear_piece(slot as ModularBody.Slot, minf(FORCED_WEAR, piece.durability - MIN_DURABILITY))


func _hang_posters() -> void:
	var races: Array = level.zone_definition().active_species().filter(
		func(race: String) -> bool: return deeds.wanted(race) >= POSTER_AT
	)
	if races.is_empty() or level.zone_pranks == null:
		return
	for at: Vector2 in level.zone_pranks.find_spots(POSTERS, _rng):
		var race: String = races[posters.size() % races.size()]
		var poster: Interactable = level.zone_pranks.add_prop("busca_%d" % posters.size(), at, PrankProp.Kind.WANTED)
		poster.custom_label = tr("FAME_POSTER")
		poster.activated.connect(tear_poster.bind(race))
		posters.append(poster)


## Leerlo es arrancarlo: ya sabes lo que ofrecen por ti y se olvidan un poco.
func tear_poster(poster: Interactable, race: String) -> void:
	var text: Dictionary = _data["poster"]
	var reward: String = str(text["rewards"][_rng.randi_range(0, text["rewards"].size() - 1)])
	level.show_notice("%s %s" % [
		str(text["text"]) % [name_of_fame(), ceili(deeds.wanted(race)), SpeciesCatalog.plural(race), reward],
		text["torn"],
	])
	deeds.accuse(race, -POSTER_RELIEF)
	posters.erase(poster)
	poster.queue_free()


## Alguien cercano te llama por el mote o te canta la copla.
func _recognise() -> void:
	var now: Dictionary = title()
	if now.is_empty() or not _singer.is_empty() or level.is_in_combat():
		return
	var id: String = _nearest("")
	if id.is_empty() or _citizen(id).global_position.distance_to(level.player.global_position) > HEAR_RANGE:
		return
	if _rng.randf() < SONG_CHANCE:
		_singer = id
		_verse = 0
		_verse_left = 0.0
	else:
		level.live_world.say_from(_npc(id), now["greet"][_rng.randi_range(0, now["greet"].size() - 1)])


func _sing(delta: float) -> void:
	if _singer.is_empty():
		return
	_verse_left -= delta
	if _verse_left > 0.0:
		return
	var song: Array = title().get("song", [])
	if _verse >= song.size() or _citizen(_singer) == null:
		_singer = ""
		return
	# Cada verso tapa al anterior: es la misma persona cantando.
	level.live_world.bubble_of(_singer).clear()
	level.live_world.say_from(_npc(_singer), song[_verse])
	_verse += 1
	_verse_left = SONG_LINE_TIME


func _nearest(race: String) -> String:
	var ids: Array[String] = level.live_world.citizens_near(level.player.global_position, INF, race)
	return "" if ids.is_empty() else ids[0]


func _citizen(id: String) -> Guard:
	return level.live_world.free_citizen(id)


func _npc(id: String) -> NpcState:
	return level.live_world.sim.npcs[id]


func _zone_id() -> String:
	return level.zone_definition().id
