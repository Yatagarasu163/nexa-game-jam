extends CanvasLayer

@export var character_sprite: TextureRect
@export var character_dialouge: Label
@export var typing_speed: float = 0.05

var text_array: Array[String] = [
	"Hello! Welcome to Feng Shui!!! (Space to continue)",
	"In this game, you will be rearranging furnitures.",
	"Every level (one for now) will have...",
	"1 to 5 furnitures for you to arrange.",
	"Each time, there are a set of rules...",
	"based on traditional Chinese Feng Shui...",
	"such as not having your foot face the door...",
	"from the bed, or having certain things in certain...",
	"corners of the room.",
	"Drag furnitures with your left mouse button...",
	"and rotate them with your right!",
	"Once complete, click submit and you will have your score!",
	"Good luck!",
	"You can also press ESC to skip this next time!"
]
var full_text: String = ""
var text_done: bool = false
var array_index: int = 0
var array_done: bool = false

func display_text(text: String = "default text") -> void:
	text_done = false
	character_dialouge.visible = true
	character_sprite.visible = true
	
	full_text = text
	var text_index:int  = 0
	character_dialouge.text = ""
	
	for i in range(full_text.length()):
		character_dialouge.text += full_text[i]
		await get_tree().create_timer(typing_speed).timeout
		if text_done: break
	text_done = true

func _ready() -> void:
	array_index = 0
	display_text(text_array[array_index])
	GameManager.can_quit = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Space") and !array_done:
		array_index += 1
		if text_done and array_index <= text_array.size() - 1:
			display_text(text_array[array_index])
			character_sprite.visible = true
		elif array_index > text_array.size():
			character_dialouge.visible = false
			character_sprite.visible = false
			array_done = true
			GameManager.can_quit = true
	if Input.is_action_just_pressed("Escape"):
		character_dialouge.visible = false
		character_sprite.visible = false
		if array_index <= text_array.size() - 1:
			await get_tree().create_timer(1.0).timeout
			GameManager.can_quit = true
