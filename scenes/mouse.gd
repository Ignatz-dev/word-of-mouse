extends RigidBody2D

@onready var cursor: StaticBody2D = $"../Cursor"
@onready var pin_joint_2d: PinJoint2D = $"../PinJoint2D"
@onready var pivot_point: Node2D = $Sprite2D/PivotPoint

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

func _physics_process(delta: float) -> void:
	cursor.global_position = get_global_mouse_position()
	
	if dragging:
		pin_joint_2d.global_position = pivot_point.global_position

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and dragging and not event.is_pressed():
		dragging = false
		setup_pin_joint(dragging)

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.is_pressed()
		setup_pin_joint(dragging)
