extends Control

const OPENING_SCENE := "res://chapters/opening_scene.tscn"
const SAVE_PATH := "user://savegame.save"

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color(0.035, 0.045, 0.075, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var glow := ColorRect.new()
	glow.color = Color(0.19, 0.15, 0.22, 0.28)
	glow.set_anchors_preset(Control.PRESET_CENTER)
	glow.position = Vector2(-420, -260)
	glow.size = Vector2(840, 520)
	background.add_child(glow)

	var layout := VBoxContainer.new()
	layout.set_anchors_preset(Control.PRESET_CENTER)
	layout.position = Vector2(-230, -210)
	layout.size = Vector2(460, 420)
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 18)
	add_child(layout)

	var eyebrow := Label.new()
	eyebrow.text = "A STORY ABOUT LOVE, MEMORY, AND THE SPACE BETWEEN"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 11)
	eyebrow.add_theme_color_override("font_color", Color(0.72, 0.68, 0.72))
	layout.add_child(eyebrow)

	var title := Label.new()
	title.text = "DREAMS\nBETWEEN US"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0.94, 0.88, 0.84))
	layout.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Some memories never let go."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.72, 0.68, 0.72))
	layout.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 22
	layout.add_child(spacer)

	_add_menu_button(layout, "NEW GAME", _start_new_game)
	var continue_button := _add_menu_button(layout, "CONTINUE", _continue_game)
	continue_button.disabled = not FileAccess.file_exists(SAVE_PATH)
	_add_menu_button(layout, "QUIT", _quit_game)

	var footer := Label.new()
	footer.text = "WASD / ARROW KEYS  •  ENTER TO SELECT"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 10)
	footer.add_theme_color_override("font_color", Color(0.48, 0.48, 0.55))
	footer.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	footer.position.y = -34
	footer.size.y = 20
	add_child(footer)

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(280, 48)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color(0.93, 0.88, 0.85))
	button.add_theme_color_override("font_hover_color", Color(1.0, 0.78, 0.65))
	button.add_theme_stylebox_override("normal", _button_style(Color(0.12, 0.13, 0.18, 0.8), Color(0.35, 0.32, 0.38)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.22, 0.17, 0.20, 0.95), Color(0.78, 0.55, 0.48)))
	button.add_theme_stylebox_override("disabled", _button_style(Color(0.08, 0.09, 0.12, 0.55), Color(0.2, 0.2, 0.24)))
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _button_style(fill: Color, border_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	return style

func _start_new_game() -> void:
	get_tree().change_scene_to_file(OPENING_SCENE)

func _continue_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		get_tree().change_scene_to_file("res://apartment/aparment.tscn")

func _quit_game() -> void:
	get_tree().quit()
