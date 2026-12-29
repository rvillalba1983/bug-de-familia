class_name LiveDialogue
extends Node
## Conversación contextual con un habitante: las opciones salen de su estado.

## Se ha empezado a hablar con un habitante.
signal opened(npc_id: String)
signal spoke(npc_id: String, at: Vector2)

const REFUSE_STANDING: float = -12.0
const INSULT_STANDING: float = -4.0
const PRAISE_STANDING: float = 1.0
const BADMOUTH_ANGER: float = 15.0
const BADMOUTH_RELATION: float = -6.0
const PROVOCATIONS_NEEDED: int = 3
## Avisos por insistir con lo mismo antes de llegar a las manos (P-35, ADR 0090).
const WARNINGS_BEFORE_FIGHT: int = 2
const GIFT_FLAG: String = "regalo_"
## Material de lo que regala quien no es de ninguna raza, como El Contestador.
const GIFT_RACE: String = "jubilado"

var world: LiveWorld
var npc: NpcState
var bar: ConversationBar

## Un progenitor no vive en `world.sim`, pero comparte panel y acciones.
## Su guardia y su bocadillo se pasan al abrir el diálogo desde la zona.
var progenitor_id: String = ""
var progenitor_actor: Node2D = null
var progenitor_bubble: SpeechBubble = null

## Actor guionado de zona: usa el mismo panel, pero no está en `WorldSim`.
var external_actor: Node2D = null
var external_bubble: SpeechBubble = null

var _options: Array = []
var _insulted: bool = false
var _branch: String = ""
var _option_uses: Dictionary = {}
var _option_limits: Dictionary = {}
## Cuántas veces se ha hartado ya cada interlocutor.
var _warnings: Dictionary = {}
var _dialogue_tree: Dictionary = {}
var _conversation: Dictionary = {}
var _conversation_nodes: Dictionary = {}
var _current_node_id: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bar = ConversationBar.new()
	add_child(bar)


func _unhandled_input(event: InputEvent) -> void:
	if npc == null:
		return
	if event.is_action_pressed(&"close_panel") and not event.is_echo():
		close()
		get_viewport().set_input_as_handled()
		return
	for index: int in range(mini(_options.size(), ActionSystem.MAX_KEYS)):
		if event.is_action_pressed(StringName("action_%d" % (index + 1))):
			(_options[index][1] as Callable).call()
			return


func is_open() -> bool:
	return npc != null


func is_progenitor() -> bool:
	return not progenitor_id.is_empty()


func is_external() -> bool:
	return external_actor != null


## Abre el árbol propio del progenitor con su guardia y su bocadillo de zona.
## No se registra en `sim.npcs` para no crear un ciudadano duplicado.
func open_progenitor(id: String, actor: Node2D, bubble: SpeechBubble) -> void:
	if not ProgenitorCatalog.has(id) or not ProgenitorDialogues.has(id):
		push_error("LiveDialogue: progenitor sin diálogo: %s" % id)
		return
	if world == null or not is_instance_valid(actor) or bubble == null:
		return
	progenitor_id = id
	progenitor_actor = actor
	progenitor_bubble = bubble
	var state: NpcState = NpcState.new()
	state.id = "progenitor_" + id
	state.species = ProgenitorDialogues.species_for(id)
	state.name = str(ProgenitorCatalog.entry(id).get("name", id))
	state.role = "progenitor"
	state.pos = actor.global_position
	open(state)


## Abre diálogo con un actor guionado de zona que no vive en `WorldSim`.
func open_external(target: NpcState, actor: Node2D, bubble: SpeechBubble) -> void:
	if world == null or not is_instance_valid(actor) or bubble == null:
		return
	external_actor = actor
	external_bubble = bubble
	open(target)


