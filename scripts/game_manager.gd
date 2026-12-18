extends Control

@onready var bus_index := AudioServer.get_bus_index("Master")
@onready var click_audio: AudioStreamPlayer = $ClickAudio

var last_volume := 1.0

func _on_volume_slider_value_changed(value: float) -> void:
	print("changed")
	if value <= 0.0:
		AudioServer.set_bus_mute(bus_index, true)
	else:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))
	
	click_audio.play(0.0)
	last_volume = value

func _on_main_menu_pressed() -> void:
	GameManager.get_child(0).play(0.0)
	$CanvasLayer.visible = !$CanvasLayer.visible
