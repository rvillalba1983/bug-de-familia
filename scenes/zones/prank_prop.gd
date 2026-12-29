class_name PrankProp
extends Node2D
## Dibujo de un cartel cambiable, de un tendedero (ADR 0073), de un «se busca» (ADR 0074),
## de una despedida (ADR 0075), de un quiosco (ADR 0078) o de un altar (ADR 0081).
## Las imágenes salen de `tools/art/objetos_gen.py`; aquí se añaden la letra y tu pieza.

enum Kind { SIGN, CLOTHES, WANTED, REMAINS, GRAVE, STASH, KIOSK, ALTAR }

const ART: Dictionary = {
	Kind.SIGN: "cartel_broma", Kind.CLOTHES: "tendedero", Kind.WANTED: "cartel_busca", Kind.GRAVE: "lapida",
	Kind.STASH: "alijo", Kind.KIOSK: "quiosco", Kind.ALTAR: "altar",
}
const EMPTY_LINE: String = "tendedero_vacio"
## Letra de los carteles: texto, centro y cuerpo.
const LETTERS: Dictionary = {
	Kind.WANTED: ["SE BUSCA", Vector2(0.0, -52.0), 7],
	Kind.KIOSK: ["BULO", Vector2(-1.0, -67.0), 9],
}
const LETTER_WIDTH: float = 60.0
## Los letreros se escriben grandes y se encogen, para que no salgan borrosos.
const LETTER_ZOOM: float = 4.0
## Base y tamaño de la pieza sobre el pedestal.
const ALTAR_TOP: Vector2 = Vector2(-1.0, -24.0)
const ALTAR_PIECE: float = 0.5

var kind: Kind = Kind.SIGN
## Qué pieza se ve en los restos y en el altar.
var piece_kind: BodyPiece.Kind = BodyPiece.Kind.ARM
var piece_variant: int = 0
var faded: bool = false:
	set(value):
		faded = value
		queue_redraw()


func show_piece(kind_of_piece: BodyPiece.Kind, variant: int) -> void:
	piece_kind = kind_of_piece
	piece_variant = variant
	queue_redraw()


## Lo que ocupa, para la tercera persona.
func drawn_size() -> Vector2:
	return Vector2(60.0, LoosePiece.GROUND_HEIGHT) if kind == Kind.REMAINS else PropArt.size_of([ART[kind]])


func _draw() -> void:
	if kind == Kind.REMAINS:
		## Tu pieza rota, tal como la llevabas.
		LoosePiece.draw_fallen(self, piece_kind, piece_variant)
		return
	PropArt.draw_entry(self, [EMPTY_LINE if kind == Kind.CLOTHES and faded else ART[kind]])
	if LETTERS.has(kind):
		_draw_letters(LETTERS[kind])
	if kind == Kind.ALTAR:
		draw_set_transform(ALTAR_TOP, 0.0, Vector2.ONE * ALTAR_PIECE)
		LoosePiece.draw_upright(self, piece_kind, piece_variant, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)


func _draw_letters(letters: Array) -> void:
	var size: int = int(letters[2] * LETTER_ZOOM)
	draw_set_transform(letters[1], 0.0, Vector2.ONE / LETTER_ZOOM)
	draw_string(
		UiStyle.FONT_LOUD, Vector2(-LETTER_WIDTH * 0.5 * LETTER_ZOOM, size * 0.36), letters[0],
		HORIZONTAL_ALIGNMENT_CENTER, LETTER_WIDTH * LETTER_ZOOM, size, Palette.INK
	)
	draw_set_transform(Vector2.ZERO)
