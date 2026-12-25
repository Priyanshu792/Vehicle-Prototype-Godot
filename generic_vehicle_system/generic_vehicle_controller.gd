@tool
extends RigidBody3D

const AIR_DENSITY := 1.225
const HOLD_SPEED := 0.4
const MAX_COMBINED_SLIP_ANGLE := 1.5
const MIN_SPIN_SPEED := 1.0
const SPIN_OVERLOAD := 1.25
const LONGITUDINAL_PEAK_SLIP := 0.15
const LATERAL_PEAK_ANGLE := deg_to_rad(6.0)
const ROLLING_RESISTANCE_SPEED := 0.1
const REV_LIMITER_BAND := 250.0
const SHIFT_DELAY := 0.4
const CLUTCH_CLOSED_THROTTLE := 0.25
const REV_UP_RATE := 11.0
const CLUTCH_PULL_RATE := 900.0
const COAST_RATE := 2600.0
const IDLE_RETURN_RATE := 1800.0
const TRACTION_CUT_RATE := 8.0
const TRACTION_RECOVER_RATE := 3.0
const TRACTION_SCALE_SPINNING := 0.25

@export_category("Vehicle")

@export_group("Model Import")
## Root node that contains the imported vehicle model.
@export var model_root_path := NodePath("BodyModelRoot")
## Root node that contains the imported body model.
@export var body_model_root_path := NodePath("BodyModelRoot")
## Root node that contains the imported wheel model.
@export var wheel_model_root_path := NodePath("WheelModelRoot")
## Collision shape node that defines the vehicle body.
@export var body_collision_path := NodePath("BodyCollision")
## Optional BoxMesh node for a simple body visual.
@export var body_mesh_path := NodePath("")
## Search the model root for wheel nodes named FL, FR, RL, or RR.
@export var auto_detect_wheels := true
## Use a procedural body and wheels instead of importing model files.
@export var use_built_in_visual := true
## Color of the procedural vehicle body.
@export var built_in_body_color := Color(0.12, 0.45, 0.8, 1)
## Color of the procedural tires.
@export var built_in_wheel_color := Color(0.025, 0.025, 0.03, 1)
## Color of the procedural wheel rims.
@export var built_in_rim_color := Color(0.55, 0.58, 0.62, 1)

@export_group("Model Transform")
## Offset applied to the imported body model.
@export var body_model_offset := Vector3.ZERO
## Scale applied to the imported body model.
@export var body_model_scale := Vector3.ONE
## Rotation of the imported body model in degrees.
@export var body_model_rotation := Vector3.ZERO
## Offset applied to the imported wheel model.
@export var wheel_model_offset := Vector3.ZERO
## Scale applied to the imported wheel model.
@export var wheel_model_scale := Vector3.ONE
## Rotation of the imported wheel model in degrees.
@export var wheel_model_rotation := Vector3.ZERO

@export_group("Editor Preview")
## Show the four wheel raycasts in the editor.
@export var show_editor_rays := true
## Show the wheel models while editing.
@export var show_editor_wheel_alignment := true
## Show axis crosses at each wheel pivot.
@export var show_editor_pivot_gizmos := true
## Show the body collision bounds.
@export var show_editor_bounds := true
## Steering input used only in the editor preview.
@export_range(-1.0, 1.0, 0.01) var editor_steer := 0.0

@export_group("Chassis")
## Total vehicle mass in kilograms.
@export_range(500.0, 5000.0, 10.0) var vehicle_mass := 1420.0
## Local offset of the vehicle's center of mass.
@export var center_of_mass_offset := Vector3(0.0, 0.45, 0.125)
## Width of the body collision and lower body visual.
@export_range(1.0, 3.0, 0.01) var body_width := 1.8
## Length of the body collision and lower body visual.
@export_range(2.0, 8.0, 0.01) var body_length := 4.5
## Height of the body collision and lower body visual.
@export_range(0.2, 1.5, 0.01) var body_height := 0.5
## Air drag coefficient multiplied by frontal area.
@export_range(0.0, 5.0, 0.01) var drag_area := 0.64
## Collision layers that the wheel raycasts can hit.
@export_flags_3d_physics var ground_mask := 1

@export_group("Axles and Steering")
## Distance from the left wheel center to the right wheel center.
@export_range(1.0, 3.0, 0.01) var track_width := 1.84
## Front axle position along the vehicle's local forward axis.
@export_range(-3.0, 3.0, 0.01) var front_axle_position := 1.51
## Rear axle position along the vehicle's local forward axis.
@export_range(-3.0, 3.0, 0.01) var rear_axle_position := -1.26
## Height of the suspension mount above the local ground origin.
@export_range(0.2, 1.5, 0.01) var mount_height := 0.67
## Diameter of the tightest turn circle.
@export_range(5.0, 30.0, 0.1) var turning_circle := 10.4
## Local position of the line around which all axles steer.
@export_range(-5.0, 5.0, 0.01) var turn_center := -1.26

@export_group("Wheels and Suspension")
## Wheel radius in meters.
@export_range(0.1, 1.0, 0.01) var wheel_radius := 0.35
## Wheel and tire mass in kilograms.
@export_range(5.0, 50.0, 1.0) var wheel_mass := 20.0
## Suspension travel in meters.
@export_range(0.1, 1.0, 0.01) var suspension_travel := 0.4
## Spring rate in newtons per meter.
@export_range(1000.0, 100000.0, 100.0) var spring_rate := 30672.0
## Damper rate in newton-seconds per meter.
@export_range(100.0, 10000.0, 10.0) var damper_rate := 3067.0
## Front axle anti-roll bar rate in newtons per meter.
@export_range(0.0, 300000.0, 1000.0) var front_anti_roll_rate := 0.0
## Rear axle anti-roll bar rate in newtons per meter.
@export_range(0.0, 300000.0, 1000.0) var rear_anti_roll_rate := 0.0
## Optional explicit paths for FL, FR, RL, and RR wheel nodes.
@export var wheel_visual_paths: Array[NodePath] = []

