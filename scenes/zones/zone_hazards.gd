class_name ZoneHazards
extends Node
## Peligros de una zona, leídos de la sección `hazards` de `data/zones/<id>.json` (ADR 0057).
##
## Todas las partes son opcionales y las claves en texto apuntan a `geometry`:
## - `rain`: {shelters}. Lluvia ácida; los refugios son rectángulos con toldo.
## - `mines`: {at, material}. Minas de petanca, una por punto.
## - `camera`: {at, center, amplitude, material}. Cámara que barre un sector, en grados.
## - `drone`: {route, material}. Dron de patrulla entre dos o más puntos.
## - `encounters`: [{npc, route, away}]. Grupo del caso que patrulla y te da el alto.
##   Sus respuestas ponen `<npc>_desviada` (se va a `away`) o `<npc>_bronca`.
##
## Lo que ya ha pasado vive en las marcas de la investigación, que se guardan con la partida.

const MINE_PREFIX: String = "mine_"
const SEEN: String = "_visto"
const DIVERTED: String = "_desviada"
const BRAWL: String = "_bronca"
const WARNED: String = "_avisados"

## Valores provisionales, a ajustar al probar.
const ENCOUNTER_RANGE: float = 170.0
const GROUP_ROOM: float = 150.0
const GROUP_SPEED: float = 70.0
const GROUP_LEAVE_SPEED: float = 150.0
const BRAWL_RANGE: float = 900.0
## Vecinos de la misma raza que se suman a la bronca.
const BRAWL_NEIGHBOURS: int = 2
const ARRIVED: float = 4.0

var level: ZoneBase
var spec: Dictionary = {}
var rain: AcidRain
var rain_view: RainView
var rain_label: Label
var mines: Dictionary = {}
## Refugios con toldo que dibuja la zona sobre el suelo.
var awnings: Array[Rect2] = []

## Ruta y destino de cada ronda, leídos una vez: se consultan en cada fotograma.
var _routes: Dictionary = {}
## Por grupo: descanso que le queda, sitio exacto al que va y quien los elige.
var _rests: Dictionary = {}
var _goals: Dictionary = {}
var _ambles: Dictionary = {}
var _away: Dictionary = {}
var _legs: Dictionary = {}
var _paths: Dictionary = {}


func build() -> void:
	if spec.has("rain"):
		_build_rain()
	if spec.has("mines"):
		_build_mines()
	if spec.has("camera"):
		_build_camera()
	if spec.has("drone"):
		_build_drone()
	for entry: Dictionary in encounters():
		_routes[entry["npc"]] = _definition().points(entry["route"])
		_away[entry["npc"]] = _definition().point(entry["away"])
	set_physics_process(not encounters().is_empty())
	level.investigation.flags_changed.connect(apply_flags)


## El aviso va en la interfaz, que se monta después del mundo.
func build_interface() -> void:
	if rain == null:
		return
	rain_label = LevelHud.make_label(level.hud, "BETA_RAIN", Vector2(760.0, 150.0), 26)
	rain_label.visible = false


func encounters() -> Array:
	return spec.get("encounters", [])


## Al cargar: las minas que ya saltaron no vuelven y los grupos desviados siguen allí.
func apply_saved_flags() -> void:
	for id: String in mines.keys():
		if level.investigation.has_flag(id) or level.converted_ids.has(id):
			var mine: Variant = mines[id]
			if is_instance_valid(mine):
				(mine as Node).queue_free()
			mines.erase(id)
			level.entities.erase(id)
	for entry: Dictionary in encounters():
		var id: String = entry["npc"]
		if level.investigation.has_flag(id + DIVERTED):
			_group(id).position = _away[id]


func apply_flags() -> void:
	for entry: Dictionary in encounters():
		var id: String = entry["npc"]
		if level.investigation.has_flag(id + BRAWL) and not level.investigation.has_flag(id + WARNED):
			level.investigation.flags[id + WARNED] = true
			_start_brawl(id)


## Un peligro que desaparece para siempre, por un cambio de la zona (ADR 0060).
func retire(part: String) -> void:
	match part:
		"rain":
			rain.retire()
		"mines":
			for id: String in mines.keys():
				level.remove_entity(id)
			mines.clear()
		"camera":
			level.remove_entity(Sandbox.ID_CAMERA)
		"drone":
			level.remove_entity(Sandbox.ID_DRONE)


func on_converted(entity_id: String) -> void:
	mines.erase(entity_id)


func _physics_process(delta: float) -> void:
	for entry: Dictionary in encounters():
		_walk(entry, delta)
	_check_encounters()


func _definition() -> ZoneDefinition:
	return level.zone_definition()


func _build_rain() -> void:
	awnings = _definition().rects(spec["rain"]["shelters"])
	rain = AcidRain.new()
	rain.player = level.player
	rain.rng = level.rng
	rain.shelters = awnings + level.indoor_rects()
	add_child(rain)
	rain_view = RainView.new()
	rain_view.follow = level.player
	level.add_child(rain_view)
	rain.warning.connect(level.ai.warn_rain)
	rain.started.connect(_on_rain.bind(true))
	rain.ended.connect(_on_rain.bind(false))


