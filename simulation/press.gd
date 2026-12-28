class_name Press
extends RefCounted
## «El Bulo Diario» (ADR 0078): convierte las hazañas en noticias exageradas y mal contadas.

const DATA_PATH: String = "res://data/world/press.json"
const GOOD: String = "bueno"
const BAD: String = "malo"
const ODD: String = "raro"

## Valores provisionales, a ajustar al probar.
const MIN_NEWS: int = 2
const PAGES: int = 3
const LIE_MIN: int = 3
const LIE_MAX: int = 12

var number: int = 0
## Noticias de la última edición: {title, text}. La primera es la portada.
var pages: Array = []
var tone: String = ODD
## Ya se ha protestado por esta edición.
var disputed: bool = false
## Hazañas que ya se han contado.
var told: int = 0
## Nombre visible de una zona a partir de su id.
var place_name: Callable = Callable()
var data: Dictionary = DataFile.load_dictionary(DATA_PATH)


func has_news(deeds: Deeds) -> bool:
	return deeds.total() - told >= MIN_NEWS


## La portada es para lo más gordo: primero lo malo, que vende más.
func publish(deeds: Deeds, rng: RandomNumberGenerator) -> void:
	var fresh: Array = deeds.log.slice(maxi(deeds.log.size() - (deeds.total() - told), 0))
	told = deeds.total()
	number += 1
	disputed = false
	pages.clear()
	var kinds: Dictionary = {}
	for deed: Dictionary in fresh:
		if data["articles"].has(deed["kind"]):
			kinds[deed["kind"]] = deed
	var order: Array = kinds.values()
	var rank: Dictionary = {BAD: 0, GOOD: 1, ODD: 2}
	order.sort_custom(func(one: Dictionary, two: Dictionary) -> bool:
		return rank[data["articles"][one["kind"]]["tone"]] < rank[data["articles"][two["kind"]]["tone"]]
	)
	tone = ODD if order.is_empty() else str(data["articles"][order[0]["kind"]]["tone"])
	for deed: Dictionary in order.slice(0, PAGES):
		var texts: Array = data["articles"][deed["kind"]]["texts"]
		pages.append(_page(texts[rng.randi_range(0, texts.size() - 1)], deed["zone"], rng))
	if pages.is_empty():
		pages.append(_page(data["empty"], "", rng))
	var filler: Array = data["filler"].duplicate()
	while pages.size() < PAGES:
		pages.append(_page(filler.pop_at(rng.randi_range(0, filler.size() - 1)), "", rng))


## Protestar sale bien o fatal, pero solo se puede una vez por edición.
func dispute(luck: bool, rng: RandomNumberGenerator) -> void:
	disputed = true
	tone = GOOD if luck else BAD
	pages[0] = _page(data["fixed" if luck else "worse"], "", rng)


func _page(text: Array, zone: String, rng: RandomNumberGenerator) -> Dictionary:
	var place: String = str(place_name.call(zone)) if place_name.is_valid() and not zone.is_empty() else zone
	var values: Dictionary = {"n": rng.randi_range(LIE_MIN, LIE_MAX) * 10 + rng.randi_range(1, 9), "zona": place.to_upper()}
	return {"title": str(text[0]).format(values), "text": str(text[1]).format(values)}


func to_dict() -> Dictionary:
	return {"number": number, "pages": pages, "tone": tone, "disputed": disputed, "told": told}


func restore(saved: Dictionary) -> void:
	number = int(saved.get("number", 0))
	pages = saved.get("pages", [])
	tone = str(saved.get("tone", ODD))
	disputed = bool(saved.get("disputed", false))
	told = int(saved.get("told", 0))