@export_group("Tire")
## Peak longitudinal grip of the tire.
@export_range(0.1, 2.0, 0.01) var tire_longitudinal_peak_grip := 1.0
## Peak lateral grip of the tire.
@export_range(0.1, 2.0, 0.01) var tire_lateral_peak_grip := 1.05
## Rolling resistance coefficient on a hard road.
@export_range(0.0, 0.1, 0.001) var rolling_resistance := 0.012
## Surface grip multiplier, 1 on dry asphalt and lower on ice or gravel.
@export_range(0.05, 2.0, 0.01) var surface_grip := 1.0
## Extra rolling resistance added by the surface.
@export_range(0.0, 0.1, 0.001) var surface_rolling_resistance := 0.0

@export_group("Brakes")
## Maximum foot-brake torque per wheel.
@export_range(0.0, 10000.0, 100.0) var max_brake_torque := 4000.0
## Maximum handbrake torque per rear wheel.
@export_range(0.0, 15000.0, 100.0) var max_handbrake_torque := 8000.0

@export_group("Engine and Gearbox")
## Drive torque share sent to the front axle.
@export_range(0.0, 1.0, 0.01) var front_drive_share := 0.0
## Drive torque share sent to the rear axle.
@export_range(0.0, 1.0, 0.01) var rear_drive_share := 1.0
## Maximum engine torque at the crankshaft.
@export_range(50.0, 1000.0, 10.0) var max_engine_torque := 320.0
## Engine idle speed in rpm.
@export_range(500.0, 2000.0, 10.0) var idle_rpm := 1000.0
## Engine maximum speed in rpm.
@export_range(3000.0, 10000.0, 100.0) var max_rpm := 7200.0
## Engine braking torque near maximum rpm.
@export_range(0.0, 200.0, 5.0) var engine_brake_torque := 60.0
## Engine and gearbox inertia at the crankshaft.
@export_range(0.0, 2.0, 0.01) var engine_inertia := 0.2
## Engine speed used while moving off with a closed clutch.
@export_range(1000.0, 6000.0, 100.0) var launch_rpm := 3600.0
## Gear ratios from first gear to top gear.
@export var gear_ratios: Array[float] = [4.20, 2.49, 1.66, 1.24, 1.00]
## Reverse gear ratio.
@export_range(1.0, 10.0, 0.01) var reverse_ratio := 3.8
## Final drive ratio.
@export_range(1.0, 10.0, 0.01) var final_drive_ratio := 3.556
## Limited-slip differential strength, 0 open and 1 full lock while a wheel spins.
@export_range(0.0, 1.0, 0.01) var limited_slip := 0.5

@export_group("Assists")
## Strength of traction control from 0 off to 1 full.
@export_range(0.0, 1.0, 0.01) var traction_control_strength := 1.0
## Strength of anti-lock braking from 0 off to 1 full.
@export_range(0.0, 1.0, 0.01) var anti_lock_strength := 1.0

var throttle := 0.0
var brake := 0.0
var handbrake := 0.0
var steer := 0.0
var engine_rpm := idle_rpm
var gear := 1
var shift_timer := 0.0
var speed_forward := 0.0
var travel_speed := 0.0
var grounded_wheels := 0

var wheels: Array[Wheel] = []


