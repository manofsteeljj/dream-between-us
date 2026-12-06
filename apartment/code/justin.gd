extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 5.5
@export var mouse_sensitivity: float = 0.0025

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pitch: float = -0.18

@onready var camera_pivot: Node3D = get_node_or_null("CameraPivot")

func _ready() -> void:
	# Some scenes (such as the dream world) may have a Camera3D directly
	# under Justin instead of using the CameraPivot hierarchy.
	if camera_pivot == null:
		camera_pivot = Node3D.new()
		camera_pivot.name = "CameraPivot"
		camera_pivot.position = Vector3(0.0, 1.5, 0.0)
		add_child(camera_pivot)

		var existing_camera := get_node_or_null("Camera3D") as Camera3D
		if existing_camera != null:
			existing_camera.reparent(camera_pivot, true)
		else:
			var new_camera := Camera3D.new()
			new_camera.position = Vector3(0.0, 1.3, 5.2)
			new_camera.fov = 65.0
			camera_pivot.add_child(new_camera)
			new_camera.make_current()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera_pivot.rotation.x = camera_pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pitch = clampf(
			camera_pitch - event.relative.y * mouse_sensitivity,
			deg_to_rad(-55.0),
			deg_to_rad(35.0)
		)
		if camera_pivot != null:
			camera_pivot.rotation.x = camera_pitch

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	# Read both WASD and the arrow-key actions directly.
	var horizontal := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	var vertical := Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	if Input.is_key_pressed(KEY_D):
		horizontal += 1.0
	if Input.is_key_pressed(KEY_A):
		horizontal -= 1.0
	if Input.is_key_pressed(KEY_S):
		vertical += 1.0
	if Input.is_key_pressed(KEY_W):
		vertical -= 1.0

	var input_dir := Vector2(horizontal, vertical).normalized()
	var move_direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if move_direction.length_squared() > 0.0:
		velocity.x = move_direction.x * move_speed
		velocity.z = move_direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 8.0 * delta)

	move_and_slide()

func _on_dreamdoor_body_entered(body: Node3D) -> void:
	if body == self:
		get_tree().change_scene_to_file("res://chapters/world.tscn")
