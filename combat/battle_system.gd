class_name BattleSystem
extends Node
## Sistema de batallas entre facciones con oleadas, botín y reputación.

signal battle_started(battle_id: String, faction_a: String, faction_b: String)
signal battle_ended(battle_id: String, winner: String, rewards: Dictionary)
signal battle_tick(battle_id: String, elapsed: float)
signal unit_defeated(unit_id: String, faction: String, battle_id: String)
signal wave_started(battle_id: String, wave_number: int)
signal wave_completed(battle_id: String, wave_number: int, rewards: Dictionary)
signal wave_timer_expired(battle_id: String, wave_number: int)
signal reputation_changed(faction: String, amount: int)
signal battle_event_triggered(event_id: String, battle_id: String)
signal loot_dropped(battle_id: String, loot: Dictionary)
signal boss_spawned(battle_id: String, boss_id: String, wave_number: int)
signal boss_phase_changed(battle_id: String, boss_id: String, phase: int)
signal boss_ability_used(battle_id: String, boss_id: String, ability: String)
signal ai_tactic_used(battle_id: String, faction: String, tactic: String)
signal terrain_effect_applied(battle_id: String, effect: String, value: float)
signal formation_changed(battle_id: String, formation: String)

var battles: Dictionary = {}
var active_battles: Dictionary = {}  # battle_id -> BattleState
var faction_reputation: Dictionary = {}  # faction -> reputation points
var battle_events: Dictionary = {}  # event definitions
var battle_history: Array = []  # completed battles for stats
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var wave_difficulty_multiplier: float = 1.0
var wave_timer_countdown: float = 0.0
var wave_boss_interval: int = 5  # Spawn boss every 5 waves
var boss_battle_id: String = ""
var boss_battle_wave: int = 0
var boss_base_hp: int = 100
var boss_hp_multiplier: float = 1.5
var boss_weak_points: Dictionary = {
    "phase_1": ["corazon", "alas"],
    "phase_2": ["cabeza"],
    "phase_3": ["corazon", "espalda"]
}
var boss_abilities: Dictionary = {
    "phase_1": ["area_attack", "guardia"],
    "phase_2": ["furor", "inmunidad_temporal"],
    "phase_3": ["golpe_mortal", "regeneracion"]
}
var boss_phases: Array[Dictionary] = []
var terrain_types: Dictionary = {
    "open": {"defense": 0.0, "movement": 1.0, "hazard_damage": 0},
    "forest": {"defense": 0.15, "movement": 0.8, "hazard_damage": 0},
    "ruins": {"defense": 0.25, "movement": 0.9, "hazard_damage": 0},
    "high_ground": {"defense": 0.3, "movement": 0.7, "hazard_damage": 0},
    "swamp": {"defense": 0.0, "movement": 0.5, "hazard_damage": 2},
    "volcanic": {"defense": 0.1, "movement": 0.8, "hazard_damage": 5}
}
var formation_types: Dictionary = {
    "line": {"defense": 0.0, "attack": 1.0, "movement": 1.0},
    "wedge": {"defense": -0.1, "attack": 1.3, "movement": 1.2},
    "circle": {"defense": 0.2, "attack": 0.8, "movement": 0.9}
}
var cover_types: Dictionary = {
    "none": {"defense": 0.0, "ranged_defense": 0.0},
    "light": {"defense": 0.1, "ranged_defense": 0.2},
    "heavy": {"defense": 0.2, "ranged_defense": 0.4},
    "full": {"defense": 0.3, "ranged_defense": 0.6}
}
var hazard_types: Dictionary = {
    "none": {"damage": 0, "interval": 0},
    "fire": {"damage": 3, "interval": 5.0},
    "poison": {"damage": 2, "interval": 4.0},
    "acid": {"damage": 4, "interval": 6.0}
}

func _ready() -> void:
	load_battles()
	initialize_reputation()
	rng.randomize()

func load_battles() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	if battles_data.has("battles"):
		for battle_data in battles_data["battles"]:
			battles[battle_data["id"]] = battle_data
	if battles_data.has("factions"):
		for faction_id, faction_data in battles_data["factions"].items():
			pass
	if battles_data.has("battle_events"):
		for event_data in battles_data["battle_events"]:
			battle_events[event_data["id"]] = event_data

