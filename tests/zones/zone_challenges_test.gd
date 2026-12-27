extends GdUnitTestSuite
## Retos de una zona cualquiera, declarados en el archivo de su caso (ADR 0054).

const CASE: String = "res://tests/fixtures/caso_de_prueba.json"
const DOOR_CENTER: Vector2 = Vector2(2320.0, 2000.0)
const ROOM: Vector2 = Vector2(2500.0, 2000.0)


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}


func after_test() -> void:
	Sandbox.pending_save = {}
	get_tree().paused = false


func _mount(with_case: bool = true) -> ZoneBase:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	var definition: ZoneDefinition = ZoneDefinition.load_from("res://data/zones/el_enchufe.json")
	definition.data.erase("case")
	if with_case:
		definition.data["case"] = CASE
	zone.set_definition(definition)
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	return zone


func _use(zone: ZoneBase, id: String) -> void:
	(zone.zone_challenges.objects[id] as Interactable).activate()


func test_zone_without_case_stays_as_before() -> void:
	var zone: ZoneBase = await _mount(false)
	assert_object(zone.zone_challenges).is_null()
	assert_bool(zone.investigation.enabled).is_false()
	assert_array(zone.door_rects()).is_empty()
	zone.discover_challenge()
	assert_str(zone.chat_topic()).is_equal(tr("ZONE_OBJECTIVE"))


func test_case_is_valid_and_door_blocks_the_way() -> void:
	var zone: ZoneBase = await _mount()
	assert_array(zone.investigation.validate()).is_empty()
	assert_bool(zone.nav.is_walkable(DOOR_CENTER)).is_false()


func test_topic_lists_only_known_and_pending_challenges() -> void:
	var zone: ZoneBase = await _mount()
	assert_str(zone.chat_topic()).is_equal(tr("ZONE_OBJECTIVE"))
	zone.discover_challenge()
	assert_str(zone.chat_topic()).contains("Abrir la puerta").not_contains("Entrar en la sala")
	zone.discover_challenge()
	assert_str(zone.chat_topic()).contains("Abrir la puerta y Entrar en la sala")
	zone.investigation.set_flag("puerta_abierta")
	zone.zone_challenges._physics_process(0.0)
	assert_str(zone.chat_topic()).contains("Entrar en la sala").not_contains("Abrir la puerta")


func test_object_without_requirements_does_nothing() -> void:
	var zone: ZoneBase = await _mount()
	_use(zone, "palanca")
	assert_bool(zone.investigation.has_flag("puerta_abierta")).is_false()
	assert_str(zone.hud.notice_label.text).is_equal("Le falta algo.")


func test_object_opens_door_reaches_outcome_and_celebrates_once() -> void:
	var zone: ZoneBase = await _mount()
	var done: Array[String] = []
	zone.zone_challenges.challenge_completed.connect(func(id: String) -> void: done.append(id))
	var noises: Array[Vector2] = []
	zone.noise_bus.noise_emitted.connect(func(at: Vector2, _r: float) -> void: noises.append(at))
	zone.investigation.examine("e_papel")
	_use(zone, "palanca")
	assert_bool(zone.nav.is_walkable(DOOR_CENTER)).is_true()
	assert_array(noises).contains_exactly_in_any_order([Vector2(2000.0, 2150.0), DOOR_CENTER])
	assert_bool(zone.investigation.is_resolved()).is_true()
	assert_str(zone.hud.notice_label.text).is_equal("Paz de prueba")
	assert_bool((zone.zone_challenges.objects["palanca"] as Interactable).used).is_true()
	zone.zone_challenges._physics_process(0.0)
	zone.zone_challenges._physics_process(0.0)
	assert_array(done).contains_exactly(["reto_abrir"])


func test_dialogue_with_evidence_opens_door() -> void:
	var zone: ZoneBase = await _mount()
	assert_int(zone.investigation.available_options("portera_start").size()).is_equal(1)
	zone.investigation.examine("e_papel")
	zone.investigation.open_dialogue("portera")
	zone.investigation.choose(0)
	assert_bool(zone.nav.is_walkable(DOOR_CENTER)).is_true()


func test_area_goal_completes_on_entering() -> void:
	var zone: ZoneBase = await _mount()
	zone.zone_challenges._physics_process(0.0)
	assert_bool(zone.zone_challenges.is_done("reto_entrar_sala")).is_false()
	zone.player.global_position = ROOM
	zone.zone_challenges._physics_process(0.0)
	assert_bool(zone.zone_challenges.is_done("reto_entrar_sala")).is_true()


func test_progress_survives_reload() -> void:
	var zone: ZoneBase = await _mount()
	zone.investigation.examine("e_papel")
	_use(zone, "palanca")
	zone.zone_challenges._physics_process(0.0)
	Sandbox.pending_save = zone.snapshot()
	Sandbox.session_started = true
	var other: ZoneBase = await _mount()
	assert_bool(other.nav.is_walkable(DOOR_CENTER)).is_true()
	assert_bool(other.zone_challenges.is_done("reto_abrir")).is_true()
	assert_bool((other.zone_challenges.objects["palanca"] as Interactable).used).is_true()


func test_door_only_makes_noise_the_first_time() -> void:
	var zone: ZoneBase = await _mount()
	var noises: Array[Vector2] = []
	zone.noise_bus.noise_emitted.connect(func(at: Vector2, _r: float) -> void: noises.append(at))
	zone.investigation.restore({"flags": ["puerta_abierta"]})
	zone.zone_challenges.apply_saved_flags()
	assert_bool(zone.nav.is_walkable(DOOR_CENTER)).is_true()
	assert_array(noises).is_empty()
