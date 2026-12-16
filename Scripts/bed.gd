extends Node2D

@onready var pivot: Node2D = $Pivot
@onready var sprite: Sprite2D = $Pivot/Sprite2D
@onready var shape: Shape2D = $Pivot/Sprite2D/Area2D/CollisionShape2D.shape
@onready var head_raycast: ShapeCast2D = $"Pivot/Sprite2D/Start of Furniture"
@onready var end_raycast: ShapeCast2D = $"Pivot/Sprite2D/End of Furniture"

@export var isWall: bool = false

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
var previous_position: Vector2 = Vector2.ZERO
var rotation_tween: Tween
var position_tween: Tween
var swing_tween: Tween
var current_state: FurnitureState = FurnitureState.IN_INVENTORY
var original_parent: Node


enum FurnitureState {
	IN_INVENTORY,
	DRAGGING,
	IN_WORLD
}

func _ready() -> void:
	world = get_tree().current_scene.find_child("World")
	drag_layer = get_tree().current_scene.find_child("DragLayer")
	head_raycast.shape.size.x = shape.size.x
	end_raycast.shape.size.x = shape.size.x
	head_raycast.shape.size.y = 1000
	end_raycast.shape.size.y = 1000
	head_raycast.visible = false
	end_raycast.visible = false


func _process(_delta: float) -> void:
	check_interaction(_delta)

func _on_area_2d_mouse_entered() -> void:
	is_interactable = true
	GameManager.touching_furniture += 1

func _on_area_2d_mouse_exited() -> void:
	is_interactable = false
	GameManager.touching_furniture -= 1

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
	else:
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
		var target_position = round(global_position / GameManager.item_size)
		if GameManager.is_in_inventory_area \
		or GameManager.touching_furniture > 1 \
		or GameManager.tileControl.CheckWall(target_position) != isWall: 
			current_state = FurnitureState.IN_INVENTORY
			GameManager.inventory.slot_furniture(self)
		else:
			target_position *= GameManager.item_size
			current_state = FurnitureState.IN_WORLD
			position_tween = create_tween()
			position_tween.tween_property(
				self,
				"position",
				target_position,
				global_position.distance_to(target_position)/1000
			)
			reparent(world)

	if is_picked_up:
		# Lerps the furniture to the player's mouse
		global_position = lerp(global_position, get_global_mouse_position(), SMOOTHING_FACTOR)
		previous_position = get_global_mouse_position()
		current_state = FurnitureState.DRAGGING
	
	update_furniture_scale()

func check_door() -> bool:
	var hit_door: bool = false

	head_raycast.visible = true
	end_raycast.visible = true

	if head_raycast.is_colliding():
		for i in range(head_raycast.get_collision_count()):
			var collider = head_raycast.get_collider(i)
			
			if collider.is_in_group("Door"):
				hit_door = true
	
	if end_raycast.is_colliding(): 
		for i in range(end_raycast.get_collision_count()):
			var collider = end_raycast.get_collider(i)

			if collider.is_in_group("Door"):
				hit_door = true

	head_raycast.visible = false
	end_raycast.visible = false
	return hit_door
 
