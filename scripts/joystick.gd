extends Control
class_name Joystick

var match_node
var dragging := false
var knob := Vector2.ZERO

func _ready():
	custom_minimum_size = Vector2(280, 280)
	size = Vector2(280, 280)
	mouse_filter = MOUSE_FILTER_STOP

func _gui_input(event):
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		dragging = event.pressed
		if not dragging:
			knob = Vector2.ZERO
			match_node.joystick_dir = Vector2.ZERO
			queue_redraw()
	if (event is InputEventScreenDrag or event is InputEventMouseMotion) and dragging:
		var center = size / 2
		var offset = event.position - center
		if offset.length() > 110:
			offset = offset.normalized() * 110
		knob = offset
		match_node.joystick_dir = offset / 110.0
		queue_redraw()

func _draw():
	draw_circle(size / 2, 130, Color(1, 1, 1, 0.18))
	draw_circle(size / 2 + knob, 55, Color(1, 1, 1, 0.45))
