extends Node2D

var health = 10

func _ready() -> void:

# Called when the node enters the scene tree for the first time.
func damage(damage: int):
	health -= damage
	if health <= 0:
		die()

func die():
	print("enemy die")
	queue_free()