func open(target: NpcState) -> void:
	npc = target
	_insulted = false
	_branch = ""
	_current_node_id = ""
	if is_progenitor():
		_dialogue_tree = ProgenitorDialogues.tree_for(progenitor_id)
		_conversation = {}
	else:
		_dialogue_tree = DialogueTrees.tree_for(npc.species)
		_conversation = ConversationCatalog.pick(
			npc.species, npc.id, world.level.zone_definition().id
		)
	_conversation_nodes = (_conversation.get("nodes", {}) as Dictionary) if not _conversation.is_empty() else {}
	world.level.pause.begin_modal()
	## P-32: hablar con un NPC descubre los retos de la zona.
	world.level.discover_challenge()
	opened.emit(target.id)
	if not is_progenitor() and not is_external() and \
			float(world.sim.player_standing.get(npc.species, 0.0)) <= REFUSE_STANDING:
		_say(tr("LIVE_REFUSE"))
		_set_options([[tr("LIVE_HIT"), _hit], [tr("LIVE_BYE"), close]])
		return
	if is_progenitor():
		_show_dialogue_node("root")
	else:
		_say(_greeting(npc))
		_refresh()


## Saludo según el oficio del habitante. Sin línea de rol, el saludo normal.
func _greeting(who: NpcState) -> String:
	var info: Dictionary = world.sim.species_data.get(who.species, {})
	var moody: Array = world.sim.moods.greetings(who.species)
	if not moody.is_empty():
		return moody[absi((who.id + str(who.memories.size())).hash()) % moody.size()]
	var por_rol: Dictionary = info.get("role_lines", {})
	var lines: Array = por_rol.get(who.role, [])
	if lines.is_empty():
		return _random_line(who, "greet")
	return lines[absi((who.id + who.role + str(who.memories.size())).hash()) % lines.size()]


func options() -> Array:
	return _options


func choose(index: int) -> void:
	(_options[index][1] as Callable).call()


func _option_key(label: String) -> String:
	return "%s|%s" % [npc.id, label]


func _option_exhausted(label: String) -> bool:
	var key: String = _option_key(label)
	if not _option_limits.has(key):
		return false
	return int(_option_uses.get(key, 0)) > int(_option_limits[key])


func _register_option_use(label: String) -> bool:
	var key: String = _option_key(label)
	if not _option_limits.has(key):
		_option_limits[key] = world.sim.rng.randi_range(2, 5)
	_option_uses[key] = int(_option_uses.get(key, 0)) + 1
	return _option_exhausted(label)


## Solo cansan las preguntas repetidas: volver, despedirse o actuar no molesta a nadie.
## Lo que añaden otros sistemas (misiones, bromas, recuerdos) tampoco se agota.
func _tires(entry: Array) -> bool:
	if entry.size() > 2:
		return bool(entry[2])
	return str(entry[0]).contains("?")


func _wrap_option(entry: Array) -> Array:
	var label: String = str(entry[0])
	var action: Callable = entry[1] as Callable
	if not _tires(entry):
		return [label, action]
	return [label, func() -> void:
		if _register_option_use(label):
			_exhaust_option()
			return
		action.call()
	]


## Al agotar una pregunta, desaparece y el otro se queja. Si se insiste con más, pelea.
func _exhaust_option() -> void:
	var warnings: int = int(_warnings.get(npc.id, 0)) + 1
	_warnings[npc.id] = warnings
	var patience: int = WARNINGS_BEFORE_FIGHT - int(world.sim.moods.mood_of(npc.species) == SpeciesMoods.ANGRY)
	if warnings > patience:
		_hit()
		return
	npc.feel("ira", BADMOUTH_ANGER)
	_say(_random_line(npc, "threat" if warnings == patience else "annoyed"))
	_show_options()


func close() -> void:
	if npc == null:
		return
	if is_progenitor():
		if is_instance_valid(progenitor_bubble):
			progenitor_bubble.clear()
	elif is_external():
		if is_instance_valid(external_bubble):
			external_bubble.clear()
	else:
		world.bubble_of(npc.id).clear()
	npc = null
	_options = []
	_conversation = {}
	_conversation_nodes = {}
	progenitor_id = ""
	progenitor_actor = null
	progenitor_bubble = null
	external_actor = null
	external_bubble = null
	bar.clear()
	world.level.pause.end_modal()


func _refresh() -> void:
	if npc == null:
		return
	if is_progenitor():
		_current_node_id = "root"
	_show_options()


