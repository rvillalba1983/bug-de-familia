extends GdUnitTestSuite
## Jefes de zona (ADR 0071): se convencen o se vencen, y dejan una pieza única.

var manager: ZoneManager
var zone: ZoneBase
var boss: ZoneBoss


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
	boss = zone.zone_boss
	manager.set_process(false)
	get_tree().paused = false
	for enemy: Guard in zone.guards():
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	if boss != null:
		boss.set_physics_process(false)


## Pelea ya empezada, con el jefe al lado y sin que se mueva solo.
func _fight(zone_id: String) -> Guard:
	_start(zone_id)
	boss.start_fight()
	boss.fighter.process_mode = Node.PROCESS_MODE_DISABLED
	zone.player.global_position = boss.fighter.global_position + Vector2(60.0, 0.0)
	return boss.fighter


func _choose(text: String) -> void:
	var case: InvestigationDirector = zone.investigation
	var options: Array = case.available_options(case.current_node)
	for index: int in range(options.size()):
		if options[index]["text"] == text:
			case.choose(index)
			return
	fail("No está la respuesta «%s»" % text)


func _piece() -> Interactable:
	return zone.items[boss._piece_item()]


func test_each_boss_can_be_convinced(zone_id: String, test_parameters := [
	["desguace"], ["asamblea"], ["cumbre"], ["gran_mercado"], ["canon"], ["poligono"],
]) -> void:
	_start(zone_id)
	assert_array(Array(zone.nav.find_path(zone.start_point(), boss._home))).is_not_empty()
	zone.investigation.open_dialogue(ZoneBoss.ID)
	_choose("Hablemos como personas, o como lo que seamos")
	for step: Dictionary in boss.data["rounds"]:
		_choose(step["right"])
	_choose("Un placer, jefe")
	boss._watch_talk()
	assert_object(boss.fighter).is_null()
	assert_bool(_piece().used).is_false()
	var body: ModularBody = zone.player.body
	var before: int = body.spare_count() + body.equipped_count()
	_piece().activate()
	assert_int(body.spare_count() + body.equipped_count()).is_equal(before + 1)
	assert_bool(zone.investigation.has_flag(ZoneBoss.PIECE_TAKEN)).is_true()


func test_a_wrong_answer_ends_in_a_fight() -> void:
	_start("desguace")
	zone.investigation.open_dialogue(ZoneBoss.ID)
	_choose("Hablemos como personas, o como lo que seamos")
	_choose(boss.data["rounds"][0]["wrong"][0])
	_choose("Uy")
	boss._watch_talk()
	assert_bool(boss.fighter.is_alert()).is_true()
	assert_float(boss.fighter.health).is_equal(ZoneBoss.HEALTH)


func test_beating_him_is_forever_and_the_piece_waits() -> void:
	var enemy: Guard = _fight("poligono")
	enemy.take_damage(1000.0)
	assert_bool(zone.investigation.has_flag(ZoneBoss.BEATEN)).is_true()
	assert_array(zone.fallen_ids).not_contains([ZoneBoss.ID])
	var next: String = zone.zone_definition().corridors()[0]["to"]
	for target: String in [next, "poligono"]:
		assert_bool(manager.enter(target)).is_true()
		await get_tree().process_frame
		_settle()
	assert_bool(zone.investigation.npc_nodes.has(ZoneBoss.ID)).is_false()
	assert_bool(_piece().used).is_false()


func test_running_away_resets_the_fight() -> void:
	var enemy: Guard = _fight("poligono")
	enemy.take_damage(50.0)
	enemy.state = Guard.State.PATROL
	boss._follow_fight(ZoneBoss.CALM_TIME)
	assert_object(boss.fighter).is_null()
	assert_bool(zone.investigation.npc_nodes.has(ZoneBoss.ID)).is_true()


func test_the_president_calls_his_neighbours() -> void:
	var enemy: Guard = _fight("desguace")
	var crowd: Array[Guard] = zone.citizens_near("jubilado", enemy.global_position, 9000.0)
	# Vive entre los suyos: se aparta a los demás para saber a quién llama.
	for neighbour: Guard in crowd:
		neighbour.global_position = enemy.global_position + Vector2(3000.0, 0.0)
	crowd[0].global_position = enemy.global_position + Vector2(200.0, 0.0)
	boss._start_trick()
	assert_bool(crowd[0].is_alert()).is_true()


