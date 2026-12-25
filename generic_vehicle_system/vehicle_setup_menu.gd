@tool
extends CanvasLayer

@export var vehicle_path := NodePath("../Vehicle")
@export var body_model_root_path := NodePath("../Vehicle/BodyModelRoot")
@export var wheel_model_root_path := NodePath("../Vehicle/WheelModelRoot")
@export var vehicle_body_root_path := NodePath("BodyModelRoot")
@export var vehicle_wheel_root_path := NodePath("WheelModelRoot")

var vehicle: Node
var body_model_root: Node3D
var wheel_model_root: Node3D
var pending_load_target := "body"
var body_model_source_path := ""
var wheel_model_source_path := ""
var vector_controls := {}

@onready var panel: PanelContainer = $SetupPanel
@onready var scroll: ScrollContainer = $SetupPanel/ScrollContainer
@onready var body_path_edit: LineEdit = $SetupPanel/ScrollContainer/VBoxContainer/BodyPathEdit
@onready var wheel_path_edit: LineEdit = $SetupPanel/ScrollContainer/VBoxContainer/WheelPathEdit
@onready var package_name_edit: LineEdit = $SetupPanel/ScrollContainer/VBoxContainer/PackageNameEdit
@onready var status_label: Label = $SetupPanel/ScrollContainer/VBoxContainer/StatusLabel
@onready var load_body_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/LoadBodyButton
@onready var load_wheels_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/LoadWheelsButton
@onready var use_builtin_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/UseBuiltInButton
@onready var reset_transform_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/ResetTransformButton
@onready var auto_detect_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/AutoDetectButton
@onready var save_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/SaveSceneButton
@onready var hide_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/HideButton
@onready var file_dialog: FileDialog = $FileDialog
@onready var body_offset_x: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyOffsetX
@onready var body_offset_y: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyOffsetY
@onready var body_offset_z: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyOffsetZ
@onready var body_scale_x: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyScaleX
@onready var body_scale_y: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyScaleY
@onready var body_scale_z: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyScaleZ
@onready var body_rotation_x: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyRotationX
@onready var body_rotation_y: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyRotationY
@onready var body_rotation_z: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/BodyRotationZ
@onready var wheel_offset_x: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelOffsetX
@onready var wheel_offset_y: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelOffsetY
@onready var wheel_offset_z: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelOffsetZ
@onready var wheel_scale_x: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelScaleX
@onready var wheel_scale_y: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelScaleY
@onready var wheel_scale_z: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelScaleZ
@onready var wheel_rotation_x: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelRotationX
@onready var wheel_rotation_y: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelRotationY
@onready var wheel_rotation_z: HSlider = $SetupPanel/ScrollContainer/VBoxContainer/TransformGrid/WheelRotationZ


func _ready() -> void:
	vehicle = get_node_or_null(vehicle_path)
	body_model_root = get_node_or_null(body_model_root_path) as Node3D
	wheel_model_root = get_node_or_null(wheel_model_root_path) as Node3D
	load_body_button.pressed.connect(openBodyFileDialog)
	load_wheels_button.pressed.connect(openWheelFileDialog)
	use_builtin_button.pressed.connect(useBuiltIn)
	reset_transform_button.pressed.connect(resetTransforms)
	auto_detect_button.pressed.connect(autoDetect)
	save_button.pressed.connect(saveVehicle)
	hide_button.pressed.connect(togglePanel)
	file_dialog.file_selected.connect(onFileSelected)
	file_dialog.current_dir = "res://"
	file_dialog.filters = PackedStringArray([
		"*.glb", "*.gltf", "*.fbx", "*.dae", "*.tscn"
	])
	package_name_edit.text = "my_vehicle"
	status_label.text = "Ready. Load body and wheel models separately."
	get_viewport().size_changed.connect(updateLayout)
	setupVectorControls()
	refreshVectorControls()
	updateLayout()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F2:
		togglePanel()


