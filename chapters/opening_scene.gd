extends Control

const DIALOGUE_PATH := "res://dialogue/opening.dialogue"
const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const APARTMENT_SCENE := "res://apartment/aparment.tscn"

var dialogue_started := false
var fallback_lines: Array[Dictionary] = [
	{"speaker":"NARRATOR", "text":"There was a time when Justin and Sam could talk until sunrise."},
	{"speaker":"NARRATOR", "text":"Late-night calls. College memories. Plans for a future they thought they would share."},
	{"speaker":"NARRATOR", "text":"Photos, little gifts, and inside jokes made ordinary days feel unforgettable."},
	{"speaker":"NARRATOR", "text":"But memories can become quieter when the people in them begin to drift apart."},
	{"speaker":"NARRATOR", "text":"Conversations grew shorter. Messages stayed unread. Small misunderstandings became arguments."},
	{"speaker":"NARRATOR", "text":"Neither of them knew how to find their way back."},
	{"speaker":"NARRATOR", "text":"Then came a rainy evening, and their worst fight yet."},
	{"speaker":"SAM", "text":"Maybe we're holding on to something that's already gone."},
	{"speaker":"NARRATOR", "text":"Justin had no answer. He watched Sam walk away, and for the first time, he believed their relationship might really end."},
	{"speaker":"NARRATOR", "text":"That night, Justin lay awake for a long time. Eventually, exhaustion pulled him into sleep."}
]
var line_index := 0
var speaker_label: Label
var dialogue_label: Label
var continue_button: Button

func _ready() -> void:
	_build_cinematic_ui()
	_start_dialogue()

func _build_cinematic_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.025, 0.035, 0.06, 1.0)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var atmosphere := ColorRect.new()
	atmosphere.color = Color(0.17, 0.12, 0.19, 0.22)
	atmosphere.set_anchors_preset(Control.PRESET_CENTER)
	atmosphere.position = Vector2(-500, -300)
	atmosphere.size = Vector2(1000, 600)
	backdrop.add_child(atmosphere)

	var chapter := Label.new()
	chapter.text = "PROLOGUE"
	chapter.position = Vector2(70, 48)
	chapter.add_theme_font_size_override("font_size", 12)
	chapter.add_theme_color_override("font_color", Color(0.78, 0.64, 0.62))
	add_child(chapter)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 70
	panel.offset_right = -70
	panel.offset_top = -245
	panel.offset_bottom = -55
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.045, 0.07, 0.94)
	panel_style.border_color = Color(0.38, 0.29, 0.34, 0.9)
	panel_style.border_width_top = 2
	panel_style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	panel.add_child(content)

	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 13)
	speaker_label.add_theme_color_override("font_color", Color(0.88, 0.62, 0.57))
	content.add_child(speaker_label)

	dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.custom_minimum_size.y = 90
	dialogue_label.add_theme_font_size_override("font_size", 20)
	dialogue_label.add_theme_color_override("font_color", Color(0.94, 0.91, 0.89))
	content.add_child(dialogue_label)

	continue_button = Button.new()
	continue_button.text = "CONTINUE  →"
	continue_button.custom_minimum_size = Vector2(170, 42)
	continue_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	continue_button.pressed.connect(_show_next_line)
	content.add_child(continue_button)

func _start_dialogue() -> void:
	# Nathan Hoad's Dialogue Manager exposes an autoload named DialogueManager.
	# If the addon is installed and enabled, it owns the dialogue presentation.
	var manager := get_node_or_null("/root/DialogueManager")
	if manager != null and ResourceLoader.exists(DIALOGUE_PATH):
		var resource := load(DIALOGUE_PATH)
		if manager.has_method("show_dialogue_balloon"):
			dialogue_started = true
			visible = false
			if manager.has_signal("dialogue_ended"):
				manager.connect("dialogue_ended", _on_dialogue_ended, CONNECT_ONE_SHOT)
			manager.call("show_dialogue_balloon", resource, "start")
			return
	_show_next_line()

func _show_next_line() -> void:
	if line_index >= fallback_lines.size():
		_finish_opening()
		return
	var line: Dictionary = fallback_lines[line_index]
	speaker_label.text = str(line["speaker"])
	dialogue_label.text = str(line["text"])
	line_index += 1
	continue_button.text = "WAKE UP  →" if line_index == fallback_lines.size() else "CONTINUE  →"

func _on_dialogue_ended(_resource: Resource = null) -> void:
	_finish_opening()

func _finish_opening() -> void:
	# The story opening ends with Justin falling asleep; record that the
	# opening has been completed, then hand off to the apartment scene.
	var save_file := FileAccess.open("user://savegame.save", FileAccess.WRITE)
	if save_file:
		save_file.store_line("opening_complete=true")
	get_tree().change_scene_to_file(APARTMENT_SCENE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file(MENU_SCENE)
	elif not dialogue_started and (event.is_action_pressed("ui_accept") or event is InputEventMouseButton and event.pressed):
		_show_next_line()
