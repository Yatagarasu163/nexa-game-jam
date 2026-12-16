extends Node

var is_in_inventory_area: bool = false
var item_size: int = 128
var inventory: Control
var tileControl: RoomTileControl
var start_items: Array = [FurnitureType.BED, FurnitureType.BED, FurnitureType.BED]
var furniture_prefabs = [
	preload("res://Prefabs/Bed.tscn")
]
var loaded_furnitures: Array = []

var SMOOTHING_FACTOR: float = 0.1
enum FurnitureType {
	BED
}

var touching_furniture: int = 0

func initialize() -> void:
	for item in start_items:
		print(furniture_prefabs[item])
		var spawned_item = furniture_prefabs[item].instantiate()
		inventory.add_child.call_deferred(spawned_item)
		spawned_item.global_position = inventory.inventory.global_position + (Vector2.RIGHT * 10000)
		loaded_furnitures.append(spawned_item)
	inventory.initialize_slots(loaded_furnitures.size())
