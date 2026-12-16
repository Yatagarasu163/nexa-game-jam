extends Control

@onready var inventory: HBoxContainer = $CanvasLayer/Inventory
@onready var rect: ColorRect = $CanvasLayer/ColorRect
@onready var inventory_slot: PackedScene = preload("res://Prefabs/Inventory Slot.tscn")
@onready var submit_button: Button = $CanvasLayer/Button
@onready var next_button: Button = $CanvasLayer/NextButton

var slots: Array = []
var submit_start_position_y: float
var summon_next_button: bool = false

func _ready() -> void:
	GameManager.inventory = self
	await get_tree().create_timer(1).timeout
	GameManager.initialize()
	submit_start_position_y = rect.global_position.y + 1000
	submit_button.global_position.x = get_viewport_rect().size.x * 0.8
	submit_button.global_position.y = submit_start_position_y
	next_button.global_position.x = get_viewport_rect().size.x * 0.8
	next_button.global_position.y = submit_start_position_y 
	next_button.size = submit_button.size
	next_button.text = "Next"
	

func _process(_delta: float) -> void:
	if is_mouse_inside_inventory():
		GameManager.is_in_inventory_area = true
	else:
		GameManager.is_in_inventory_area = false
	
	if GameManager.inventory_count <= 0:
		if submit_button.global_position.y - rect.global_position.y > 0: 
			submit_button.global_position.y = lerp(submit_button.global_position.y, rect.global_position.y - (submit_button.size.y	/ 2) , GameManager.SMOOTHING_FACTOR)
		else:
			submit_button.global_position.y = rect.global_position.y - (submit_button.size.y / 2)
	else:
		if submit_button.global_position.y - submit_start_position_y > 100:
			submit_button.global_position.y = lerp(submit_button.global_position.y, submit_start_position_y, GameManager.SMOOTHING_FACTOR)
		else:
			submit_button.global_position.y = submit_start_position_y
	
	if summon_next_button: 
		if next_button.global_position.y - rect.global_position.y > 0:
			next_button.global_position.y = lerp(next_button.global_position.y, rect.global_position.y - (next_button.size.y / 2), GameManager.SMOOTHING_FACTOR)
		else:
			next_button.global_position.y = rect.global_position.y - (next_button.size.y / 2)
			summon_next_button = false

func is_mouse_inside_inventory() -> bool:
	return rect.get_global_rect().has_point(rect.get_global_mouse_position())

func slot_furniture(furniture: Node2D) -> void:
	slots = inventory.get_children()
	for slot in slots:
		var has_item: bool = false
		for child in slot.get_children():
			if child.is_in_group("Furniture"):
				has_item = true
				break
		if has_item:
			continue
		else:
			if slot.add_furniture(furniture):
				break
			else:
				continue

func initialize_slots(slot_count: int):
	for child in inventory.get_children():
		child.queue_free()
	for i in range(slot_count):
		var slot: Control = inventory_slot.instantiate()
		inventory.add_child(slot)
		slot.assigned_item = GameManager.loaded_furnitures[i]
		slot.loaded_item = true
		await get_tree().create_timer(0.5).timeout


func _on_submit_button_pressed() -> void:
	submit_button.visible = false

	# Checking logic goes here

	next_button.visible = true
	next_button.global_position.x = get_viewport_rect().size.x * 0.8
	next_button.global_position.y = submit_start_position_y

	summon_next_button = true


	pass # Replace with function body.


func _on_next_button_pressed() -> void:
	pass # Replace with function body.
