extends TileMapLayer
class_name RoomTileControl


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.tileControl = self


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func CheckWall(coords: Vector2i) -> bool:
	return get_cell_tile_data(coords).get_custom_data("IsWall")
