class_name TacticalView
extends Control
## Vista táctica de batalla para supervisar y gestionar batallas entre facciones.

## Configuración visual
@export var battle_id: String = ""
@export var formation_mode: String = "none"  # none, line, wedge, circle
@export var show_health_bars: bool = true
@export var show_turn_indicator: bool = true
@export var mini_map_enabled: bool = false

var battle_state: Dictionary = {}
var selected_unit: String = ""
var turn_number: int = 0
var formation_icons: Dictionary = {"line": Vector2(0, -10), "wedge": Vector2(0, -10), "circle": Vector2(0, -10)}
var show_participants: bool = true
var show_participant_details: bool = false

func _ready() -> void:
	var battle_system = get_node_or_null("/root/CombatSystem")
	if battle_system != null:
		var battle = battle_system.get_battle(battle_id)
		if battle != null:
			battle_state = battle
			turn_number = 0
	mouse_filter = MOUSE_FILTER_STOP

func _process(delta: float) -> void:
	if battle_state.has(battle_id):
		# Actualizar número de turno cada segundo
		if turn_number < 99:
			turn_number += delta
			if turn_number >= 1:
				turn_number = clamp(turn_number, 0, 99)

func _unhandled_input(event) -> void:
	if event is InputEventMouseButton and event.pressed and show_participants:
		# Lógica simplificada de selección de unidad
		var mouse_pos = get_global_mouse_position()
		# Aquí podría haber lógica para seleccionar una unidad por posición

func _draw() -> void:
	# Dibujar interfaz de batalla
	draw_rect(Rect2(0, 0, 200, 200), Color.BLACK)
	
	var combat_system = get_node_or_null("/root/CombatSystem")
	var battle = combat_system.get_battle(battle_id) if combat_system != null else null
	if battle != null:
		var font = get_theme_default_font()
		draw_string(font, Vector2(10, 10), "Batalla: " + battle_id)
		
		# Mostrar turno
		if show_turn_indicator:
			draw_string(font, Vector2(10, 25), "Turno: " + str(turn_number))
		
		# Mostrar participantes y salud
		if show_health_bars and battle_state.has("participants_a"):
			var faction_a_size = battle_state.participants_a.size()
			var faction_b_size = battle_state.participants_b.size()
			var bar_width = 100.0 / max(1, max(faction_a_size, faction_b_size))
			var bar_height = 8.0
			var bar_y = 50
			# Barra de salud Facción A
			draw_rect(Rect2(10, bar_y, bar_width * faction_a_size, bar_height), Color.GREEN)
			# Barra de salud Facción B
			draw_rect(Rect2(10, bar_y + 15, bar_width * faction_b_size, bar_height), Color.RED)
		
		# Mini-mapa (si está habilitado)
		if mini_map_enabled:
			var mini_map_rect = Rect2(140, 10, 50, 50)
			draw_rect(mini_map_rect, Color.BLACK)
			# Dibujar posiciones de unidades (simuladas)
			var faction_a_count = battle_state.participants_a.size()
			var faction_b_count = battle_state.participants_b.size()
			var circle_size = 3.0
			for i in range(faction_a_count):
				var pos_a = Vector2(145 + i * 6, 20)
				draw_rect(Rect2(pos_a, Vector2(circle_size, circle_size)), Color.GREEN)
			for i in range(faction_b_count):
				var pos_b = Vector2(145 + i * 6, 35)
				draw_rect(Rect2(pos_b, Vector2(circle_size, circle_size)), Color.RED)
		
		# Información de formación
		if formation_mode != "none":
			var formation_text = "Formación: " + formation_mode
			draw_string(font, Vector2(10, 75), formation_text)

func set_formation_mode(new_mode: String) -> void:
	var valid_modes: Array[String] = ["none", "line", "wedge", "circle"]
	if new_mode in valid_modes:
		formation_mode = new_mode

func set_participant_positions(participants_a: Array[String], participants_b: Array[String]) -> void:
	# Aquí se podrían almacenar posiciones reales; por ahora solo actualizamos el estado interno
	pass

func next_turn() -> void:
	turn_number += 1

func retreat() -> void:
	# Retirarse de la batalla
	formation_mode = "none"
	turn_number = 0
	show_health_bars = false
	show_turn_indicator = false
	mini_map_enabled = false
