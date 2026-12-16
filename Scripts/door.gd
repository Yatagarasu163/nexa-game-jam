extends Node2D

@onready var collider_shape: Shape2D = $Area2D/CollisionShape2D.shape
@onready var shape_cast: ShapeCast2D = $ShapeCast2D

var directions: Array[Vector2] = [
	Vector2.UP,
	Vector2.RIGHT,
	Vector2.DOWN,
	Vector2.LEFT
]

func _ready() -> void:
	GameManager.doors.append(self)

func check_door() -> bool:
	shape_cast.visible = true
	
	# set shape cast position to my position
	shape_cast.position = position
	
	shape_cast.shape.size.x = collider_shape.size.x
	shape_cast.shape.size.y = 1000
	
	var bed_detected: bool = false
	for direction in directions:
		var collision_count: int = 0
		shape_cast.target_position = global_position + (collider_shape.size / 2) + (direction * 10000)
		collision_count = shape_cast.get_collision_count()
		for i in range(collision_count):
			var collider = shape_cast.get_collider(i)
			var furniture = collider
			while furniture != null:
				if furniture.is_in_group("Furniture"):
					print("Found the parent node: ", furniture.name)
					break
				furniture = furniture.get_parent()
			if furniture != null:
				if furniture.furniture_type == GameManager.FurnitureType.BED:
					bed_detected = true
					print("BED DETECTED!")
	
	shape_cast.visible = false
	return bed_detected



func _on_area_2d_mouse_entered() -> void:
	GameManager.touching_furniture += 1

func _on_area_2d_mouse_exited() -> void:
	GameManager.touching_furniture -= 1
