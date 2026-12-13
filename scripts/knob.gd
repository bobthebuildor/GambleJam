extends Node2D

const MAX_ANGLE := 270.0
const STEPS := 10.0
const STEP_ANGLE:= MAX_ANGLE / STEPS

var is_dragging := false
var last_mouse_angle := 0.0
var current_value := 1

func _ready() -> void:
	$Area.input_event.connect(_on_area_input_event)
	$NumberDisplay.text = str(current_value)

func _process(delta: float) -> void:
	if is_dragging:
		var current_mouse_angle := global_position.angle_to_point(get_global_mouse_position())
		var delta_angle := angle_difference(last_mouse_angle, current_mouse_angle)
		$Sprite.rotation += delta_angle
		$Sprite.rotation_degrees = clampf($Sprite.rotation_degrees, 0.0, 270.0)
		last_mouse_angle = current_mouse_angle
		
		calculate_value()

func _on_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		is_dragging = true
		last_mouse_angle = global_position.angle_to_point(get_global_mouse_position())
		get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if is_dragging && event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && not event.pressed:
		is_dragging = false
		
		var step_index = calculate_value()
		$Sprite.rotation_degrees = clampf(step_index * STEP_ANGLE, 0.0, MAX_ANGLE)

func calculate_value():
	var step_index := roundi($Sprite.rotation_degrees / STEP_ANGLE)
	var old_value = current_value
	current_value = step_index + 1
	$NumberDisplay.text = str(current_value)
	get_parent().get_parent().change_total_value(current_value - old_value)
	return step_index
