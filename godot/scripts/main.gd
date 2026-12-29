extends Node3D

# World: GRID x GRID cells of CELL meters each.
const GRID := 128
const CELL := 4.0
const WORLD_HALF := GRID * CELL * 0.5

var noise := FastNoiseLite.new()
var vehicles: Array = []
var active := 0
var cam: Camera3D
var label: Label

func _ready() -> void:
	randomize()
	noise.seed = randi()
	noise.frequency = 0.012
	noise.fractal_octaves = 5
	_add_environment()
	_build_terrain()
	_build_sea()
	_build_settlements()
	_spawn_vehicles()
	cam = Camera3D.new()
	cam.current = true
	add_child(cam)
	_build_hud()

func is_controlled(v: Node) -> bool:
	return vehicles[active] == v

# ---------- Terrain: mountains, plains, deserts, shores ----------

func height_at(x: float, z: float) -> float:
	var base := noise.get_noise_2d(x, z) * 18.0
	var ridge := 1.0 - absf(noise.get_noise_2d(x * 0.5 + 1000.0, z * 0.5))
	var mountain := pow(maxf(ridge - 0.6, 0.0), 2.0) * 220.0
	return base + mountain

func _color_for(p: Vector3) -> Color:
	if p.y < 1.0:
		return Color(0.82, 0.75, 0.5)
	if noise.get_noise_2d(p.x * 0.3, p.z * 0.3) > 0.3 and p.y < 25.0:
		return Color(0.85, 0.7, 0.42)
	if p.y < 18.0:
		return Color(0.3, 0.5, 0.25)
	if p.y < 35.0:
		return Color(0.45, 0.42, 0.38)
	return Color(0.95, 0.95, 0.97)

func _vertex(x: float, z: float) -> Vector3:
	return Vector3(x, height_at(x, z), z)

func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for v in [a, b, c]:
		st.set_color(_color_for(v))
		st.add_vertex(v)

func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in GRID:
		for j in GRID:
			var x0 := i * CELL - WORLD_HALF
			var z0 := j * CELL - WORLD_HALF
			var a := _vertex(x0, z0)
			var b := _vertex(x0 + CELL, z0)
			var c := _vertex(x0, z0 + CELL)
			var d := _vertex(x0 + CELL, z0 + CELL)
			_add_tri(st, a, c, b)
			_add_tri(st, b, c, d)
	st.generate_normals()
	var mesh := st.commit()

	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mat
	add_child(mi)

	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = mesh.create_trimesh_shape()
	body.add_child(cs)
	add_child(body)

# ---------- Sea and sky ----------

func _add_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.75, 0.95)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.7, 0.75)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)

func _build_sea() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(WORLD_HALF * 4.0, WORLD_HALF * 4.0)
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.1, 0.35, 0.6, 0.8)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.2
	mat.metallic = 0.3
	mi.material_override = mat
	add_child(mi)

# ---------- Villages and cities ----------

func _build_settlements() -> void:
	var placed := 0
	var tries := 0
	var area := WORLD_HALF * 0.7
	while placed < 8 and tries < 400:
		tries += 1
		var cx := randf_range(-area, area)
		var cz := randf_range(-area, area)
		var base := height_at(cx, cz)
		if base < 2.0 or base > 10.0:
			continue
		placed += 1
		var count := 4 + randi() % 8
		for k in count:
			var bx := cx + randf_range(-12.0, 12.0)
			var bz := cz + randf_range(-12.0, 12.0)
			var size := Vector3(randf_range(3.0, 6.0), randf_range(3.0, 9.0), randf_range(3.0, 6.0))
			var by := height_at(bx, bz)
			add_child(Utils.box(size, Vector3(bx, by + size.y * 0.5, bz), Color(0.75, 0.7, 0.6)))

# ---------- Vehicles ----------

func _find_land() -> Vector3:
	for k in 500:
		var x := randf_range(-WORLD_HALF * 0.6, WORLD_HALF * 0.6)
		var z := randf_range(-WORLD_HALF * 0.6, WORLD_HALF * 0.6)
		var h := height_at(x, z)
		if h > 2.0 and h < 12.0:
			return Vector3(x, h, z)
	return Vector3(0, 10, 0)

func _spawn_vehicles() -> void:
	var land := _find_land()
	var tank := Tank.new()
	add_child(tank)
	tank.global_position = land + Vector3(0, 0.6, 0)
	vehicles.append(tank)

	var jet := Jet.new()
	add_child(jet)
	jet.global_position = land + Vector3(15, 30, 15)
	vehicles.append(jet)

# ---------- Camera and HUD ----------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		active = (active + 1) % vehicles.size()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	label = Label.new()
	label.position = Vector2(16, 16)
	label.add_theme_font_size_override("font_size", 22)
	layer.add_child(label)

func _process(delta: float) -> void:
	var target: Node3D = vehicles[active]
	var offset := Vector3(0, 6, 14)
	if target is Jet:
		offset = Vector3(0, 4, 22)
	var desired := target.global_transform * offset
	cam.global_position = cam.global_position.lerp(desired, clampf(6.0 * delta, 0.0, 1.0))
	cam.look_at(target.global_position + Vector3(0, 2, 0), Vector3.UP)
	var name_text := "دبابة" if target is Tank else "طائرة"
	label.text = "المركبة: %s\nW/S حركة  A/D توجيه  Space إطلاق  Tab تبديل" % name_text
