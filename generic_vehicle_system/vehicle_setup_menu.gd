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

@onready var panel: PanelContainer = $SetupPanel
@onready var scroll: ScrollContainer = $SetupPanel/ScrollContainer
@onready var body_path_edit: LineEdit = $SetupPanel/ScrollContainer/VBoxContainer/BodyPathEdit
@onready var wheel_path_edit: LineEdit = $SetupPanel/ScrollContainer/VBoxContainer/WheelPathEdit
@onready var save_path_edit: LineEdit = $SetupPanel/ScrollContainer/VBoxContainer/SavePathEdit
@onready var status_label: Label = $SetupPanel/ScrollContainer/VBoxContainer/StatusLabel
@onready var load_body_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/LoadBodyButton
@onready var load_wheels_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/LoadWheelsButton
@onready var auto_detect_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/AutoDetectButton
@onready var save_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/SaveSceneButton
@onready var hide_button: Button = $SetupPanel/ScrollContainer/VBoxContainer/HideButton
@onready var file_dialog: FileDialog = $FileDialog


func _ready() -> void:
	vehicle = get_node_or_null(vehicle_path)
	body_model_root = get_node_or_null(body_model_root_path) as Node3D
	wheel_model_root = get_node_or_null(wheel_model_root_path) as Node3D
	load_body_button.pressed.connect(openBodyFileDialog)
	load_wheels_button.pressed.connect(openWheelFileDialog)
	auto_detect_button.pressed.connect(autoDetect)
	save_button.pressed.connect(saveVehicle)
	hide_button.pressed.connect(togglePanel)
	file_dialog.file_selected.connect(onFileSelected)
	file_dialog.current_dir = "res://"
	file_dialog.filters = PackedStringArray([
		"*.glb", "*.gltf", "*.fbx", "*.dae", "*.tscn"
	])
	save_path_edit.text = "res://generic_vehicle_system/saved_vehicle.tscn"
	status_label.text = "Ready. Load body and wheel models separately."
	get_viewport().size_changed.connect(updateLayout)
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
	status_label.text = target.capitalize() + " model loaded."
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
	var visuals := vehicle.call("resolveWheelVisuals") as Array
	var found := 0
	for visual in visuals:
		if visual != null:
			found += 1
	status_label.text = "Auto-detected %d of 4 wheel nodes." % found


func saveVehicle() -> void:
	if vehicle == null:
		status_label.text = "Vehicle is missing."
		return
	var path := save_path_edit.text.strip_edges()
	if path == "":
		path = "res://generic_vehicle_system/saved_vehicle.tscn"
	if not path.begins_with("res://"):
		path = "res://generic_vehicle_system/" + path

	setChildrenOwner(vehicle, vehicle)
	var packed := PackedScene.new()
	var pack_error := packed.pack(vehicle)
	if pack_error != OK:
		status_label.text = "Could not pack vehicle: " + str(pack_error)
		return
	var save_error := ResourceSaver.save(packed, path)
	if save_error != OK:
		status_label.text = "Could not save scene: " + str(save_error)
		return
	status_label.text = "Saved vehicle scene: " + path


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
