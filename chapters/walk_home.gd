extends Node3D

const APARTMENT_SCENE := "res://apartment/aparment.tscn"

@onready var entrance: Area3D = $ApartmentEntranceTrigger

func _ready() -> void:
	entrance.body_entered.connect(_on_enter)
	_build_hud()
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