func updateLayout() -> void:
	if panel == null or scroll == null:
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var panel_width: float = min(360.0, max(280.0, viewport_size.x - 40.0))
	var panel_height: float = min(620.0, max(300.0, viewport_size.y - 40.0))
	var panel_x: float = max(20.0, viewport_size.x - panel_width - 20.0)
	panel.position = Vector2(panel_x, 20.0)
	panel.size = Vector2(panel_width, panel_height)
	scroll.custom_minimum_size = Vector2(
		max(0.0, panel_width - 20.0),
		max(0.0, panel_height - 20.0)
	)


func setupVectorControls() -> void:
	setupVectorControl("body_model_offset", 0, body_offset_x, -10.0, 10.0, 0.01)
	setupVectorControl("body_model_offset", 1, body_offset_y, -10.0, 10.0, 0.01)
	setupVectorControl("body_model_offset", 2, body_offset_z, -10.0, 10.0, 0.01)
	setupVectorControl("body_model_scale", 0, body_scale_x, 0.01, 10.0, 0.01)
	setupVectorControl("body_model_scale", 1, body_scale_y, 0.01, 10.0, 0.01)
	setupVectorControl("body_model_scale", 2, body_scale_z, 0.01, 10.0, 0.01)
	setupVectorControl("body_model_rotation", 0, body_rotation_x, -180.0, 180.0, 1.0)
	setupVectorControl("body_model_rotation", 1, body_rotation_y, -180.0, 180.0, 1.0)
	setupVectorControl("body_model_rotation", 2, body_rotation_z, -180.0, 180.0, 1.0)
	setupVectorControl("wheel_model_offset", 0, wheel_offset_x, -10.0, 10.0, 0.01)
	setupVectorControl("wheel_model_offset", 1, wheel_offset_y, -10.0, 10.0, 0.01)
	setupVectorControl("wheel_model_offset", 2, wheel_offset_z, -10.0, 10.0, 0.01)
	setupVectorControl("wheel_model_scale", 0, wheel_scale_x, 0.01, 10.0, 0.01)
	setupVectorControl("wheel_model_scale", 1, wheel_scale_y, 0.01, 10.0, 0.01)
	setupVectorControl("wheel_model_scale", 2, wheel_scale_z, 0.01, 10.0, 0.01)
	setupVectorControl("wheel_model_rotation", 0, wheel_rotation_x, -180.0, 180.0, 1.0)
	setupVectorControl("wheel_model_rotation", 1, wheel_rotation_y, -180.0, 180.0, 1.0)
	setupVectorControl("wheel_model_rotation", 2, wheel_rotation_z, -180.0, 180.0, 1.0)


func setupVectorControl(property: String, axis: int, spinbox: HSlider,
		minimum: float, maximum: float, step: float) -> void:
	if vehicle == null:
		return
	spinbox.min_value = minimum
	spinbox.max_value = maximum
	spinbox.step = step
	var vector: Vector3 = vehicle.get(property)
	spinbox.value = vector[axis]
	spinbox.value_changed.connect(
		func(value): setVectorProperty(property, axis, value)
	)
	vector_controls[property + "_" + str(axis)] = {
		"property": property,
		"axis": axis,
		"spinbox": spinbox,
	}


func setVectorProperty(property: String, axis: int, value: float) -> void:
	if vehicle == null:
		return
	var vector: Vector3 = vehicle.get(property)
	vector[axis] = value
	vehicle.set(property, vector)
	vehicle.call("rebuildVehicle")
	refreshVectorControls()


func refreshVectorControls() -> void:
	if vehicle == null:
		return
	for key in vector_controls:
		var entry: Dictionary = vector_controls[key]
		var property: String = entry["property"]
		var axis: int = entry["axis"]
		var spinbox: HSlider = entry["spinbox"]
		var vector: Vector3 = vehicle.get(property)
		spinbox.set_value_no_signal(vector[axis])


