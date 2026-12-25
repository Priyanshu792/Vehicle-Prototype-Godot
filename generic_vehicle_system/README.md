# Generic Vehicle System

This folder contains a reusable Godot 4 raycast vehicle controller.

## Import a vehicle

1. Import your body `.glb`, `.gltf`, `.fbx`, `.dae`, or `.tscn` model.
2. Import your wheel `.glb`, `.gltf`, `.fbx`, `.dae`, or `.tscn` model separately.
3. Add the body scene under `Vehicle/BodyModelRoot`.
4. Add the wheel scene under `Vehicle/WheelModelRoot`.
5. Name the wheel nodes so the controller can find them:
   - `Wheel_FL` or `FrontLeft`
   - `Wheel_FR` or `FrontRight`
   - `Wheel_RL` or `RearLeft`
   - `Wheel_RR` or `RearRight`
6. Open `vehicle_system.tscn` and adjust the exported properties on `Vehicle`.

The controller searches `WheelModelRoot` recursively. If the names do not match, set
`wheel_visual_paths` to the four wheel nodes in this order:

1. Front left
2. Front right
3. Rear left
4. Rear right

## Vehicle settings

Set the following values in the Inspector:

- `vehicle_mass`
- `center_of_mass_offset`
- `body_width`, `body_length`, `body_height`
- `track_width`
- `front_axle_position`, `rear_axle_position`
- `mount_height`
- `wheel_radius`, `wheel_mass`
- `suspension_travel`, `spring_rate`, `damper_rate`
- `tire_longitudinal_peak_grip`, `tire_lateral_peak_grip`
- `max_brake_torque`, `max_handbrake_torque`
- `max_engine_torque`, `idle_rpm`, `max_rpm`
- `front_drive_share`, `rear_drive_share`
- `gear_ratios`, `reverse_ratio`, `final_drive_ratio`
- `engine_inertia`, `limited_slip`
- `front_anti_roll_rate`, `rear_anti_roll_rate`
- `surface_grip`, `surface_rolling_resistance`

The wheel nodes are visual pivots. The controller moves them from the suspension
ray, steers the front pair, and rotates the wheel meshes. If a wheel node is itself
a `MeshInstance3D`, the controller uses that mesh directly. If it is a pivot, it
looks for child nodes named `WheelMesh` and `RimMesh`.

## Controls

- `W`: throttle
- `R`: reverse
- `S`: brake
- `A/D`: steer
- `Space`: handbrake
- Right mouse drag: orbit camera
- Mouse wheel: zoom
- `Q/E`: keyboard camera orbit
- `C`: reset camera
- `F1`: show/hide the on-screen debug menu

The debug menu displays live speed, rpm, gear, wheel contact, slip, traction,
and input values. It also exposes tuning sliders for the most useful vehicle
properties. The complete menu layout lives in `debug_menu.tscn`, so it can be
edited directly in the Godot editor. `debug_menu.gd` only reads and changes
the values.

## Visual setup

Run `vehicle_system.tscn`. The setup panel appears beside the debug menu:

- Use **Use Built-in Vehicle** to create a procedural car with no imported files.
- Choose a body `.glb`, `.gltf`, `.fbx`, `.dae`, or `.tscn` model.
- Choose a wheel `.glb`, `.gltf`, `.fbx`, `.dae`, or `.tscn` model.
- Load the body into `Vehicle/BodyModelRoot`.
- Load the wheels into `Vehicle/WheelModelRoot`.
- Auto-detect wheel nodes named `FL`, `FR`, `RL`, or `RR`.
- Set the save path and save a reusable vehicle scene.
- Use the transform controls to correct body/wheel offset, scale, and rotation.

The built-in mode is the fastest way to tune body size, wheel size, axle
positions, suspension, tires, engine, gearbox, and assists. It is generated
from the current Inspector and debug-menu values.

Saving creates `saved_vehicles/<name>/` with `vehicle.tscn`, a copied
controller script, and copied body/wheel model files. Copy that complete folder
to another project and instantiate `vehicle.tscn`.

Press `F2` to show or hide the setup panel. The setup layout is in
`vehicle_setup_menu.tscn`; `vehicle_setup_menu.gd` only loads, detects, and
saves.

## Editor live feedback

The controller is a `@tool` script. In the Godot editor it updates wheel
positions, steering angles, and four raycast preview lines without running the
game. Use `editor_steer` to test alignment, and enable `show_editor_rays` and
`show_editor_wheel_alignment` in the Inspector.
