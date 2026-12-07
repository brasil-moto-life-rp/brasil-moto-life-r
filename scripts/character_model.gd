class_name CharacterModel
extends Node3D
## Corpo 3D articulado (tronco, cabeça, braços, pernas) feito por código.
## A origem fica nos pés; o personagem olha para -Z.

var hips: Node3D
var torso: Node3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var seated := false
var _t := 0.0


func _ready() -> void:
	var skin := Color(0.72, 0.5, 0.36)
	var shirt := Color(0.95, 0.8, 0.1)
	var pants := Color(0.15, 0.2, 0.45)
	var shoes := Color(0.9, 0.9, 0.9)

	hips = Node3D.new()
	hips.position = Vector3(0, 0.85, 0)
	add_child(hips)

	torso = Node3D.new()
	hips.add_child(torso)
	MeshUtil.box(torso, Vector3(0.45, 0.6, 0.25), Vector3(0, 0.3, 0), shirt)
	MeshUtil.sphere(torso, 0.17, Vector3(0, 0.82, 0), skin)

	arm_l = _limb(torso, Vector3(-0.3, 0.55, 0), 0.65, Vector3(0.12, 0.65, 0.12), skin)
	arm_r = _limb(torso, Vector3(0.3, 0.55, 0), 0.65, Vector3(0.12, 0.65, 0.12), skin)
	leg_l = _limb(hips, Vector3(-0.12, 0, 0), 0.85, Vector3(0.17, 0.85, 0.17), pants)
	leg_r = _limb(hips, Vector3(0.12, 0, 0), 0.85, Vector3(0.17, 0.85, 0.17), pants)
	MeshUtil.box(leg_l, Vector3(0.19, 0.1, 0.28), Vector3(0, -0.8, -0.04), shoes)
	MeshUtil.box(leg_r, Vector3(0.19, 0.1, 0.28), Vector3(0, -0.8, -0.04), shoes)


func _limb(parent: Node3D, pivot_pos: Vector3, length: float, size: Vector3, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	parent.add_child(pivot)
	MeshUtil.box(pivot, size, Vector3(0, -length / 2.0, 0), color)
	return pivot


func set_seated(value: bool) -> void:
	seated = value
	if value:
		leg_l.rotation.x = 1.0
		leg_r.rotation.x = 1.0
		arm_l.rotation.x = 1.3
		arm_r.rotation.x = 1.3
		torso.rotation.x = -0.35
	else:
		leg_l.rotation.x = 0.0
		leg_r.rotation.x = 0.0
		arm_l.rotation.x = 0.0
		arm_r.rotation.x = 0.0
		torso.rotation.x = 0.0


## Animação de caminhada/corrida: balança braços e pernas conforme a velocidade.
func animate_walk(speed: float, delta: float) -> void:
	if seated:
		return
	_t += delta * (4.0 + speed * 1.2)
	var amp := clampf(speed / 5.0, 0.0, 1.0) * 0.7
	leg_l.rotation.x = sin(_t) * amp
	leg_r.rotation.x = -sin(_t) * amp
	arm_l.rotation.x = -sin(_t) * amp
	arm_r.rotation.x = sin(_t) * amp
