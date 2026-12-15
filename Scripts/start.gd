extends Node2D

@export var furnitures: Array = []

func _ready() -> void:
    GameManager.start_items = furnitures