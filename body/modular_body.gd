class_name ModularBody
extends RefCounted
## Reglas del cuerpo: ranuras, inventarios, desgaste, cambios y muerte.

signal piece_destroyed(slot: Slot)
signal piece_discarded(piece: BodyPiece)
signal piece_swapped(slot: Slot)
signal changed
## Una pieza acaba de romperse: trae sus efectos para las que explotan.
signal piece_burst(effects: Dictionary)
signal died

enum Slot {
	HEAD,
	ARM_MAIN_LEFT,
	ARM_MAIN_RIGHT,
	ARM_EXTRA_LEFT,
	ARM_EXTRA_RIGHT,
	LEG_LEFT,
	LEG_RIGHT,
}
enum Context { FREE, INTERACTING, PRE_FIGHT, FIGHTING }

const MAX_SPARES: int = 4
## Valores provisionales: ver docs/adr/0002-parametros-provisionales.md.
const ONE_LEG_SPEED_FACTOR: float = 0.5
## Una pierna dura unos 10 minutos andando a 180 píxeles por segundo.
const LEG_WEAR_PER_100_PX: float = 100.0 / 1080.0
## La cabeza recibe golpes con mucha menos probabilidad que una extremidad.
const HEAD_HIT_WEIGHT: int = 1
## Con cuánta resistencia vuelve una pieza con apego.
const CLINGY_DURABILITY: float = 25.0
const LIMB_HIT_WEIGHT: int = 4
## Efectos que se suman entre piezas con `total`; los demás se multiplican.
const ADDED_EFFECTS: Array[String] = [
	"dodge", "excuse", "jam_radius", "melee_per_spare", "pickup_radius", "repair_all", "thorns_stun",
]
## Hueco de teclas que se guarda para los combos, para que siempre se puedan usar.
const COMBO_KEY: int = 5

var context: Context = Context.FREE
var is_dead: bool = false
## De noche real las piezas «Jubiladas» se gastan más. Lo fija la zona.
var is_night: bool = false
## Segundos que le quedan de burbujeo por lluvia ácida. Solo es visual.
var acid_time: float = 0.0
## Aspecto de la última pieza rota, para dibujar sus restos.
var last_broken_variant: int = 0

## Combos de piezas (ADR 0072): los activos los calcula `PieceCombos`; lo demás se guarda.
var combos: Array[String] = []
var combos_found: Array[String] = []
var combos_hinted: Array[String] = []

var _combo_effects: Dictionary = {}
var _combo_actions: Array = []
var _equipped: Dictionary = {}
var _spares: Dictionary = {}


func _init() -> void:
	for slot: int in Slot.values():
		_equipped[slot] = BodyPiece.new(kind_of(slot as Slot))
		_spares[slot] = [] as Array[BodyPiece]


static func kind_of(slot: Slot) -> BodyPiece.Kind:
	if slot == Slot.HEAD:
		return BodyPiece.Kind.HEAD
	if slot == Slot.LEG_LEFT or slot == Slot.LEG_RIGHT:
		return BodyPiece.Kind.LEG
	return BodyPiece.Kind.ARM


func equipped(slot: Slot) -> BodyPiece:
	return _equipped[slot]


func spares(slot: Slot) -> Array[BodyPiece]:
	return _spares[slot]


func add_spare(slot: Slot, piece: BodyPiece) -> bool:
	if piece.kind != kind_of(slot) or spares(slot).size() >= MAX_SPARES:
		return false
	spares(slot).append(piece)
	changed.emit()
	return true


## Arregla en parte la pieza puesta más gastada. Falso si están todas nuevas.
func repair_worst(amount: float) -> bool:
	var worst: BodyPiece = null
	for slot: int in Slot.values():
		var piece: BodyPiece = equipped(slot as Slot)
		if piece != null and (worst == null or piece.durability < worst.durability):
			worst = piece
	if worst == null or worst.durability >= BodyPiece.MAX_DURABILITY:
		return false
	worst.durability = minf(worst.durability + amount, BodyPiece.MAX_DURABILITY)
	changed.emit()
	return true


func discard_spare(slot: Slot, index: int) -> void:
	var piece: BodyPiece = spares(slot)[index]
	spares(slot).remove_at(index)
	piece_discarded.emit(piece)
	changed.emit()


## Libre sin interacción; antes de pelear, libre; en plena pelea, solo si la pieza se destruyó.
func can_swap(slot: Slot) -> bool:
	if is_dead:
		return false
	match context:
		Context.INTERACTING:
			return false
		Context.FIGHTING:
			return equipped(slot) == null
		_:
			return true


