class_name DespliegueCeroWalker
extends RefCounted
## Juega el despliegue cero de verdad, sin atajos de posición ni enemigos apagados,
## sin pegar a nadie. Lo usan tools/recorrido_despliegue_cero.gd y tests/flows/.

const WALK_LIMIT: float = 120.0
## Fuera de la vista del dron, y hasta dónde vale salir tras él.
const DRONE_WAIT: Vector2 = Vector2(2130.0, 571.0)
const DRONE_PASSED: float = 2450.0
const ROUTES: Array[String] = ["sigilo", "palabra", "fuerza", "mision", "fiesta"]

var tree: SceneTree
var zone: DespliegueCeroZone
var fights: int = 0
var log_lines: Array[String] = []


func _init(scene_tree: SceneTree, target_zone: DespliegueCeroZone) -> void:
	tree = scene_tree
	zone = target_zone
	zone.fight.pre_fight_started.connect(func() -> void: fights += 1)


func run(route: String) -> void:
	zone.player.set_crouching(true)
	match route:
		"palabra":
			await ruta_palabra()
		"fuerza":
			await ruta_fuerza()
		"mision":
			await ruta_mision()
		"fiesta":
			await ruta_fiesta()
		_:
			await ruta_sigilo()


func completed_challenges() -> Array[String]:
	var done: Array[String] = []
	for id: String in DespliegueCeroChallenges.ALL_CHALLENGES:
		if _case().has_flag(id):
			done.append(id)
	return done


func total_wear() -> float:
	var worn: float = 0.0
	for slot: int in ModularBody.Slot.values():
		var piece: BodyPiece = zone.player.body.equipped(slot as ModularBody.Slot)
		worn += 100.0 if piece == null else 100.0 - piece.durability
	return worn


func ruta_sigilo() -> void:
	await _find_ramon()
	await _follow_the_drone()
	await _go(Vector2(2580.0, 590.0))
	await _go(Vector2(2580.0, 730.0))
	await _go(Vector2(2580.0, 590.0))
	await _go_and_use(DespliegueCeroZone.ID_REEL)
	await _leave_depot()
	await _go(DespliegueCeroLayout.crossing_goal.get_center())


func ruta_palabra() -> void:
	await _go_near(zone.investigation.npc_nodes["panel"])
	_case().open_dialogue("panel")
	_say("21:00")
	await _go(DespliegueCeroLayout.central_inside.get_center())
	for id: String in ["e_etiqueta", "e_acta"]:
		await _go(_evidence_at(id), 90.0)
		_case().examine(id)
	await _go_near(zone.investigation.npc_nodes["seta"])
	_case().open_dialogue("seta")
	_say("es correo")
	_say("Gracias")
	await _go_near(zone.investigation.npc_nodes["paca"])
	_case().open_dialogue("paca")
	_say("cruzar la tierra")
	_say("repuesto")
	_say("Gracias")
	await _go(DespliegueCeroLayout.crossing_goal.get_center())
	await _go_near(zone.investigation.npc_nodes["eusebio"])
	await _find_ramon()


func ruta_fuerza() -> void:
	await _go_and_use(DespliegueCeroZone.ID_MINE)
	await _go_and_use(DespliegueCeroZone.ID_CRACK)
	await _go(DespliegueCeroLayout.central_inside.get_center())
	await _go_and_use(DespliegueCeroZone.ID_GENERATOR)
	await _wait(6.0)
	await _find_ramon()
	await _go_and_use(DespliegueCeroZone.ID_REEL)
	await _leave_depot()
	await _go(DespliegueCeroLayout.crossing_goal.get_center())


func ruta_mision() -> void:
	var sim: WorldSim = zone.live_world.sim
	var teller: NpcState = sim.alive_of("jubilado")[0]
	var near: Vector2 = zone.player.global_position + Vector2(120.0, 0.0)
	sim.events.report(sim, "sombrero_perdido", teller.id, "", near + Vector2(200.0, 40.0))
	var open: Array = sim.missions.open_missions()
	log_lines.append("misiones abiertas: %d" % open.size())
	var mission: Dictionary = open[0]
	await _go_near_node(zone.live_world.citizens[mission["teller"]])
	zone.live_world.dialogue.open(sim.npcs[mission["teller"]])
	await _choose_live("qué te pasa")
	zone.live_world.dialogue.close()
	var item: Interactable = zone.live_world._mission_items.values()[0]
	await _go_near_node(item)
	item.activate()
	await _go_near_node(zone.live_world.citizens[mission["teller"]])
	var before: int = _pickups()
	zone.live_world.dialogue.open(sim.npcs[mission["teller"]])
	await _choose_live("toma, lo tuyo")
	zone.live_world.dialogue.close()
	await _tick(0.5)
	log_lines.append("misión: %s, resultado %s, recompensas nuevas %d" % [
		mission["state"], mission.get("result", "?"), _pickups() - before
	])


