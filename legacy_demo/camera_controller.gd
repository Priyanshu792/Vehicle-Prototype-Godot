extends Node3D

@export var target_path := NodePath("../Car")
@export var distance := 7.0
@export var pitch := 15.0
@export var yaw := 0.0

var target: Node3D
var camera: Camera3D
var dragging := false


func _ready() -> void:
	target = get_node_or_null(target_path) as Node3D
	camera = get_node_or_null("Camera3D") as Camera3D
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_RIGHT:
			dragging = mouse_button.pressed
			Input.mouse_mode = (
				Input.MOUSE_MODE_CAPTURED
				if dragging
				else Input.MOUSE_MODE_VISIBLE
			)
		elif mouse_button.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = max(4.0, distance - 0.5)
		elif mouse_button.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = min(12.0, distance + 0.5)

	if event is InputEventMouseMotion and dragging:
		var mouse_motion := event as InputEventMouseMotion
		yaw -= mouse_motion.relative.x * 0.25
		pitch = clampf(pitch - mouse_motion.relative.y * 0.25, -10.0, 70.0)


func _process(delta: float) -> void:
	if target == null or camera == null:
		return

	if Input.is_key_pressed(KEY_Q):
		yaw -= delta * 45.0
	elif Input.is_key_pressed(KEY_E):
		yaw += delta * 45.0

	if Input.is_key_pressed(KEY_C):
		resetCamera()

	var target_position := target.global_position + Vector3.UP * 0.8
	var horizontal := Vector3(0.0, 0.0, -distance).rotated(
		Vector3.UP, deg_to_rad(yaw)
	)
	var pitch_radians := deg_to_rad(pitch)
	var offset := horizontal * cos(pitch_radians)
	offset += Vector3.UP * distance * sin(pitch_radians)

	var desired_position := target_position + offset
	global_position = global_position.lerp(
		desired_position, 1.0 - exp(-delta * 10.0)
	)
	camera.look_at(target_position, Vector3.UP)


func resetCamera() -> void:
	distance = 7.0
	pitch = 15.0
	yaw = 0.0


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