func load_wave_types(battle_data) -> void:
	var wave_config = battle_data.get("wave_config", {})
	if wave_config.has("wave_types"):
		state.wave_types = wave_config["wave_types"]
	if battle_data.has("loot_tables"):
		state.loot_tables = battle_data["loot_tables"]

func initialize_reputation() -> void:
	for faction in ["jubilado", "mohocrata", "plegado", "grux", "eco", "manada"]:
		faction_reputation[faction] = 0

func get_loot_quality(rand_value: float) -> String:
	var qualities = ["common", "rare", "epic", "legendary"]
	var cumulative_weight = 0
	for quality, data in ["common": 60, "rare": 25, "epic": 12, "legendary": 3]:
		cumulative_weight += data
		if rand_value < cumulative_weight:
			return quality
	return "common"

func get_loot_drop(quality: String) -> Dictionary:
	var loot_tables = {"common": {"material_aleacion": 0.4, "material_fibra": 0.35, "material_restos": 0.5},
		"rare": {"material_aleacion": 0.3, "material_fibra": 0.3, "material_cristal": 0.2, "material_restos": 0.4},
		"epic": {"material_aleacion": 0.2, "material_fibra": 0.25, "material_cristal": 0.3, "material_restos": 0.3},
		"legendary": {"material_aleacion": 0.1, "material_fibra": 0.15, "material_cristal": 0.2, "material_restos": 0.15}
	}
	var drop = loot_tables[quality]
	var result = {}
	for material, drop_rate in drop:
		if randf() < drop_rate:
			result[material] = randi_range(1, 3)
	return result

func get_battle(battle_id: String) -> Dictionary:
	return battles.get(battle_id, null)

func get_faction_info(faction: String) -> Dictionary:
	return {
		"name": {
			"jubilado": "Jubilados",
			"mohocrata": "Mohócratas",
			"plegado": "Plegados",
			"grux": "Grux",
			"eco": "Ecos",
			"manada": "Manadas"
		}.get(faction, faction),
		"rival": {
			"jubilado": "mohocrata",
			"mohocrata": "jubilado",
			"plegado": "grux",
			"grux": "plegado",
			"eco": "manada",
			"manada": "eco"
		}.get(faction, "unknown")
	}

func get_reputation(faction: String) -> int:
	return faction_reputation.get(faction, 0)

func change_reputation(faction: String, amount: int) -> void:
	var current: int = faction_reputation.get(faction, 0)
	faction_reputation[faction] = max(0, current + amount)
	reputation_changed.emit(faction, amount)

