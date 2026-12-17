extends Control

@onready var inventory: HBoxContainer = $CanvasLayer/Inventory
@onready var rect: = $CanvasLayer/NinePatchRect
@onready var inventory_slot: PackedScene = preload("res://Prefabs/Inventory Slot.tscn")
@onready var submit_button: Button = $CanvasLayer/Button
@onready var next_button: Button = $CanvasLayer/NextButton
@onready var complete_screen: ColorRect = $CanvasLayer/ColorRect
@onready var score_label: Label = $CanvasLayer/ColorRect/Label2

var slots: Array = []
var submit_start_position_y: float
var summon_next_button: bool = false
var inventory_filled: bool = false
var inventory_check_timer: float = 0.0
var is_submit_button_pressed: bool = false
var is_initialized: bool = false

func _ready() -> void:
	GameManager.reset_game()

	complete_screen.visible = false
	submit_button.visible = false
	next_button.visible = false
	submit_start_position_y = rect.global_position.y + 1000
	submit_button.global_position.x = get_viewport_rect().size.x * 0.8
	submit_button.global_position.y = submit_start_position_y
	next_button.global_position.x = get_viewport_rect().size.x * 0.8
	next_button.global_position.y = submit_start_position_y 
	next_button.size = submit_button.size
	next_button.text = "Next"
	GameManager.inventory = self
	await get_tree().create_timer(3).timeout
	GameManager.initialize()
	global_position = GameManager.camera.global_position
	await get_tree().create_timer(2).timeout
	is_initialized = true

func _process(_delta: float) -> void:
	if is_mouse_inside_inventory():
		GameManager.is_in_inventory_area = true
	else:
		GameManager.is_in_inventory_area = false
	

	if inventory_check_timer >= 1.0 && is_initialized:
		inventory_filled = GameManager.is_inventory_filled()
		inventory_check_timer = 0.0
	else:
		inventory_check_timer += _delta

	if !inventory_filled && !is_submit_button_pressed && is_initialized:
		submit_button.visible = true
		if submit_button.global_position.y - rect.global_position.y > 0: 
			# print("LERPING")
			submit_button.global_position.y = lerp(submit_button.global_position.y, rect.global_position.y - (submit_button.size.y	/ 2) , GameManager.SMOOTHING_FACTOR)
		else:
			submit_button.global_position.y = rect.global_position.y - (submit_button.size.y / 2)
	else:
		if submit_button.global_position.y - submit_start_position_y > 5:
			submit_button.global_position.y = lerp(submit_button.global_position.y, submit_start_position_y, GameManager.SMOOTHING_FACTOR)
		else:
			submit_button.global_position.y = submit_start_position_y
	
	if summon_next_button: 
		submit_button.visible = false
		next_button.visible = true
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
	# Check if leg section of the bed is facing the door
	for furniture in GameManager.loaded_furnitures:
		if furniture.furniture_type == GameManager.FurnitureType.BED:
			furniture.check_direction()

	next_button.visible = true
	next_button.global_position.x = get_viewport_rect().size.x * 0.8
	next_button.global_position.y = submit_start_position_y

	is_submit_button_pressed = true
	AudioManager.play_sfx(AudioManager.SFX.CLICK)

	GameManager.calculate_furniture_scores()

	var score = 0
	inventory.visible = false
	complete_screen.visible = true
	AudioManager.sfx_scale = AudioManager.base_sfx_scale - 1

	for x in range(GameManager.total_score + 1):
		score = x
		score_label.text = "Score: " + str(score) + " / " + str(int(GameManager.base_total_score))

		if (GameManager.total_score - score) <= 100:
			AudioManager.play_sfx(AudioManager.SFX.SCORE)
			AudioManager.sfx_scale += 0.01
			await get_tree().create_timer(0.001).timeout

	summon_next_button = true


func _on_next_button_pressed() -> void:
	AudioManager.play_sfx(AudioManager.SFX.CLICK)
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