func test_the_majority_only_heals_with_voters_near() -> void:
	var enemy: Guard = _fight("asamblea")
	var crowd: Array[Guard] = zone.citizens_near("mohocrata", enemy.global_position, 9000.0)
	for voter: Guard in crowd:
		voter.global_position = enemy.global_position + Vector2(3000.0, 0.0)
	enemy.health = 100.0
	boss._follow_fight(1.0)
	assert_float(enemy.health).is_equal(100.0)
	for voter: Guard in crowd.slice(0, 2):
		voter.global_position = enemy.global_position
	boss._follow_fight(1.0)
	assert_float(enemy.health).is_greater(100.0)


func test_the_fold_cannot_be_hurt_until_he_unfolds() -> void:
	var enemy: Guard = _fight("cumbre")
	boss._start_trick()
	enemy.take_damage(50.0)
	assert_float(enemy.health).is_equal(ZoneBoss.HEALTH)
	enemy.state = Guard.State.ALERT
	boss._follow_fight(10.0)
	enemy.take_damage(50.0)
	assert_float(enemy.health).is_equal(ZoneBoss.HEALTH - 50.0)


func test_the_usurer_blocks_your_actions() -> void:
	_fight("gran_mercado")
	var arm: BodyPiece = RarePieces.build_piece("r01", zone.catalog)
	zone.player.body._equipped[ModularBody.Slot.ARM_MAIN_LEFT] = arm
	boss._start_trick()
	assert_bool(zone.actions.trigger(0)).is_false()


func test_the_last_word_hits_whoever_stays_put() -> void:
	_fight("canon")
	var body: ModularBody = zone.player.body
	boss._start_trick()
	zone.player.global_position += Vector2(400.0, 0.0)
	var before: Dictionary = body.to_dict()
	boss._go_on(5.0)
	assert_dict(body.to_dict()).is_equal(before)
	boss._start_trick()
	boss._go_on(5.0)
	assert_dict(body.to_dict()).is_not_equal(before)


func test_the_cart_gets_dizzy_when_he_misses() -> void:
	var enemy: Guard = _fight("poligono")
	boss._start_trick()
	zone.player.global_position += Vector2(0.0, 600.0)
	boss._go_on(5.0)
	for _i: int in range(60):
		if enemy.state != Guard.State.STUNNED:
			boss._go_on(0.05)
	assert_int(enemy.state).is_equal(Guard.State.STUNNED)
	assert_bool(enemy.is_physics_processing()).is_true()


func test_the_hat_repairs_every_piece() -> void:
	var body: ModularBody = ModularBody.new()
	var catalog: ConversionCatalog = ConversionCatalog.load_default()
	body._equipped[ModularBody.Slot.HEAD] = RarePieces.build_piece("b02", catalog)
	body.equipped(ModularBody.Slot.LEG_LEFT).durability = 50.0
	body.tick(10.0)
	assert_float(body.equipped(ModularBody.Slot.LEG_LEFT).durability).is_greater(50.0)


## Tapados por un edificio no se les veía, aunque se llegara a su lado (ADR 0089).
func test_each_boss_waits_in_the_open_with_its_own_look(zone_id: String, test_parameters := [
	["desguace"], ["asamblea"], ["cumbre"], ["gran_mercado"], ["canon"], ["poligono"],
]) -> void:
	_start(zone_id)
	assert_float(boss._home.distance_to(zone.start_point())).is_greater(400.0)
	for turn: int in range(8):
		assert_bool(zone.nav.is_walkable(boss._home + Vector2.from_angle(TAU * turn / 8.0) * 60.0)).is_true()
	var art: String = ZoneBoss.ART % boss.data["race"]
	var node: Interactable = zone.investigation.npc_nodes[ZoneBoss.ID]
	assert_str(node.art_entry[0]).contains(art)
	boss.start_fight()
	assert_int(boss.fighter.visual.art_views.size()).is_equal(GuardVisual.VIEW_SUFFIX.size())
	for view: Texture2D in boss.fighter.visual.art_views:
		assert_str(view.resource_path).contains(art)
	assert_float(boss.fighter.visual.art_height()).is_equal_approx(ZoneBoss.ART_SIZE, 0.1)
