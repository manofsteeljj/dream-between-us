extends Control

const WALK_SCENE := "res://chapters/walk_home.tscn"
const PROLOGUE_TEXT := "Some dreams show us what we want. Others show us what we refuse to accept."

func _ready() -> void:
	_build_screen()
	_play_prologue()

func _build_screen() -> void:
	var background := ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var title := Label.new()
	title.text = "PROLOGUE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_left = 0
	title.offset_right = 0
	title.offset_top = 70
	title.offset_bottom = 105
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.55, 0.58, 0.66))
	add_child(title)
	var quote := RichTextLabel.new()
	quote.name = "PrologueQuote"
	quote.bbcode_enabled = true
	quote.text = "[center][i]" + PROLOGUE_TEXT + "[/i][/center]"
	quote.fit_content = true
	quote.scroll_active = false
	quote.anchor_left = 0.12
	quote.anchor_right = 0.88
	quote.anchor_top = 0.42
	quote.anchor_bottom = 0.62
	quote.add_theme_font_size_override("normal_font_size", 28)
	quote.add_theme_color_override("default_color", Color(0.92, 0.90, 0.88))
	quote.visible_ratio = 0.0
	add_child(quote)

func _play_prologue() -> void:
	var quote := get_node("PrologueQuote") as RichTextLabel
	await get_tree().create_timer(0.7).timeout
	var reveal := create_tween()
	reveal.tween_property(quote, "visible_ratio", 1.0, 4.8)
	await reveal.finished
	await get_tree().create_timer(2.2).timeout
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 1.1)
	await fade.finished
	get_tree().change_scene_to_file(WALK_SCENE)
