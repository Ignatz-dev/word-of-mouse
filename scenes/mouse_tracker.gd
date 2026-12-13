extends Node2D

var game_position := Vector2.ZERO
var lives := 3

var iframes_duration := 60.0
var invincible := false

@onready var rigid_body_2d: RigidBody2D = $RigidBody2D

func hurt() -> void:
	if invincible:
		return
	
	lives -= 1
	
	if lives <= 0:
		#dogameover
		return
	invincible = true
	await get_tree().create_timer(iframes_duration).timeout
	invincible = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	game_position = rigid_body_2d.global_position
