extends GdUnitTestSuite
## Tu sombra (ADR 0080), el culto (0081), el vecino enterado (0082) y el bichito (0083).

const RACE: String = "grux"

var manager: ZoneManager
var zone: ZoneBase
var body: ModularBody


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	manager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	assert_bool(manager.start("lonja")).is_true()
	manager.set_process(false)
	_take_zone()


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false
	get_tree().auto_accept_quit = true


func _take_zone() -> void:
	zone = manager.current_zone
	body = zone.player.body
	get_tree().paused = false
	zone.process_mode = Node.PROCESS_MODE_DISABLED


func _night() -> void:
	WorldCalendar.forced_local_unix = 1798372800 + 12 * 3600


func _press(screen: StageWindow, index: int) -> void:
	screen.buttons[index].pressed.emit()


func _standing() -> float:
	return float(zone.live_world.sim.player_standing.get(RACE, 0.0))


## Un arma concreta de la raza, para reconocerla al recuperarla.
func _arm(label: String = "Brazo santo") -> BodyPiece:
	var piece: BodyPiece = BodyPiece.new(BodyPiece.Kind.ARM)
	piece.label = label
	piece.origin = RACE
	return piece


func _found_cult() -> ZoneCult:
	var cult: ZoneCult = zone.zone_cult
	assert_bool(cult.found(_arm())).is_true()
	manager.oddities["cult"]["race"] = RACE
	cult._physics_process(ZoneCult.BIRTH_WAIT + 1.0)
	assert_object(cult.altar).is_not_null()
	return cult


func _has_arm(label: String) -> bool:
	for slot: int in ModularBody.Slot.values():
		var held: Array[BodyPiece] = body.spares(slot as ModularBody.Slot).duplicate()
		held.append(body.equipped(slot as ModularBody.Slot))
		if held.any(func(piece: BodyPiece) -> bool: return piece != null and piece.label == label):
			return true
	return false


func test_the_shadow_only_misbehaves_at_night() -> void:
	var shadow: ZoneShadow = zone.zone_shadow
	shadow._physics_process(100.0)
	assert_bool(shadow.figure.visible).is_false()
	assert_int(shadow.figure.gesture).is_equal(RogueShadow.Gesture.NONE)
	_night()
	shadow._physics_process(100.0)
	assert_bool(shadow.figure.visible).is_true()
	assert_int(shadow.figure.gesture).is_not_equal(RogueShadow.Gesture.NONE)
	shadow._physics_process(ZoneShadow.GESTURE_TIME + 1.0)
	assert_int(shadow.figure.gesture).is_equal(RogueShadow.Gesture.NONE)


func test_the_shadow_points_at_something_hidden() -> void:
	var item: Interactable = zone.zone_shadow._secrets()[0]
	zone.player.global_position = item.global_position + Vector2(-400.0, 0.0)
	assert_bool(zone.zone_shadow.point()).is_true()
	var nearest: float = INF
	for other: Interactable in zone.zone_shadow._secrets():
		var gap: float = other.global_position.distance_to(zone.player.global_position)
		if gap > ZoneShadow.TOO_NEAR:
			nearest = minf(nearest, gap)
	assert_float(nearest).is_less_equal(400.0)
	assert_int(zone.zone_shadow.figure.gesture).is_equal(RogueShadow.Gesture.POINT)


func test_the_shadow_betrays_you_to_a_guard() -> void:
	var guard: Guard = zone.guards()[0]
	guard.set_passive(false)
	guard.state = Guard.State.PATROL
	zone.player.global_position = guard.global_position + Vector2(200.0, 0.0)
	assert_object(zone.zone_shadow._nearest_guard()).is_not_null()
	zone.zone_shadow.snitch(guard)
	assert_int(guard.state).is_equal(Guard.State.INVESTIGATE)


func test_a_thrown_piece_founds_a_cult_that_survives_the_save() -> void:
	var cult: ZoneCult = _found_cult()
	cult._gather()
	assert_int(cult.followers.size()).is_equal(ZoneCult.FOLLOWERS)
	assert_bool(zone.live_world.is_borrowed(cult.followers[0])).is_true()
	assert_bool(manager.autosave()).is_true()
	var saved: Dictionary = SaveSystem.read()["data"]
	assert_str(saved["oddities"]["cult"]["zone"]).is_equal("lonja")
	assert_str(saved["oddities"]["cult"]["piece"]["label"]).is_equal("Brazo santo")


