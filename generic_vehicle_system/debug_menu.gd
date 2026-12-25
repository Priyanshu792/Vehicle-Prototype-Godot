extends CanvasLayer

@export var vehicle_path := NodePath("../Vehicle")

var vehicle: Node
var sliders := {}
var value_labels := {}
var rebuild_properties := [
	"vehicle_mass",
	"center_of_mass_offset",
	"body_width",
	"body_length",
	"body_height",
	"track_width",
	"front_axle_position",
	"rear_axle_position",
	"mount_height",
	"wheel_radius",
	"wheel_mass",
	"suspension_travel",
	"front_drive_share",
	"rear_drive_share",
	"wheel_visual_paths",
	"model_root_path",
	"auto_detect_wheels",
]
var reset_values := {
	"vehicle_mass": 1420.0,
	"body_width": 1.8,
	"body_length": 4.5,
	"body_height": 0.5,
	"track_width": 1.84,
	"front_axle_position": 1.51,
	"rear_axle_position": -1.26,
	"mount_height": 0.67,
	"wheel_radius": 0.35,
	"wheel_mass": 20.0,
	"suspension_travel": 0.4,
	"editor_steer": 0.0,
	"spring_rate": 30672.0,
	"damper_rate": 3067.0,
	"front_anti_roll_rate": 0.0,
	"rear_anti_roll_rate": 0.0,
	"tire_longitudinal_peak_grip": 1.0,
	"tire_lateral_peak_grip": 1.05,
	"surface_grip": 1.0,
	"surface_rolling_resistance": 0.0,
	"max_engine_torque": 320.0,
	"front_drive_share": 0.0,
	"rear_drive_share": 1.0,
	"limited_slip": 0.5,
	"traction_control_strength": 1.0,
	"anti_lock_strength": 1.0,
	"max_brake_torque": 4000.0,
	"max_handbrake_torque": 8000.0,
	"drag_area": 0.64,
}

@onready var panel: PanelContainer = $DebugPanel
@onready var scroll: ScrollContainer = $DebugPanel/ScrollContainer
@onready var stats_label: Label = $DebugPanel/ScrollContainer/VBoxContainer/StatsLabel
@onready var hide_button: Button = $DebugPanel/ScrollContainer/VBoxContainer/HideButton
@onready var reset_button: Button = $DebugPanel/ScrollContainer/VBoxContainer/ResetButton


func _ready() -> void:
	vehicle = get_node_or_null(vehicle_path)
	hide_button.pressed.connect(togglePanel)
	reset_button.pressed.connect(resetTuning)
	setupSliders()
	refreshSliders()
	get_viewport().size_changed.connect(updateLayout)
	updateLayout()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F1:
		togglePanel()


func _process(_delta: float) -> void:
	updateStats()


func updateLayout() -> void:
	if panel == null or scroll == null:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = min(360.0, max(280.0, viewport_size.x - 40.0))
	var panel_height: float = min(620.0, max(300.0, viewport_size.y - 40.0))
	panel.position = Vector2(20.0, 20.0)
	panel.size = Vector2(panel_width, panel_height)
	scroll.custom_minimum_size = Vector2(
		max(0.0, panel_width - 20.0),
		max(0.0, panel_height - 20.0)
	)


