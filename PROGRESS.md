# Build 04

The reception office introduces both poses and the first passkey before the timer starts. Every run begins there. Once the run starts, one monster appears every five or six doors. A shuffled pool deals all six before repeating.

The game prepares each room in small batches, keeps the previous one until the camera has cleared the door and removes it. The editor scene is intentionally sparse. Run the project to see the generated architecture.

## Source guide

| File | Responsibility |
| --- | --- |
| route.gd | Seeded layouts, attack spacing and decor |
| facility.gd | Movement, damage, loot, audio, run clock and records |
| paper.gd | Articulated cutout |
| world.gd | Connected rooms, door readers, threats, animated partitions and ending |
| interiors.gd and geometry.gd | Office, workstations, machinery, props and batched meshes |
| hud.gd | Touch controls, menus, health, splits and Field Guide |
| walls.gdshader, atmosphere.gdshader and film.gdshader | Lighting, materials and damage effects |
| breach.gdshader | Six animated jump scares |
| test.gd | Playthroughs and regression tests |

## Checks

The Godot test suite samples 200 Night Shift routes for encounter spacing and monster variety. It drives three seeds through both modes for 360 doors, collecting every Story crane. It exercises 90 moving reactions at 20, 30 and 60 Hz, along with health, one-use decoys, desk searches, locked doors, daily routes, replay splits, timeout and pause. Chromium touch emulation covers the reception counter, cabinet slot and first passkey. Physical iPad testing remains for Safari audio, Xogot, multi-touch feel and performance.
