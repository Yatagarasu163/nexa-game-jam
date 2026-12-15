extends Node2D

@onready var pivot: Node2D = $Pivot

@export_group("ANIMATION PROPERTIES")
@export var SMOOTHING_FACTOR: float = 0.1
@export var rotation_sensitivity: float = 0.01
@export var swing_angle: float = 12.0
@export var swing_duration: float = 0.4
#@export var swing_force: float = 20.0
#@export var restoring_force: float = 25.0
#@export var swing_damping: float = 2.0
#@export var max_rotation: float = 15.0


var is_interactable: bool = false
var is_picked_up: bool = false
var previous_position: Vector2 = Vector2.ZERO
var rotation_tween: Tween
var swing_tween: Tween
#var angular_velocity: float = 0.0


func _process(_delta: float) -> void:
	if is_interactable: 
		if Input.is_action_just_pressed("Click"):
			is_picked_up = true
			if previous_position == Vector2.ZERO:
				previous_position = global_position
			start_swing()
	if Input.is_action_just_released("Click"):
		if global_position != previous_position:
			global_position = lerp(global_position , get_global_mouse_position(), SMOOTHING_FACTOR)
		is_picked_up = false
		rotate_painting(0.0)
		previous_position = Vector2.ZERO
		stop_swing()
		
			
	if is_picked_up:
		var drag_direction = get_global_mouse_position() - previous_position
		var target_rotation = -drag_direction.x * rotation_sensitivity
		target_rotation = clamp(target_rotation, deg_to_rad(-15), deg_to_rad(15))
		global_position = lerp(global_position, get_global_mouse_position(), SMOOTHING_FACTOR)
		#rotate_painting(target_rotation)
		previous_position = get_global_mouse_position()
		

func _on_area_2d_mouse_entered() -> void:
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
