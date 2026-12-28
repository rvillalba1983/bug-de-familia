class_name ZoneFront
extends Node
## Guerra entre zonas vista desde la zona actual (ADR 0064): la declara cuando el caso acaba
## en guerra, pone al emisario con el que se puede tratar y monta la batalla cuando llegan.

const ENVOY: String = "emisario"
const DATA_PATH: String = "res://data/world/zone_wars.json"
## Marcas que ponen las respuestas al emisario.
const PEACE: String = "emisario_paz"
const JOIN: String = "emisario_apoyo"
const WARN: String = "emisario_aviso"
## Origen de los que llegan a pelear, para reconocerlos en una partida guardada.
const INVADER: String = "invasor"

## Valores provisionales, a ajustar al probar.
## Espera tras el final del caso, para no pisar sus avisos ni los del cambio de la zona.
const DELAY: float = 14.0
const RETRY: float = 5.0
## Lo que se adentra el emisario desde el pasillo.
const ENVOY_DEPTH: float = 220.0
const INVADER_SPREAD: float = 60.0
## Tiempo que se les ve marcharse antes de desaparecer.
const LEAVE_TIME: float = 10.0

var level: ZoneBase
var wars: ZoneWars

var _data: Dictionary = {}
var _wait: float = DELAY
var _envoy: Interactable
## Guerra que ha llegado y aún no se está peleando, o que se pelea ahora.
var _due: Dictionary = {}
var _running: bool = false


func build() -> void:
	_data = DataFile.load_dictionary(DATA_PATH)
	wars.declared.connect(_on_declared)
	wars.called_off.connect(_on_called_off)
	wars.arrived.connect(_on_arrived)
	wars.resolved.connect(_on_resolved)
	var war: Dictionary = wars.war_of(_zone_id())
	if war.is_empty():
		return
	if war["fighting"]:
		_send_home(_invaders())
		_on_arrived(war)
		return
	_place_envoy(war)
	if war["to"] == _zone_id():
		level.show_notice(_fill(tr("WAR_COMING"), war))


func envoy() -> Interactable:
	return _envoy


func _physics_process(delta: float) -> void:
	_watch_case(delta)
	if _envoy != null:
		_apply_answers()
	if not _due.is_empty() and not _running and _can_start():
		_start_battle()


func _zone_id() -> String:
	return level.zone_definition().id


func _watch_case(delta: float) -> void:
	var case: InvestigationDirector = level.investigation
	if case.has_flag("paz"):
		wars.shelter(_zone_id())
	if not case.has_flag("guerra") or wars.spent.has(_zone_id()) or not case.current_node.is_empty():
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = RETRY
		wars.declare(_zone_id())


func _on_declared(war: Dictionary) -> void:
	level.show_notice(_fill(tr("WAR_DECLARED"), war))
	level.ai.say_custom(_fill(_lines(war)["remark"], war))
	_place_envoy(war)


func _lines(war: Dictionary) -> Dictionary:
	return _data["races"][war["race"]]


func _fill(text: String, war: Dictionary) -> String:
	return text.format({
		"raza": SpeciesCatalog.plural(war["race"]),
		"rival": SpeciesCatalog.plural(SpeciesCatalog.rival(war["race"])),
		"origen": level.zone_manager.registry.zone(war["from"]).display_name,
		"zona": level.zone_manager.registry.zone(war["to"]).display_name,
	})


## Espera junto al paso que une las dos zonas, en el lado en que esté el jugador.
func _place_envoy(war: Dictionary) -> void:
	var other: String = war["to"] if war["from"] == _zone_id() else war["from"]
	var case: InvestigationDirector = level.investigation
	for mark: String in [PEACE, JOIN, WARN]:
		case.clear_flag(mark)
	if not str(war["support"]).is_empty():
		case.flags[JOIN if war["support"] == ZoneWars.ATTACKER else WARN] = true
	var at: Vector2 = _inside(level.zone_definition().entry_point(other))
	var entry: Dictionary = {
		"id": ENVOY, "name": _lines(war)["name"], "race": war["race"], "patient": true,
		"pos": [at.x, at.y], "dialogue": "emisario_inicio",
		"later": [
			{"requires": [PEACE], "dialogue": "emisario_en_paz"},
			{"requires": [JOIN], "dialogue": "emisario_contigo"},
			{"requires": [WARN], "dialogue": "emisario_avisados"},
		],
		"art": ["res://art/shared/%s.svg" % SpeciesCatalog.art(war["race"]), ZoneWanderers.ART_SIZE, ZoneWanderers.ART_SIZE],
	}
	_envoy = case.add_visitor(entry, _dialogue(war))


## Punto del camino hacia el centro, para no estorbar en la boca del pasillo.
func _inside(from: Vector2) -> Vector2:
	var left: float = ENVOY_DEPTH
	var at: Vector2 = from
	for point: Vector2 in level.nav.find_path(from, level.start_point()):
		var step: float = at.distance_to(point)
		if step >= left:
			return at.move_toward(point, left)
		left -= step
		at = point
	return at