## Pinta las opciones de donde se está, sin tocar lo que ha dicho el otro.
func _show_options() -> void:
	if _current_node_id != "":
		_set_options(_node_options(_current_node_id))
	elif _branch == "news":
		_set_options([
			[tr("LIVE_ASK_SOURCE"), _ask_source],
			[tr("LIVE_OTHER_TOPIC"), _back_to_root],
			[tr("LIVE_BYE"), close],
		])
	else:
		_set_options(_menu_options())


func _menu_options() -> Array:
	var entries: Array = []
	if not is_external():
		entries.append([tr("LIVE_ASK_NEWS"), _ask_news])
		entries.append([tr("LIVE_ASK_LORE"), _ask_lore])
	entries.append(["¿Sabes de otra zona?", _ask_zone_rumor])
	if not _dialogue_tree.is_empty():
		entries.append([tr("LIVE_ASK_TREE"), _show_dialogue_node.bind("root")])
	if _conversation_nodes.has("root") and not (_has_given() and _offers_gift("conv_root")):
		entries.append([tr("LIVE_ASK_THOUGHT"), _show_dialogue_node.bind("conv_root"), false])
	if not is_external():
		for extra: Array in world.extra_options(npc):
			entries.append([extra[0], extra[1], false])
	if SpeciesCatalog.has(npc.species):
		var rival: String = SpeciesCatalog.rival(npc.species)
		var rivals: String = tr("LIVE_THE_PACK") if rival == "manada" else SpeciesCatalog.plural(rival)
		entries.append([tr("LIVE_BADMOUTH") % rivals, _badmouth])
		entries.append([_species_line("compliment"), _praise, true])
	entries.append([tr("LIVE_HIT"), _hit] if _insulted else [_species_line("insult"), _insult])
	entries.append([tr("LIVE_BYE"), close])
	return entries


func _node(node_id: String) -> Dictionary:
	var tree: Dictionary = _conversation_nodes if node_id.begins_with("conv_") else _dialogue_tree
	return tree.get(node_id.trim_prefix("conv_"), {}) as Dictionary


func _show_dialogue_node(node_id: String) -> void:
	var node: Dictionary = _node(node_id)
	if node.is_empty():
		_leave_node()
		return
	_current_node_id = node_id
	_say(str(node.get("text", "...")))
	_show_options()


## Lo que trae el nodo y, detrás, cómo cambiar de tema o irse (ADR 0090).
func _node_options(node_id: String) -> Array:
	var prefix: String = "conv_" if node_id.begins_with("conv_") else ""
	var entries: Array = []
	var says_bye: bool = false
	for opt: Dictionary in _node(node_id).get("options", []):
		var next: String = str(opt.get("next", ""))
		if not next.is_empty():
			next = prefix + next
		var action: String = str(opt.get("action", ""))
		if not _is_available(action, next):
			continue
		says_bye = says_bye or (next.is_empty() and action.is_empty())
		entries.append([str(opt.get("label", "...")), _choose_node_option.bind(action, next)])
	if node_id == "root" and is_progenitor():
		if not says_bye:
			entries.append([tr("LIVE_BYE"), close])
		return entries
	if is_progenitor() or (prefix.is_empty() and node_id != "root"):
		entries.append([tr("LIVE_OTHER_QUESTION"), _show_dialogue_node.bind("root")])
	else:
		entries.append([tr("LIVE_OTHER_TOPIC"), _leave_node])
	entries.append([tr("LIVE_BYE"), close])
	return entries


func _choose_node_option(action: String, next: String) -> void:
	_execute_dialogue_action(action)
	if npc == null:
		return
	if next.is_empty():
		close()
	else:
		_show_dialogue_node(next)


func _is_available(action: String, next: String) -> bool:
	if action == "contestador_bobina":
		var investigation: InvestigationDirector = world.level.investigation
		return investigation != null and investigation.has_flag("tiene_bobina")
	if not _has_given():
		return true
	return action != "gift_piece" and (next.is_empty() or not _offers_gift(next))