func setupSliders() -> void:
	setupSlider(
		"vehicle_mass",
		$DebugPanel/ScrollContainer/VBoxContainer/VehicleMassRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/VehicleMassRow/ValueLabel,
		500.0, 5000.0, 10.0
	)
	setupSlider(
		"body_width",
		$DebugPanel/ScrollContainer/VBoxContainer/BodyWidthRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/BodyWidthRow/ValueLabel,
		1.0, 3.0, 0.01
	)
	setupSlider(
		"track_width",
		$DebugPanel/ScrollContainer/VBoxContainer/TrackWidthRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/TrackWidthRow/ValueLabel,
		1.0, 3.0, 0.01
	)
	setupSlider(
		"body_length",
		$DebugPanel/ScrollContainer/VBoxContainer/BodyLengthRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/BodyLengthRow/ValueLabel,
		2.0, 8.0, 0.01
	)
	setupSlider(
		"body_height",
		$DebugPanel/ScrollContainer/VBoxContainer/BodyHeightRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/BodyHeightRow/ValueLabel,
		0.2, 1.5, 0.01
	)
	setupSlider(
		"front_axle_position",
		$DebugPanel/ScrollContainer/VBoxContainer/FrontAxleRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/FrontAxleRow/ValueLabel,
		-3.0, 3.0, 0.01
	)
	setupSlider(
		"rear_axle_position",
		$DebugPanel/ScrollContainer/VBoxContainer/RearAxleRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/RearAxleRow/ValueLabel,
		-3.0, 3.0, 0.01
	)
	setupSlider(
		"mount_height",
		$DebugPanel/ScrollContainer/VBoxContainer/MountHeightRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/MountHeightRow/ValueLabel,
		0.2, 1.5, 0.01
	)
	setupSlider(
		"wheel_radius",
		$DebugPanel/ScrollContainer/VBoxContainer/WheelRadiusRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/WheelRadiusRow/ValueLabel,
		0.1, 1.0, 0.01
	)
	setupSlider(
		"wheel_mass",
		$DebugPanel/ScrollContainer/VBoxContainer/WheelMassRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/WheelMassRow/ValueLabel,
		5.0, 50.0, 1.0
	)
	setupSlider(
		"suspension_travel",
		$DebugPanel/ScrollContainer/VBoxContainer/SuspensionTravelRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/SuspensionTravelRow/ValueLabel,
		0.1, 1.0, 0.01
	)
	setupSlider(
		"editor_steer",
		$DebugPanel/ScrollContainer/VBoxContainer/EditorSteerRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/EditorSteerRow/ValueLabel,
		-1.0, 1.0, 0.01
	)
	setupSlider(
		"spring_rate",
		$DebugPanel/ScrollContainer/VBoxContainer/SpringRateRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/SpringRateRow/ValueLabel,
		1000.0, 100000.0, 100.0
	)
	setupSlider(
		"damper_rate",
		$DebugPanel/ScrollContainer/VBoxContainer/DamperRateRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/DamperRateRow/ValueLabel,
		100.0, 10000.0, 10.0
	)
	setupSlider(
		"front_anti_roll_rate",
		$DebugPanel/ScrollContainer/VBoxContainer/FrontAntiRollRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/FrontAntiRollRow/ValueLabel,
		0.0, 300000.0, 1000.0
	)
	setupSlider(
		"rear_anti_roll_rate",
		$DebugPanel/ScrollContainer/VBoxContainer/RearAntiRollRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/RearAntiRollRow/ValueLabel,
		0.0, 300000.0, 1000.0
	)
	setupSlider(
		"tire_longitudinal_peak_grip",
		$DebugPanel/ScrollContainer/VBoxContainer/LongitudinalGripRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/LongitudinalGripRow/ValueLabel,
		0.1, 2.0, 0.01
	)
	setupSlider(
		"tire_lateral_peak_grip",
		$DebugPanel/ScrollContainer/VBoxContainer/LateralGripRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/LateralGripRow/ValueLabel,
		0.1, 2.0, 0.01
	)
	setupSlider(
		"surface_grip",
		$DebugPanel/ScrollContainer/VBoxContainer/SurfaceGripRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/SurfaceGripRow/ValueLabel,
		0.05, 2.0, 0.01
	)
	setupSlider(
		"surface_rolling_resistance",
		$DebugPanel/ScrollContainer/VBoxContainer/SurfaceRollingRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/SurfaceRollingRow/ValueLabel,
		0.0, 0.1, 0.001
	)
	setupSlider(
		"max_engine_torque",
		$DebugPanel/ScrollContainer/VBoxContainer/EngineTorqueRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/EngineTorqueRow/ValueLabel,
		50.0, 1000.0, 10.0
	)
	setupSlider(
		"front_drive_share",
		$DebugPanel/ScrollContainer/VBoxContainer/FrontDriveRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/FrontDriveRow/ValueLabel,
		0.0, 1.0, 0.01
	)
	setupSlider(
		"rear_drive_share",
		$DebugPanel/ScrollContainer/VBoxContainer/RearDriveRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/RearDriveRow/ValueLabel,
		0.0, 1.0, 0.01
	)
	setupSlider(
		"limited_slip",
		$DebugPanel/ScrollContainer/VBoxContainer/LimitedSlipRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/LimitedSlipRow/ValueLabel,
		0.0, 1.0, 0.01
	)
	setupSlider(
		"traction_control_strength",
		$DebugPanel/ScrollContainer/VBoxContainer/TractionControlRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/TractionControlRow/ValueLabel,
		0.0, 1.0, 0.01
	)
	setupSlider(
		"anti_lock_strength",
		$DebugPanel/ScrollContainer/VBoxContainer/AntiLockBrakesRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/AntiLockBrakesRow/ValueLabel,
		0.0, 1.0, 0.01
	)
	setupSlider(
		"max_brake_torque",
		$DebugPanel/ScrollContainer/VBoxContainer/BrakeTorqueRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/BrakeTorqueRow/ValueLabel,
		0.0, 10000.0, 100.0
	)
	setupSlider(
		"max_handbrake_torque",
		$DebugPanel/ScrollContainer/VBoxContainer/HandbrakeTorqueRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/HandbrakeTorqueRow/ValueLabel,
		0.0, 15000.0, 100.0
	)
	setupSlider(
		"drag_area",
		$DebugPanel/ScrollContainer/VBoxContainer/DragAreaRow/ValueSlider,
		$DebugPanel/ScrollContainer/VBoxContainer/DragAreaRow/ValueLabel,
		0.0, 5.0, 0.01
	)


