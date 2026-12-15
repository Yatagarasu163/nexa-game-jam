extends Control

@onready var inventory: HBoxContainer = $CanvasLayer/Inventory
@onready var rect: ColorRect = $CanvasLayer/ColorRect

var slots: Array = []

func _ready() -> void:
	GameManager.inventory = self
	slots = inventory.get_children()

func _process(_delta: float) -> void:
	if is_mouse_inside_inventory():
		GameManager.is_in_inventory_area = true
	else:
		GameManager.is_in_inventory_area = false

func is_mouse_inside_inventory() -> bool:
	return rect.get_global_rect().has_point(rect.get_global_mouse_position())

func slot_furniture(furniture: Node2D) -> void:
	for slot in slots:
		var has_item: bool = false
		for child in slot.get_children():
			if child.is_in_group("Furniture"):
				has_item = true
				break
		if has_item:
			continue
		else:
			slot.add_furniture(furniture)
			break
		
