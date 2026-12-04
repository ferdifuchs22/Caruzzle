# Sliding Puzzle

A 2D sliding-block puzzle for mobile, built with Godot 4.7. A red car is boxed in
by small cars and longer vans that can only move along their own axis. Slide them
out of the way until the red car can leave through the exit on the right.

The game ships with 50 levels. Every level's minimum solution is verified by
breadth-first search, and the levels are ordered so each one takes more drags than
the last, from 3 up to 29. The first 10 levels are unlocked from the start; finishing
a level unlocks the next one.

## Project layout

| Path | Purpose |
| --- | --- |
| `scenes/main.tscn` | Single scene; the whole UI is drawn by `game.gd`. |
| `scripts/game.gd` | Level grid, board rendering, touch/mouse input, hints, progress. |
| `scripts/level_data.gd` | The 50 level definitions. Add new levels here. |
| `scripts/puzzle_rules.gd` | Shared movement rules used by both the game and the solver. |
| `scripts/puzzle_solver.gd` | Layout validation plus breadth-first search for a solution. |
| `tests/validate_levels.gd` | Headless test: validates and solves every level. |
| `tests/gameplay_smoke.gd` | Headless test: drives the real scene with drag input. |

## Controls

Drag a vehicle along its track to move it; one drag is one move, however far it
slides. The **MOVES** counter shows `used / limit`, where the limit is the level's
par plus a 20% allowance (at least 2, at most 6 extra drags). Once the limit is
spent you can no longer drag anything, so you have to **UNDO** or **RESTART**.
**HINT** names the next block to slide.

## Level format

```gdscript
{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true}
```

`row`/`col` are the top-left cell. Exactly one block must be the `target`, and it
must be horizontal on the exit row (`EXIT_ROW`, currently row 2). Blocks must be 2
to 4 cells long and stay inside the board. Blocks carry no stored name or colour:
the red target is always red and the remaining blocks take the next unused colour
from the palette in `game.gd`, which is why hints can refer to them by colour.
Two-cell blocks are drawn as cars and three- or four-cell blocks as vans.

`par` is the minimum number of drags, and the move limit is derived from it. The
test suite fails if a stored `par` no longer matches the solver, so edit the level
and re-run `Godot: Validate levels` to catch drift.

Difficulty is measured in drags: one drag slides a block any distance along a clear
path. The solver only runs when a hint is requested, so entering a level is instant.

## Running the checks

Both checks boot real Godot in headless mode, so script, scene, and rule errors
surface exactly as they do when you play the game.

```powershell
$godot = "C:\Users\ferdi\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"

# Level data: schema, solvability, and replay of every solution
& $godot --headless --path . --script res://tests/validate_levels.gd

# Gameplay: level selection, drag input, win detection
& $godot --headless --path . --script res://tests/gameplay_smoke.gd
```

Both exit with code `0` on success and `1` with `FAIL:` lines otherwise, so they can
run in CI. In VS Code, the `Godot: Check all` task runs both, and `Godot: Run project`
launches the game; script errors are reported in the Problems panel. The Godot paths
used by those tasks live in `.vscode/settings.json` (`godotTools.editorPath.godot4`
and `slidingPuzzle.godotConsole`) - update both if the editor moves.
