extends Camera2D

@export_group("CAMERA SHAKE")
@export var shake_strength: float = 5.0
@export var shake_decay: float = 15.0
@export var move_speed: float = 500.0

var shake_amount: float = 0.0
var original_offset: Vector2

func _ready() -> void:
	original_offset = offset
	GameManager.camera = self

func _process(delta: float) -> void: 
	if shake_amount > 0.0:
		offset = original_offset + Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
		shake_amount = move_toward(
			shake_amount, 
			0.0, 
			shake_decay * delta
		)
	else:
		offset = original_offset
	
	#movement(delta)

func movement(delta: float):
	var direction = Input.get_vector("Left", "Right", "Up", "Down")
	if direction.length() > 0:
		direction = direction.normalized()
	position += direction * move_speed * delta

func shake_camera() -> void:
	shake_amount = max(shake_amount, shake_strength)
