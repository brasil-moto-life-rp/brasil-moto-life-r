class_name FollowCamera
extends Node3D
## Câmera em terceira pessoa. Arraste o dedo (lado direito da tela) para girar.
## No PC: botão direito do mouse. Na moto, volta sozinha para trás após 1,5 s.

@export var distance := 4.5
@export var look_height := 1.4
@export var sensitivity := 0.005
@export var follow_speed := 14.0

var yaw := 0.0
var pitch := -0.25
var target: Node3D

var _arm: SpringArm3D
var _cam: Camera3D
var _drag_index := -1
var _idle_time := 99.0


func _ready() -> void:
	_arm = SpringArm3D.new()
	_arm.spring_length = distance
	_arm.margin = 0.2
	var sh := SphereShape3D.new()
	sh.radius = 0.25
	_arm.shape = sh
	add_child(_arm)
	_cam = Camera3D.new()
	_cam.fov = 70.0
	_cam.current = true
	_arm.add_child(_cam)


func set_target(t: Node3D) -> void:
	target = t


func exclude_body(body: CollisionObject3D) -> void:
	_arm.add_excluded_object(body.get_rid())


func _unhandled_input(event: InputEvent) -> void:
	var w := get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch:
		if event.pressed and _drag_index == -1 and event.position.x > w * 0.4:
			_drag_index = event.index
		elif not event.pressed and event.index == _drag_index:
			_drag_index = -1
	elif event is InputEventScreenDrag and event.index == _drag_index:
		_rotate_view(event.relative)
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		_rotate_view(event.relative)


func _rotate_view(rel: Vector2) -> void:
	yaw -= rel.x * sensitivity
	pitch = clampf(pitch - rel.y * sensitivity, -1.2, 0.5)
	_idle_time = 0.0


func _process(delta: float) -> void:
	if target == null:
		return
	var focus := target.global_position + Vector3.UP * look_height
	global_position = global_position.lerp(focus, clampf(follow_speed * delta, 0.0, 1.0))
	_idle_time += delta
	if target is Motorcycle and (target as Motorcycle).is_ridden and _idle_time > 1.5:
		yaw = lerp_angle(yaw, target.rotation.y, 2.0 * delta)
	rotation = Vector3(pitch, yaw, 0.0)
