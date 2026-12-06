extends Node3D

const APARTMENT_SCENE := "res://apartment/aparment.tscn"

@onready var entrance: Area3D = $ApartmentEntranceTrigger


func _ready() -> void:
	entrance.body_entered.connect(_on_enter)
	_build_hud()
	_build_opening_phone()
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
	var hint := Label.new()
	hint.text = "WASD TO WALK  •  MOUSE TO LOOK  •  REACH YOUR APARTMENT"
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = 38
	hint.offset_top = -48
	hint.offset_bottom = -20
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.72, 0.73, 0.78))
	layer.add_child(hint)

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
	raise_phone.tween_property(rig, "position", Vector3(0.42, -0.38, -0.92), 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	raise_phone.tween_property(rig, "rotation", Vector3(deg_to_rad(-2.0), 0.0, deg_to_rad(-2.0)), 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await raise_phone.finished

	# Keep the unread messages visible while the street gradually becomes visible.
	await get_tree().create_timer(6.0).timeout
	var lower_phone := create_tween().set_parallel(true)
	lower_phone.tween_property(rig, "position", Vector3(0.42, -0.9, -0.92), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	lower_phone.tween_property(rig, "rotation", Vector3(deg_to_rad(12.0), 0.0, deg_to_rad(8.0)), 1.0)
	await lower_phone.finished
	rig.visible = false