func _offers_gift(node_id: String) -> bool:
	for opt: Dictionary in _node(node_id).get("options", []):
		if str(opt.get("action", "")) == "gift_piece":
			return true
	return false


func _leave_node() -> void:
	_current_node_id = ""
	_back_to_root()


func _execute_dialogue_action(action: String) -> void:
	match action:
		"gift_piece":
			_give_piece()
		"hit":
			_hit()
		"provoke_battle":
			world.provoke_battle(tr("LIVE_BADMOUTH_BOOM"))
		## La réplica la trae el nodo siguiente: aquí solo cambia lo que siente.
		"praise":
			_feel_praised()
		"insult":
			_feel_insulted()
		"contestador_bobina":
			_put_bobina()


## Cada uno regala una sola pieza en toda la partida.
func _give_piece() -> void:
	if _has_given():
		return
	var race: String = npc.species if SpeciesCatalog.has(npc.species) else GIFT_RACE
	var piece: BodyPiece = world.level.reward_battle_piece(race)
	var texts: Dictionary = world.sim.missions.templates["batalla"]
	if piece == null:
		world.level.show_notice(str(texts["prize_full"]))
		return
	world.level.show_notice(str(texts["prize"]) % piece.label)
	if is_progenitor() or is_external():
		world.level.investigation.set_flag(GIFT_FLAG + npc.id)
	else:
		npc.gave_piece = true


func _has_given() -> bool:
	if is_progenitor() or is_external():
		var investigation: InvestigationDirector = world.level.investigation
		return investigation != null and investigation.has_flag(GIFT_FLAG + npc.id)
	return npc.gave_piece


## El Contestador sigue entregando la bobina de la beta desde su propio diálogo.
func _put_bobina() -> void:
	if world.level.has_method("set_bobina_puesta"):
		world.level.call("set_bobina_puesta")


func _set_options(entries: Array) -> void:
	var filtered: Array = []
	for entry: Array in entries:
		var label: String = str(entry[0])
		if _option_exhausted(label):
			continue
		filtered.append(_wrap_option(entry))
	_options = filtered
	bar.show_options(filtered)


func _say(text: String) -> void:
	var bubble: SpeechBubble = progenitor_bubble if is_progenitor() else external_bubble if is_external() else world.bubble_of(npc.id)
	if bubble == null or not is_instance_valid(bubble):
		return
	bubble.say(text, Color.BLACK, 3600.0)
	spoke.emit(npc.id, bubble.global_position)


## Permite a otros sistemas responder y seguir la conversación.
func reply(text: String) -> void:
	_branch = ""
	_current_node_id = ""
	_say(text)
	_refresh()


## Abre un submenú de otro sistema, con vuelta a las opciones de siempre.
func ask(entries: Array) -> void:
	var untiring: Array = entries.map(func(entry: Array) -> Array: return [entry[0], entry[1], false])
	_set_options(untiring + [[tr("LIVE_OTHER_TOPIC"), _back_to_root]])


func _random_line(who: NpcState, key: String) -> String:
	var info: Dictionary = world.sim.species_data.get(who.species, {})
	var lines: Array = info.get(key, info.get("angry", ["..."]))
	if lines.is_empty():
		return "..."
	return lines[absi((who.id + key + str(who.memories.size())).hash()) % lines.size()]


func _species_line(key: String) -> String:
	var info: Dictionary = world.sim.species_data.get(npc.species, {})
	return str(info.get(key, tr("LIVE_INSULT")))


func _latest_belief() -> int:
	var best: int = -1
	for key: String in npc.beliefs:
		best = maxi(best, key.to_int())
	return best


func _ask_news() -> void:
	var id: int = _latest_belief()
	if id < 0:
		_branch = ""
		reply(_random_line(npc, "nothing"))
		return
	var text: String = world.sim.rumors.phrase(world.sim, npc.beliefs[str(id)])
	_branch = "news"
	var about_self: bool = str(npc.beliefs[str(id)].get("a", "")) == npc.name
	var opener: String = _species_line("self_news") if about_self else _random_line(npc, "opener")
	_say("%s %s" % [opener, text])
	_refresh()


