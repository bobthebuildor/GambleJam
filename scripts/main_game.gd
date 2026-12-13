extends Node2D

@export var knob_scene: PackedScene
@export var amount_of_knobs = 12
@export var min_spacing: float = 200.0
@export var center_radius: float = 220.0

@onready var current_amount_node: RichTextLabel = $CanvasLayer/CurrentAmount
@onready var knob_amount_node: RichTextLabel = $CanvasLayer/KnobAmount
@onready var wanted_amount_node: RichTextLabel = $CanvasLayer/WantedAmount

var positions: Array[Vector2] = []
var total_knob_value: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_knobs(amount_of_knobs)
	current_amount_node.text = str(total_knob_value)
 
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F5:
		spawn_knobs(amount_of_knobs)

func spawn_knobs(knobs: int):
	for c in $Knobs.get_children():
		c.queue_free()
	
	positions.clear()
	var screen_center := Vector2(960, 540)
	
	for i in knobs:
		var knob_position = Vector2.ZERO
		var valid := false
		var attempts := 0
		
		while not valid and attempts < 200:
			attempts += 1
			knob_position = Vector2(randi_range(120, 1800), randi_range(120, 960))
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
	
	total_knob_value = knobs

func change_total_value(diff: int):
	total_knob_value += diff
	current_amount_node.text = str(total_knob_value)
