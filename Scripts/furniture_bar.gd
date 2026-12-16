extends Control

@onready var inventory: HBoxContainer = $CanvasLayer/Inventory
@onready var rect: ColorRect = $CanvasLayer/ColorRect
@onready var inventory_slot: PackedScene = preload("res://Prefabs/Inventory Slot.tscn")

var slots: Array = []

func _ready() -> void:
	GameManager.inventory = self
	await get_tree().create_timer(1).timeout
	GameManager.initialize()

func _process(_delta: float) -> void:
	if is_mouse_inside_inventory():
		GameManager.is_in_inventory_area = true
	else:
		GameManager.is_in_inventory_area = false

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
