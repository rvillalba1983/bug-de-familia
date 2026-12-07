class_name TacticalView
extends Control
## Vista táctica de batalla para supervisar y gestionar batallas entre facciones.

## Configuración visual
export (int, hint_bits=16) var battle_id: String = ""
export (int, hint_bits=16) var formation_mode: String = "none"  # none, line, wedge, circle
export (bool) var show_health_bars: bool = true
export (bool) var show_turn_indicator: bool = true
export (bool) var mini_map_enabled: bool = false

var battle_state: Dictionary = {}
var selected_unit: String = ""
var turn_number: int = 0
var formation_icons: Dictionary = {"line": Vector2(0, -10), "wedge": Vector2(0, -10), "circle": Vector2(0, -10)}

func _ready() -> void:
	var battle_system = get_node("/root/CombatSystem")
	if battle_system != null:
		var battle = battle_system.get_battle(battle_id)
		if battle != null:
			battle_state = battle
			turn_number = 0
	process_mouse_event = true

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
	CanvasItem.draw_rect(Rect2(0, 0, 200, 200), Color8.BLACK)
	
	var battle = get_node("/root/CombatSystem").get_battle(battle_id)
	if battle != null:
		var font = get_font("GlobalFont")
		var pos = Vector2(10, 10)
		CanvasItem.draw_text(font, pos, "Batalla: " + battle_id)
		
		# Mostrar turno
		if show_turn_indicator:
			CanvasItem.draw_text(font, Vector2(10, 25), "Turno: " + str(turn_number))
		
		# Mostrar participantes y salud
		if show_health_bars and battle_state.has("participants_a"):
			var faction_a_size = battle_state.participants_a.size()
			var faction_b_size = battle_state.participants_b.size()
			var bar_width = 100.0 / max(1, max(faction_a_size, faction_b_size))
			var bar_height = 8.0
			var bar_y = 50
			# Barra de salud Facción A
			CanvasItem.draw_rect(Rect2(10, bar_y, bar_width * faction_a_size, bar_height), Color8.GREEN)
			# Barra de salud Facción B
			CanvasItem.draw_rect(Rect2(10, bar_y + 15), bar_width * faction_b_size, bar_height, Color8.RED)
		
		# Mini-mapa (si está habilitado)
		if mini_map_enabled:
			var mini_map_rect = Rect2(140, 10, 50, 50)
			CanvasItem.draw_rect(mini_map_rect, Color8.BLACK)
			# Dibujar posiciones de unidades (simuladas)
			var faction_a_count = battle_state.participants_a.size()
			var faction_b_count = battle_state.participants_b.size()
			var circle_size = 3.0
			for i in range(faction_a_size):
				var pos = Vector2(145 + i * 6, 20)
				CanvasItem.draw_rect(Rect2(pos, Vector2(circle_size, circle_size)), Color8.GREEN)
			for i in range(faction_b_size):
				var pos = Vector2(145 + i * 6, 35)
				CanvasItem.draw_rect(Rect2(pos, Vector2(circle_size, circle_size)), Color8.RED)
		
		# Información de formación
		if formation_mode != "none":
			var formation_text = "Formación: " + formation_mode
			CanvasItem.draw_text(font, Vector2(10, 75), formation_text)

func set_formation_mode(new_mode: String) -> void:
	var valid_modes: Array[String] = ["none", "line", "wedge", "circle"]
	if new_mode in valid_modes:
		formation_mode = new_mode

func set_participant_positions(participants_a: Array[String], participants_b: Array[String]) -> void:
	# Aquí se podrían almacenar posiciones reales; por ahora solo actualizamos el estado interno
	pass

func retreat() -> void:
	# Retirarse de la batalla
	formation_mode = "none"
	turn_number = 0
