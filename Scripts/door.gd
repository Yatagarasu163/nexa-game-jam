extends Node2D

@onready var area: Area2D = $Sprite2D/Area2D

@export_group("SCORING")
@export var score_system_scene: PackedScene
@export var tilemap: TileMapLayer

@onready var raycast: RayCast2D = $Sprite2D/RayCast2D



func _ready() -> void:
	area.mouse_entered.connect(_on_area_2d_mouse_entered)
	area.mouse_exited.connect(_on_area_2d_mouse_exited)
	call_deferred("check_furniture_in_front")


func _on_area_2d_mouse_entered() -> void:
	GameManager.touching_furniture += 1

func _on_area_2d_mouse_exited() -> void:
	GameManager.touching_furniture -= 1

func check_furniture_in_front() -> Node2D:
	raycast.force_raycast_update()

	if not raycast.is_colliding():
		return null

	var collider = raycast.get_collider() as Node

	while collider != null and not collider.is_in_group("Furniture"):
		collider = collider.get_parent()
	
	return collider as Node2D


	