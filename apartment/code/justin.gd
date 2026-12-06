extends CharacterBody3D

@export var move_speed: float = 2.0
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.0022

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pitch: float = 0.0
var walk_cycle: float = 0.0
var camera_pivot: Node3D

func _ready() -> void:
	camera_pivot = get_node_or_null("CameraPivot") as Node3D
	if camera_pivot == null:
		camera_pivot = Node3D.new()
		camera_pivot.name = "CameraPivot"
		add_child(camera_pivot)
	camera_pivot.position = Vector3(0.0, 1.62, 0.0)
	for child in get_children():
		if child is CollisionShape3D and child.position.y < 0.1:
			child.position.y = 0.9
	var old_capsule := get_node_or_null("body") as MeshInstance3D
	if old_capsule:
		old_capsule.visible = false
	var camera := camera_pivot.get_node_or_null("Camera3D") as Camera3D
	if camera == null:
		camera = Camera3D.new()
		camera.name = "Camera3D"
		camera_pivot.add_child(camera)
	camera.position = Vector3.ZERO
	camera.fov = 75.0
	camera.near = 0.05
	camera.current = true
	camera.cull_mask = 1
	camera_pivot.rotation.x = camera_pitch
	_build_justin_visual()
	_build_first_person_phone(camera)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_justin_visual() -> void:
	if has_node("JustinModel"):
		return
	var model := Node3D.new()
	model.name = "JustinModel"
	add_child(model)
	var skin := _make_material(Color(0.72, 0.49, 0.37))
	var shirt := _make_material(Color(0.16, 0.23, 0.34))
	var pants := _make_material(Color(0.12, 0.14, 0.19))
	var hair := _make_material(Color(0.10, 0.075, 0.06))
	_add_capsule(model, "Torso", Vector3(0, 1.05, 0), 0.34, 0.78, shirt)
	_add_capsule(model, "Neck", Vector3(0, 1.53, 0), 0.12, 0.20, skin)
	_add_sphere(model, "Head", Vector3(0, 1.78, 0), Vector3(0.24, 0.30, 0.23), skin)
	_add_sphere(model, "Hair", Vector3(0, 1.96, -0.015), Vector3(0.25, 0.16, 0.24), hair)
	for side in [-1.0, 1.0]:
		_add_capsule(model, "Arm", Vector3(side * 0.43, 1.08, 0), 0.105, 0.62, shirt)
		_add_sphere(model, "Hand", Vector3(side * 0.44, 0.70, 0), Vector3(0.11, 0.13, 0.10), skin)
		_add_capsule(model, "Leg", Vector3(side * 0.16, 0.39, 0), 0.14, 0.72, pants)
		_add_box(model, "Shoe", Vector3(side * 0.16, 0.08, -0.07), Vector3(0.25, 0.14, 0.38), _make_material(Color(0.07, 0.07, 0.08)))
	# The head is hidden from the first-person camera, but remains part of the character asset.
	# Keep the complete character visible in the editor/scene viewport, but exclude
	# the head from the first-person camera so it cannot obstruct the view.
	for part in model.get_children():
		if part is MeshInstance3D:
			part.layers = 2


