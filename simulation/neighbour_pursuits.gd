class_name NeighbourPursuits
extends RefCounted
## Lo que los vecinos hacen por su cuenta (ADR 0114): visitan a un amigo, piden cuentas, hacen las
## paces, regalan, buscan gente para su pandilla, investigan lo que ha pasado o te siguen.
## Nadie se lo manda: lo elige `Motivation` con su carácter y lo que siente.

## Valores provisionales, a ajustar al probar.
const MAX_ACTIVE: int = 5
const START_EVERY: float = 4.0
const CANDIDATES: int = 3
const MIN_SCORE: float = 45.0
const LONGEST: float = 90.0
const REST: float = 90.0
const NEAR_PLAYER: float = 1100.0
const FAR_TARGET: float = 1300.0
const REACH: float = 62.0
## A esta distancia el otro lo ve venir y se para a esperarle.
const SEEN_COMING: float = 380.0
const WAIT_TIME: float = 8.0
const REPLY_AFTER: float = 3.4
const TALK_TIME: float = 7.0
const LOOK_TIME: float = 6.0
const PACE: float = 92.0
const SPY_RANGE: float = 700.0
const SPY_GAP: Vector2 = Vector2(120.0, 260.0)
const SPY_TIME: float = 32.0
const SPY_LINE_CHANCE: float = 0.12
const CASE_IMPORTANCE: float = 30.0
const LOW_AFFECTION: float = 40.0
const PLAYER_SUSPECT_CHANCE: float = 0.35
const GIFT_ART: Array[String] = ["caja", "sombrero", "objeto_perdido"]
const MARK_THEORY: String = "theory"

## Por identificador: {kind, target, stage, since, until, ...}.
var active: Dictionary = {}
var data: Dictionary = DataFile.load_dictionary(Gangs.PATH)

var _world: LiveWorld
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _clock: float = 0.0
var _start_left: float = START_EVERY
## A quién le están hablando, y hasta cuándo.
var _held: Dictionary = {}
var _rested: Dictionary = {}
var _replies: Array[Dictionary] = []


func _init(world: LiveWorld) -> void:
	_world = world
	_rng.seed = hash("antojos_%d_%d" % [world.sim.rng.seed, int(world.sim.elapsed)])


func is_busy(id: String) -> bool:
	return active.has(id) or _held.has(id)


## Una vez por segundo.
func round() -> void:
	_clock += LiveWorld.DIRECT_INTERVAL
	for id: String in _held.keys():
		if float(_held[id]) <= _clock:
			_held.erase(id)
	_answer_pending()
	for id: String in active.keys():
		if _clock - float(active[id]["since"]) > LONGEST or _world.free_citizen(id) == null:
			forget(id)
	_start_left -= LiveWorld.DIRECT_INTERVAL
	if _start_left <= 0.0:
		_start_left = START_EVERY
		if active.size() < MAX_ACTIVE and not _world.level.is_in_combat():
			_start_one()


## Le toca moverse. Falso si no tiene nada propio entre manos.
func direct(npc: NpcState, guard: Guard) -> bool:
	if _held.has(npc.id):
		return true
	if not active.has(npc.id):
		return false
	var plan: Dictionary = active[npc.id]
	match str(plan["kind"]):
		"espiar":
			_spy(npc, guard, plan)
		"investigar":
			_investigate(npc, guard, plan)
		_:
			_meet(npc, guard, plan)
	return true


func forget(id: String) -> void:
	_held.erase(id)
	if not active.has(id):
		return
	if bool(active[id].get("waited", false)):
		_held.erase(active[id].get("witness", active[id]["target"]))
	active.erase(id)
	_rested[id] = _clock + REST
	var guard: Variant = _world.citizens.get(id)
	if is_instance_valid(guard):
		(guard as Guard).visual.carry("")


## Pone a un vecino a hacer algo. Falso si ahora no es posible.
func begin(npc: NpcState, kind: String) -> bool:
	var options: Dictionary = _options_of(npc)
	if not options.has(kind):
		return false
	_world.life.release(npc.id)
	active[npc.id] = {
		"kind": kind, "target": options[kind], "stage": 0, "since": _clock, "until": 0.0, "tries": 0,
	}
	if kind == "regalar":
		(_world.citizens[npc.id] as Guard).visual.carry(GIFT_ART[_rng.randi_range(0, GIFT_ART.size() - 1)])
	return true


