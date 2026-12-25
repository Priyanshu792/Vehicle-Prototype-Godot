# Generic Vehicle System

This project opens the reusable vehicle builder by default.

## Start here

1. Open `generic_vehicle_system/vehicle_system.tscn`.
2. Run the project.
3. Press `F2` to open the vehicle setup panel.
4. Load a body model and a separate wheel model.
5. Auto-detect the four wheels.
6. Use the transform controls to fix offsets, scale, and rotation.
7. Save a portable vehicle package.

The debug menu is available with `F1`. It shows live vehicle data and tuning
sliders.

## Editor feedback

Open `vehicle_system.tscn` in the Godot editor. The vehicle controller is a
`@tool` script, so wheel positions, steering, and raycast preview lines update
live while you edit. Use `editor_steer`, `show_editor_rays`, and
`show_editor_wheel_alignment` in the Inspector.

## Project layout

- `generic_vehicle_system/` - reusable controller, setup UI, debug UI, and scene.
- `legacy_demo/` - the earlier single-car demo kept for reference.
- `assets/` - project icon and shared assets.

The project is configured for resizable windows, 1280x720 default size, and
canvas-item stretching so the menus continue to work at different resolutions.

Saved packages are written to `saved_vehicles/<name>/`. Copy that complete
folder into another project and instantiate `vehicle.tscn`; the controller
script and model files are included.