func start_battle(battle_id: String, participant_ids_a: Array[String], participant_ids_b: Array[String]) -> String:
	var battle_data = battles.get(battle_id)
	if battle_data == null:
		push_error("BattleSystem: battle not found: %s" % battle_id)
		return ""
	
	var faction_a: String = ""
	var faction_b: String = ""
	if participant_ids_a.size() > 0:
		faction_a = participant_ids_a[0]
	if participant_ids_b.size() > 0:
		faction_b = participant_ids_b[0]
	
	var wave_config: Dictionary = battle_data.get("wave_config", {})
	var total_waves: int = wave_config.get("total_waves", 3)
	var wave_interval: float = wave_config.get("wave_interval", 30.0)
	var terrain: Dictionary = battle_data.get("terrain", {"terrain_type": "open", "terrain_modifiers": {"defense": 0.0, "movement": 1.0}, "cover": "none", "hazard": "none"})
	var formation_types: Array = battle_data.get("formation_types", ["line", "wedge", "circle"])
	
	var battle_state = {
		"id": battle_id,
		"faction_a": participant_ids_a.size() > 0 ? participant_ids_a[0] : "",
		"faction_b": participant_ids_b.size() > 0 ? participant_ids_b[0] : "",
		"participants_a": participant_ids_a,
		"participants_b": participant_ids_b,
		"state": "setting_up",
		"current_wave": 0,
		"total_waves": total_waves,
		"wave_interval": wave_interval,
		"wave_timer": wave_interval,  # Countdown timer starts at wave_interval
		"wave_timer_max": wave_interval,
		"wave_enemies_defeated": 0,
		"turn": 0,
		"elapsed": 0.0,
		"winner": null,
		"rewards": battle_data.get("rewards", {}),
		"location": battle_data.get("location", ""),
		"min_participants": battle_data.get("min_participants", 3),
		"max_participants": battle_data.get("max_participants", 8),
		"events_triggered": [],
		"wave_config": wave_config,
		"wave_loot": [],
		"wave_difficulty": 1.0,
		"wave_timer_countdown": wave_interval,
		"boss_spawned": false,
		"wave_enemies_spawned": 0,
		"wave_enemies_max": 0,
		"wave_types": wave_config.has("wave_types") ? wave_config["wave_types"] : ["normal"],
		"loot_tables": battle_data.has("loot_tables") ? battle_data["loot_tables"] : {},
		"terrain": terrain,
		"formation": "line",
		"formation_types": formation_types,
		"cover": terrain.get("cover", "none"),
		"terrain_modifiers": terrain.get("terrain_modifiers", {"defense": 0.0, "movement": 1.0}),
		"cover_modifiers": cover_types.get(terrain.get("cover", "none"), {"defense": 0.0, "ranged_defense": 0.0}),
		"hazard": terrain.get("hazard", "none"),
		"hazard_timer": 0.0,
		"hazard_interval": hazard_types.get(terrain.get("hazard", "none"), {"interval": 0}).get("interval", 0.0)
	}
	
	active_battles[battle_id] = battle_state
	battle_started.emit(battle_id, faction_a, faction_b)
	
	return battle_id

func update_battle(delta: float) -> void:
	for battle_id, state in active_battles:
		state.elapsed += delta
		state.turn = int(state.elapsed)
		
		if state.state == "setting_up":
			# Iniciar primera oleada
			state.state = "active"
			state.current_wave = 1
			spawn_wave_enemies(state)
			wave_started.emit(battle_id, 1)
			state.state = "active"
		
		elif state.state == "active":
			state.elapsed += delta
			state.turn = int(state.elapsed)
			
			# Wave timer countdown
			state.wave_timer_countdown -= delta
			
			# Verificar eventos aleatorios (5% de probabilidad por turno)
			if state.turn > 0 and randf() < 0.05:
				var event_ids = battle_events.keys()
				if event_ids.size() > 0:
					var event_id: String = event_ids[randi_range(0, event_ids.size() - 1)]
					state.events_triggered.append(event_id)
					battle_event_triggered.emit(event_id, battle_id)
					apply_battle_event(state, event_id)
			
			# Probabilidad de derrota por turno (10%)
			if state.turn > 0 and randf() < 0.1:
				apply_random_casualty(state)
			
			# Apply AI tactics every few turns
			if state.turn > 0 and randf() < 0.15:
				apply_ai_tactics(state)
			
			# Verificar si la oleada actual se completó por derrotas
			if state.current_wave > 0:
				var enemies_remaining = state.participants_a.size() + state.participants_b.size()
				if enemies_remaining == 0:
					complete_wave(battle_id)
				
			# Verificar si la oleada actual se completó por tiempo
			if state.wave_timer_countdown <= 0.0 and state.state == "active":
				# Timer expired - complete wave or spawn boss
				wave_timer_expired.emit(battle_id, state.current_wave)
				if state.current_wave % wave_boss_interval == 0 and not state.boss_spawned:
					spawn_boss(state)
				else:
					complete_wave(battle_id)
			
			# Verificar si la oleada actual se completó por derrotas (backup)
			if state.current_wave > 0:
				var wave_config = state.wave_config
				var total_waves = wave_config.get("total_waves", 3)
				
				var enemies_remaining = state.participants_a.size() + state.participants_b.size()
				if enemies_remaining == 0:
					complete_wave(battle_id)
				
				# Backup check: si la oleada actual se completa por derrotas, pasar a la siguiente
				if state.wave_enemies_defeated >= get_wave_enemy_count(state):
					complete_wave(battle_id)
			
			# Verificar victoria/derrota final
			if state.participants_a.size() == 0:
				end_battle_internal(battle_id, "faction_b")
			elif state.participants_b.size() == 0:
				end_battle_internal(battle_id, "faction_a")
		
		battle_tick.emit(battle_id, delta)

