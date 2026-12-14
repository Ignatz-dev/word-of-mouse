extends Node2D

@onready var mouse: Node2D = $Mouse
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var game_over: Sprite2D = $GameOver


# Called when the node enters the scene tree for the first time.
func _ready():
	audio_stream_player.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if mouse.lives == 0 and not get_tree().paused:
		get_tree().paused = true
		game_over.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if mouse.lives == 0 and get_tree().paused:
		if event is InputEventMouseButton and event.is_pressed():
			get_tree().paused = false
			get_tree().reload_current_scene()

#Fullscreen :>
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Fullscreen"):
		var mode := DisplayServer.window_get_mode()
		var is_window: bool = mode != DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_window else DisplayServer.WINDOW_MODE_WINDOWED)
