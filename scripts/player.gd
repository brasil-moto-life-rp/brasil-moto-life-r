class_name Player
extends CharacterBody3D
## Jogador a pé. Anda relativo à câmera, sobe e desce da moto com o botão "interact".

signal mounted
signal dismounted

@export var walk_speed := 5.0

var model: CharacterModel
var collision: CollisionShape3D
var camera: FollowCamera
var moto: Motorcycle
var riding := false


func _ready() -> void:
	collision = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.8
	collision.shape = cap
	collision.position.y = 0.9
	add_child(collision)
	model = CharacterModel.new()
	add_child(model)


func _physics_process(delta: float) -> void:
	if riding:
		velocity = Vector3.ZERO
		global_position = moto.global_position
		if Input.is_action_just_pressed("interact") and absf(moto.speed) < 2.0:
			_dismount()
		return

	var input := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward"))
	input = input.limit_length(1.0)
	var yaw := camera.yaw if camera != null else 0.0
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)

	velocity.x = dir.x * walk_speed
	velocity.z = dir.z * walk_speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= 25.0 * delta
	move_and_slide()

	var hspeed := Vector2(velocity.x, velocity.z).length()
	if hspeed > 0.3:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-dir.x, -dir.z), 12.0 * delta)
	model.animate_walk(hspeed, delta)

	if Input.is_action_just_pressed("interact") and near_moto():
		_mount()


func near_moto() -> bool:
	return moto != null and global_position.distance_to(moto.global_position) < 3.0


func _mount() -> void:
	riding = true
	model.visible = false
	collision.set_deferred("disabled", true)
	moto.set_ridden(true)
	mounted.emit()


func _dismount() -> void:
	riding = false
	global_position = moto.global_position - moto.global_transform.basis.x * 1.0 + Vector3.UP * 0.1
	velocity = Vector3.ZERO
	model.visible = true
	model.rotation.y = moto.rotation.y
	collision.set_deferred("disabled", false)
	moto.set_ridden(false)
	dismounted.emit()
