extends Node2D

var window_scene = load("res://scenes/window.tscn")
var segmentCount := 12
var windows: Array[Node2D] = []

@onready var cat_head: Node2D = $Window
@onready var mouse: Node2D = $"../Mouse"

var frame_count := 0.0
const elipse_size := 100.0

func _ready() -> void:
	cat_head.z_index = 100
	
	for n in segmentCount:
		var i := n+1
		var window = window_scene.instantiate()
		add_child(window)
		
		window.z_index = cat_head.z_index-i
		
		window.window_width = cat_head.window_width
		window.window_height = cat_head.window_height
		
		window.global_position = global_position - Vector2(20 * i, 0)
		
		windows.append(window)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	frame_count += 0.1 * delta * TAU
	if frame_count >= TAU:
		frame_count = 0.0
	cat_head.position = lemniscate_of_bernoulli(frame_count, elipse_size)
	for i in range(windows.size()):
		var window = windows[i]
		#TODO: Add a variable to customize the distance between windows. Its related to (i / 100 * TAU)...
		window.position = lemniscate_of_bernoulli(frame_count - (i / 100.0 * TAU), elipse_size)

#temporary function for previewing the loop, remove l8r
func _draw():
	var points = []

	for i in range(101):
		var t = (float(i) / 100.0) * TAU

		var point = lemniscate_of_bernoulli(t, elipse_size)
		points.append(point)

	for i in range(points.size() - 1):
		draw_line(points[i], points[i + 1], Color(1.0, 1.0, 1.0, 0.431), 2.0)

func lemniscate_of_bernoulli(t: float, a: float) -> Vector2:
	var sin_t := sin(t)
	var cos_t := cos(t)
	var div := 1.0 + sin_t * sin_t
	
	var x := (a * cos_t) / div
	var y := (a * sin_t * cos_t) / div
	return Vector2(x, y)