class Wheel:
	var controller: Node3D
	var local_mount := Vector3.ZERO
	var side := -1.0
	var axle_position := 0.0
	var is_rear := false
	var is_driven := false
	var visual: Node3D
	var wheel_mesh: Node3D
	var rim_mesh: Node3D
	var is_grounded := false
	var spring_length := 0.4
	var compression := 0.0
	var suspension_force := 0.0
	var load := 0.0
	var contact_point := Vector3.ZERO
	var contact_normal := Vector3.UP
	var ground_velocity := Vector3.ZERO
	var forward := Vector3.FORWARD
	var right := Vector3.RIGHT
	var forward_speed := 0.0
	var side_speed := 0.0
	var angular_velocity := 0.0
	var has_own_spin := false
	var is_spinning := false
	var longitudinal_grip := 0.0
	var lateral_grip := 0.0
	var slip_ratio := 0.0
	var slip_angle := 0.0
	var steer_angle := 0.0
	var drive_torque := 0.0
	var brake_torque := 0.0
	var inertia := 0.0
	var driveline_inertia := 0.0
	var traction_scale := 1.0
	var traction_brake_level := 0.0
	var shown_angular_velocity := 0.0
	var spin_angle := 0.0
	var editor_ray_origin := Vector3.ZERO
	var editor_ray_destination := Vector3.ZERO
	var editor_hit_position := Vector3.ZERO
	var editor_hit_valid := false

	func _init(p_controller: Node3D, p_local_mount: Vector3, p_side: float,
			p_axle_position: float, p_is_rear: bool, p_is_driven: bool,
			p_visual: Node3D) -> void:
		controller = p_controller
		local_mount = p_local_mount
		side = p_side
		axle_position = p_axle_position
		is_rear = p_is_rear
		is_driven = p_is_driven
		visual = p_visual
		if p_visual:
			wheel_mesh = p_visual.get_node_or_null("WheelMesh") as Node3D
			rim_mesh = p_visual.get_node_or_null("RimMesh") as Node3D
			if wheel_mesh == null and p_visual is MeshInstance3D:
				wheel_mesh = p_visual
		spring_length = controller.suspension_travel
		inertia = 0.5 * controller.wheel_mass * controller.wheel_radius * controller.wheel_radius

	func updateContact(state: PhysicsDirectBodyState3D) -> void:
		var body := controller as RigidBody3D
		var origin := body.global_transform * local_mount
		var direction := -body.global_basis.y
		var destination: Vector3 = origin + direction * (controller.suspension_travel + controller.wheel_radius)
		var query := PhysicsRayQueryParameters3D.create(
			origin, destination, controller.ground_mask, [body.get_rid()]
		)
		var hit := state.get_space_state().intersect_ray(query)
		is_grounded = not hit.is_empty()

		if not is_grounded:
			spring_length = controller.suspension_travel
			suspension_force = 0.0
			load = 0.0
			ground_velocity = Vector3.ZERO
			forward_speed = 0.0
			side_speed = 0.0
			return

		contact_point = hit.position
		contact_normal = hit.normal
		spring_length = origin.distance_to(hit.position) - controller.wheel_radius
		compression = controller.suspension_travel - spring_length

		ground_velocity = Vector3.ZERO
		if hit.collider is RigidBody3D:
			var ground_body := hit.collider as RigidBody3D
			ground_velocity = ground_body.linear_velocity
			ground_velocity += ground_body.angular_velocity.cross(
				hit.position - ground_body.global_position
			)
		var relative_velocity := state.get_velocity_at_local_position(
			hit.position - body.global_position
		) - ground_velocity
		var compression_speed := -relative_velocity.dot(body.global_basis.y)
		var spring: float = controller.spring_rate * compression + controller.damper_rate * compression_speed
		suspension_force = max(0.0, spring)
		load = suspension_force

		var heading := body.global_basis.z.rotated(
			body.global_basis.y, deg_to_rad(-steer_angle)
		)
		forward = heading - contact_normal * heading.dot(contact_normal)
		if forward.length_squared() < 0.0001:
			forward = body.global_basis.z
		forward = forward.normalized()
		right = contact_normal.cross(forward).normalized()
		forward_speed = relative_velocity.dot(forward)
		side_speed = relative_velocity.dot(right)

	func applyTireForce(state: PhysicsDirectBodyState3D, dt: float) -> void:
		if not is_grounded:
			longitudinal_grip = 0.0
			lateral_grip = 0.0
			return

		updateGrip(is_braking(), dt)
		limitByWheelTorque(dt)
		applyFrictionCircle()

		var normal_force := suspension_force * body_up_component()
		var longitudinal_force := longitudinal_grip * load
		var rolling_resistance: float = -(
			controller.rolling_resistance + controller.surface_rolling_resistance
		) * load * controller.clampf(
			forward_speed / ROLLING_RESISTANCE_SPEED, -1.0, 1.0
		)
		var force := contact_normal * normal_force
		force += forward * (longitudinal_force + rolling_resistance)
		force += right * lateral_grip * load
		state.apply_force(force, contact_point - controller.global_position)

	func updateGrip(is_braking: bool, dt: float) -> void:
		var absolute_forward_speed: float = abs(forward_speed)
		var slip_speed: float = angular_velocity * controller.wheel_radius - forward_speed
		if absolute_forward_speed > 0.0:
			slip_ratio = controller.clampf(
				slip_speed / absolute_forward_speed, -1.0, 1.0
			)
		else:
			slip_ratio = sign(slip_speed)

		slip_angle = atan2(abs(side_speed), absolute_forward_speed)
		var is_holding: bool = is_braking and absolute_forward_speed < HOLD_SPEED
		var is_locked: bool = is_braking and angular_velocity == 0.0
		updateSpinning(slip_speed, absolute_forward_speed)
		var is_rolling: bool = not is_holding and not is_locked and not is_spinning

		var longitudinal_target := 0.0
		var lateral_target := lateral_grip_curve(slip_angle)
		if is_holding:
			longitudinal_target = -sign(forward_speed)
		elif is_rolling:
			longitudinal_target = longitudinal_grip_curve(abs(slip_ratio))
			longitudinal_target *= sign(slip_ratio)
		else:
			var combined: float = controller.square_root(
				pow(abs(slip_ratio) / LONGITUDINAL_PEAK_SLIP, 2.0)
				+ pow(tan(min(slip_angle, MAX_COMBINED_SLIP_ANGLE)) / tan(LATERAL_PEAK_ANGLE), 2.0)
			)
			if combined > 0.0:
				longitudinal_target = longitudinal_grip_curve(combined * LONGITUDINAL_PEAK_SLIP)
				longitudinal_target *= sign(slip_ratio)
				lateral_target = lateral_grip_curve(atan(combined * tan(LATERAL_PEAK_ANGLE)))
			else:
				longitudinal_target = longitudinal_grip_curve(abs(slip_ratio))
				longitudinal_target *= sign(slip_ratio)

		lateral_target *= -sign(side_speed)
		var longitudinal_relaxation: float = controller.clampf(
			abs(slip_speed) * dt / 0.01, 0.0, 1.0
		)
		var lateral_relaxation: float = controller.clampf(
			abs(side_speed) * dt / 0.007, 0.0, 1.0
		)
		longitudinal_grip = controller.lerp(
			longitudinal_grip, longitudinal_target, longitudinal_relaxation
		)
		lateral_grip = controller.lerp(lateral_grip, lateral_target, lateral_relaxation)

	func updateSpinning(slip_speed: float, absolute_forward_speed: float) -> void:
		var peak_torque: float = (
			load * controller.wheel_radius
			* controller.tire_longitudinal_peak_grip * controller.surface_grip
		)
		var is_overloaded: bool = abs(drive_torque) > SPIN_OVERLOAD * peak_torque
		var is_loose: bool = has_own_spin and is_driven and (
			abs(drive_torque) > peak_torque
			or abs(slip_speed) > max(
				LONGITUDINAL_PEAK_SLIP * absolute_forward_speed, MIN_SPIN_SPEED
			)
		)
		is_spinning = is_overloaded or is_loose

	func limitByWheelTorque(dt: float) -> void:
		var effective_inertia := inertia
		if has_own_spin or is_spinning:
			effective_inertia += driveline_inertia
		var wheel_torque: float = max(
			effective_inertia * abs(angular_velocity - forward_speed / controller.wheel_radius) / dt,
			brake_torque
		)
		var max_grip: float = wheel_torque / controller.wheel_radius / max(load, 0.001)
		longitudinal_grip = controller.clampf(longitudinal_grip, -max_grip, max_grip)

	func applyFrictionCircle() -> void:
		var combined: float = controller.square_root(
			pow(
				longitudinal_grip / (controller.tire_longitudinal_peak_grip * controller.surface_grip),
				2.0
			)
			+ pow(
				lateral_grip / (controller.tire_lateral_peak_grip * controller.surface_grip),
				2.0
			)
		)
		if combined > 1.0:
			longitudinal_grip /= combined
			lateral_grip /= combined

	func updateTractionControl(dt: float) -> void:
		var target := TRACTION_SCALE_SPINNING if is_spinning else 1.0
		var rate := TRACTION_CUT_RATE if target < traction_scale else TRACTION_RECOVER_RATE
		traction_scale = controller.moveTowards(
			traction_scale, target, rate * dt * controller.traction_control_strength
		)

	func updateSpin(dt: float) -> void:
		if is_grounded and not is_spinning:
			angular_velocity = forward_speed / controller.wheel_radius
			angular_velocity += drive_torque / inertia * dt
		else:
			var spin := angular_velocity
			var effective_inertia := inertia + driveline_inertia
			spin += (
				drive_torque - longitudinal_grip * load * controller.wheel_radius
			) / effective_inertia * dt
			if is_grounded:
				angular_velocity = spin
			else:
				angular_velocity = controller.moveTowards(spin, 0.0, 5.0 / effective_inertia * dt)

		has_own_spin = not is_grounded or is_spinning
		var brake_inertia := inertia + driveline_inertia if has_own_spin else inertia
		angular_velocity = controller.moveTowards(
			angular_velocity, 0.0, brake_torque / brake_inertia * dt
		)
		if is_grounded and not is_spinning:
			shown_angular_velocity = (
				forward_speed + slip_ratio * abs(forward_speed)
			) / controller.wheel_radius
		else:
			shown_angular_velocity = angular_velocity

	func is_braking() -> bool:
		return brake_torque > 0.0

	func body_up_component() -> float:
		return controller.global_basis.y.dot(contact_normal)

	func longitudinal_grip_curve(slip: float) -> float:
		var peak_grip: float = controller.tire_longitudinal_peak_grip * controller.surface_grip
		if slip <= LONGITUDINAL_PEAK_SLIP:
			return peak_grip * slip / LONGITUDINAL_PEAK_SLIP
		var sliding_grip: float = peak_grip * 0.7
		return controller.lerp(
			peak_grip,
			sliding_grip,
			(slip - LONGITUDINAL_PEAK_SLIP) / (1.0 - LONGITUDINAL_PEAK_SLIP)
		)

	func lateral_grip_curve(slip_angle_value: float) -> float:
		var peak_grip: float = controller.tire_lateral_peak_grip * controller.surface_grip
		if slip_angle_value <= LATERAL_PEAK_ANGLE:
			return peak_grip * slip_angle_value / LATERAL_PEAK_ANGLE
		var sliding_grip: float = peak_grip * 0.75 / 1.05
		return controller.lerp(
			peak_grip,
			sliding_grip,
			(slip_angle_value - LATERAL_PEAK_ANGLE) / (PI / 2.0 - LATERAL_PEAK_ANGLE)
		)


