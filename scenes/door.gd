extends StaticBody2D

@export var max_height := 120.0
@export var step := 5.0
@export var fall_speed := 100.0

@onready var crank: Node2D = $"../Crank"

var _height_offset := 0.0
var _init_height := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_init_height = global_position.y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not crank.dragging:
		_height_offset -= delta * fall_speed
	
	
	crank.can_rotate_clockwise = not (crank.dragging and _height_offset == max_height)
	crank.can_rotate_counterclockwise = not (crank.dragging and _height_offset == 0.0)

	global_position.y = _init_height - clamp(_height_offset, 0, max_height)


func _on_crank_crank_tick(direction: float) -> void:
	_height_offset = clamp(_height_offset + step * direction, 0, max_height)
