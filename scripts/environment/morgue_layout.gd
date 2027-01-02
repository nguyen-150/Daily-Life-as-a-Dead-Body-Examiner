class_name MorgueLayout
extends RefCounted
## Single source of truth for the morgue floor plan (Milestone 2).
## Units are metres. +X is east, -Z is north, +Y is up.
## Room rectangles are Rect2(x_min, z_min, width, depth), measured between WALL CENTRE LINES.

const WALL_HEIGHT := 2.8
const WALL_THICKNESS := 0.2
const DOOR_HEIGHT := 2.1

const VESTIBULE := Rect2(-9.0, 2.5, 4.0, 3.0)      # Main entrance lobby.
const RECEPTION := Rect2(-10.0, -2.5, 6.0, 5.0)    # Reception and body intake.
const HALLWAY := Rect2(-4.0, -1.3, 15.0, 2.6)      # Connects everything.
const EXAM_ROOM := Rect2(-4.0, -7.0, 7.0, 5.7)
const COLD_STORAGE := Rect2(3.0, -7.0, 6.0, 5.7)
const OFFICE := Rect2(-4.0, 1.3, 6.0, 4.7)
const ADMIN_AREA := Rect2(2.0, 1.3, 6.0, 4.7)

## Anchor points that later milestones (case logic) can rely on.
const SPAWN_POSITION := Vector3(-7.0, 0.05, 4.7)
const INTAKE_ZONE_CENTER := Vector3(-6.9, 0.0, -0.4)
const EXAM_TABLE_POSITION := Vector3(-0.6, 0.0, -4.2)
const TROLLEY_PARK_POSITION := Vector3(2.45, 0.0, -4.6)
const DESK_POSITION := Vector3(0.4, 0.0, 5.45)

## The shift starts at 11:48 PM.
const SHIFT_START_HOUR := 23
const SHIFT_START_MINUTE := 48