func resolveWheelVisuals() -> Array[Node3D]:
	var result: Array[Node3D] = []
	if wheel_visual_paths.size() >= 4:
		for path in wheel_visual_paths:
			result.append(get_node_or_null(path) as Node3D)
		return result
	if not auto_detect_wheels:
		for i in range(4):
			result.append(null)
		return result

	var found := {}
	var wheel_root := get_node_or_null(wheel_model_root_path) as Node3D
	if wheel_root == null:
		wheel_root = get_node_or_null(model_root_path) as Node3D
	if wheel_root:
		scanWheelNodes(wheel_root, found)
	result.append(found.get("front_left") as Node3D)
	result.append(found.get("front_right") as Node3D)
	result.append(found.get("rear_left") as Node3D)
	result.append(found.get("rear_right") as Node3D)
	return result


func scanWheelNodes(node: Node, found: Dictionary) -> void:
	if node is Node3D:
		var key := wheelKey(String(node.name))
		if key != "":
			found[key] = node
	for child in node.get_children():
		scanWheelNodes(child, found)


func wheelKey(node_name: String) -> String:
	var normalized := node_name.to_lower().replace("_", "").replace("-", "").replace(" ", "")
	var front := normalized.contains("front") or normalized.contains("fl") or normalized.contains("fr")
	var rear := normalized.contains("rear") or normalized.contains("rl") or normalized.contains("rr")
	var left := normalized.contains("left") or normalized.contains("fl") or normalized.contains("rl")
	var right := normalized.contains("right") or normalized.contains("fr") or normalized.contains("rr")

	if front and left:
		return "front_left"
	if front and right:
		return "front_right"
	if rear and left:
		return "rear_left"
	if rear and right:
		return "rear_right"
	return ""


func createBuiltInVehicle() -> void:
	var body_root := get_node_or_null(body_model_root_path) as Node3D
	var wheel_root := get_node_or_null(wheel_model_root_path) as Node3D
	if body_root == null or wheel_root == null:
		return

	clearModelRoot(body_root)
	clearModelRoot(wheel_root)
	createBuiltInBody(body_root)
	createBuiltInWheels(wheel_root)
	use_built_in_visual = true
	wheel_visual_paths.clear()
	auto_detect_wheels = true
	rebuildVehicle()


