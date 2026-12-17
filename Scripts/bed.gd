extends Node2D

@onready var pivot: Node2D = $Pivot
@onready var sprite: Sprite2D = $Pivot/Sprite2D

@export var TileType: RoomTileControl.TileState

@export_group("FURNITURE TYPE")
@export var furniture_type: GameManager.FurnitureType = GameManager.FurnitureType.BED

@export_group("DRAGGING")
@export var world: Node2D 
@export var drag_layer: Node2D

@export_group("ANIMATION PROPERTIES")
@export var SMOOTHING_FACTOR: float = 0.1
@export var rotation_sensitivity: float = 0.01
@export var swing_angle: float = 12.0
@export var swing_duration: float = 0.4


var is_interactable: bool = false
var is_picked_up: bool = false
var is_in_world: bool = false
var previous_position: Vector2 = Vector2.ZERO
var previous_placed_position: Vector2
var rotation_tween: Tween
var position_tween: Tween
var swing_tween: Tween
var current_state: GameManager.FurnitureState = GameManager.FurnitureState.IN_INVENTORY
var original_parent: Node
var facing_direction: GameManager.Direction


enum FurnitureState {
	IN_INVENTORY,
	DRAGGING,
	IN_WORLD
}

func _ready() -> void:
	world = get_tree().current_scene.find_child("World")
	drag_layer = get_tree().current_scene.find_child("DragLayer")


func _process(_delta: float) -> void:
	check_interaction(_delta)

func _on_area_2d_mouse_entered() -> void:
	GameManager.touching_furniture += 1
	is_interactable = true

func _on_area_2d_mouse_exited() -> void:
	GameManager.touching_furniture -= 1
	is_interactable = false

func rotate_painting(target_rotation: float) -> void:
	if swing_tween: 
		swing_tween.kill()
	swing_tween = create_tween()
	swing_tween.tween_property(
		pivot, "rotation", target_rotation, 0.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func rotate_tween(reset_rotation: bool) -> void:
	if rotation_tween:
		rotation_tween.kill()
	rotation_tween = create_tween()
	if !reset_rotation:
		rotation_tween.tween_property(
			sprite,
			"rotation_degrees",
			sprite.rotation_degrees + 90,
			0.1
		).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_IN_OUT)
		
		facing_direction = (facing_direction +1) % GameManager.Direction.size()
	else:
		facing_direction = GameManager.Direction.DOWN
		rotation_tween.tween_property(
			sprite,
			"rotation_degrees",
			0,
			0.1
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func start_swing() -> void:
	if swing_tween and swing_tween.is_running():
		return

	swing_tween = create_tween()
	swing_tween.set_loops()

	swing_tween.tween_property(
		pivot, 
		"rotation",
		deg_to_rad(swing_angle),
		swing_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	swing_tween.tween_property(
		pivot, 
		"rotation", 
		deg_to_rad(-swing_angle),
		swing_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func stop_swing() -> void:
	if swing_tween:
		swing_tween.kill()

	var return_tween = create_tween()
	return_tween.tween_property(
		pivot, 
		"rotation", 
		0.0, 
		0.3
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func update_furniture_scale() -> void:
	var target_scale: Vector2
	match current_state:
		FurnitureState.IN_INVENTORY:
			target_scale = Vector2(0.5, 0.5)
		
		FurnitureState.DRAGGING:
			target_scale = Vector2(1.25, 1.25)
		
		FurnitureState.IN_WORLD:
			target_scale = Vector2.ONE
	
	if scale != target_scale:
		scale = lerp(scale, target_scale, SMOOTHING_FACTOR * 2)

func check_interaction(_delta: float) -> void:
	if is_interactable: 
		if Input.is_action_just_pressed("Click"):
			if position_tween:
				position_tween.kill()
			is_picked_up = true
			var previous_global_position = global_position
			if GameManager.inventory != null and get_parent().get_parent() == GameManager.inventory.inventory:
				original_parent = get_parent()
				original_parent.assigned_item = null
			reparent(drag_layer)
			global_position = previous_global_position
			# Does the schwing
			if previous_position == Vector2.ZERO:
				previous_position = global_position
			start_swing()
		if Input.is_action_just_pressed("Rotate"):
			rotate_tween(false)
	if Input.is_action_just_released("Click") and is_picked_up:
		if global_position != previous_position:
			global_position = lerp(global_position , get_global_mouse_position(), SMOOTHING_FACTOR)
		is_picked_up = false
		previous_position = Vector2.ZERO
		stop_swing()
		var target_position = round(get_global_mouse_position() / GameManager.item_size)
		
		# in inventory space
		if GameManager.is_in_inventory_area \
		# is touching other furniture
		or GameManager.touching_furniture > 1 \
		# checks tilemap to match tile type
		or GameManager.tileControl.CheckWall(target_position) != TileType: 
			if is_in_world:
				GameManager.inventory_count += 1
				is_in_world = false
			
			if GameManager.inventory != null:
				current_state = GameManager.FurnitureState.IN_INVENTORY
				GameManager.inventory.slot_furniture(self)
			else:
				place_at(previous_placed_position)
		else:
			if not is_in_world:
				GameManager.inventory_count -= 1
				is_in_world = true
			target_position *= GameManager.item_size
			place_at(target_position)
			
	if is_picked_up:
		current_state = GameManager.FurnitureState.DRAGGING
		# Lerps the furniture to the player's mouse
		var mouse_position = get_global_mouse_position()
		var target_position = lerp(pivot.global_position, mouse_position, SMOOTHING_FACTOR)
		global_position += target_position - pivot.global_position
		previous_position = mouse_position
	update_furniture_scale()

func place_at(target_position: Vector2):
	current_state = GameManager.FurnitureState.IN_WORLD
	GameManager.camera.shake_camera()
	position_tween = create_tween()
	position_tween.tween_property(
		self,
		"position",
		target_position,
		0.1
	)
	reparent(world)
	previous_placed_position = target_position
	original_parent = world
