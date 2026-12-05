# Caruzzle

A 2D sliding-block puzzle for mobile, built with Godot 4.7. Cars and longer vans
can only move along their own axis. Slide them out of the way until the escape car
can leave through the exit on the right.

The game ships with **150 levels across three worlds**, each world changing the rules.
Every level's minimum solution is verified by breadth-first search under that world's
own rules, no level is easier than par 5, and each world is ordered so levels take
more moves as you go.

## Worlds

| World | Rule | Levels | Gate |
| --- | --- | --- | --- |
| **DOWNTOWN** | Classic: drag one car any distance along its axis. | 50 | none |
| **TAXI RANK** | Adds a new car type: the taxi. Taxis cannot be dragged - tap one and it slides along its lane until something stops it. | 50 | 40 stars |
| **TWO EXITS** | Taxis plus two goal cars, each with its own exit: the red Civic leaves through the right wall, the blue Civic - which starts vertical in the bottom exit column - leaves through the bottom wall. | 50 | 90 stars |

The gates compare your **total** stars against the world's `stars_required`. Worlds
2 and 3 are currently open for playtesting: `playtest_unlock_all` in
[game.gd](scripts/game.gd) short-circuits both the world gates and the per-level
locks. Set it to `false` to ship with the gates enforced.

Within a world, finishing a level unlocks the next one; the first world starts with
10 levels open, the others with 1. The level grid shows **10 levels per page** with
PREV / NEXT buttons and an `x / y` page indicator, so a 50-level world is five pages.

TWO EXITS is a playtest world: **50 levels**, par 5 to 17. The opening 10 levels of
TAXI RANK cannot be solved without tapping at least one taxi, so the new mechanic
matters immediately.

## Stars

Each level shows its **par** on the level card and above the board: the number of
drags needed for a perfect score.

| Result | Stars |
| --- | --- |
| Solved in `par` moves or fewer | 3 |
| Solved in fewer than the move limit | 2 |
| Solved using the full move limit | 1 |

The move limit is `par` plus a 20% allowance (at least 2, at most 6 extra drags). The
best score per level is stored per world, and the header totals them
(`27 / 450 STARS`).

## Project layout

| Path | Purpose |
| --- | --- |
| `scenes/main.tscn` | Single scene; the whole UI is drawn by `game.gd`. |
| `scripts/game.gd` | World map, level grid, board rendering, input, progress. |
| `scripts/level_data.gd` | The three worlds and their levels. Add new levels here. |
| `scripts/puzzle_rules.gd` | Shared movement and delivery rules (taxis, goal cars) used by the game and solver. |
| `scripts/puzzle_solver.gd` | Rule-aware validation plus breadth-first search. |
| `assets/sprites/vehicles/` | Top-down vehicle sprites (Civic, SUV, Bus, Taxi) from the MinZiin pack. |
| `tools/extract_vehicle_sprites.py` | Re-extracts the vehicle frames from the source pack. |
| `tools/generate_playtest_levels.py` | Generates the TAXI RANK and TWO EXITS levels. |
| `tests/validate_levels.gd` | Headless test: validates and solves every level in every world (`--quick` skips the search). |
| `tests/gameplay_smoke.gd` | Headless test: drives the real scene with drag input. |

## Road surface

The whole screen is grass (`ROAD_GRASS`, sampled from the Caruzzle road kit), and the
board sits on it as a rounded asphalt plaza. The goal cars' lanes are drawn as
full-width bands that run from one edge of the screen to the other, so the roads read
as passing through the level. `_draw_road()` in `game.gd` does this in layers:

1. the screen is grass;
2. each goal lane is painted at full length (`_draw_screen_lane`): a tinted band, edge
   to edge;
3. the board's asphalt is drawn over it as a rounded rectangle, and the lanes are
   re-tinted inside the play area;
4. a kerb and painted line outline the play area, cut open where a lane runs through a
   wall - the red car's entry and exit on the left and right, and the blue lane's
   opening over the top wall and its exit through the bottom one. The kerb straddles
   the plate's edge, the same way the kerb along a drive straddles the road's edge, so
   the two line up. Each mouth corner is rounded off with the same radius as the play
   area's own corners: `_mouth_corner()` fills the flare in plain asphalt, covers the
   stretch of straight wall (kerb and painted line) the turn replaces, and draws the turn
   as a single stroke running from the wall, round the curve and on to the drive's cheek,
   so the edge has no join in it;
