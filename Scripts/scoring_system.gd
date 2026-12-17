extends Node2D

@export_group("INITIALIZATION PARAMETERS")
@export var tilemap: TileMapLayer

@export_group("SCORING PARAMETERS")
@export var initial_score: int = 100
@export var score_decay: int = 30

var score_field: Dictionary = {}

func _ready() -> void:
	initialize_score_field()
	generate_score_field()
	# for cell in score_field:
		# print(cell, ", ", score_field[cell])

func initialize_score_field() -> void:
	for cell in tilemap.get_used_cells(): 
		score_field[cell] = INF
 
func generate_score_field() -> void:
	var queue: Array[Vector2i] = []
	
	for cell in score_field:
		score_field[cell] = INF
	
	var target_cell = tilemap.local_to_map(tilemap.to_local(global_position))
	if !score_field.has(target_cell):
		return
	
	score_field[target_cell] = initial_score
	queue.append(target_cell)
	
	while !queue.is_empty():
		var current_cell = queue.pop_front()
		var current_score = score_field[current_cell]
		
		for neighbour in get_neighbours(current_cell):
			if !score_field.has(neighbour):
				continue
			
			if score_field[neighbour] == INF:
				score_field[neighbour] = current_score - score_decay
				if score_field[neighbour] < 0:
					score_field[neighbour] = 0
				queue.append(neighbour)
	
func get_neighbours(cell: Vector2i) -> Array[Vector2i]:
	return[
		cell + Vector2i.UP,
		cell + Vector2i.DOWN,
		cell + Vector2i.LEFT, 
		cell + Vector2i.RIGHT
	]

func get_cell_score(cell: Vector2i) -> float:
	if !score_field.has(cell):
		return INF
	
	return score_field[cell]