## Lo que contesta si le preguntan en qué anda.
func answer(npc: NpcState) -> void:
	var dialogue: LiveDialogue = _world.dialogue
	var case_id: int = theory_of(npc)
	if active.has(npc.id):
		dialogue.reply(_fill(data["kinds"][active[npc.id]["kind"]]["status"], npc, _target_of(npc.id)))
	elif case_id >= 0:
		dialogue.reply(str(data["kinds"]["investigar"]["file"]).format({"hecho": _fact(npc, case_id)}))
		var entries: Array = []
		var answers: Dictionary = data["kinds"]["investigar"]["answers"]
		for key: String in answers:
			entries.append([_fill(answers[key]["label"], npc, _rival_of(npc)), _answer_theory.bind(npc, case_id, key)])
		dialogue.ask(entries)
	else:
		dialogue.reply(_about(npc))


## El suceso sobre el que ya tiene su propia conclusión; -1 si ninguno.
func theory_of(npc: NpcState) -> int:
	var best: int = -1
	for key: String in npc.beliefs:
		if bool(npc.beliefs[key].get(MARK_THEORY, false)):
			best = maxi(best, key.to_int())
	return best


# Quién hace qué -----------------------------------------------------------------------------

func _start_one() -> void:
	var near: Array[String] = _world.citizens_near(_world.level.player.global_position, NEAR_PLAYER)
	near = near.filter(_can_start)
	var best: Dictionary = {"score": MIN_SCORE}
	for _index: int in range(mini(CANDIDATES, near.size())):
		var id: String = near.pop_at(_rng.randi_range(0, near.size() - 1))
		var options: Dictionary = _options_of(_npc(id))
		# Que no estén todos a lo mismo.
		for other: String in active:
			options.erase(active[other]["kind"])
		var wish: Dictionary = Motivation.pursue(_npc(id), options, _rng.randf)
		if float(wish["score"]) > float(best["score"]):
			best = wish
			best["id"] = id
	if best.has("id"):
		begin(_npc(best["id"]), best["kind"])


func _can_start(id: String) -> bool:
	return float(_rested.get(id, 0.0)) <= _clock and not _npc(id).is_child(_world.sim.elapsed) \
		and _world.life.is_free(id)


## Lo que este vecino puede hacer ahora, y con quién o sobre qué.
func _options_of(npc: NpcState) -> Dictionary:
	var options: Dictionary = {}
	var friend: NpcState = null
	var enemy: NpcState = null
	var outsider: NpcState = null
	for id: String in _world.citizens:
		var other: NpcState = _npc(id)
		if other == npc or other.species != npc.species or npc.pos.distance_to(other.pos) > FAR_TARGET:
			continue
		if not _world.life.is_free(id):
			continue
		var liking: float = npc.relation(id, "afecto")
		if friend == null or liking + _gang_bonus(npc, other) > npc.relation(friend.id, "afecto") + _gang_bonus(npc, friend):
			friend = other
		if enemy == null or liking < npc.relation(enemy.id, "afecto"):
			enemy = other
		if other.group != npc.group and (outsider == null or npc.pos.distance_to(other.pos) < npc.pos.distance_to(outsider.pos)):
			outsider = other
	if friend != null:
		options["visitar"] = friend.id
		options["regalar"] = friend.id
	if enemy != null and npc.relation(enemy.id, "afecto") < LOW_AFFECTION:
		options["encarar"] = enemy.id
		options["paces"] = enemy.id
	elif outsider != null:
		options["encarar"] = outsider.id
	if outsider != null:
		options["reclutar"] = outsider.id
	var case_id: int = _open_case(npc)
	if case_id >= 0:
		options["investigar"] = str(case_id)
	if npc.pos.distance_to(_world.level.player.global_position) < SPY_RANGE:
		options["espiar"] = WorldSim.PLAYER_ID
	return options


func _gang_bonus(npc: NpcState, other: NpcState) -> float:
	return 15.0 if npc.group == other.group else 0.0


