extends Node2D

signal crank_tick(direction: float)
signal crank_rotated(velocity: float)

#represents how many ticks in a 360 turn
@export var tick_freq := 8.0

var tick_angle := TAU / tick_freq

var dragging := false
var angular_velocity := 0.0
var angular_sum := 0.0

var _rotation_offset := 0.0

@onready var area_2d: Area2D = $Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	if dragging:
		var mouse_angle := (get_global_mouse_position() - global_position).angle()
		var target_angle := mouse_angle + _rotation_offset
		
		var angle_diff := angle_difference(global_rotation, target_angle)
		
		angular_velocity = angle_diff / delta
		crank_rotated.emit(angular_velocity)
		angular_sum += abs(angle_diff)
		
		if angular_sum >= tick_angle:
			#TODO: Add a noise here
			angular_sum -= tick_angle
			crank_tick.emit(sign(angular_velocity))
		
		global_rotation = target_angle
	else:
		angular_sum = 0.0
		angular_velocity = 0.0

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and dragging and not event.is_pressed():
		dragging = false

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		dragging = true
		var mouse_angle := (get_global_mouse_position() - global_position).angle()
		_rotation_offset = global_rotation - mouse_angle
