# Please Remain Flat

You are Specimen 07, a paper cutout trying to escape the Department of Dimensional Compliance. Move through a 3D facility, turn edge-on to disappear, and fold yourself at the scarf to slide under machinery.

## Play on iPad

Clone or download this repository, open the folder with `project.godot` in Xogot and press Play. Use landscape orientation. All geometry, textures and audio are included. No plug-ins or accounts are needed to run the game.

- Drag the left stick to walk. You can also start a drag anywhere in the lower left part of the screen.
- Tap **EDGE** to turn sideways and **FOLD** to fold down. Tap **STAND** to return to normal speed.
- Reception is untimed. Get past the counter and the cabinets, then approach the gold marker. Tap **SEARCH** to take the passkey. Walk around the desk to reach the exit. The clock starts as you enter room 02.
- Search marked desks for keys, medkits and a temporary speed boost. One passkey opens the exit in the room where you found it. Each drawer opens once.
- When the doors have identical numbers, watch the signs and readers. A false door can damage you once. Step on gold plates to lower bridges.
- You have three sheets of health. A hit tears one sheet and a medkit restores one, up to three. A monster hit adds its clue to the Field Guide. Lose all three sheets and the run ends.

Use WASD or the arrows to walk, Q for Edge, E or Space for Fold, F to search and P or Escape to pause. Mouse drags and clicks work too.

## Choose a route

**Begin Escape** rolls a new 20-door route. Recover all 20 cranes for a different ending.

**Daily File** sets one 20-door layout per UTC date. Practice a route and try to beat your best time for the day.

**Night Shift** takes you through 100 doors. The clock starts at 45 seconds when you leave reception. Every timed exit adds seven seconds and each crane after reception adds five, up to a minute. Running out of time ends the shift.

All three modes start at reception every time. **Replay File** repeats the route. After you finish, later attempts compare your time at each door with your best finish on that route. Green splits mean you're on pace or ahead. The device keeps splits for up to twelve routes.

The game saves records, settings and Field Guide notes locally. Build 04 discards older wing checkpoints. Browser storage is separate from Xogot and may be unavailable in private browsing. The game includes sudden sounds, blinking lights and jump scares. Use Settings to adjust sound, enable reduced motion or switch off jump scares.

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
