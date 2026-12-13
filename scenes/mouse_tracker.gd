extends Node2D

var game_position := Vector2.ZERO
var lives := 3

var iframes_duration := 3.0
var invincible := false

@onready var rigid_body_2d: RigidBody2D = $RigidBody2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var audio_stream_player_2d: AudioStreamPlayer2D = $"../AudioStreamPlayer2D"

func hurt() -> void:
	if invincible:
		return
	
	lives -= 1
	
	audio_stream_player_2d.play()
	
	if lives <= 0:
		queue_free()
		return
	
	invincible = true
	animation_player.play("invincible")
	await get_tree().create_timer(iframes_duration).timeout
	invincible = false
	animation_player.play("RESET")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	game_position = rigid_body_2d.global_position
