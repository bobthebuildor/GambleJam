extends Node2D

@export var speed: float = 800.0
var despawn_time: float = 3

var direction: Vector2 = Vector2.RIGHT
var time_alive: float = 0

func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	
	time_alive += delta
	if time_alive >= despawn_time:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	var parent = area.get_parent()
	
	if "Enemy" in parent.get_groups():
		parent.damage(10)

func launch_at(target_position: Vector2) -> void:
	direction = global_position.direction_to(target_position)
	rotation = direction.angle()
