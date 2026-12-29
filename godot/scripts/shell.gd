class_name Shell
extends Node3D

var velocity := Vector3.ZERO
var life := 4.0

func _ready() -> void:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.2
	s.height = 0.4
	mi.mesh = s
	mi.material_override = Utils.mat(Color(1.0, 0.6, 0.1))
	add_child(mi)

func _process(delta: float) -> void:
	velocity.y -= 9.8 * delta
	global_position += velocity * delta
	life -= delta
	var main = get_parent()
	if life <= 0.0 or global_position.y < main.height_at(global_position.x, global_position.z):
		queue_free()
