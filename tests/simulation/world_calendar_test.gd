extends GdUnitTestSuite

const JAN_1_2027: int = 1798761600


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1


func test_catalog_has_36_valid_festivals() -> void:
	var calendar: WorldCalendar = WorldCalendar.new()
	assert_int(calendar.festivals.size()).is_equal(36)
	assert_array(calendar.validate()).is_empty()


func test_festival_on_real_date() -> void:
	var calendar: WorldCalendar = WorldCalendar.new()
	var day: int = WorldCalendar.day_index(JAN_1_2027)
	assert_str(calendar.festival_on(day)["id"]).is_equal("ano_nuevo_oxidado")
	assert_dict(calendar.festival_on(day + 1)).is_empty()


func test_missed_festivals_only_between_days() -> void:
	var calendar: WorldCalendar = WorldCalendar.new()
	var day: int = WorldCalendar.day_index(JAN_1_2027)
	var missed: Array[Dictionary] = calendar.missed_between(day - 1, day + 13)
	assert_array(missed.map(func(e: Dictionary) -> String: return e["id"])).contains_exactly(
		["ano_nuevo_oxidado", "recuento_de_enero"]
	)
	assert_array(calendar.missed_between(day, day + 1)).is_empty()


func test_old_save_migrates_to_current_schema() -> void:
	TestSupport.reset_session()
	var file: FileAccess = FileAccess.open(SaveSystem.path, FileAccess.WRITE)
	file.store_string('{"version": 1, "dead": false, "body": {}}')
	file.close()
	var loaded: Dictionary = SaveSystem.read()
	assert_int(loaded["status"]).is_equal(SaveSystem.Status.OK)
	assert_dict(loaded["data"]["world"]).is_empty()
	assert_int(int(loaded["data"]["version"])).is_equal(SaveSystem.SCHEMA_VERSION)


## ADR 0102: las 36 fechas son las mismas en todas partes, pero cada raza celebra la suya.
func test_every_race_hosts_festivals_in_the_zones_where_it_lives() -> void:
	var calendar: WorldCalendar = WorldCalendar.new()
	var hosted: Dictionary = {}
	for id: String in ZoneRegistry.load_default().ids():
		var races: Array[String] = ZoneRegistry.load_default().zone(id).active_species()
		var names: Dictionary = {}
		for day: int in range(20454, 20454 + 365):
			var entry: Dictionary = calendar.festival_for(day, races)
			assert_bool(entry.is_empty()).is_equal(calendar.festival_on(day).is_empty())
			if entry.is_empty():
				continue
			assert_bool(races.has(entry["host"])).override_failure_message("%s: %s sin anfitrión" % [id, entry["id"]]).is_true()
			hosted[entry["host"]] = int(hosted.get(entry["host"], 0)) + 1
			names[entry["name"]] = true
		assert_int(names.size()).is_greater(5)
	assert_int(hosted.size()).is_equal(6)
	assert_dict(calendar.festival_for(20454, [] as Array[String])).is_equal(calendar.festival_on(20454))
