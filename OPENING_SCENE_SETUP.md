# Opening Scene Setup

The `prototype-3d` branch now starts at `res://scenes/ui/main_menu.tscn`.

## Included
- Home menu with New Game, Continue, and Quit.
- New Game opens `res://chapters/opening_scene.tscn`.
- Opening dialogue is stored in `res://dialogue/opening.dialogue`.
- When the Nathan Hoad Dialogue Manager autoload is available at `/root/DialogueManager`, the opening resource is passed to `show_dialogue_balloon(resource, "start")`.
- When the addon is not present, a built-in fallback presents the same lines so the opening can still be tested.
- When the opening dialogue ends, progress is saved to `user://savegame.save` and the existing apartment scene is loaded.
- Continue is enabled after the opening has been completed.

## Dialogue Manager
The repository did not contain the Dialogue Manager addon files when this branch was inspected. To use the addon's dialogue balloon, make sure the Nathan Hoad Dialogue Manager addon is installed in this Godot project and its autoload singleton is enabled with the name `DialogueManager`.

The dialogue resource is at `res://dialogue/opening.dialogue`. The opening script checks for the autoload at runtime; it does not hard-reference the singleton in GDScript, so the project can still open without the addon and use the fallback.

## Controls
- Click New Game to begin.
- Click Continue after completing the opening.
- During the fallback dialogue, click Continue or press Enter/Space to advance.
- Press Escape to return to the home menu during the fallback sequence.

## Validation
These files were committed through GitHub. The Godot editor/runtime was not available in the authoring environment, so import and runtime testing still need to be performed in Godot 4.6.
