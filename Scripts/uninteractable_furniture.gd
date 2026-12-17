extends Node2D

func _on_area_2d_mouse_entered() -> void:
	GameManager.touching_furniture += 1

func _on_area_2d_mouse_exited() -> void:
	GameManager.touching_furniture -= 1

func orient(Direction: GameManager.Direction):
	pass
