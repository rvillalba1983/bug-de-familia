extends GdUnitTestSuite
## Combos ocultos entre piezas (ADR 0072).

const HEAD: ModularBody.Slot = ModularBody.Slot.HEAD
const LEG: ModularBody.Slot = ModularBody.Slot.LEG_LEFT
const LEG_2: ModularBody.Slot = ModularBody.Slot.LEG_RIGHT
const ARM: ModularBody.Slot = ModularBody.Slot.ARM_MAIN_LEFT
const ARM_2: ModularBody.Slot = ModularBody.Slot.ARM_MAIN_RIGHT

var zone: ZoneBase
var body: ModularBody
var combos: PieceCombos


func before_test() -> void:
	TestSupport.reset_session()
	Sandbox.pending_save = {}
	Sandbox.forced_seed = 5
	WorldCalendar.forced_local_unix = 1798372800
	var host: Node2D = auto_free(Node2D.new())
	add_child(host)
	var manager: ZoneManager = auto_free(ZoneManager.new())
	manager.setup(host)
	manager.min_transition = 0.0
	add_child(manager)
	manager.start("paso")
	manager.set_process(false)
	get_tree().paused = false
	zone = manager.current_zone
	zone.process_mode = Node.PROCESS_MODE_DISABLED
	body = zone.player.body
	combos = zone.combos


func after_test() -> void:
	WorldCalendar.forced_local_unix = -1
	get_tree().paused = false


func _wear(slot: ModularBody.Slot, piece: BodyPiece) -> void:
	assert_bool(body.add_spare(slot, piece)).is_true()
	assert_bool(body.swap(slot, body.spares(slot).size() - 1)).is_true()


## Una pieza con la primera acción de ese objetivo.
func _piece(slot: ModularBody.Slot, objective: String) -> BodyPiece:
	var piece: BodyPiece = BodyPiece.new(ModularBody.kind_of(slot))
	var id: String = zone.catalog.objectives[objective]["actions"][0]
	piece.actions = [{"id": id, "name": id, "active": zone.catalog.actions[id]["active"]}]
	return piece


func test_starts_without_combos() -> void:
	assert_array(body.combos).is_empty()
	assert_array(body.combos_found).is_empty()


func test_combo_needs_both_pieces_and_ends_when_one_is_removed() -> void:
	var speed: float = body.multiplier("speed")
	_wear(LEG, _piece(LEG, "velocidad"))
	combos.refresh()
	assert_array(body.combos).is_empty()
	_wear(HEAD, _piece(HEAD, "sigilo"))
	combos.refresh()
	assert_array(body.combos).contains_exactly(["fantasma"])
	assert_float(body.multiplier("run_noise")).is_equal_approx(0.3, 0.001)
	assert_float(body.multiplier("speed")).is_greater(speed)
	body.swap(LEG, 0)
	combos.refresh()
	assert_array(body.combos).is_empty()
	assert_float(body.multiplier("run_noise")).is_equal_approx(1.0, 0.001)
	assert_array(body.combos_found).contains_exactly(["fantasma"])


func test_each_condition_needs_a_different_piece() -> void:
	_wear(ARM, _piece(ARM, "defensa"))
	combos.refresh()
	assert_array(body.combos).is_empty()
	_wear(ARM_2, _piece(ARM_2, "defensa"))
	combos.refresh()
	assert_array(body.combos).contains_exactly(["puercoespin"])
	assert_float(body.total("thorns_stun")).is_equal_approx(2.5, 0.001)


## La cobarde y la rápida no pueden ser la misma pierna, aunque una cumpla las dos cosas.
func test_assignment_tries_every_order() -> void:
	var both: BodyPiece = _piece(LEG, "velocidad")
	both.opinion = PieceOpinions.COWARD
	_wear(LEG, both)
	combos.refresh()
	assert_array(body.combos).is_empty()
	var coward: BodyPiece = BodyPiece.new(BodyPiece.Kind.LEG)
	coward.opinion = PieceOpinions.COWARD
	_wear(LEG_2, coward)
	combos.refresh()
	assert_array(body.combos).contains_exactly(["cobarde"])