func _back_to_root() -> void:
	_branch = ""
	_refresh()


func _ask_source() -> void:
	var belief: Dictionary = npc.beliefs[str(_latest_belief())]
	if bool(belief["direct"]):
		reply(tr("LIVE_SOURCE_SELF"))
	elif str(belief["source"]).is_empty():
		reply(tr("LIVE_SOURCE_NONE"))
	else:
		reply(tr("LIVE_SOURCE_NAME") % (world.sim.npcs[belief["source"]] as NpcState).name)


func _ask_lore() -> void:
	if npc.lore.is_empty():
		reply(_random_line(npc, "no_lore"))
		return
	var facts: Array = world.sim.species_data[npc.species]["lore"]
	reply(facts[int(npc.lore[0])]["text"])


## Vecinas del grafo que todavía no se conocen, en orden estable (ADR 0039).
func _unknown_zone_neighbours() -> Array[String]:
	var manager: ZoneManager = world.level.zone_manager as ZoneManager
	if manager == null:
		return []
	var candidates: Array[String] = []
	for zone_id: String in manager.registry.graph.neighbours(manager.current_id):
		if not manager.is_known(zone_id):
			candidates.append(zone_id)
	candidates.sort()
	return candidates


## Rumorear una vecina sin consumir el RNG de la simulación.
func _ask_zone_rumor() -> void:
	var manager: ZoneManager = world.level.zone_manager as ZoneManager
	var candidates: Array[String] = _unknown_zone_neighbours()
	if manager == null or candidates.is_empty():
		reply(_random_line(npc, "no_zone"))
		return
	var index: int = absi((npc.id + manager.current_id).hash()) % candidates.size()
	var zone_id: String = candidates[index]
	manager.hear_about_zone(zone_id)
	var zone_name: String = manager.registry.zone(zone_id).display_name
	reply("He oído hablar de %s; dicen que merece una visita." % zone_name)


func _praise() -> void:
	_feel_praised()
	reply(_random_line(npc, "praised"))


func _feel_praised() -> void:
	npc.feel("alegria", 20.0)
	npc.relate(WorldSim.PLAYER_ID, "afecto", 10.0)
	if not is_external() and not is_progenitor():
		world.sim.change_standing(npc.species, PRAISE_STANDING)


## Cierra la charla y va a por él. El resto lo decide el combate de siempre.
func _hit() -> void:
	if is_progenitor():
		var target: Node2D = progenitor_actor
		var target_id: String = progenitor_id
		close()
		if not is_instance_valid(target):
			return
		if target is Guard:
			if not (target as Guard).is_down():
				world.level.attack_citizen(target as Guard)
		else:
			world.level.kill_progenitor(target_id)
		return
	if is_external():
		var target: Node2D = external_actor
		close()
		if target is Guard and is_instance_valid(target) and not (target as Guard).is_down():
			world.level.attack_citizen(target as Guard)
		return
	var guard: Guard = world.citizens.get(npc.id)
	close()
	if is_instance_valid(guard):
		world.level.attack_citizen(guard)


## Malmeter de la otra raza: a la tercera vez estalla la batalla.
func _badmouth() -> void:
	npc.feel("ira", BADMOUTH_ANGER)
	if not is_external():
		world.sim.relations.change(npc.species, SpeciesCatalog.rival(npc.species), BADMOUTH_RELATION)
		world.provocations += 1
		if world.provocations >= PROVOCATIONS_NEEDED:
			world.provocations = 0
			world.provoke_battle(tr("LIVE_BADMOUTH_BOOM"))
			return
		reply(tr("LIVE_BADMOUTH_%d" % world.provocations))
		return
	reply(_random_line(npc, "angry"))


func _insult() -> void:
	_feel_insulted()
	reply(_random_line(npc, "angry"))


func _feel_insulted() -> void:
	_insulted = true
	npc.feel("ira", 35.0)
	npc.relate(WorldSim.PLAYER_ID, "afecto", -20.0)
	if not is_external() and not is_progenitor():
		world.sim.change_standing(npc.species, INSULT_STANDING)
