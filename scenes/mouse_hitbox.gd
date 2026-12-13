extends Area2D

@onready var mouse: Node2D = $"../.."
@onready var audio_stream_player: AudioStreamPlayer = $"../../AudioStreamPlayer"

func apply_item(area2D):
	if area2D.item_type == 2:
		mouse.lives = min(mouse.lives + 1, 3)
		audio_stream_player.pitch_scale = 2
		audio_stream_player.play()
		audio_stream_player.pitch_scale = 0.8