func test_combo_action_can_be_used() -> void:
	_wear(ARM, _piece(ARM, "movilidad"))
	_wear(LEG, _piece(LEG, "ancla"))
	combos.refresh()
	var ids: Array = body.active_actions().map(func(action: Dictionary) -> String: return action["id"])
	assert_array(ids).contains(["c03"])
	assert_bool(zone.actions.trigger(ids.find("c03"))).is_true()


func test_boss_and_rare_pieces_make_combos() -> void:
	_wear(HEAD, RarePieces.build_piece("b05", zone.catalog))
	_wear(ARM, RarePieces.build_piece("b01", zone.catalog))
	combos.refresh()
	assert_array(body.combos).contains_exactly_in_any_order(["coleccion", "sindicato"])
	assert_float(body.total("repair_all")).is_equal_approx(0.12, 0.001)


func test_everything_soft_is_a_combo() -> void:
	for slot: int in ModularBody.Slot.values():
		body.equipped(slot as ModularBody.Slot).metallic = false
	assert_bool(combos.matches(PieceCombos.all()["blando"], ModularBody.Slot.values().map(body.equipped))).is_true()
	body.equipped(HEAD).metallic = true
	assert_bool(combos.matches(PieceCombos.all()["blando"], ModularBody.Slot.values().map(body.equipped))).is_false()


func test_every_combo_can_be_built() -> void:
	for id: String in PieceCombos.all():
		var worn: Array = []
		for need: Dictionary in PieceCombos.all()[id]["needs"]:
			var kind: int = maxi(PieceCombos.KIND_NAMES.find(need.get("kind", "leg")), 0)
			var piece: BodyPiece = BodyPiece.new(kind as BodyPiece.Kind)
			piece.opinion = need.get("opinion", "")
			piece.rare = "b01" if need.has("rare") or need.has("boss") else ""
			if need.has("objective"):
				piece.actions = [{"id": zone.catalog.objectives[need["objective"]]["actions"][0]}]
			worn.append(piece)
		if not worn.is_empty():
			assert_bool(combos.matches(PieceCombos.all()[id], worn)).override_failure_message(id).is_true()


func test_hints_prefer_combos_you_almost_have() -> void:
	body.add_spare(LEG, _piece(LEG, "ancla"))
	assert_bool(combos.give_hint()).is_true()
	assert_array(body.combos_hinted).contains_exactly(["arana"])


func test_hints_never_repeat_and_run_out() -> void:
	for index: int in PieceCombos.all().size():
		assert_bool(combos.give_hint()).is_true()
	assert_bool(combos.give_hint()).is_false()
	assert_int(body.combos_hinted.size()).is_equal(PieceCombos.all().size())


func test_what_you_know_is_saved_with_the_body() -> void:
	combos.give_hint()
	_wear(HEAD, _piece(HEAD, "vision"))
	_wear(LEG, _piece(LEG, "sigilo"))
	combos.refresh()
	var again: ModularBody = ModularBody.from_dict(JSON.parse_string(JSON.stringify(body.to_dict())))
	assert_array(again.combos_found).contains_exactly(["gato"])
	assert_array(again.combos_hinted).is_equal(body.combos_hinted)


func test_old_saves_without_combos_still_load() -> void:
	var data: Dictionary = body.to_dict()
	data.erase("combos")
	assert_object(ModularBody.from_dict(data)).is_not_null()


func test_panel_lists_found_combos_and_hints() -> void:
	combos.give_hint()
	zone.panel.open(BodyPanel.Mode.NORMAL)
	zone.panel.show_combos()
	var lines: Array = zone.panel.find_children("*", "Label", true, false).map(func(line: Label) -> String: return line.text)
	var hint: String = PieceCombos.all()[body.combos_hinted[0]]["hint"]
	assert_bool(lines.any(func(line: String) -> bool: return line.contains(hint))).is_true()
	zone.panel.close()
