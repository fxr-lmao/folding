# Build 02

- Story has 20 doors across Intake, The Press, Archives and Restoration. Night Shift reuses ten room patterns over 100 randomized doors. Layout order, exits, obstacles and warnings use the run seed.
- The Eye, the Press, Carbon and the ink flood have separate responses. Watchers at the edges of rooms are harmless.
- Scene construction is procedural. Play the project to see the environment. The main scene is intentionally sparse in the editor.

## Source guide

| File | Responsibility |
| --- | --- |
| facility.gd | Run generation, player movement, survival rules, input, audio, checkpoint and record storage |
| paper.gd | Articulated paper character |
| geometry.gd and world.gd | Batched meshes, room layouts, props, bridge and ending animation |
| hud.gd | Menus, responsive touch targets, field guide and results |
| walls.gdshader, atmosphere.gdshader and film.gdshader | Lighting, floor, coating and printed textures |
| test.gd | Scripted controls, failure cases, checkpoint, replay and full routes |

## Checks

Desktop Godot and Chromium with touch emulation. Three seeds exercise both modes by steering through 360 doors. Full story tests route to every crane. Device checks remain for iPad Safari audio unlock, multi-touch feel, Xogot compatibility and frame rate during long Night Shifts.
