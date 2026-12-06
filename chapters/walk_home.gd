extends Node3D
const APARTMENT_SCENE := "res://apartment/aparment.tscn"
func _ready() -> void:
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
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35,-25,0)
	key.light_color = Color(0.4,0.46,0.62)
	key.light_energy = 0.2
	add_child(key)
func _build_player() -> void:
	var p := CharacterBody3D.new()
	p.name = "Justin"
	p.add_to_group("player")
	p.position = Vector3(0,0.05,19)
	p.set_script(load("res://apartment/code/justin.gd"))
	add_child(p)
	var c := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.34
	sh.height = 1.8
	c.shape = sh
	p.add_child(c)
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
	narration.anchor_left = 0.12
	narration.anchor_right = 0.88
	narration.anchor_top = 0.43
	narration.anchor_bottom = 0.57
	narration.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	narration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	narration.add_theme_font_size_override("font_size", 22)
	narration.add_theme_color_override("font_color", Color(0.88, 0.86, 0.84))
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
