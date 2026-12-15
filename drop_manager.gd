extends Control
class_name drop_manager

var area_length: int = 5
var area_width: int = 5
var area: Array[Array]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area = []
	for y in range(area_length):
		var row: Array[int] = []
		row.resize(area_width)
		row.fill(0)
		area.append(row)
	print(area)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func check_space(position: Vector2i, old_position: Vector2i) -> bool:
	if 0 > position.x or position.x > area_width or 0 > position.y or position.y > area_length:
		return false
	if area[position.y][position.x] != 0:
		return false
	
	area[old_position.y][old_position.x] = 0
	area[position.y][position.x] = 1
	return true