func spawn_wave_enemies(state: Dictionary) -> void:
	var wave_config = state.wave_config
	var base_count = wave_config.get("enemy_count_base", 3)
	var scale = wave_config.get("enemy_count_scale", 1.0)
	var elite_chance = wave_config.get("elite_chance", 0.2)
	var wave_types = state.wave_types
	
	# Determine wave type for this wave
	var wave_type = "normal"
	if wave_types.size() > 0:
		wave_type = wave_types[(state.current_wave - 1) % wave_types.size()]
	
	# Adjust enemy count based on wave type
	var type_multiplier = 1.0
	match wave_type:
		"horde":
			type_multiplier = 1.5
		"ambush":
			type_multiplier = 0.7
		"defense":
			type_multiplier = 1.2
		"survival":
			type_multiplier = 1.3
		"boss_rush":
			type_multiplier = 0.8
		_:
			type_multiplier = 1.0
	
	# Difficulty scales with wave number
	var difficulty_multiplier = state.wave_difficulty_multiplier
	var enemy_count = int(base_count * pow(scale * difficulty_multiplier * type_multiplier, state.current_wave))
	
	# Determine if this wave has a boss
	var is_boss_wave = state.current_wave % wave_boss_interval == 0 and not state.boss_spawned
	
	# Cap total enemies to reasonable limit
	var max_enemies_per_wave = 15
	var final_enemy_count = min(enemy_count, max_enemies_per_wave)
	
	# Generate enemies for faction A
	var enemies_this_wave = 0
	for i in range(final_enemy_count):
		var is_elite_enemy = randf() < elite_chance * difficulty_multiplier and not state.boss_spawned
		var enemy_id
		if is_boss_wave and i == 0:
			enemy_id = "%s_w%d_boss" % [state.faction_a, state.current_wave]
		elif is_elite_enemy:
			enemy_id = "%s_w%d_elite_%d" % [state.faction_a, state.current_wave, enemies_this_wave]
		else:
			enemy_id = "%s_w%d_e%d" % [state.faction_a, state.current_wave, enemies_this_wave]
		
		state.participants_a.append(enemy_id)
		enemies_this_wave += 1
	
	# Generate enemies for faction B similarly
	for i in range(final_enemy_count):
		var is_elite_b = randf() < elite_chance * difficulty_multiplier and not state.boss_spawned
		
		var enemy_b_id
		if is_boss_wave and i == 0:
			enemy_b_id = "%s_w%d_boss" % [state.faction_b, state.current_wave]
		elif is_elite_b:
			enemy_b_id = "%s_w%d_elite_%d" % [state.faction_b, state.current_wave, enemies_this_wave]
		else:
			enemy_b_id = "%s_w%d_e%d" % [state.faction_b, state.current_wave, enemies_this_wave]
		
		state.participants_b.append(enemy_b_id)
		enemies_this_wave += 1
	
	# Reset wave counters
	state.wave_enemies_defeated = 0
	state.wave_timer_max = state.wave_interval * difficulty_multiplier
	state.wave_timer_countdown = state.wave_interval * difficulty_multiplier
	state.wave_enemies_spawned = final_enemy_count * 2  # A + B
	state.wave_boss_spawned = is_boss_wave
	wave_started.emit(state.id, state.current_wave)

func get_wave_enemy_count(state: Dictionary) -> int:
	var wave_config = state.wave_config
	var base_count = wave_config.get("enemy_count_base", 3)
	var scale = wave_config.get("enemy_count_scale", 1.0)
	return int(base_count * pow(scale * state.wave_difficulty_multiplier, state.current_wave)) * 2  # A + B

