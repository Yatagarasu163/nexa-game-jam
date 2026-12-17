extends TileMapLayer
class_name RoomTileControl

enum TileState {
	Floor, Wall, Void
}

@export var door_scene: PackedScene
@export var window_scene: PackedScene
var map_size: Vector2i
var occupied_tiles_array: Array = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.tileControl = self
	map_size = get_used_rect().size
	spawn_objects()

func GenerateRoom() -> void:
	
	pass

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
