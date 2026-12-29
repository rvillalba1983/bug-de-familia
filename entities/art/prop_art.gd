class_name PropArt
extends RefCounted
## Qué dibujo lleva cada objeto de la zona: [archivo, ancho, alto y, opcional, copias].

const FOLDER: String = "res://art/shared/props/"
const CHARACTER_ART: Array[String] = [
	"res://art/shared/jubilado_hierro.svg", "res://art/shared/mohocrata.svg", "res://art/shared/plegado.svg",
	"res://art/shared/eco.svg", "res://art/shared/grux.svg", "res://art/shared/manada.svg",
]
## Píxeles del dibujo por unidad del mundo: el tamaño de cada objeto sale de su propio archivo
## (`DENSIDAD` en `tools/art/objetos_gen.py`), así que no se repite en el código ni en los datos.
const DENSITY: float = 3.0
## Lo que no se llama igual que su dibujo. Los personajes y la mina llevan además su tamaño.
const BY_ID: Dictionary = {
	"paca": ["res://art/shared/jubilado_hierro.svg", 77.0, 77.0],
	"eusebio": ["res://art/shared/jubilado_hierro.svg", 77.0, 77.0],
	"seta": ["res://art/shared/mohocrata.svg", 77.0, 77.0],
	"anselmo": ["res://art/shared/mohocrata.svg", 77.0, 77.0],
	"cuadrilla_moho": ["res://art/shared/mohocrata.svg", 77.0, 77.0, 3],
	"patrulla_jub": ["res://art/shared/jubilado_hierro.svg", 77.0, 77.0, 3],
	"mina_suelta": ["res://art/shared/mina_petanca.svg", 28.0, 28.0],
	"muro_agrietado": ["grieta"],
	"e_sombrero": ["sombrero"],
	"e_acta": ["acta"],
	"e_aceite": ["aceite"],
	"e_manolo": ["robot_apagado"],
	"e_placa": ["placa"],
	"e_etiqueta": ["etiqueta"],
	"e_soldadura_1": ["soldadura"],
	"e_soldadura_2": ["soldadura"],
}
const BY_KIND: Dictionary = {
	Interactable.Kind.CRATE: ["caja"],
	Interactable.Kind.TERMINAL: ["terminal"],
	Interactable.Kind.EVIDENCE: ["objeto_perdido"],
	Interactable.Kind.NPC: ["objeto_perdido"],
}
const COPY_OFFSET: Vector2 = Vector2(46.0, 16.0)

static var _cache: Dictionary = {}


static func texture(name_or_path: String) -> Texture2D:
	var path: String = _path_of(name_or_path)
	if not ResourceLoader.exists(path):
		push_error("PropArt: falta el dibujo «%s»" % name_or_path)
		path = FOLDER + "objeto_perdido.svg"
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]


static func _path_of(name_or_path: String) -> String:
	return name_or_path if name_or_path.begins_with("res://") else "%s%s.svg" % [FOLDER, name_or_path]


static func entry_for(item_id: String, kind: Interactable.Kind) -> Array:
	if item_id.begins_with("rastro_"):
		return ["restos_fiesta"]
	if BY_ID.has(item_id):
		return BY_ID[item_id]
	return [item_id] if ResourceLoader.exists(_path_of(item_id)) else BY_KIND[kind]


## Los personajes con nombre se dibujan al mismo tamaño que los demás.
static func scale_of(entry: Array) -> float:
	return CharacterScale.value if CHARACTER_ART.has(str(entry[0])) else 1.0


## Tamaño en el mundo. Los objetos usan siempre el de su dibujo, aunque los datos traigan otro;
## los personajes, la mina y las piezas raras, el que se les dé.
static func size_of(entry: Array) -> Vector2:
	var art: String = str(entry[0])
	if BY_ID.has(art):
		return size_of(BY_ID[art])
	if art.begins_with("res://") or art.begins_with(RarePieces.ITEM_PREFIX):
		return Vector2(float(entry[1]), float(entry[2])) * scale_of(entry)
	return natural_size(texture(art))


static func natural_size(art: Texture2D) -> Vector2:
	return art.get_size() / DENSITY


## Dibuja el objeto con los pies en el origen del nodo.
static func draw_entry(node: CanvasItem, entry: Array) -> void:
	var size: Vector2 = size_of(entry)
	var art: String = str(BY_ID[entry[0]][0]) if BY_ID.has(entry[0]) else str(entry[0])
	var copies: int = int(entry[3]) if entry.size() > 3 else 1
	for index: int in range(copies):
		var shift: Vector2 = COPY_OFFSET * scale_of(entry) * Vector2(float(index) - float(copies - 1) * 0.5, float(index % 2))
		node.draw_texture_rect(texture(art), Rect2(shift - Vector2(size.x * 0.5, size.y), size), false)