func createBuiltInBody(root: Node3D) -> void:
	var body := Node3D.new()
	body.name = "BuiltInBody"
	root.add_child(body)
	body.owner = self

	createBoxVisual(
		body, "LowerBody",
		Vector3(body_width, body_height, body_length),
		Vector3(0.0, center_of_mass_offset.y, 0.0),
		built_in_body_color
	)
	createBoxVisual(
		body, "Cabin",
		Vector3(body_width * 0.75, body_height * 0.7, body_length * 0.45),
		Vector3(0.0, center_of_mass_offset.y + body_height * 0.65, -0.2),
		built_in_body_color
	)
	createBoxVisual(
		body, "Hood",
		Vector3(body_width * 0.85, 0.12, body_length * 0.25),
		Vector3(0.0, center_of_mass_offset.y + body_height * 0.55, body_length * 0.3),
		built_in_body_color
	)
	createBoxVisual(
		body, "Trunk",
		Vector3(body_width * 0.85, 0.12, body_length * 0.25),
		Vector3(0.0, center_of_mass_offset.y + body_height * 0.55, -body_length * 0.3),
		built_in_body_color
	)


func createBuiltInWheels(root: Node3D) -> void:
	var names := ["Wheel_FL", "Wheel_FR", "Wheel_RL", "Wheel_RR"]
	var positions := [
		Vector3(-track_width * 0.5, mount_height, front_axle_position),
		Vector3(track_width * 0.5, mount_height, front_axle_position),
		Vector3(-track_width * 0.5, mount_height, rear_axle_position),
		Vector3(track_width * 0.5, mount_height, rear_axle_position),
	]
	for i in range(names.size()):
		var wheel := Node3D.new()
		wheel.name = names[i]
		wheel.position = positions[i]
		root.add_child(wheel)
		wheel.owner = self
		createCylinderVisual(
			wheel, "WheelMesh", wheel_radius, 0.22, built_in_wheel_color
		)
		createCylinderVisual(
			wheel, "RimMesh", wheel_radius * 0.48, 0.24, built_in_rim_color
		)


