# Caruzzle

A 2D sliding-block puzzle for mobile, built with Godot 4.8. Cars and longer vans
can only move along their own axis. Slide them out of the way until the escape car
can leave through the exit on the right.

The game ships with **150 levels across three worlds**, each world changing the rules.
Every level's minimum solution is verified by breadth-first search under that world's
own rules, and the three worlds are built to the same shape so their difficulty curves
match: **15 easy levels (par 5-9), 20 medium (par 10-14) and 15 hard (par 15-25)**,
easiest first, in every world. No level opens with a goal car that could be dragged
straight out: every exit car needs at least two moves to leave.

## Worlds

| World | Rule | Levels | Gate |
| --- | --- | --- | --- |
| **BUSY VILLAGE** | Classic: drag one car any distance along its axis. | 50 | none |
| **TRAFFIC TOWN** | Adds a new car type: the taxi. Taxis cannot be dragged a cell at a time - grab one and swipe along its lane and it drives the whole way until something stops it. | 50 | 40 stars |
| **CROWDED CITY** | Taxis plus two goal cars, each with its own exit: the red Civic leaves through the right wall, the blue Civic - which starts vertical in the bottom exit column - leaves through the bottom wall. | 50 | 90 stars |

The gates compare your **total** stars against the world's `stars_required`, and both
the world gates and the per-level locks are enforced: `playtest_unlock_all` in
[game.gd](scripts/game.gd) is set to `false`, so players see the locked worlds and the
padlocks on the levels they have not reached yet. Flip it to `true` to open everything
for a playtest.