## Lo último que sabe, que merece una investigación y que nadie más lleva.
func _open_case(npc: NpcState) -> int:
	var best: int = -1
	for key: String in npc.beliefs:
		var record: Dictionary = _world.sim.truth.get_record(key.to_int())
		if (
			key.to_int() > best and not record.is_empty() and data["cases"].has(record["type"])
			and not bool(record.get("secret", false)) and not bool(npc.beliefs[key].get(MARK_THEORY, false))
			and _world.is_open(Vector2(float(record["px"]), float(record["py"])))
		):
			best = key.to_int()
	return best


# Con otro vecino ----------------------------------------------------------------------------

func _meet(npc: NpcState, guard: Guard, plan: Dictionary) -> void:
	if int(plan["stage"]) == 1:
		if _clock >= float(plan["until"]):
			_settle(npc, plan)
			forget(npc.id)
		return
	var other: NpcState = _npc(plan["target"])
	if not _approach(npc, guard, plan, other):
		return
	var kind: Dictionary = data["kinds"][plan["kind"]]
	var talks: Array = kind.get("talk", [])
	if plan["kind"] == "reclutar":
		plan["joined"] = _rng.randf() * 100.0 < 35.0 + (npc.trait_value("sociabilidad") - other.trait_value("suspicacia")) * 0.5
		talks = kind["yes" if plan["joined"] else "no"]
	_talk(npc, other, talks[_rng.randi_range(0, talks.size() - 1)], &"votar" if plan["kind"] == "encarar" else &"hablar")
	plan["stage"] = 1
	plan["until"] = _clock + TALK_TIME


## Va hacia el otro. Cierto cuando ya lo tiene delante y puede escucharle.
func _approach(npc: NpcState, guard: Guard, plan: Dictionary, other: NpcState) -> bool:
	if not _is_available(plan, other):
		forget(npc.id)
		return false
	var gap: float = npc.pos.distance_to(other.pos)
	if gap <= REACH:
		return true
	if gap <= SEEN_COMING:
		_world.life.release(other.id)
		_held[other.id] = _clock + WAIT_TIME
		(_world.citizens[other.id] as Guard).stand(npc.pos, &"mirar")
		plan["waited"] = true
	plan["tries"] += 1
	if int(plan["tries"]) > 6:
		forget(npc.id)
		return false
	_walk(guard, other.pos.move_toward(npc.pos, REACH * 0.6))
	return false


## Libre, o parado esperando a quien lleva este plan.
func _is_available(plan: Dictionary, other: NpcState) -> bool:
	if other == null or not other.alive:
		return false
	if bool(plan.get("waited", false)) and _held.has(other.id):
		return _world.free_citizen(other.id) != null
	return _world.life.is_free(other.id)


func _talk(npc: NpcState, other: NpcState, lines: Dictionary, gesture: StringName) -> void:
	_world.life.release(other.id)
	_held[other.id] = _clock + TALK_TIME
	(_world.citizens[npc.id] as Guard).stand(other.pos, gesture)
	(_world.citizens[other.id] as Guard).stand(npc.pos, &"escuchar")
	_world.say_from(npc, _fill(lines["a"], npc, other))
	_replies.append({"at": _clock + REPLY_AFTER, "from": other.id, "to": npc.id, "text": _fill(lines["b"], npc, other)})


func _answer_pending() -> void:
	while not _replies.is_empty() and float(_replies[0]["at"]) <= _clock:
		var said: Dictionary = _replies.pop_front()
		var guard: Guard = _world.free_citizen(said["from"])
		if guard == null or _world.free_citizen(said["to"]) == null:
			continue
		guard.stand(_npc(said["to"]).pos, &"hablar")
		_world.free_citizen(said["to"]).stand(_npc(said["from"]).pos, &"escuchar")
		_world.say_from(_npc(said["from"]), said["text"])


