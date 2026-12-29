extends GdUnitTestSuite
## Batallas entre facciones y sillón desde el que se ven (ADR 0118), en la primera ciudad.

const PATH: String = "res://scenes/despliegue_cero/despliegue_cero_zone.tscn"

var zone: DespliegueCeroZone


func before_test() -> void:
	TestSupport.reset_session()
	DespliegueCeroZone.forced_hour = 12
	zone = scene_runner(PATH).scene()
	zone.set_enemies_active(false)
	await _stabilize()


## Sin sucesos aleatorios del mundo: si un habitante muere por un suceso, a su
## bando le faltan combatientes y la batalla no puede empezar. El resultado
## dependía de cuántos fotogramas pasaban antes (P-39, mismo motivo que en las
## rutas).
func _stabilize() -> void:
	for _attempt: int in range(10):
		if zone.live_world != null and zone.live_world.sim != null:
			break
		await get_tree().physics_frame
	if zone.live_world == null or zone.live_world.sim == null:
		return
	var sim: WorldSim = zone.live_world.sim
	sim.events.timer = 1e9
	sim.events.staged.clear()
	sim.events.pending.clear()


func after_test() -> void:
	DespliegueCeroZone.forced_hour = -1
	Engine.time_scale = 1.0
	get_tree().paused = false


func _start() -> BattleDirector:
	var empieza: bool = zone.battles.begin()
	assert_bool(empieza).is_true().override_failure_message(
		"La batalla no pudo empezar: vivos por bando %s" % _vivos_por_bando()
	)
	return zone.battles


## Cuántos habitantes vivos quedan en cada bando, para saber por qué no arranca.
func _vivos_por_bando() -> String:
	if zone.live_world == null or zone.live_world.sim == null:
		return "desconocido"
	var sim: WorldSim = zone.live_world.sim
	var partes: Array[String] = []
	for lado: String in zone.battles.species:
		partes.append("%s=%d" % [lado, sim.alive_of(lado).size()])
	return ", ".join(partes)


func test_no_hay_duplicados_ni_nadie_en_dos_bandos() -> void:
	var battles: BattleDirector = _start()
	for id: String in battles.sides["jubilado"]:
		assert_bool((battles.sides["mohocrata"] as Array).has(id)).is_false()
	assert_int((battles.sides["jubilado"] as Array).size()).is_less_equal(BattleDirector.MAX_PER_SIDE)


func test_unirse_cambia_la_reputacion() -> void:
	var sim: WorldSim = zone.live_world.sim
	var before: float = float(sim.player_standing.get("jubilado", 0.0))
	var battles: BattleDirector = _start()
	battles.choose(0)
	assert_str(battles.joined).is_equal("jubilado")
	assert_float(float(sim.player_standing["jubilado"])).is_greater(before)


func test_las_bajas_no_se_culpan_al_jugador_y_acaba_con_ganador() -> void:
	var battles: BattleDirector = _start()
	battles.choose(3)
	var sim: WorldSim = zone.live_world.sim
	var winner: Array[String] = []
	battles.finished.connect(func(id: String) -> void: winner.append(id))
	for id: String in battles.sides["mohocrata"]:
		var guard: Guard = zone.live_world.citizens[id]
		battles._strike(guard)
		guard.health = 1.0
		battles._strike(guard)
	battles._run(0.1)
	assert_array(winner).is_equal(["jubilado"] as Array[String])
	assert_int(battles.phase).is_equal(BattleDirector.Phase.NONE)
	assert_int(battles.fallen.size()).is_greater(2)
	var blamed: Array = sim.truth.to_list().filter(
		func(record: Dictionary) -> bool: return record["type"] == "el_sobrante_mata"
	)
	assert_array(blamed).is_empty()
	assert_array(ConsistencyChecker.check(sim)).is_empty()


