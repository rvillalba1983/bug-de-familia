class_name TacticalView
extends Control
## Vista táctica de batalla para supervisar y gestionar batallas entre facciones.

@export var battle_id: String = ""
@export var show_participants: bool = true
@export var show_participant_details: bool = false

var battle_state: Dictionary = {}
var selected_unit: String = ""
var turn_number: int = 0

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
		if turn_number < 1:
			turn_number = 1
		# Aquí iría la lógica de actualización visual

func _unhandled_input(event) -> void:
	if event is InputEventMouseButton and event.pressed and show_participants:
		# Lógica de selección de unidades (simplificada)
		pass

func _draw() -> void:
	# Dibujar interfaz de batalla (simplificada)
	# En una implementación completa, aquí habría un mapa táctico con unidades
	CanvasItem.draw_rect(Rect2(0, 0, 200, 200), Color8.BLACK)
	
	# Mostrar información de la batalla
	var battle = get_node("/root/CombatSystem").get_battle(battle_id)
	if battle != null:
		var font = get_font("GlobalFont")
		var pos = Vector2(10, 10)
		CanvasItem.draw_text(font, pos, "Batalla: " + battle_id)
		CanvasItem.draw_text(font, Vector2(10, 25), "Turno: " + str(turn_number))
		
		# Mostrar participantes si está habilitado
		if show_participants and battle_state.has("participants_a"):
			CanvasItem.draw_text(font, Vector2(10, 50), "Facción A: " + str(battle_state.participants_a.size()) + " unidades")
			CanvasItem.draw_text(font, Vector2(10, 70), "Facción B: " + str(battle_state.participants_b.size()) + " unidades")

func next_turn() -> void:
	# Avanzar al siguiente turno
	if battle_state.has(battle_id):
		# En una implementación completa, aquí habría lógica para cambiar de turno
		turn_number += 1

func retreat() -> void:
# Retirarse de la batalla
	pass
