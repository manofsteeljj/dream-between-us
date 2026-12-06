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
	# Phone-shaped foreground UI represents the phone Justin is holding up.
	var layer := CanvasLayer.new()
	layer.name = "OpeningPhoneLayer"
	layer.layer = 8
	add_child(layer)

	var phone := Panel.new()
	phone.name = "HeldPhone"
	phone.anchor_left = 1.0
	phone.anchor_right = 1.0
	phone.anchor_top = 1.0
	phone.anchor_bottom = 1.0
	phone.offset_left = -342.0
	phone.offset_top = 520.0
	phone.offset_right = -34.0
	phone.offset_bottom = 982.0
	phone.pivot_offset = Vector2(154.0, 231.0)
	phone.rotation = deg_to_rad(7.0)
	var phone_style := StyleBoxFlat.new()
	phone_style.bg_color = Color(0.025, 0.035, 0.055, 1.0)
	phone_style.border_color = Color(0.30, 0.34, 0.40, 1.0)
	phone_style.set_border_width_all(3)
	phone_style.set_corner_radius_all(30)
	phone.add_theme_stylebox_override("panel", phone_style)
	layer.add_child(phone)

	var grip := Panel.new()
	grip.name = "JustinHandGrip"
	grip.position = Vector2(112, 420)
	grip.size = Vector2(84, 74)
	var grip_style := StyleBoxFlat.new()
	grip_style.bg_color = Color(0.55, 0.34, 0.27, 1.0)
	grip_style.set_corner_radius_all(24)
	grip.add_theme_stylebox_override("panel", grip_style)
	phone.add_child(grip)

	var screen := Panel.new()
	screen.position = Vector2(10, 10)
	screen.size = Vector2(288, 442)
	var screen_style := StyleBoxFlat.new()
	screen_style.bg_color = Color(0.89, 0.91, 0.91, 1.0)
	screen_style.set_corner_radius_all(23)
	screen.add_theme_stylebox_override("panel", screen_style)
	phone.add_child(screen)

	var header := Panel.new()
	header.position = Vector2(0, 0)
	header.size = Vector2(288, 82)
	var header_style := StyleBoxFlat.new()
	header_style.bg_color = Color(0.10, 0.17, 0.23, 1.0)
	header_style.set_corner_radius_all(22)
	header.add_theme_stylebox_override("panel", header_style)
	screen.add_child(header)

	var contact := Label.new()
	contact.text = "‹     Iris"
	contact.position = Vector2(22, 28)
	contact.size = Vector2(230, 30)
	contact.add_theme_font_size_override("font_size", 21)
	contact.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94))
	header.add_child(contact)

	var date_label := Label.new()
	date_label.text = "TODAY"
	date_label.position = Vector2(0, 94)
	date_label.size = Vector2(288, 20)
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	date_label.add_theme_font_size_override("font_size", 10)
	date_label.add_theme_color_override("font_color", Color(0.38, 0.43, 0.46))
	screen.add_child(date_label)

	var first_message := _phone_message(screen, "MessageOne", "Hey, Iris. Are you home?", Vector2(54, 132), Vector2(218, 66))
	var first_status := _phone_status(screen, "DeliveredOne", "Delivered", Vector2(190, 201))
	var second_message := _phone_message(screen, "MessageTwo", "Can we talk when I get there?", Vector2(30, 238), Vector2(242, 76))
	var second_status := _phone_status(screen, "DeliveredTwo", "Delivered", Vector2(190, 316))

	var no_reply := Label.new()
	no_reply.text = "No reply"
	no_reply.position = Vector2(0, 378)
	no_reply.size = Vector2(288, 22)
	no_reply.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	no_reply.add_theme_font_size_override("font_size", 11)
	no_reply.add_theme_color_override("font_color", Color(0.43, 0.48, 0.50))
	screen.add_child(no_reply)

	first_message.modulate.a = 0.0
	first_status.modulate.a = 0.0
	second_message.modulate.a = 0.0
	second_status.modulate.a = 0.0
	no_reply.modulate.a = 0.0
	_animate_opening_phone(phone, first_message, first_status, second_message, second_status, no_reply, layer)


func _animate_opening_phone(phone: Control, first_message: Control, first_status: Control, second_message: Control, second_status: Control, no_reply: Control, layer: CanvasLayer) -> void:
	var lift := create_tween().set_parallel(true)
	lift.tween_property(phone, "offset_top", -482.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lift.tween_property(phone, "offset_bottom", -20.0, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	lift.tween_property(phone, "rotation", deg_to_rad(-2.0), 0.75)
	await lift.finished

	await get_tree().create_timer(0.55).timeout
	await _fade_phone_element(first_message, 0.35)
	await get_tree().create_timer(0.45).timeout
	await _fade_phone_element(first_status, 0.25)
	await get_tree().create_timer(0.75).timeout
	await _fade_phone_element(second_message, 0.35)
	await get_tree().create_timer(0.45).timeout
	await _fade_phone_element(second_status, 0.25)
	await _fade_phone_element(no_reply, 0.3)
	await get_tree().create_timer(3.5).timeout

	var lower := create_tween().set_parallel(true)
	lower.tween_property(phone, "offset_top", 520.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	lower.tween_property(phone, "offset_bottom", 982.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	lower.tween_property(phone, "rotation", deg_to_rad(7.0), 0.65)
	await lower.finished
	layer.queue_free()


func _fade_phone_element(element: Control, duration: float) -> void:
	var fade := create_tween()
	fade.tween_property(element, "modulate:a", 1.0, duration)
	await fade.finished


func _phone_message(parent: Control, node_name: String, message: String, at: Vector2, dimensions: Vector2) -> Panel:
	var bubble := Panel.new()
	bubble.name = node_name
	bubble.position = at
	bubble.size = dimensions
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.18, 0.43, 0.34, 1.0)
	style.set_corner_radius_all(13)
	bubble.add_theme_stylebox_override("panel", style)
	parent.add_child(bubble)
	var text := Label.new()
	text.text = message
	text.position = Vector2(12, 8)
	text.size = dimensions - Vector2(24, 16)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", 14)
	text.add_theme_color_override("font_color", Color(0.97, 0.98, 0.95))
	bubble.add_child(text)
	return bubble


func _phone_status(parent: Control, node_name: String, message: String, at: Vector2) -> Label:
	var status := Label.new()
	status.name = node_name
	status.text = message
	status.position = at
	status.size = Vector2(80, 18)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status.add_theme_font_size_override("font_size", 10)
	status.add_theme_color_override("font_color", Color(0.36, 0.43, 0.43))
	parent.add_child(status)
	return status