func _build_first_person_phone(camera: Camera3D) -> void:
	if camera.has_node("OpeningPhoneRig"):
		return
	var rig := Node3D.new()
	rig.name = "OpeningPhoneRig"
	# Keep the phone lower and farther to the right so it does not cover the
	# centre of the view. Its UI is rendered by a high-resolution SubViewport.
	rig.position = Vector3(0.38, -0.30, -0.66)
	camera.add_child(rig)

	var skin := _make_material(Color(0.64, 0.43, 0.33))
	var sleeve := _make_material(Color(0.10, 0.14, 0.20))
	var phone_frame := _make_material(Color(0.018, 0.022, 0.03))

	# A restrained right-hand grip: the sleeve and palm sit behind the phone,
	# while only the thumb and curled fingertips cross its edges. This avoids
	# the oversized segmented mannequin-hand silhouette.
	var forearm := MeshInstance3D.new()
	forearm.name = "JustinForearm"
	var forearm_mesh := CapsuleMesh.new()
	forearm_mesh.radius = 0.072
	forearm_mesh.height = 0.52
	forearm.mesh = forearm_mesh
	forearm.material_override = sleeve
	forearm.position = Vector3(0.31, -0.36, -0.27)
	forearm.rotation = Vector3(deg_to_rad(-8.0), 0.0, deg_to_rad(-0.42))
	rig.add_child(forearm)

	var wrist := MeshInstance3D.new()
	wrist.name = "JustinWrist"
	var wrist_mesh := SphereMesh.new()
	wrist_mesh.radius = 0.5
	wrist_mesh.height = 1.0
	wrist.mesh = wrist_mesh
	wrist.scale = Vector3(0.14, 0.17, 0.13)
	wrist.material_override = skin
	wrist.position = Vector3(0.255, -0.13, -0.235)
	rig.add_child(wrist)

	var palm := MeshInstance3D.new()
	palm.name = "JustinPalm"
	var palm_mesh := SphereMesh.new()
	palm_mesh.radius = 0.5
	palm_mesh.height = 1.0
	palm.mesh = palm_mesh
	palm.scale = Vector3(0.235, 0.30, 0.105)
	palm.material_override = skin
	palm.position = Vector3(0.245, 0.035, -0.235)
	rig.add_child(palm)

	# The thumb rests naturally on the front-left edge of the phone.
	var thumb := MeshInstance3D.new()
	thumb.name = "JustinThumb"
	var thumb_mesh := CapsuleMesh.new()
	thumb_mesh.radius = 0.034
	thumb_mesh.height = 0.19
	thumb.mesh = thumb_mesh
	thumb.material_override = skin
	thumb.position = Vector3(-0.185, -0.16, -0.065)
	thumb.rotation = Vector3(deg_to_rad(-12.0), 0.0, deg_to_rad(-0.72))
	rig.add_child(thumb)
	var thumb_tip := MeshInstance3D.new()
	thumb_tip.name = "JustinThumbTip"
	var thumb_tip_mesh := SphereMesh.new()
	thumb_tip_mesh.radius = 0.5
	thumb_tip_mesh.height = 1.0
	thumb_tip.mesh = thumb_tip_mesh
	thumb_tip.scale = Vector3(0.075, 0.075, 0.065)
	thumb_tip.material_override = skin
	thumb_tip.position = Vector3(-0.145, -0.225, -0.058)
	rig.add_child(thumb_tip)

	# Four softly rounded fingertips curl around the far/right edge. Most of
	# each finger stays behind the handset, as it would in a real grip.
	for finger_index in range(4):
		var finger := MeshInstance3D.new()
		finger.name = "PhoneFinger%d" % finger_index
		var finger_mesh := CapsuleMesh.new()
		finger_mesh.radius = 0.026
		finger_mesh.height = 0.135
		finger.mesh = finger_mesh
		finger.material_override = skin
		finger.position = Vector3(0.218, 0.17 - float(finger_index) * 0.105, -0.19)
		finger.rotation = Vector3(deg_to_rad(8.0), 0.0, deg_to_rad(0.18))
		rig.add_child(finger)
		var knuckle := MeshInstance3D.new()
		knuckle.name = "PhoneFingerKnuckle%d" % finger_index
		var knuckle_mesh := SphereMesh.new()
		knuckle_mesh.radius = 0.5
		knuckle_mesh.height = 1.0
		knuckle.mesh = knuckle_mesh
		knuckle.scale = Vector3(0.052, 0.055, 0.045)
		knuckle.material_override = skin
		knuckle.position = Vector3(0.205, 0.225 - float(finger_index) * 0.105, -0.155)
		rig.add_child(knuckle)

	var phone := MeshInstance3D.new()
	phone.name = "PhoneBody3D"
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.42, 0.76, 0.032)
	phone.mesh = body_mesh
	phone.material_override = phone_frame
	phone.position = Vector3(0.0, 0.0, -0.12)
	rig.add_child(phone)

	# Use a true front-facing QuadMesh for the display. A thin BoxMesh can
	# show its dark side/back face at first-person angles and hide the UI.
	var screen := MeshInstance3D.new()
	screen.name = "PhoneScreen3D"
	var screen_mesh := QuadMesh.new()
	screen_mesh.size = Vector2(0.394, 0.724)
	screen.mesh = screen_mesh
	screen.position = Vector3(0.0, 0.0, -0.100)
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(screen)

	# A 768x1400 UI texture avoids the fuzzy, oversized Label3D text.
	var phone_viewport := SubViewport.new()
	phone_viewport.name = "PhoneScreenViewport"
	phone_viewport.size = Vector2i(1536, 2800)
	phone_viewport.transparent_bg = false
	phone_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	phone_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	phone_viewport.gui_disable_input = true
	rig.add_child(phone_viewport)

	var ui := Control.new()
	ui.name = "PhoneUI"
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	phone_viewport.add_child(ui)

	var background := ColorRect.new()
	background.color = Color(0.94, 0.96, 0.98)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(background)

	var header := ColorRect.new()
	header.color = Color(0.99, 0.99, 1.0)
	header.position = Vector2(0, 0)
	header.size = Vector2(1536, 410)
	ui.add_child(header)

	var contact := Label.new()
	contact.text = "IRIS"
	contact.position = Vector2(108, 124)
	contact.size = Vector2(1320, 140)
	contact.add_theme_font_size_override("font_size", 72)
	contact.add_theme_color_override("font_color", Color(0.08, 0.12, 0.18))
	ui.add_child(contact)

	var status := Label.new()
	status.text = "Today"
	status.position = Vector2(108, 290)
	status.size = Vector2(1320, 84)
	status.add_theme_font_size_override("font_size", 42)
	status.add_theme_color_override("font_color", Color(0.38, 0.43, 0.49))
	ui.add_child(status)

	_add_phone_bubble(ui, "Hey, Iris. Are you home?", Vector2(76, 520), Vector2(1180, 360), false)
	_add_phone_status(ui, "Delivered", Vector2(780, 900))
	_add_phone_bubble(ui, "Can we talk when I get there?", Vector2(76, 1120), Vector2(1260, 380), false)
	_add_phone_status(ui, "Delivered  •  No reply", Vector2(600, 1540))

	var home_bar := ColorRect.new()
	home_bar.color = Color(0.16, 0.19, 0.23)
	home_bar.position = Vector2(568, 2680)
	home_bar.size = Vector2(400, 20)
	home_bar.add_theme_constant_override("corner_radius", 5)
	ui.add_child(home_bar)

	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_texture = phone_viewport.get_texture()
	screen_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	screen_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	screen_material.roughness = 1.0
	screen_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	screen_material.disable_receive_shadows = true
	screen.material_override = screen_material


