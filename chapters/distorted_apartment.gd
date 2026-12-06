@tool
extends Node3D

var door_hinge: Node3D
var whisper_label: Label

func _ready() -> void:
	if Engine.is_editor_hint():
		_build_room()
		_build_door()
		_build_editor_player()
		return
	_build_room()
	_build_player()
	_build_door()
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_play_whisper()

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.96
	return m

func _mesh_box(parent: Node3D, node_name: String, at: Vector3, size: Vector3, color: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	var box := BoxMesh.new()
	box.size = size
	node.mesh = box
	node.material_override = _material(color)
	node.position = at
	node.rotation = rot
	parent.add_child(node)
	return node

func _static_box(at: Vector3, size: Vector3, rot: Vector3 = Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	body.position = at
	body.rotation = rot
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.material_override = _material(Color(0.13,0.14,0.21))
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

func _build_room() -> void:
	var world_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004,0.005,0.015)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.18,0.20,0.34)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.85
	world_node.environment = env
	add_child(world_node)
	_static_box(Vector3(0,-0.15,0),Vector3(20,0.3,20))
	_static_box(Vector3(-5.75,2.1,-9.7),Vector3(8.5,4.2,0.5),Vector3(0,0,0.025))
	_static_box(Vector3(5.75,2.1,-9.7),Vector3(8.5,4.2,0.5),Vector3(0,0,0.025))
	_static_box(Vector3(0,3.8,-9.7),Vector3(3.5,0.8,0.5))
	_static_box(Vector3(-9.7,2.1,0),Vector3(20,4.2,0.5),Vector3(0,1.5708,-0.025))
	_static_box(Vector3(9.7,2.1,0),Vector3(20,4.2,0.5),Vector3(0,1.5708,0.025))
	_static_box(Vector3(0,2.1,9.7),Vector3(20,4.2,0.5),Vector3(0,0,-0.02))
	_mesh_box(self,"FloatingFrame",Vector3(-3.2,2.9,-3.4),Vector3(1.6,1.1,0.12),Color(0.22,0.18,0.32))
	_mesh_box(self,"TiltedTable",Vector3(3.8,0.8,-2.8),Vector3(2.8,0.16,1.2),Color(0.20,0.13,0.17),Vector3(0,0,0.16))
	_mesh_box(self,"FloatingMemory",Vector3(1.0,2.5,-4.2),Vector3(0.9,0.08,1.3),Color(0.25,0.30,0.5),Vector3(0.4,0.2,0.2))
	_mesh_box(self,"BrokenPhoto",Vector3(-2.8,1.7,-6.0),Vector3(1.2,0.85,0.08),Color(0.42,0.35,0.38),Vector3(0,0,0.12))
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-28,-30,0)
	light.light_color = Color(0.34,0.4,0.78)
	light.light_energy = 0.22
	add_child(light)
	var pulse := OmniLight3D.new()
	pulse.position = Vector3(0,3,-2)
	pulse.light_color = Color(0.22,0.42,1.0)
	pulse.light_energy = 1.4
	pulse.omni_range = 10
	add_child(pulse)

func _build_editor_player() -> void:
	var preview_body := MeshInstance3D.new()
	preview_body.name = "JustinEditorPreview"
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 1.8
	preview_body.mesh = body_mesh
	preview_body.position = Vector3(0.0, 0.9, 4.0)
	preview_body.material_override = _material(Color(0.22, 0.25, 0.32))
	add_child(preview_body)
	var preview_head := MeshInstance3D.new()
	preview_head.name = "JustinHeadEditorPreview"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.17
	head_mesh.height = 0.34
	preview_head.mesh = head_mesh
	preview_head.position = Vector3(0.0, 1.92, 4.0)
	preview_head.material_override = _material(Color(0.48, 0.37, 0.30))
	add_child(preview_head)

func _build_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Justin"
	player.add_to_group("player")
	player.position = Vector3(0,0.05,4.0)
	player.set_script(load("res://apartment/code/justin.gd"))
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	collision.shape = capsule
	player.add_child(collision)
	add_child(player)

func _build_door() -> void:
	door_hinge = Node3D.new()
	door_hinge.name = "WhisperDoorHinge"
	door_hinge.position = Vector3(-1.1,0,-9.35)
	add_child(door_hinge)
	_mesh_box(door_hinge,"DoorPanel",Vector3(1.1,1.7,0),Vector3(2.2,3.4,0.16),Color(0.025,0.025,0.045))
	_mesh_box(door_hinge,"DoorInset",Vector3(1.1,1.7,0.1),Vector3(1.8,2.9,0.04),Color(0.006,0.007,0.015))
	var dark := _mesh_box(self,"BeyondDoor",Vector3(0,1.7,-10.05),Vector3(2.2,3.5,0.03),Color(0,0,0))
	_mesh_box(self,"DoorFrameLeft",Vector3(-1.3,1.7,-9.4),Vector3(0.18,3.6,0.3),Color(0.07,0.08,0.15))
	_mesh_box(self,"DoorFrameRight",Vector3(1.3,1.7,-9.4),Vector3(0.18,3.6,0.3),Color(0.07,0.08,0.15))
	_mesh_box(self,"DoorFrameTop",Vector3(0,3.45,-9.4),Vector3(2.75,0.18,0.3),Color(0.07,0.08,0.15))

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var heading := Label.new()
	heading.text = "SOMEWHERE FAMILIAR"
	heading.position = Vector2(42,32)
	heading.add_theme_font_size_override("font_size",12)
	heading.add_theme_color_override("font_color",Color(0.58,0.63,0.85))
	layer.add_child(heading)
	whisper_label = Label.new()
	whisper_label.anchor_left = 0.12
	whisper_label.anchor_right = 0.88
	whisper_label.anchor_top = 0.68
	whisper_label.anchor_bottom = 0.84
	whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	whisper_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	whisper_label.add_theme_font_size_override("font_size",22)
	whisper_label.add_theme_color_override("font_color",Color(0.86,0.85,0.92))
	layer.add_child(whisper_label)
	var hint := Label.new()
	hint.text = "WASD TO MOVE  •  MOUSE TO LOOK"
	hint.anchor_left = 0.12
	hint.anchor_right = 0.88
	hint.anchor_top = 0.92
	hint.anchor_bottom = 0.98
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color(0.52,0.54,0.64))
	layer.add_child(hint)

func _play_whisper() -> void:
	await get_tree().create_timer(2.0).timeout
	whisper_label.text = "A whisper comes from behind the apartment door:"
	var fade := create_tween()
	whisper_label.modulate.a = 0.0
	fade.tween_property(whisper_label,"modulate:a",1.0,1.2)
	await fade.finished
	await get_tree().create_timer(1.0).timeout
	whisper_label.text = "You wanted things to be different. So why don't you change them?"
	await get_tree().create_timer(3.0).timeout
	var open_tween := create_tween()
	open_tween.tween_property(door_hinge,"rotation:y",deg_to_rad(-105.0),1.8)
	await open_tween.finished
	whisper_label.text = ""
