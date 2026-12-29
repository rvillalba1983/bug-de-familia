class_name ZoneReunion
extends Node
## Convoca la reunión de progenitores cuando ya hay bastante que reprochar (ADR 0075).

## Valores provisionales, a ajustar al probar.
const FIRST_AT: int = 15
const EVERY: int = 40
const FIRST_WAIT: float = 60.0
const CHECK_INTERVAL: float = 5.0
const REPAIR: float = 40.0
const SULK_TIME: float = 60.0

## Las pruebas y las capturas la apagan para que nadie se presente.
static var auto_call: bool = true

var level: ZoneBase
var deeds: Deeds
var screen: ReunionScreen

## Azar propio, para no alterar la semilla de la partida.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _left: float = FIRST_WAIT


func _ready() -> void:
	_rng.randomize()


func _physics_process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	_left = CHECK_INTERVAL
	if auto_call and screen == null and is_due() and level.zone_fame.is_calm():
		open()


func is_due() -> bool:
	var meetings: int = deeds.count(Deeds.REUNION)
	return deeds.total() - meetings >= FIRST_AT + EVERY * meetings


func open() -> void:
	screen = ReunionScreen.new()
	level.add_child(screen)
	level.pause.begin_modal()
	screen.finished.connect(_on_finished)
	screen.open(FamilyGrades.new(deeds), _rng)


func _on_finished(ending: String) -> void:
	var best: String = screen.grades.speakers(1, _rng)[0]
	screen.queue_free()
	screen = null
	level.pause.end_modal()
	deeds.note(Deeds.REUNION, level.zone_definition().id, "", ending)
	match ending:
		FamilyGrades.PROUD:
			_give_heirloom(best)
		FamilyGrades.ADVICE:
			level.player.body.repair_worst(REPAIR)
			level.ai.say_custom(tr("REUNION_ADVICE"))
		FamilyGrades.SHAME:
			var team: Array = level.ai.team.active
			if not team.is_empty():
				level.ai.team.muted[team[_rng.randi_range(0, team.size() - 1)]] = SULK_TIME
	level.autosave()


## Una pieza de la familia, con el material y la manía de quien la da.
func _give_heirloom(progenitor: String) -> void:
	var family: Dictionary = ProgenitorCatalog.entry(progenitor)
	var objectives: Array = level.catalog.objectives.keys()
	for slot: int in ModularBody.Slot.values():
		if level.player.body.has_room(slot as ModularBody.Slot):
			var piece: BodyPiece = PieceForge.forge(
				level.catalog, str(family["material"]), str(objectives[_rng.randi_range(0, objectives.size() - 1)]),
				ModularBody.kind_of(slot as ModularBody.Slot), 1.0, _rng, str(family["fixed_property"])
			)
			level.player.body.receive(slot as ModularBody.Slot, piece)
			return
	level.player.body.repair_worst(REPAIR)
