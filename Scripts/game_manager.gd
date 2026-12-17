extends Node

# Manage Inventory contents
var is_in_inventory_area: bool = false
var item_size: int = 128
var inventory: Control
var tileControl: RoomTileControl
var start_items: Array = [FurnitureType.BED, FurnitureType.BED, FurnitureType.BED]
var furniture_prefabs = [
	preload("res://Prefabs/Furniture/Bed.tscn"),
	preload("res://Prefabs/Furniture/Table.tscn"),
	preload("res://Prefabs/Furniture/Bookshelf.tscn"),
	preload("res://Prefabs/Furniture/Closet.tscn")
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
	"furniture": ["bed", "desk", "bookshelf", "closet"],
	"direction": ["North", "South", "East", "West", "North East", "South East","North West", "South West"]
}
var furniture_mapping: Dictionary = {
	"bed": FurnitureType.BED,
	"desk": FurnitureType.TABLE,
	"bookshelf": FurnitureType.BOOKSHELF, 
	"closet": FurnitureType.CLOSET
}
var picked_furniture: Array[String] = []
var picked_directions: Array[String] = []
var generated_rules: Array[String] = []
signal rules_updated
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
enum EightWind {
	North,
	South,
	West,
	East,
	North_East,
	South_East,
	North_West,
	South_West,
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

var furniture_scores: Dictionary = {}
var total_score: float = 0.0
var base_total_score: float = 0.0
var can_quit: bool = false

var requested_direction: GameManager.EightWind

func _ready() -> void:
	doors.clear()
	picked_furniture.clear()
	picked_directions.clear()

# Initialize furnitures once inventory has loaded everything
func initialize() -> void:
	doors.clear()
	start_items.clear()
	picked_furniture.clear()
	picked_directions.clear()

	for i in randi_range(1, 5):
		generate_rule()

	rules_updated.emit()

	for i in range(start_items.size()):
		var item = start_items[i]
		var direction = get_direction_enum(picked_directions[i])

		var spawned_item = furniture_prefabs[item].instantiate()
		inventory.add_child(spawned_item)

		spawned_item.global_position = inventory.inventory.global_position + Vector2.RIGHT * 10000
		spawned_item.furniture_type = item

		var score_system = tileControl.score_system_scene.instantiate()
		score_system.tilemap = tileControl

		var target_cell = tileControl.get_quadrant_target(direction)

		# Try another direction if the requested one has no valid tiles.
		if target_cell == Vector2i(-1, -1):
			print("No valid target for direction: ", direction)

			var fallback = tileControl.get_random_valid_target()

			if fallback.is_empty():
				push_error("No valid floor tiles available!")
				score_system.free()
				continue

			direction = fallback["direction"]
			target_cell = fallback["target_cell"]

			print("Fallback direction: ", direction)

		# Initialize score system.
		score_system.position = tileControl.map_to_local(target_cell)
		tileControl.add_child(score_system)

		spawned_item.score_system = score_system
		spawned_item.requested_direction = direction

		loaded_furnitures.append(spawned_item)

	inventory_count = loaded_furnitures.size()
	inventory.initialize_slots(loaded_furnitures.size())
	inventory.submit_button.visible = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Escape"):
		if can_quit:
			can_quit = false
			get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func get_direction_enum(direction: String) -> EightWind:
	match direction:
		"North":
			return EightWind.North
		"South":
			return EightWind.South
		"East":
			return EightWind.East
		"West":
			return EightWind.West
		"North East":
			return EightWind.North_East
		"North West":
			return EightWind.North_West
		"South East":
			return EightWind.South_East
		"South West":
			return EightWind.South_West

	return EightWind.North

func generate_rule() -> String:
	var sentence: String = templates.pick_random()
	for key in word_pools.keys():
		var token := "{" + str(key) + "}"
		if sentence.contains(token):
			var chosen: String = word_pools[key].pick_random()
			sentence = sentence.replace(token, chosen)
			if key == "furniture":
				picked_furniture.append(chosen)
				start_items.append(furniture_mapping[chosen])
			elif key == "direction":
				picked_directions.append(chosen)
	generated_rules.append(sentence)
	print(generated_rules)
	return sentence

func is_inventory_filled() -> bool:
	for slot in inventory.inventory.get_children():
		if slot.get_children().size() > 0:
			for child in slot.get_children():
				if child.is_in_group("Furniture"):
					return true
	return false

func calculate_furniture_scores() -> void:
	furniture_scores.clear() 
	total_score = 0.0

	for furniture in loaded_furnitures:
		var score = furniture.get_placement_score()

		furniture_scores[furniture] = score
		base_total_score += 100 * 100
		total_score += score * 100

func reset_game() -> void:
	loaded_furnitures.clear()
	start_items.clear()
	picked_furniture.clear()
	picked_directions.clear()
	generated_rules.clear()

	furniture_scores.clear()
	total_score = 0.0
	base_total_score = 0.0

	inventory_count = 0
	touching_furniture = 0
	is_in_inventory_area = false

