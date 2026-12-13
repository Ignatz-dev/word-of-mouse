extends Area2D

@onready var mouse: Node2D = $"../.."

func apply_item(area2D):
	if area2D.item_type == 2:
		mouse.lives = min(mouse.lives + 1, 3)
