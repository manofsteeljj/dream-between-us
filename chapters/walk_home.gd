@tool
extends Node3D
const APARTMENT_SCENE := "res://apartment/aparment.tscn"
func _ready() -> void:
	if Engine.is_editor_hint():
		_build_street()
		_build_editor_player()
	else:
		_build_street()
		_build_player()
		_build_entrance()
		_build_hud()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	return m
func _static_box(at: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = at
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _mat(color)
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
func _box(at: Vector3, size: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _mat(color)
	mesh.position = at
	add_child(mesh)
func _build_street() -> void:
	var wn := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.018,0.025,0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.34,0.38,0.50)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	wn.environment = env
	add_child(wn)
	_static_box(Vector3(0,-0.15,0),Vector3(12,0.3,70),Color(0.07,0.08,0.10))
	_static_box(Vector3(-7.2,-0.02,0),Vector3(2.4,0.3,70),Color(0.25,0.25,0.27))
	_static_box(Vector3(7.2,-0.02,0),Vector3(2.4,0.3,70),Color(0.25,0.25,0.27))
	_static_box(Vector3(0,5.2,-27),Vector3(17,10.4,8),Color(0.27,0.25,0.27))
	_box(Vector3(0,5.3,-22.8),Vector3(16.8,9.8,0.1),Color(0.39,0.34,0.34))
	_box(Vector3(0,3.35,-21.5),Vector3(4.6,0.22,1.8),Color(0.12,0.13,0.17))
	_box(Vector3(0,1.2,-21.0),Vector3(2.0,2.4,0.12),Color(0.09,0.08,0.09))
	for x in [-5.5,5.5]:
		for y in [2.2,5.0,7.8]:
			var w := _mat(Color(0.7,0.5,0.3))
			w.emission_enabled = true
			w.emission = Color(0.8,0.4,0.18)
			w.emission_energy_multiplier = 0.4
			var pane := MeshInstance3D.new()
			var pane_mesh := BoxMesh.new()
			pane_mesh.size = Vector3(2,1.4,0.06)
			pane.mesh = pane_mesh
			pane.material_override = w
			pane.position = Vector3(x,y,-22.72)
			add_child(pane)
	for z in [-8.0,4.0,16.0]:
		var lamp := Node3D.new()
		lamp.position = Vector3(-5.7,0,z)
		add_child(lamp)
		_box(Vector3(-5.7,3,z),Vector3(0.12,6,0.12),Color(0.12,0.13,0.16))
		var light := OmniLight3D.new()
		light.position = Vector3(0,5.8,0)
		light.light_color = Color(1,0.7,0.46)
		light.light_energy = 1.35
		light.omni_range = 8
		lamp.add_child(light)

	# Distant buildings make the street read as a complete neighborhood.
	for side in [-1.0, 1.0]:
		for i in range(3):
			var z := -8.0 + float(i) * 17.0
			var width := 7.0 if i % 2 == 0 else 5.5
			_static_box(Vector3(side * 13.0, 4.0, z), Vector3(width, 8.0, 11.0), Color(0.12,0.14,0.19) if side < 0.0 else Color(0.17,0.15,0.17))
			_box(Vector3(side * 13.0, 4.0, z + 5.56), Vector3(width - 0.3, 7.7, 0.08), Color(0.20,0.21,0.25))
			for wx in range(2):
				for wy in range(3):
					var pane := MeshInstance3D.new()
					var pm := BoxMesh.new()
					pm.size = Vector3(1.25, 1.15, 0.07)
					pane.mesh = pm
					var wm := _mat(Color(0.48,0.34,0.22))
					wm.emission_enabled = true
					wm.emission = Color(0.65,0.30,0.12)
					wm.emission_energy_multiplier = 0.25
					pane.material_override = wm
					pane.position = Vector3(side * 13.0 + (float(wx) - 0.5) * (width - 2.0), 2.0 + float(wy) * 2.0, z + 5.62)
					add_child(pane)
	# Dashed road center line and curb details.
	for z in range(-31, 34, 7):
		_box(Vector3(0.0, 0.012, float(z)), Vector3(0.12, 0.025, 3.2), Color(0.62,0.57,0.43))
	for side in [-1.0, 1.0]:
		_static_box(Vector3(side * 6.05, 0.03, 0.0), Vector3(0.12,0.12,70.0), Color(0.42,0.40,0.36))
	# A few low-poly trees along the sidewalks.
	for z in [-15.0, 2.0, 19.0]:
		for side in [-1.0, 1.0]:
			var trunk := MeshInstance3D.new()
			var trunk_mesh := CylinderMesh.new()
			trunk_mesh.top_radius = 0.12
			trunk_mesh.bottom_radius = 0.18
			trunk_mesh.height = 2.0
			trunk.mesh = trunk_mesh
			trunk.position = Vector3(side * 7.7, 1.0, z)
			trunk.material_override = _mat(Color(0.16,0.11,0.09))
			add_child(trunk)
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 1.15
			crown_mesh.height = 2.1
			crown.mesh = crown_mesh
			crown.position = Vector3(side * 7.7, 2.5, z)
			crown.material_override = _mat(Color(0.07,0.13,0.12))
			add_child(crown)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35,-25,0)
	key.light_color = Color(0.4,0.46,0.62)
	key.light_energy = 0.2
	add_child(key)

