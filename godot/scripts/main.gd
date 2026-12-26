extends Node3D

const UnitScript = preload("res://scripts/unit.gd")

var units: Array[StarUnit] = []
var selected_index := 0
var camera_pivot: Node3D
var camera: Camera3D
var hud: CanvasLayer
var status_label: Label
var help_label: Label
var held := {"up": false, "down": false, "left": false, "right": false}
var touch_move := Vector2.ZERO
var ray_length := 300.0

func _ready() -> void:
	randomize()
	_build_world()
	_spawn_armies()
	_build_camera()
	_build_hud()
	_select_unit(0)

func _process(delta: float) -> void:
	_update_camera(delta)
	_update_hud()
	_update_player_command()
	if Input.is_action_just_pressed("ui_cancel"):
		_select_next()

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025, 0.045, 0.075)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.55, 0.68)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(110, 110)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.12, 0.17, 0.19)
	ground_mat.roughness = 0.92
	ground.material_override = ground_mat
	add_child(ground)
	var floor_body := StaticBody3D.new()
	floor_body.position.y = -0.55
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(110, 1, 110)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	add_child(floor_body)
	var grid := GridMap.new()
	grid.name = "TacticalGrid"
	grid.position.y = 0.015
	add_child(grid)
	for i in range(-50, 51, 5):
		_add_line(Vector3(i, 0.025, -50), Vector3(i, 0.025, 50), Color(0.12, 0.32, 0.38, 0.32))
		_add_line(Vector3(-50, 0.025, i), Vector3(50, 0.025, i), Color(0.12, 0.32, 0.38, 0.32))
	_build_base(Vector3(-25, 0, 0), Color(0.05, 0.42, 0.62))
	_build_base(Vector3(25, 0, 0), Color(0.10, 0.48, 0.34))
	_build_forest()
	_build_landmarks()
	for i in range(18):
		var x := randf_range(-42, 42)
		var z := randf_range(-42, 42)
		if abs(x) < 12 and abs(z) < 12:
			continue
		_build_crystal(Vector3(x, 0, z))


func _build_forest() -> void:
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.22, 0.13, 0.075)
	var leaf_colors := [Color(0.10, 0.34, 0.20), Color(0.14, 0.42, 0.24), Color(0.20, 0.39, 0.22)]
	for i in range(85):
		var x := randf_range(-48.0, 48.0)
		var z := randf_range(-48.0, 48.0)
		if (Vector2(x + 25.0, z).length() < 11.0) or (Vector2(x - 25.0, z).length() < 11.0):
			continue
		if abs(x) < 10.0 and abs(z) < 10.0:
			continue
		var scale_value := randf_range(0.75, 1.55)
		var tree := Node3D.new()
		tree.position = Vector3(x, 0.0, z)
		add_child(tree)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.16 * scale_value
		trunk_mesh.bottom_radius = 0.28 * scale_value
		trunk_mesh.height = 2.2 * scale_value
		trunk.mesh = trunk_mesh
		trunk.position.y = 1.1 * scale_value
		trunk.material_override = trunk_mat
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.05 * scale_value
		crown_mesh.height = 2.1 * scale_value
		crown.mesh = crown_mesh
		crown.position.y = 2.55 * scale_value
		var leaf_mat := StandardMaterial3D.new()
		leaf_mat.albedo_color = leaf_colors[randi() % leaf_colors.size()]
		leaf_mat.roughness = 0.95
		crown.material_override = leaf_mat
		tree.add_child(crown)
	for i in range(35):
		var rock := MeshInstance3D.new()
		var rock_mesh := SphereMesh.new()
		var radius := randf_range(0.35, 1.1)
		rock_mesh.radius = radius
		rock_mesh.height = radius * 1.4
		rock.mesh = rock_mesh
		rock.position = Vector3(randf_range(-48, 48), radius * 0.45, randf_range(-48, 48))
		var rock_mat := StandardMaterial3D.new()
		rock_mat.albedo_color = Color(0.25, 0.30, 0.32)
		rock.material_override = rock_mat
		add_child(rock)

func _build_landmarks() -> void:
	# A non-combat research outpost and a marked survey landing zone.
	_add_box(self, Vector3(9, 0.25, 9), Vector3(25, 0.18, 18), Color(0.12, 0.20, 0.23))
	_add_box(self, Vector3(5.5, 2.8, 4.5), Vector3(25, 1.65, 18), Color(0.24, 0.37, 0.42))
	_add_box(self, Vector3(6.0, 0.18, 5.0), Vector3(25, 3.1, 18), Color(0.38, 0.66, 0.72))
	_add_box(self, Vector3(12, 0.12, 12), Vector3(-25, 0.08, 18), Color(0.18, 0.28, 0.31))
	_add_box(self, Vector3(0.35, 0.16, 9), Vector3(-25, 0.2, 18), Color(0.85, 0.78, 0.30))
	_add_box(self, Vector3(9, 0.16, 0.35), Vector3(-25, 0.2, 18), Color(0.85, 0.78, 0.30))

