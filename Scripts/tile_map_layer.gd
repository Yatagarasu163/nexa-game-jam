extends TileMapLayer
class_name RoomTileControl

enum TileState {
	Floor, Wall, Void
}

@export var door_scene: PackedScene
@export var window_scene: PackedScene

@onready var score_system_scene: PackedScene = preload("res://Prefabs/score_position.tscn")

@export_group("GRID VISUALIZATION")
@export var show_tile_grid: bool = true
@export var grid_color: Color = Color(0.15, 0.15, 0.15, 0.5)
@export var grid_width: float = 8.0

var map_size: Vector2i
var room_rect: Rect2i
var occupied_tiles_array: Array = []

var directional_tiles: Dictionary = {
	GameManager.EightWind.North: [],
	GameManager.EightWind.South: [],
	GameManager.EightWind.East: [],
	GameManager.EightWind.West: [],
	GameManager.EightWind.North_East: [],
	GameManager.EightWind.North_West: [],
	GameManager.EightWind.South_East: [],
	GameManager.EightWind.South_West: []
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.tileControl = self

	room_rect = get_used_rect()
	map_size = get_used_rect().size

	spawn_objects()
	initialize_occupied_tiles()

func _draw() -> void:
	if not show_tile_grid:
		return

	var tile_size = Vector2(tile_set.tile_size)
	var half_size = tile_size / 2.0

	for y in range(map_size.y):
		for x in range(map_size.x):
			if occupied_tiles_array[y][x] != TileState.Floor:
				continue

			var cell = room_rect.position + Vector2i(x, y)
			var center = map_to_local(cell)

			# Check the tile to the right
			if x + 1 < map_size.x:
				if occupied_tiles_array[y][x + 1] == TileState.Floor:
					var start = center + Vector2(half_size.x, -half_size.y)
					var end = center + Vector2(half_size.x, half_size.y)

					draw_line(start, end, grid_color, grid_width, true)

			# Check the tile below
			if y + 1 < map_size.y:
				if occupied_tiles_array[y + 1][x] == TileState.Floor:
					var start = center + Vector2(-half_size.x, half_size.y)
					var end = center + Vector2(half_size.x, half_size.y)

					draw_line(start, end, grid_color, grid_width, true)

func initialize_occupied_tiles() -> void:
	occupied_tiles_array.clear()

	for y in range(map_size.y):
		var row: Array = []

		for x in range(map_size.x):
			var cell = room_rect.position + Vector2i(x, y)
			row.append(CheckWall(cell))

		occupied_tiles_array.append(row)

	initialize_directional_tiles()
	queue_redraw()


func get_matrix_tile(cell: Vector2i) -> TileState:
	var matrix_position = cell - room_rect.position
	return occupied_tiles_array[matrix_position.y][matrix_position.x]

func initialize_directional_tiles() -> void:
	for direction in directional_tiles.keys():
		directional_tiles[direction].clear()
	
	var center = Vector2(room_rect.position) + Vector2(room_rect.size) / 2.0

	var direction_order = [
			GameManager.EightWind.East,
			GameManager.EightWind.South_East,
			GameManager.EightWind.South,
			GameManager.EightWind.South_West,
			GameManager.EightWind.West,
			GameManager.EightWind.North_West,
			GameManager.EightWind.North,
			GameManager.EightWind.North_East
	]

	for y in range(map_size.y):
		for x in range(map_size.x):
			if occupied_tiles_array[y][x] != TileState.Floor:
				continue

			var cell = room_rect.position + Vector2i(x, y)
			var tile_center = Vector2(cell) + Vector2(0.5, 0.5)
			var difference = tile_center - center

			if difference.length_squared() < 0.01:
				continue
			
			var angle = atan2(difference.y, difference.x)
			var sector = posmod(roundi(angle / (PI / 4.0)), 8)

			var direction = direction_order[sector]
			directional_tiles[direction].append(cell)

func get_quadrant_target(direction: GameManager.EightWind) -> Vector2i:
	var candidates: Array = directional_tiles[direction]

	if candidates.is_empty():
		return Vector2i(-1, -1)

	# Calculate the average position of all valid floor tiles.
	var center := Vector2.ZERO

	for cell in candidates:
		center += Vector2(cell)

	center /= candidates.size()

	# Find the valid tile closest to the quadrant's center.
	var best_cell: Vector2i = candidates[0]
	var shortest_distance := INF

	for cell in candidates:
		var distance = Vector2(cell).distance_squared_to(center)

		if distance < shortest_distance:
			shortest_distance = distance
			best_cell = cell

	return best_cell

func get_edge_tiles() -> Array:
	var edge_tiles = []
	for cell in get_used_cells():
		var neighbours = [
			Vector2i.UP, Vector2i.DOWN,
			Vector2i.LEFT, Vector2i.RIGHT
		]
		for direction in neighbours:
			var neighbour = cell + direction
			if not get_used_cells().has(neighbour):
				edge_tiles.append({
					"cell": cell,
					"direction": direction
				})
				break
	return edge_tiles

func spawn_objects():
	var edge_tiles = get_edge_tiles()
	edge_tiles = edge_tiles.filter(
		func(edge): 
			return not is_corner_tile(edge["cell"])
	)
	
	edge_tiles.shuffle()
	
	for i in range(5):
		var cell: Vector2i = edge_tiles[i]["cell"]
		
		var world_pos = to_global(map_to_local(cell))
		erase_cell(cell)
		var object: Node2D
		if i == 1:
			object = door_scene.instantiate()
		else:
			object = window_scene.instantiate()
		object.scale = Vector2(0.25, 0.25)
		
		object.rotation = 0
		match GetSide(cell):
			GameManager.Direction.RIGHT:
				object.rotation = deg_to_rad(90)
			GameManager.Direction.LEFT:
				object.rotation = deg_to_rad(270)
			GameManager.Direction.DOWN:
				object.rotation = deg_to_rad(180)
		
		add_child(object)
		object.global_position = world_pos

func is_corner_tile(cell: Vector2i) -> bool:
	var up = not get_used_cells().has(cell + Vector2i.UP)
	var down = not get_used_cells().has(cell + Vector2i.DOWN)
	var left = not get_used_cells().has(cell + Vector2i.LEFT)
	var right = not get_used_cells().has(cell + Vector2i.RIGHT)
	if up and left: return true
	if up and right: return true
	if down and left: return true
	if down and right: return true
	return false

func GetSide(cell: Vector2i) -> GameManager.Direction:
	if not get_used_cells().has(cell + Vector2i.UP):
		return GameManager.Direction.UP
	elif not get_used_cells().has(cell + Vector2i.DOWN):
		return GameManager.Direction.DOWN
	elif not get_used_cells().has(cell + Vector2i.LEFT):
		return GameManager.Direction.LEFT
	elif not get_used_cells().has(cell + Vector2i.RIGHT):
		return GameManager.Direction.RIGHT
	return GameManager.Direction.RIGHT

func CheckWall(coords: Vector2i) -> TileState:
	if get_cell_source_id(coords) == -1:
		return TileState.Void
	if get_cell_tile_data(coords).get_custom_data("IsWall"):
		return TileState.Wall
	else:
		return TileState.Floor

func get_random_valid_target() -> Dictionary:
	var valid_directions: Array = []

	for direction in directional_tiles.keys():
		if not directional_tiles[direction].is_empty():
			valid_directions.append(direction)

	if valid_directions.is_empty():
		return {}

	var direction = valid_directions.pick_random()
	var target_cell = get_quadrant_target(direction)

	return {
		"direction": direction,
		"target_cell": target_cell
}