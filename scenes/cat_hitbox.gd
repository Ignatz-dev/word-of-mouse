extends Area2D

@onready var cat: Node2D = $"../.."

func apply_item(area2D):
	if area2D.item_type == 1:
		cat.take_damage()