func _add_phone_bubble(parent: Control, message: String, at: Vector2, bubble_size: Vector2, _outgoing: bool) -> void:
	var bubble := Panel.new()
	bubble.position = at
	bubble.size = bubble_size
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0)
	style.corner_radius_top_left = 28
	style.corner_radius_top_right = 28
	style.corner_radius_bottom_left = 28
	style.corner_radius_bottom_right = 28
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	bubble.add_theme_stylebox_override("panel", style)
	parent.add_child(bubble)

	var label := Label.new()
	label.text = message
	label.position = Vector2(22, 18)
	label.size = bubble_size - Vector2(44, 36)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 62)
	label.add_theme_color_override("font_color", Color(0.08, 0.11, 0.16))
	bubble.add_child(label)


func _add_phone_status(parent: Control, value: String, at: Vector2) -> void:
	var label := Label.new()
	label.text = value
	label.position = at
	label.size = Vector2(340, 48)
	label.add_theme_font_size_override("font_size", 44)
	label.add_theme_color_override("font_color", Color(0.28, 0.43, 0.48))
	parent.add_child(label)


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	return material

func _add_capsule(parent: Node3D, node_name: String, at: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = at
	parent.add_child(mesh_instance)

func _add_sphere(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh_instance.mesh = mesh
	mesh_instance.scale = dimensions
	mesh_instance.material_override = material
	mesh_instance.position = at
	parent.add_child(mesh_instance)

func _add_box(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = at
	parent.add_child(mesh_instance)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pitch = clampf(camera_pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-80.0), deg_to_rad(80.0))
		camera_pivot.rotation.x = camera_pitch
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	var horizontal := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var vertical := Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	if Input.is_key_pressed(KEY_D): horizontal += 1.0
	if Input.is_key_pressed(KEY_A): horizontal -= 1.0
	if Input.is_key_pressed(KEY_S): vertical += 1.0
	if Input.is_key_pressed(KEY_W): vertical -= 1.0
	var input_dir := Vector2(horizontal, vertical).normalized()
	_animate_justin(delta, input_dir.length_squared() > 0.0)
	var move_direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if move_direction.length_squared() > 0.0:
		velocity.x = move_direction.x * move_speed
		velocity.z = move_direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 8.0 * delta)
	move_and_slide()


func _animate_justin(delta: float, moving: bool) -> void:
	var model := get_node_or_null("JustinModel") as Node3D
	if model == null:
		return
	if moving:
		walk_cycle += delta * 8.5
		model.position.y = absf(sin(walk_cycle * 2.0)) * 0.035
	else:
		walk_cycle = 0.0
		model.position.y = move_toward(model.position.y, 0.0, delta * 0.12)
	for part in model.get_children():
		if part is Node3D:
			if part.name.begins_with("Arm"):
				part.rotation.x = sin(walk_cycle) * (0.48 if moving else 0.0)
			elif part.name.begins_with("Leg"):
				part.rotation.x = -sin(walk_cycle) * (0.42 if moving else 0.0)
