extends CanvasLayer

@export var character_sprite: TextureRect
@export var character_dialouge: Label
@export var typing_speed: float = 0.05

var full_text: String = ""
var text_index: int = 0
var text_done: bool = false

func display_text(text: String = "default text") -> void:
	text_done = false
	character_dialouge.visible = true
	character_sprite.visible = true
	
	full_text = text
	text_index = 0
	character_dialouge.text = ""
	
	for i in range(full_text.length()):
		character_dialouge.text += full_text[i]
		await get_tree().create_timer(typing_speed).timeout
		if text_done: break
	text_done = true

func _ready() -> void:
	display_text("Hello! Welcome to feng shui!!!")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Space"):
		if text_done:
			character_dialouge.visible = false
			character_sprite.visible = false
		else:
			text_done = true
			character_dialouge.text = full_text
