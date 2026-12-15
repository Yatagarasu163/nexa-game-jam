extends Node2D

@export var items: Array[Control]


func _ready() -> void:
	for i in range(len(items)):
		var target_position = items[i].position
		
		if i % 2 == 0: items[i].position += 500 * Vector2.RIGHT
		else: items[i].position -= 500 * Vector2.RIGHT
		
		var control_tween = create_tween()
		control_tween.tween_property(
			items[i],
			"position",
			target_position,
			0.5
		).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	pass


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Level.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
