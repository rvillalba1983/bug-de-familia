extends GdUnitTestSuite
## Voces con acentos: vecinos que cuchichean e IAs en voz normal (ADR 0088).

const LONJA: String = "res://data/zones/lonja.json"


func before_test() -> void:
	TestSupport.reset_session()


func after_test() -> void:
	get_tree().paused = false


func _mount() -> ZoneBase:
	var zone: ZoneBase = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from(LONJA))
	zone.world_mode = true
	add_child(zone)
	zone.whispers.set_physics_process(false)
	return zone


## Deja a un solo vecino a mano, a la distancia pedida del jugador.
func _only_neighbour(zone: ZoneBase, distance: float) -> String:
	var world: LiveWorld = zone.live_world
	world.started = false
	var chosen: String = world.citizens.keys()[0]
	for id: String in world.citizens:
		(world.citizens[id] as Guard).global_position = Vector2(-9000.0, -9000.0)
	(world.citizens[chosen] as Guard).global_position = zone.player.global_position + Vector2(distance, 0.0)
	return chosen


func _playing(zone: ZoneBase) -> int:
	return zone.whispers._murmurs.filter(
		func(player: AudioStreamPlayer2D) -> bool: return player.playing).size()


func test_every_ai_and_the_protagonist_have_their_own_accent() -> void:
	var ais: Dictionary = DataFile.load_dictionary("res://data/ai/personalities.json")["ais"]
	var normal: Dictionary = VoiceBank._library()["normal"]
	var used: Dictionary = {}
	for id: String in ais.keys() + [AiChatter.PROTAGONIST]:
		assert_bool(VoiceBank.has_voice(id)).is_true()
		used[normal[id]] = true
		for take: int in range(int(VoiceBank._library()["normal_takes"])):
			assert_object(VoiceBank.normal(id, take)).is_not_null()
	assert_int(used.size()).is_equal(ais.size() + 1)


func test_forty_accents_can_be_whispered() -> void:
	var accents: Array = VoiceBank._library()["whispers"]
	assert_int(accents.size()).is_equal(40)
	for accent: String in accents:
		for take: int in range(int(VoiceBank._library()["whisper_takes"])):
			assert_object(VoiceBank._clip(accent, VoiceBank.WHISPER, take)).is_not_null()


func test_a_crowd_speaks_with_many_accents_and_each_keeps_its_own() -> void:
	var heard: Dictionary = {}
	for index: int in range(80):
		var id: String = "npc_%d" % index
		heard[VoiceBank.accent_of(id)] = true
		assert_str(VoiceBank.accent_of(id)).is_equal(VoiceBank.accent_of(id))
	assert_int(heard.size()).is_greater(20)


func test_a_neighbour_whispers_when_you_pass_by_and_then_rests() -> void:
	var zone: ZoneBase = _mount()
	var id: String = _only_neighbour(zone, 100.0)
	await get_tree().physics_frame
	zone.whispers._look_around()
	assert_int(_playing(zone)).is_equal(1)
	assert_str(zone.whispers._murmurs[0].stream.resource_path).contains(VoiceBank.accent_of(id) + "_susurro")
	zone.whispers._look_around()
	assert_int(_playing(zone)).is_equal(1)


func test_nobody_whispers_from_afar() -> void:
	var zone: ZoneBase = _mount()
	_only_neighbour(zone, NeighbourWhispers.NEAR + 50.0)
	await get_tree().physics_frame
	zone.whispers._look_around()
	assert_int(_playing(zone)).is_equal(0)


func test_an_alert_neighbour_shuts_up() -> void:
	var zone: ZoneBase = _mount()
	var guard: Guard = zone.live_world.citizens[_only_neighbour(zone, 100.0)]
	await get_tree().physics_frame
	zone.whispers._look_around()
	guard.take_damage(1.0)
	assert_bool(guard.is_alert()).is_true()
	zone.whispers._follow()
	assert_int(_playing(zone)).is_equal(0)


func test_whoever_you_talk_to_whispers_even_with_the_game_stopped() -> void:
	var zone: ZoneBase = _mount()
	var id: String = _only_neighbour(zone, 60.0)
	zone.live_world.dialogue.open(zone.live_world.sim.npcs[id])
	assert_bool(get_tree().paused).is_true()
	assert_bool(zone.whispers._talk.playing).is_true()
	assert_bool(zone.whispers._talk.can_process()).is_true()
	zone.live_world.dialogue.close()


func test_whispering_does_not_change_the_game_seed() -> void:
	var zone: ZoneBase = _mount()
	_only_neighbour(zone, 100.0)
	await get_tree().physics_frame
	var before: int = zone.rng.state
	zone.whispers._look_around()
	assert_int(zone.rng.state).is_equal(before)
