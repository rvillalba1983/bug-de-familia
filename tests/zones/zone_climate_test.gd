extends GdUnitTestSuite
## Zonas que desgastan piezas o callan a las IAs (ADR 0061).

var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	Sandbox.pending_save = {}
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _mount(id: String) -> void:
	zone = auto_free(load("res://scenes/zones/zone.tscn").instantiate())
	zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
	zone.world_mode = true
	add_child(zone)
	await get_tree().process_frame
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


func _piece(slot: ModularBody.Slot) -> BodyPiece:
	return zone.player.body.equipped(slot)


func test_every_declared_climate_mounts_with_its_label() -> void:
	var seen: Dictionary = {}
	for id: String in DataFile.load_dictionary("res://data/world/zones.json")["zones"]:
		var spec: Dictionary = ZoneDefinition.load_from("res://data/zones/%s.json" % id).data.get("climate", {})
		if spec.is_empty():
			continue
		await _mount(id)
		seen[spec["kind"]] = int(seen.get(spec["kind"], 0)) + 1
		assert_str(zone.zone_climate.label.text).override_failure_message(id).is_equal(spec["label"])
		assert_bool(zone.ai.team.silenced).override_failure_message(id).is_equal(spec["kind"] == ZoneClimate.MUTE)
		zone.free()
	assert_int(seen[ZoneClimate.WEAR]).is_equal(6)
	assert_int(seen[ZoneClimate.MUTE]).is_equal(4)


func test_a_mute_zone_silences_the_ais_and_their_perks() -> void:
	await _mount("archivo")
	var team: AiTeam = zone.ai.team
	team.active = ["sargento_bit", "dr_desprecio", "mama"]
	team.muted.clear()
	assert_array(team.speakers()).is_empty()
	assert_float(zone.ai.perks.melee_factor()).is_equal(1.0)
	assert_float(zone.ai.stun_bonus()).is_equal(1.0)
	zone.ai.pending().clear()
	zone.ai.say_custom("hola")
	assert_array(zone.ai.pending()).is_empty()
	# El protagonista sí habla.
	zone.ai.enqueue_protagonist("eco")
	assert_int(zone.ai.pending().size()).is_equal(1)
	team.zone_silence = false
	assert_int(team.speakers().size()).is_equal(3)
	assert_float(zone.ai.perks.melee_factor()).is_equal(AiPerks.SARGENTO_MELEE)
	assert_float(zone.ai.stun_bonus()).is_equal(AiChatter.DESPRECIO_STUN_BONUS)


func test_the_silence_stays_in_the_zone() -> void:
	await _mount("archivo")
	var data: Dictionary = JSON.parse_string(JSON.stringify(zone.ai.team.to_dict()))
	zone.free()
	await _mount("gran_mercado")
	zone.ai.restore(data)
	assert_bool(zone.ai.team.silenced).is_false()
	assert_array(zone.ai.team.speakers()).is_not_empty()


func test_each_zone_wears_its_own_kind_of_piece() -> void:
	await _mount("ultima_ruta")
	zone.zone_climate.wear(100.0)
	assert_float(_piece(ModularBody.Slot.LEG_LEFT).durability).is_less(100.0)
	assert_float(_piece(ModularBody.Slot.ARM_MAIN_LEFT).durability).is_equal(100.0)
	assert_float(_piece(ModularBody.Slot.HEAD).durability).is_equal(100.0)
	zone.free()
	await _mount("colmena")
	_piece(ModularBody.Slot.ARM_MAIN_LEFT).metallic = false
	zone.zone_climate.wear(100.0)
	assert_float(_piece(ModularBody.Slot.ARM_MAIN_LEFT).durability).is_less(100.0)
	assert_float(_piece(ModularBody.Slot.ARM_MAIN_RIGHT).durability).is_equal(100.0)
	zone.free()
	await _mount("desguace")
	_piece(ModularBody.Slot.ARM_MAIN_LEFT).metallic = false
	zone.zone_climate.wear(100.0)
	assert_float(_piece(ModularBody.Slot.ARM_MAIN_LEFT).durability).is_equal(100.0)
	assert_float(_piece(ModularBody.Slot.ARM_MAIN_RIGHT).durability).is_less(100.0)


func test_wear_breaks_pieces_but_never_the_last_leg_nor_the_head() -> void:
	await _mount("instalacion")
	for _second: int in range(4000):
		zone.zone_climate.wear(ZoneClimate.TICK)
	var body: ModularBody = zone.player.body
	assert_bool(body.is_dead).is_false()
	assert_int(body.leg_count()).is_equal(1)
	assert_int(body.arm_count()).is_equal(0)
	assert_float(_piece(ModularBody.Slot.HEAD).durability).is_equal(100.0)


func test_indoors_and_conversations_are_safe() -> void:
	await _mount("taller")
	var climate: ZoneClimate = zone.zone_climate
	assert_bool(climate._is_safe()).is_false()
	zone.player.body.context = ModularBody.Context.INTERACTING
	assert_bool(climate._is_safe()).is_true()
	zone.player.body.context = ModularBody.Context.FREE
	assert_array(climate._shelters).is_not_empty()
	zone.player.global_position = climate._shelters[0].get_center()
	assert_bool(climate._is_safe()).is_true()
