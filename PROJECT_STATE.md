# PROJECT STATE - Daily Life as a Dead Body Examiner

Engine: Godot 4.6.3, GDScript, Jolt Physics, Forward+. Target: Windows PC, keyboard and mouse. All player-facing text is English.

Note: no PROJECT\_STATE.md was present in the repository snapshot used for Milestone 2, so this file was written
from scratch. The Milestone 1 section is reconstructed from the code. Merge with any existing copy.

## Milestone status

|Milestone|Status|
|-|-|
|1 Playable foundation|Complete (confirmed by the project owner)|
|2 Morgue environment|Implemented. NOT yet confirmed in the Godot editor by the project owner (see "Verification")|
|3 to 7|Not started|

## Milestone 1 systems (unchanged except where noted)

* `scripts/player/player\\\_controller.gd`: first-person capsule player, WASD, mouse look, interaction ray.
* `scripts/interaction/`: `Interactable` base class, `DoorInteractable`, `InteractionDetector`.
* `scripts/ui/`: `InteractionHud` (crosshair, prompt, message line), `PauseMenu` (resume, sensitivity, quit).
* `scripts/core/`: `GameSettings` (saved to user://settings.cfg), `InputBindings` (actions registered in code).
* `scripts/main/main.gd`: entry point. Modified in Milestone 2 to load the morgue scene instead of `TestEnvironment`.
* `scripts/main/test\\\_environment.gd`: the Milestone 1 test level. Kept, now unused.

## Milestone 2: what exists

Scene: `scenes/morgue/morgue.tscn` (root script `MorgueEnvironment`). Geometry is built in code from
`MorgueLayout` (`scripts/environment/morgue\\\_layout.gd`), the same approach as Milestone 1.

Floor plan (metres, +X east, -Z north). Player spawns in the entrance lobby facing north.

* Entrance lobby (locked outside door) -> Reception and body intake (locked ambulance bay door)
* Hallway east from reception: exam room and cold storage on the north side; office and administration on the south side
* Office <-> administration connecting door
* Restricted service door at the east end of the hallway (locked)

Rooms and props: see the builders. Every prop listed below uses the Milestone 1 `Interactable` system.

* Office: desk, old computer, landline telephone, two-way radio (faint static), paperwork, note, desk lamp (toggle),
old handgun (inspect only, stays on the desk), two filing cabinets, wall clock (shows 11:48 PM), security monitor, light switch.
* Exam room: examination table, examination lamp (toggle), transport trolley, two medical cabinets, hand-wash station,
X-ray viewer, instrument shelf, stool, waste bin, light switch.
* Cold storage: 18 drawers (banks A and B, labelled A-01..A-12 and B-01..B-06, each opens and closes), temperature panel,
refrigeration unit, light switch.
* Reception/intake: reception counter and visitor log, intake desk and register, floor-marked intake zone, bench.
* Lobby: notice board, wet-floor sign, exit sign.
* Hallway: flickering fluorescent lights, door plates, fire extinguisher, restricted-door sign.
* Administration: records desk, photocopier, forms rack, archive shelves, coffee machine, light switch.
* Doors: 10 total; 7 open and close, 3 are locked with an explanatory message (entrance, ambulance bay, service).

Audio (all generated at runtime): fluorescent hum, ventilation, rain near the two outside doors, distant hospital rumble,
occasional distant thump, radio static, refrigeration hum, door, drawer and switch sounds.

## File map (Milestone 2)

* `scripts/environment/`: `morgue\\\_layout`, `morgue\\\_materials`, `morgue\\\_kit` (shared helpers and asset-replacement hook),
`morgue\\\_environment`, room builders (`intake\\\_area\\\_`, `hallway\\\_`, `exam\\\_room\\\_`, `cold\\\_storage\\\_`, `office\\\_`, `admin\\\_area\\\_builder`),
`fluorescent\\\_fixture`, `light\\\_switch`, `morgue\\\_door`, `storage\\\_drawer`, `wall\\\_clock`.
* `scripts/audio/`: `procedural\\\_audio`, `morgue\\\_ambience`.
* `tests/morgue\\\_environment\\\_check.gd`: headless structural check.
* `assets/README.md`: how to replace placeholders with real models and audio.

## Verification

Run by the assistant in a Linux sandbox with Godot 4.6 headless (no display, no audio device, no GPU):
`tests/morgue\\\_environment\\\_check.gd` passed: all doors and listed props exist, 18 drawers, every interactable has
collision and a mesh, unlocked doors open, locked doors stay shut and show a message, drawers slide out and back,
a player-sized capsule can walk through every room, and the locked doors, outer walls and drawer banks block it.
Scripts produced no errors or warnings in that run.

NOT verified (needs a human in the editor or a build):

* How anything looks: lighting brightness, steel and wall materials, fog, label readability, shadows and light leaking.
* How anything sounds: relative loudness and the quality of the generated sounds.
* Feel: interaction reach and prompts in the real player, door swing feel, drawer opening when the player stands close.
* Performance on real hardware (about 830 nodes, 415 meshes, 11 omni lights and 1 spot light, all omni lights cast shadows).
* The modified `main.gd` (it depends on Milestone 1 scripts that were not part of the sandbox run).
* The real player controller and HUD in the morgue.

## Known limitations and risks

* Placeholder box geometry and runtime textures. Replacement workflow is in `assets/README.md`.
* If the player stands right in front of a cold-storage drawer while opening it, the drawer collision may nudge the player back.
* The wet-floor sign, stool, chair and other small props have simple box collision.
* The computer, telephone, radio, security monitor and similar props only show inspect text. Their real functions arrive in later milestones.
* The entrance, ambulance bay and service doors are locked; `MorgueDoor.unlock()` exists for later milestones.
* The `.uid` files for the new scripts were generated by Godot 4.6 in the sandbox and are included. Commit them with the scripts. Your existing `.uid` files are unchanged.

## Next: Milestone 3 (case management)

Anchors already available in `MorgueLayout`: `INTAKE\\\_ZONE\\\_CENTER`, `EXAM\\\_TABLE\\\_POSITION`, `TROLLEY\\\_PARK\\\_POSITION`, `DESK\\\_POSITION`.
`ExamRoomBuilder.build\\\_trolley()` is reusable for spawning intake trolleys. `WallClock.set\\\_time()` can drive the shift clock.

