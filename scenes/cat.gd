@tool
extends Node2D

enum CAT_STATES {IDLE, ATTACK_LASER, ATTACK_SUCK, DEFEAT}

@export var elipse_size : float = 100.0:
	set(v):
		elipse_size = v
		_setup_curve()
@export var elipse_x_stretch : float = 2.0:
	set(v):
		elipse_x_stretch = v
		_setup_curve()

@export var move_speed := 0.1
@export var window_space := 1.0

var window_scene = load("res://scenes/window.tscn")
var laser_window_scene = load("res://scenes/laser_window.tscn")

var segmentCount := 12
var windows: Array[Node2D] = []
var state := CAT_STATES.IDLE

var min_attack_cd := 5.0
var max_attack_cd := 8.0

var attack_cd := -1.0

var laser_attack_duration := 5.0
var attack_timer := 0.0

var laser_windows : Array[Node2D] = []
var laser_window_spawned := false

@onready var cat_head: Node2D = $Window
@onready var mouse: Node2D = $"../Mouse"

@onready var center_cat_perch: Node2D = $"../CenterCatPerch"
@onready var left_cat_perch: Node2D = $"../LeftCatPerch"
@onready var right_cat_perch: Node2D = $"../RightCatPerch"

var frame_count := 0.0
var points = []

func _setup_curve():
	points.clear()
	for i in range(101):
		var t = (float(i) / 100.0) * TAU

		var point = lemniscate_of_bernoulli(t, elipse_size)
		points.append(point)
	
	queue_redraw()

func _ready() -> void:
	if Engine.is_editor_hint():
		_setup_curve()
	else:
		points.clear()
	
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
	if state == CAT_STATES.DEFEAT:
		#stuff
		return
	
	if state == CAT_STATES.ATTACK_LASER:
		frame_count += move_speed * delta * TAU #* 0.35
	else:
		frame_count += move_speed * delta * TAU
	
	if frame_count >= TAU:
		frame_count = 0.0
	
	cat_head.position = lemniscate_of_bernoulli(frame_count, elipse_size)
	for i in range(windows.size()):
		var window = windows[i]
		window.position = lemniscate_of_bernoulli(frame_count - (i*window_space / 100.0 * TAU), elipse_size)
	
	if Engine.is_editor_hint():
		return
	
	if state == CAT_STATES.IDLE and attack_cd <= 0:
		attack_cd = randf_range(min_attack_cd, max_attack_cd)
		#print("ATTACK COOLDOWN:")
		#print(attack_cd)
	
	if state == CAT_STATES.IDLE and attack_cd > 0:
		attack_cd = max(attack_cd - delta, 0)
		#print(attack_cd)
		if attack_cd == 0:
			var attack = randi_range(1, 2)
			if attack == 1:
				state = CAT_STATES.ATTACK_SUCK
				#state = CAT_STATES.ATTACK_LASER
				attack_timer = laser_attack_duration
			elif attack == 2:
				state = CAT_STATES.ATTACK_SUCK
				attack_timer = 20.0
	
	if attack_timer > 0:
		attack_timer = max(attack_timer - delta, 0)
	
	if state == CAT_STATES.ATTACK_LASER:
		if attack_timer < laser_attack_duration * 0.65:
			if not laser_window_spawned:
				laser_window_spawned = true
				var laser_window = laser_window_scene.instantiate()
				add_child(laser_window)
				laser_window.global_position = Vector2(mouse.rigid_body_2d.global_position.x, 265)
				laser_windows.append(laser_window)
			
			if attack_timer == 0.0:
				laser_window_spawned = false
				state = CAT_STATES.IDLE
	
	if state == CAT_STATES.ATTACK_SUCK:
		print(attack_timer)
		if global_position != left_cat_perch.global_position and global_position != right_cat_perch.global_position:
			elipse_size = 30.0
			elipse_x_stretch = 0.5
			window_space = 0.0
			
			var side = randi_range(1, 2)
			if side == 1:
				global_position = left_cat_perch.global_position
			elif side == 2:
				global_position = right_cat_perch.global_position
		
		if attack_timer == 0.0:
				state = CAT_STATES.IDLE

#temporary function for previewing the loop, remove l8r
func _draw():
	for i in range(points.size() - 1):
		draw_line(points[i], points[i + 1], Color(1.0, 1.0, 1.0, 0.431), 2.0)

func lemniscate_of_bernoulli(t: float, a: float) -> Vector2:
	var sin_t := sin(t)
	var cos_t := cos(t)
	var div := 1.0 + sin_t * sin_t
	
	var x := (a * cos_t) / div * elipse_x_stretch
	var y := (a * sin_t * cos_t) / div
	return Vector2(x, y)
