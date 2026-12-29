class_name Interactable
extends Node2D
## Objeto con el que el jugador interactúa con la tecla E.

signal activated(item: Interactable)

const GROUP: StringName = &"interactable"
## Solo lo que se recoge al pasar: el jugador lo mira en cada fotograma.
const PICKUP_GROUP: StringName = &"interactable_pickup"
const RANGE: float = 100.0
const RUBBLE_ART: Array = ["caja_rota"]

enum Kind { CRATE, TERMINAL, PICKUP_LEG, PICKUP_ARM, NPC, EVIDENCE, PICKUP_RARE }

const LABELS: Dictionary = {
	Kind.CRATE: "ITEM_CRATE",
	Kind.TERMINAL: "ITEM_TERMINAL",
	Kind.PICKUP_LEG: "ITEM_PICKUP_LEG",
	Kind.PICKUP_ARM: "ITEM_PICKUP_ARM",
	Kind.NPC: "",
	Kind.EVIDENCE: "",
	Kind.PICKUP_RARE: "",
}
const COLORS: Dictionary = {
	Kind.CRATE: Color("#b98a4e"),
	Kind.TERMINAL: Color("#35e0ff"),
	Kind.PICKUP_LEG: Color("#7fe07f"),
	Kind.PICKUP_ARM: Color("#7fe07f"),
	Kind.NPC: Color("#b08ad0"),
	Kind.EVIDENCE: Color("#e8d070"),
	Kind.PICKUP_RARE: Color("#ffe14a"),
}

var kind: Kind = Kind.CRATE
## Ranuras de una pieza rara, que depende de cuál sea (ADR 0069).
var rare_slots: Array[ModularBody.Slot] = []
## Aspecto de la pieza abandonada: el mismo en el suelo que al ponértela (ADR 0085).
var piece_variant: int = 0
var item_id: String = ""
var used: bool = false
var custom_label: String = ""
var custom_color: Color = Color.TRANSPARENT
var reusable: bool = false
## Si existe, se dibuja en lugar del de `PropArt`, a su tamaño natural.
var art: Texture2D:
	set(value):
		art = value
		art_size = PropArt.natural_size(art)
var art_size: Vector2 = Vector2.ZERO
## Dibujo declarado en los datos: [archivo], o [archivo, ancho, alto, copias] si es un personaje.
## Vacío: el de `PropArt`.
var art_entry: Array = []
## Para personajes que ya se dibujan solos.
var body_hidden: bool = false
## Alto de ese personaje, si no es hijo suyo (Don Ramón).
var body_height: float = 0.0
## Ya no se puede usar, pero se sigue viendo: por ejemplo, un grupo que se marcha andando.
var drawn_when_used: bool = false


func setup(new_id: String, new_kind: Kind, at: Vector2) -> void:
	item_id = new_id
	kind = new_kind
	position = at
	add_to_group(GROUP)
	if is_pickup():
		add_to_group(PICKUP_GROUP)
	if is_loose_piece():
		piece_variant = LoosePiece.variant_for(piece_kind(), "%s_%s" % [new_id, at])


func _draw() -> void:
	if body_hidden:
		return
	if is_rubble():
		PropArt.draw_entry(self, RUBBLE_ART)
		return
	if used and kind != Kind.TERMINAL and not drawn_when_used:
		return
	if is_loose_piece():
		LoosePiece.draw_fallen(self, piece_kind(), piece_variant)
	elif art != null:
		draw_texture_rect(art, Rect2(Vector2(-art_size.x * 0.5, -art_size.y), art_size), false)
	else:
		PropArt.draw_entry(self, _art_entry())


## Una caja rota deja restos, que se siguen pudiendo convertir.
func is_rubble() -> bool:
	return used and kind == Kind.CRATE


## Altura del dibujo, para colocar encima el aviso de la tecla.
func art_height() -> float:
	if body_hidden:
		## Quien es más alto que la media sube el aviso: no le tapa la cara.
		var owner_guard: Guard = get_parent() as Guard
		var tall: float = owner_guard.visual.art_height() if owner_guard != null else body_height
		return maxf(GuardVisual.ART_HEIGHT * CharacterScale.value, tall)
	if is_loose_piece():
		return LoosePiece.GROUND_HEIGHT
	if art != null:
		return art_size.y
	return PropArt.size_of(_art_entry()).y


## Lo que ocupa el dibujo. Infinito si lo dibuja otro y no se sabe.
func drawn_size() -> Vector2:
	if body_hidden:
		var prop: PrankProp = get_node_or_null("Dibujo") as PrankProp
		return prop.drawn_size() if prop != null else Vector2.INF
	if is_loose_piece():
		return Vector2(60.0, LoosePiece.GROUND_HEIGHT)
	if art != null:
		return art_size
	var entry: Array = _art_entry()
	return PropArt.size_of(entry) * Vector2(float(entry[3]) if entry.size() > 3 else 1.0, 1.0)


func _art_entry() -> Array:
	return PropArt.entry_for(item_id, kind) if art_entry.is_empty() else art_entry


## Ranuras donde puede guardarse este objeto; vacío si no se recoge.
func pickup_slots() -> Array[ModularBody.Slot]:
	match kind:
		Kind.PICKUP_LEG:
			return [ModularBody.Slot.LEG_LEFT, ModularBody.Slot.LEG_RIGHT]
		Kind.PICKUP_ARM:
			return [ModularBody.Slot.ARM_MAIN_LEFT, ModularBody.Slot.ARM_MAIN_RIGHT]
		Kind.PICKUP_RARE:
			return rare_slots
	return []


func is_pickup() -> bool:
	return not pickup_slots().is_empty()


## Pierna o brazo corrientes, que se dibujan con las formas del protagonista.
func is_loose_piece() -> bool:
	return kind == Kind.PICKUP_LEG or kind == Kind.PICKUP_ARM


func piece_kind() -> BodyPiece.Kind:
	return ModularBody.kind_of(pickup_slots()[0])


func activate() -> void:
	if used:
		return
	if not reusable:
		mark_used()
	activated.emit(self)


func mark_used() -> void:
	used = true
	queue_redraw()
