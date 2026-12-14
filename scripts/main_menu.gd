extends Control

@onready var play_button = $ButtonContainer/Play
@onready var settings_button = $ButtonContainer/Settings
@onready var credits_button = $ButtonContainer/Credits

func _on_play_button_pressed():
	GameManager.get_child(0).play(0.0)
	if ResourceLoader.exists("res://scenes/main_game.tscn"):
		get_tree().change_scene_to_file("res://scenes/main_game.tscn")
	else: print("doesnt exist")

func _on_settings_button_pressed():
	$SettingsPopup.visible = true

func _on_credits_button_pressed():
	$CreditsPopup.visible = true

func _on_youtube_meta_clicked(meta: Variant) -> void:
	OS.shell_open(str(meta))

func _on_main_menu_pressed() -> void:
	$CreditsPopup.visible = false

func _on_settings_mm_pressed() -> void:
	$SettingsPopup.visible = false
