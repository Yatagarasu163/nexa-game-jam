extends Node2D

@export var items: Array[Control]

var bounce_duration: float = 2.0
var bounce_amount: float = 2.0

func _ready() -> void:
	for i in range(len(items)):
		var target_position = items[i].position
		
		if i % 2 == 0: items[i].position += 1000 * Vector2.RIGHT
		else: items[i].position -= 1000 * Vector2.RIGHT
		
		var control_tween = create_tween()
		control_tween.tween_interval(i * 0.25)
		control_tween.tween_property(
			items[i],
			"position",
			target_position,
			0.5
		).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
		control_tween.tween_callback(set_bounce.bind(items[i]))

func set_bounce(item: Control):
	var bounce_tween = create_tween()
	bounce_tween.set_loops()
	
	bounce_tween.tween_property(
		item, 
		"position",
		item.position + Vector2.UP * bounce_amount,
		bounce_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bounce_tween.tween_property(
		item, 
		"position",
		item.position - Vector2.UP * bounce_amount,
		bounce_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _process(_delta: float) -> void:
	pass


func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Level.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
