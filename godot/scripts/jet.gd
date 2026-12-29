class_name Jet
extends Node3D

var speed := 30.0

func _ready() -> void:
	var grey := Color(0.55, 0.58, 0.62)
	add_child(Utils.box(Vector3(1.2, 1.2, 8.0), Vector3.ZERO, grey))
	add_child(Utils.box(Vector3(8.0, 0.15, 2.0), Vector3(0, 0, 0.5), grey))
	add_child(Utils.box(Vector3(3.0, 0.15, 1.2), Vector3(0, 0.3, 3.5), grey))
	add_child(Utils.box(Vector3(0.15, 1.2, 1.5), Vector3(0, 0.9, 3.5), grey))

func _process(delta: float) -> void:
	var main = get_parent()
	if not main.is_controlled(self):
		return
	speed = clampf(speed + Utils.axis(KEY_S, KEY_W) * 20.0 * delta, 15.0, 90.0)
	rotate_y(Utils.axis(KEY_D, KEY_A) * 1.2 * delta)
	rotate_object_local(Vector3.RIGHT, Utils.axis(KEY_E, KEY_Q) * 0.8 * delta)
	global_position += -global_transform.basis.z * speed * delta
	var ground: float = main.height_at(global_position.x, global_position.z)
	if global_position.y < ground + 6.0:
		global_position.y = ground + 6.0