func spawn_boss(state: Dictionary) -> void:
	# Spawn a boss enemy on the current wave
	if state.boss_spawned:
		return
	
	var boss_id = "%s_w%d_boss" % [state.faction_a, state.current_wave]
	state.participants_a.append(boss_id)
	state.boss_spawned = true
	state.boss_battle_id = state.id
	state.boss_battle_wave = state.current_wave
	state.boss_phase = 1
	state.boss_hp = int(boss_base_hp * boss_hp_multiplier)
	state.boss_weak_points = boss_weak_points["phase_1"]
	state.boss_ability_cooldown = 0
	state.wave_boss_spawned = true
	boss_spawned.emit(state.id, boss_id, state.current_wave)

func complete_wave(battle_id: String) -> void:
	if not active_battles.has(battle_id):
		return
	
	var state = active_battles[battle_id]
	var wave_config = state.wave_config
	var total_waves = wave_config.get("total_waves", 3)
	
	# Generar botín por oleada completada
	var wave_loot = generate_wave_loot(state)
	state.wave_loot.append(wave_loot)
	wave_completed.emit(battle_id, state.current_wave, wave_loot)
	loot_dropped.emit(battle_id, wave_loot)
	
	# Increment difficulty for next wave
	state.wave_difficulty_multiplier *= 1.15  # 15% increase per wave
	
	# Verificar si hay más oleadas
	if state.current_wave >= total_waves:
		# Batalla terminada - determinar ganador por participantes restantes
		if state.participants_a.size() > state.participants_b.size():
			end_battle_internal(battle_id, "faction_a")
		elif state.participants_b.size() > state.participants_a.size():
			end_battle_internal(battle_id, "faction_b")
		else:
			# Empate - ganador aleatorio
			var winner = "faction_a" if randf() < 0.5 else "faction_b"
			end_battle_internal(battle_id, winner)
	else:
		# Pasar a la siguiente oleada
		state.current_wave += 1
		state.boss_spawned = false  # Reset boss spawn flag for next wave
		spawn_wave_enemies(state)

func generate_wave_loot(state: Dictionary) -> Dictionary:
	var battle_data = battles.get(state.id, {})
	var rewards = battle_data.get("rewards", {})
	var wave_config = state.wave_config
	var elite_chance = wave_config.get("elite_chance", 0.2)
	
	var loot = {
		"materials": [],
		"reputation": {},
		"special": []
	}
	
	# Materiales base por oleada
	var base_materials = ["material_restos", "material_aleacion", "material_fibra", "material_cristal"]
	for mat in base_materials:
		if randf() < 0.4:
			loot.materials.append(mat)
	
	# Reputación por oleada completada
	var faction_a_rep = wave_config.get("reputation_per_wave", 1)
	var faction_b_rep = wave_config.get("reputation_per_wave", 1)
	
	loot.reputation[state.faction_a] = faction_a_rep
	loot.reputation[state.faction_b] = faction_b_rep
	
	# Objetos especiales (probabilidad baja)
	if randf() < 0.1:
		loot.special.append("objeto_especial_%s" % ["material_aleacion", "material_fibra", "material_cristal"][randi_range(0, 2)])
	
	# Elite drop
	if randf() < elite_chance:
		loot.special.append("item_elite_%s" % ["armadura", "arma", "accesorio"][randi_range(0, 2)])
	
	return loot

func apply_random_casualty(state: Dictionary) -> void:
	if state.participants_a.size() > 0 and randf() < 0.5:
		var defeated_id = state.participants_a[randi_range(0, state.participants_a.size() - 1)]
		state.participants_a.erase(defeated_id)
		unit_defeated.emit(defeated_id, state.faction_a, state.id)
		if state.boss_spawned and state.boss_battle_id == state.id and state.boss_hp > 0:
			state.boss_hp -= 10  # Damage to boss
			if state.boss_hp <= 0:
				# Boss defeated - change phase
				if state.boss_phase >= 3:
					# Boss defeated entirely
					state.participants_a.erase(state.boss_battle_id)
					state.boss_spawned = false
					state.boss_battle_id = ""
					state.boss_hp = 0
				else:
					# New phase
					state.boss_phase += 1
					state.boss_hp = int(boss_base_hp * boss_hp_multiplier)
					state.boss_weak_points = boss_weak_points["phase_%d" % state.boss_phase]
					boss_phase_changed.emit(state.id, state.boss_battle_id, state.boss_phase)
				if state.state == "active":
					state.wave_enemies_defeated += 1
	elif state.participants_b.size() > 0:
		var defeated_id = state.participants_b[randi_range(0, state.participants_b.size() - 1)]
		state.participants_b.erase(defeated_id)
		unit_defeated.emit(defeated_id, state.faction_b, state.id)
		if state.state == "active":
			state.wave_enemies_defeated += 1