func _dialogue(war: Dictionary) -> Dictionary:
	var lines: Dictionary = _lines(war)
	var bye: Array = [_option(_data["bye"], "", [])]
	return {
		"emisario_inicio": {"speaker": ENVOY, "text": _fill(lines["offer"], war), "options": [
			_option(_fill(_data["pay"], war), "emisario_en_paz", [PEACE], true),
			_option(_fill(_data["join"], war), "emisario_contigo", [JOIN]),
			_option(_fill(_data["warn"], war), "emisario_avisados", [WARN]),
			_option(_data["nothing"], "", []),
		]},
		"emisario_en_paz": {"speaker": ENVOY, "text": _fill(lines["paid"], war), "options": bye},
		"emisario_contigo": {"speaker": ENVOY, "text": _fill(lines["joined"], war), "options": bye},
		"emisario_avisados": {"speaker": ENVOY, "text": _fill(lines["warned"], war), "options": bye},
	}


func _option(text: String, next: String, sets: Array, costs_piece: bool = false) -> Dictionary:
	return {"text": text, "next": next, "requires": [], "sets": sets, "cost_piece": costs_piece}


func _apply_answers() -> void:
	var case: InvestigationDirector = level.investigation
	var war: Dictionary = wars.war_of(_zone_id())
	if war.is_empty() or not case.current_node.is_empty():
		return
	if case.has_flag(PEACE):
		wars.call_off(war)
	elif case.has_flag(JOIN):
		war["support"] = ZoneWars.ATTACKER
	elif case.has_flag(WARN):
		war["support"] = ZoneWars.DEFENDER


func _remove_envoy() -> void:
	if _envoy != null:
		level.investigation.remove_visitor(ENVOY)
		_envoy = null


func _concerns(war: Dictionary) -> bool:
	return war["from"] == _zone_id() or war["to"] == _zone_id()


func _on_called_off(war: Dictionary) -> void:
	if _concerns(war):
		_remove_envoy()
	level.show_notice(_fill(tr("WAR_OFF"), war))


func _on_arrived(war: Dictionary) -> void:
	# De viaje rápido, la que manda es la zona a la que se llega: lo verá al montarse.
	if war["to"] != _zone_id():
		return
	_remove_envoy()
	_due = war
	level.show_notice(_fill(tr("WAR_ARRIVED"), war))


## Ni a mitad de una conversación ni de otra pelea.
func _can_start() -> bool:
	return (
		level.investigation.current_node.is_empty() and not level.live_world.dialogue.is_open()
		and level.fight.phase == FightDirector.Phase.CALM
		and (level.battles == null or level.battles.phase == BattleDirector.Phase.NONE)
	)


func _start_battle() -> void:
	_running = true
	var race: String = _due["race"]
	var sim: WorldSim = level.live_world.sim
	level.host_guest_race(race)
	var gate: Vector2 = level.zone_definition().entry_point(_due["from"])
	var room: int = int(sim.species_data[race]["max"]) - sim.alive_of(race).size()
	var party: Array = []
	for index: int in range(mini(ZoneWars.PARTY, room)):
		var at: Vector2 = gate + Vector2.from_angle(TAU * index / ZoneWars.PARTY) * INVADER_SPREAD
		var npc: NpcState = sim.spawn(race, at if level.nav.is_walkable(at) else gate, INVADER)
		party.append(npc.id)
	var side: String = str(_due["support"])
	var director: BattleDirector = level.ensure_battles()
	director.finished.connect(_on_battle_finished, CONNECT_ONE_SHOT)
	if not director.begin_war(race, party, "" if side.is_empty() else ZoneWars.side_race(_due, side)):
		director.finished.disconnect(_on_battle_finished)
		_running = false
		wars.resolve(_due, true)


func _on_battle_finished(winner: String) -> void:
	var war: Dictionary = _due
	var sided: String = level.battles.joined
	wars.resolve(war, winner == war["race"])
	if not sided.is_empty() and sided == winner:
		var piece: BodyPiece = level.reward_battle_piece(winner)
		if piece != null:
			level.show_notice(tr("WAR_PRIZE") % piece.label)


## La población ya la ha cambiado el gestor; aquí se cuenta lo que ha pasado.
func _on_resolved(war: Dictionary, won: bool) -> void:
	if _concerns(war):
		_remove_envoy()
	if war == _due:
		_due = {}
		_running = false
	var text: String = _fill(tr("WAR_WON" if won else "WAR_HELD"), war)
	level.show_notice(text)
	level.ai.say_custom(text)


func _invaders() -> Array[NpcState]:
	var result: Array[NpcState] = []
	for id: String in level.live_world.sim.npc_ids:
		var npc: NpcState = level.live_world.sim.npcs[id]
		if npc.alive and npc.origin == INVADER:
			result.append(npc)
	return result


func _send_home(people: Array[NpcState]) -> void:
	for npc: NpcState in people:
		level.live_world.sim.leave(npc.id)
