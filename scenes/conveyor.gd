extends Node2D

@onready var crank: Node2D = $Window/Crank
@onready var item_spawner: Node2D = $Window/ItemSpawner
@onready var machine_sprite: Sprite2D = $Window/ItemSpawner/MachineSprite
@onready var window: Node2D = $Window

var item_scene := load("res://scenes/conveyor_item.tscn")

var conveyor_max_speed := 200
var conveyor_speed := 0.0
var items : Array[Node2D] = []

func spawn_item():
	var item = item_scene.instantiate()
	item_spawner.add_child(item)
	
	print(item_spawner.z_index)
	print(item.z_index)
	print(machine_sprite.z_index)
	print(window.z_index)
	#item.z_index = machine_sprite.z_index - 1
	
	items.append(item)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	z_index = -100
	spawn_item()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	conveyor_speed = clamp(conveyor_speed * 0.98, -conveyor_max_speed, conveyor_max_speed)
	
	for i in range(items.size()):
		var item = items[i]
		#print(conveyor_speed)
		item.position.x -= conveyor_speed * 0.01


func _on_crank_crank_rotated(dt_velocity: float) -> void:
	conveyor_speed += dt_velocity * 10
