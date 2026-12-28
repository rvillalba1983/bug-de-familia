class_name ZoneChanges
extends Node
## Cambios permanentes de una zona, leídos de la sección `changes` de `data/zones/<id>.json`
## (ADR 0060). La geometría no cambia: son estados diseñados de antemano.
##
## Cada entrada lleva `id`, `flag` (marca del caso que lo provoca), `kind`, `notice` y `ai`:
## - `flood`: {liquid, pools}. Charcos enormes que frenan a todos y delatan a quien no va
##   agachado. Cada rectángulo de `pools` encierra una elipse.
## - `cut`: {to}. El paso hacia esa zona se hunde, por los dos lados.
## - `calm`: {stops}. Un peligro de la zona desaparece: `rain`, `mines`, `camera` o `drone`.
##
## Lo aplicado vive en las marcas de la investigación, que se guardan con la partida.

const APPLIED: String = "cambio_"
const FLOOD: String = "flood"
const CUT: String = "cut"
const CALM: String = "calm"

## Valores provisionales, a ajustar al probar.
## Espera para que el aviso no pise el del final del caso.
const DELAY: float = 6.0
const WATER_FACTOR: float = 0.6
const WATER_CHECK: float = 0.1
const SPLASH_INTERVAL: float = 0.6
const SPLASH_RADIUS: float = 160.0
const RUMBLE_RADIUS: float = 600.0
## Lo que el hundimiento asoma en la zona más allá de los edificios del pasillo.
const CUT_DEPTH: float = 110.0
const CUT_MARGIN: float = 60.0

var level: ZoneBase
var spec: Array = []
var pools: Array[Rect2] = []
## Zonas vecinas a las que ya no se puede ir andando.
var cut_to: Array[String] = []

var _waiting: Dictionary = {}
var _water_left: float = 0.0
var _splash_left: float = 0.0


func _physics_process(delta: float) -> void:
	for entry: Dictionary in spec:
		if level.investigation.has_flag(entry["flag"]) and not is_applied(entry["id"]):
			_wait(entry, delta)
	if not pools.is_empty():
		_tick_water(delta)


func is_applied(id: String) -> bool:
	return level.investigation.has_flag(APPLIED + id)


## Lo que se guarda en el registro de la zona, para que lo sepan las vecinas.
func applied_ids() -> Dictionary:
	var result: Dictionary = {}
	for entry: Dictionary in spec:
		if is_applied(entry["id"]):
			result[entry["id"]] = true
	return result


## Al cargar: lo ya cambiado aparece sin avisos, también los pasos que cortó una vecina.
func apply_saved() -> void:
	for entry: Dictionary in spec:
		if is_applied(entry["id"]):
			_apply(entry)
	if level.zone_manager == null or not level.zone_manager.has_method("is_passage_cut"):
		return
	for corridor: Dictionary in level.zone_definition().corridors():
		if level.zone_manager.is_passage_cut(level.zone_definition().id, corridor["to"]):
			_cut(corridor["to"])


func in_water(at: Vector2) -> bool:
	for pool: Rect2 in pools:
		if ((at - pool.get_center()) / (pool.size * 0.5)).length_squared() <= 1.0:
			return true
	return false


## Hundimiento de un pasillo: el pasillo entero y un tramo dentro de la zona. En las salidas
## este y oeste las fachadas tapan el interior; sin ese tramo no se vería el hueco.
static func cut_rect(corridor: Dictionary) -> Rect2:
	var mouth: Rect2 = corridor["rect"]
	var whole: Rect2 = mouth
	for facade: Rect2 in corridor.get("facades", []):
		whole = whole.merge(facade)
	match str(corridor["edge"]):
		"north":
			return mouth.grow_side(SIDE_BOTTOM, whole.end.y - mouth.end.y + CUT_DEPTH)
		"south":
			return mouth.grow_side(SIDE_TOP, mouth.position.y - whole.position.y + CUT_DEPTH)
		"west":
			return mouth.grow_side(SIDE_RIGHT, whole.end.x - mouth.end.x + CUT_DEPTH)
		_:
			return mouth.grow_side(SIDE_LEFT, mouth.position.x - whole.position.x + CUT_DEPTH)


## Borde interior del hundimiento, donde se lee que el paso está cortado.
static func cut_edge(corridor: Dictionary) -> Vector2:
	var area: Rect2 = cut_rect(corridor)
	var center: Vector2 = area.get_center()
	match str(corridor["edge"]):
		"north":
			return Vector2(center.x, area.end.y)
		"south":
			return Vector2(center.x, area.position.y)
		"west":
			return Vector2(area.end.x, center.y)
		_:
			return Vector2(area.position.x, center.y)


func _wait(entry: Dictionary, delta: float) -> void:
	var id: String = entry["id"]
	_waiting[id] = float(_waiting.get(id, 0.0)) + delta
	if _waiting[id] < DELAY or not level.investigation.current_node.is_empty() or not _is_clear(entry):
		return
	level.investigation.flags[APPLIED + id] = true
	_apply(entry)
	level.show_notice(str(entry["notice"]))
	level.ai.say_custom(str(entry["ai"]))
	if entry["kind"] == CUT:
		level.noise_bus.emit_noise(_corridor_rect(entry["to"]).get_center(), RUMBLE_RADIUS)
	if level.fight.phase == FightDirector.Phase.CALM:
		level.autosave()


## Nadie se queda dentro de un hundimiento.
func _is_clear(entry: Dictionary) -> bool:
	if entry["kind"] != CUT:
		return true
	var area: Rect2 = _corridor_rect(entry["to"]).grow(CUT_MARGIN)
	if area.has_point(level.player.global_position):
		return false
	return not level.guards().any(func(enemy: Guard) -> bool: return area.has_point(enemy.global_position))


func _apply(entry: Dictionary) -> void:
	match str(entry["kind"]):
		FLOOD:
			_flood(entry)
		CUT:
			_cut(entry["to"])
		CALM:
			for part: String in entry["stops"]:
				level.retire_hazard(part)


func _flood(entry: Dictionary) -> void:
	var fresh: Array[Rect2] = []
	for value: Array in entry["pools"]:
		fresh.append(Rect2(float(value[0]), float(value[1]), float(value[2]), float(value[3])))
	pools.append_array(fresh)
	level.ground.add_child(ZoneChangeArt.flood(fresh, Color(str(entry["liquid"]))))


func _cut(to_zone: String) -> void:
	if cut_to.has(to_zone):
		return
	cut_to.append(to_zone)
	var area: Rect2 = _corridor_rect(to_zone)
	level.close_passage(to_zone, area, cut_edge(level.zone_definition().corridor_to(to_zone)))
	level.ground.add_child(ZoneChangeArt.chasm(area))


func _corridor_rect(to_zone: String) -> Rect2:
	return cut_rect(level.zone_definition().corridor_to(to_zone))


func _tick_water(delta: float) -> void:
	_splash_left -= delta
	_water_left -= delta
	if _water_left > 0.0:
		return
	_water_left = WATER_CHECK
	for enemy: Guard in level.guards():
		enemy.ground_factor = WATER_FACTOR if in_water(enemy.global_position) else 1.0
	var player: Player = level.player
	var wet: bool = in_water(player.global_position)
	player.ground_factor = WATER_FACTOR if wet else 1.0
	if not wet or _splash_left > 0.0 or player.is_crouching or player.velocity == Vector2.ZERO:
		return
	if player.silent_time <= 0.0:
		_splash_left = SPLASH_INTERVAL
		level.noise_bus.emit_noise(player.global_position, SPLASH_RADIUS)