func setupSlider(property: String, slider: HSlider, value_label: Label,
		minimum: float, maximum: float, step: float) -> void:
	if vehicle == null:
		return
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	var property_value: Variant = vehicle.get(property)
	if property_value == null:
		push_warning("Debug menu property not found: " + property)
		property_value = minimum
	slider.value = float(property_value)
	value_label.text = formatValue(slider.value)
	slider.value_changed.connect(
		func(value): setProperty(property, value, value_label)
	)
	sliders[property] = slider
	value_labels[property] = value_label


func setProperty(property: String, value: float, value_label: Label) -> void:
	if vehicle == null:
		return
	vehicle.set(property, value)
	value_label.text = formatValue(value)
	if rebuild_properties.has(property):
		vehicle.call("rebuildVehicle")


func resetTuning() -> void:
	if vehicle == null:
		return
	for property in reset_values:
		vehicle.set(property, reset_values[property])
	vehicle.call("rebuildVehicle")
	refreshSliders()


func refreshSliders() -> void:
	if vehicle == null:
		return
	for property in sliders:
		var slider := sliders[property] as HSlider
		var value_label := value_labels[property] as Label
		var value: float = vehicle.get(property)
		slider.set_value_no_signal(value)
		value_label.text = formatValue(value)


func formatValue(value: float) -> String:
	return str(snapped(value, 0.01))


func updateStats() -> void:
	if vehicle == null or stats_label == null:
		return
	var speed_forward: float = vehicle.get("speed_forward")
	var engine_rpm_value: float = vehicle.get("engine_rpm")
	var gear: int = vehicle.get("gear")
	var grounded_wheels: int = vehicle.get("grounded_wheels")
	var throttle: float = vehicle.get("throttle")
	var brake: float = vehicle.get("brake")
	var handbrake: float = vehicle.get("handbrake")
	var steer: float = vehicle.get("steer")
	var gear_text := "R" if gear < 0 else str(gear)
	var text := "Speed: %.1f km/h\nEngine: %.0f rpm\nGear: %s\nGrounded: %d\n" % [
		speed_forward * 3.6, engine_rpm_value, gear_text, grounded_wheels
	]
	text += "Throttle: %.2f  Brake: %.2f  Handbrake: %.2f  Steer: %.2f\n" % [
		throttle, brake, handbrake, steer
	]
	var wheels := vehicle.get("wheels") as Array
	var wheel_names := ["FL", "FR", "RL", "RR"]
	for i in range(wheels.size()):
		var wheel = wheels[i]
		var state := "AIR" if not wheel.is_grounded else "GROUND"
		if wheel.is_spinning:
			state += " SPIN"
		text += "%s: %s load %.0fN slip %.2f traction %.2f\n" % [
			wheel_names[i], state, wheel.load, wheel.slip_ratio, wheel.traction_scale
		]
	stats_label.text = text


func togglePanel() -> void:
	if panel:
		panel.visible = not panel.visible
