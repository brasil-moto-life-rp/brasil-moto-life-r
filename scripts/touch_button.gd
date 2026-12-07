class_name TouchButton
extends Control
## Botão de toque (multitoque) que aciona uma ação do InputMap.

signal pressed

@export var action := ""
var label_text := "":
	set(value):
		label_text = value
		queue_redraw()

var _touch_index := -1
var _pressed := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_set_pressed(true)
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_set_pressed(false)
		accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		accept_event()


func _set_pressed(value: bool) -> void:
	_pressed = value
	if value:
		pressed.emit()
	if action != "":
		if value:
			Input.action_press(action)
		else:
			Input.action_release(action)
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0
	draw_circle(c, r, Color(0, 0, 0, 0.6 if _pressed else 0.35))
	draw_arc(c, r, 0.0, TAU, 48, Color(1, 1, 1, 0.7), 3.0)
	var font := ThemeDB.fallback_font
	var fs := 22
	var ts := font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	draw_string(font, Vector2(c.x - ts.x / 2.0, c.y + fs * 0.35), label_text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