func test_the_double_does_not_get_a_piece_that_is_worshipped() -> void:
	ZoneCult.auto_found = true
	var claimed: int = 0
	for index: int in range(60):
		manager.oddities.erase("cult")
		manager.oddities["cults"] = 0
		if zone.zone_cult.claims(_arm()):
			claimed += 1
	assert_int(claimed).is_between(8, 45)
	manager.oddities["cults"] = ZoneCult.MAX_CULTS
	manager.oddities.erase("cult")
	assert_bool(zone.zone_cult.claims(_arm())).is_false()


func test_being_their_god_brings_offerings_until_you_kill_one() -> void:
	var cult: ZoneCult = _found_cult()
	var before: float = _standing()
	cult.open()
	_press(cult.screen, 0)
	assert_float(_standing()).is_greater(before)
	assert_bool(get_tree().paused).is_false()
	cult.open()
	_press(cult.screen, 0)
	assert_float(manager.oddities["cult"]["offer"]).is_equal(ZoneCult.OFFER_WAIT)
	cult._gather()
	cult.on_kill(zone.live_world.sim.npcs[cult.followers[0]])
	assert_bool(manager.oddities.has("cult")).is_false()
	assert_object(cult.altar).is_null()


func test_denying_twice_dissolves_the_cult_and_feeds_the_double() -> void:
	var cult: ZoneCult = _found_cult()
	manager.oddities["cult"]["denied"] = true
	cult.open()
	_press(cult.screen, 1)
	assert_bool(manager.oddities.has("cult")).is_false()
	assert_int(manager.pursuer.parts.size() + manager.pursuer.stash.size()).is_equal(1)


func test_you_can_swap_or_seize_the_holy_piece() -> void:
	var cult: ZoneCult = _found_cult()
	var cheap: BodyPiece = _arm("Brazo soso")
	cheap.durability = 5.0
	assert_bool(body.add_spare(ModularBody.Slot.ARM_MAIN_LEFT, cheap)).is_true()
	cult.open()
	_press(cult.screen, 2)
	_press(cult.screen, 0)
	assert_bool(_has_arm("Brazo santo")).is_true()
	assert_bool(_has_arm("Brazo soso")).is_false()
	assert_str(manager.oddities["cult"]["piece"]["label"]).is_equal("Brazo soso")
	var before: float = _standing()
	cult.open()
	_press(cult.screen, 2)
	_press(cult.screen, 1)
	assert_bool(_has_arm("Brazo soso")).is_true()
	assert_float(_standing()).is_less(before)
	assert_bool(manager.oddities.has("cult")).is_false()


func test_the_knower_judges_what_you_did_and_cheats_once() -> void:
	var knower: ZoneKnower = zone.zone_knower
	for index: int in range(3):
		manager.deeds.note(Deeds.KILLED, "lonja", RACE)
	knower.appear(zone.player.global_position)
	assert_str(knower.judgement()).contains("3")
	body.equipped(ModularBody.Slot.ARM_MAIN_LEFT).durability = 20.0
	var trick: Dictionary = {"text": "", "next": "", "requires": [], "sets": [ZoneKnower.TRICK_FLAG]}
	knower._on_option(trick)
	var repaired: float = body.equipped(ModularBody.Slot.ARM_MAIN_LEFT).durability
	assert_float(repaired).is_greater(20.0)
	body.equipped(ModularBody.Slot.ARM_MAIN_LEFT).durability = 20.0
	knower._on_option(trick)
	assert_float(body.equipped(ModularBody.Slot.ARM_MAIN_LEFT).durability).is_equal(20.0)


func test_every_line_of_the_knower_leads_somewhere() -> void:
	zone.zone_knower.appear(zone.player.global_position)
	var talk: Dictionary = zone.investigation.case_data["dialogue"]
	for key: String in zone.zone_knower._dialogue():
		assert_bool(str(talk[key]["text"]).contains("{")).is_false()
		for option: Dictionary in talk[key]["options"]:
			assert_bool(str(option["next"]).is_empty() or talk.has(option["next"])).is_true()


func test_the_knower_notices_you_were_away() -> void:
	manager.oddities["knower"] = {"met": true, "seen_at": Time.get_unix_time_from_system() - 3.0 * 3600.0}
	var knower: ZoneKnower = zone.zone_knower
	knower._away = 3.0 * 3600.0
	knower.appear(zone.player.global_position)
	assert_str(knower._greeting).contains("3 horas")


