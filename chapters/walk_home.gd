extends Node3D

const APARTMENT_SCENE := "res://apartment/aparment.tscn"

@onready var entrance: Area3D = $ApartmentEntranceTrigger


func _ready() -> void:
	entrance.body_entered.connect(_on_enter)
	_build_hud()
	_build_opening_phone()
	_build_playable_block_limits()
	_add_city_block_variation()
	_populate_building_gaps()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_enter(body: Node3D) -> void:
	if body.name == "Justin":
		get_tree().change_scene_to_file(APARTMENT_SCENE)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var heading := Label.new()
	heading.text = "A LONG DAY  •  WALK HOME"
	heading.position = Vector2(38, 32)
	heading.add_theme_font_size_override("font_size", 13)
	heading.add_theme_color_override("font_color", Color(0.82, 0.78, 0.74))
	layer.add_child(heading)
	var narration := Label.new()
	narration.text = "After a long, exhausting day of work, Justin makes his way home."
	narration.anchor_left = 0.0
	narration.anchor_right = 0.72
	narration.anchor_top = 1.0
	narration.anchor_bottom = 1.0
	narration.offset_left = 42
	narration.offset_top = -112
	narration.offset_bottom = -72
	narration.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	narration.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	narration.add_theme_font_size_override("font_size", 20)
	narration.add_theme_color_override("font_color", Color(0.94, 0.92, 0.88))
	narration.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	narration.add_theme_constant_override("shadow_offset_x", 2)
	narration.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(narration)
	var fade := create_tween()
	narration.modulate.a = 0.0
	fade.tween_interval(4.2)
	fade.tween_property(narration, "modulate:a", 1.0, 1.0)
	fade.tween_interval(3.0)
	fade.tween_property(narration, "modulate:a", 0.0, 1.2)
	# Life-is-Strange-style objective notification: quiet, paper-like, and anchored top-right.
	var toast := PanelContainer.new()
	toast.name = "ControlNotification"
	toast.anchor_left = 1.0
	toast.anchor_top = 0.0
	toast.anchor_right = 1.0
	toast.anchor_bottom = 0.0
	toast.offset_left = -392
	toast.offset_top = 34
	toast.offset_right = -34
	toast.offset_bottom = 132
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color(0.055, 0.065, 0.095, 0.88)
	toast_style.border_color = Color(0.76, 0.72, 0.88, 0.52)
	toast_style.set_border_width_all(1)
	toast_style.border_width_left = 3
	toast_style.content_margin_left = 18
	toast_style.content_margin_right = 20
	toast_style.content_margin_top = 12
	toast_style.content_margin_bottom = 12
	toast_style.corner_radius_top_left = 2
	toast_style.corner_radius_top_right = 2
	toast_style.corner_radius_bottom_left = 2
	toast_style.corner_radius_bottom_right = 2
	toast.add_theme_stylebox_override("panel", toast_style)
	layer.add_child(toast)
	var toast_text := VBoxContainer.new()
	toast_text.add_theme_constant_override("separation", 5)
	toast.add_child(toast_text)
	var toast_title := Label.new()
	toast_title.text = "OBJECTIVE UPDATED"
	toast_title.add_theme_font_size_override("font_size", 10)
	toast_title.add_theme_color_override("font_color", Color(0.76, 0.70, 0.91))
	toast_title.add_theme_constant_override("outline_size", 1)
	toast_text.add_child(toast_title)
	var toast_body := Label.new()
	toast_body.text = "Follow the sidewalk to your apartment."
	toast_body.add_theme_font_size_override("font_size", 17)
	toast_body.add_theme_color_override("font_color", Color(0.94, 0.93, 0.91))
	toast_text.add_child(toast_body)
	var toast_hint := Label.new()
	toast_hint.text = "WASD Move  ·  Mouse Look  ·  Cross at the marked junction"
	toast_hint.add_theme_font_size_override("font_size", 10)
	toast_hint.add_theme_color_override("font_color", Color(0.67, 0.69, 0.76))
	toast_text.add_child(toast_hint)
	var toast_fade := create_tween()
	toast.modulate.a = 0.0
	toast_fade.tween_property(toast, "modulate:a", 1.0, 0.55)
	toast_fade.tween_interval(17.0)
	toast_fade.tween_property(toast, "modulate:a", 0.0, 1.0)

