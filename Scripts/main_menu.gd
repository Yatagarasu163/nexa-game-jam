extends MenuParent


func _on_start_button_pressed() -> void:
	AudioManager.play_sfx(AudioManager.SFX.CLICK)
	get_tree().change_scene_to_file("res://Scenes/Level.tscn")


func _on_quit_button_pressed() -> void:
	AudioManager.play_sfx(AudioManager.SFX.CLICK)
	get_tree().quit()
