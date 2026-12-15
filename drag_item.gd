extends Button
class_name drag_item

@export var _drop_manager: drop_manager

var isHeld: bool = false
var offset: Vector2 = Vector2(50, 50)
var old_position: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if isHeld:
		position = get_global_mouse_position() - offset

func _on_button_down() -> void:
	isHeld = true

func _on_button_up() -> void:
	isHeld = false
	position = round(position / 100.0) * 100
	print(position/100)
	if _drop_manager.check_space(position/100, old_position/100):
		old_position = position
	else:
		position = old_position