func _build_opening_phone() -> void:
	# The phone is a real 3D prop attached to Justin's camera and held by his 3D hand.
	var player := get_node_or_null("Justin") as CharacterBody3D
	if player == null:
		push_warning("Justin character was not found; opening phone animation skipped.")
		return
	var camera := player.get_node_or_null("CameraPivot/Camera3D") as Camera3D
	if camera == null:
		push_warning("Justin camera was not found; opening phone animation skipped.")
		return
	var rig := camera.get_node_or_null("OpeningPhoneRig") as Node3D
	if rig == null:
		push_warning("3D phone rig was not created.")
		return

	# Begin almost completely dark so the illuminated phone is the first thing noticed.
	var world := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world and world.environment:
		var target_energy := world.environment.ambient_light_energy
		world.environment.ambient_light_energy = 0.035
		var reveal := create_tween()
		reveal.tween_interval(0.8)
		reveal.tween_property(world.environment, "ambient_light_energy", target_energy, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	rig.position = Vector3(0.42, -0.82, -0.92)
	rig.rotation = Vector3(deg_to_rad(-8.0), deg_to_rad(-5.0), deg_to_rad(5.0))
	var raise_phone := create_tween().set_parallel(true)
	raise_phone.tween_property(rig, "position", Vector3(0.42, -0.38, -0.92), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	raise_phone.tween_property(rig, "rotation", Vector3(deg_to_rad(-2.0), 0.0, deg_to_rad(-2.0)), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await raise_phone.finished

	# Keep the unread messages visible while the street gradually becomes visible.
	await get_tree().create_timer(12.0).timeout
	var lower_phone := create_tween().set_parallel(true)
	lower_phone.tween_property(rig, "position", Vector3(0.42, -1.15, -0.92), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	lower_phone.tween_property(rig, "rotation", Vector3(deg_to_rad(18.0), 0.0, deg_to_rad(12.0)), 2.4)
	await lower_phone.finished
	rig.visible = false

	# After the phone moment, Justin continues home automatically. The route
	# follows the long sidewalk first, then turns across the marked junction.
	var walking_character := get_node_or_null("Justin") as CharacterBody3D
	if walking_character and walking_character.has_method("begin_cinematic_walk"):
		# Explicitly type this path: begin_cinematic_walk expects Array[Vector3],
		# while an inline array literal is inferred as an untyped Array here.
		var cinematic_path: Array[Vector3] = [
			Vector3(-7.7, 0.05, -33.0),
			Vector3(28.0, 0.05, -34.5)
		]
		walking_character.begin_cinematic_walk(cinematic_path, 1.55)


# Keep the playable area focused on the walk home while leaving the larger
# city block visible beyond it. The player can reach the apartment entrance,
# but cannot wander off into the empty outer terrain.
func _build_playable_block_limits() -> void:
	var limits := [
		{ "name": "Limit_West", "position": Vector3(-17.0, 5.0, -15.0), "size": Vector3(1.0, 10.0, 88.0) },
		{ "name": "Limit_East", "position": Vector3(43.0, 5.0, -15.0), "size": Vector3(1.0, 10.0, 88.0) },
		{ "name": "Limit_North", "position": Vector3(13.0, 5.0, -59.0), "size": Vector3(60.0, 10.0, 1.0) },
		{ "name": "Limit_South", "position": Vector3(13.0, 5.0, 29.0), "size": Vector3(60.0, 10.0, 1.0) }
	]
	for data in limits:
		var wall := StaticBody3D.new()
		wall.name = data.name
		wall.position = data.position
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = data.size
		shape.shape = box
		wall.add_child(shape)
		add_child(wall)


# Give the repeated blockout buildings subtle differences so the street reads
# as a neighborhood rather than a row of cloned boxes.
func _add_city_block_variation() -> void:
	var variations := [
		{ "node": "DistantBuilding1", "scale": Vector3(1.0, 1.0, 1.0), "color": Color(0.22, 0.17, 0.16) },
		{ "node": "DistantBuilding2", "scale": Vector3(1.0, 1.08, 1.0), "color": Color(0.10, 0.19, 0.25) },
		{ "node": "DistantBuilding3", "scale": Vector3(1.08, 0.94, 1.0), "color": Color(0.25, 0.20, 0.16) },
		{ "node": "DistantBuilding4", "scale": Vector3(0.96, 1.12, 1.0), "color": Color(0.12, 0.23, 0.20) },
		{ "node": "DistantBuilding5", "scale": Vector3(1.12, 1.0, 0.94), "color": Color(0.24, 0.14, 0.15) },
		{ "node": "DistantBuilding6", "scale": Vector3(0.92, 1.16, 1.08), "color": Color(0.17, 0.19, 0.27) }
	]
	for item in variations:
		var building := get_node_or_null(item.node) as StaticBody3D
		if building == null:
			continue
		var visual := building.get_node_or_null("Visual") as MeshInstance3D
		if visual:
			visual.scale = item.scale
			var material := visual.material_override as StandardMaterial3D
			if material:
				var unique_material := material.duplicate() as StandardMaterial3D
				unique_material.albedo_color = item.color
				visual.material_override = unique_material

	# A pair of additional warm street lamps extends the visual rhythm without
	# placing a lamp on every corner or crowding the sidewalk.
	_add_street_lamp("StreetLamp_ExtendedA", Vector3(-10.4, 0.0, -28.0), 2.0)
	_add_street_lamp("StreetLamp_ExtendedB", Vector3(10.4, 0.0, -53.0), 1.7)
	_add_parked_car("ParkedCar_ExtendedA", Vector3(-4.5, 0.1, -13.0), Color(0.28, 0.16, 0.12))
	_add_parked_car("ParkedCar_ExtendedB", Vector3(4.5, 0.1, -39.0), Color(0.18, 0.22, 0.25))


func _add_street_lamp(lamp_name: String, at: Vector3, energy: float) -> void:
	var lamp := Node3D.new()
	lamp.name = lamp_name
	lamp.position = at
	add_child(lamp)
	var dark_metal := StandardMaterial3D.new()
	dark_metal.albedo_color = Color(0.075, 0.085, 0.105)
	dark_metal.roughness = 0.88
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.085
	pole_mesh.height = 5.6
	pole.mesh = pole_mesh
	pole.material_override = dark_metal
	pole.position.y = 2.8
	lamp.add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.9, 0.09, 0.09)
	arm.mesh = arm_mesh
	arm.material_override = dark_metal
	arm.position = Vector3(0.38, 5.45, 0.0)
	lamp.add_child(arm)
	var fixture := MeshInstance3D.new()
	var fixture_mesh := BoxMesh.new()
	fixture_mesh.size = Vector3(0.38, 0.12, 0.28)
	fixture.mesh = fixture_mesh
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.72, 0.46)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.52, 0.24)
	glow.emission_energy_multiplier = 1.1
	fixture.material_override = glow
	fixture.position = Vector3(0.72, 5.35, 0.0)
	lamp.add_child(fixture)
	var light := OmniLight3D.new()
	light.position = Vector3(0.72, 5.1, 0.0)
	light.light_color = Color(0.72, 0.80, 1.0)
	light.light_energy = energy
	light.omni_range = 13.0
	light.shadow_enabled = true
	lamp.add_child(light)


func _add_parked_car(car_name: String, at: Vector3, paint_color: Color) -> void:
	var car := StaticBody3D.new()
	car.name = car_name
	car.position = at
	add_child(car)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	paint.metallic = 0.42
	paint.roughness = 0.34
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.07, 0.10)
	glass.metallic = 0.28
	glass.roughness = 0.22
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.018, 0.02, 0.024)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.9, 0.72, 4.1)
	body.mesh = body_mesh
	body.material_override = paint
	body.position.y = 0.72
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.52, 0.72, 2.0)
	cabin.mesh = cabin_mesh
	cabin.material_override = glass
	cabin.position = Vector3(0.0, 1.38, -0.12)
	car.add_child(cabin)
	for x in [-0.98, 0.98]:
		for z in [-1.28, 1.28]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.32
			wheel_mesh.bottom_radius = 0.32
			wheel_mesh.height = 0.2
			wheel.mesh = wheel_mesh
			wheel.material_override = rubber
			wheel.position = Vector3(x, 0.36, z)
			wheel.rotation.z = deg_to_rad(90.0)
			car.add_child(wheel)
	var collision := CollisionShape3D.new()
	var collision_box := BoxShape3D.new()
	collision_box.size = Vector3(2.0, 1.55, 4.35)
	collision.shape = collision_box
	collision.position.y = 0.82
	car.add_child(collision)


