# Build 03

- Doors now open onto the next section of one continuous corridor. Movement, pose and camera tracking continue through the opening. The game builds the next room in batches and removes the last one once the camera is clear.
- Inspections can happen while you move. The room and its sounds give the clues. Some later rooms have a second rush.
- Each of the four threats has its own jump scare and leaves a permanent Field Guide note the first time it catches you. Reduced motion keeps the lighting cues steady. Jump scares have a separate switch.
- Story has 20 doors across Intake, The Press, Archives and Restoration. Night Shift reuses ten room patterns over 100 randomized doors. Layout order, exits, obstacles and warnings use the run seed.
- Scene construction is procedural. Play the project to see the environment. The main scene is intentionally sparse in the editor.

## Source guide

| File | Responsibility |
| --- | --- |
| facility.gd | Run generation, player movement, survival rules, input, audio, checkpoint and record storage |
| paper.gd | Articulated paper character |
| geometry.gd and world.gd | Batched meshes, connected rooms, props, lighting cues and ending animation |
| hud.gd | Menus, responsive touch targets, field guide and results |
| walls.gdshader, atmosphere.gdshader and film.gdshader | Lighting, floor, coating and printed textures |
| breach.gdshader | Four animated jump scares |
| test.gd | Scripted controls, failure cases, checkpoint, replay and full routes |

## Checks

Godot tests drive the player through 360 doors across three seeds in both modes. They check movement and camera continuity, room cleanup, second attacks, retries and every crane in Story. Another 36 tests check moving responses at 20, 30 and 60 Hz. Chromium touch emulation covers walking into the second room and changing pose with another finger. Device checks remain for iPad Safari audio unlock, multi-touch feel, Xogot compatibility and frame rate during long Night Shifts.
