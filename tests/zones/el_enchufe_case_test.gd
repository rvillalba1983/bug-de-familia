extends GdUnitTestSuite
## El caso de El Enchufe: tres retos, cada uno con tres soluciones, y sus finales.

const ZONE_PATH: String = "res://data/zones/el_enchufe.json"
const FRONT_DOOR: Vector2 = Vector2(3030.0, 3220.0)
const VENT: Vector2 = Vector2(3260.0, 3030.0)
const ROOM: Vector2 = Vector2(3040.0, 3080.0)

var zone: ZoneBase
var noises: Array[float] = []


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800
	zone = await _mount()
	noises.clear()
	zone.noise_bus.noise_emitted.connect(func(_at: Vector2, radius: float) -> void: noises.append(radius))


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _mount() -> ZoneBase:
	var result: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	result.set_definition(ZoneDefinition.load_from(ZONE_PATH))
	result.world_mode = true
	add_child(result)
	await get_tree().process_frame
	for enemy: Guard in result.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	return result


func _case() -> InvestigationDirector:
	return zone.investigation


func _talk(npc: String, texts: Array[String]) -> void:
	(_case().npc_nodes[npc] as Interactable).activate()
	for text: String in texts:
		var found: int = _option(text)
		assert_int(found).override_failure_message("Falta la opción «%s»" % text).is_greater_equal(0)
		_case().choose(found)
	if not _case().current_node.is_empty():
		_case()._close()


func _option(text: String) -> int:
	var options: Array = _case().available_options(_case().current_node)
	for index: int in range(options.size()):
		if (options[index]["text"] as String).contains(text):
			return index
	return -1


func _use(id: String) -> void:
	(zone.zone_challenges.objects[id] as Interactable).activate()


func _kill(id: String) -> void:
	zone.guard_by_id(id).take_damage(Guard.MAX_HEALTH * 10.0)


func _done(id: String) -> bool:
	zone.zone_challenges._physics_process(0.0)
	return zone.zone_challenges.is_done(id)


func _free_socket() -> void:
	_talk("enchufe", ["de un tirón"])
	noises.clear()


func test_everything_is_reachable_and_room_starts_closed() -> void:
	assert_array(_case().validate()).is_empty()
	var from: Vector2 = zone.start_point()
	var outside: Array[Vector2] = [
		Vector2(1700.0, 1950.0), Vector2(2450.0, 2160.0), Vector2(2800.0, 3380.0),
		Vector2(3100.0, 3300.0), Vector2(3320.0, 3030.0), Vector2(3460.0, 3100.0),
		Vector2(3700.0, 2930.0), Vector2(3700.0, 3160.0),
	]
	for spot: Vector2 in outside:
		assert_bool(zone.nav.is_walkable(spot)).override_failure_message(str(spot)).is_true()
		assert_int(zone.nav.find_path(from, spot).size()).override_failure_message(str(spot)).is_greater(0)
	assert_int(zone.nav.find_path(from, ROOM).size()).is_equal(0)


func test_enter_by_talking() -> void:
	_talk("portero", ["¿Quién ha entrado"])
	(_case().npc_nodes["portero"] as Interactable).activate()
	assert_int(_option("03:12")).is_equal(-1)
	_case()._close()
	_case().examine("e_reloj")
	_talk("portero", ["03:12"])
	assert_bool(zone.nav.is_walkable(FRONT_DOOR)).is_true()
	assert_array(noises).is_empty()


func test_enter_by_vent_only_crouching_and_in_silence() -> void:
	_use("rejilla")
	assert_bool(zone.nav.is_walkable(VENT)).is_false()
	zone.player.set_crouching(true)
	_use("rejilla")
	assert_bool(zone.nav.is_walkable(VENT)).is_true()
	assert_bool(zone.nav.is_walkable(FRONT_DOOR)).is_false()
	assert_array(noises).is_empty()


func test_enter_by_force_with_the_key() -> void:
	_use("cerradura")
	assert_bool(_case().has_flag("sala_abierta")).is_false()
	_kill("portero")
	assert_bool(_case().has_flag("tiene_llave")).is_true()
	_use("cerradura")
	assert_bool(zone.nav.is_walkable(FRONT_DOOR)).is_true()


func test_walking_in_completes_the_first_challenge() -> void:
	_case().set_flag("sala_abierta")
	await get_tree().physics_frame
	zone.player.global_position = Vector2(3030.0, 3280.0)
	assert_bool(_done("reto_sala")).is_false()
	zone.player.set_path(zone.nav.find_path(zone.player.global_position, ROOM))
	for _frame: int in range(240):
		if zone.zone_challenges.is_done("reto_sala"):
			break
		await get_tree().physics_frame
	assert_bool(zone.zone_challenges.is_done("reto_sala")).is_true()


func test_remove_complaint_with_the_seal() -> void:
	(_case().npc_nodes["doblez"] as Interactable).activate()
	assert_int(_option("Esta queja es tuya")).is_equal(-1)
	_case()._close()
	_case().examine("e_papel")
	_case().examine("e_pliegues")
	_talk("doblez", ["Esta queja es tuya"])
	_talk("enchufe", ["sello de cierre"])
	assert_bool(_done("reto_queja")).is_true()
	assert_array(noises).is_empty()


