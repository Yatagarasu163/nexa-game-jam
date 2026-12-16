extends Node2D

@export_group("FURNITURE GENERATION")
@export var start_items: Array[GameManager.FurnitureType]

func _ready() -> void:
	GameManager.start_items = start_items