## Lo que cambia entre los dos cuando acaban de hablar.
func _settle(npc: NpcState, plan: Dictionary) -> void:
	var other: NpcState = _npc(plan["target"])
	if other == null or not other.alive:
		return
	match str(plan["kind"]):
		"visitar":
			_like(npc, other, 6.0)
			npc.feel("alegria", 15.0)
			other.feel("alegria", 15.0)
		"encarar":
			_like(npc, other, -10.0)
			other.feel("ira", 25.0)
			npc.emotions.erase("ira")
		"paces":
			_like(npc, other, 25.0)
		"regalar":
			_like(npc, other, 12.0)
			other.feel("alegria", 25.0)
		"reclutar":
			if bool(plan["joined"]):
				other.group = npc.group
				_like(npc, other, 8.0)


func _like(npc: NpcState, other: NpcState, amount: float) -> void:
	npc.relate(other.id, "afecto", amount)
	other.relate(npc.id, "afecto", amount)


# Investigar ---------------------------------------------------------------------------------

func _investigate(npc: NpcState, guard: Guard, plan: Dictionary) -> void:
	var case_id: int = str(plan["target"]).to_int()
	var record: Dictionary = _world.sim.truth.get_record(case_id)
	var scene: Vector2 = Vector2(float(record["px"]), float(record["py"]))
	var words: Dictionary = data["kinds"]["investigar"]
	match int(plan["stage"]):
		0:
			if npc.pos.distance_to(scene) > REACH and int(plan["tries"]) < 4:
				plan["tries"] += 1
				_walk(guard, scene)
				return
			guard.stand(scene, &"mirar")
			_world.say_from(npc, _pick(words["look"]))
			_next_stage(plan, LOOK_TIME)
		1:
			if _clock < float(plan["until"]):
				return
			if not plan.has("witness"):
				var near: Array[String] = _world.citizens_near(npc.pos, FAR_TARGET, npc.species).filter(
					func(id: String) -> bool: return id != npc.id and _world.life.is_free(id)
				)
				if near.is_empty():
					_next_stage(plan, 0.0)
					return
				plan["witness"] = near[0]
				plan["tries"] = 0
			var other: NpcState = _npc(plan["witness"])
			if _is_available(plan, other) and _approach(npc, guard, plan, other):
				_talk(npc, other, words["ask"][_rng.randi_range(0, words["ask"].size() - 1)], &"hablar")
				_next_stage(plan, TALK_TIME)
			elif active.has(npc.id) and not _is_available(plan, other):
				_next_stage(plan, 0.0)
		2:
			if _clock >= float(plan["until"]):
				_conclude(npc, guard, case_id)
				forget(npc.id)


func _next_stage(plan: Dictionary, wait: float) -> void:
	plan["stage"] = int(plan["stage"]) + 1
	plan["until"] = _clock + wait


## Acierta más quien es curioso y poco desconfiado. Si falla, le toca a un vecino o a ti.
func _conclude(npc: NpcState, guard: Guard, case_id: int) -> void:
	var record: Dictionary = _world.sim.truth.get_record(case_id)
	var culprit: String = str(record["a"])
	if _rng.randf() * 100.0 > 45.0 + (npc.trait_value("curiosidad") - npc.trait_value("suspicacia")) * 0.5:
		culprit = EventSystem.PLAYER_NAME if _rng.randf() < PLAYER_SUSPECT_CHANCE else _scapegoat(npc, record)
	accuse(npc, case_id, culprit)
	var blames_player: bool = culprit == EventSystem.PLAYER_NAME
	if blames_player:
		npc.relate(WorldSim.PLAYER_ID, "afecto", -10.0)
	guard.stand(_world.level.player.global_position, &"votar")
	var lines: Array = data["kinds"]["investigar"]["blame_player" if blames_player else "theory"]
	_world.say_from(npc, str(_pick(lines)).format({"hecho": _fact(npc, case_id)}))


## Desde ahora cree que fue `culprit`, y es lo que contará.
func accuse(npc: NpcState, case_id: int, culprit: String) -> void:
	var belief: Dictionary = npc.beliefs[str(case_id)]
	belief["a"] = culprit
	belief["fragment"] = false
	belief["confidence"] = 1.0
	belief[MARK_THEORY] = true
	for id: String in _world.sim.npc_ids:
		if _npc(id).name == culprit and id != npc.id:
			npc.relate(id, "afecto", -25.0)