func test_remove_complaint_without_current_in_silence() -> void:
	_use("diferencial")
	_talk("enchufe", ["sin corriente"])
	assert_bool(_done("reto_queja")).is_true()
	assert_array(noises).is_empty()


func test_ripping_complaint_out_calls_the_wardens() -> void:
	_talk("enchufe", ["de un tirón"])
	assert_bool(_done("reto_queja")).is_true()
	assert_array(noises).contains_exactly([1800.0])
	for id: String in ["celadora_1", "celadora_2"]:
		assert_int(zone.guard_by_id(id).state).is_equal(Guard.State.INVESTIGATE)


func test_light_by_peace_calms_the_wardens() -> void:
	_free_socket()
	assert_bool(zone.guard_by_id("celadora_1").passive).is_false()
	_talk("amparo", ["Mira esta queja", "Ahora se lo"])
	_talk("boleto", ["Mira esta queja", "Ahora se lo"])
	_talk("boleto", ["Ya sabéis los dos"])
	assert_bool(_case().has_flag("paz")).is_true()
	assert_bool(_done("reto_luz")).is_true()
	assert_bool(zone.guard_by_id("celadora_1").passive).is_true()


func test_light_by_truce_needs_a_free_socket() -> void:
	for npc: String in ["amparo", "boleto"]:
		_talk(npc, ["¿Qué pasa con la luz?", "Lo miraré"])
		_talk(npc, ["por turnos", "Hecho"])
	(_case().npc_nodes["amparo"] as Interactable).activate()
	assert_int(_option("Empiezan los turnos")).is_equal(-1)
	_case()._close()
	_free_socket()
	_talk("amparo", ["Empiezan los turnos"])
	assert_bool(_case().has_flag("tregua")).is_true()
	assert_bool(_done("reto_luz")).is_true()


func test_light_by_cable_crouching_in_silence() -> void:
	zone.player.set_crouching(true)
	_use("cable")
	assert_bool(_case().has_flag("luz")).is_false()
	_free_socket()
	zone.player.set_crouching(false)
	_use("cable")
	assert_bool(_case().has_flag("luz")).is_false()
	zone.player.set_crouching(true)
	_use("cable")
	assert_bool(_done("reto_luz")).is_true()
	assert_array(noises).is_empty()


func test_light_by_force_needs_both_wardens_out() -> void:
	_free_socket()
	_kill("celadora_1")
	_use("cuadro")
	assert_bool(_case().has_flag("luz")).is_false()
	_kill("celadora_2")
	_use("cuadro")
	assert_bool(_done("reto_luz")).is_true()


func test_accusing_starts_war_but_light_is_still_possible() -> void:
	_talk("amparo", ["¿Qué pasa con la luz?", "Lo miraré"])
	_talk("amparo", ["Han sido los hongos"])
	assert_bool(_case().has_flag("guerra")).is_true()
	_free_socket()
	zone.player.set_crouching(true)
	_use("cable")
	assert_bool(_done("reto_luz")).is_true()


func test_war_starts_one_real_battle() -> void:
	BattleDirector.auto_start = true
	_case().set_flag("guerra")
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.OFFER)
	zone.battles.choose(3)
	zone.battles._finish(2, 0)
	_case().set_flag("oido_portero")
	assert_int(zone.battles.phase).is_equal(BattleDirector.Phase.NONE)
	BattleDirector.auto_start = false


func test_neglect_ends_in_war() -> void:
	_case().zone_entered = true
	_case().advance_neglect(InvestigationDirector.NEGLECT_LIMIT + 1.0)
	assert_bool(_case().has_flag("guerra")).is_true()


func test_talking_reveals_challenges_in_the_chat() -> void:
	assert_object(zone.ai.chat).is_not_null()
	_talk("doblez", ["¿Qué esperas?"])
	assert_str(zone.ai.chat.topic_view.text).contains("Entrar en la sala del enchufe")


func test_insisting_with_the_socket_never_locks_it() -> void:
	for _time: int in range(8):
		_talk("enchufe", ["Dejarla donde está"])
	_talk("enchufe", ["de un tirón"])
	assert_bool(_case().has_flag("queja_fuera")).is_true()


func test_progress_and_fallen_doorman_survive_reload() -> void:
	_kill("portero")
	_use("cerradura")
	_free_socket()
	_done("reto_queja")
	Sandbox.pending_save = zone.snapshot()
	Sandbox.session_started = true
	zone.queue_free()
	await get_tree().process_frame
	zone = await _mount()
	assert_object(zone.guard_by_id("portero")).is_null()
	assert_bool(zone.nav.is_walkable(FRONT_DOOR)).is_true()
	assert_bool(zone.zone_challenges.is_done("reto_queja")).is_true()
	_talk("enchufe", ["Dejarlo"])
	assert_bool(zone.ai.chat.topic_view.text.contains("atasca")).is_false()
