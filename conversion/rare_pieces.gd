class_name RarePieces
extends Node
## Piezas raras: seis únicas escondidas por el mapa, en una zona distinta cada partida (ADR 0069).
##
## El reparto sale siempre igual de la semilla de la partida, así que no se guarda. Que ya se
## haya recogido una lo recuerda la zona, como con cualquier otro objeto.

const DATA_PATH: String = "res://data/conversion/rare_pieces.json"
const ITEM_PREFIX: String = "rara_"
const LEVEL: int = 5
## La primera ciudad queda fuera: apenas le sobran sitios y así hay que salir a buscarlas.
const EXCLUDED: String = "despliegue_cero"
const HINT_DELAY: float = 9.0
const FULL_RANGE: float = 90.0
const FULL_NOTICE_WAIT: float = 8.0
const KINDS: Dictionary = {
	"head": BodyPiece.Kind.HEAD, "arm": BodyPiece.Kind.ARM, "leg": BodyPiece.Kind.LEG,
}
const SLOTS: Dictionary = {
	"head": [ModularBody.Slot.HEAD],
	"arm": [
		ModularBody.Slot.ARM_MAIN_LEFT, ModularBody.Slot.ARM_MAIN_RIGHT,
		ModularBody.Slot.ARM_EXTRA_LEFT, ModularBody.Slot.ARM_EXTRA_RIGHT,
	],
	"leg": [ModularBody.Slot.LEG_LEFT, ModularBody.Slot.LEG_RIGHT],
}

var level: ZoneBase
## La que hay en esta zona, o vacío.
var piece_id: String = ""

var _hint_left: float = HINT_DELAY
var _full_left: float = 0.0


static func load_all() -> Dictionary:
	return DataFile.load_dictionary(DATA_PATH)


## Id de zona -> id de pieza. Solo participan las zonas que mueven sus objetos entre partidas.
static func assignment(registry: ZoneRegistry, seed_value: int) -> Dictionary:
	var zones: Array = registry.ids().filter(
		func(id: String) -> bool: return id != EXCLUDED and not _free_spots(registry.zone(id), {}).is_empty()
	)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash("raras_%d" % seed_value)
	var result: Dictionary = {}
	var pieces: Dictionary = load_all()
	for id: String in pieces:
		if zones.is_empty():
			break
		if pieces[id].has("boss"):
			continue
		result[zones.pop_at(rng.randi_range(0, zones.size() - 1))] = id
	return result


static func is_boss(id: String) -> bool:
	return load_all().has(id) and load_all()[id].has("boss")


## La pieza única que deja el jefe de esa raza (ADR 0071).
static func boss_piece(race: String) -> String:
	var pieces: Dictionary = load_all()
	for id: String in pieces:
		if pieces[id].get("boss", "") == race:
			return id
	return ""


static func build_piece(id: String, catalog: ConversionCatalog) -> BodyPiece:
	var data: Dictionary = load_all()[id]
	var piece: BodyPiece = BodyPiece.new(KINDS[data["kind"]])
	piece.rare = id
	piece.level = LEVEL
	piece.label = data["name"]
	piece.description = data["desc"]
	piece.metallic = data["metal"]
	piece.effects = (data["effects"] as Dictionary).duplicate()
	var action: Dictionary = catalog.actions[id]
	piece.actions = [{"id": id, "name": action["name"], "active": action["active"]}]
	piece.pick_visual_variant(piece.label)
	return piece


## Pone en la zona la suya, antes de aplicar lo guardado. Sin gestor no hay reparto.
func build() -> void:
	var manager: ZoneManager = level.zone_manager
	if manager == null:
		return
	piece_id = assignment(manager.registry, manager.layout_seed).get(level.definition.id, "")
	if piece_id.is_empty():
		return
	var spots: Array = _free_spots(level.definition, level.layout)
	if spots.is_empty():
		spots = _free_spots(level.definition, {})
	var at: Array = spots[posmod(hash("sitio_%s_%d" % [piece_id, manager.layout_seed]), spots.size())]
	level.add_rare_item(ITEM_PREFIX + piece_id, Vector2(float(at[0]), float(at[1])), slots_of(piece_id))


static func slots_of(id: String) -> Array[ModularBody.Slot]:
	var result: Array[ModularBody.Slot] = []
	result.assign(SLOTS[load_all()[id]["kind"]])
	return result


func item() -> Interactable:
	return level.items.get(ITEM_PREFIX + piece_id)


func collect(found: Interactable) -> void:
	var piece: BodyPiece = build_piece(found.item_id.trim_prefix(ITEM_PREFIX), level.catalog)
	for slot: ModularBody.Slot in found.pickup_slots():
		if level.player.body.has_room(slot) and level.player.body.receive(slot, piece):
			level.player.set_action("celebrar")
			level.show_notice("Pieza rara: %s. Pulsa C para ponértela." % piece.label)
			return


func _physics_process(delta: float) -> void:
	if piece_id.is_empty():
		_hint_neighbour(delta)
		return
	var found: Interactable = item()
	if found == null or found.used:
		return
	if _hint_left > 0.0:
		_hint_left -= delta
		if _hint_left <= 0.0:
			level.ai.say_custom("Por aquí cerca %s. Eso es una pieza rara." % load_all()[piece_id]["hint"])
	_warn_if_full(found, delta)


## Pista de la vecina que tenga una, para dar motivos de explorar.
func _hint_neighbour(delta: float) -> void:
	if _hint_left <= 0.0 or level.zone_manager == null:
		return
	_hint_left -= delta
	if _hint_left > 0.0:
		return
	var manager: ZoneManager = level.zone_manager
	var placed: Dictionary = assignment(manager.registry, manager.layout_seed)
	for corridor: Dictionary in level.zone_definition().corridors():
		var id: String = placed.get(corridor["to"], "")
		if not id.is_empty() and not manager.has_used(corridor["to"], ITEM_PREFIX + id):
			var zone_name: String = manager.definition_of(corridor["to"]).display_name
			level.ai.say_custom("Dicen que en %s %s." % [zone_name, load_all()[id]["hint"]])
			return


func _warn_if_full(found: Interactable, delta: float) -> void:
	_full_left = maxf(_full_left - delta, 0.0)
	if _full_left > 0.0 or level.player.body.can_stow_in(found.pickup_slots()):
		return
	if level.player.global_position.distance_to(found.global_position) <= FULL_RANGE:
		_full_left = FULL_NOTICE_WAIT
		level.show_notice("Es una pieza rara y no te cabe. Tira un repuesto con C.")


## Puntos accesibles de la zona que el reparto de esta partida ha dejado libres.
static func _free_spots(zone: ZoneDefinition, layout: Dictionary) -> Array:
	var spots: Array = (zone.data.get("variation", {}) as Dictionary).get("spots", []).duplicate()
	for group: String in ["npcs", "evidence", "points", "routes"]:
		for taken: Variant in (layout.get(group, {}) as Dictionary).values():
			spots.erase(taken)
	return spots
