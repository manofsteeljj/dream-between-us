# Dreams Between Us — 3D prototype

This branch keeps the existing Godot 4.6 3D project and adds a third-person camera setup.

## Controls
- WASD / Arrow keys: move
- Mouse: rotate Justin and the camera
- Space / UI Accept: jump
- Escape: release the mouse
- Click the game window: recapture the mouse

## What changed
- Updated `apartment/code/justin.gd` with camera-relative movement, gravity, jumping, mouse look, and cursor controls.
- Updated `apartment/aparment.tscn` with a camera pivot and third-person camera position.
- Existing apartment geometry, dream door, and world scene are retained.

## Run
Open the project in Godot 4.6 and run the existing main scene. Click the game window to capture the mouse. Use Escape to release it.

Justin's capsule mesh remains a temporary placeholder for the final character model.