func createBoxVisual(parent: Node3D, node_name: String, size: Vector3,
		position: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	parent.add_child(mesh_instance)
	mesh_instance.owner = self
	mesh_instance.position = position
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material


func createCylinderVisual(parent: Node3D, node_name: String, radius: float,
		height: float, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	parent.add_child(mesh_instance)
	mesh_instance.owner = self
	mesh_instance.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 24
	mesh_instance.mesh = cylinder
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material


func clearModelRoot(root: Node3D) -> void:
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()


func _ready() -> void:
	if use_built_in_visual:
		createBuiltInVehicle()
	else:
		rebuildVehicle()


func rebuildVehicle() -> void:
	mass = vehicle_mass
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = center_of_mass_offset
	linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	linear_damp = 0.0
	angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	angular_damp = 0.0

	setupBody()
	applyModelTransforms()
	buildWheels()
	engine_rpm = idle_rpm
	gear = 1
	shift_timer = 0.0
	throttle = 0.0
	brake = 0.0
	handbrake = 0.0
	steer = 0.0
	speed_forward = 0.0
	grounded_wheels = 0


func applyModelTransforms() -> void:
	var body_root := get_node_or_null(body_model_root_path) as Node3D
	if body_root:
		body_root.position = body_model_offset
		body_root.rotation_degrees = body_model_rotation
		body_root.scale = body_model_scale

	var wheel_root := get_node_or_null(wheel_model_root_path) as Node3D
	if wheel_root:
		wheel_root.position = wheel_model_offset
		wheel_root.rotation_degrees = wheel_model_rotation
		wheel_root.scale = wheel_model_scale


func setupBody() -> void:
	var body_collision := get_node_or_null(body_collision_path) as CollisionShape3D
	if body_collision and body_collision.shape is BoxShape3D:
		var body_shape := body_collision.shape as BoxShape3D
		body_shape.size = Vector3(body_width, body_height, body_length)
		body_collision.position = Vector3(0.0, center_of_mass_offset.y, 0.0)

	var body_mesh := get_node_or_null(body_mesh_path) as MeshInstance3D
	if body_mesh and body_mesh.mesh is BoxMesh:
		var body_box := body_mesh.mesh as BoxMesh
		body_box.size = Vector3(body_width, body_height, body_length)
		body_mesh.position = Vector3(0.0, center_of_mass_offset.y, 0.0)


func buildWheels() -> void:
	wheels.clear()
	var half_track := track_width * 0.5
	var visual_nodes := resolveWheelVisuals()
	var visual_front_left := visual_nodes[0]
	var visual_front_right := visual_nodes[1]
	var visual_rear_left := visual_nodes[2]
	var visual_rear_right := visual_nodes[3]
	wheels.append(Wheel.new(
		self, Vector3(-half_track, mount_height, front_axle_position),
		-1.0, front_axle_position, false, front_drive_share > 0.0, visual_front_left
	))
	wheels.append(Wheel.new(
		self, Vector3(half_track, mount_height, front_axle_position),
		1.0, front_axle_position, false, front_drive_share > 0.0, visual_front_right
	))
	wheels.append(Wheel.new(
		self, Vector3(-half_track, mount_height, rear_axle_position),
		-1.0, rear_axle_position, true, rear_drive_share > 0.0, visual_rear_left
	))
	wheels.append(Wheel.new(
		self, Vector3(half_track, mount_height, rear_axle_position),
		1.0, rear_axle_position, true, rear_drive_share > 0.0, visual_rear_right
	))


func _physics_process(delta: float) -> void:
	updateInput(delta)


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var dt := state.step
	grounded_wheels = 0
	updateSteering(state)
	for wheel in wheels:
		wheel.updateContact(state)
		if wheel.is_grounded:
			grounded_wheels += 1
	applyAntiRoll()

	updateGearbox(dt)
	updateDrive(dt)
	applyLimitedSlip()
	updateWheelTorques(state, dt)
	applyAirDrag(state)
	updateSpeed(state)


func updateInput(dt: float) -> void:
	var throttle_key := 0.0
	if Input.is_key_pressed(KEY_W):
		throttle_key = 1.0
	elif Input.is_key_pressed(KEY_R):
		throttle_key = -1.0
	throttle = moveTowards(throttle, throttle_key, 5.0 * dt)

	var brake_key := 1.0 if Input.is_key_pressed(KEY_S) else 0.0
	brake = moveTowards(brake, brake_key, 4.0 * dt)
	handbrake = 1.0 if Input.is_key_pressed(KEY_SPACE) else 0.0

	var steer_key := 0.0
	if Input.is_key_pressed(KEY_D):
		steer_key = 1.0
	elif Input.is_key_pressed(KEY_A):
		steer_key = -1.0
	steer = steer_key


func updateSteering(state: PhysicsDirectBodyState3D) -> void:
	var min_turn_radius: float = turning_circle * 0.5
	var speed_squared: float = max(speed_forward * speed_forward, 1.0)
	var grip_steer: float = (
		tire_lateral_peak_grip * surface_grip * 9.81 * min_turn_radius / speed_squared
	)
	var limited_steer := clampf(steer, -grip_steer, grip_steer)
	if speed_forward > 3.0:
		var yaw_rate := state.get_angular_velocity().dot(global_basis.y)
		var yawing_steer := yaw_rate * min_turn_radius / speed_forward
		var led := limited_steer + 2.0 * (limited_steer - yawing_steer)
		if steer > 0.0:
			limited_steer = clampf(led, 0.0, steer)
		elif steer < 0.0:
			limited_steer = clampf(led, steer, 0.0)
	var steer_for_angles := limited_steer
	applySteeringAngles(steer_for_angles)


func applySteeringAngles(steer_for_angles: float) -> void:
	var min_turn_radius: float = turning_circle * 0.5
	var front_inner := 0.0
	var front_outer := 0.0
	if abs(steer_for_angles) > 0.0001:
		var turn_radius: float = min_turn_radius / abs(steer_for_angles)
		var half_track := track_width * 0.5
		var offset := front_axle_position - turn_center
		front_inner = rad_to_deg(atan2(offset, turn_radius - half_track))
		front_outer = rad_to_deg(atan2(offset, turn_radius + half_track))

	for wheel in wheels:
		wheel.steer_angle = 0.0
		if wheel.axle_position > 0.0:
			if steer_for_angles > 0.0:
				wheel.steer_angle = front_outer if wheel.side < 0.0 else front_inner
			elif steer_for_angles < 0.0:
				wheel.steer_angle = -front_inner if wheel.side < 0.0 else -front_outer


func updateDrive(dt: float) -> void:
	var ratio: float = gear_ratio()
	var driven_angular_velocity := 0.0
	var driven_count := 0
	for wheel in wheels:
		if wheel.is_driven:
			driven_angular_velocity += wheel.angular_velocity
			driven_count += 1
	if driven_count > 0:
		driven_angular_velocity /= driven_count

	var wheel_rpm: float = abs(driven_angular_velocity * ratio * 60.0 / TAU)
	var gearbox_speed: float = abs(wheel_rpm)
	var clutch: float = clampf(abs(throttle) / CLUTCH_CLOSED_THROTTLE, 0.0, 1.0)
	var throttle_torque: float = max_engine_torque * torqueShareAtRpm(engine_rpm) * abs(throttle)

	if abs(throttle) > 0.0 and clutch >= 1.0:
		engine_rpm = max(wheel_rpm, launch_rpm)
	elif abs(throttle) > 0.0:
		engine_rpm += throttle_torque * REV_UP_RATE * dt
		engine_rpm = moveTowards(
			engine_rpm, max(gearbox_speed, idle_rpm), clutch * CLUTCH_PULL_RATE * dt
		)
	elif gearbox_speed > idle_rpm * 1.25:
		engine_rpm = moveTowards(engine_rpm, gearbox_speed, COAST_RATE * dt)
	else:
		engine_rpm = moveTowards(engine_rpm, idle_rpm, IDLE_RETURN_RATE * dt)
	engine_rpm = clampf(engine_rpm, idle_rpm, max_rpm)

	var engine_torque: float = max_engine_torque * torqueShareAtRpm(engine_rpm) * abs(throttle)
	if engine_rpm > max_rpm - REV_LIMITER_BAND:
		engine_torque *= inverseLerp(max_rpm, max_rpm - REV_LIMITER_BAND, engine_rpm)

	var drive_torque: float = (
		engine_torque * clutch * ratio * signPos(throttle * sign(ratio))
	)
	if throttle == 0.0:
		var engine_brake := engine_brake_torque * inverseLerp(1250.0, 6480.0, abs(engine_rpm))
		drive_torque = -engine_brake * abs(ratio) * sign(speed_forward)

	for wheel in wheels:
		wheel.drive_torque = 0.0
		if wheel.is_driven:
			wheel.driveline_inertia = engine_inertia * ratio * ratio
			var drive_share_total := front_drive_share + rear_drive_share
			var axle_share := rear_drive_share if wheel.is_rear else front_drive_share
			wheel.drive_torque = (
				drive_torque * axle_share / max(drive_share_total, 0.001) * 0.5
			)
			wheel.drive_torque = capTorque(
				wheel.drive_torque,
				wheel.load * wheel_radius * tire_longitudinal_peak_grip * surface_grip
			)


func torqueShareAtRpm(rpm: float) -> float:
	var rpm_share := (rpm - idle_rpm) / (max_rpm - idle_rpm)
	if rpm_share <= 0.42:
		return lerp(0.6, 1.0, rpm_share / 0.42)
	if rpm_share <= 0.97:
		return lerp(1.0, 0.9, (rpm_share - 0.42) / 0.55)
	return lerp(0.9, 0.0, (rpm_share - 0.97) / 0.03)


func gear_ratio() -> float:
	if gear < 0:
		return -reverse_ratio * final_drive_ratio
	return gear_ratios[clampi(gear - 1, 0, gear_ratios.size() - 1)] * final_drive_ratio


func updateGearbox(dt: float) -> void:
	shift_timer -= dt
	if throttle < 0.0 and gear > 0 and speed_forward < 1.0:
		gear = -1
		shift_timer = SHIFT_DELAY
	elif throttle > 0.0 and gear < 0 and speed_forward > -1.0:
		gear = 1
		shift_timer = SHIFT_DELAY

	if shift_timer > 0.0 or gear < 0 or grounded_wheels == 0:
		return

	var road_rpm: float = abs(speed_forward / wheel_radius * gear_ratio() * 60.0 / TAU)
	if gear < gear_ratios.size() and road_rpm > 6500.0:
		gear += 1
		shift_timer = SHIFT_DELAY
	elif road_rpm < 3000.0 and gear > 1:
		gear -= 1
		shift_timer = SHIFT_DELAY


func updateWheelTorques(state: PhysicsDirectBodyState3D, dt: float) -> void:
	for wheel in wheels:
		var requested_brake := max_brake_torque * brake
		requested_brake *= 1.0 if not wheel.is_rear else 0.5
		var peak_torque := (
			wheel.load * wheel_radius * tire_longitudinal_peak_grip * surface_grip
		)
		wheel.brake_torque = min(requested_brake, peak_torque)
		if anti_lock_strength > 0.0:
			wheel.brake_torque = lerp(
				requested_brake,
				min(requested_brake, peak_torque),
				anti_lock_strength
			)
		if wheel.is_rear:
			wheel.brake_torque = max(wheel.brake_torque, max_handbrake_torque * handbrake)

		wheel.updateTractionControl(dt)
		wheel.drive_torque *= wheel.traction_scale

	applyTractionBrake(wheels[0], wheels[1], dt)
	applyTractionBrake(wheels[2], wheels[3], dt)

	for wheel in wheels:
		wheel.applyTireForce(state, dt)
		wheel.updateSpin(dt)


func applyAntiRoll() -> void:
	applyAntiRollPair(wheels[0], wheels[1], front_anti_roll_rate)
	applyAntiRollPair(wheels[2], wheels[3], rear_anti_roll_rate)


func applyAntiRollPair(left: Wheel, right: Wheel, rate: float) -> void:
	if rate <= 0.0:
		return
	var anti_roll := (left.compression - right.compression) * rate
	if left.is_grounded:
		left.suspension_force = max(0.0, left.suspension_force + anti_roll)
		left.load = left.suspension_force
	if right.is_grounded:
		right.suspension_force = max(0.0, right.suspension_force - anti_roll)
		right.load = right.suspension_force


func applyLimitedSlip() -> void:
	applyLimitedSlipPair(wheels[0], wheels[1])
	applyLimitedSlipPair(wheels[2], wheels[3])


func applyLimitedSlipPair(left: Wheel, right: Wheel) -> void:
	if limited_slip <= 0.0 or not left.is_driven or not right.is_driven:
		return
	if not left.is_spinning and not right.is_spinning:
		return
	var direction: float = sign(left.drive_torque + right.drive_torque)
	if direction == 0.0:
		return
	var difference: float = (left.angular_velocity - right.angular_velocity) * direction
	var transfer: float = (
		limited_slip * abs(left.drive_torque + right.drive_torque) * 0.5
		* clampf(difference / 2.0, -1.0, 1.0)
	)
	left.drive_torque -= transfer * direction
	right.drive_torque += transfer * direction


func applyTractionBrake(left: Wheel, right: Wheel, dt: float) -> void:
	if traction_control_strength <= 0.0 or not left.is_driven or not right.is_driven:
		return
	var left_peak: float = (
		left.load * wheel_radius * tire_longitudinal_peak_grip * surface_grip
	)
	var right_peak: float = (
		right.load * wheel_radius * tire_longitudinal_peak_grip * surface_grip
	)
	var weak := left if left_peak < right_peak else right
	var strong := right if weak == left else left
	var weak_peak: float = min(left_peak, right_peak)
	var strong_peak: float = max(left_peak, right_peak)
	var weak_torque: float = abs(weak.drive_torque)
	var strong_torque: float = abs(strong.drive_torque)
	var excess: float = max(0.0, weak_torque - weak_peak)
	var strong_overload: float = (
		strong_torque / strong_peak if strong_peak > 0.0 else INF
	)
	var strength: float = (
		(1.0 - inverseLerp(1.0, 1.25, strong_overload))
		* traction_control_strength
	)
	var ready: bool = (
		weak_torque >= 0.9 * weak_peak or weak.has_own_spin
	)
	var target: float = 1.0 if ready and strength > 0.0 else 0.0
	var rate: float = 5.0 if target > weak.traction_brake_level else 3.0
	weak.traction_brake_level = moveTowards(
		weak.traction_brake_level, target, rate * dt
	)
	if weak.traction_brake_level > 0.0:
		var brake_amount: float = excess * strength * weak.traction_brake_level
		weak.brake_torque = max(weak.brake_torque, brake_amount)
		weak.drive_torque = moveTowards(
			weak.drive_torque, 0.0, brake_amount
		)


func applyAirDrag(state: PhysicsDirectBodyState3D) -> void:
	var velocity := state.get_linear_velocity()
	var force := -0.5 * AIR_DENSITY * drag_area * velocity.length() * velocity
	state.apply_force(force, center_of_mass)


func updateSpeed(state: PhysicsDirectBodyState3D) -> void:
	speed_forward = state.get_linear_velocity().dot(global_basis.z)
	travel_speed = speed_forward


func clampf(value: float, minimum: float, maximum: float) -> float:
	return clamp(value, minimum, maximum)


func lerp(from: float, to: float, weight: float) -> float:
	return from + (to - from) * clampf(weight, 0.0, 1.0)


func inverseLerp(from: float, to: float, value: float) -> float:
	if from == to:
		return 0.0
	return clampf((value - from) / (to - from), 0.0, 1.0)


func moveTowards(current: float, target: float, max_delta: float) -> float:
	if abs(target - current) <= max_delta:
		return target
	return current + sign(target - current) * max_delta


func signPos(value: float) -> float:
	return 1.0 if value >= 0.0 else -1.0


func square_root(value: float) -> float:
	return sqrt(value)


func capTorque(value: float, limit: float) -> float:
	return sign(value) * min(abs(value), limit)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		updateEditorPreview()
	else:
		updateWheelVisuals(delta)


func updateEditorPreview() -> void:
	if wheels.is_empty():
		buildWheels()
	updateEditorRaycasts()
	applySteeringAngles(editor_steer)
	updateWheelVisuals(0.0)
	updateEditorDebugMesh()


func updateEditorRaycasts() -> void:
	var world := get_world_3d()
	if world == null:
		return
	var space := world.direct_space_state
	for wheel in wheels:
		var origin := global_transform * wheel.local_mount
		var destination: Vector3 = origin - global_basis.y * (
			suspension_travel + wheel_radius
		)
		var query := PhysicsRayQueryParameters3D.create(
			origin, destination, ground_mask, [get_rid()]
		)
		var hit := space.intersect_ray(query)
		wheel.editor_ray_origin = origin
		wheel.editor_ray_destination = destination
		wheel.editor_hit_valid = not hit.is_empty()
		if wheel.editor_hit_valid:
			wheel.editor_hit_position = hit.position
			wheel.spring_length = origin.distance_to(hit.position) - wheel_radius
		else:
			wheel.editor_hit_position = destination
			wheel.spring_length = suspension_travel


func updateEditorDebugMesh() -> void:
	var debug_mesh_instance := get_node_or_null("EditorDebugMesh") as MeshInstance3D
	if debug_mesh_instance == null:
		return
	debug_mesh_instance.visible = (
		show_editor_rays or show_editor_pivot_gizmos
		or show_editor_bounds or show_editor_wheel_alignment
	)
	var mesh := debug_mesh_instance.mesh as ImmediateMesh
	if mesh == null:
		return
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	if show_editor_rays:
		for wheel in wheels:
			drawLine(
				mesh,
				wheel.editor_ray_origin,
				wheel.editor_hit_position,
				Color(1.0, 0.2, 0.2) if wheel.editor_hit_valid else Color(0.8, 0.8, 0.2)
			)
	if show_editor_pivot_gizmos:
		drawPivotGizmos(mesh)
	if show_editor_bounds:
		drawBodyBounds(mesh)
	if show_editor_wheel_alignment:
		drawWheelAlignment(mesh)
	mesh.surface_end()


func drawLine(mesh: ImmediateMesh, from: Vector3, to: Vector3, color: Color) -> void:
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(to_local(from))
	mesh.surface_add_vertex(to_local(to))


func drawPivotGizmos(mesh: ImmediateMesh) -> void:
	for wheel in wheels:
		var pivot := global_transform * wheel.local_mount
		drawLine(mesh, pivot, pivot + global_basis.x * 0.15, Color(1.0, 0.2, 0.2))
		drawLine(mesh, pivot, pivot + global_basis.y * 0.15, Color(0.2, 1.0, 0.2))
		drawLine(mesh, pivot, pivot + global_basis.z * 0.15, Color(0.2, 0.4, 1.0))


func drawBodyBounds(mesh: ImmediateMesh) -> void:
	var center := Vector3(0.0, center_of_mass_offset.y, 0.0)
	var half := Vector3(body_width * 0.5, body_height * 0.5, body_length * 0.5)
	var corners := [
		center + Vector3(-half.x, -half.y, -half.z),
		center + Vector3(half.x, -half.y, -half.z),
		center + Vector3(half.x, half.y, -half.z),
		center + Vector3(-half.x, half.y, -half.z),
		center + Vector3(-half.x, -half.y, half.z),
		center + Vector3(half.x, -half.y, half.z),
		center + Vector3(half.x, half.y, half.z),
		center + Vector3(-half.x, half.y, half.z),
	]
	var edges := [
		[0, 1], [1, 2], [2, 3], [3, 0],
		[4, 5], [5, 6], [6, 7], [7, 4],
		[0, 4], [1, 5], [2, 6], [3, 7],
	]
	for edge in edges:
		drawLine(
			mesh,
			global_transform * corners[edge[0]],
			global_transform * corners[edge[1]],
			Color(0.2, 0.8, 1.0)
		)


func drawWheelAlignment(mesh: ImmediateMesh) -> void:
	for wheel in wheels:
		var pivot := global_transform * wheel.local_mount
		var forward := global_basis.z.rotated(
			global_basis.y, deg_to_rad(-wheel.steer_angle)
		)
		drawLine(mesh, pivot, pivot + forward * 0.35, Color(0.2, 1.0, 1.0))
		drawLine(mesh, pivot, pivot + global_basis.x * 0.35, Color(1.0, 0.2, 1.0))


func updateWheelVisuals(delta: float) -> void:
	for wheel in wheels:
		if wheel.visual:
			wheel.visual.visible = show_editor_wheel_alignment or not Engine.is_editor_hint()
			wheel.visual.position = wheel.local_mount - Vector3.UP * wheel.spring_length
			wheel.visual.rotation.y = deg_to_rad(wheel.steer_angle)
			wheel.spin_angle = fmod(
				wheel.spin_angle + wheel.shown_angular_velocity * delta, TAU
			)
			if wheel.wheel_mesh:
				wheel.wheel_mesh.rotation.x = wheel.spin_angle
			if wheel.rim_mesh:
				wheel.rim_mesh.rotation.x = wheel.spin_angle