func _build_editor_player() -> void:
	# Static preview silhouette: visible in the editor without running the controller.
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	body.mesh = capsule
	body.position = Vector3(0.0, 0.9, 19.0)
	body.material_override = _mat(Color(0.22,0.25,0.32))
	add_child(body)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.17
	sphere.height = 0.34
	head.mesh = sphere
	head.position = Vector3(0.0, 1.92, 19.0)
	head.material_override = _mat(Color(0.48,0.37,0.30))
	add_child(head)

func _build_player() -> void:
	var p := CharacterBody3D.new()
	p.name = "Justin"
	p.add_to_group("player")
	p.position = Vector3(0,0.05,19)
	p.set_script(load("res://apartment/code/justin.gd"))
	var c := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.34
	sh.height = 1.8
	c.shape = sh
	p.add_child(c)
	add_child(p)
func _build_entrance() -> void:
	var area := Area3D.new()
	area.position = Vector3(0,1.2,-19.4)
	add_child(area)
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(3.8,2.8,2.8)
	c.shape = sh
	area.add_child(c)
	area.body_entered.connect(_on_enter)
func _on_enter(body: Node3D) -> void:
	if body.name == "Justin":
		get_tree().change_scene_to_file(APARTMENT_SCENE)
func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.text = "A LONG DAY  •  WALK HOME"
	label.position = Vector2(38,32)
	label.add_theme_font_size_override("font_size",13)
	label.add_theme_color_override("font_color",Color(0.82,0.78,0.74))
	layer.add_child(label)
	var narration := Label.new()
	narration.text = "After a long, exhausting day of work, Justin makes his way home."
	narration.anchor_left = 0.0
	narration.anchor_right = 0.72
	narration.anchor_top = 1.0
	narration.anchor_bottom = 1.0
	narration.offset_left = 42
	narration.offset_top = -112
	narration.offset_right = 0
	narration.offset_bottom = -72
	narration.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	narration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	narration.add_theme_font_size_override("font_size", 20)
	narration.add_theme_color_override("font_color", Color(0.94, 0.92, 0.88))
	narration.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	narration.add_theme_constant_override("shadow_offset_x", 2)
	narration.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(narration)
	var narration_tween := create_tween()
	narration.modulate.a = 0.0
	narration_tween.tween_property(narration, "modulate:a", 1.0, 1.0)
	narration_tween.tween_interval(3.0)
	narration_tween.tween_property(narration, "modulate:a", 0.0, 1.2)
	var hint := Label.new()
	hint.text = "WASD TO WALK  •  MOUSE TO LOOK  •  REACH YOUR APARTMENT"
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = 38
	hint.offset_top = -48
	hint.offset_bottom = -20
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color(0.72,0.73,0.78))
	layer.add_child(hint)