func openBodyFileDialog() -> void:
	pending_load_target = "body"
	file_dialog.popup_centered_ratio(0.7)


func openWheelFileDialog() -> void:
	pending_load_target = "wheel"
	file_dialog.popup_centered_ratio(0.7)


func onFileSelected(path: String) -> void:
	if pending_load_target == "wheel":
		loadWheelModel(path)
	else:
		loadBodyModel(path)


func loadBodyModel(path: String) -> void:
	body_path_edit.text = path
	loadModel(path, body_model_root, "body")


func loadWheelModel(path: String) -> void:
	wheel_path_edit.text = path
	loadModel(path, wheel_model_root, "wheel")


func loadModel(path: String, root: Node3D, target: String) -> void:
	if root == null:
		status_label.text = target.capitalize() + "ModelRoot is missing."
		return
	var resource := ResourceLoader.load(path)
	if resource == null:
		status_label.text = "Could not load: " + path
		return
	if not resource is PackedScene:
		status_label.text = "The selected resource is not a scene."
		return

	clearModelRoot(root)
	var model := (resource as PackedScene).instantiate()
	root.add_child(model)
	setOwnerRecursive(model, vehicle)
	if target == "body":
		body_model_source_path = path
	else:
		wheel_model_source_path = path
	status_label.text = target.capitalize() + " model loaded."
	vehicle.set("use_built_in_visual", false)
	vehicle.call("rebuildVehicle")
	refreshVectorControls()
	if target == "wheel":
		autoDetect()


func clearModelRoot(root: Node3D) -> void:
	for child in root.get_children():
		root.remove_child(child)
		child.queue_free()


func autoDetect() -> void:
	if vehicle == null:
		status_label.text = "Vehicle is missing."
		return
	vehicle.set("wheel_visual_paths", [])
	vehicle.set("auto_detect_wheels", true)
	vehicle.set("body_model_root_path", vehicle_body_root_path)
	vehicle.set("wheel_model_root_path", vehicle_wheel_root_path)
	vehicle.set("model_root_path", vehicle_body_root_path)
	vehicle.call("rebuildVehicle")
	refreshVectorControls()
	var visuals := vehicle.call("resolveWheelVisuals") as Array
	var found := 0
	for visual in visuals:
		if visual != null:
			found += 1
	status_label.text = "Auto-detected %d of 4 wheel nodes." % found


func useBuiltIn() -> void:
	if vehicle == null:
		status_label.text = "Vehicle is missing."
		return
	vehicle.set("use_built_in_visual", true)
	vehicle.call("createBuiltInVehicle")
	refreshVectorControls()
	status_label.text = "Built-in vehicle created. Tune it from the debug menu."


func resetTransforms() -> void:
	if vehicle == null:
		status_label.text = "Vehicle is missing."
		return
	vehicle.set("body_model_offset", Vector3.ZERO)
	vehicle.set("body_model_scale", Vector3.ONE)
	vehicle.set("body_model_rotation", Vector3.ZERO)
	vehicle.set("wheel_model_offset", Vector3.ZERO)
	vehicle.set("wheel_model_scale", Vector3.ONE)
	vehicle.set("wheel_model_rotation", Vector3.ZERO)
	vehicle.call("rebuildVehicle")
	refreshVectorControls()
	status_label.text = "Model transforms reset to offset 0, scale 1, rotation 0."


