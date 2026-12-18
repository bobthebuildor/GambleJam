extends Node2D

@export var knob_scene: PackedScene
@export var knob_amount = 12
@export var min_spacing: float = 300.0
@export var center_radius: float = 220.0
@export var plus_time_on_win: float = 5.0

@onready var current_amount_node: RichTextLabel = $HUDLayer/Margin/CurrentAmountVBox/CurrentAmount
@onready var timer_node: RichTextLabel = $HUDLayer/Timer
@onready var target_amount_node: RichTextLabel = $HUDLayer/Margin/TargetAmountVBox/TargetAmount
@onready var stage_node: RichTextLabel = $HUDLayer/Margin/StageVBox/Stage
@onready var game_over_box: PanelContainer = $CanvasLayer/GameOverBox
@onready var blur: CanvasLayer = $Blur
@onready var pause_menu: PanelContainer = $CanvasLayer/PauseMenu
@onready var instructions: RichTextLabel = $CanvasLayer/Instructions

const DEFAULT_TIME_LEFT = 15.0

var current_stage: int = 1
var time_left: float = 15.0
var is_game_over: bool = false
var positions: Array[Vector2] = []
var total_knob_value: int
var target: int
var last_click_ms: int = 0
var game_started: bool = false
var difficulty := 1
 
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5: spawn_knobs(knob_amount)
		elif event.keycode == KEY_R: restart()
		elif event.keycode == KEY_ESCAPE && game_started: toggle_pause_menu()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and !game_started:
		game_started = true
		instructions.visible = false
		blur.visible = false
		timer_node.visible = true
		
		init_new_stage(current_stage)
		current_amount_node.text = str(total_knob_value)

func _process(delta: float) -> void:
	if is_game_over: return
	
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		is_game_over = true
		$LossAudio.play(0.0)
		timer_node.text = "[color=red]0.0[/color]"
		game_over_box.visible = true
		game_over_box.mouse_filter = Control.MOUSE_FILTER_STOP
	
	timer_node.text = "%.1f" % time_left

func spawn_knobs(knobs: int):
	for c in $Knobs.get_children():
		$Knobs.remove_child(c)
		c.queue_free()
	
	positions.clear()
	var screen_center := Vector2(960, 540)
	
	for i in knobs:
		var knob_position = Vector2.ZERO
		var valid := false
		var attempts := 0
		
		while not valid and attempts < 200:
			attempts += 1
			knob_position = Vector2(randi_range(120, 1800), randi_range(120, 700))
			if knob_position.distance_to(screen_center) < center_radius:
				continue
			
			valid = true
			
			for p in positions:
				if knob_position.distance_to(p) < min_spacing:
					valid = false
					break
		
		if valid:
			positions.append(knob_position)
			var knob := knob_scene.instantiate()
			knob.scale = Vector2(0.25, 0.25)
			knob.position = knob_position
			$Knobs.add_child(knob)
	
	if $Knobs.get_child_count() > 0: $Knobs.get_child(0).set_multiplier(1)
	
	total_knob_value = 0
	for knob in $Knobs.get_children(): total_knob_value += knob.multiplier

func change_total_value(diff: int, knob_val):
	total_knob_value += diff
	current_amount_node.text = str(total_knob_value)
	
	var now := Time.get_ticks_msec()
	if now - last_click_ms > 45:
		last_click_ms = now
		$KnobAudio.pitch_scale = remap(knob_val, 1, 11, 0.75, 1.45)
		$KnobAudio.play(0.0)
	
	if total_knob_value == target:
		current_amount_node.text = "[color=green]" + str(total_knob_value) + "[/color]"
		
		get_tree().paused = true
		await get_tree().create_timer(0.5, true).timeout
		get_tree().paused = false
		
		current_stage += 1
		time_left += plus_time_on_win
		init_new_stage(current_stage)
		current_amount_node.text = str(total_knob_value)
		$WinAudio.play(0.0)

func init_new_stage(stage: int):
	difficulty = int((stage - 1) / 5.0) + 1
	
	stage_node.text = str(stage)
	timer_node.text = str(DEFAULT_TIME_LEFT)
	time_left = DEFAULT_TIME_LEFT
	
	knob_amount = stage + 1
	if knob_amount > 15: knob_amount = 15
	
	spawn_knobs(knob_amount)
	
	target = 0
	for knob in $Knobs.get_children():
		target += knob.secret
	
	if target == 0:
		init_new_stage(stage)
		return
	
	target_amount_node.text = str(target)

func _on_restart_pressed() -> void:
	GameManager.get_child(0).play(0.0)
	restart()

func restart():
	toggle_pause_menu()
	
	current_stage = 1
	time_left = 20.0
	is_game_over = false
	init_new_stage(current_stage)
	current_amount_node.text = str(total_knob_value)
	game_over_box.visible = false
	game_over_box.mouse_filter = Control.MOUSE_FILTER_PASS

func _on_main_menu_pressed() -> void:
	GameManager.get_child(0).play(0.0)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func toggle_pause_menu():
	get_tree().paused = !get_tree().paused 
	pause_menu.visible = !pause_menu.visible
	blur.visible = !blur.visible

func _on_p_resume_pressed() -> void: GameManager.get_child(0).play(0.0); toggle_pause_menu()

func _on_p_restart_pressed() -> void: GameManager.get_child(0).play(0.0); restart()

func _on_p_settings_pressed() -> void: GameManager.get_child(1).visible = !GameManager.get_child(1).visible

func _on_p_main_menu_pressed() -> void:
	get_tree().paused = !get_tree().paused 
	GameManager.get_child(0).play(0.0)
	if ResourceLoader.exists("res://scenes/main_menu.tscn"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
