extends Control
const NEXT_SCENE := "res://chapters/distorted_apartment.tscn"
var cards: Array[Dictionary] = [
	{"tag":"A MEMORY","text":"They once shared everything: their plans, little jokes, late-night conversations, and dreams for the future."},
	{"tag":"A MEMORY","text":"Ordinary evenings became favorite stories. They laughed over little things and imagined the life they would build together."},
	{"tag":"IRIS","text":"I miss the person I used to talk to. Sometimes, I feel like I'm in a relationship with someone who's no longer here."}
]
var index := 0
var tag: Label
var line: RichTextLabel
var memory_cards: Array[Control] = []
func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.012,0.016,0.03)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	tag = Label.new()
	tag.position = Vector2(90,170)
	tag.size = Vector2(1100,35)
	tag.add_theme_font_size_override("font_size",13)
	tag.add_theme_color_override("font_color",Color(0.75,0.63,0.58))
	add_child(tag)
	line = RichTextLabel.new()
	line.bbcode_enabled = true
	line.anchor_left = 0.12
	line.anchor_right = 0.88
	line.anchor_top = 0.36
	line.anchor_bottom = 0.68
	line.fit_content = true
	line.scroll_active = false
	line.add_theme_font_size_override("normal_font_size",26)
	line.add_theme_color_override("default_color",Color(0.92,0.90,0.88))
	add_child(line)
	var hint := Label.new()
	hint.text = "CLICK OR PRESS ENTER TO CONTINUE"
	hint.anchor_left = 0.12
	hint.anchor_right = 0.88
	hint.anchor_top = 0.84
	hint.anchor_bottom = 0.90
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_color_override("font_color",Color(0.58,0.60,0.66))
	add_child(hint)
	_build_memory_snapshots()
	_show_card()
func _build_memory_snapshots() -> void:
	var captions := ["COLLEGE DAYS", "LATE-NIGHT CALLS", "PLANS FOR TOMORROW"]
	var colors := [Color(0.40,0.29,0.25), Color(0.28,0.34,0.43), Color(0.47,0.37,0.29)]
	for i in range(3):
		var card := PanelContainer.new()
		card.position = Vector2(90 + i * 340, 570)
		card.size = Vector2(300, 112)
		var style := StyleBoxFlat.new()
		style.bg_color = colors[i].darkened(0.18)
		style.border_color = colors[i].lightened(0.18)
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		card.add_theme_stylebox_override("panel", style)
		var caption := Label.new()
		caption.text = captions[i]
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		caption.add_theme_font_size_override("font_size", 14)
		caption.add_theme_color_override("font_color", Color(0.94,0.85,0.75))
		card.add_child(caption)
		card.modulate.a = 0.0
		add_child(card)
		memory_cards.append(card)
func _show_card() -> void:
	if index >= cards.size():
		get_tree().change_scene_to_file(NEXT_SCENE)
		return
	var card := cards[index]
	tag.text = str(card["tag"])
	line.text = "[center]" + str(card["text"]) + "[/center]"
	line.visible_ratio = 0.0
	for i in range(memory_cards.size()):
		memory_cards[i].visible = index < 2
		memory_cards[i].modulate.a = 0.0
	modulate.a = 0.0
	var t := create_tween()
	t.tween_property(self,"modulate:a",1.0,0.65)
	t.tween_property(line,"visible_ratio",1.0,2.5)
	if index < 2:
		for i in range(memory_cards.size()):
			t.parallel().tween_property(memory_cards[i], "modulate:a", 0.85, 1.0).set_delay(0.8 + float(i) * 0.35)
func _advance() -> void:
	index += 1
	var t := create_tween()
	t.tween_property(self,"modulate:a",0.0,0.4)
	await t.finished
	_show_card()
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event is InputEventMouseButton and event.pressed:
		_advance()
