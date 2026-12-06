extends Node3D
## Adds the first stylized-realistic apartment dressing pass.
## All props are built from native Godot meshes so the project needs no external asset packs.

const WOOD_DARK := Color(0.20, 0.12, 0.10)
const WOOD_MID := Color(0.36, 0.22, 0.16)
const WOOD_LIGHT := Color(0.52, 0.35, 0.25)
const FABRIC := Color(0.47, 0.48, 0.52)
const CREAM := Color(0.82, 0.76, 0.66)
const WALL := Color(0.56, 0.51, 0.48)

var story_player: CharacterBody3D
var story_hint: Label
var story_fade: ColorRect
var photo_seen := false
var story_message_until := 0

func _ready() -> void:
	_apply_room_materials()
	_add_environment()
	_build_bed_corner()
	_build_study_corner()
	_build_storage_and_decor()
	_add_warm_lighting()
	_build_dream_door()
	_build_entry_doorway()
	_setup_story_progression()

func _material(color: Color, roughness: float = 0.82, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _box(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3, color: Color, roughness: float = 0.82) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	item.mesh = mesh
	item.material_override = _material(color, roughness)
	item.position = at
	parent.add_child(item)
	return item

func _cylinder(parent: Node3D, node_name: String, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	item.mesh = mesh
	item.material_override = _material(color)
	item.position = at
	parent.add_child(item)
	return item

func _apply_room_materials() -> void:
	var floor := get_node_or_null("Floor") as MeshInstance3D
	if floor:
		floor.material_override = _material(Color(0.29, 0.22, 0.19), 0.92)
	var roof := get_node_or_null("Roof") as MeshInstance3D
	if roof:
		roof.material_override = _material(Color(0.19, 0.20, 0.24), 0.96)
	for wall_name in ["Wall1", "Wall2", "Wall3", "Wall4", "Wall5", "Wall6", "Wall7", "Wall8"]:
		var wall := get_node_or_null(wall_name) as MeshInstance3D
		if wall:
			wall.material_override = _material(WALL, 0.95)

func _add_environment() -> void:
	var world := WorldEnvironment.new()
	world.name = "ApartmentEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.035, 0.065)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.59, 0.58)
	environment.ambient_light_energy = 0.85
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.0
	environment.glow_enabled = true
	environment.glow_intensity = 0.55
	environment.glow_strength = 0.8
	environment.glow_bloom = 0.08
	world.environment = environment
	add_child(world)

func _build_bed_corner() -> void:
	var bed := Node3D.new()
	bed.name = "BedAndBedding"
	bed.position = Vector3(-5.5, 0.0, -5.5)
	add_child(bed)
	_box(bed, "BedFrame", Vector3(0, 0.34, 0), Vector3(3.0, 0.48, 4.0), WOOD_DARK)
	_box(bed, "Mattress", Vector3(0, 0.68, 0), Vector3(2.92, 0.28, 3.88), CREAM)
	_box(bed, "Headboard", Vector3(0, 1.05, -1.92), Vector3(3.05, 1.35, 0.18), WOOD_MID)
	_box(bed, "FoldedBlanket", Vector3(0, 0.86, 1.0), Vector3(2.94, 0.12, 1.55), Color(0.28, 0.36, 0.43))
	_box(bed, "PillowLeft", Vector3(-0.78, 0.91, -1.25), Vector3(1.05, 0.20, 0.72), Color(0.91, 0.87, 0.79))
	_box(bed, "PillowRight", Vector3(0.78, 0.91, -1.25), Vector3(1.05, 0.20, 0.72), Color(0.91, 0.87, 0.79))
	for x in [-1.25, 1.25]:
		for z in [-1.65, 1.65]:
			_box(bed, "BedLeg", Vector3(x, 0.12, z), Vector3(0.18, 0.30, 0.18), WOOD_DARK)

	var rug := _box(self, "SoftBedroomRug", Vector3(-5.5, 0.015, -2.4), Vector3(4.5, 0.035, 3.0), Color(0.36, 0.32, 0.34))
	rug.material_override = _material(Color(0.36, 0.32, 0.34), 1.0)

	var nightstand := Node3D.new()
	nightstand.name = "Nightstand"
	nightstand.position = Vector3(-7.55, 0.0, -5.5)
	add_child(nightstand)
	_box(nightstand, "Cabinet", Vector3(0, 0.55, 0), Vector3(1.0, 1.1, 0.9), WOOD_MID)
	_box(nightstand, "DrawerFront", Vector3(0, 0.72, 0.47), Vector3(0.82, 0.28, 0.035), WOOD_LIGHT)
	_box(nightstand, "DrawerHandle", Vector3(0, 0.72, 0.51), Vector3(0.18, 0.045, 0.045), Color(0.67, 0.54, 0.34), 0.35)
	_cylinder(nightstand, "LampBase", Vector3(0, 1.18, 0), 0.18, 0.08, WOOD_DARK)
	_cylinder(nightstand, "LampStem", Vector3(0, 1.43, 0), 0.035, 0.48, Color(0.22, 0.20, 0.19))
	_box(nightstand, "LampShade", Vector3(0, 1.72, 0), Vector3(0.42, 0.32, 0.42), Color(0.88, 0.70, 0.48))

func _build_study_corner() -> void:
	var desk := Node3D.new()
	desk.name = "StudyDesk"
	desk.position = Vector3(4.4, 0.0, -6.0)
	add_child(desk)
	_box(desk, "Desktop", Vector3(0, 1.15, 0), Vector3(3.6, 0.16, 1.45), WOOD_LIGHT)
	for x in [-1.55, 1.55]:
		for z in [-0.55, 0.55]:
			_box(desk, "DeskLeg", Vector3(x, 0.55, z), Vector3(0.13, 1.1, 0.13), WOOD_DARK)
	_box(desk, "MonitorBody", Vector3(0, 1.95, -0.42), Vector3(1.45, 0.88, 0.10), Color(0.055, 0.065, 0.08), 0.35)
	_box(desk, "MonitorScreen", Vector3(0, 1.96, -0.355), Vector3(1.30, 0.72, 0.018), Color(0.12, 0.17, 0.23), 0.25)
	_box(desk, "MonitorStand", Vector3(0, 1.55, -0.42), Vector3(0.12, 0.45, 0.12), Color(0.12, 0.13, 0.15), 0.35)
	_box(desk, "Keyboard", Vector3(0, 1.26, 0.34), Vector3(1.0, 0.045, 0.34), Color(0.12, 0.13, 0.15), 0.5)
	_box(desk, "Notebook", Vector3(-1.12, 1.26, 0.22), Vector3(0.55, 0.045, 0.72), Color(0.68, 0.48, 0.34))
	_box(desk, "NotebookPages", Vector3(-1.12, 1.287, 0.22), Vector3(0.51, 0.012, 0.68), CREAM)
	_box(desk, "DeskDrawer", Vector3(0.9, 0.88, 0.0), Vector3(0.95, 0.32, 1.15), WOOD_MID)

	var chair := Node3D.new()
	chair.name = "DeskChair"
	chair.position = Vector3(4.4, 0.0, -3.8)
	add_child(chair)
	_box(chair, "Seat", Vector3(0, 0.72, 0), Vector3(1.05, 0.18, 1.0), Color(0.19, 0.21, 0.25))
	_box(chair, "Backrest", Vector3(0, 1.35, -0.42), Vector3(1.05, 1.15, 0.18), Color(0.19, 0.21, 0.25))
	_cylinder(chair, "ChairStem", Vector3(0, 0.34, 0), 0.09, 0.58, Color(0.16, 0.17, 0.18))
	for angle in [0.0, 1.256, 2.512, 3.768, 5.024]:
		var leg := _box(chair, "ChairBaseLeg", Vector3(cos(angle) * 0.38, 0.08, sin(angle) * 0.38), Vector3(0.62, 0.08, 0.10), Color(0.16, 0.17, 0.18))
		leg.rotation.y = -angle

func _build_storage_and_decor() -> void:
	var wardrobe := Node3D.new()
	wardrobe.name = "Wardrobe"
	wardrobe.position = Vector3(8.0, 0.0, -5.8)
	add_child(wardrobe)
	_box(wardrobe, "WardrobeBody", Vector3(0, 1.45, 0), Vector3(2.0, 2.9, 1.0), WOOD_DARK)
	_box(wardrobe, "LeftDoor", Vector3(-0.49, 1.45, 0.53), Vector3(0.94, 2.72, 0.06), WOOD_MID)
	_box(wardrobe, "RightDoor", Vector3(0.49, 1.45, 0.53), Vector3(0.94, 2.72, 0.06), WOOD_MID)
	_box(wardrobe, "LeftHandle", Vector3(-0.08, 1.45, 0.59), Vector3(0.045, 0.32, 0.045), Color(0.72, 0.59, 0.38), 0.35)
	_box(wardrobe, "RightHandle", Vector3(0.08, 1.45, 0.59), Vector3(0.045, 0.32, 0.045), Color(0.72, 0.59, 0.38), 0.35)

	var shelf := Node3D.new()
	shelf.name = "MemoryBookshelf"
	shelf.position = Vector3(-9.0, 0.0, -1.0)
	add_child(shelf)
	_box(shelf, "ShelfBack", Vector3(0, 1.3, 0), Vector3(1.8, 2.6, 0.12), WOOD_DARK)
	_box(shelf, "ShelfLeft", Vector3(-0.84, 1.3, 0.28), Vector3(0.12, 2.6, 0.65), WOOD_MID)
	_box(shelf, "ShelfRight", Vector3(0.84, 1.3, 0.28), Vector3(0.12, 2.6, 0.65), WOOD_MID)
	for y in [0.35, 1.15, 1.95, 2.65]:
		_box(shelf, "ShelfBoard", Vector3(0, y, 0.28), Vector3(1.8, 0.10, 0.65), WOOD_LIGHT)
	for i in range(7):
		var book_color: Color = [Color(0.42, 0.25, 0.22), Color(0.25, 0.34, 0.39), Color(0.62, 0.48, 0.31)][i % 3]
		var book := _box(shelf, "Book_%02d" % i, Vector3(-0.62 + float(i) * 0.19, 0.78, 0.25), Vector3(0.14, 0.65 + float(i % 3) * 0.08, 0.38), book_color)
		book.rotation.z = deg_to_rad(-4.0 if i % 2 == 0 else 3.0)

	# A framed keepsake photo on the wall-facing side of the desk.
	_box(self, "MemoryPhotoFrame", Vector3(4.4, 2.55, -7.0), Vector3(1.25, 0.9, 0.10), WOOD_DARK)
	_box(self, "MemoryPhotoMat", Vector3(4.4, 2.55, -6.94), Vector3(1.08, 0.73, 0.025), CREAM)
	_box(self, "MemoryPhotoImage", Vector3(4.4, 2.55, -6.92), Vector3(0.92, 0.57, 0.02), Color(0.31, 0.39, 0.43))
	var photo_tear := _box(self, "PhotographTear", Vector3(4.4, 2.55, -6.935), Vector3(0.78, 0.018, 0.018), Color(0.91, 0.87, 0.79), 0.9)
	photo_tear.rotation.z = deg_to_rad(5.0)

	# Small plant to soften the desk corner.
	_cylinder(self, "PlantPot", Vector3(6.0, 1.34, -6.0), 0.22, 0.34, Color(0.48, 0.28, 0.22))
	for i in range(5):
		var leaf := _box(self, "PlantLeaf_%d" % i, Vector3(6.0 + cos(float(i) * 1.256) * 0.16, 1.72, -6.0 + sin(float(i) * 1.256) * 0.16), Vector3(0.12, 0.55, 0.10), Color(0.20, 0.34, 0.25))
		leaf.rotation.z = deg_to_rad(-25.0 + float(i) * 12.0)

func _add_warm_lighting() -> void:
	var key_light := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if key_light:
		key_light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
		key_light.light_energy = 0.42
		key_light.light_color = Color(0.72, 0.78, 1.0)
		key_light.shadow_enabled = true
		key_light.directional_shadow_max_distance = 28.0

	var ceiling_fill := OmniLight3D.new()
	ceiling_fill.name = "CeilingSoftFill"
	ceiling_fill.position = Vector3(0.0, 3.25, 0.0)
	ceiling_fill.light_color = Color(0.70, 0.78, 1.0)
	ceiling_fill.light_energy = 0.8
	ceiling_fill.omni_range = 12.0
	add_child(ceiling_fill)

	var bedside := OmniLight3D.new()
	bedside.name = "BedsideWarmLight"
	bedside.position = Vector3(-7.55, 2.0, -5.5)
	bedside.light_color = Color(1.0, 0.63, 0.36)
	bedside.light_energy = 1.6
	bedside.omni_range = 6.0
	add_child(bedside)

	var desk_light := OmniLight3D.new()
	desk_light.name = "DeskWarmLight"
	desk_light.position = Vector3(4.4, 2.35, -5.8)
	desk_light.light_color = Color(1.0, 0.76, 0.52)
	desk_light.light_energy = 1.25
	desk_light.omni_range = 5.5
	add_child(desk_light)

func _build_dream_door() -> void:
	var trigger := get_node_or_null("Dreamdoor") as Area3D
	if trigger == null:
		trigger = Area3D.new()
		trigger.name = "Dreamdoor"
		add_child(trigger)
	trigger.position = Vector3(0.0, 0.0, -8.95)
	trigger.monitoring = true
	var trigger_shape := CollisionShape3D.new()
	trigger_shape.name = "ProximityShape"
	var area_box := BoxShape3D.new()
	area_box.size = Vector3(3.4, 3.8, 2.6)
	trigger_shape.shape = area_box
	trigger.add_child(trigger_shape)

	var frame_material := _material(Color(0.16, 0.19, 0.27), 0.35, 0.55)
	var glow_material := StandardMaterial3D.new()
	glow_material.albedo_color = Color(0.18, 0.65, 1.0)
	glow_material.emission_enabled = true
	glow_material.emission = Color(0.12, 0.62, 1.0)
	glow_material.emission_energy_multiplier = 2.2
	var door_material := _material(Color(0.045, 0.075, 0.13), 0.28, 0.25)

	_box(trigger, "FrameLeft", Vector3(-1.28, 1.8, -0.22), Vector3(0.22, 3.65, 0.32), frame_material.albedo_color, 0.35)
	_box(trigger, "FrameRight", Vector3(1.28, 1.8, -0.22), Vector3(0.22, 3.65, 0.32), frame_material.albedo_color, 0.35)
	_box(trigger, "FrameTop", Vector3(0, 3.58, -0.22), Vector3(2.78, 0.22, 0.32), frame_material.albedo_color, 0.35)
	var portal := MeshInstance3D.new()
	portal.name = "PortalGlow"
	var portal_mesh := QuadMesh.new()
	portal_mesh.size = Vector2(2.35, 3.35)
	portal.mesh = portal_mesh
	portal.material_override = glow_material
	portal.position = Vector3(0, 1.8, -0.05)
	trigger.add_child(portal)

	var hinge := Node3D.new()
	hinge.name = "DoorHinge"
	hinge.position = Vector3(-1.15, 0.0, 0.0)
	trigger.add_child(hinge)
	_box(hinge, "DoorPanel", Vector3(1.15, 1.75, 0.0), Vector3(2.3, 3.5, 0.16), door_material.albedo_color, 0.28)
	_box(hinge, "DoorInset", Vector3(1.15, 1.75, 0.095), Vector3(1.95, 3.12, 0.025), Color(0.08, 0.14, 0.23), 0.3)
	_box(hinge, "DoorHandle", Vector3(2.02, 1.65, 0.16), Vector3(0.06, 0.28, 0.08), Color(0.75, 0.66, 0.42), 0.25)
	var door_body := StaticBody3D.new()
	door_body.name = "DoorPhysics"
	hinge.add_child(door_body)
	var door_collision := CollisionShape3D.new()
	var door_shape := BoxShape3D.new()
	door_shape.size = Vector3(2.3, 3.5, 0.16)
	door_collision.shape = door_shape
	door_collision.position = Vector3(1.15, 1.75, 0.0)
	door_body.add_child(door_collision)

	var portal_light := OmniLight3D.new()
	portal_light.name = "PortalLight"
	portal_light.position = Vector3(0, 1.8, 0.25)
	portal_light.light_color = Color(0.18, 0.62, 1.0)
	portal_light.light_energy = 0.0
	portal_light.omni_range = 7.0
	trigger.add_child(portal_light)

	var animation := AnimationPlayer.new()
	animation.name = "DoorAnimation"
	trigger.add_child(animation)
	trigger.set_meta("door_hinge_path", NodePath("DoorHinge"))
	trigger.set_meta("portal_light_path", NodePath("PortalLight"))
	trigger.set_meta("portal_path", NodePath("PortalGlow"))
	trigger.body_entered.connect(_on_dream_door_near.bind(trigger))
	trigger.set_meta("opening", false)

func _on_dream_door_near(body: Node3D, trigger: Area3D) -> void:
	if not body.is_in_group("player") and body.name != "Justin":
		return
	if trigger.get_meta("opening", false):
		return
	trigger.set_meta("opening", true)
	var hinge := trigger.get_node("DoorHinge") as Node3D
	var portal_light := trigger.get_node("PortalLight") as OmniLight3D
	var portal := trigger.get_node("PortalGlow") as MeshInstance3D
	var glow := portal.material_override as StandardMaterial3D
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(portal_light, "light_energy", 3.0, 0.55)
	tween.tween_property(glow, "emission_energy_multiplier", 5.0, 0.55)
	tween.tween_property(portal, "scale", Vector3(1.08, 1.08, 1.0), 0.55)
	tween.chain().tween_property(hinge, "rotation:y", deg_to_rad(-100.0), 0.9)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file("res://chapters/world.tscn")
	).set_delay(1.65)


func _build_entry_doorway() -> void:
	_box(self, "EntryFrameLeft", Vector3(-1.82, 1.55, 9.55), Vector3(0.18, 3.1, 0.28), WOOD_DARK)
	_box(self, "EntryFrameRight", Vector3(1.82, 1.55, 9.55), Vector3(0.18, 3.1, 0.28), WOOD_DARK)
	_box(self, "EntryFrameTop", Vector3(0.0, 3.08, 9.55), Vector3(3.8, 0.18, 0.28), WOOD_DARK)
	var open_door := Node3D.new()
	open_door.name = "ApartmentEntryDoor"
	open_door.position = Vector3(-1.72, 0.0, 9.55)
	add_child(open_door)
	_box(open_door, "DoorPanel", Vector3(0.86, 1.5, 0.0), Vector3(1.72, 3.0, 0.12), WOOD_MID)
	open_door.rotation.y = deg_to_rad(-62.0)

func _setup_story_progression() -> void:
	story_player = get_node_or_null("Justin") as CharacterBody3D
	if story_player:
		story_player.position = Vector3(0.0, 0.05, 7.0)
	var layer := CanvasLayer.new()
	layer.name = "StoryInteractionUI"
	add_child(layer)
	story_hint = Label.new()
	story_hint.anchor_left = 0.12
	story_hint.anchor_right = 0.88
	story_hint.anchor_top = 0.82
	story_hint.anchor_bottom = 0.94
	story_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	story_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_hint.add_theme_font_size_override("font_size", 19)
	story_hint.add_theme_color_override("font_color", Color(0.93, 0.88, 0.82))
	layer.add_child(story_hint)
	story_fade = ColorRect.new()
	story_fade.color = Color.BLACK
	story_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	story_fade.modulate.a = 0.0
	story_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(story_fade)

func _process(_delta: float) -> void:
	if story_player == null or not is_instance_valid(story_player) or story_hint == null:
		return
	if Time.get_ticks_msec() < story_message_until:
		return
	var player_xz := Vector2(story_player.global_position.x, story_player.global_position.z)
	var photo_distance := player_xz.distance_to(Vector2(4.4, -5.8))
	var bed_distance := player_xz.distance_to(Vector2(-5.5, -5.5))
	if not photo_seen and photo_distance < 3.2:
		story_hint.text = "PRESS E TO INSPECT THE PHOTOGRAPH"
	elif photo_seen and bed_distance < 3.2:
		story_hint.text = "PRESS E TO LIE DOWN AND SLEEP"
	else:
		story_hint.text = "Explore your apartment"

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E):
		return
	if story_player == null or story_hint == null:
		return
	var player_xz := Vector2(story_player.global_position.x, story_player.global_position.z)
	if not photo_seen and player_xz.distance_to(Vector2(4.4, -5.8)) < 3.2:
		photo_seen = true
		_show_story_message("The photograph has a small tear across the middle. Sam once asked Justin to repair it. He remembers promising he would — but he never did.", 7.0)
	elif photo_seen and player_xz.distance_to(Vector2(-5.5, -5.5)) < 3.2:
		_show_story_message("Exhausted, Justin finally closes his eyes...", 3.0)
		await get_tree().create_timer(1.0).timeout
		var camera_pivot := story_player.get_node_or_null("CameraPivot") as Node3D
		if camera_pivot:
			var look_down := create_tween()
			look_down.tween_property(camera_pivot, "rotation:x", deg_to_rad(-68.0), 1.2)
			await look_down.finished
		var fade_out := create_tween()
		fade_out.tween_property(story_fade, "modulate:a", 1.0, 1.4)
		await fade_out.finished
		get_tree().change_scene_to_file("res://chapters/memory_sequence.tscn")

func _show_story_message(message: String, duration: float) -> void:
	story_hint.text = message
	story_message_until = Time.get_ticks_msec() + int(duration * 1000.0)