5. the solid white edges of the marked lanes are drawn from one edge of the screen to
   the other (`_draw_lane_edges`), so the paint runs the whole length of the level, thin
   enough to sit well next to the border. At the cell where the red and blue runs meet
   each pair stops on the junction's corner, so neither lane's paint lands on the other
   while the two outlines still join up;
6. a dotted centre line is laid down the middle of every marked lane
   (`_draw_lane_centre_lines`) and runs unbroken from the entry, straight through the
   junction, to the finish line;
7. a chequered finish line runs from the play area to the edge of the screen across
   every exit drive (not the entry or the top opening);
8. dashed lane lines fill in the rest of the grid, per cell, along the arms that
   `_road_arms()` reports as open. Cells on a marked lane are left blank so no dash
   ever crosses it, and a dash pointing at a lane stops dead on its edge.

The header above the board is drawn in the pixel font: the level's name at the left
edge of the board and the move counter (`used/limit`) at its right edge, in thick
white letters. `PIXEL_GLYPHS` is a 5x7 bitmap font drawn as solid rectangles
(`_draw_pixel_text`), sized so both strings fit between the board's edges, so the text
is blocky rather than a smooth font.

The three controls are cut from the road's own materials (`_draw_road_button`): an
asphalt face inside a kerbed rounded outline. Close sits in the page's top-left corner
and shows a red pixel cross, undo below the middle of the board a white pixel return
arrow (dimmed when there is nothing to take back), and reset below the board's left
edge spells out **RESET** in the same pixel font. Icons are pixel art too
(`_draw_pixel_icon`), so the controls match the header.

Finishing a level dims the screen and raises a card of the same materials
(`_draw_win_popup`): **LEVEL CLEAR**, the three stars earned as pixel stars, the move
count that earns all three, and two buttons. The primary one is kerb-coloured and
reads **NEXT** - or **LEVELS** on the last level of a page of ten or of the world,
which drops back to the level list on the right page. **REPLAY** in asphalt restarts
the level.

Cars fill their cell (bar a 2px inset), so the lane markings only show where the lane
is clear - the same way paint on a real road disappears under the traffic on it.

`_road_arms()` decides what connects where: every in-board neighbour counts as an open
side, and `_opens_off_board()` adds the drives where the cars come and go - the red
Civic enters at the left of the exit row and leaves at the right, and the blue Civic
leaves through the bottom wall in the world that has its second exit. The chequered
finish line marks each drive.

## Vehicle sprites