func _add_line(a: Vector3, b: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(a)
	mesh.surface_add_vertex(b)
	mesh.surface_end()
	mesh_instance.mesh = mesh
	add_child(mesh_instance)

func _build_base(pos: Vector3, color: Color) -> void:
	_add_box(self, Vector3(13, 0.45, 13), pos + Vector3(0, 0.22, 0), Color(0.08, 0.12, 0.16))
	_add_box(self, Vector3(5.5, 3.2, 5.5), pos + Vector3(0, 1.8, 0), color)
	_add_box(self, Vector3(6.5, 0.25, 6.5), pos + Vector3(0, 3.5, 0), Color(0.65, 0.82, 0.9))
	for x in [-4.5, 4.5]:
		_add_box(self, Vector3(1.2, 4.5, 1.2), pos + Vector3(x, 2.3, -4.5), Color(0.18, 0.28, 0.34))

func _build_crystal(pos: Vector3) -> void:
	var crystal := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = Vector3(randf_range(1.0, 2.2), randf_range(1.8, 4.5), randf_range(1.0, 2.2))
	crystal.mesh = mesh
	crystal.position = pos + Vector3(0, mesh.size.y * 0.5, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.55, 0.62)
	mat.emission_enabled = true
	mat.emission = Color(0.02, 0.2, 0.28)
	mat.emission_energy_multiplier = 0.7
	crystal.material_override = mat
	add_child(crystal)

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.25
	mat.roughness = 0.55
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

func _spawn_armies() -> void:
	var positions := [
		Vector3(-17, 0, -7), Vector3(-20, 0, 0), Vector3(-17, 0, 7), Vector3(-12, 5, -12)
	]
	_create_unit(StarUnit.UnitType.EXPLORER, 0, "Pathfinder", positions[0])
	_create_unit(StarUnit.UnitType.ROVER, 0, "Atlas Survey Rover", positions[1])
	_create_unit(StarUnit.UnitType.CAR, 0, "Scout Vehicle", positions[2])
	_create_unit(StarUnit.UnitType.AIRCRAFT, 0, "Survey VTOL", positions[3])

func _create_unit(kind: StarUnit.UnitType, faction: int, label_text: String, pos: Vector3) -> void:
	var unit: StarUnit = UnitScript.new()
	unit.setup(kind, faction, label_text)
	unit.position = pos
	add_child(unit)
	units.append(unit)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 7, 12)
	camera.rotation_degrees = Vector3(-24, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(300, 92)
	hud.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 20)
	column.add_child(status_label)
	help_label = Label.new()
	help_label.text = "Tap any exploration unit to control it  |  NEXT to switch"
	help_label.add_theme_font_size_override("font_size", 13)
	column.add_child(help_label)
	var next_button := Button.new()
	next_button.text = "NEXT FRIENDLY UNIT  ›"
	next_button.custom_minimum_size = Vector2(220, 52)
	next_button.pressed.connect(_select_next)
	hud.add_child(next_button)
	next_button.anchor_left = 1.0
	next_button.anchor_right = 1.0
	next_button.offset_left = -250
	next_button.offset_right = -18
	next_button.offset_top = 18
	next_button.offset_bottom = 70
	_add_control_button("▲", Vector2(95, -180), "up")
	_add_control_button("▼", Vector2(95, -65), "down")
	_add_control_button("◀", Vector2(28, -122), "left")
	_add_control_button("▶", Vector2(162, -122), "right")
	var note := Label.new()
	note.text = "AIRCRAFT: move horizontally; use SPACE / CTRL for altitude on keyboard"
	note.position = Vector2(18, 120)
	note.add_theme_font_size_override("font_size", 12)
	hud.add_child(note)

func _add_control_button(caption: String, offset: Vector2, direction: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(58, 58)
	button.anchor_left = 0.0
	button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 58
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 58
	button.button_down.connect(func(): held[direction] = true)
	button.button_up.connect(func(): held[direction] = false)
	hud.add_child(button)

func _select_unit(index: int) -> void:
	if units.is_empty():
		return
	selected_index = posmod(index, units.size())
	for i in range(units.size()):
		units[i].set_selected(i == selected_index)
		camera_pivot.global_position = units[selected_index].global_position

func _select_next() -> void:
	_select_unit(selected_index + 1)

func _update_player_command() -> void:
	if units.is_empty():
		return
	var x := float(held["right"]) - float(held["left"])
	var y := float(held["down"]) - float(held["up"])
	var direction := Vector2(x, y)
	if direction.length() > 1.0:
		direction = direction.normalized()
	units[selected_index].set_command(direction)
	if Input.is_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		direction.y += 1.0
	if Input.is_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		direction.x += 1.0
	units[selected_index].set_command(direction.normalized())

func _update_camera(delta: float) -> void:
	if units.is_empty():
		return
	var target := units[selected_index].global_position
	camera_pivot.global_position = camera_pivot.global_position.lerp(target, min(delta * 5.0, 1.0))

func _update_hud() -> void:
	if units.is_empty():
		return
	var unit := units[selected_index]
	var kind_name: String = ["EXPLORER", "ATLAS ROVER", "SCOUT CAR", "SURVEY VTOL"][int(unit.unit_type)]
	status_label.text = "STARFRONT  |  " + unit.unit_label + "  [" + kind_name + "]"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			_select_next()
	if event is InputEventScreenTouch and event.pressed:
		_try_select_at(event.position)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_try_select_at(event.position)

func _try_select_at(screen_position: Vector2) -> void:
	var origin := camera.project_ray_origin(screen_position)
	var end := origin + camera.project_ray_normal(screen_position) * ray_length
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_areas = true
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if result.has("collider"):
		var node: Node = result.collider
		while node and not (node is StarUnit):
			node = node.get_parent()
		if node is StarUnit and node.team == 0:
			_select_unit(units.find(node))
