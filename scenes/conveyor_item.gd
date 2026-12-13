extends Area2D

var dragging = false
var mouse_offset = Vector2.ZERO

#1 is bomb, 2 is cheese
var item_type := 0

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			dragging = true
			mouse_offset = global_position - get_global_mouse_position()
		else:
			dragging = false
			animation_player.play("item_drop")
			for area in get_overlapping_areas():
				if area.has_method("apply_item"):
					area.apply_item(self)
					return

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite_2d.z_index = 1500
	item_type = randi_range(1, 2)
	if item_type == 1:
		sprite_2d.texture = load("res://assets/items/itemicon_bomb.png")
	elif item_type == 2:
		sprite_2d.texture = load("res://assets/items/itemicon_cheese.png")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position() + mouse_offset


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "item_trash" or anim_name == "item_drop":
		queue_free()
