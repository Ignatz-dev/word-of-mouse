@tool
extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var nine_patch_rect: NinePatchRect = $NinePatchRect

@export var window_width: float = 48.0:
	set(v):
		window_width = v
		_update_rect()

@export var window_height: float = 48.0:
	set(v):
		window_height = v
		_update_rect()

var is_closed := false
var free_on_close := false

func _ready() -> void:
	_update_rect()
	
	if Engine.is_editor_hint():
		return
		
	rotation = 0
	scale = Vector2.ZERO
	visible = false
	#remove this eventually so that we can open windows on our own
	open()

func _update_rect() -> void:
	if not is_node_ready():
		return
	if not is_instance_valid(nine_patch_rect):
		return
		
	nine_patch_rect.size = Vector2(window_width, window_height)
	nine_patch_rect.position = -nine_patch_rect.size / 2.0

func open() -> void:
	visible = true
	animation_player.play("window_open")

func close() -> void:
	animation_player.play("window_close")

func idle() -> void:
	animation_player.play("window_idle")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if Engine.is_editor_hint():
		return
	
	if anim_name == "window_open":
		is_closed = false
		animation_player.play("window_idle")
	elif anim_name == "window_close":
		is_closed = true
		if free_on_close:
			queue_free()
