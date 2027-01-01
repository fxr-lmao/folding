# Please Remain Flat

You are Specimen 07, a paper cutout trying to escape the Department of Dimensional Compliance. Move through a 3D facility, turn edge-on to disappear, and fold yourself at the scarf to slide under machinery.

## Play on iPad

Clone or download this repository, open the folder with `project.godot` in Xogot and press Play. Use landscape orientation. All geometry, textures and audio are included. No plug-ins or accounts are needed to run the game.

- Drag the left stick to walk. You can also start a drag anywhere in the lower left part of the screen.
- Tap **EDGE** to turn sideways and **FOLD** to fold down. Tap **STAND** to return to normal speed.
- Match the door number to the one on your display. Hold the stick forward as the doors slide open. Your pose carries over. Step on gold plates to lower bridges.
- Watch the room and listen. If something catches you, the death screen gives you a clue. The Field Guide keeps those clues between runs. Open it from the title screen or pause menu.

Keyboard controls are WASD or arrows, Q for Edge, E or Space for Fold and P or Escape to pause. Mouse drags and clicks work too.

## Two ways to escape

**Begin Escape** takes you through 20 doors in four wings. Each wing starts a checkpoint. A retry restores the time and cranes you had when you entered that wing. Resume from the title screen after reaching door 06, 11 or 16. To set a clean time, finish without using a checkpoint. Collect a crane behind every door for a different ending.

**Night Shift** gives you one life and 100 randomized doors. Start with 45 seconds and earn seven per exit and five per crane, up to a minute. Use Replay File on the results screen to run the same route again.

Checkpoints, settings and records stay on the device. Browser storage is separate from Xogot and may be unavailable in private browsing. The game includes sudden sounds, blinking lights and jump scares. Use Settings to adjust sound, enable reduced motion or switch off jump scares.

## Building

Tested with Godot 4.7.2, GDScript and the Compatibility renderer. For a web build, install matching Godot export templates. Run from this folder.

```sh
godot --headless --import
godot --headless --script test.gd
mkdir -p ../web
godot --headless --export-release Web ../web/index.html
python3 -m http.server 3000 --directory ../web
```

Visit http://localhost:3000 in a browser with WebGL 2. The export is single-threaded. Serve the entire folder over HTTP or HTTPS. The Web ZIP can also be uploaded as a browser game with index.html at its root.

## Credits

Original game concept and direction developed with the player. Codex assisted with design, programming, tests, procedural geometry, vector artwork, shaders and synthesized effects. The intercom uses AI-generated speech from OpenAI Sound with additional filtering and delay.

Anton and IBM Plex Mono are distributed under the SIL Open Font License. See the [Anton license](fonts/anton-OFL.txt) and [IBM Plex license](fonts/ibmplexmono-OFL.txt). Built with [Godot](https://godotengine.org/license/).
