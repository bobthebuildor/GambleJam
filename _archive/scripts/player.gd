extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var chip_scene: PackedScene

func _physics_process(delta: float) -> void:
	var vector := Input.get_vector("left", "right", "up", "down", 0)
	velocity.x = vector.x * SPEED
	velocity.y = vector.y * SPEED
	
	move_and_slide()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		shoot(get_global_mouse_position())
		

func shoot(target_position: Vector2):
	var chip := chip_scene.instantiate()
	chip.global_position = global_position
	get_tree().current_scene.add_child(chip)
	chip.reset_physics_interpolation()
	
	chip.launch_at(target_position)
