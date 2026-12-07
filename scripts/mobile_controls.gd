class_name MobileControls
extends CanvasLayer
## HUD + controles de celular: joystick (esq.), FREIO e SUBIR/DESCER (dir.).

var joystick: VirtualJoystick
var brake_btn: TouchButton
var interact_btn: TouchButton
var fullscreen_btn: TouchButton
var quality_btn: TouchButton
var info_label: Label


func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	joystick = VirtualJoystick.new()
	_place(joystick, root, 0.0, 1.0, 40, -300, 280, -60)

	brake_btn = TouchButton.new()
	brake_btn.action = "brake"
	brake_btn.label_text = "FREIO"
	_place(brake_btn, root, 1.0, 1.0, -190, -190, -50, -50)

	interact_btn = TouchButton.new()
	interact_btn.action = "interact"
	interact_btn.label_text = "SUBIR"
	_place(interact_btn, root, 1.0, 1.0, -350, -170, -230, -50)

	fullscreen_btn = TouchButton.new()
	fullscreen_btn.label_text = "TELA"
	_place(fullscreen_btn, root, 1.0, 0.0, -110, 16, -20, 106)

	quality_btn = TouchButton.new()
	_place(quality_btn, root, 1.0, 0.0, -230, 16, -120, 106)

	info_label = Label.new()
	info_label.position = Vector2(24, 16)
	info_label.add_theme_font_size_override("font_size", 26)
	info_label.add_theme_color_override("font_outline_color", Color.BLACK)
	info_label.add_theme_constant_override("outline_size", 6)
	root.add_child(info_label)


func _place(c: Control, parent: Control, ax: float, ay: float,
		l: float, t: float, r: float, b: float) -> void:
	parent.add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = l
	c.offset_top = t
	c.offset_right = r
	c.offset_bottom = b