func swap(slot: Slot, spare_index: int) -> bool:
	if not can_swap(slot) or spare_index < 0 or spare_index >= spares(slot).size():
		return false
	var incoming: BodyPiece = spares(slot)[spare_index]
	var outgoing: BodyPiece = equipped(slot)
	if outgoing == null:
		spares(slot).remove_at(spare_index)
	else:
		spares(slot)[spare_index] = outgoing
	_equipped[slot] = incoming
	piece_swapped.emit(slot)
	changed.emit()
	return true


func damage(slot: Slot, amount: float) -> void:
	var piece: BodyPiece = equipped(slot)
	if piece != null:
		_reduce(slot, amount * float(piece.effects.get("damage_taken", 1.0)))


func wear_piece(slot: Slot, amount: float) -> void:
	var piece: BodyPiece = equipped(slot)
	if piece != null:
		var night: float = float(piece.effects.get("night_off", 1.0)) if is_night else 1.0
		_reduce(slot, amount * float(piece.effects.get("wear", 1.0)) * night)


func set_combos(ids: Array[String], effects: Dictionary, actions: Array) -> void:
	combos = ids
	_combo_effects = effects
	_combo_actions = actions
	changed.emit()


## Multiplica un efecto de todas las piezas puestas.
func multiplier(key: String) -> float:
	var result: float = float(_combo_effects.get(key, 1.0))
	for piece: BodyPiece in _worn_pieces():
		result *= float(piece.effects.get(key, 1.0))
	return result


## Suma un efecto de todas las piezas puestas.
func total(key: String) -> float:
	var result: float = float(_combo_effects.get(key, 0.0))
	for piece: BodyPiece in _worn_pieces():
		result += float(piece.effects.get(key, 0.0))
	return result


func has_action(action_id: String) -> bool:
	for piece: BodyPiece in _worn_pieces():
		if piece.has_action(action_id):
			return true
	return false


## Lista de { id, name, slot } de las acciones que se activan con tecla.
func active_actions() -> Array:
	var result: Array = []
	for slot: int in Slot.values():
		var piece: BodyPiece = equipped(slot as Slot)
		if piece != null:
			for action: Dictionary in piece.actions:
				if action["active"]:
					result.append({"id": action["id"], "name": action["name"], "slot": slot})
	for action: Dictionary in _combo_actions:
		var from: Slot = Slot.HEAD if equipped(Slot.HEAD) != null else Slot.LEG_LEFT
		result.insert(mini(result.size(), COMBO_KEY), {"id": action["id"], "name": action["name"], "slot": from})
	return result


func tick(delta: float) -> void:
	var shared_repair: float = total("repair_all")
	acid_time = maxf(acid_time - delta, 0.0)
	for piece: BodyPiece in _worn_pieces():
		var repair: float = float(piece.effects.get("self_repair", 0.0)) + shared_repair
		if repair > 0.0:
			piece.durability = minf(piece.durability + repair * delta, BodyPiece.MAX_DURABILITY)


func has_worried_piece() -> bool:
	for piece: BodyPiece in _worn_pieces():
		if piece.effects.has("worry_noise") and piece.durability < 50.0:
			return true
	return false


func can_stow_in(slots: Array[Slot]) -> bool:
	for slot: Slot in slots:
		if spares(slot).size() < MAX_SPARES:
			return true
	return false


func has_room(slot: Slot) -> bool:
	return equipped(slot) == null or spares(slot).size() < MAX_SPARES


## Se queda la pieza en la primera ranura de su tipo con sitio. Devuelve si le cabía.
func keep(piece: BodyPiece) -> bool:
	for slot: int in Slot.values():
		if kind_of(slot as Slot) == piece.kind and has_room(slot as Slot):
			return receive(slot as Slot, piece)
	return false


## Pone la pieza si la ranura está vacía; si no, la guarda como repuesto.
func receive(slot: Slot, piece: BodyPiece) -> bool:
	if piece.kind != kind_of(slot):
		return false
	if equipped(slot) == null:
		_equipped[slot] = piece
		changed.emit()
		return true
	return add_spare(slot, piece)


func damage_random(amount: float, rng: RandomNumberGenerator) -> void:
	var candidates: Array[int] = []
	for slot: int in Slot.values():
		if equipped(slot as Slot) != null:
			var weight: int = HEAD_HIT_WEIGHT if slot == Slot.HEAD else LIMB_HIT_WEIGHT
			if slot == Slot.HEAD and total("head_guard") > 0.0 and equipped_count() > 1:
				weight = 0
			for count: int in range(weight):
				candidates.append(slot)
	if not candidates.is_empty():
		damage(candidates[rng.randi_range(0, candidates.size() - 1)] as Slot, amount)


