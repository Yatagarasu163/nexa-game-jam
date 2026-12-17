extends Control

@export var furniture_size: Vector2 = Vector2(128, 128)
@export var slide_speed: float = 100
@onready var sprite: Sprite2D = $Sprite2D

var assigned_item: Node2D
var loaded_item: bool = false
var initialization_complete = false
var reparented: bool = false
var is_moving_item: bool = false
var target_position: Vector2

func _ready() -> void:
	custom_minimum_size = furniture_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	if loaded_item and !initialization_complete:
		if !reparented:
			assigned_item.reparent(self, true)
			assigned_item.start_swing()
		if (assigned_item.global_position - (global_position + ((sprite.texture.get_size() * sprite.scale) / 2))).length() > 1:
			assigned_item.global_position = lerp(assigned_item.global_position, global_position + ((sprite.texture.get_size() * sprite.scale) / 2), GameManager.SMOOTHING_FACTOR)
		else:
			print("Name: ", name, ". Initialization complete!")
			initialization_complete = true
			add_furniture(assigned_item)
			assigned_item.stop_swing()
	
	if is_moving_item:
		if (assigned_item.global_position - target_position).length() > 5:
			assigned_item.global_position = lerp(assigned_item.global_position, target_position, GameManager.SMOOTHING_FACTOR)
		else:
			is_moving_item = false
			assigned_item.stop_swing()
			assigned_item.global_position = target_position
			assigned_item.reparent(self, true)
			assigned_item.original_parent = self


func add_furniture(furniture: Node2D) -> bool:
	if assigned_item == null:
		furniture.rotate_tween(true)
		assigned_item = furniture
		target_position = global_position + ((sprite.texture.get_size() * sprite.scale) / 2)
		furniture.start_swing()
		is_moving_item = true
		return true
	return false