Vehicles come from the "Topdown Cars" pixel pack by **@MinZiin_**
(<https://minzinn.itch.io/>, licensed **CC BY 4.0**). The framing the game uses is
extracted into `assets/sprites/vehicles/` by `tools/extract_vehicle_sprites.py`,
which reads the pack from `Documents\Sprites\Caruzzle\Cars`:

| Pattern | Used for |
| --- | --- |
| `civic_red_h.png` / `civic_red_v.png` | the red target car (Civic) |
| `civic_blue_h.png` / `civic_blue_v.png` | the blue second goal car in TWO EXITS |
| `taxi_yellow_h.png` / `taxi_yellow_v.png` | the tappable taxis in TAXI RANK and TWO EXITS |
| `suv_<colour>_h.png` / `suv_<colour>_v.png` | 2-cell blockers (SUV) |
| `bus_<colour>_h.png` / `bus_<colour>_v.png` | 3- and 4-cell blockers (Bus) |

`_h` is the top-down side view facing **right, toward the exit**, used for horizontal
blocks; `_v` is the front-on view used for vertical blocks. Each sprite is stretched
to fill its block exactly so the occupied cells are unambiguous.

The red target is always the red Civic. Blocker colours come from `green`, `magenta`,
`brown` and `white` and are picked greedily at level start so that two touching
vehicles never share a colour, which keeps neighbouring blocks readable. Red, blue and
yellow belong to the goal cars and taxis alone, so a tappable car can never be
mistaken for a normal one. In the rare crowded corner where four colours are not
enough, the touching car is drawn a shade darker so the pair still reads as two cars.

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
it started costs nothing.

**Taxis** ignore drags: tap one and it drives off in the tapped direction, sliding as
far as it can before something blocks it. That still costs one move.

In **TWO EXITS** a car is delivered once it reaches its own exit: the red Civic when
it reaches the right edge of the exit row, the blue Civic when it reaches the bottom
wall in the bottom exit column (the second-to-last column, whose lane comes in over
the top wall, crosses the red lane and finishes at the chequered line on the bottom
edge). Delivered cars leave the board and the level ends when both are gone.

The move counter in the header shows `used/limit`. Once the limit is spent the counter
turns orange and you can no longer drag anything, so you have to undo or reset. The
undo and reset buttons sit under the board; reset restarts the level from its opening
position. The **X** in the top-left corner leaves the level and goes back to the level
list. Clearing a level raises the result popup, whose **NEXT** button goes straight to
the next puzzle and whose **REPLAY** button starts the same level again.

## Level format

```gdscript
{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"}
{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"}
{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true}
{"row": 1, "col": 0, "length": 3, "horizontal": false, "color": "green"}
```

`row`/`col` are the top-left cell. Blocks are 2 to 4 cells long and move only along
their own axis. `target: true` marks a goal car: the red Civic must sit horizontally
on the exit row (`EXIT_ROW`, currently row 2) and escape through the right edge.

A block's look comes from its length: 2-cell blockers are SUVs, 3-4 cell blockers are
buses. Cars other than the goals get a `color` from the palette (`green`, `magenta`,
`brown`, `white`) or one is picked automatically so that touching cars never share
one. **Red, blue and yellow are reserved** - red and blue for the goal Civics, yellow
for taxis - so no other car may use them, and the game re-colours any that do. A goal
car's `color` must be a Civic colour (`red` or `blue`); it is drawn with a white
outline so it is always identifiable as an escape car.

`taxi: true` makes a car a taxi: it cannot be dragged, only tapped, and then it slides
until it is blocked. A level may hold several taxis; they are always drawn in yellow.

A `dual` world needs **exactly two** goal cars: the red Civic horizontal on the exit
row and the blue Civic starting vertical in the bottom exit column
(`BOTTOM_EXIT_COL`, currently 4) so it can leave through the bottom wall. Neither goal
car may start in its exit, and goal cars may never be taxis. Dual levels also carry
taxis, so both rules apply at once.

`par` is the minimum number of moves under that world's rules - one drag or one taxi
tap each - and the move limit is derived from it. The test suite fails if a stored
`par` no longer matches the solver, so edit the level and re-run
`Godot: Validate levels` to catch drift. Level layouts are validated at startup, and
the solver is only used by the test suite.

## Generating levels

World 1 is authored, apart from its easiest levels: any level below par 5 is replaced
with a generated classic board at par 5. TAXI RANK (50 levels) and TWO EXITS (50
levels) are generated and verified with a rule-aware breadth-first search (taxis slide
to their stop, goal cars can be delivered), then picked so the par climbs across the
world:

```powershell
python tools/generate_playtest_levels.py
```

Minimum par is `MIN_PAR` (5). The script keeps the existing DOWNTOWN levels above par 5
and rewrites the rest of the file. It collects a pool of verified boards per rule
(`POOL_TARGETS`), then walks that pool from easy to hard so each level is at least as
hard as the one before, only climbing as far as the pool can support. The first
`TAXI_FEATURE_SLOTS` taxi levels are drawn from a separate pool of boards that are
unsolvable when taxis are treated as immovable, which guarantees the taxi mechanic is
required rather than decorative. Candidate boards are cached in
`tools/.pool_play_<rule>.json`, so re-running **resumes and keeps collecting** instead
of throwing the previous work away; each run advances the random seed. Delete those
files to start a fresh pool. Generation uses one process per core by default; pass
`--workers=N` to limit it.
## Running the checks

Both checks boot real Godot in headless mode, so script, scene, and rule errors
surface exactly as they do when you play the game.

```powershell
$godot = "C:\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"

# Level data: schema, solvability, and replay of every solution (slow: it searches
# every level for its shortest solution, so run it when levels or rules change)
& $godot --headless --path . --script res://tests/validate_levels.gd

# Same checks without the search: layout, par floor, difficulty ramp, colours and
# rule-specific shape. Fast, so use it for changes that cannot affect gameplay such
# as art, layout or UI work
& $godot --headless --path . --script res://tests/validate_levels.gd -- --quick

# Gameplay: level selection, drag input, win detection
& $godot --headless --path . --script res://tests/gameplay_smoke.gd
```

Both exit with code `0` on success and `1` with `FAIL:` lines otherwise, so they can
run in CI. In VS Code, the `Godot: Check all` task runs both, and `Godot: Run project`
launches the game; script errors are reported in the Problems panel. The Godot paths
used by those tasks live in `.vscode/settings.json` (`godotTools.editorPath.godot4`
and `slidingPuzzle.godotConsole`) - update both if the editor moves.