# Small lived-in details placed in the setback between the branch buildings.
# They stay close to the walls so the walking route remains clear.
func _populate_building_gaps() -> void:
	# Create an actual walkable service alley in the 11 m gap between
	# BranchCafe (x=10) and BranchResidence (x=29). The entrance opens from
	# the street-facing sidewalk and the passage runs behind the storefronts.
	var alley := Node3D.new()
	alley.name = "CafeResidenceServiceAlley"
	alley.position = Vector3(19.5, 0.0, -8.7)
	add_child(alley)

	var paving := StandardMaterial3D.new()
	paving.albedo_color = Color(0.105, 0.115, 0.13)
	paving.roughness = 0.96
	var concrete := StandardMaterial3D.new()
	concrete.albedo_color = Color(0.19, 0.19, 0.20)
	concrete.roughness = 0.94
	var dark_metal := StandardMaterial3D.new()
	dark_metal.albedo_color = Color(0.045, 0.055, 0.06)
	dark_metal.metallic = 0.25
	dark_metal.roughness = 0.82
	var bin_green := StandardMaterial3D.new()
	bin_green.albedo_color = Color(0.055, 0.12, 0.09)
	bin_green.roughness = 0.9
	var cardboard := StandardMaterial3D.new()
	cardboard.albedo_color = Color(0.31, 0.20, 0.12)
	cardboard.roughness = 1.0
	var bag_black := StandardMaterial3D.new()
	bag_black.albedo_color = Color(0.018, 0.022, 0.026)
	bag_black.roughness = 0.9
	var warm_light := StandardMaterial3D.new()
	warm_light.albedo_color = Color(1.0, 0.58, 0.30)
	warm_light.emission_enabled = true
	warm_light.emission = Color(1.0, 0.34, 0.12)
	warm_light.emission_energy_multiplier = 0.65

	# A distinct alley floor, inset from both building walls.
	var floor := MeshInstance3D.new()
	floor.name = "AlleyPaving"
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(3.2, 0.12, 22.0)
	floor.mesh = floor_mesh
	floor.material_override = paving
	floor.position = Vector3(0.0, -0.08, 11.0)
	alley.add_child(floor)

	var floor_collision := StaticBody3D.new()
	floor_collision.name = "AlleyFloorCollision"
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(3.2, 0.18, 22.0)
	floor_shape.shape = floor_box
	floor_shape.position = Vector3(0.0, -0.08, 11.0)
	floor_collision.add_child(floor_shape)
	alley.add_child(floor_collision)

	# Low service-yard boundary at the rear, with a visible metal gate.
	_add_alley_box(alley, "RearBoundary", Vector3(0, 1.0, 22.0), Vector3(3.2, 2.0, 0.18), concrete)
	_add_alley_box(alley, "RearGate", Vector3(0, 1.05, 20.7), Vector3(2.55, 1.9, 0.08), dark_metal)
	for x in [-1.15, -0.38, 0.38, 1.15]:
		_add_alley_box(alley, "GateBar_%s" % str(x), Vector3(x, 1.05, 20.62), Vector3(0.045, 1.9, 0.12), concrete)

	# Wall-mounted utility details make the passage read as a real service alley.
	_add_alley_box(alley, "CafeServiceDoor", Vector3(-1.48, 1.05, 5.0), Vector3(0.10, 2.1, 0.95), dark_metal)
	_add_alley_box(alley, "ResidenceServiceDoor", Vector3(1.48, 1.05, 13.0), Vector3(0.10, 2.1, 0.95), dark_metal)
	_add_alley_box(alley, "CafeACUnit", Vector3(-1.35, 2.65, 9.0), Vector3(0.42, 0.72, 1.15), concrete)
	_add_alley_box(alley, "ResidenceACUnit", Vector3(1.35, 2.55, 16.0), Vector3(0.42, 0.65, 1.05), concrete)
	_add_alley_box(alley, "DrainChannel", Vector3(0.0, 0.005, 10.5), Vector3(0.10, 0.015, 18.0), dark_metal)

	# Practical clutter is kept against the walls so the central route stays clear.
	_add_alley_bin(alley, "CafeWasteBin", Vector3(-1.05, 0.0, 2.8), bin_green)
	_add_alley_bin(alley, "ResidenceWasteBin", Vector3(1.02, 0.0, 17.2), dark_metal)
	_add_alley_box(alley, "CardboardStack_Large", Vector3(-1.05, 0.32, 7.0), Vector3(0.72, 0.64, 0.66), cardboard)
	_add_alley_box(alley, "CardboardStack_Small", Vector3(-0.92, 0.20, 7.72), Vector3(0.48, 0.40, 0.48), cardboard)
	_add_alley_bag(alley, "TrashBag_01", Vector3(1.03, 0.30, 4.1), bag_black, Vector3(0.42, 0.36, 0.40))
	_add_alley_bag(alley, "TrashBag_02", Vector3(1.05, 0.27, 4.85), bag_black, Vector3(0.34, 0.30, 0.33))
	_add_alley_box(alley, "PlasticDeliveryCrate", Vector3(1.05, 0.24, 11.0), Vector3(0.58, 0.48, 0.54), bin_green)
	_add_alley_box(alley, "WoodenPallet", Vector3(-0.92, 0.09, 15.0), Vector3(0.78, 0.18, 1.05), cardboard)

	# A warm wall sconce and a small overhead utility lamp illuminate the alley.
	var sconce := MeshInstance3D.new()
	sconce.name = "AlleyWallSconce"
	var sconce_mesh := BoxMesh.new()
	sconce_mesh.size = Vector3(0.12, 0.24, 0.32)
	sconce.mesh = sconce_mesh
	sconce.material_override = warm_light
	sconce.position = Vector3(-1.43, 2.7, 1.2)
	alley.add_child(sconce)
	var sconce_light := OmniLight3D.new()
	sconce_light.position = Vector3(-1.1, 2.55, 1.2)
	sconce_light.light_color = Color(1.0, 0.56, 0.32)
	sconce_light.light_energy = 0.85
	sconce_light.omni_range = 5.5
	alley.add_child(sconce_light)

	# Additional shallow side passages between the repeated residential blocks
	# are marked with service doors, bins and wall fixtures, not blocked off.
	_add_secondary_service_gap("ServiceGap_West_North", Vector3(-13.0, 0.0, 53.0), 7.0)
	_add_secondary_service_gap("ServiceGap_East_North", Vector3(13.0, 0.0, 53.0), 7.0)
	_add_secondary_service_gap("ServiceGap_West_South", Vector3(-13.0, 0.0, 35.0), 7.0)
	_add_secondary_service_gap("ServiceGap_East_South", Vector3(13.0, 0.0, 35.0), 7.0)