## Alguien de otra pandilla que no sea la víctima.
func _scapegoat(npc: NpcState, record: Dictionary) -> String:
	var pool: Array[String] = []
	for id: String in _world.citizens:
		var other: NpcState = _npc(id)
		if other.group != npc.group and other.name != record["b"]:
			pool.append(other.name)
	return str(record["a"]) if pool.is_empty() else pool[_rng.randi_range(0, pool.size() - 1)]


func _fact(npc: NpcState, case_id: int) -> String:
	var record: Dictionary = _world.sim.truth.get_record(case_id)
	var text: String = _world.sim.events.text_for(record["type"], npc.beliefs[str(case_id)])
	return text.left(1).to_upper() + text.substr(1)


func _answer_theory(npc: NpcState, case_id: int, key: String) -> void:
	var rival: NpcState = _rival_of(npc)
	var answered: Dictionary = data["kinds"]["investigar"]["answers"][key]
	match key:
		"praise":
			npc.relate(WorldSim.PLAYER_ID, "afecto", 8.0)
			npc.feel("alegria", 20.0)
		"frame":
			if rival != null:
				accuse(npc, case_id, rival.name)
		"confess":
			npc.feel("intriga", 25.0)
	_world.dialogue.reply(_fill(answered["reply"], npc, rival).format({"culpable": "" if rival == null else rival.name}))


## Un vecino vivo de otra pandilla, siempre el mismo mientras nada cambie.
func _rival_of(npc: NpcState) -> NpcState:
	for other: NpcState in _world.sim.alive_of(npc.species):
		if other.group != npc.group:
			return other
	return null


# Espiar -------------------------------------------------------------------------------------

func _spy(npc: NpcState, guard: Guard, plan: Dictionary) -> void:
	var prey: Vector2 = _world.level.player.global_position
	var gap: float = npc.pos.distance_to(prey)
	var words: Dictionary = data["kinds"]["espiar"]
	if gap < SPY_GAP.x and int(plan["stage"]) == 1:
		# Le has pillado: disimula mirando a otro lado.
		guard.stand(npc.pos + prey.direction_to(npc.pos) * 100.0, &"mirar")
		_world.say_from(npc, _pick(words["caught"]))
		forget(npc.id)
		return
	if gap > SPY_RANGE * 1.4 or _clock - float(plan["since"]) > SPY_TIME:
		forget(npc.id)
		return
	if gap > SPY_GAP.y or gap < SPY_GAP.x:
		_walk(guard, prey + prey.direction_to(npc.pos) * (SPY_GAP.x + SPY_GAP.y) * 0.5)
		return
	if int(plan["stage"]) == 0:
		plan["stage"] = 1
		_world.level.ai.say_custom(_pick(words["ai"]))
	guard.stand(prey, &"mirar")
	if _rng.randf() < SPY_LINE_CHANCE:
		_world.say_from(npc, _pick(words["follow"]))


# Utilidades ---------------------------------------------------------------------------------

func _npc(id: String) -> NpcState:
	return _world.sim.npcs.get(id)


func _target_of(id: String) -> NpcState:
	return _npc(active[id]["target"])


func _walk(guard: Guard, goal: Vector2) -> void:
	guard.stroll(_world.level.nav.find_walk(guard.global_position, goal), PACE)


func _pick(lines: Array) -> String:
	return lines[_rng.randi_range(0, lines.size() - 1)]


func _about(npc: NpcState) -> String:
	var gang: Dictionary = Gangs.entry_of(npc.group)
	var text: String = str(data["about_gang"]).format({"banda": gang.get("name", ""), "lema": gang.get("motto", "")})
	var friend: NpcState = null
	for id: String in npc.relations:
		var other: NpcState = _npc(id)
		if other != null and other.alive and npc.relation(id, "afecto") > 55.0:
			if friend == null or npc.relation(id, "afecto") > npc.relation(friend.id, "afecto"):
				friend = other
	return text if friend == null else text + " " + str(data["about_friend"]).format({"otro": friend.name})


func _fill(text: String, npc: NpcState, other: NpcState) -> String:
	var theirs: String = "" if other == null else Gangs.name_of(other.group)
	return text.format({
		"yo": npc.name, "otro": "" if other == null else other.name,
		"banda": Gangs.name_of(npc.group), "suya": theirs,
	})