func apply_battle_event(state: Dictionary, event_id: String) -> void:
	var event = battle_events.get(event_id, {})
	var effect = event.get("effect", "")
	
	if effect == "surprise_attack":
		if state.participants_a.size() > 0:
			var defeated_id = state.participants_a[randi_range(0, state.participants_a.size() - 1)]
			state.participants_a.erase(defeated_id)
			unit_defeated.emit(defeated_id, state.faction_a, state.id)
			if state.state == "active":
				state.wave_enemies_defeated += 1
	elif effect == "reinforcements":
		if state.participants_a.size() < state.max_participants:
			state.participants_a.append("reinforcement_%d" % state.turn)
		elif effect == "direct_confrontation":
		if state.participants_a.size() > 0:
			state.participants_a.remove_at(randi_range(0, state.participants_a.size() - 1))
		if state.participants_b.size() > 0:
			state.participants_b.remove_at(randi_range(0, state.participants_b.size() - 1))
			unit_defeated.emit(state.participants_a[randi_range(0, state.participants_a.size() - 1)], state.faction_a, state.id)
			unit_defeated.emit(state.participants_b[randi_range(0, state.participants_b.size() - 1)], state.faction_b, state.id)
			if state.state == "active":
				state.wave_enemies_defeated += 2

func apply_ai_tactic(state: Dictionary, faction: String, tactic: String) -> void:
	# Apply AI tactics during battle
	if tactic == "flanking":
		# Flanking attack - 30% chance to hit vulnerable target
		if randf() < 0.30:
			battle_ai_tactic_used.emit(state.id, faction, tactic)
			# Flanking reduces enemy defense by 20% for one turn
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(defeated_id)
				unit_defeated.emit(defeated_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1
				battle_ai_tactic_used.emit(state.id, state.faction_a, "flanking")

	elif tactic == "tactical_retreat":
		# Tactical retreat - retreat wounded units to heal
		if randf() < 0.35:
			battle_ai_tactic_used.emit(state.id, faction, tactic)
			# Retreat 1 unit from battle
			if state.participants_b.size() > 0:
				retreat_idx = randi_range(0, state.participants_b.size() - 1)
				retreat_id = state.participants_b[retreat_idx]
				state.participants_b.erase(retreat_id)
				unit_defeated.emit(retreat_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

	elif tactic == "skill_use":
		# Use special ability - chance to deal extra damage
		if randf() < 0.40:
			battle_ai_tactic_used.emit(state.id, faction, tactic)
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(target_id)
				unit_defeated.emit(target_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

	elif tactic == "coordinated_attack":
		# Coordinate attack on weakest target
		if randf() < 0.45:
			battle_ai_tactic_used.emit(state.id, faction, tactic)
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(target_id)
				unit_defeated.emit(target_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

	elif tactic == "defensive_stance":
		# Defensive stance - reduce damage taken
		if randf() < 0.5:
			battle_ai_tactic_used.emit(state.id, faction, "defensive_stance")
			if state.state == "active":
				state.wave_enemies_defeated += 1

	elif tactic == "ranged_bombardment":
		# Ranged bombardment - attack from distance
		if randf() < 0.3:
			battle_ai_tactic_used.emit(state.id, faction, "ranged_bombardment")
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(target_id)
				unit_defeated.emit(target_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

	elif tactic == "ambush":
		# Surprise attack with surprise bonus
		if randf() < 0.25:
			battle_ai_tactic_used.emit(state.id, faction, "ambush")
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(target_id)
				unit_defeated.emit(target_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

	elif tactic == "shield_wall":
		# Shield wall - increase defense
		if randf() < 0.35:
			battle_ai_tactic_used.emit(state.id, faction, "shield_wall")
			if state.state == "active":
				state.wave_enemies_defeated += 1

	elif tactic == "hit_and_run":
		# Hit and run - quick attack then retreat
		if randf() < 0.3:
			battle_ai_tactic_used.emit(state.id, faction, "hit_and_run")
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(target_id)
				unit_defeated.emit(target_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

	elif tactic == "focus_fire":
		# Focus fire - concentrate fire on single target
		if randf() < 0.45:
			battle_ai_tactic_used.emit(state.id, faction, "focus_fire")
			if state.participants_b.size() > 0:
				target_index = randi_range(0, state.participants_b.size() - 1)
				target_id = state.participants_b[target_index]
				state.participants_b.erase(target_id)
				unit_defeated.emit(target_id, state.faction_b, state.id)
				if state.state == "active":
					state.wave_enemies_defeated += 1

func apply_ai_tactics(state: Dictionary) -> None:
	# Apply AI tactics based on current battle state
	if state.state != "active":
		return

	faction_a_id = state.get("faction_a", "")
	faction_b_id = state.get("faction_b", "")
	
	# Determine if we should apply AI tactics based on battle state
	if state.participants_a.size() > 0 and state.participants_b.size() > 0:
		tactic_a = choose_ai_tactic(state, state.faction_a)
		tactic_b = choose_ai_tactic(state, state.faction_b)
		
		if tactic_a:
			apply_ai_tactic(state, state.faction_a, tactic_a)
		if tactic_b:
			apply_ai_tactic(state, state.faction_b, tactic_b)

func choose_ai_tactic(state: Dictionary, faction: String) -> String:
	# Choose an AI tactic based on current battle state
	var tactic_options = [
		{"tactic": "flanking", "chance": 0.20},
		{"tactic": "tactical_retreat", "chance": 0.30},
		{"tactic": "skill_use", "chance": 0.50},
		{"tactic": "coordinated_attack", "chance": 0.45},
		{"tactic": "defensive_stance", "chance": 0.50},
		{"tactic": "ranged_bombardment", "chance": 0.30},
		{"tactic": "ambush", "chance": 0.25},
		{"tactic": "shield_wall", "chance": 0.35},
		{"tactic": "hit_and_run", "chance": 0.30},
		{"tactic": "focus_fire", "chance": 0.45}
	]
	
	# Adjust tactic chances based on battle state
	if state.participants_a.size() > 0 and state.participants_b.size() > 0:
		if state.participants_a.size() > state.participants_b.size():
			# We have more units - use aggressive tactics
			tactic_options = [
				{"tactic": "flanking", "chance": 0.35},
				{"tactic": "focus_fire", "chance": 0.55},
				{"tactic": "skill_use", "chance": 0.60},
				{"tactic": "ranged_bombardment", "chance": 0.40}
			]
		elif state.participants_b.size() > state.participants_a.size():
			# We have fewer units - use defensive tactics
			tactic_chances = {
				"tactic": "tactical_retreat", "chance": 0.50},
				{"tactic": "shield_wall", "chance": 0.55},
				{"tactic": "skill_use", "chance": 0.65}
			]
			tactic_options = [
				{"tactic": "tactical_retreat", "chance": 0.50},
				{"tactic": "shield_wall", "chance": 0.55},
				{"tactic": "skill_use", "chance": 0.65}
			]
		else:
			# Even numbers - balanced tactics
			tactic_options = [
				{"tactic": "flanking", "chance": 0.30},
				{"tactic": "skill_use", "chance": 0.55},
				{"tactic": "coordinated_attack", "chance": 0.50},
				{"tactic": "ambush", "chance": 0.35}
			]

	# Random selection weighted by chances
	var roll = randf()
	var cumulative = 0.0
	for tactic_data in tactic_options:
		cumulative += tactic_data["chance"]
		if roll < cumulative:
			return tactic_data["tactic"]
	
	return "flanking"  # Default fallback

func execute_ai_tactics() -> void:
	# Execute AI tactics for all active battles
	for zone_id, state in active_battles.items():
		if state.state == "active":
			apply_ai_tactics(state)

	if not active_battles.has(battle_id):
		return
	
	var state = active_battles[battle_id]
	state.state = "ended"
	state.winner = winner
	
	# Consolidar todo el botín de las oleadas
	var total_loot = {
		"materials": [],
		"reputation": {},
		"special": []
	}
	
	for wave_loot in state.wave_loot:
		total_loot.materials.append_array(wave_loot.materials)
		for faction, rep in wave_loot.reputation:
			total_loot.reputation[faction] = total_loot.reputation.get(faction, 0) + rep
		total_loot.special.append_array(wave_loot.special)
	
	# Añadir recompensas finales de la batalla
	var battle_data = battles.get(battle_id, {})
	var rewards = battle_data.get("rewards", {})
	if rewards.has("winner"):
		total_loot.reputation[winner == "faction_a" ? state.faction_a : state.faction_b] = \
			total_loot.reputation.get(winner == "faction_a" ? state.faction_a : state.faction_b, 0) + 5
	if rewards.has("loser"):
		total_loot.reputation[winner == "faction_a" ? state.faction_b : state.faction_a] = \
			total_loot.reputation.get(winner == "faction_a" ? state.faction_b : state.faction_a, 0) - 2
	
	# Aplicar reputación
	for faction, amount in total_loot.reputation:
		change_reputation(faction, amount)
	
	battle_ended.emit(battle_id, winner, {
		"loot": total_loot,
		"final_rewards": rewards
	})
	
	battle_history.append(state)
	active_battles.erase(battle_id)

func end_battle(battle_id: String, winner: String) -> void:
	if active_battles.has(battle_id):
		end_battle_internal(battle_id, winner)

func get_battle_stats() -> Dictionary:
	return {
		"total_battles": battle_history.size() + active_battles.size(),
		"active_battles": active_battles.size(),
		"completed_battles": battle_history.size(),
		"factions": faction_reputation
	}

func trigger_battle_event(event_id: String, battle_id: String) -> void:
	if battle_events.has(event_id) and active_battles.has(battle_id):
		var state = active_battles[battle_id]
		state.events_triggered.append(event_id)
		battle_event_triggered.emit(event_id, battle_id)
		apply_battle_event(active_battles[battle_id], event_id)

func get_reputation(faction: String) -> int:
	return faction_reputation.get(faction, 0)

func change_reputation(faction: String, amount: int) -> void:
	var current: int = faction_reputation.get(faction, 0)
	faction_reputation[faction] = max(0, current + amount)
	reputation_changed.emit(faction, amount)

func get_battle(battle_id: String) -> Dictionary:
	return battles.get(battle_id, null)

func get_faction_info(faction: String) -> Dictionary:
	return {
		"name": {
			"jubilado": "Jubilados",
			"mohocrata": "Mohócratas",
			"plegado": "Plegados",
			"grux": "Grux",
			"eco": "Ecos",
			"manada": "Manadas"
		}.get(faction, faction),
		"rival": {
			"jubilado": "mohocrata",
			"mohocrata": "jubilado",
			"plegado": "grux",
			"grux": "plegado",
			"eco": "manada",
			"manada": "eco"
		}.get(faction, "unknown")
	}

func get_battle_stats() -> Dictionary:
	return {
		"total_battles": battle_history.size() + active_battles.size(),
		"active_battles": active_battles.size(),
		"completed_battles": battle_history.size(),
		"factions": faction_reputation
	}

func initialize_reputation() -> void:
	for faction in ["jubilado", "mohocrata", "plegado", "grux", "eco", "manada"]:
		faction_reputation[faction] = 0

func load_battles() -> void:
	var battles_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/combat/battles.json"))
	if battles_data.has("battles"):
		for battle_data in battles_data["battles"]:
			battles[battle_data["id"]] = battle_data
	if battles_data.has("battle_events"):
		for event_data in battles_data["battle_events"]:
			battle_events[event_data["id"]] = event_data

func _ready() -> void:
	load_battles()
	initialize_reputation()
