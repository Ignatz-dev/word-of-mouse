extends Node2D

@onready var crank: Node2D = $Window/Crank

var conveyor_max_speed := 200
var conveyor_speed := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	conveyor_speed = clamp(conveyor_speed * 0.98, -conveyor_max_speed, conveyor_max_speed)
	print(conveyor_speed)


func _on_crank_crank_rotated(dt_velocity: float) -> void:
	conveyor_speed += dt_velocity * 10
