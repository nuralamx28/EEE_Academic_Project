# Floor Plan and Electrical Layout Design (AutoCAD)

Architectural floor plan and **electrical wiring layout** of a residential flat, drawn in **AutoCAD**. The drawing shows the room layout with dimensions, and the placement of fans, lights, switchboards and circuit wiring, all fed from a central distribution board.

![Floor plan and electrical layout](images/floor_plan_electrical_layout.jpg)

## Overview

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Type | Course project: building floor plan and electrical layout design |
| Tool | AutoCAD |
| Drawing file | [`dwg/floor_plan_electrical_layout.dwg`](dwg/floor_plan_electrical_layout.dwg) (AutoCAD 2007 format) |

## Floor Plan

Overall footprint of about **63 ft x 48 ft**. The room widths along the top edge (25', 10'-6", 8', 15'-6", 4') and along the bottom edge (5', 20', 14', 19', 5') both add up to 63 ft.

Rooms and spaces on the plan:

| Area | Rooms |
|---|---|
| Top row | Kitchen, Prayer Room, Common W.Room, Reading Room, Library |
| Middle | Common Bedroom-1, Dining Room, Drawing Room |
| Bottom row | Master Bedroom-1, Stairwell, Master Bedroom-2 |
| Sides | W.Rooms (2), Verandas (3) |

Drawing conventions: ceiling fans and wiring symbols are magenta, door swings are red arcs, and windows are blue/cyan lines.

## Electrical Layout

The plan uses a **central distribution board (`DB+EDB`)** in the middle of the flat. Curved wiring lines run from it to every room, and each run is tagged with its circuit number (`C1`, `C6`, `C7`, `C10`).

Fixtures and devices are labeled on the plan with numbered tags:

| Tag | Where it appears |
|---|---|
| `CF-1` to `CF-4` | Ceiling fans: Dining Room (CF-1), Prayer Room (CF-2), Common Bedroom-1 (CF-3), Drawing Room (CF-4) |
| `ECF-2`, `ECF-3` | Fan symbols in Master Bedroom-1 and -2 (ECF-2) and the Reading Room (ECF-3) |
| `TL-1` to `TL-7` | Tube lights on the walls |
| `WBL-1` to `WBL-10` | Wall-mounted lights |
| `EWL-1` to `EWL-7` | Lamp symbols along the walls |
| `SB-1` to `SB-11`, `ESB-1` to `ESB-6` | Switchboards beside the doors |
| `ACS-4`, `ACS-6`, `ACS-7` | AC-related points |

## How to Open

GitHub cannot preview `.dwg` files. To open the drawing:

- **AutoCAD** 2007 or later, or
- the free **Autodesk Viewer** (web) or **DWG TrueView**, or
- any CAD program that reads DWG.

The picture above is a screenshot of the same drawing.

## Folder Structure

```
Floor_Plan_and_Electrical_Layout_Design_By_AutoCAD/
├── README.md
├── dwg/       AutoCAD drawing file
└── images/    screenshot of the plan
```
