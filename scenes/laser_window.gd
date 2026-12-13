extends Node2D

@export var laser_duration := 5.0

var laser_timer := 0.0

@onready var window: Node2D = $Window
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animated_sprite_2d: AnimatedSprite2D = $Window/AnimatedSprite2D
@onready var area_2d: Area2D = $Window/Area2D
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	laser_timer = laser_duration
	window.z_index = 200
	area_2d.monitoring = false
	window.free_on_close = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if laser_timer > 0:
		laser_timer = max(laser_timer - delta, 0)
		
		var t = (laser_duration-laser_timer)/(laser_duration*0.9)*2
		var mult = ease(t, 2.5)
		animated_sprite_2d.modulate = Color(1.0, 1.0, 1.0, t)
		animation_player.speed_scale = 1 + mult * 2
		
		if t >= 1.1 and animation_player.current_animation == "laser_charge":
			animation_player.speed_scale = 1.0
			animation_player.play("laser_fire")
			area_2d.monitoring = true
			audio_stream_player.pitch_scale = 1
			audio_stream_player.play()
	
	if laser_timer == 0.0:
		laser_timer = -1
		window.close()

func _on_window_tree_exited() -> void:
	queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is RigidBody2D:
		body.get_parent().hurt()
