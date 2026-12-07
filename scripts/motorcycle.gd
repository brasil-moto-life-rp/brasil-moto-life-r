class_name Motorcycle
extends CharacterBody3D
## Moto com física arcade: aceleração, freio, ré, direção e inclinação nas curvas.
## Frente = -Z. (Marchas, embreagem, suspensão e grau entram nas próximas etapas.)

@export var max_speed := 38.0        # m/s (~137 km/h)
@export var acceleration := 12.0
@export var brake_force := 28.0
@export var reverse_speed := 5.0
@export var steer_rate := 1.9
@export var max_lean := 0.55

var speed := 0.0
var is_ridden := false

var _vertical := 0.0
var _lean_pivot: Node3D
var _front_pivot: Node3D
var _front_wheel: Node3D
var _rear_wheel: Node3D
var _rider: CharacterModel
var _steer_visual := 0.0


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.5, 1.0, 1.9)
	cs.shape = box
	cs.position = Vector3(0, 0.5, 0.1)
	add_child(cs)
	_build_visual()


func _build_visual() -> void:
	var dark := Color(0.08, 0.08, 0.09)
	var red := Color(0.75, 0.08, 0.08)
	var chrome := Color(0.6, 0.6, 0.65)

	_lean_pivot = Node3D.new()
	add_child(_lean_pivot)
	MeshUtil.box(_lean_pivot, Vector3(0.25, 0.3, 1.0), Vector3(0, 0.55, 0.1), dark)
	MeshUtil.box(_lean_pivot, Vector3(0.32, 0.26, 0.45), Vector3(0, 0.82, -0.2), red)
	MeshUtil.box(_lean_pivot, Vector3(0.28, 0.1, 0.6), Vector3(0, 0.78, 0.35), dark)
	MeshUtil.box(_lean_pivot, Vector3(0.2, 0.2, 0.3), Vector3(0, 0.75, 0.8), red)
	_rear_wheel = _make_wheel(_lean_pivot, Vector3(0, 0.32, 0.7))

	_front_pivot = Node3D.new()
	_front_pivot.position = Vector3(0, 0, -0.7)
	_lean_pivot.add_child(_front_pivot)
	_front_wheel = _make_wheel(_front_pivot, Vector3(0, 0.32, 0))
	MeshUtil.box(_front_pivot, Vector3(0.08, 0.7, 0.08), Vector3(0, 0.65, 0), chrome)
	MeshUtil.box(_front_pivot, Vector3(0.75, 0.06, 0.06), Vector3(0, 1.0, 0.1), dark)
	MeshUtil.sphere(_front_pivot, 0.12, Vector3(0, 0.9, -0.1), Color(1.0, 0.95, 0.7))

	_rider = CharacterModel.new()
	_lean_pivot.add_child(_rider)
	_rider.position = Vector3(0, 0, 0.3)
	_rider.set_seated(true)
	_rider.visible = false


func _make_wheel(parent: Node3D, pos: Vector3) -> Node3D:
	var holder := Node3D.new()
	holder.position = pos
	parent.add_child(holder)
	var tire := MeshUtil.cylinder(holder, 0.32, 0.14, Vector3.ZERO, Color(0.05, 0.05, 0.05))
	tire.rotation.z = PI / 2.0
	var rim := MeshUtil.cylinder(holder, 0.18, 0.16, Vector3.ZERO, Color(0.7, 0.7, 0.75))
	rim.rotation.z = PI / 2.0
	return holder


func set_ridden(value: bool) -> void:
	is_ridden = value
	_rider.visible = value


func _physics_process(delta: float) -> void:
	var throttle := 0.0
	var steer := 0.0
	var braking := true  # sem piloto, a moto fica freada
	if is_ridden:
		throttle = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
		steer = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		braking = Input.is_action_pressed("brake")

	if throttle > 0.0:
		var a := acceleration * (1.0 - clampf(absf(speed) / max_speed, 0.0, 1.0) * 0.7)
		speed = move_toward(speed, max_speed * throttle, a * delta)
	elif throttle < 0.0:
		var rate := brake_force if speed > 0.5 else acceleration
		speed = move_toward(speed, -reverse_speed, rate * delta)
	else:
		speed = move_toward(speed, 0.0, 4.0 * delta)
	if braking:
		speed = move_toward(speed, 0.0, brake_force * delta)

	var speed_factor := clampf(absf(speed) / 6.0, 0.0, 1.0)
	var damp := 1.0 - clampf(absf(speed) / max_speed, 0.0, 1.0) * 0.55
	rotate_y(-steer * steer_rate * speed_factor * damp * signf(speed) * delta)

	if is_on_floor():
		_vertical = 0.0
	else:
		_vertical -= 25.0 * delta
	var fwd := -global_transform.basis.z
	velocity = fwd * speed + Vector3(0.0, _vertical, 0.0)
	move_and_slide()
	speed = velocity.dot(fwd)  # bater em parede reduz a velocidade

	# Visual: inclinação, guidão e rodas girando
	var target_lean := -steer * max_lean * clampf(absf(speed) / max_speed * 1.6, 0.0, 1.0)
	_lean_pivot.rotation.z = lerpf(_lean_pivot.rotation.z, target_lean, 6.0 * delta)
	_steer_visual = lerpf(_steer_visual, -steer * 0.4, 10.0 * delta)
	_front_pivot.rotation.y = _steer_visual
	var spin := speed / 0.32 * delta
	_front_wheel.rotation.x -= spin
	_rear_wheel.rotation.x -= spin
