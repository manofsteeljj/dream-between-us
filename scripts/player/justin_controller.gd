extends CharacterBody2D

@export var move_speed: float = 190.0

@onready var body_art: Polygon2D = $Body

func _physics_process(_delta: float) -> void:
	var horizontal := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var vertical := Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	# Support WASD as well as the built-in arrow-key actions.
	if Input.is_key_pressed(KEY_D):
		horizontal += 1.0
	if Input.is_key_pressed(KEY_A):
		horizontal -= 1.0
	if Input.is_key_pressed(KEY_S):
		vertical += 1.0
	if Input.is_key_pressed(KEY_W):
		vertical -= 1.0

	var direction := Vector2(horizontal, vertical).normalized()
	velocity = direction * move_speed
	move_and_slide()

	if direction.x != 0.0:
		body_art.scale.x = signf(direction.x)
