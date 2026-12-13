extends RigidBody2D

@export var max_throw_speed: float = 2500.0

@onready var cursor: CharacterBody2D = $"../Cursor"
@onready var pin_joint_2d: PinJoint2D = $"../PinJoint2D"
@onready var pivot_point: Node2D = $Sprite2D/PivotPoint
@onready var mouse: Node2D = $".."

var dragging := false

func setup_pin_joint(enabled: bool):
	if enabled:
		global_position += get_global_mouse_position() - pivot_point.global_position
		#change this to change grab pos
		pin_joint_2d.global_position = pivot_point.global_position
		
		pin_joint_2d.node_a = pin_joint_2d.get_path_to(cursor)
		pin_joint_2d.node_b = pin_joint_2d.get_path_to(self)
	else:
		pin_joint_2d.node_a = NodePath("")
		pin_joint_2d.node_b = NodePath("")

func _ready() -> void:
	z_index = 1000

func _physics_process(delta: float) -> void:
	if dragging:
		cursor.set_collision_mask_value(1, true)
	else:
		cursor.set_collision_mask_value(1, false)
	
	var mouse_position = get_global_mouse_position()
	var movement = mouse_position - cursor.global_position

	cursor.velocity = movement / delta
	cursor.move_and_slide()
	
	if (global_position.x < -20 or global_position.x > 660) or (global_position.y < -20 or global_position.y > 380):
		#print(global_position)
		linear_velocity = Vector2.ZERO
		global_position = Vector2(320, 180)
	
	if dragging:
		pin_joint_2d.global_position = pivot_point.global_position

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if state.linear_velocity.length() > max_throw_speed:
		state.linear_velocity = state.linear_velocity.limit_length(max_throw_speed)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and dragging and not event.is_pressed():
		dragging = false
		setup_pin_joint(dragging)

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.is_pressed()
		setup_pin_joint(dragging)