func wear_legs(distance: float) -> void:
	var amount: float = distance / 100.0 * LEG_WEAR_PER_100_PX
	wear_piece(Slot.LEG_LEFT, amount)
	wear_piece(Slot.LEG_RIGHT, amount)


func arm_count() -> int:
	var arms: int = 0
	for slot: int in Slot.values():
		if kind_of(slot as Slot) == BodyPiece.Kind.ARM and equipped(slot as Slot) != null:
			arms += 1
	return arms


func leg_count() -> int:
	var legs: int = 0
	for slot: Slot in [Slot.LEG_LEFT, Slot.LEG_RIGHT]:
		if equipped(slot) != null:
			legs += 1
	return legs


## Si se cierra la selección sin elegir cabeza, se pone la primera de repuesto.
func ensure_head() -> void:
	if equipped(Slot.HEAD) == null and not spares(Slot.HEAD).is_empty():
		_equipped[Slot.HEAD] = spares(Slot.HEAD).pop_front()
		changed.emit()


func spare_count() -> int:
	var count: int = 0
	for slot: int in Slot.values():
		count += spares(slot as Slot).size()
	return count


func equipped_count() -> int:
	return _worn_pieces().size()


func speed_factor() -> float:
	var legs: int = leg_count()
	if legs == 2:
		return 1.0
	return minf(ONE_LEG_SPEED_FACTOR * multiplier("one_leg"), 1.0) if legs == 1 else 0.0


func to_dict() -> Dictionary:
	var result: Dictionary = {}
	for slot: int in Slot.values():
		var piece: BodyPiece = _equipped[slot]
		var spare_data: Array = []
		for spare: BodyPiece in _spares[slot]:
			spare_data.append(spare.to_dict())
		result[str(slot)] = {
			"equipped": piece.to_dict() if piece != null else null,
			"spares": spare_data,
		}
	result["combos"] = {"found": combos_found, "hinted": combos_hinted}
	return result


## Devuelve null si los datos no son válidos.
static func from_dict(data: Variant) -> ModularBody:
	if not data is Dictionary:
		return null
	var values: Dictionary = data
	var body: ModularBody = ModularBody.new()
	for slot: int in Slot.values():
		var key: String = str(slot)
		if not values.has(key) or not values[key] is Dictionary:
			return null
		var entry: Dictionary = values[key]
		if not entry.get("spares") is Array or not entry.has("equipped"):
			return null
		var piece: BodyPiece = null
		if entry["equipped"] != null:
			piece = BodyPiece.from_dict(entry["equipped"])
			if piece == null or piece.kind != kind_of(slot as Slot):
				return null
		body._equipped[slot] = piece
		for spare_data: Variant in entry["spares"]:
			var spare: BodyPiece = BodyPiece.from_dict(spare_data)
			if spare == null or not body.add_spare(slot as Slot, spare):
				return null
	if values.get("combos") is Dictionary:
		body.combos_found.assign(values["combos"].get("found", []))
		body.combos_hinted.assign(values["combos"].get("hinted", []))
	return body


func _worn_pieces() -> Array[BodyPiece]:
	var result: Array[BodyPiece] = []
	for slot: int in Slot.values():
		if _equipped[slot] != null:
			result.append(_equipped[slot])
	return result


func _reduce(slot: Slot, amount: float) -> void:
	var piece: BodyPiece = equipped(slot)
	if piece == null or is_dead:
		return
	piece.durability = maxf(piece.durability - amount, 0.0)
	if piece.durability <= 0.0:
		_destroy(slot)
	changed.emit()


func _destroy(slot: Slot) -> void:
	var broken: BodyPiece = _equipped[slot]
	_equipped[slot] = null
	last_broken_variant = broken.visual_variant
	piece_burst.emit(broken.effects)
	if broken.effects.has("clingy") and spares(slot).size() < MAX_SPARES:
		broken.effects.erase("clingy")
		broken.durability = CLINGY_DURABILITY
		spares(slot).append(broken)
	var no_legs: bool = equipped(Slot.LEG_LEFT) == null and equipped(Slot.LEG_RIGHT) == null
	var no_head: bool = slot == Slot.HEAD and spares(Slot.HEAD).is_empty()
	if no_head or no_legs:
		is_dead = true
		died.emit()
		return
	piece_destroyed.emit(slot)
