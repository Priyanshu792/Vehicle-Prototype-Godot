# Generic Vehicle System

This folder contains a reusable Godot 4 raycast vehicle controller.

## Import a vehicle

1. Import your `.glb`, `.gltf`, `.fbx`, or `.dae` model.
2. Add the imported scene as a child of `Vehicle/ModelRoot`.
3. Name the wheel nodes so the controller can find them:
   - `Wheel_FL` or `FrontLeft`
   - `Wheel_FR` or `FrontRight`
   - `Wheel_RL` or `RearLeft`
   - `Wheel_RR` or `RearRight`
4. Open `vehicle_system.tscn` and adjust the exported properties on `Vehicle`.

The controller searches `ModelRoot` recursively. If the names do not match, set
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