func ruta_fiesta() -> void:
	var sim: WorldSim = zone.live_world.sim
	log_lines.append("fiesta en marcha: %s" % sim.festivals.is_running())
	await _go(sim.festivals.spot + Vector2(-200.0, 120.0))
	zone.noise_bus.emit_noise(sim.festivals.spot, 800.0)
	await _wait(1.0)
	log_lines.append("fiesta reventada: %s, días arruinados %s, tensión con ella %s" % [
		sim.festivals.ruined, sim.festivals.ruined_days, sim.player_standing
	])


func _find_ramon() -> void:
	var limit: float = WALK_LIMIT
	var found: String = DespliegueCeroChallenges.FIND
	while limit > 0.0 and not _case().has_flag(found) and not zone.player.body.is_dead:
		if is_instance_valid(zone.ramon):
			zone.player.set_path(_path_to(zone.ramon.global_position))
		await _tick(1.0)
		limit -= 1.0


## Quien va de sigilo entra detrás del dron. De frente da la alarma y salen a buscarlo dos patrullas.
func _follow_the_drone() -> void:
	await _go(DRONE_WAIT)
	var limit: float = WALK_LIMIT
	var before: float = zone.drone.global_position.x
	while limit > 0.0:
		await _tick(0.1)
		limit -= 0.1
		var now: float = zone.drone.global_position.x
		if now > before and now < DRONE_PASSED:
			return
		before = now
	log_lines.append("NO LLEGA el dron")


func _leave_depot() -> void:
	await _go(DespliegueCeroLayout.depot.position + Vector2(-60.0, -60.0))


func _go_and_use(id: String) -> void:
	await _go_near_node(zone.items[id])
	(zone.items[id] as Interactable).activate()
	await _tick(0.3)
	log_lines.append("usado: %s" % id)


func _go_near(node: Variant) -> void:
	await _go_near_node(node as Node2D)


func _go_near_node(node: Node2D) -> void:
	await _go(node.global_position + Vector2(0.0, 60.0), 90.0)


func _go(point: Vector2, tolerance: float = 30.0) -> void:
	var limit: float = WALK_LIMIT
	zone.player.set_path(_path_to(point))
	while limit > 0.0 and zone.player.global_position.distance_to(point) > tolerance and not zone.player.body.is_dead:
		if not zone.player.has_path():
			zone.player.set_path(_path_to(point))
		await _tick(0.25)
		limit -= 0.25
	if limit <= 0.0:
		log_lines.append("NO LLEGA a %s; se queda en %s" % [point, zone.player.global_position])


## Las minas se ven: quien juega las rodea. Pisar las cinco del camino recto mataba o no
## según qué pieza tocara, y la prueba fallaba a ratos.
func _path_to(point: Vector2) -> PackedVector2Array:
	var feet: Vector2 = zone.player.global_position
	var path: PackedVector2Array = zone.nav.find_path(feet, point)
	var danger: Array[Rect2] = []
	for node: Node in zone.actors.get_children():
		if node is PetanqueMine:
			danger.append(Rect2((node as Node2D).global_position, Vector2.ZERO).grow(PetanqueMine.TRIGGER_RADIUS))
	var is_mined: bool = danger.any(func(spot: Rect2) -> bool:
		for step: Vector2 in path:
			if spot.has_point(step):
				return true
		return false)
	if not is_mined:
		return path
	danger.append_array(zone._all_blockers())
	if not zone.door_open():
		danger.append_array(zone.door_rects())
	var around: PackedVector2Array = NavGrid.new(zone.floor_rect(), danger, Player.RADIUS).find_path(feet, point)
	return path if around.is_empty() else around


func _wait(seconds: float) -> void:
	await _tick(seconds)


## Atiende lo que interrumpe: panel previo a la pelea, encuentros y ofertas de batalla.
func _tick(seconds: float) -> void:
	var frames: int = maxi(1, int(ceil(seconds * 60.0)))
	for _frame: int in range(frames):
		await tree.physics_frame
	if zone.panel.is_open:
		zone.panel.close()
	if not _case().current_node.is_empty() and _case().answer_time_left > 0.0:
		_case().choose(0)


func _choose_live(word: String) -> void:
	await tree.process_frame
	var dialogue: LiveDialogue = zone.live_world.dialogue
	for option: Array in dialogue._options:
		if (option[0] as String).to_lower().contains(word):
			(option[1] as Callable).call()
			return
	log_lines.append("sin opción «%s» entre %s" % [word, dialogue._options.map(func(o: Array) -> String: return o[0])])


func _say(text: String) -> void:
	var options: Array = _case().available_options(_case().current_node)
	for index: int in range(options.size()):
		if (options[index]["text"] as String).contains(text):
			_case().choose(index)
			return
	log_lines.append("sin opción: %s" % text)


func _evidence_at(id: String) -> Vector2:
	for entry: Dictionary in _case().case_data["evidence"]:
		if entry["id"] == id:
			return Vector2(float(entry["pos"][0]), float(entry["pos"][1]))
	return zone.player.global_position


func _case() -> InvestigationDirector:
	return zone.investigation


func _pickups() -> int:
	return zone.player.body.spare_count()