func _on_rain(is_raining: bool) -> void:
	rain_label.visible = is_raining
	rain_view.emitting = is_raining


func _build_mines() -> void:
	var points: Array[Vector2] = _definition().points(spec["mines"]["at"])
	for index: int in range(points.size()):
		var mine: PetanqueMine = PetanqueMine.new()
		mine.setup(MINE_PREFIX + str(index), points[index], level)
		mine.exploded.connect(_on_mine_exploded)
		level.actors.add_child(mine)
		mines[mine.mine_id] = mine
		level.add_hazard_convertible(mine.mine_id, mine, spec["mines"]["material"])


func _on_mine_exploded(mine: PetanqueMine) -> void:
	level.investigation.flags[mine.mine_id] = true
	mines.erase(mine.mine_id)
	level.entities.erase(mine.mine_id)


func _build_camera() -> void:
	var entry: Dictionary = spec["camera"]
	var camera: SecurityCamera = SecurityCamera.new()
	camera.target = level.player
	camera.setup(
		_definition().point(entry["at"]), float(entry["center"]), float(entry["amplitude"]), level.ground
	)
	level.actors.add_child(camera)
	camera.alarm_raised.connect(_on_alarm)
	level.security_camera = camera
	level.add_hazard_convertible(Sandbox.ID_CAMERA, camera, entry["material"])


func _build_drone() -> void:
	var entry: Dictionary = spec["drone"]
	var flyer: Drone = Drone.new()
	flyer.target = level.player
	flyer.setup(_definition().points(entry["route"]), level.ground)
	level.actors.add_child(flyer)
	flyer.alarm_raised.connect(_on_alarm)
	level.drone = flyer
	level.add_hazard_convertible(Sandbox.ID_DRONE, flyer, entry["material"])


## Solo acuden quienes vigilan: los vecinos no dejan lo suyo, y con la paz nadie acude.
func _on_alarm(at: Vector2) -> void:
	for enemy: Guard in level.hostile_actors():
		if not enemy.passive:
			enemy.investigate(at)


func _group(id: String) -> Interactable:
	return level.investigation.npc_nodes[id] as Interactable


func _walk(entry: Dictionary, delta: float) -> void:
	var id: String = entry["npc"]
	var node: Interactable = _group(id)
	var diverted: bool = level.investigation.has_flag(id + DIVERTED)
	var route: Array[Vector2] = _routes[id]
	var leg: int = int(_legs.get(id, 0))
	var goal: Vector2 = _away[id] if diverted else route[leg]
	if not diverted:
		## Paran un rato en cada punto y nunca pisan exactamente el mismo sitio.
		if float(_rests.get(id, 0.0)) > 0.0:
			_rests[id] -= delta
			return
		goal = _goals.get(id, goal)
	if node.position.distance_to(goal) <= ARRIVED:
		_paths.erase(id)
		if not diverted:
			_legs[id] = (leg + 1) % route.size()
			var amble: Amble = _ambles.get_or_add(id, Amble.new(level.nav, node.position, GROUP_ROOM, GROUP_SPEED, id))
			_goals[id] = amble.near(route[_legs[id]])
			_rests[id] = amble.pause()
		return
	# La ruta se recalcula solo al cambiar de destino.
	var path: Dictionary = _paths.get(id, {})
	if path.get("goal") != goal:
		path = {"goal": goal, "points": level.nav.find_walk(node.position, goal), "index": 0}
		_paths[id] = path
	var points: PackedVector2Array = path["points"]
	while path["index"] < points.size() and node.position.distance_to(points[path["index"]]) <= ARRIVED:
		path["index"] += 1
	var next: Vector2 = points[path["index"]] if path["index"] < points.size() else goal
	var speed: float = GROUP_LEAVE_SPEED if diverted else GROUP_SPEED
	node.position = node.position.move_toward(next, speed * delta)


## Agachado no te ven, y nadie te da el alto en plena pelea.
func _check_encounters() -> void:
	var case: InvestigationDirector = level.investigation
	if not case.current_node.is_empty() or level.player.is_crouching or level.is_in_combat():
		return
	for entry: Dictionary in encounters():
		var id: String = entry["npc"]
		if case.has_flag(id + SEEN) or case.has_flag(id + DIVERTED):
			continue
		if _group(id).global_position.distance_to(level.player.global_position) <= ENCOUNTER_RANGE:
			case.flags[id + SEEN] = true
			case.open_dialogue(id)
			return


## Los vigilantes cercanos van a mirar y un par de vecinos del grupo se lían a golpes.
func _start_brawl(id: String) -> void:
	var feet: Vector2 = level.player.global_position
	for enemy: Guard in level.hostile_actors():
		if not enemy.passive and enemy.global_position.distance_to(feet) <= BRAWL_RANGE:
			enemy.investigate(feet)
	var neighbours: Array[Guard] = level.citizens_near(_race_of(id), feet, BRAWL_RANGE)
	for enemy: Guard in neighbours.slice(0, BRAWL_NEIGHBOURS):
		enemy.join_fight()


func _race_of(npc_id: String) -> String:
	for npc: Dictionary in level.case_data()["npcs"]:
		if npc["id"] == npc_id:
			return npc["race"]
	return ""
