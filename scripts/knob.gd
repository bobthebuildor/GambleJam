extends Node2D

const MAX_ANGLE := 270.0
const STEPS := 10.0
const STEP_ANGLE:= MAX_ANGLE / STEPS

var is_dragging := false
var last_mouse_angle := 0.0
var current_value := 1
var multiplier := 1
var secret: int
var difficulty: int = 1

var difficulty_pools: Dictionary = {
	1: { 1: 70, 2: 30 },
	2: { 1: 50, 2: 30, 3: 15, -1: 5 },
	3: { 1: 30, 2: 30, 3: 25, -1: 10, 4: 5 },
	4: { 2: 25, 3: 30, 4: 20, -1: 15, -2: 10 },
	5: { 3: 25, 4: 20, 5: 20, -1: 20, -2: 15 },
}

@onready var multiplier_display: RichTextLabel = $MultiplierDisplay

func _ready() -> void:
	difficulty = get_parent().get_parent().difficulty
	assign_multiplier()
	$Area.input_event.connect(_on_area_input_event)
	$NumberDisplay.text = str(current_value)

func _process(_delta: float) -> void:
	if is_dragging:
		if get_tree().current_scene.is_game_over: return
		var current_mouse_angle := global_position.angle_to_point(get_global_mouse_position())
		var delta_angle := angle_difference(last_mouse_angle, current_mouse_angle)
		$Sprite.rotation += delta_angle
		$Sprite.rotation_degrees = clampf($Sprite.rotation_degrees, 0.0, 270.0)
		last_mouse_angle = current_mouse_angle
		
		calculate_value()

func _on_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if get_tree().current_scene.is_game_over: is_dragging = false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		is_dragging = true
		last_mouse_angle = global_position.angle_to_point(get_global_mouse_position())
		get_viewport().set_input_as_handled()
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		$Sprite.rotation_degrees += STEP_ANGLE
		$Sprite.rotation_degrees = clampf($Sprite.rotation_degrees, 0.0, 270.0)
		calculate_value()
		last_mouse_angle = global_position.angle_to_point(get_global_mouse_position())
		get_viewport().set_input_as_handled()
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		$Sprite.rotation_degrees -= STEP_ANGLE
		$Sprite.rotation_degrees = clampf($Sprite.rotation_degrees, 0.0, 270.0)
		calculate_value()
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
	current_value = (step_index + 1) * multiplier
	$NumberDisplay.text = str(current_value)
	if (current_value - old_value) == 0:
		return step_index
	get_parent().get_parent().change_total_value(current_value - old_value, current_value)
	return step_index

func assign_multiplier():
	var clamped_diff = clamp(difficulty, 1, difficulty_pools.size())
	print(clamped_diff)
	var pool: Dictionary = difficulty_pools[clamped_diff]
	
	multiplier = _pick_weighted(pool)
	
	secret = randi_range(1, 11) * multiplier
	current_value = multiplier
	
	if multiplier < 0: multiplier_display.text = "[color=red]x" + str(multiplier) + "[/color]"
	elif multiplier == 1: multiplier_display.text = "[color=white]x" + str(multiplier) + "[/color]"
	elif multiplier > 1: multiplier_display.text = "[color=green]x" + str(multiplier) + "[/color]"

func set_multiplier(val: int):
	multiplier = val
	current_value = multiplier
	secret = randi_range(1, 11) * multiplier
	$NumberDisplay.text = str(current_value)
	
	if multiplier < 0: multiplier_display.text = "[color=red]x" + str(multiplier) + "[/color]"
	elif multiplier == 1: multiplier_display.text = "[color=white]x" + str(multiplier) + "[/color]"
	elif multiplier > 1: multiplier_display.text = "[color=green]x" + str(multiplier) + "[/color]"

func _pick_weighted(pool: Dictionary) -> int:
	var total_weight := 0
	for weight in pool.values():
		total_weight += weight
	
	var roll := randi_range(1, total_weight)
	var cumulative := 0
	
	for value in pool.keys():
		cumulative += pool[value]
		if roll <= cumulative:
			return value
	
	return pool.keys()[0]
