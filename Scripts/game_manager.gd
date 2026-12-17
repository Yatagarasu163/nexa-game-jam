extends Node

# Manage Inventory contents
var is_in_inventory_area: bool = false
var item_size: int = 128
var inventory: Control
var tileControl: RoomTileControl
var start_items: Array = [FurnitureType.BED, FurnitureType.BED, FurnitureType.BED]
var furniture_prefabs = [
	preload("res://Prefabs/Furniture/Bed.tscn"),
	preload("res://Prefabs/Furniture/Table.tscn")
]
var loaded_furnitures: Array = []
var templates: Array[String] = [
	"My {family member} told me that putting my {furniture} in the {direction} brings me luck.",
	"I want my {furniture} in the {direction}.",
	"I would like the {furniture} to be in the {direction}",
	"The {furniture} should be in the {direction}",
	"The {direction} seems like a good spot to place the {furniture}"
]
var word_pools: Dictionary = {
	"family member": ["father", "mother", "grandmother", "grandfather", "aunt", "uncle"],
	"furniture": ["bed", "desk", "closet", "bookshelf"],
	"direction": ["North", "South", "East", "West", "North East", "South East","North West", "South West"]
}
enum FurnitureType {
	BED,
	TABLE,
	BOOKSHELF,
	CLOSET
}
enum Direction {
	DOWN,
	LEFT,
	UP,
	RIGHT
}
enum FurnitureState {
	IN_INVENTORY,
	DRAGGING,
	IN_WORLD, 
	HOVERING_INVENTORY, 
	HOVERING_WORLD
}
# checks for how many items are currently in the inventory (lagging narish)
var inventory_count: int = 0

var is_door_checking: bool = false

# Checking for furniture overlap
var touching_furniture: int = 0

# Checking door
var doors: Array[Node2D] = []

# Universal lerp smoothing factor
var SMOOTHING_FACTOR: float = 0.1

# Camera
var camera: Camera2D

func _ready() -> void:
	doors.clear()
	for i in 5:
		print(generate_rule())

# Initialize furnitures once inventory has loaded everything
func initialize() -> void:
	for item in start_items:
		var spawned_item = furniture_prefabs[item].instantiate()
		inventory.add_child.call_deferred(spawned_item)
		spawned_item.global_position = inventory.inventory.global_position + (Vector2.RIGHT * 10000)
		loaded_furnitures.append(spawned_item)
	inventory_count = loaded_furnitures.size()
	inventory.initialize_slots(loaded_furnitures.size())
	inventory.submit_button.visible = false

	
func generate_rule() -> String:
	var sentence: String = templates.pick_random()
	for key in word_pools.keys():
		var token := "{" + str(key) + "}"
		if sentence.contains(token):
			var pool: Array = word_pools[key]
			sentence = sentence.replace(token, pool.pick_random())
	return sentence

func is_inventory_filled() -> bool:
	for slot in inventory.inventory.get_children():
		if slot.get_children().size() > 0:
			for child in slot.get_children():
				if child.is_in_group("Furniture"):
					return true
	return false
