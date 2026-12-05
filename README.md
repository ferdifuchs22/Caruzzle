# Caruzzle

A 2D sliding-block puzzle for mobile, built with Godot 4.7. A red car is boxed in
by small cars and longer vans that can only move along their own axis. Slide them
out of the way until the red car can leave through the exit on the right.

The game ships with 50 levels. Every level's minimum solution is verified by
breadth-first search, and the levels are ordered so each one takes more drags than
the last, from 3 up to 29. The first 10 levels are unlocked from the start; finishing
a level unlocks the next one.

## Stars

Each level shows its **par** on the level card and above the board: the number of
drags needed for a perfect score.

| Result | Stars |
| --- | --- |
| Solved in `par` moves or fewer | 3 |
| Solved in fewer than the move limit | 2 |
| Solved using the full move limit | 1 |

The best score per level is stored in the save file, so the level grid keeps showing
your best result and the header totals them (`27 / 150 STARS`).

## Project layout

| Path | Purpose |
| --- | --- |
| `scenes/main.tscn` | Single scene; the whole UI is drawn by `game.gd`. |
| `scripts/game.gd` | Level grid, board rendering, touch/mouse input, progress. |
| `scripts/level_data.gd` | The 50 level definitions. Add new levels here. |
| `scripts/puzzle_rules.gd` | Shared movement rules used by both the game and the solver. |
| `scripts/puzzle_solver.gd` | Layout validation plus breadth-first search for a solution. |
| `assets/sprites/vehicles/` | Top-down vehicle sprites (Civic, SUV, Bus) from the MinZiin pack. |
| `tools/extract_vehicle_sprites.py` | Re-extracts the vehicle frames from the source pack. |
| `tests/validate_levels.gd` | Headless test: validates and solves every level. |
| `tests/gameplay_smoke.gd` | Headless test: drives the real scene with drag input. |

## Vehicle sprites

Vehicles come from the "Topdown Cars" pixel pack by **@MinZiin_**
(<https://minzinn.itch.io/>, licensed **CC BY 4.0**). The framing the game uses is
extracted into `assets/sprites/vehicles/` by `tools/extract_vehicle_sprites.py`,
which reads the pack from `Documents\Sprites\Caruzzle\Cars`:

| Pattern | Used for |
| --- | --- |
| `civic_red_h.png` / `civic_red_v.png` | the red target car (Civic) |
| `suv_<colour>_h.png` / `suv_<colour>_v.png` | 2-cell blockers (SUV) |
| `bus_<colour>_h.png` / `bus_<colour>_v.png` | 3- and 4-cell blockers (Bus) |

`_h` is the top-down side view facing **right, toward the exit**, used for horizontal
blocks; `_v` is the front-on view used for vertical blocks. Each sprite is stretched
to fill its block exactly so the occupied cells are unambiguous.

The red target is always the red Civic. Blocker colours are picked greedily at level
start so that two touching vehicles never share a colour, which keeps neighbouring
blocks readable. Colours rotate per block for variety, with white used only when
every other colour clashes.

```powershell
python tools/extract_vehicle_sprites.py
& $godot --headless --path . --import
```

### Using Sprite Fusion sprites instead

The bundled `addons/spritefusion` plugin generates pixel art from prompts. It signs
in with your Sprite Fusion account through the browser (the dock's `Connect` button)
and needs an active plan, so generation has to be started by you inside the editor:
open the **Sprite Fusion** dock, connect, then enter a prompt such as

> top-down view of a small car, pixel art, facing right, white body, dark windscreen,
> transparent background, game asset

Pick `96x96` (or larger) and generate. Results land in `res://spritefusion/generated`.
Copy one over the matching file in `assets/sprites/vehicles/` and it is picked up on
the next run. Keep the frame roughly 2:1 (cars) or 3-4:1 (buses) so it does not
stretch badly; if a file is missing the game falls back to a plain coloured rectangle
instead of failing.

## Controls

Drag a vehicle along its track to move it; one drag is one move, however far it
slides. The move is counted when you release the vehicle, so a drag that ends where
it started costs nothing. The **MOVES** counter shows `used / limit`, where the limit
is the level's par plus a 20% allowance (at least 2, at most 6 extra drags). Once the
limit is spent you can no longer drag anything, so you have to **UNDO** or
**RESTART**.

## Level format

```gdscript
{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true}
```

`row`/`col` are the top-left cell. Exactly one block must be the `target`, and it
must be horizontal on the exit row (`EXIT_ROW`, currently row 2). Blocks must be 2
to 4 cells long and stay inside the board. Blocks carry no stored name or colour:
the red target is always the red Civic, 2-cell blockers are SUVs and 3-4 cell
blockers are buses.

`par` is the minimum number of drags, and the move limit is derived from it. The
test suite fails if a stored `par` no longer matches the solver, so edit the level
and re-run `Godot: Validate levels` to catch drift. Level layouts are validated at
startup, and the solver is only used by the test suite.
## Running the checks

Both checks boot real Godot in headless mode, so script, scene, and rule errors
surface exactly as they do when you play the game.

```powershell
$godot = "C:\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"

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
