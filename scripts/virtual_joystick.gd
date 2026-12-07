class_name VirtualJoystick
extends Control
## Joystick virtual (multitoque). Aciona move_forward/back/left/right.

var radius := 90.0
var value := Vector2.ZERO
var _touch_index := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update(event.position)
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_release()
		accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update(event.position)
		accept_event()


func _update(pos: Vector2) -> void:
	value = ((pos - size / 2.0) / radius).limit_length(1.0)
	_set_action("move_right", maxf(value.x, 0.0))
	_set_action("move_left", maxf(-value.x, 0.0))
	_set_action("move_back", maxf(value.y, 0.0))
	_set_action("move_forward", maxf(-value.y, 0.0))
	queue_redraw()


func _release() -> void:
	value = Vector2.ZERO
	for a in ["move_right", "move_left", "move_back", "move_forward"]:
		Input.action_release(a)
	queue_redraw()


func _set_action(action: String, strength: float) -> void:
	if strength > 0.15:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _draw() -> void:
	var c := size / 2.0
	draw_circle(c, radius, Color(1, 1, 1, 0.15))
	draw_arc(c, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 3.0)
	draw_circle(c + value * radius, 36.0, Color(1, 1, 1, 0.55))
