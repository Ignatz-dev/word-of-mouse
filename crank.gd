extends Node2D

signal crank_tick(direction: float)
signal crank_rotated(dt_velocity: float)

#represents how many ticks in a 360 turn
@export var tick_freq := 8.0

var tick_angle := TAU / tick_freq

var dragging := false
var angular_velocity := 0.0
var angular_sum := 0.0

var can_rotate_clockwise := true
var can_rotate_counterclockwise := true

var _rotation_offset := 0.0

@onready var area_2d: Area2D = $Area2D
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func lock_mouse_to_handle() -> void:
	var handle_position = get_global_mouse_position()
	var handle_direction = Vector2.RIGHT.rotated(global_rotation)

	var handle_distance = (handle_position - global_position).length()

	var target_position = global_position + handle_direction * handle_distance

	Input.warp_mouse(target_position)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	if dragging:
		var mouse_angle := (get_global_mouse_position() - global_position).angle()
		var target_angle := mouse_angle + _rotation_offset
		
		var angle_diff := angle_difference(global_rotation, target_angle)
		
		angular_velocity = angle_diff / delta
		
		var dir : float = sign(angular_velocity)
		
		if not can_rotate_clockwise and dir == 1.0:
			_rotation_offset = global_rotation - mouse_angle
			return
		if not can_rotate_counterclockwise and dir == -1.0:
			_rotation_offset = global_rotation - mouse_angle
			return
		
		crank_rotated.emit(angular_velocity * delta)
		angular_sum += abs(angle_diff)
		
		if angular_sum >= tick_angle:
			angular_sum -= tick_angle
			crank_tick.emit(dir)
			if not audio_stream_player.playing:
				audio_stream_player.pitch_scale = 1 + 0.2*dir
				audio_stream_player.play()
		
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