func test_the_knower_pleads_when_you_close_and_lets_you_stay() -> void:
	var knower: ZoneKnower = zone.zone_knower
	knower._physics_process(ZoneKnower.REFRESH + 1.0)
	assert_bool(get_tree().auto_accept_quit).is_true()
	knower.appear(zone.player.global_position)
	knower._physics_process(ZoneKnower.REFRESH + 1.0)
	assert_bool(get_tree().auto_accept_quit).is_false()
	knower.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	assert_object(knower.screen).is_not_null()
	_press(knower.screen, 0)
	assert_object(knower.screen).is_null()
	assert_bool(get_tree().paused).is_false()


func test_three_pieces_of_a_race_give_birth_to_a_sweet_critter() -> void:
	ZoneCritter.auto_birth = true
	var critter: ZoneCritter = zone.zone_critter
	for slot: ModularBody.Slot in [ModularBody.Slot.ARM_MAIN_LEFT, ModularBody.Slot.ARM_MAIN_RIGHT]:
		body.equipped(slot).origin = RACE
	assert_str(critter.crowded_race()).is_empty()
	body.equipped(ModularBody.Slot.LEG_LEFT).origin = RACE
	assert_str(critter.crowded_race()).is_equal(RACE)
	for step: int in range(int(ZoneCritter.GESTATION / ZoneCritter.CHECK_INTERVAL) + 1):
		critter._physics_process(ZoneCritter.CHECK_INTERVAL + 0.1)
	assert_object(critter.baby).is_not_null()
	assert_str(manager.oddities["critter"]["race"]).is_equal(RACE)


func test_names_do_not_repeat() -> void:
	var names: Dictionary = {}
	for index: int in range(zone.zone_critter._data["names"].size()):
		names[zone.zone_critter._new_name()] = true
	assert_int(names.size()).is_equal(zone.zone_critter._data["names"].size())
	assert_str(zone.zone_critter._new_name()).is_not_empty()


func test_the_critter_follows_your_steps() -> void:
	var critter: ZoneCritter = zone.zone_critter
	critter.give_birth(RACE)
	for step: int in range(120):
		zone.player.global_position += Vector2(4.0, 0.0)
		critter._follow(1.0 / 60.0)
	assert_float(critter.baby.global_position.distance_to(zone.player.global_position)).is_less(ZoneCritter.FOLLOW_GAP + 40.0)


func test_it_mutates_and_bites_the_neighbours_until_it_dies() -> void:
	var critter: ZoneCritter = zone.zone_critter
	zone.player.global_position = zone.live_world.citizens.values()[0].global_position
	critter.give_birth(RACE)
	manager.oddities["critter"]["age"] = ZoneCritter.SWEET_TIME
	critter._physics_process(0.1)
	assert_object(critter.baby).is_null()
	assert_object(critter.monster).is_not_null()
	zone.player.global_position += Vector2(3000.0, 3000.0)
	var kills: int = manager.deeds.count(Deeds.KILLED)
	var hurt: bool = false
	for step: int in range(400):
		if critter.monster == null:
			break
		var near: Array[String] = zone.live_world.citizens_near(critter.monster.global_position)
		var prey: Guard = zone.live_world.citizens[near[0]]
		critter.monster.global_position = prey.global_position
		critter._physics_process(0.5)
		hurt = hurt or not is_instance_valid(prey) or prey.health < prey.full_health
	assert_bool(hurt).is_true()
	assert_object(critter.monster).is_null()
	assert_bool(manager.oddities.has("critter")).is_false()
	assert_int(manager.deeds.count(Deeds.KILLED)).is_equal(kills)
	assert_float(manager.oddities["critter_rest"]).is_equal(ZoneCritter.REST_TIME)


func test_the_monster_goes_for_you_if_you_are_the_closest() -> void:
	var critter: ZoneCritter = zone.zone_critter
	critter.give_birth(RACE)
	critter.mutate()
	critter.monster.global_position = zone.player.global_position
	critter._physics_process(0.1)
	assert_bool(critter.monster.passive).is_false()


func test_the_critter_travels_with_you_but_the_monster_does_not() -> void:
	zone.zone_critter.give_birth(RACE)
	var twin: ZoneCritter = auto_free(ZoneCritter.new())
	twin.level = zone
	twin.manager = manager
	twin.build()
	assert_object(twin.baby).is_not_null()
	twin.baby.free()
	manager.oddities["critter"]["monster"] = true
	twin.build()
	assert_bool(manager.oddities.has("critter")).is_false()
