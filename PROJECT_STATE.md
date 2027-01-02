# PROJECT STATE - Daily Life as a Dead Body Examiner

Engine: Godot 4.6.3, GDScript, Jolt Physics, Forward+. Target: Windows PC, keyboard and mouse. All player-facing text is English.

## Milestone status

| Milestone | Status |
|-|-|
| 1 Playable foundation | Complete (confirmed by the project owner) |
| 2 Morgue environment | Implemented. Not yet confirmed in the Godot editor by the project owner |
| 3 Case management and Case 01 | Implemented and headless-tested (89 checks pass). NOT yet played in the Godot editor (see "Verification") |
| 4 to 7 | Not started |

## Milestone 3: what exists

One shared framework drives every case. A case is a `CaseData` configuration in `CaseLibrary`; only Case 01 exists.

Case flow (19 tasks, in `CaseLibrary._case_01()`):
take case file -> check wristband, check body tag -> compare identity (on the paper case file, Tab) -> sign intake register ->
wheel trolley to the examination room -> move body onto the table -> examine face, clothing, general appearance ->
record findings (computer) -> review medical verification (computer) -> call family contact (telephone) ->
approve family request (computer) -> complete case (computer, status Completed) -> request storage assignment (radio, manager gives drawer A-06) ->
move body back onto the trolley -> wheel trolley to cold storage -> open drawer A-06 and move the body in (case closed).

Rules: a task is available only when its `after` tasks are done. Wrong identity verdicts and unsupported findings are rejected with an explanation
(they cost nothing). The case is closed by the task flagged `closes_case`. Statuses: Pending, Under Review, Verification Required, Completed, Emergency Hold.
The status is Completed after "complete case"; the case is closed (archived, next case unlocked) after the body is stored.

Next case: `CaseManager.next_index` is advanced and `next_case_unlocked(index)` is emitted only when `CaseLibrary.get_case(next_index)` exists.
Nothing connects to that signal yet. Milestone 4 connects it to `CaseManager.queue_arrival()`.

Physical parts: the morgue props are found by name and given case behaviour by `CaseWorld` (no morgue builder was edited):
`Computer`, `Telephone`, `TwoWayRadio`, `IntakeRegister`, `ExamTable`, `TransportTrolley` (template), drawer `DrawerA06`, doors `IntakeDoor`, `ExamRoomDoor`, `ColdStorageDoor`.
If you rename one of these props, update `CaseWorld`.

Trolley movement is a scripted glide along waypoints (hallway doors are opened automatically), not physics pushing.
Stored bodies are hidden when their drawer is closed, because the Milestone 2 drawer trays are shorter than a body.

## Milestone 1 and 2 systems

* `scripts/player/player_controller.gd`: first-person capsule player, WASD, mouse look, interaction ray.
* `scripts/interaction/`: `Interactable`, `DoorInteractable`, `InteractionDetector`.
* `scripts/ui/`: `InteractionHud`, `PauseMenu`.
* `scripts/core/`: `GameSettings`, `InputBindings` (Milestone 3 added the `case_file` action on Tab).
* `scripts/environment/`: the morgue (layout, materials, kit, room builders, fixtures, doors, drawers, clock). See `assets/README.md` for replacement.
* `scripts/audio/`: `ProceduralAudio` (Milestone 3 added radio_chirp, phone_ring, computer_beep, paper_rustle, trolley_roll), `MorgueAmbience`.
* `scripts/main/main.gd`: entry point. Milestone 3 builds the case systems and locks player input while a full-screen UI is open.
* `scripts/main/test_environment.gd`: Milestone 1 test level, unused.

## Milestone 3 file map

* `scripts/cases/`: `case_types` (enums, text), `case_data`, `case_library` (Case 01 and the shift intro), `case_event_logic` (default radio events; subclass per case),
`case_manager` (state, gating, validation, signals), `case_world` (3D hookup), `case_trolley`, `body_actor`, `case_props`.
* `scripts/dialogue/radio_system.gd`: subtitled manager radio and phone dialogue queue.
* `scripts/ui/`: `ui_kit` (old software look), `ui_focus`, `case_hud` (objective, status, subtitles, computer notifications),
`case_file_view`, `case_file_overlay` (paper case file, Tab), `computer_ui` (Case File, Findings, Verification, Family Request, Close Case, Messages).
* `tests/case_management_check.gd`: headless check.

## Controls

WASD move, mouse look, E or left click interact, Tab case file (after picking it up), Esc pause or close the computer/case file.

## Verification

Run by the assistant with Godot 4.6.3 headless: `godot --headless --path . -s res://tests/case_management_check.gd` passed all 89 checks, twice in a row.
It plays Case 01 through the real prop interactions, the real UI buttons, the trolley route, the drawer and the next-case unlock, and it confirms the task order has no dead end.
The sandbox did NOT contain the real morgue builders, player controller, HUD or pause menu (the repository was not available), so it used a minimal stand-in morgue
with the same prop names. `main.gd` was compile-checked and run for 120 frames against stand-ins.

NOT verified (needs a human in the editor):

* That `CaseWorld` finds every real prop by name in the real morgue (names come from the builder code; the headless test in your project will report any that are missing).
* How anything looks or sounds: the body model, trolley, case file, UI layout and size at your resolution, subtitles, generated sounds.
* Feel: trolley glide speed and stopping positions against real walls and furniture, the body sliding onto the table, body and drawer overhang, reach distances.
* The real player, HUD and pause menu together with the new overlays (Esc and mouse handling while the computer or case file is open).
* Performance.

## Known limitations

* The game has no opening sequence yet. The manager's introduction plays a few seconds after the game starts, then Case 01 arrives about 10 seconds later.
* After Case 01 nothing more arrives (Cases 02 to 06 are not implemented). The manager says he will call when the next case is ready.
* Placeholder box body, trolley and case file. The body is male and the text assumes so.
* The wall clock still shows 11:48 PM. It is not driven by the shift yet (`WallClock.set_time()` is available).
* The trolley glides through doors that the system opens for it; if the player stands in the trolley's stopping spot they are moved to its side.
* A stored body pokes out of the drawer front while the drawer is open (tray geometry from Milestone 2).

## Next: Milestone 4 (Cases 02, 03, 04)

Add the cases to `CaseLibrary.get_case()`, connect `next_case_unlocked` to `queue_arrival`, and subclass `CaseEventLogic` for special events.
