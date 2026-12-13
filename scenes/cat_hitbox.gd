extends Area2D

@onready var cat: Node2D = $"../.."
@onready var boom: AudioStreamPlayer = $"../../Boom"

func apply_item(area2D):
	if area2D.item_type == 1:
		boom.play()
		cat.take_damage()