func test_mirar_sienta_al_protagonista_en_el_sillon_y_en_3d() -> void:
	var own: bool = GameSettings.third_person
	var battles: BattleDirector = _start()
	battles.choose(2)
	assert_bool(battles.seat().is_open).is_true()
	assert_object(WorldView.third).is_not_null()
	assert_object(battles.seat().chair).is_not_null()
	assert_bool(zone.player.controls_locked).is_true()
	assert_bool(zone.hud.visible).is_false()
	battles.set_speed(4.0)
	assert_float(Engine.time_scale).is_equal(4.0)
	battles.close_view()
	assert_float(Engine.time_scale).is_equal(1.0)
	assert_bool(zone.player.controls_locked).is_false()
	assert_bool(zone.hud.visible).is_true()
	assert_object(OrbitCamera.shot).is_null()
	assert_bool(WorldView.third != null).is_equal(own)
	assert_bool(GameSettings.third_person).is_equal(own)


func test_m_sienta_y_esc_levanta() -> void:
	InputBindings.install()
	var battles: BattleDirector = _start()
	battles.choose(0)
	var seat: BattleSeat = battles.seat()
	assert_bool(seat.is_open).is_false()
	seat._unhandled_input(_tecla(KEY_M))
	assert_bool(seat.is_open).is_true()
	# M solo abre: sentado no hace nada (decisión del 9-nov).
	seat._unhandled_input(_tecla(KEY_M))
	assert_bool(seat.is_open).is_true()
	seat._unhandled_input(_tecla(KEY_ESCAPE))
	assert_bool(seat.is_open).is_false()


func test_v_tambien_lo_levanta() -> void:
	var battles: BattleDirector = _start()
	battles.choose(2)
	zone.views.toggle()
	assert_bool(battles.seat().is_open).is_false()
	assert_bool(zone.player.controls_locked).is_false()


func test_la_camara_graciosa_no_le_quita_el_sillon() -> void:
	var before: bool = ViewGags.auto_play
	ViewGags.auto_play = true
	zone.gags._state["rest"] = 0.0
	var battles: BattleDirector = _start()
	battles.choose(2)
	assert_bool(zone.gags.play(&"cotilla", zone.player)).is_false()
	ViewGags.auto_play = before


func test_come_palomitas_y_salta_cuando_cae_alguien() -> void:
	var battles: BattleDirector = _start()
	battles.choose(2)
	var seat: BattleSeat = battles.seat()
	seat._live(BattleSeat.CHEER_TIME + 0.1)
	assert_int(seat.chair.mood).is_equal(Armchair3D.Mood.EAT)
	var guard: Guard = battles.alive_in("mohocrata")[0]
	guard.health = 1.0
	battles._strike(guard)
	assert_int(seat.chair.mood).is_equal(Armchair3D.Mood.JUMP)


func test_al_acabar_se_queda_un_momento_y_se_levanta_solo() -> void:
	var battles: BattleDirector = _start()
	battles.choose(2)
	battles.set_speed(4.0)
	battles._finish(1, 0)
	assert_bool(battles.seat().is_open).is_true()
	assert_float(Engine.time_scale).is_equal(1.0)
	battles.seat()._process(BattleSeat.ENDING_TIME + 0.1)
	assert_bool(battles.seat().is_open).is_false()
	assert_bool(zone.player.controls_locked).is_false()


func _tecla(codigo: Key) -> InputEventKey:
	var evento: InputEventKey = InputEventKey.new()
	evento.physical_keycode = codigo
	evento.pressed = true
	return evento


func test_convertir_un_caido_ante_testigos_se_recuerda() -> void:
	var battles: BattleDirector = _start()
	battles.choose(3)
	var sim: WorldSim = zone.live_world.sim
	var victim: String = battles.sides["mohocrata"][0]
	var witness: NpcState = sim.npcs[battles.sides["mohocrata"][1]]
	witness.pos = zone.player.global_position
	battles.fallen.append(victim)
	var before: float = float(sim.player_standing.get("mohocrata", 0.0))
	battles.on_converted(victim)
	assert_float(float(sim.player_standing["mohocrata"])).is_less(before)