Within a world, finishing a level unlocks the next one; only the very first level of
the first world is open from the start (`STARTING_UNLOCKED`), every other world opens
with its first level. The level select is a city map (see
[Level select](#level-select)) carrying **5 levels per page** - one stop on each corner of
the street and one short of where it leaves the page - swiped between like the worlds, so a
50-level world is ten pages with a row of dots marking the one on show.

The world map is a sideways carousel of one screen per world, and every screen is that
world's own scenery - the village lane, the low-rise town or the city - painted from the
same tiles and palette the level select uses (`_world_scene_texture`, `_world_front_texture`),
so the two screens are cut from the same cloth. Each scene is baked once per world at one
tile per `CITY_TILE_SOURCE` pixels, its full size - the ground and streets behind the
traffic in one image and the scenery standing over them in another - and the scenes either
side are baked a frame at a time while the carousel sits still (`_prefetch_world_scenes`), so
a swipe never waits for a city to be built mid-gesture. `_draw_world_backdrop` draws each
scene, its traffic, then its scenery layer over both, so the houses, trees and lanterns near
a street stand in front of the road and of the cars on it. `WORLD_SEAM` puts a soft shadow
over each join so two streets meet in shade rather than at a hard cut.

Every scene is laid out as a **grid of streets** (`_world_street_runs`, painted by
`_city_paint_grid_page` and `_city_paint_grid_front`): three running up the screen and four
across it (`WORLD_STREETS_ACROSS`, `WORLD_STREETS_DOWN`), the first and last of each along
the very edge and the rest spaced between, so every street reaches an edge and the blocks
between are wide enough for the world's own buildings, trees, lanterns and meadow. The grid
is painted by the same painters as the level select - ground and kerbed pavement, street,
then fronts, trees and furniture - with the runs handed in place of the page's winding S, so
both screens are built from one set of rules.

Traffic runs **along those streets, edge to edge** (`WORLD_TRAFFIC`, `_draw_world_traffic`):
each car starts off one edge of the scene, drives the length of its street and leaves at the
far edge (`WORLD_CROSS_OVERSHOOT`), then comes round again. A car is drawn solid while its
body is on the page and fades away as the body runs out of an edge (`_world_car_alpha`), so
traffic dissolves into the edge of the scene instead of blinking out of the world. Every street is one way
(`WORLD_STREET_DIRECTIONS`), so two cars never have to pass each other, and each keeps to its
own side of the lane marking (`WORLD_STREET_LANE`). Every car is drawn at one scale
(`WORLD_CAR_SCALE`), so a Civic, an SUV and a bus keep their own sizes to one another and the
pixel art stays crisp; the side-on sprite is mirrored for a car going left and the plan-view
sprite used up and down the streets, exactly as the level select's own car does.

The cars are not on rails: each is driven on a frame at a time (`_advance_world_traffic`,
`_world_car_pace`) and eases off for whatever is in its way. It brakes for the car in front,
and gives way at a junction (`_world_junction_yield`) - the car already in the junction, or the
one with less of its street left to cover before it, goes first, so two cars never sit nose to
nose waiting for each other. Only a car that is still coming or is in the junction is waited
for, so the traffic never stops for a car that has already gone by. The move is made in short slices
(`WORLD_TRAFFIC_SLICE`) so a long frame cannot carry a car straight over the one ahead of it.

`_draw_world_select` draws the scenes at their own offsets, then the game's name at the
top, then each page's writing, which cross-fades out by the halfway mark of a swipe
(`_draw_world_page`) so two worlds never read at once. A shade baked into one narrow ramp
texture (`_draw_world_shade`) sits over the head and foot of the screen so the writing
reads against any street without a hard band cutting across the scene.

The screen is kept bare: the only writing is the title, the star total, the world's name and
the way in. `_draw_block_title` sets CARUZZLE in fat 5x7 blocks - each lit cell grown by a
third of a square so the letters read as solids - over a two-tone extrusion, so the letters
stand up off the city in 3D. Under it sits the stars gathered across every world, a gold star
and a count (`_draw_world_star_total`, drawn by the same `_draw_star_count` the level screen
uses); the world's own name stands lower, in small flat pixel letters, with nothing under it -
how far through a world you are is left to its level screen. The middle carries either the
padlock (`LOCK_ICON`) with the stars it wants under it for a world that has not been opened
yet, or `TAP TO PLAY` swelling and settling on a loop (`_start_tap_pulse`, stepped into
`TAP_PULSE_STEPS` so it stays chunky, and only repainting while the world select is up). The
padlock stands on a rounded plate of its own, dark with a warm rim, so it reads as a padlock
rather than as part of the rooftops behind it, and the stars it wants are cut out of the scene
by a dark rim of their own. The rule tagline is gone from this screen.

Dragging takes the strip with the
finger (`_drag_world`); letting go settles the nearest world over `WORLD_SWIPE_TIME`, and
a flick over an eighth of the screen carries one world over even from a short distance
(`_end_world_swipe`). The ends of the row give only `WORLD_OVERSHOOT` of a screen, so
swiping past the first or last world stops early and shows the edge rather than pretending
there is more that way. The white dots at the foot of the screen mark where you are: the
active dot bleeds out into a white capsule reaching for the dot being navigated to, leading
whichever way the swipe runs (`_world_dot_bleed`, using `world_scroll_dir`), so a swipe
reads as one dot stretching into the next and a swipe back stretches the dot it came from
leftwards. Tapping the open world takes you into its level list, turned to the page holding the
furthest level you have opened (`progress_page`, from `progress_levels` - the switch that
books progress rather than the playtest unlock), so coming back to a world carries on where
you left off; a locked world shows its padlock and the stars it needs instead.

A world played right through carries its mark under its name: three stars, lit for the rating
`world_rating` gives it - one while any level in the world is still only worth one star, two
once every level is worth more than one but not all are perfect, and three once every level in
it is perfect. An unfinished world shows no stars under its name at all.

The bands are the same in all three worlds - 15 easy, 20 medium, 15 hard - so the difficulty
climbs at the same rate wherever you play. Several of the opening TRAFFIC TOWN levels cannot be
solved without driving at least one taxi, so the new mechanic matters immediately.

In CROWDED CITY neither exit car ever stands with a clear lane: every goal car is held back
by at least one other car and takes at least two moves to leave the level
(`_goal_leaves_at_once` in the validator), so no level opens with a car that can be dragged
straight out and half the puzzle already done.

A bay a goal car has driven out of stays ordinary road: another car may slide onto the
square it left and is picked up and dragged as usual, because the departed car is off the
board (`_block_at_position` skips it) and the rules no longer count it as occupying cells.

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

## Tutorials

The tutorial is split into parts, each opening at the moment it explains
(`_maybe_open_tutorial_stage`, with the world parts listed in `TUTORIAL_STAGES` and the
creator page in `TUTORIAL_STAGE_CREATE`). The first world, whose cars are all classic, gets
the full three-part breakdown; the taxi and dual worlds get just one tutorial when the world
is entered, with their intro and their special rules (`world_uses_full_tutorial`,
`tutorial_stage_total`):

- **Opening a world** (`TUTORIAL_STAGE_LEVELS`, in `_open_world_levels`): a welcome page
  introducing the world. BUSY VILLAGE then shows how to tap a level card to play and read its
  difficulty light (green easy, amber medium, red hard); TRAFFIC TOWN and CROWDED CITY instead
  explain their special rules (TRAFFIC TOWN's taxi page reads "Swipe a yellow taxi to move it
  along its lane. It drives until blocked.", and CROWDED CITY shows the red and blue goal cars
  with their separate exits, whose welcome road shows the blue Civic where TRAFFIC TOWN shows
  a taxi).
- **Entering a level** (`TUTORIAL_STAGE_PLAY`, in `_start_level`, full breakdown only): how
  to drag a car along its lane, forward or back only; the goal of freeing the red Civic
  through the exit on the right; and that each level has a move limit. The first screen
  shows the red Civic blocked by a vertical car with arrows above and below it, and the
  second shows that car driven clear so the red Civic's exit path is open.
- **Leaving a level for the level list** (`TUTORIAL_STAGE_STREET`, in the close button and the
  win card's return to the list, full breakdown only): swiping left and right between the
  level pages, and tapping the star button to flip the level cards over to their stars, which
  also unlock new worlds.

Each world part has two pages from `tutorial_pages` and its own illustrative guide
(`_draw_tutorial_visual`): the world's welcome road, difficulty cards or the world's rule
board, the paired blocking-car/cleared-path boards, level pages with swipe arrows, and the
star button beside starred cards (with the black star in BUSY VILLAGE and the gold one
elsewhere, matching the level select's star button).

- **Opening the level creator** (`TUTORIAL_STAGE_CREATE`, in `open_creator`): one page,
  **WELCOME TO THE LEVEL CREATOR**, reading "Create custom levels. Drag a car onto the board
  - Drag it off to remove it.", over a guide showing a car beside the board with arrows on
  and off it. It is muted under the single key `create`, so it stays away across every world's
  creator page once ticked off.

The tutorial is a modal card drawn by `_draw_tutorial`: the headline fills the top of the
card, splitting onto two lines when a single line would have to shrink (so "WELCOME TO BUSY
VILLAGE" stands as tall as "PICK A LEVEL"), then the illustration, the copy, the opt-out
checkbox **DON'T SHOW THIS AGAIN**, page dots and the **BACK**, **SKIP** and **NEXT**
controls (the last becomes **GOT IT**). The card carries no world name or step counter of its
own. **BACK** is inert on the first page; **NEXT** and **BACK** step through the pages;
**SKIP** or **GOT IT** closes the part; the checkbox (`tutorial_opt_out`) toggles
independently and stays ticked across the pages. Swiping the card turns its pages too, left
for the next page and right for the one before (`_handle_tutorial_swipe`,
`_turn_tutorial_page`), and a mostly vertical drag is ignored. Closing a part without ticking
the checkbox leaves that tutorial on, so it opens again the next time its moment comes;
ticking the checkbox and closing mutes only that world's tutorial part, keyed by world id and
stage (or the single key `create` for the creator page) in `tutorials_muted` (`tutorial_key`,
`tutorial_stage_muted`) and saved under `[progress] tutorials_muted`. The other tutorial parts
are not affected. While a tutorial
card is open the pointer handling keeps the screen behind it still (`_pointer_down`,
`_pointer_move`, `_pointer_up`, `_handle_tutorial_tap`). The card's geometry is shared by
drawing and hit-testing through `tutorial_layout`.

## Level creator

The world map carries a **CREATE** pill in its bottom-left corner (`creator_button_rect`),
the settings cog's mirror on the other side of the page dots. The creator is earned world by
world: the pill belongs to the page of a world that has been played right through - its last
level cleared (`world_cleared`) - and slides and fades with that page's other writing, so an
unfinished world's page shows none and a tap where the pill would sit goes to the world
instead (`_draw_creator_button`, `_creator_ruleset_open`). It opens the **level creator**
(`screen == "creator"`, `_draw_creator`), where custom levels are built and saved on the
device.

The ruleset is picked by swiping between **pages**, one per world the draft may be built for -
**VILLAGE**, **TOWN** and **CITY**, the rules of worlds 1, 2 and 3 (`_draw_creator`,
`_draw_creator_page`). Each page is dressed in that world's own clothes: the board, ground,
roads and goal lanes are drawn from that world's materials (the theme follows `world_index`)
and the strip of pieces offers that world's cars. The active page is shown by the page dots at
the foot of the screen (`_draw_creator_dots`); the world is not named on the screen - its look,
its music and its pieces are what say which one is in hand. The pages slide past each other
with the finger (`_drag_creator`), and a page being brought in shows the draft as it would
become under that world's rules (`_creator_blocks_for`): CROWDED CITY adds the blue Civic
vertical in the bottom exit column, and a page without taxis turns a taxi into an ordinary
car. Letting go flicks on to the next page when the swipe was a real one
(`_end_creator_swipe`), and settling on it (`_settle_creator`) puts that page in use with a
swipe sound: the rule the draft is checked under (classic, taxi, or two exits), its **look**,
its **music** (`_update_music`, which crossfades to that world's track), its pieces, and its
goal cars (`_creator_sync_goals`: the red Civic is always on the exit row, CROWDED CITY adds
the blue Civic, and the goal car or taxis a world does not have are taken off the draft).

A world's rules come with its creator, so a page belongs to a world that has been finished
(`creator_available`, `world_cleared`, `_creator_ruleset_open`): the creator opens on the
world on show when that world is finished, or the last finished one otherwise
(`_creator_starting_ruleset`), and the carousel runs from the first finished world to the
last finished one in a row (`_creator_swipe_bounds`). A swipe toward a world that is not
finished is answered the way the ends of the world map's row answer one: the page gives a
sliver (`WORLD_OVERSHOOT`) and springs back to the page it started from. The page dots take
their position from `_creator_dot_scroll`, the scroll clamped to those swipe bounds, so a
swipe that cannot go anywhere leaves the dot on its page instead of lapping over the next
one with the sliver. While the playtest switch (`playtest_unlock_all`) is on, everything -
the pill on every page and every page of the carousel - is open, as the rest of the game
is.

The screen is arranged round the board: the back button (the same close X as the gameplay
screen carries) and the name plate at the top, the world's own building fronts and props
standing in the strip under them (`_draw_city_fronts(..., true)`, the same scenery the level
itself is dressed in), the board under those, and under the board the status line (blank
unless the editor has a message to show), the strip
of pieces, the row of actions - **PLAY**, **SAVE** and **SAVED** (`_creator_rects`,
`_draw_creator_actions`) - and the page dots at the very foot, so the actions stand just above
the dots. The board leaves a strip of `CREATOR_FRONT_ROOM` over it for the scenery and sits
at the foot of the rest, so the fronts stand at the size they do on the level; nothing lines
the board's own sides. `_draw_city_fronts` is called `confined`, which hands it the page's
own strip as `bounds`: a front or prop that would reach past the left or right edge of the
page is shrunk to fit or left out (`_draw_front_row`, `_draw_front_gaps`), so when one page
of the carousel slides past another its scenery never overhangs onto its neighbour. The
header row and the foot keep inside the screen's safe area, clear of a notch and a home
indicator (`safe_area`).

The strip is the palette (`_draw_creator_palette`): one plate the length of the board
(`_creator_rects`, `CREATOR_STRIP_HEIGHT`) with a piece per car model along it - the three
lengths lying across the board and lying down it, so a two-, three- and four-square car can be
picked up whichever way round it is wanted, and the taxi's two in TOWN and CITY
(`_creator_palette_keys`, `_creator_model_for`). The models are drawn as the cars themselves
(`_draw_creator_model`) with no buttons of their own, each in the colour its length calls for
(`_creator_model_color`, `CREATOR_LENGTH_COLORS`): green two-square SUVs and the taxi's own
yellow, and for the buses - whose sprites are all but white, with only the band along the
bottom taking the colour - the two bus colours that differ most, the magenta three-square
bus' near-black band against the white four-square bus' pale one. The plate is the one border
round the whole strip (`CREATOR_STRIP_PAD` of air round them), and each piece takes only the
room its own length needs, one `CREATOR_STRIP_GAP` of its grid from the next
(`_creator_model_span`, `CREATOR_STRIP_GAP`). That is close enough that everything a world offers - the taxi's two
included - fits along the tray with room to spare, centred in it and with nothing to scroll
(`_creator_strip_reach`). A screen too narrow for them still scrolls the strip sideways
(`_drag_creator_strip`), a sideways drag pulling the pieces along, giving a sliver past either
end (`WORLD_OVERSHOOT`) and settling back inside its reach (`_settle_creator_strip`), with
the pieces at the plate's edges cut off at its edge (`clip`) instead of spilling over the
grass. A tap on a piece selects that model as the brush, with the model in hand lit in the
accent colour behind it (`_creator_pick_brush`); each piece is touched by its own car given
half the gap round it, so a narrow one standing up is easy to take hold of
(`_creator_strip_card_at`).

A car is placed by dragging it out of the strip (`_begin_creator_carry`,
`_drag_creator_strip`): pulling the card towards the board picks the model up and the car
follows the finger fluidly, unsnapped (`creator_carry_ghost`), so it moves in step with the
finger rather than jumping from square to square. While it is held over the board the squares
it would snap onto are highlighted - teal and framed in white where the car will fit, red
where the board will not have it (`_move_creator_carry`, `_draw_creator_carry`,
`_creator_anchor_for`). The car snaps onto those squares only when the finger lets go
(`_finish_creator_carry`): over a square that fits it lands there and is picked; over a
square with no room it is refused with a message in the status line, the `error` sound and
nothing is placed - as is a goal car carried off the board (`GOAL CARS CANNOT BE REMOVED`);
off the board it is simply put away. A piece from the strip is set down in the colour the
strip showed it in - the block carries that colour (`color`), so the long four-square van goes
on as the white bus it was picked up as rather than taking whatever colour the board's traffic
left free, and keeps it through a move, a save and a test run (the board resolves a clash of
two touching cars of one colour by recolouring the later one, as it always has).

The level's **name** stands on the name plate beside the back button (`_creator_name`: the
automatic `CUSTOM n`, or the name the player gave it). Tapping the plate opens the name field
(`_begin_creator_rename`): a `LineEdit` laid over the plate and given the keyboard's focus,
which brings up the on-screen keyboard on a phone (`virtual_keyboard_enabled`,
`virtual_keyboard_show_on_focus`). The name is taken on submit, or when the field is tapped
away (`_finish_creator_rename`): it is upper-cased as the pixel font draws it, cut to
`CREATOR_NAME_LENGTH` (10) characters, and limited to the letters that font can draw
(`_creator_name_from`). An empty name - or one with nothing drawable in it - is refused and
the draft keeps the name it had. Renaming a draft that belongs to a saved level and saving
again renames the saved level too.

On a phone the field's own `max_length` is left off (`_creator_name_field_limit`): Android
keeps a hidden text box for the keyboard, seeds it with the name the field opens with (e.g.
`CUSTOM 1`), and its length filter then counts that old name as already typed, so with a
limit of ten only two characters can be typed before the keyboard stops sending input. The
field's typing cut is made by `_on_creator_name_changed` instead, on every platform, keeping
the caret where the player was putting it. The field also follows the name plate when the
soft keyboard resizes the window (`_notification`, `_place_creator_name_field`), since the
window resizes under it while it is being typed into.

The board is the editor once the cars are on it. Tapping a car picks it (ringed in white and
teal), and tapping an empty square lets the selection go (`_creator_tap_board`). A car
already on the board is moved the same way a new piece is brought in (`_creator_lift_block`):
touching it lifts it off the board - so its own squares stop being in the way, while the rest
of the traffic keeps the colours it wore - and it rides unsnapped under the finger, held
where the finger took hold of it, with the squares it would snap to lit on the board. It is
the square the car was taken hold of by (`creator_carry_grab`) that goes under the finger
when the car is set down, so grabbing a car by its end and moving the finger a square takes
the lit squares and the car with it, rather than waiting for the middle of the car to catch
up. Letting go snaps it into those squares (`_finish_creator_carry`); a touch that lets go
without moving is only a tap and puts the car straight back, picked. A car let go where it
cannot go says so in the status line and goes back where it came from. A car carried off the
board - the finger outside it - is taken off the draft (`CAR REMOVED`), which is how cars are
deleted now that the old buttons are gone. The goal cars are the ruleset's, not the player's:
they keep to their own lane - carried off it, a goal car still snaps along its lane - and can
be slid along it but never turned, removed or carried into their exit (`GOAL CARS CANNOT BE
REMOVED`), since a goal car has to start at least one square short of it
(`_creator_anchor_for`).

Every draft is checked before it can be saved (`creator_check`) the same way a world's levels
are checked: `PuzzleSolver.validate` for the layout and a breadth-first search for a
solution. The search is capped at `CREATOR_SEARCH_STATES` positions so a draft too tangled to
prove cannot hold the editor up; a search that runs out of budget comes back `limited` and is
reported as such, rather than as having no solution. **SAVE** (`creator_save`) only keeps a
level with a proven solution, storing the search's par with it, and refuses a dead end or an
unproven board with a message in the status line and nothing written. **PLAY** tries the
draft out on the level screen; a layout that breaks the ruleset is refused, while a sound one
without a proven solution can still be played, just without a par.

Saved levels live in `user://custom_levels.json` (`custom_levels_path`,
`_load_custom_levels`, `_save_custom_levels`) as `{"levels": [{"id", "name", "ruleset", "par",
"blocks"}]}`, the blocks in the same shape as `scripts/level_data.gd`; a draft loaded from the
list is updated in place when saved again, a new one becomes the next `CUSTOM n`. Leaving the
editor (`_leave_creator`, the back button) puts a draft that has been saved away for good: the
next visit to the creator starts a new level with the goal cars on a clean board and a name of
its own, so another level can be built and saved beside the first. A draft that was never
saved is kept for the next visit. **SAVED**
opens the saved-levels card (`_draw_creator_saved`): up to `CREATOR_SAVED_PER_PAGE` levels a
page, each with its name, world and par, and **PLAY**, **LOAD** and **DEL** beside it, with
**PREV** / **NEXT** for the pages and **DONE** (or a tap off the card) to put it away. **LOAD**
puts the saved level into the editor under its own ruleset; **PLAY** loads it and starts the
test run straight away. A saved level built under a world that has not been finished -
something only an old or hand-made file can hold - can be neither loaded nor played until that
world is cleared, and the line above the card's page buttons says so
(`creator_saved_message`).

A custom level's test run is the same board, entry, undo, reset and win flow as a world's
level (`_begin_level` is shared), but kept out of the player's progress: `custom_play` marks
it, `par_of` reads its own par, no stars are banked and nothing is unlocked
(`_complete_level`). The world the ruleset belongs to lends it its rules, look and music, and
the win card's primary button is **CREATE**, returning to the editor on the draft it came
from - as does the **X**.

## Project layout

| Path | Purpose |
| --- | --- |
| `scenes/main.tscn` | Single scene; the whole UI is drawn by `game.gd`. |
| `scripts/game.gd` | World map, level grid, level creator, board rendering, input, progress. |
| `scripts/level_data.gd` | The three worlds and their levels. Add new levels here. |
| `scripts/puzzle_rules.gd` | Shared movement and delivery rules (taxis, goal cars) used by the game and solver. |
| `scripts/puzzle_solver.gd` | Rule-aware validation plus breadth-first search, with an optional position cap for the level creator. |
| `assets/sprites/vehicles/` | Top-down vehicle sprites (Civic, SUV, Bus, Taxi) from the MinZiin pack. |
| `assets/audio/music/` | One looping track per world: `village.mp3`, `town.mp3`, `city.mp3`. |
| `assets/audio/sfx/` | The short sounds and the car's own: `click1.ogg`, `rollover6.ogg`, `mouseclick1.ogg`, `switch33.ogg`, `car_start.ogg`, `car_drive.ogg`. |
| `assets/sprites/branding/app_icon.png` | The app icon, named by `project.godot`'s `config/icon`. |
| `tools/make_icon.gd` | Re-composes the app icon: the red Civic on its street. |
| `tools/extract_vehicle_sprites.py` | Re-extracts the vehicle frames from the source pack. |
| `tools/generate_playtest_levels.py` | The raw level generator and the pools of verified boards. |
| `tools/match_level_curves.py` | Rebuilds the three worlds to the same difficulty bands. |
| `tests/validate_levels.gd` | Headless test: validates and solves every level in every world (`--quick` skips the search). |
| `tests/gameplay_smoke.gd` | Headless test: drives the real scene with drag input. |

## Road surface

The level screen is dressed from the world's own map (`_play_grass`, `_play_road`,
`_play_kerb`, `_play_line`): the meadow is the pack's grass, `PLAY_GRASS` = `#38b764`, the
same green the level select lays under its streets for every world. The board itself is a
rounded plaza in the world's road material - the village plays on its dirt lane, the exact
`#ffcd75` of the pack's dirt tile with that tile's rose kerb (`#b13e53`) and teal shade
(`#257179`), while TRAFFIC TOWN and CROWDED CITY keep the asphalt plaza. The undo and reset
buttons and the result panel are cut from the same material, so the whole screen sits in
one palette. The goal cars' lanes are drawn as
full-width bands that run from one edge of the screen to the other, so the roads read
as passing through the level. `_draw_game()` in `game.gd` does this in layers:

1. the screen is grass (`_draw_play_ground`);
2. each goal lane is painted at full length (`_draw_screen_lanes`, `_draw_screen_lane`): a
   tinted band, edge to edge;
3. the street furniture stands over the lane paint (`_draw_play_props`, below);
4. the board is drawn over them as a rounded rectangle in the world's road material
   (`_draw_road`), and the lanes are re-tinted inside the play area. A lane is one opaque colour from edge to edge
   (`_play_lane_colour`): the world's road blended with its wash and forced opaque, so the
   lane reads the same on the grass, through the play area and off the far side, with no
   step where it crosses a wall and no translucent band left over the meadow. The wash is
   the world's own (`_play_lane_wash`): the city's red and blue, or for the village its kerb
   rose and shade teal at 0.2, so the lane tints the dirt instead of laying grey over it.
   The drive apron at the exit takes the same colour (`_bay_fill`);
5. a kerb and painted line outline the play area, cut open where a lane runs through a
   wall - the red car's entry and exit on the left and right, and the blue lane's
   opening over the top wall and its exit through the bottom one. The kerb straddles
   the plate's edge, the same way the kerb along a drive straddles the road's edge, so
   the two line up. Each mouth corner is rounded off with the same radius as the play
   area's own corners: `_mouth_corner()` fills the flare in the world's own road and
   strokes the turn in the world's kerb (`_play_road`, `_play_kerb`), covers the stretch of
   straight wall (kerb and painted line) the turn replaces, and draws the turn as a single
   stroke running from the wall, round the curve and on to the drive's cheek, so the edge
   has no join in it and nothing grey is left at the corner. The kerbs carried along a
   drive are the world's kerb too (`_drive_edges`);
6. the solid white edges of the marked lanes are drawn from one edge of the screen to
   the other (`_draw_lane_edges`), so the paint runs the whole length of the level, thin
   enough to sit well next to the border. At the cell where the red and blue runs meet
   each pair stops on the junction's corner, so neither lane's paint lands on the other
   while the two outlines still join up;
7. a dotted centre line is laid down the middle of every marked lane
   (`_draw_lane_centre_lines`) and runs unbroken from the entry, straight through the
   junction, to the finish line - the village leaves it out, since its lane is bare dirt;
8. a chequered finish line runs from the play area to the edge of the screen across
   every exit drive (not the entry or the top opening);
9. dashed lane lines fill in the rest of the grid, per cell, along the arms that
   `_road_arms()` reports as open. Cells on a marked lane are left blank so no dash
   ever crosses it, and a dash pointing at a lane stops dead on its edge. Only the city
   draws these (`_play_grid`); the village and the low-rise town leave their road bare.

The header sits along the top of the screen, on the close button's own line
(`_draw_header`): the level's name to the right of the close button and the move counter
(`used/limit`) at the far right margin, in thick white letters sized to fit between them.

The ground under the level is laid from the pack's own materials (`_draw_play_ground`) so
the screen matches the world's map: the village plays on its meadow, the low-rise town on
meadow with a cell of pavement round the level (`_footway_rect`; the fronts stand on its far
side), and the city on plain pavement wall to wall (`PLAY_PAVE`, the pack's flat slab
colour). The town's pavement is a cell wider than the screen's margin on each side, so the
creator's pages cut it to their own strip of the screen (`confined`), otherwise a page sliding
past its neighbour would paint its pavement over the page beside it.

Between that header and the play area the world's own fronts stand in rows
(`_draw_city_fronts`), their feet on the play area's own top edge so the level reads as a
street walled in by its buildings, the way the map shows it. They are drawn well above the
pack's map scale (`PLAY_FRONT_SCALE`) so they read bigger than the cars parked below them,
scaled down only as far as the strip between the header and that wall demands, and every
front is drawn whole - a stretch never cuts one off. A stretch too narrow for any of the
world's fronts at that scale takes one front at the street's own scale, running off the side
of the screen where that is where the stretch ends (the city's corner beside its exit road),
or shrunk to fill it where it is not; whatever a row leaves over is lined with street
furniture instead (`_draw_front_gaps`): lanterns and trees (and, in the city, its bins and
hydrants in place of the trees - the city has none; in the village, trees only, since the
village has no lanterns) at their full size - `LAMP_SCALE` / `TREE_SCALE` / `KERB_PROP_SCALE`
- set side by side along the gap. The strip above the play
area has nothing in its way, so a prop wider than the gap is not shrunk for it: it is simply
overrun by the prop, over the front beside it or off the edge of the screen.
The city stands a second row behind the first at the very same scale, a step higher, so its
rooflines show over the front ones. The stretch is split around any goal lane that leaves
through the top wall, so no front is ever stood on a drive.

The town and the city line both sides of the board with lanterns, one above the exit lane
and one below it on each side (`_draw_play_props`, `LAMP_SCALE`). The village leaves the
sides of its board clear: its scenery - the fronts in the strip above the play area and the
trees in the gaps between them (`_draw_front_gaps`, `TREE_SCALE`) - is all up there, and only
trees, since its map carries no lanterns. The lanterns stand tall enough to read true beside
the cars, so the scenery is drawn *before* the road: the goal lanes' paint goes down first
(`_draw_screen_lanes`), the lanterns over it, and the board plate over any part of a lantern
that reaches past the strip beside the level. Anything that would stand in the mouth of a
goal lane is dropped, the way the map keeps its street corners clear. The play area leaves a
wider strip than it used to either side so the furniture has somewhere to stand.

`PIXEL_GLYPHS` is a 5x7 bitmap font drawn as solid rectangles
(`_draw_pixel_text`), sized so both strings fit between the board's edges, so the text
is blocky rather than a smooth font.

The three controls are cut from the road's own materials (`_draw_road_button`): a face in
the world's road colour inside a kerbed rounded outline, with their marks in `_play_ink` -
white on the city's asphalt, dark brown on the village's pale dirt. Close sits in the
page's top-left corner and shows a red pixel cross; the foot of the screen holds the other two,
reset in its left corner and undo in its right, both spelling out their name - **RESET** and
**UNDO** - in the same pixel font, with undo dimmed when there is nothing to take back, so
they keep well clear of the board and of the exits along its edges. Icons are pixel art too
(`_draw_pixel_icon`), so the controls match the header.

Finishing a level dims the screen and raises a card (`_draw_win_popup`): **LEVEL CLEAR**,
the three stars earned as pixel stars, and the run's verdict under them - `_play_plate`
takes the world's road colour down dark enough that white text and gold stars read on it,
which the pale dirt would not. The card reveals itself (`_restart_win_reveal`, started by
`_complete_level`): the three stars pop in one after another - `WIN_STAR_DELAY` of nothing,
then each star `WIN_STAR_STAGGER` after the one before, each popping in over
`WIN_STAR_POP_TIME` with a little bounce (`_win_star_scale`), gold if earned and faint if not
(`_draw_win_star`) - and the verdict fades in over `WIN_TEXT_FADE_TIME` once the last star has
landed (`_win_text_alpha`). The verdict is `win_verdict_text` in one line, drawn run by run
from `win_verdict_runs` (`_draw_win_verdict`) so the numbers can be picked out in colour:
**PERFECT! x/y** for a three-star run, with both the moves and the par written in green
(`WIN_PAR_INK`) and the slash between them left white, and **NICE! x/y** for one or two
stars with the run's own moves in white against the level's par in green (`NICE! 6/5`); a
test run of a draft with no par of its own just says **PERFECT!** or **NICE!**. The buttons
run replay first, then the primary action on the right: **NEXT** - or
**LEVELS** on the last level of a page of five or of the world, which drops back to the level
list on the right page - cut in the meadow's green (`WIN_NEXT_FACE`, rimmed in
`WIN_NEXT_RIM`) so it is plainly the button to press, with **REPLAY** beside it in a quiet
slate (`WIN_QUIET_FACE`) that sits back on the dark card.

Cars fill their cell (bar a 2px inset), so the lane markings only show where the lane
is clear - the same way paint on a real road disappears under the traffic on it.

`_road_arms()` decides what connects where: every in-board neighbour counts as an open
side, and `_opens_off_board()` adds the drives where the cars come and go - the red
Civic enters at the left of the exit row and leaves at the right, and the blue Civic
leaves through the bottom wall in the world that has its second exit. The chequered
finish line marks each drive.

## Level select

The level select is a continuous street across the world's pages, built from the
Caruzzle city icon pack (`assets/sprites/city/city_icons.png`) on a 16 px grid at 2×
(`CITY_TILE`):

- each page is baked once into **two** images and then only blitted, so a page turn costs
  a few texture draws rather than a whole city: the ground and street behind the traffic
  (`_city_page_texture`, `_city_paint_page`) and the fronts, trees and street furniture
  standing over the road (`_city_page_front_texture`, `_city_paint_page_front`, painted by
  `_city_paint_scenery`). Both are made at the pack's own pixel scale - one atlas pixel to
  one image pixel - and drawn at `CITY_ART_SCALE`, so they look exactly as they would drawn
  tile by tile, and they are cached per world and page until the viewport changes.
  `_draw_level_select` draws the street, then the red Civic on it, then the scenery layer
  over both - each page's layer sliding with its own page - so a lantern, tree or house near
  the road stands in front of the road instead of being cut off by it, and the houses stand
  in front of the car; the stops are left out of the bake and drawn on top of everything, so
  stars and locks stay live while the pages slide. `_prefetch_pages` bakes the neighbouring
  pages a frame at a time while the map sits still, so a swipe never has to wait for a city
  to be built mid-gesture;
- the street is a four-tile-wide carriageway of the pack's asphalt tiles: plain asphalt
  (`CITY_ROAD_FILL`) with a marked lane down each side (`CITY_ROAD_DASH_H`, turned a
  quarter turn - baked once by `_city_dash_turned_image` - for the vertical runs), laid out
  as corridors in tile units (`_city_roads`). Lane paint stops at the corners
  (`_city_road_cells` flags the junctions);
- every page is a full S of straight runs with right-angled corners. Pages alternate
  between the S that falls from the top left and its mirror that climbs from the bottom
  left (`_city_roads` `down` / `up`), so the road leaves the right edge of one page and
  enters the left edge of the next at exactly the same rows, and every page mirrors the
  one before it. The S is generated from the page's own size rather than fixed in tiles:
  its three horizontal runs stand at `CITY_STREET_BANDS` (a quarter, a half and three
  quarters of the way down) and its arms turn at `CITY_STREET_INSET` across and
  `CITY_STREET_MARGIN` (5 tiles) short of the right edge, so a tablet - which has more tiles
  across than a phone - gets a longer street that still runs out of both edges, instead of a
  strip of rooftops where the road should have gone (`_city_page_grid`, `_city_street_grid`).
  The margin is a tile wider than it once was: the right arm's setback takes one tile of it
  and the page's rounded-up last tile is pavement, so five tiles are what it takes for a
  three-tile front to stand wholly beside the arm on the right rather than leaving that
  strip empty;
- the ground is laid under everything (`_city_paint_ground`, `CITY_PAVE`): every gap beside
  the street is footway, the pack's plain slab filling in and the kerbed slabs sitting on
  every tile that borders the road, so the blacktop and its footway always read as one run.
  The ground is clipped to the screen rather than to whole tiles, so it runs off the page
  with the road instead of stopping short;
- buildings fill the ground the theme gives them (the fronts come from `CITY_THEMES`,
  packed by `_city_building_layout`): fronts stand shoulder to shoulder wherever there is
  room, walking the pack so neighbours differ, and never on tiles another building stands on.
  They never stand on the street itself either: `_city_fits` refuses a front whose footprint
  touches a road tile, so a house's feet are always on the ground beside the road. The town
  and the city keep one square clear beside every road for their props to stand on
  (`_city_setback` = 1), while the village builds right up to the edge of its lane
  (`_city_setback` = 0). Each
  strip is packed from the road below it upwards and may go as many fronts deep as the theme
  allows, so where a strip is tall enough a second row stands behind the first and shows over
  its roofline; nothing is built below the lowest run of street, which leaves the strip along
  the foot of the page open for the dots, and nothing reaches the header
  (`CITY_BUILDING_TOP_ROW`). The fronts, trees and furniture are painted together in one
  pass (`_city_paint_scenery`), sorted by the row their feet stand on, so where two sprites
  share the same ground the one from below covers the one above it.
  `_city_repeats_above` turns down a front that would stack directly on its own kind, so
  the same sprite never stamps its way up a narrow strip - the spot is left empty instead,
  which keeps the rows broken up. Which front is tried at a spot comes from how far that
  spot is from the page's edge rather than from a running counter, so the fronts picked on
  one page line up with those on the next. Every front is kept wholly inside the page's
  own pixels (`_city_fits`, given the page's `frame`): the tile grid rounds its last partial
  column up, and a front stood in that sliver would be baked sliced off at the screen's
  right edge - visible in TRAFFIC TOWN, whose low-rise fronts are wide enough to reach into
  it. A prop at the page's edge is nudged the few pixels it takes to stay on the page
  (`_city_blit_prop`), so no tree, lantern or bin is sliced there either;
- the vertical stretches are planted rather than built: `_city_tree_spots()` runs a line of
  trees down each side of a vertical run, `CITY_TREE_SETBACK` tiles back from the kerb
  (clear of the lanterns on it) and every `CITY_TREE_SPACING` rows, and the tiles the scaled
  tree covers are reserved so no building stands on them or hides them. CROWDED CITY plants
  none - its blocks are left to the buildings. Trees and lanterns are drawn at
  `CITY_TREE_SCALE` / `CITY_LANTERN_SCALE` times the pack's own scale (`_city_blit_prop`
  resizes the sprite by nearest neighbour and stands it centred on its tile), so a tree
  stands as tall as a house and a lantern as tall as its eaves rather than as specks beside
  the roofs;
- street furniture stands on the kerb (`_city_furniture_layout`): a lantern every
  `CITY_LANTERN_SPACING` tiles (`CITY_LANTERNS`) and now and then a bin or a fire hydrant
  (`CITY_KERB_PROPS`) every `CITY_KERB_PROP_SPACING`, both on the pavement edge right beside
  the road, every kerb of it, in the square `_city_setback` keeps clear of the frontages - a
  lantern on the kerb below a street stands in front of the road, since the furniture is
  painted over the street, and its head covers part of the road. BUSY VILLAGE carries none of
  it (`props` is false for the village): its only props are trees;
- the page's five levels sit as stops on the street (`_city_road_stops` /
  `level_stop_point`, drawn by `_draw_level_stops`): one pinned to each of its four corners
  and one on the last run, short of where the road leaves the page. Their order follows the
  road from one page into the next. Each is a rounded square in the road's own
  materials, carrying the stars earned so far (from `level_star_count`), the level's number
  while it has not been played yet, or a padlock while it is still shut. The next level to
  play - the highest one unlocked in the world - is picked out with a gold rim. An unlocked
  stop showing its number carries the level's band *inside* the card, under the number
  (`_draw_level_stop_number`, `_draw_level_stop_light`): a horizontal traffic light in a dark
  pill across the foot of the card - **green** on the left, **amber** in the middle and
  **red** on the right - with one lamp lit for the band the level sits in (`level_band`, from
  its par): green for easy (par 5-9), amber for medium (10-14) and red for hard (15 and up).
  It is drawn with the number, so it turns away with it when the stop flips over to its stars
  and never shows on a shut level, which carries only its padlock;
- the red Civic cruises the street (`_draw_street_car`): it waits parked just onto the first
  stretch of the road, and every page that is opened or swiped to sends it in again from off
  the edge of the page, following the centreline (`STREET_CAR_SCALE`, `STREET_CAR_TIME`,
  `STREET_CAR_ENTRY`, `STREET_CAR_PARK`). It only comes onto a page whose first level is open
  (`_street_car_open`), so a page of nothing but shut levels is left without traffic on it.
  Side-on it is mirrored for a car going left rather than turned over, so its wheels stay on
  the ground; down a column it switches to the plan-view sprite, which turns whole. Picking a
  level drives it along the road to that level's stop - it pulls up just short of the card
  (`STREET_CAR_PULL_UP`) - and the level opens on arrival, so the tap reads as getting in and
  driving there. Drive time follows the distance (`STREET_CAR_DRIVE_SPEED`) within a floor and
  a cap (`STREET_CAR_DRIVE_MIN`/`STREET_CAR_DRIVE_MAX`), so a hop to the nearest stop still
  reads as a small journey rather than a flick. It is drawn over the baked page but under the
  stops;
- the header carries a back button, then the world's name with the gold star and the count of
  the stars gathered in that world beside it - the same `_draw_star_count` badge the world
  select tallies every world with, so the two screens count stars the same way. The writing is
  white, rimmed with a dark shadow, and the head of the screen carries a dark shade behind it
  (`_draw_level_shade`, `_level_shade_texture`) that is darkest along the very top and fades
  out before the first row of stops, so the name and count read against any bright facades
  showing through behind them;
- the pages of the street are swiped between exactly like the worlds, and there are no
  arrow buttons: `_draw_level_select` draws every page within a screen of `level_scroll`
  (the page under the middle of the screen, fractional while dragging) at its own offset,
  then draws that page's stops over it with `draw_set_transform` shifted to match - maps
  first, then every page's stops, so a stop is never covered by the page sliding in.
  `_drag_level` follows the finger, `_end_level_swipe` settles the nearest page over
  `WORLD_SWIPE_TIME` with a flick carrying one page over, and the ends give only
  `WORLD_OVERSHOOT`. `level_card_rect` keeps every stop wholly on its own page, so two
  pages on screen at once never crowd their stops together at the seam. A row of dots at the
  foot of the screen marks the page - `_draw_level_dots`, in the map's ink so
  they read on the light ground - with the same bleeding capsule as the world select, both
  drawn by `_draw_page_dots`. The row is also a quick scroll (`_begin_dots_scrub`,
  `_scrub_dots_to`, `_end_dots_scrub`): press it and, holding, slide left or right along it
  to pick the page under the finger instead of swiping page by page. The dot the finger
  points at swells (`DOT_GROW_SCALE`, `_grow_dots_target`) while the pages stay where they
  are, and the street turns to that page when the finger is lifted. The row answers across
  the whole width of the foot (`_dots_touch_rect`, `_page_dot_for_x` picks the nearest dot),
  while the settings cog keeps its corner.
- the stops show their numbers when the street is opened (whichever way it is reached, it
  opens on the numbers: `_reset_level_stops`); the star button in the foot's bottom-left
  corner (`level_star_button_rect`, `_draw_level_star_button`) - the settings cog's mirror on
  the other side of the dots - flips them over to their stars (`_toggle_level_stops`,
  `_flip_level_stops`), and pressing it again flips them back to their numbers. Every
  completed stop turns over, lowest level first and the first stop starting the moment the
  button is pressed (`_level_stop_turn`, no delay at all): the turn is a card flip about the
  stop's own middle - the number narrowing away, the stars opening out of the same middle
  (`_draw_level_stop_face`) - and the stops follow one another at `LEVEL_FLIP_STAGGER`, each
  turn taking `LEVEL_FLIP_TIME` (`_level_stop_flip`). Turning back to the numbers runs the
  same way round as turning to the stars, so the numbers come back lowest level first too.
  The stops stay as they are while the pages are swiped between (`_set_level_page` leaves
  `level_stops_flipped` alone), and a page with nothing to flip is left as it is.
- the next level up - unlocked but not completed yet, the furthest level reached
  (`_level_stop_active`) - turns over too, in its place in the order, to a row of three empty
  stars (the level has no stars yet). It wears the same plain border as every other stop.
- the furthest level reached in an unfinished world (`_level_stop_sheen`, the level to play
  next) is swept now and then by a pale sheen (`_draw_face_sheen`, `_start_level_sheen`): a
  slanted band of light crossing the stop's face, cut to the rounded face with
  `_clip_polygon` so no glint spills over the rim. One pass takes `LEVEL_SHEEN_SWEEP` and
  the stop then rests for `LEVEL_SHEEN_PAUSE` before the next passes - the long rest is what
  makes the glint catch the eye rather than blur. The loop runs for as long as the street is
  on show and is put away when the street is left; once the world's last level is beaten the
  world is finished and no stop wears the sheen any more.
  The star itself is `_level_star_colour`: black in BUSY VILLAGE, whose pale dirt a gold star
  barely shows on, and `STAR` gold on the darker tarmac of TRAFFIC TOWN and CROWDED CITY.

Each world's map has a look of its own, picked by world id in `CITY_WORLD_THEMES` through
`_city_theme()` and described in `CITY_THEMES` (which fronts it builds, whether its street
carries lane paint, how many tiles of footway ring the road before meadow takes over, how
deep fronts may stack, whether the kerb carries street furniture at all, and how many tiles
of ground beside the road are kept clear of buildings for it):

- **BUSY VILLAGE** is a village (`village`). The carriageway becomes a dirt lane
  (`_city_paint_lane`) laid from the pack's dirt-and-grass set: plain yellow fill
  (`CITY_VILLAGE_ROAD_FILL`) with `CITY_VILLAGE_ROAD`'s nine edge pieces picking their
  grass border from whichever sides of the lane are open to the field, so the lane melts
  into the meadow and no kerb is needed. The lane runs off the page at either side, so its
  edges never close there and the road carries on from page to page without a seam. The ground is the pack's plain grass
  (`CITY_FIELD`) everywhere the lane is not, buildings are small houses only
  (`CITY_VILLAGE_BUILDINGS`, one deep rather than `CITY_MAX_DEPTH` so they never pile up)
  and stand right at the edge of the lane (`setback` 0), and there is no street furniture at
  all - no lanterns, bins or hydrants: trees are the village's only props.
- **TRAFFIC TOWN** is the low-rise town (`lowrise`): the towers are gone and only the
  two-storey fronts are built (`CITY_LOW_BUILDINGS`, weighted towards the warm red and plum
  roofs and away from the blue ones), one front deep like the village so the rows stay
  sparse; the street is bare asphalt with no lane paint, since one lane needs no dividing
  line; its buildings stand a square back from the road (`setback` 1), leaving the pavement
  edge to its lanterns, bins and hydrants; and the footway is only `verge` = 2 tiles wide
  around the road, with grass (`CITY_FIELD`) beyond it, so the page is no longer paved wall
  to wall.
- **CROWDED CITY** keeps the city - asphalt with lane paint, kerbed pavement, two fronts
  deep, the fronts a square back from the road (`setback` 1) - but builds predominantly in
  blue (`CITY_BLUE_BUILDINGS`: the teal and glass fronts, with the red tower as the odd
  accent). It plants no trees: its vertical stretches are built on like the rest of the
  blocks, and its kerbs carry lanterns, bins and hydrants.


## Vehicle sprites

Vehicles come from the "Topdown Cars" pixel pack by **@MinZiin_**
(<https://minzinn.itch.io/>, licensed **CC BY 4.0**). The framing the game uses is
extracted into `assets/sprites/vehicles/` by `tools/extract_vehicle_sprites.py`,
which reads the pack from `Documents\Sprites\Caruzzle\Cars`:

| Pattern | Used for |
| --- | --- |
| `civic_red_h.png` / `civic_red_v.png` | the red target car (Civic) |
| `civic_blue_h.png` / `civic_blue_v.png` | the blue second goal car in CROWDED CITY |
| `taxi_yellow_h.png` / `taxi_yellow_v.png` | the drivable taxis in TRAFFIC TOWN and CROWDED CITY |
| `suv_<colour>_h.png` / `suv_<colour>_v.png` | 2-cell blockers (SUV) |
| `bus_<colour>_h.png` / `bus_<colour>_v.png` | 3- and 4-cell blockers (Bus) |

`_h` is the top-down side view facing **right, toward the exit**, used for horizontal
blocks; `_v` is the front-on view used for vertical blocks. Each sprite is stretched
to fill its block exactly so the occupied cells are unambiguous.

## App icon

`assets/sprites/branding/app_icon.png` (1024×1024, named by `config/icon` in
`project.godot`) is the red Civic standing in the middle of a street: grass verges, red
kerbs, dark asphalt and the white dashes of the lane, all from the level screen's own
palette (`PLAY_GRASS`, `PLAY_DIRT_KERB`, `CITY_ROAD_FILL`). The car is the same
`civic_red_h.png` the game uses, doubled whole 12× so its pixels stay square. It is
composed rather than hand-drawn, so it follows the game's art - regenerate it with:

```powershell
& $godot --headless --path . --script res://tools/make_icon.gd
```

The red target is always the red Civic. Blocker colours come from `green`, `magenta`,
`brown` and `white` and are picked greedily at level start so that two touching
vehicles never share a colour, which keeps neighbouring blocks readable. Red, blue and
yellow belong to the goal cars and taxis alone, so a drivable car can never be
mistaken for a normal one. In the rare crowded corner where four colours are not
enough, the touching car is drawn a shade darker so the pair still reads as two cars
(`_assign_block_shades`). Taxis and goal cars are never shaded - a taxi is always exactly
the same yellow, so two taxis on one board read as two taxis rather than as a light and a
dark one.

```powershell
python tools/extract_vehicle_sprites.py
& $godot --headless --path . --import
```

## Music and sound effects

Each world has a track of its own, `assets/audio/music/village.mp3`, `town.mp3` and
`city.mp3` (`MUSIC_TRACKS`), played looping through one `AudioStreamPlayer` the game makes for
itself (`_load_music`). The track follows the world that is on show - the world select's
current world, the world whose levels are open, the level being played - so the music never
changes under the player as they move between the three screens of the same world
(`current_track`, `_update_music`). A change fades the old track out and the new one in over
`MUSIC_FADE` rather than cutting it (`_set_music`); asking for the track that is already
playing does nothing, so opening a level or coming back to its list leaves the music running.

A cog opens the **settings**: in the bottom-right corner of the world select and of the level
select (`_settings_button_rect`, `_draw_settings_button`), and in the top-right corner of a
level being played, opposite the close button (`game_button_rects`), where the move counter
makes room for it. The one cog on the screen on show is `settings_button_rect`. The cog is
drawn from its own points (`_draw_gear`) - a toothed wheel with the hole punched in the
button's face colour - rather than stamped from a small pixel pattern, which at button size
only ever reads as a circle. The menu is a card over the screen with a switch for the music
and one for the sound effects, **SFX** (`_draw_toggle`), a **PRIVACY NOTICE** link
(`_draw_privacy_link`) and a **DONE** button, drawn by `_draw_settings`. Tapping anywhere off
the card closes it too. Both switches are kept in the same config file as the progress
(`settings` section), so they survive a restart. The music switch fades the music out and
remembers not to bring it back on a later world change; the SFX switch is stored the same way
for the sound effects to come - nothing reads it yet. The menu is reachable from the world
select, the level select and a level under way (`settings_available`), and from the level
creator - which has no cog of its own - not at all.

The privacy notice link opens `PRIVACY_NOTICE_URL` (`https://ferdifuchs22.github.io/Caruzzle/privacy-caruzzle.html`)
in the device's browser through `OS.shell_open` (`open_privacy_notice`), with the settings card
left up behind it. The smoke test swaps `privacy_notice_opener` for a recorder so no browser is
launched during the run.

The headless test runs have no one to listen, and a playback started there outlives the run, so
the music is only ever put on the player's stream in them (`headless_audio`) - everything that
decides what should be playing still runs, which is what the smoke test checks.

The short sounds are five one-shots in `assets/audio/sfx/` (`SFX_CLIPS`), played on a pool of
`SFX_VOICES` players so a tap that lands while another sound is ringing is still heard
(`_load_sfx`, `play_sfx`):

| Sound | File | When |
| --- | --- | --- |
| `select` | `click1.ogg` | picking a world from the map, the **X** that leaves a level, the win card's primary button (**NEXT**/**LEVELS**/**CREATE**), the **DONE** that puts the settings away, **SAVE** and a loaded level |
| `swipe` | `rollover6.ogg` | turning a page, on the world map, the level map or the creator's worlds, moving a car on the board — dragging one along its lane or swiping a taxi — and setting a car down or moving one in the level creator |
| `press` | `mouseclick1.ogg` | opening the settings, the privacy notice link in the settings, the back button on the level map, the star button that flips the level stops over, **UNDO**, **RESET**, the win card's **REPLAY**, and the creator's piece cards, a car dragged off the board, **SAVED** and its card's controls |
| `toggle` | `switch33.ogg` | throwing either switch in the settings menu |
| `error` | `back_001.ogg` | something the game cannot do: taking hold of a car on the board once the move budget is spent (`_pointer_down`), and setting a car down in the level creator where it is refused — no room for it, or a goal car carried off the board (`_finish_creator_carry`) |

`play_sfx` does nothing while the SFX switch is off - and the switch's own click is started
before the effects are muted going off, and the switch is opened before it sounds coming back on,
so it is heard either way.

The red Civic has two sounds of its own (`CAR_SFX`), longer than the clicks and so given their
own players (`play_car_sfx`, `CAR_SFX_VOLUME`):

| Sound | File | When |
| --- | --- | --- |
| `start` | `car_start.ogg` | the level list is opened and the car drives onto it - opening a world, or coming back from a level (`_announce_street_car`) |
| `drive` | `car_drive.ogg` | the car pulls away: over to a level the player picked, onto the page a swipe brings in, on to the next level from the win card, and out through the exit once it reaches the finish line (`_drive_to_level`, `_set_level_page`, `_win_primary`, `_start_exit`); and a taxi drives off down its lane when it is swiped (`_drive_taxi`) |

Turning a page of the street also clicks (`swipe`), since turning the worlds does; the car drives
onto the page with it - unless that page's first level is still shut, in which case no car drives
on and the page turns silently. A drive is left to play out rather than being cut off - starting a
level asks for no sound of its own, and a clip already playing is not restarted. What the car does
say cuts off the other of the two, so `start` and `drive` never talk over each other. The clips
were converted from the source `.m4a` files to Ogg Vorbis, which is what Godot imports. They are
sound effects, so the SFX switch silences them too.

## Controls

A level opens with its goal cars driving in along the street that leads into their places - the
red Civic in from the left along its exit row, the blue Civic of CROWDED CITY down its column
(`_play_entry`); nothing can be dragged until they have arrived. Each one starts clear of the
grid, its nose on the wall of the level, so the level reads as newly arrived at from the one
before it: a car coming down a column waits in full on the street above, while one coming in
along a row shows its nose at the edge of the page, the level being as wide as it is. They
drive onto their squares over a time that follows the length of the run (`ENTRY_SPEED`,
`ENTRY_TIME`). Where traffic stands between a goal car and the wall it starts from behind that
traffic instead, and a goal car boxed in on both sides simply starts in its place. The rest of
the traffic is already parked on the board from the first frame, so the puzzle reads at a
glance and only the goal cars have anything to do.

Drag a vehicle along its track to move it; one drag is one move, however far it
slides. The car is held where your finger is while you drag - free of the grid, and
clamped to the room it actually has, so it stops against a neighbour instead of sliding
through it - and only settles into the nearest cell when you let go. The move is counted
when you release the vehicle, so a drag that ends where it started costs nothing.

**Taxis** are not pushed cell by cell: grab one and swipe along its lane (`TAXI_SWIPE`) and
it drives off that way, gliding down its lane (`TAXI_TIME`) as far as it can before something
blocks it. That costs one move, and a swipe across its lane drives it nowhere. Swiping a taxi
plays the car's own drive sound (`car_drive.ogg`, `_drive_taxi`) along with the swipe, so the
taxis in TRAFFIC TOWN and CROWDED CITY pull away like the car on the level list does; the
cars you push make only the swipe.

In **CROWDED CITY** a car is delivered once it reaches its own exit: the red Civic when
it reaches the right edge of the exit row, the blue Civic when it reaches the bottom
wall in the bottom exit column (the second-to-last column, whose lane comes in over
the top wall, crosses the red lane and finishes at the chequered line on the bottom
edge). Delivered cars leave the board and the level ends when both are gone.

The move counter in the header shows `used/limit`. Once the limit is spent the counter
turns orange and you can no longer drag anything, so you have to undo or reset; taking hold of
a car anyway answers with the `error` sound and leaves it where it is. The
undo and reset buttons sit in the two bottom corners of the screen, below the board and clear
of its exits; undo puts the model straight back where it
was but eases the cars across to their old cells over `UNDO_TIME` instead of snapping,
and reset does the same for every move at once - as if undo were tapped until the board
was back at its opening position - only quicker (`RESET_TIME`). The **X** in the top-left corner
leaves the level and goes back to the level list, and the cog in the top-right corner opens the
settings over the level. Each goal car drives on down its lane and off the screen the moment it reaches its
exit (`_start_exit`, `EXIT_TIME`), independently of the other: in CROWDED CITY the blue car
can be seen leaving while the red one is still boxed in. The result popup waits for the
last of them to go, so it never replays a car that has already left. The popup's
**NEXT** button goes straight to the next puzzle and its **REPLAY** button starts the
same level again.

## Safe area

A phone's notch and home indicator are never drawn over: the game reads the display's own safe
area (`safe_area`) and keeps everything that hugs an edge of the screen inside it. The display
reports the safe area in screen pixels, so `safe_area_in` scales its insets into the game's own
coordinates against the window the game is stretched over; a reading that is not a genuine
inset inside the window - every desktop, whose "safe area" is a whole screen a window only
partly covers - gives the whole screen back, and so does the headless test run. The rows that
stand at the top start below the notch: the world map's title and star total, the headers and
back buttons of the level select and the creator (`_back_button_rect`, `_creator_rects`), and
the level's close button, name, move counter and settings cog (`game_button_rects`,
`_draw_header`). The rows at the foot stand above the home indicator: undo and reset
(`game_button_rects`), the page dots of both carousels (`_world_dots_baseline`,
`_level_dots_baseline`) and the cogs and the creator's pill (`_settings_button_rect`), and the
creator's whole foot - status line, tray, actions and dots (`_creator_rects`). The smoke test
pins an iPhone's safe area over the game (`safe_area_override`) to check each of those rows.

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

`taxi: true` makes a car a taxi: it cannot be pushed a cell at a time, only swiped along its
lane, and then it drives until it is blocked. A level may hold several taxis; they are always
drawn in yellow.

A `dual` world needs **exactly two** goal cars: the red Civic horizontal on the exit
row and the blue Civic starting vertical in the bottom exit column
(`BOTTOM_EXIT_COL`, currently 4) so it can leave through the bottom wall. Neither goal
car may start in its exit, and goal cars may never be taxis. Dual levels also carry
taxis, so both rules apply at once.

`par` is the minimum number of moves under that world's rules - one drag or one taxi swipe
tap each - and the move limit is derived from it. The test suite fails if a stored
`par` no longer matches the solver, so edit the level and re-run
`Godot: Validate levels` to catch drift. Level layouts are validated at startup, and
the solver is only used by the test suite.

## Generating levels

The three worlds are built from the same difficulty bands by
`tools/match_level_curves.py`: **15 easy (par 5-9), 20 medium (10-14) and 15 hard
(15-25)** per world, in that order. It takes boards from the levels already in
`scripts/level_data.gd` and from the pools `generate_playtest_levels.py` collected, and
where a band runs short it grows a board into it - adding a car at a time and checking
the result with a rule-aware breadth-first search (taxis slide to their stop, goal cars
can be delivered) - so the added difficulty is real:

```powershell
python tools/match_level_curves.py --minutes=20           # fill the cache, report
python tools/match_level_curves.py --minutes=20 --write    # rebuild scripts/level_data.gd
python tools/match_level_curves.py --report                # what is on hand, no work
```

Growing boards is the slow part and is cached in `tools/.pool_curve.json`, so a run can
be stopped and started again and it carries on from the boards it already has; each run
picks up where the last left off. `--write` reorders each world's levels into the bands
(keeping that world's level names), spreads them evenly across the pars of each band and
labels them `EASY` / `MEDIUM` / `HARD`. Boards at pars above 25 are left out. Generation
uses one process per core; pass `--workers=N` to limit it. Both `dedupe` and `unique` drop
near-copies as well as exact repeats: two boards may share no more than `SIMILAR_SHARED`
(7) blocks of the same shape - position, length, orientation and whether a car is a goal
car, taxi or plain car, colours ignored - so growing several boards from one seed can no
longer fill a hard band with the same puzzle plus a car or two. After writing, run the
game's own validator over the result.

`generate_playtest_levels.py` remains the raw generator and pool builder: it collects
verified boards per rule (`POOL_TARGETS`) into `tools/.pool_play_<rule>.json`, including
the taxi levels that cannot be solved without driving a taxi (`TAXI_FEATURE_SLOTS`, held
in `.pool_play_taxi_feature.json`), and can regenerate a whole file on its own. Neither
tool ever keeps a board where a goal car could leave in a single drag
(`goal_leaves_at_once`) - the validator rejects one too - so the dual world's two exit
cars always have to be worked out:

```powershell
python tools/generate_playtest_levels.py
```

## Running the checks

Both checks boot real Godot in headless mode, so script, scene, and rule errors
surface exactly as they do when you play the game.

```powershell
$godot = "C:\Program Files\Godot_v4.8.exe\Godot_v4.8-stable_win64_console.exe"

# Level data: schema, solvability, and replay of every solution (slow: it searches
# every level for its shortest solution, so run it when levels or rules change)
& $godot --headless --path . --script res://tests/validate_levels.gd

# Same checks without the search: layout, par floor, difficulty ramp, colours,
# rule-specific shape, goal cars held back and no two levels of a world being
# near-copies (`_check_distinct_levels`). Fast, so use it for changes that
# cannot affect gameplay such as art, layout or UI work
& $godot --headless --path . --script res://tests/validate_levels.gd -- --quick

# Gameplay: staged tutorials, level selection, drag input, win detection, the level creator and custom levels
& $godot --headless --path . --script res://tests/gameplay_smoke.gd
```

Both exit with code `0` on success and `1` with `FAIL:` lines otherwise, so they can
run in CI. In VS Code, the `Godot: Check all` task runs both, and `Godot: Run project`
launches the game; script errors are reported in the Problems panel. The Godot paths
used by those tasks live in `.vscode/settings.json` (`godotTools.editorPath.godot4`
and `slidingPuzzle.godotConsole`) - update both if the editor moves.