func _add_alley_box(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var prop := MeshInstance3D.new()
	prop.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	prop.mesh = mesh
	prop.material_override = material
	prop.position = at
	parent.add_child(prop)


func _add_alley_bin(parent: Node3D, node_name: String, at: Vector3, material: Material) -> void:
	var bin := Node3D.new()
	bin.name = node_name
	bin.position = at
	parent.add_child(bin)
	_add_alley_box(bin, "Body", Vector3(0, 0.52, 0), Vector3(0.68, 1.04, 0.68), material)
	_add_alley_box(bin, "Lid", Vector3(0, 1.08, 0), Vector3(0.76, 0.10, 0.76), material)
	_add_alley_box(bin, "Handle", Vector3(0, 1.14, -0.34), Vector3(0.24, 0.045, 0.045), material)


func _add_alley_bag(parent: Node3D, node_name: String, at: Vector3, material: Material, dimensions: Vector3) -> void:
	var bag := MeshInstance3D.new()
	bag.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 14
	mesh.rings = 9
	bag.mesh = mesh
	bag.material_override = material
	bag.position = at
	bag.scale = dimensions * 2.0
	parent.add_child(bag)


func _add_secondary_service_gap(gap_name: String, at: Vector3, gap_length: float) -> void:
	var gap := Node3D.new()
	gap.name = gap_name
	gap.position = at
	add_child(gap)
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.12, 0.13, 0.14)
	ground_mat.roughness = 0.98
	var ground := MeshInstance3D.new()
	ground.name = "ServicePassagePaving"
	var ground_mesh := BoxMesh.new()
	ground_mesh.size = Vector3(2.2, 0.08, gap_length)
	ground.mesh = ground_mesh
	ground.material_override = ground_mat
	ground.position.y = -0.08
	gap.add_child(ground)
	var prop_mat := StandardMaterial3D.new()
	prop_mat.albedo_color = Color(0.055, 0.085, 0.075)
	prop_mat.roughness = 0.9
	var cardboard_mat := StandardMaterial3D.new()
	cardboard_mat.albedo_color = Color(0.29, 0.19, 0.12)
	_add_alley_bin(gap, "ServiceBin", Vector3(-0.72, 0.0, -gap_length * 0.24), prop_mat)
	_add_alley_box(gap, "DeliveryCrate", Vector3(0.72, 0.24, gap_length * 0.18), Vector3(0.52, 0.48, 0.52), cardboard_mat)
	_add_alley_box(gap, "UtilityCabinet", Vector3(-0.72, 0.75, gap_length * 0.34), Vector3(0.48, 1.5, 0.32), prop_mat)


func _add_gap_bin(bin_name: String, at: Vector3, body_material: Material, lid_material: Material) -> void:
	var bin := Node3D.new()
	bin.name = bin_name
	bin.position = at
	add_child(bin)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.72, 0.95, 0.72)
	body.mesh = body_mesh
	body.material_override = body_material
	body.position.y = 0.48
	bin.add_child(body)
	var lid := MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(0.78, 0.10, 0.78)
	lid.mesh = lid_mesh
	lid.material_override = lid_material
	lid.position.y = 1.0
	bin.add_child(lid)


func _add_gap_box(box_name: String, at: Vector3, dimensions: Vector3, material: Material, yaw_degrees: float) -> void:
	var box := MeshInstance3D.new()
	box.name = box_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	box.mesh = mesh
	box.material_override = material
	box.position = at
	box.rotation.y = deg_to_rad(yaw_degrees)
	add_child(box)


func _add_gap_trash_bag(bag_name: String, at: Vector3, material: Material, dimensions: Vector3) -> void:
	var bag := MeshInstance3D.new()
	bag.name = bag_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 8
	bag.mesh = mesh
	bag.material_override = material
	bag.position = at
	bag.scale = dimensions * 2.0
	add_child(bag)
