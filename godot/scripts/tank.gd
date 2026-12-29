class_name Tank
extends Node3D

var speed := 0.0
var shell_cooldown := 0.0
var turret: Node3D

func _ready() -> void:
	add_child(Utils.box(Vector3(3.0, 1.0, 5.0), Vector3(0, 0.6, 0), Color(0.25, 0.32, 0.2)))
	turret = Node3D.new()
	turret.position = Vector3(0, 1.4, 0)
	add_child(turret)
	turret.add_child(Utils.box(Vector3(2.0, 0.8, 2.6), Vector3.ZERO, Color(0.22, 0.28, 0.18)))
	var barrel := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.12
	cyl.height = 3.2
	barrel.mesh = cyl
	barrel.rotation_degrees.x = 90
	barrel.position = Vector3(0, 0, -2.2)
	barrel.material_override = Utils.mat(Color(0.15, 0.15, 0.15))
	turret.add_child(barrel)

func _process(delta: float) -> void:
	shell_cooldown = maxf(shell_cooldown - delta, 0.0)
	var main = get_parent()
	if not main.is_controlled(self):
		return
	var throttle := Utils.axis(KEY_S, KEY_W)
	speed = lerpf(speed, throttle * 10.0, 3.0 * delta)
	rotate_y(Utils.axis(KEY_D, KEY_A) * 1.6 * delta)
	global_position += -global_transform.basis.z * speed * delta
	global_position.y = main.height_at(global_position.x, global_position.z) + 0.6
	turret.rotate_y(Utils.axis(KEY_RIGHT, KEY_LEFT) * 1.5 * delta)
	if Input.is_key_pressed(KEY_SPACE) and shell_cooldown <= 0.0:
		_fire()

func _fire() -> void:
	shell_cooldown = 1.0
	var shell := Shell.new()
	get_parent().add_child(shell)
	var dir := -turret.global_transform.basis.z
	shell.global_position = turret.global_position + dir * 3.8
	shell.velocity = dir * 70.0 + Vector3(0, 6, 0)