func saveVehicle() -> void:
	if vehicle == null:
		status_label.text = "Vehicle is missing."
		return
	var package_name := package_name_edit.text.strip_edges().replace(" ", "_")
	if package_name == "":
		package_name = "my_vehicle"
	var package_folder := "res://saved_vehicles/" + package_name
	if DirAccess.make_dir_recursive_absolute(package_folder) != OK:
		status_label.text = "Could not create package folder."
		return

	var controller_source := "res://generic_vehicle_system/generic_vehicle_controller.gd"
	var controller_dest := package_folder + "/generic_vehicle_controller.gd"
	if not copyFile(controller_source, controller_dest):
		status_label.text = "Could not copy the vehicle controller."
		return

	var body_dest := ""
	var wheel_dest := ""
	if body_model_source_path != "":
		body_dest = package_folder + "/body_model." + body_model_source_path.get_extension()
		if not copyFile(body_model_source_path, body_dest):
			status_label.text = "Could not copy the body model."
			return
	if wheel_model_source_path != "":
		wheel_dest = package_folder + "/wheel_model." + wheel_model_source_path.get_extension()
		if not copyFile(wheel_model_source_path, wheel_dest):
			status_label.text = "Could not copy the wheel model."
			return

	var original_script: Script = vehicle.get_script()
	var package_script: Script = ResourceLoader.load(controller_dest) as Script
	if package_script == null:
		status_label.text = "Could not load the packaged controller."
		return
	vehicle.set_script(package_script)
	setChildrenOwner(vehicle, vehicle)
	var packed := PackedScene.new()
	var pack_error := packed.pack(vehicle)
	if pack_error != OK:
		vehicle.set_script(original_script)
		status_label.text = "Could not pack vehicle: " + str(pack_error)
		return
	var scene_path := package_folder + "/vehicle.tscn"
	var save_error := ResourceSaver.save(packed, scene_path)
	vehicle.set_script(original_script)
	if save_error != OK:
		status_label.text = "Could not save scene: " + str(save_error)
		return

	rewriteScenePaths(
		scene_path, package_folder, package_name,
		body_model_source_path, body_dest,
		wheel_model_source_path, wheel_dest
	)
	writeReadme(package_folder, package_name)
	status_label.text = "Portable vehicle saved in " + package_folder


func copyFile(source_path: String, destination_path: String) -> bool:
	var source := FileAccess.open(source_path, FileAccess.READ)
	if source == null:
		return false
	var destination := FileAccess.open(destination_path, FileAccess.WRITE)
	if destination == null:
		source.close()
		return false
	destination.store_buffer(source.get_buffer(source.get_length()))
	source.close()
	destination.close()
	return true


func rewriteScenePaths(scene_path: String, package_folder: String, package_name: String,
		body_source: String, body_dest: String,
		wheel_source: String, wheel_dest: String) -> void:
	var file := FileAccess.open(scene_path, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var package_prefix := "res://saved_vehicles/" + package_name
	if body_source != "" and body_dest != "":
		text = text.replace(body_source, package_prefix + "/body_model." + body_source.get_extension())
	if wheel_source != "" and wheel_dest != "":
		text = text.replace(wheel_source, package_prefix + "/wheel_model." + wheel_source.get_extension())
	text = text.replace(
		"res://generic_vehicle_system/generic_vehicle_controller.gd",
		package_prefix + "/generic_vehicle_controller.gd"
	)
	file = FileAccess.open(scene_path, FileAccess.WRITE)
	if file:
		file.store_string(text)
		file.close()


func writeReadme(package_folder: String, package_name: String) -> void:
	var file := FileAccess.open(package_folder + "/README.txt", FileAccess.WRITE)
	if file == null:
		return
	file.store_string(
		"Portable Generic Vehicle Package\n"
		+ "Folder: " + package_name + "\n\n"
		+ "Copy this entire folder into a new Godot project.\n"
		+ "Instantiate vehicle.tscn in that project.\n"
		+ "The controller script and model files are included in this folder.\n"
	)
	file.close()


func setOwnerRecursive(node: Node, owner: Node) -> void:
	node.owner = owner
	for child in node.get_children():
		setOwnerRecursive(child, owner)


func setChildrenOwner(node: Node, owner: Node) -> void:
	for child in node.get_children():
		child.owner = owner
		setChildrenOwner(child, owner)


func togglePanel() -> void:
	if panel:
		panel.visible = not panel.visible
