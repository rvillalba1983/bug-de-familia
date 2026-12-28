class_name ZonePress
extends Node
## Quiosco de la zona (ADR 0078): saca ediciones, y los vecinos te tratan según lo que han leído.

## Valores provisionales, a ajustar al probar.
const EDITION_TIME: float = 480.0
const CHECK_INTERVAL: float = 10.0
const STANDING: Dictionary = {Press.GOOD: 3.0, Press.BAD: -3.0, Press.ODD: 0.0}
const MOODS: Dictionary = {Press.GOOD: "confianza", Press.BAD: "miedo", Press.ODD: "intriga"}
const ALL_DONE: String = "todas"
const MOOD: float = 18.0
const READERS: int = 20
const DISPUTE_CHANCE: float = 0.5
const TALK_MIN: float = 40.0
const TALK_MAX: float = 70.0
const HEAR_RANGE: float = 450.0

var level: ZoneBase
## El gestor de zonas, sin tipo concreto para poder probar la zona suelta.
var manager: Node
var kiosk: Interactable
var screen: NewspaperScreen
var epilogue_screen: EpilogueScreen

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _left: float = CHECK_INTERVAL
var _age: float = EDITION_TIME
var _talk_left: float = TALK_MIN


func build() -> void:
	manager.press.place_name = func(id: String) -> String: return manager.registry.zone(id).display_name
	_rng.seed = hash("quiosco_%s_%d" % [level.zone_definition().id, level.rng.seed])
	var spots: Array[Vector2] = level.zone_pranks.find_spots(1, _rng)
	_rng.randomize()
	if spots.is_empty():
		return
	kiosk = level.zone_pranks.add_prop("quiosco", spots[0], PrankProp.Kind.KIOSK)
	kiosk.custom_label = str(manager.press.data["kiosk"])
	kiosk.activated.connect(read)


func _physics_process(delta: float) -> void:
	_age += delta
	_left -= delta
	if _left <= 0.0:
		_left = CHECK_INTERVAL
		_check_all_done()
		if _age >= EDITION_TIME and manager.press.has_news(manager.deeds) and not level.is_in_combat():
			publish()
	_talk_left -= delta
	if _talk_left <= 0.0:
		_talk_left = _rng.randf_range(TALK_MIN, TALK_MAX)
		_comment()


func publish() -> void:
	_age = 0.0
	manager.press.publish(manager.deeds, _rng)
	level.show_notice(str(manager.press.data["extra"]))
	_spread()


## Lo leen los más cercanos al quiosco y se corre la voz entre las razas de la zona.
func _spread() -> void:
	var tone: String = manager.press.tone
	for race: String in level.zone_definition().active_species():
		level.live_world.sim.change_standing(race, STANDING[tone])
	var from: Vector2 = level.player.global_position if kiosk == null else kiosk.global_position
	for id: String in level.live_world.citizens_near(from).slice(0, READERS):
		(level.live_world.sim.npcs[id] as NpcState).feel(MOODS[tone], MOOD)


func read(_item: Interactable = null) -> void:
	if screen != null:
		return
	# Un quiosco sin periódico no se ha visto nunca: si no hay noticias, se rellena.
	if manager.press.number == 0:
		manager.press.publish(manager.deeds, _rng)
	screen = NewspaperScreen.new()
	level.add_child(screen)
	level.pause.begin_modal()
	screen.closed.connect(_close)
	screen.disputed.connect(_dispute)
	screen.ended.connect(open_epilogue)
	screen.open(manager.press, _ending_offer())


func _dispute() -> void:
	manager.press.dispute(_rng.randf() < DISPUTE_CHANCE, _rng)
	_spread()
	screen.open(manager.press, _ending_offer())


func _epilogue() -> Epilogue:
	return Epilogue.new(manager, level.ai.team, _rng)


func _ending_offer() -> String:
	var epilogue: Epilogue = _epilogue()
	return str(epilogue.data["offer"]) if epilogue.is_ready() else ""


func open_epilogue() -> void:
	_close()
	manager.autosave()
	epilogue_screen = EpilogueScreen.new()
	level.add_child(epilogue_screen)
	level.pause.begin_modal()
	epilogue_screen.finished.connect(_on_epilogue_finished)
	epilogue_screen.open(_epilogue(), str(level.zone_fame.title().get("name", "")))


## El final no borra nada: la partida queda guardada y se puede continuar.
func _on_epilogue_finished(leaves: bool) -> void:
	epilogue_screen.queue_free()
	epilogue_screen = null
	level.pause.end_modal()
	if leaves:
		Sandbox.session_started = false
		get_tree().reload_current_scene()


## Avisa una sola vez de que ya no queda ninguna zona por decidir.
func _check_all_done() -> void:
	if manager.deeds.once.has(ALL_DONE) or Epilogue.decided_zones(manager.deeds).size() < manager.registry.ids().size():
		return
	manager.deeds.once[ALL_DONE] = true
	level.show_notice(str(_epilogue().data["all_done"]))


func _close() -> void:
	screen.queue_free()
	screen = null
	level.pause.end_modal()


func _comment() -> void:
	if manager.press.number == 0 or level.is_in_combat():
		return
	var near: Array[String] = level.live_world.citizens_near(level.player.global_position, HEAR_RANGE)
	if not near.is_empty():
		var lines: Array = manager.press.data["talk"][manager.press.tone]
		level.live_world.say_from(level.live_world.sim.npcs[near[0]], lines[_rng.randi_range(0, lines.size() - 1)])
