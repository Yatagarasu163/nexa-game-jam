extends Control

@export var furniture_size: Vector2 = Vector2(128, 128)

func _ready() -> void:
    custom_minimum_size = furniture_size
    mouse_filter = Control.MOUSE_FILTER_IGNORE

func add_furniture(furniture: Node2D) -> void:
    furniture.reparent(self, true)
    furniture.global_position = global_position + (size / 2)
    furniture.z_index = 10
    furniture.print_diagnostics()