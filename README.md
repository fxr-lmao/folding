# Please Remain Flat

A short third-person horror prototype for Xogot on iPad. A paper specimen has ten doors to reach before the department finishes its inspection.

## Play
Open the repository folder containing project.godot in Xogot and press Play in landscape. All rooms, lighting and sound cues are generated locally. No add-ons are needed.

Drag the left stick to move to the numbered door. Walk around the ends of the low barriers. When a warning appears, tap the matching pose before the bar runs out. Stay in that pose until the warning clears. Tap the same button again to stand.

| Signal | Response | Keyboard |
|---|---|---|
| Red eye and high trill | EDGE | Q |
| Amber press and low rumble | FOLD | E |

Desktop players can use Enter and the arrow keys. A completed run saves your fastest time on the device.

## Development
Godot 4, Compatibility renderer. Run `godot --headless --import` then `godot --headless --script test.gd` to check the game logic.
