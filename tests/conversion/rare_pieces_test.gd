extends GdUnitTestSuite
## Piezas raras repartidas por el mapa (ADR 0069).

var manager: ZoneManager
var zone: ZoneBase


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _start(zone_id: String) -> void:
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	assert_bool(manager.start(zone_id)).is_true()
	_settle()


func _settle() -> void:
	zone = manager.current_zone
	manager.set_process(false)
	get_tree().paused = false
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED


## Empieza en una zona cualquiera y viaja a la que esconde esa pieza.
func _visit(piece_id: String) -> void:
	_start("lonja")
	var placed: Dictionary = RarePieces.assignment(manager.registry, manager.layout_seed)
	var where: String = placed.find_key(piece_id)
	if where != "lonja":
		assert_bool(manager.enter(where)).is_true()
		_settle()


func test_each_game_hides_the_six_in_different_zones() -> void:
	var registry: ZoneRegistry = ZoneRegistry.load_default()
	var first: Dictionary = RarePieces.assignment(registry, 11)
	assert_int(first.size()).is_equal(6)
	assert_dict(RarePieces.assignment(registry, 11)).is_equal(first)
	assert_dict(RarePieces.assignment(registry, 12)).is_not_equal(first)


func test_every_zone_has_a_free_spot_for_a_rare_piece() -> void:
	var registry: ZoneRegistry = ZoneRegistry.load_default()
	for id: String in registry.ids():
		var zone_definition: ZoneDefinition = registry.zone(id)
		if id == RarePieces.EXCLUDED or not zone_definition.data.has("variation"):
			continue
		var case_data: Dictionary = DataFile.load_dictionary(zone_definition.data["case"])
		for seed_value: int in range(1, 21):
			var layout: Dictionary = ZoneVariation.generate(zone_definition, case_data, seed_value)
			assert_array(RarePieces._free_spots(zone_definition, layout)).override_failure_message(id).is_not_empty()


func test_the_hidden_piece_can_be_reached_and_is_kept() -> void:
	_visit("r01")
	var item: Interactable = zone.rare_pieces.item()
	assert_object(item).is_not_null()
	assert_array(Array(zone.nav.find_path(zone.start_point(), item.global_position))).is_not_empty()
	var before: int = zone.player.body.spare_count() + zone.player.body.equipped_count()
	item.activate()
	var body: ModularBody = zone.player.body
	assert_int(body.spare_count() + body.equipped_count()).is_equal(before + 1)
	var used: Array = zone.snapshot()["used"]
	assert_array(used).contains(["rara_r01"])


func test_every_rare_piece_survives_saving() -> void:
	var catalog: ConversionCatalog = ConversionCatalog.load_default()
	for id: String in RarePieces.load_all():
		var piece: BodyPiece = RarePieces.build_piece(id, catalog)
		var copy: BodyPiece = BodyPiece.from_dict(piece.to_dict())
		assert_str(copy.rare).is_equal(id)
		assert_bool(copy.is_special()).is_true()
		assert_dict(copy.effects).is_equal(piece.effects)


func _ready_action(id: String) -> void:
	zone.actions._cooldowns.clear()
	assert_bool(zone.actions._perform_generic(zone.catalog.actions[id]["do"])).is_true()


func test_the_hook_brings_the_aimed_enemy() -> void:
	_start("lonja")
	var enemy: Guard = zone.guards()[0]
	zone.player.global_position = zone.start_point()
	enemy.global_position = zone.player.global_position + Vector2(0.0, 220.0)
	zone.actions._hook(enemy.global_position, 560.0, 1.5)
	assert_float(enemy.global_position.distance_to(zone.player.global_position)).is_less(80.0)
	assert_int(enemy.state).is_equal(Guard.State.STUNNED)


func test_the_boss_voice_calls_off_a_chase() -> void:
	_start("lonja")
	var enemy: Guard = null
	for candidate: Guard in zone.guards():
		if not candidate.passive:
			enemy = candidate
	enemy.global_position = zone.player.global_position + Vector2(100.0, 0.0)
	enemy._on_detected(zone.player.global_position)
	assert_bool(enemy.is_alert()).is_true()
	assert_int(zone.actions._mimic(zone.start_point(), 620.0)).is_greater(0)
	assert_int(enemy.state).is_equal(Guard.State.INVESTIGATE)


func test_the_leap_stuns_whoever_is_below() -> void:
	_start("lonja")
	var enemy: Guard = zone.guards()[0]
	enemy.global_position = zone.player.global_position + Vector2(20.0, 0.0)
	zone.actions._stun_around(2.0, 130.0, "", 99)
	assert_int(enemy.state).is_equal(Guard.State.STUNNED)
	_ready_action("r03")


func test_skates_do_not_stop_at_once() -> void:
	_start("lonja")
	var player: Player = zone.player
	player.body._equipped[ModularBody.Slot.LEG_LEFT] = RarePieces.build_piece("r04", zone.catalog)
	player.velocity = Vector2(200.0, 0.0)
	assert_float(player._slide(Vector2.ZERO, 0.016).x).is_greater(150.0)
	player.body._equipped[ModularBody.Slot.LEG_LEFT] = BodyPiece.new(BodyPiece.Kind.LEG)
	assert_vector(player._slide(Vector2.ZERO, 0.016)).is_equal(Vector2.ZERO)


func test_the_late_fist_hits_from_afar() -> void:
	_start("lonja")
	assert_bool(WeaponCatalog.has_player_weapon("r02")).is_true()
	assert_float(float(WeaponCatalog.player("r02")["range"])).is_greater(600.0)


func test_the_dummy_head_hides_whoever_stands_still() -> void:
	_start("lonja")
	var player: Player = zone.player
	var before: float = player.stealth_factor_for("grux")
	player.body._equipped[ModularBody.Slot.HEAD] = RarePieces.build_piece("r06", zone.catalog)
	assert_float(player.stealth_factor_for("grux")).is_less(before * 0.2)
