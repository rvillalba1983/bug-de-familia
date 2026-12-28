extends GdUnitTestSuite
## La tercera persona se monta y se desmonta en las 24 zonas (ADR 0084).


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}


func test_every_zone_can_be_seen_in_third_person() -> void:
	for file: String in DirAccess.get_files_at("res://data/zones"):
		var id: String = file.get_basename()
		var own: String = "res://scenes/%s/%s_zone.tscn" % [id, id]
		var scene: String = own if ResourceLoader.exists(own) else "res://scenes/zones/zone.tscn"
		var zone: ZoneBase = (load(scene) as PackedScene).instantiate()
		zone.set_definition(ZoneDefinition.load_from("res://data/zones/%s.json" % id))
		zone.world_mode = true
		add_child(zone)
		GameSettings.third_person = true
		await get_tree().process_frame
		await get_tree().process_frame
		var view: ThirdPersonView = zone.views.view
		var note: String = "Zona %s" % id
		assert_bool(view.is_on).override_failure_message(note).is_true()
		assert_object(view._buildings._walls.mesh).override_failure_message(note).is_not_null()
		assert_int(view._still.count()).override_failure_message(note).is_greater(3)
		zone.free()
		get_tree().paused = false
