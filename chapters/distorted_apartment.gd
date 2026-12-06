extends Node3D

@onready var door_hinge: Node3D = $WhisperDoorHinge
var whisper_label: Label

func _ready() -> void:
	_build_ui()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_play_whisper()

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var heading := Label.new()
	heading.text = "SOMEWHERE FAMILIAR"
	heading.position = Vector2(42, 32)
	heading.add_theme_font_size_override("font_size", 12)
	heading.add_theme_color_override("font_color", Color(0.58, 0.63, 0.85))
	layer.add_child(heading)
	whisper_label = Label.new()
	whisper_label.anchor_left = 0.12
	whisper_label.anchor_right = 0.88
	whisper_label.anchor_top = 0.68
	whisper_label.anchor_bottom = 0.84
	whisper_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	whisper_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	whisper_label.add_theme_font_size_override("font_size", 22)
	whisper_label.add_theme_color_override("font_color", Color(0.86, 0.85, 0.92))
	layer.add_child(whisper_label)
	var hint := Label.new()
	hint.text = "WASD TO MOVE  •  MOUSE TO LOOK"
	hint.anchor_left = 0.12
	hint.anchor_right = 0.88
	hint.anchor_top = 0.92
	hint.anchor_bottom = 0.98
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.52, 0.54, 0.64))
	layer.add_child(hint)

func _play_whisper() -> void:
	await get_tree().create_timer(2.0).timeout
	whisper_label.text = "A whisper comes from behind the apartment door:"
	var fade := create_tween()
	whisper_label.modulate.a = 0.0
	fade.tween_property(whisper_label, "modulate:a", 1.0, 1.2)
	await fade.finished
	await get_tree().create_timer(1.0).timeout
	whisper_label.text = "You wanted things to be different. So why don't you change them?"
	await get_tree().create_timer(3.0).timeout
	var open_tween := create_tween()
	open_tween.tween_property(door_hinge, "rotation:y", deg_to_rad(-105.0), 1.8)
	await open_tween.finished
	whisper_label.text = ""
