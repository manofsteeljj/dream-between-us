extends Node2D

@onready var interaction_area: Area2D = $Justin/InteractionArea
@onready var prompt: Label = $HUD/Prompt
@onready var dialogue: Label = $HUD/Dialogue

var nearby_interactable: Area2D = null

func _ready() -> void:
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)
	prompt.visible = false
	dialogue.visible = false

func _draw() -> void:
	# A temporary, hand-drawn apartment environment. Replace these shapes
	# with final pixel-art backgrounds as the prototype develops.
	draw_rect(Rect2(0, 0, 1800, 1100), Color(0.075, 0.09, 0.14))
	draw_rect(Rect2(0, 0, 1800, 250), Color(0.13, 0.15, 0.21))
	draw_rect(Rect2(0, 250, 1800, 850), Color(0.34, 0.27, 0.25))

	# Window and rainy night outside.
	draw_rect(Rect2(180, 55, 360, 145), Color(0.035, 0.065, 0.12))
	draw_rect(Rect2(190, 65, 340, 125), Color(0.07, 0.12, 0.2))
	draw_line(Vector2(360, 65), Vector2(360, 190), Color(0.48, 0.53, 0.62), 5.0)
	draw_line(Vector2(190, 127), Vector2(530, 127), Color(0.48, 0.53, 0.62), 5.0)
	for i in range(12):
		var x := 205.0 + float(i) * 27.0
		draw_line(Vector2(x, 72), Vector2(x - 18.0, 112), Color(0.3, 0.43, 0.58, 0.65), 2.0)

	# Floorboards.
	for y in range(280, 1100, 65):
		draw_line(Vector2(0, y), Vector2(1800, y), Color(0.22, 0.17, 0.17, 0.55), 2.0)
	for x in range(0, 1800, 180):
		draw_line(Vector2(x, 250), Vector2(x, 1100), Color(0.22, 0.17, 0.17, 0.35), 1.0)

	# Rug.
	draw_rect(Rect2(420, 520, 680, 330), Color(0.19, 0.2, 0.25))
	draw_rect(Rect2(438, 538, 644, 294), Color(0.28, 0.24, 0.27), false, 4.0)

	# Sofa.
	draw_rect(Rect2(680, 300, 430, 150), Color(0.18, 0.22, 0.29))
	draw_rect(Rect2(700, 315, 390, 112), Color(0.28, 0.32, 0.39))
	draw_rect(Rect2(665, 420, 460, 38), Color(0.13, 0.16, 0.22))

	# Side table and lamp.
	draw_rect(Rect2(1220, 505, 145, 22), Color(0.19, 0.13, 0.12))
	draw_rect(Rect2(1234, 527, 16, 90), Color(0.16, 0.12, 0.12))
	draw_rect(Rect2(1335, 527, 16, 90), Color(0.16, 0.12, 0.12))
	draw_circle(Vector2(1292, 465), 25.0, Color(0.83, 0.69, 0.47))
	draw_rect(Rect2(1270, 465, 44, 42), Color(0.83, 0.69, 0.47))

	# A subtle light pool around the memory frame.
	draw_circle(Vector2(1450, 380), 105.0, Color(0.75, 0.58, 0.35, 0.08))
	draw_rect(Rect2(1405, 320, 90, 112), Color(0.48, 0.34, 0.24))
	draw_rect(Rect2(1415, 330, 70, 92), Color(0.82, 0.73, 0.59))
	draw_rect(Rect2(1423, 338, 54, 76), Color(0.22, 0.3, 0.38))
	draw_circle(Vector2(1450, 363), 13.0, Color(0.88, 0.72, 0.58))
	draw_line(Vector2(1435, 395), Vector2(1465, 395), Color(0.88, 0.72, 0.58), 7.0)

func _on_area_entered(area: Area2D) -> void:
	nearby_interactable = area
	prompt.text = "E  Inspect the old photograph"
	prompt.visible = true

func _on_area_exited(area: Area2D) -> void:
	if nearby_interactable == area:
		nearby_interactable = null
		prompt.visible = false
		dialogue.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if nearby_interactable != null:
			dialogue.visible = not dialogue.visible
			if dialogue.visible:
				dialogue.text = "Justin finds an old photograph of himself and Sam.\nFor a moment, he remembers how happy they used to be.\n\nPress E again to close."
			else:
				dialogue.text = ""
			get_viewport().set_input_as_handled()
