# Fold & Fly

Fold a paper plane, launch it over the islands and steer through a trail of coins. The closer your folds land to the target rings, the farther you fly.

## Play in Xogot

1. Download the project ZIP and extract it in Files, or clone this repository into a new folder.
2. In Xogot, import the folder containing `project.godot` and let the assets finish importing.
3. Press **Play**, then tap **Fold plane**. The game supports portrait and landscape. On a computer you can use the mouse.

Start each drag on the orange dot. Pull it toward the green ring and lift your finger when the percentage looks good. **Undo** lets you retry any fold before launch. The game scores your release before aligning the next crease.

Tap **Launch!** and hold anywhere in the sky to climb. Release to dive. Your folds determine range and your steering determines which bonus coins you collect. Each pickup pays two extra coins. Tap the pause button to take a break.

## Build a better plane

- **Shop** upgrades copy paper to premium bond, cardstock, carbon paper and steel foil. The ruler widens the perfect zone. The crease press reduces penalties for misses. Folding lines add a crosshair and magnetic snap.
- **Blueprints** teaches the five-fold Skywing, six-fold Comet and eight-fold Paper Reactor. Learning a plane selects it. You can switch back to any plane you own.
- **Paper Reactor** adds up to 80% range based on the accuracy of its eight folds. Install it once, then tap the boost control before launching to turn it on or off. Refolding keeps your highest power.
- A boosted launch burns five spare sheets. Every landing returns two sheets, or three for at least 90% accuracy. You can also buy a 15-sheet pack. Ordinary flights are always free, even at zero sheets.

Records, coins, sheet supply, tools, blueprints, reactor and settings save locally in `user://fold_and_fly.cfg`. A flight in progress ends if you close the game. All purchases use coins earned in the game.

## Development

Godot 4, GDScript and the Compatibility renderer. All assets are bundled. No extensions, accounts or network connection are needed for play. The opening scene draws at runtime.

```sh
godot --headless --import
godot --headless --script res://tests/test.gd
godot
```

The test suite checks fold geometry, touch interactions, undo, flight range, bonus coins, upgrades, saving and reactor fuel. It uses a separate temporary save. Tested in desktop Godot 4.3 and 4.7.2 with simulated touch input.

The entry point is [game.gd](scripts/game.gd). [folds.gd](scripts/folds.gd) defines the shapes, [progress.gd](scripts/progress.gd) handles upgrades and saves, and [flight.gd](scripts/flight.gd) controls steering and rewards.

## Credits

Made with [Godot](https://godotengine.org/license/). The scenery and planes use original vector artwork and the sound effects are synthesized in GDScript. [Lilita One](fonts/LilitaOne-OFL.txt) and [Nunito](fonts/Nunito-OFL.txt) are distributed under the SIL Open Font License. Nunito is bundled as a static weight from the variable font.
