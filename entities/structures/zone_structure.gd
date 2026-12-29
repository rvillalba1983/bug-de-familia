class_name ZoneStructure
extends Node2D
## Una estructura que cierra el paso y cuenta algo de su zona (ADR 0108). La huella sale de
## `shape_blocks` y el choque lo pone la zona. Su origen es el borde de abajo, para el orden Y.

## Zona → quién sabe construir lo suyo. El método se llama `_` + id de la zona.
const MAKERS: Dictionary = {
	"antecamara": "room", "archivo": "room", "camara": "room", "el_enchufe": "room",
	"instalacion": "room", "lonja": "room", "taller": "room",
	"asamblea": "land", "atajo": "land", "camino": "land", "canon": "land",
	"cementerio": "land", "colmena": "land", "cumbre": "land", "paso": "land",
	"sendero": "land", "valle": "land",
	"desguace": "town", "encrucijada": "town", "gran_cruce": "town", "gran_mercado": "town",
	"poligono": "town", "ultima_ruta": "town",
}
## Provisional: altura en tercera persona por cada unidad dibujada en 2D.
const RISE: float = 2.1
const RISE_BY_ZONE: Dictionary = {
	"gran_mercado": 1.7, "antecamara": 1.6, "asamblea": 1.6, "instalacion": 1.7, "lonja": 1.7,
	"taller": 1.7, "cementerio": 1.7, "desguace": 1.8, "ultima_ruta": 1.9,
	"canon": 2.8, "camino": 2.4, "cumbre": 2.2, "paso": 2.3,
}
## Sombra larga que echa cada estructura, como la de un muro algo más alto.
const SHADOW_HEIGHT: float = 58.0

var footprint: Rect2
var zone_id: String = ""
var model: SolidModel


func setup(area: Rect2, zone: String, order: int) -> void:
	footprint = area
	zone_id = zone
	position = Vector2(area.position.x, area.end.y)
	model = _maker().build(StringName(zone), area, order)
	var drawing: MeshInstance2D = MeshInstance2D.new()
	drawing.mesh = model.build_2d()
	drawing.position.y = -area.size.y
	add_child(drawing)


func _maker() -> StructureKit:
	match MAKERS.get(zone_id, ""):
		"room":
			return RoomStructures.new()
		"land":
			return LandStructures.new()
		"town":
			return TownStructures.new()
	push_error("ZoneStructure: %s no tiene estructuras propias" % zone_id)
	return LandStructures.new()


func rise() -> float:
	return RISE_BY_ZONE.get(zone_id, RISE)


## Halos de noche en coordenadas de la zona.
func night_lights() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for light: Dictionary in model.lights:
		var placed: Dictionary = light.duplicate()
		placed["at"] = footprint.position + light["at"]
		result.append(placed)
	return result
