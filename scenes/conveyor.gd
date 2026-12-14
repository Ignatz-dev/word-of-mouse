extends Node2D

@onready var crank: Node2D = $Window/Crank
@onready var item_spawner: Node2D = $Window/ItemSpawner
@onready var machine_sprite: Sprite2D = $Window/ItemSpawner/MachineSprite
@onready var machine_sprite_back: Sprite2D = $Window/ItemSpawner/MachineSprite2
@onready var window: Node2D = $Window
@onready var destroy_marker: Node2D = $DestroyMarker
@onready var trash_marker: Node2D = $TrashMarker
@onready var animated_sprite_2d: AnimatedSprite2D = $Window/AnimatedSprite2D

var item_scene := load("res://scenes/conveyor_item.tscn")

var conveyor_max_speed := 200
var conveyor_speed := 0.0
var items : Array[Node2D] = []

var target_item_balance := 60
var item_balance := 0

func spawn_item():
	item_balance = 0
	target_item_balance = randi_range(30, 120)
	var item = item_scene.instantiate()
	item_spawner.add_child(item)
	
	item.z_index = 20
	
	items.append(item)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animated_sprite_2d.speed_scale = 0.0
	machine_sprite.z_index = 2000
	crank.z_index = 2001
	machine_sprite_back.z_index = 15
	spawn_item()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	conveyor_speed = clamp(conveyor_speed * 0.98, -conveyor_max_speed, conveyor_max_speed)
	animated_sprite_2d.speed_scale = conveyor_speed*1.5 / conveyor_max_speed
	
	for i in range(items.size() - 1, -1, -1):
		var item = items[i]
		item.position.x -= conveyor_speed * delta
		var animation_player : AnimationPlayer = item.get_node("AnimationPlayer")
		if item.position.x > 10 and not item.dragging and not animation_player.current_animation == "item_drop":
			item.visible = false
		else:
			item.visible = true
		
		if item.global_position.x < destroy_marker.global_position.x and not item.dragging and not animation_player.current_animation == "item_drop":
			animation_player.play("item_trash")
		if animation_player.current_animation == "item_trash" or animation_player.current_animation == "item_drop":
			items.erase(item)

func _on_crank_crank_rotated(dt_velocity: float) -> void:
	conveyor_speed += dt_velocity * 10

func _on_crank_crank_tick(direction: float) -> void:
	item_balance += int(direction)
	if item_balance >= target_item_balance:
		spawn_item()
