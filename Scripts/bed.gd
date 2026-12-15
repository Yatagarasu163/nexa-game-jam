extends Node2D

@onready var pivot: Node2D = $Pivot
@onready var sprite: Sprite2D = $Pivot/Sprite2D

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
var swing_tween: Tween
var current_state: FurnitureState = FurnitureState.IN_INVENTORY
var original_parent: Node

enum FurnitureState {
	IN_INVENTORY,
	DRAGGING,
	IN_WORLD
}

func _process(_delta: float) -> void:
	if is_interactable: 
		if Input.is_action_just_pressed("Click"):
			is_picked_up = true
			var previous_global_position = global_position
			reparent(drag_layer)
			global_position = previous_global_position
			z_index = 10
			# Does the schwing
			if previous_position == Vector2.ZERO:
				previous_position = global_position
			start_swing()
		if Input.is_action_just_pressed("Rotate"):
			sprite.rotation_degrees += 90
	if Input.is_action_just_released("Click") and is_picked_up:
		if global_position != previous_position:
			global_position = lerp(global_position , get_global_mouse_position(), SMOOTHING_FACTOR)
		is_picked_up = false
		z_index = 0
		rotate_painting(0.0)
		previous_position = Vector2.ZERO
		stop_swing()
		if GameManager.is_in_inventory_area: 
			current_state = FurnitureState.IN_INVENTORY
			GameManager.inventory.slot_furniture(self)
		else:
			current_state = FurnitureState.IN_WORLD
			reparent(world)


	if is_picked_up:
		# Lerps the furniture to the player's mouse
		global_position = lerp(global_position, get_global_mouse_position(), SMOOTHING_FACTOR)
		previous_position = get_global_mouse_position()
		current_state = FurnitureState.DRAGGING
	
	update_furniture_scale()

func _on_area_2d_mouse_entered() -> void:
	print("Mouse entered: ", name)
	is_interactable = true


func _on_area_2d_mouse_exited() -> void:
	is_interactable = false


func rotate_painting(target_rotation: float) -> void:
	if rotation_tween: 
		rotation_tween.kill()

	rotation_tween = create_tween()
	rotation_tween.tween_property(
		pivot, "rotation", target_rotation, 0.2
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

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

func start_dragging() -> void:
	original_parent = get_parent()

	var previous_global_position = global_position

	reparent(drag_layer)
	global_position = previous_global_position

	current_state = FurnitureState.DRAGGING

func drop_into_world() -> void:
	var previous_global_position = global_position

	reparent(world)
	global_position = previous_global_position

	current_state = FurnitureState.IN_WORLD

func return_to_inventory() -> void:
	reparent(original_parent)
	position = Vector2.ZERO

	current_state = FurnitureState.IN_INVENTORY

func update_furniture_scale() -> void:
	match current_state:
		FurnitureState.IN_INVENTORY:
			scale = Vector2(0.5, 0.5)
		
		FurnitureState.DRAGGING:
			scale = Vector2(1.25, 1.25)
		
		FurnitureState.IN_WORLD:
			scale = Vector2.ONE

func print_diagnostics() -> void:
	print("Area monitoring: ", $Pivot/Sprite2D/Area2D.input_pickable)
	print("Area global position: ", $Pivot/Sprite2D/Area2D.global_position)
	print("Furniture global position: ", global_position)
	print("Collision shape disabled: ", $Pivot/Sprite2D/Area2D/CollisionShape2D.disabled)