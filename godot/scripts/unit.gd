extends CharacterBody3D
class_name StarUnit

enum UnitType { SOLDIER, TANK, CAR, AIRCRAFT }

var unit_type: UnitType = UnitType.SOLDIER
var team: int = 0
var unit_label: String = "Scout"
var is_player_controlled := false
var move_speed := 5.0
var turn_speed := 7.0
var gravity := 18.0
var command_direction := Vector2.ZERO
var ai_target: Node3D
var ai_timer := 0.0
var body_visual: Node3D
var rotor: Node3D

func setup(kind: UnitType, faction: int, label_text: String) -> void:
	unit_type = kind
	team = faction
	unit_label = label_text
	match unit_type:
		UnitType.SOLDIER:
			move_speed = 5.5
		UnitType.TANK:
			move_speed = 3.4
		UnitType.CAR:
			move_speed = 8.0
		UnitType.AIRCRAFT:
			move_speed = 10.0

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 1.0 if unit_type == UnitType.TANK or unit_type == UnitType.CAR else 0.48
	shape.height = 2.0 if unit_type == UnitType.SOLDIER else 1.8
	if unit_type == UnitType.AIRCRAFT:
		shape.radius = 1.2
		shape.height = 1.2
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)
	_build_visual()
	floor_snap_length = 0.4

func _build_visual() -> void:
	body_visual = Node3D.new()
	body_visual.name = "Visual"
	add_child(body_visual)
	var main_color := Color(0.12, 0.72, 0.95) if team == 0 else Color(0.95, 0.28, 0.18)
	match unit_type:
		UnitType.SOLDIER:
			_add_box(body_visual, Vector3(0.48, 0.9, 0.34), Vector3(0, 1.0, 0), main_color)
			_add_sphere(body_visual, 0.23, Vector3(0, 1.62, 0), Color(0.78, 0.84, 0.9))
			_add_box(body_visual, Vector3(0.16, 0.58, 0.18), Vector3(-0.16, 0.35, 0), Color(0.12, 0.18, 0.24))
			_add_box(body_visual, Vector3(0.16, 0.58, 0.18), Vector3(0.16, 0.35, 0), Color(0.12, 0.18, 0.24))
			_add_box(body_visual, Vector3(0.12, 0.55, 0.14), Vector3(-0.34, 1.0, 0), main_color)
			_add_box(body_visual, Vector3(0.12, 0.55, 0.14), Vector3(0.34, 1.0, 0), main_color)
		UnitType.TANK:
			_add_box(body_visual, Vector3(2.2, 0.65, 3.0), Vector3(0, 0.72, 0), Color(0.18, 0.28, 0.32))
			_add_box(body_visual, Vector3(1.35, 0.55, 1.35), Vector3(0, 1.25, -0.15), main_color)
			_add_box(body_visual, Vector3(0.22, 0.22, 2.0), Vector3(0, 1.35, -1.35), Color(0.35, 0.48, 0.55))
			for side in [-1.0, 1.0]:
				_add_box(body_visual, Vector3(0.34, 0.55, 3.15), Vector3(side * 1.18, 0.55, 0), Color(0.08, 0.12, 0.16))
		UnitType.CAR:
			_add_box(body_visual, Vector3(1.8, 0.65, 3.2), Vector3(0, 0.68, 0), main_color)
			_add_box(body_visual, Vector3(1.45, 0.55, 1.55), Vector3(0, 1.18, 0.15), Color(0.12, 0.2, 0.28))
			for x in [-0.95, 0.95]:
				for z in [-1.0, 1.0]:
					_add_cylinder(body_visual, 0.32, 0.18, Vector3(x, 0.35, z), Color(0.035, 0.045, 0.06), Vector3(0, 0, 1.5708))
		UnitType.AIRCRAFT:
			_add_box(body_visual, Vector3(0.48, 0.38, 3.2), Vector3(0, 0, 0), main_color)
			_add_box(body_visual, Vector3(3.5, 0.12, 0.9), Vector3(0, -0.08, 0.1), Color(0.55, 0.68, 0.78))
			_add_box(body_visual, Vector3(1.25, 0.1, 0.45), Vector3(0, 0.08, 1.25), Color(0.35, 0.5, 0.62))
			rotor = Node3D.new()
			rotor.position = Vector3(0, 0.25, -0.9)
			body_visual.add_child(rotor)
			_add_box(rotor, Vector3(2.1, 0.06, 0.12), Vector3.ZERO, Color(0.8, 0.9, 1.0))

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.28
	material.roughness = 0.48
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

func _add_sphere(parent: Node3D, radius: float, pos: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

func _add_cylinder(parent: Node3D, top_radius: float, height_value: float, pos: Vector3, color: Color, rotation_value: Vector3) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = top_radius
	mesh.height = height_value
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.rotation = rotation_value
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

func set_selected(value: bool) -> void:
	is_player_controlled = value
	if body_visual:
		body_visual.scale = Vector3.ONE * (1.12 if value else 1.0)

func set_command(direction: Vector2) -> void:
	command_direction = direction

func _physics_process(delta: float) -> void:
	if unit_type == UnitType.AIRCRAFT:
		_fly(delta)
	else:
		_walk_or_drive(delta)
	if rotor:
		rotor.rotate_y(delta * 18.0)
	if not is_player_controlled and team == 1:
		_ai_step(delta)

func _walk_or_drive(delta: float) -> void:
	var direction := Vector3.ZERO
	if is_player_controlled:
		direction = Vector3(command_direction.x, 0, command_direction.y)
	else:
		direction = _ai_direction()
	direction = direction.normalized()
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2
	if direction.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), turn_speed * delta)
	move_and_slide()

func _fly(delta: float) -> void:
	var direction := Vector3.ZERO
	if is_player_controlled:
		direction = Vector3(command_direction.x, 0, command_direction.y)
	else:
		direction = _ai_direction()
	direction = direction.normalized()
	velocity = direction * move_speed
	if is_player_controlled:
		if Input.is_key_pressed(KEY_SPACE):
			velocity.y = move_speed * 0.55
		elif Input.is_key_pressed(KEY_CTRL):
			velocity.y = -move_speed * 0.45
	else:
		velocity.y = sin(Time.get_ticks_msec() * 0.001 + get_instance_id()) * 0.35
	if direction.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), turn_speed * delta)
	move_and_slide()

func _ai_direction() -> Vector3:
	ai_timer -= get_physics_process_delta_time()
	if ai_timer <= 0.0:
		ai_timer = randf_range(2.0, 5.0)
		var angle := randf() * TAU
		ai_target = null
		return Vector3(cos(angle), 0, sin(angle))
	return Vector3.ZERO
