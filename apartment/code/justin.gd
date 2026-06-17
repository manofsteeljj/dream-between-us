extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 6.0

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta):

	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir = Vector2.ZERO

	input_dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	var direction = Vector3(input_dir.x, 0, input_dir.y)

	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED

	move_and_slide()


func _on_dreamdoor_body_entered(body: Node3D) -> void:
	if body.name == "Justin":
		get_tree().change_scene_to_file("res://chapters/world.tscn")	
	pass # Replace with function body.
