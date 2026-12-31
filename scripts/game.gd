extends Control

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")

const BOARD_SIZE := 6
const LEVELS_PER_PAGE := 5
const STARTING_UNLOCKED := 1
const BACKGROUND := Color("#101923")
const PANEL := Color("#1b2935")
const PANEL_LIGHT := Color("#253847")
const CELL := Color("#192732")
const TEXT := Color("#f3f5ef")
const ACCENT := Color("#53ddbf")
const VEHICLE_DIR := "res://assets/sprites/vehicles"
## Road surface: sampled from the Caruzzle road kit so the board matches the vehicles.
const ROAD_ASPHALT := Color("#6c6c6c")
const ROAD_GRASS := Color("#a0c070")
const ROAD_KERB := Color("#c89870")
const ROAD_LINE := Color("#8e8e8e")
## The level screen wears the same clothes as the world's map. The meadow is the pack's grass
## everywhere, and the village plays on its dirt lane rather than grey asphalt: the same
## yellow, the same rose kerb and the same teal shade that the lane tiles carry.
const PLAY_GRASS := Color("#38b764")
## The pack's plain pavement slab, which is one flat colour, so a footway costs one rect.
const PLAY_PAVE := Color("#94b0c2")
const PLAY_DIRT := Color("#ffcd75")
const PLAY_DIRT_KERB := Color("#b13e53")
const PLAY_DIRT_SHADE := Color("#257179")
const PLAY_DIRT_LINE := Color("#e0a45e")
## Width of the kerbed verge around the board, as a fraction of a cell.
const ROAD_RIM := 0.11
## The goal cars' runs are tinted, edged in white and dotted down the middle, like a
## marked lane on a real road: the red Civic has the exit row, the blue Civic its exit
## column.
const ROAD_LANE_RED := Color("#8a625c")
const ROAD_LANE_BLUE := Color("#5a6f83")
const ROAD_LANE_EDGE := Color("#ffffff", 0.45)
## Where the lane's white edge lines sit inside the lane band, and how thick they are.
const LANE_EDGE_INSET := 2.0
const LANE_EDGE_WIDTH := 2.0
const FINISH_LIGHT := Color("#f2f2f2")
const FINISH_DARK := Color("#20242a")
const VEHICLE_KINDS := {2: "suv", 3: "bus", 4: "bus"}
## Space between a car and the edge of its cell.
const VEHICLE_INSET := 2.0
# Red, blue and yellow are reserved: red/blue for the goal Civics, yellow for taxis.
const VEHICLE_COLORS := {
	"suv": ["green", "magenta", "brown", "white"],
	"bus": ["green", "magenta", "brown", "white"]
}
const CIVIC_COLORS := ["red", "blue"]
const TAXI_COLOR := "yellow"
const RESERVED_COLORS := ["red", "blue", "yellow"]
## The level select is a tile map built from the Caruzzle city icon pack. Everything sits
## on a 16-pixel tile grid scaled 2x: the pavement is tiled, the street is the pack's own
## asphalt tiles, and the city around it is the pack's buildings, shops and trees.
## The world select's scenery is a grid of streets - three running up the screen and four
## across it - with the world's own buildings and meadow in the blocks between them, and
## traffic going along every one of them, in at one edge and out at the other.
const WORLD_STREETS_ACROSS := 3
const WORLD_STREETS_DOWN := 4
## How wide the streets are, in the pack's tiles.
const WORLD_STREET_TILES := 4
## How far across its street a car keeps, as a fraction of the street's width either side of
## the lane marking, so the traffic sits in the lane it is going down rather than straddling
## the middle of the road.
const WORLD_STREET_LANE := 0.18
## The scale every car of the traffic is drawn at, so none is shrunk to fit and the pixel art
## stays crisp. A bus is wider than a lane, so this is the largest whole scale that fits.
const WORLD_CAR_SCALE := 1.0
## How much clear street a car leaves between itself and the car it is following.
const WORLD_CAR_GAP := 3.0
## How far short of another car the traffic starts braking: a good way short when the car has
## to give way at a junction, so it slows and pulls up at the crossing; only a car's length or
## so when it has the right of way and merely has to keep clear.
## How far short of another car, or of a junction it has to give way at, the traffic starts
## braking, so a car slows and pulls up short rather than stopping dead on top of the car in
## front of it.
const WORLD_CAR_GIVE_WAY := 46.0
## The longest piece of a crossing the traffic is moved by at a time, so no car is ever caught
## out by a long frame and driven straight over the car in front of it.
const WORLD_TRAFFIC_SLICE := 0.002
## Which way the traffic on each street runs, the three streets up the screen first and then
## the four across it: `1` comes in at the top or left edge, `-1` at the foot or right one.
const WORLD_STREET_DIRECTIONS := [1, -1, 1, 1, -1, 1, -1]
## How long a car takes to cross the scene, and how far past each edge it starts and ends so
## it is seen coming in and going out rather than appearing on the edge.
const WORLD_CROSS_TIME := 16.0
const WORLD_CROSS_OVERSHOOT := 0.14
## How many rows the shade at the top and foot of the world select is made of.
const WORLD_SHADE_STEPS := 128
const CITY_MAP := "res://assets/sprites/city/city_icons.png"
const CITY_ART_SCALE := 2
const CITY_TILE := 16 * CITY_ART_SCALE
## The level screen's skyline may stand larger than the map's own art scale, so its fronts
## read bigger than the cars parked below them.
const PLAY_FRONT_SCALE := 3.6
## The packs' lanterns and trees are drawn well above their own scale so they stand at a
## believable size beside the cars and the fronts. The scenery about the level is drawn
## before the road, so a prop wider than the strip beside it is simply covered by the board
## rather than spilling over the play area. Bins and hydrants keep the smaller scale they
## always had.
const LAMP_SCALE := 4.5
const TREE_SCALE := 5.0
const KERB_PROP_SCALE := 3.5
## The pack's own pixel scale, which is the scale a page is baked at before being drawn.
@warning_ignore("integer_division")
const CITY_TILE_SOURCE := CITY_TILE / CITY_ART_SCALE
const CITY_INK := Color("#21263f")
const CITY_STAR := Color("#c0461f")
## Road tiles: plain asphalt, the lane-marked tiles and the fill colour under them.
const CITY_ROAD_FILL := Color("#333c57")
const CITY_ROAD_DASH_H := Rect2(80, 608, 16, 16)
## The street as corridors of road tiles, in tile units. The first page runs in from the
## left edge in an S; later pages come back in on the right where the page before left it
## and leave again further up, so the road joins from page to page.
## The street as corridors of road tiles, four tiles wide, in tile units. Every page is a
## full S of straight runs with right-angled corners: one page falls from the top left to
## the bottom right, the next is its mirror climbing back up, so the road leaves the right
## edge of one page and enters the left edge of the next on exactly the same rows.
## The runs are laid out for the page below and stretched to whatever page it is actually
## drawn on (`_city_roads`), so a wider or taller screen widens the street with it instead of
## leaving a strip of rooftops along the edge the road should run out of.
const CITY_PAGE_TILES := Vector2i(23, 40)
## Where the street's arms sit on the page: the three horizontal runs stand at these
## fractions of its height, and the left arm turns this far across it.
const CITY_STREET_BANDS := [0.25, 0.5, 0.75]
const CITY_STREET_INSET := 0.22
## Tiles of page left clear to the right of the street's right arm, so the road has somewhere
## to turn before it runs out of the page and a line of fronts still fits beside it: the
## arm's setback takes one more tile of that margin, and the page's rounded-up last tile is
## left to the pavement, so five tiles are what it takes for a three-tile front (48 px) to
## stand wholly on the right of the street.
const CITY_STREET_MARGIN := 5
## How wide the street's corridors are, in tiles.
const CITY_STREET_WIDTH := 4
## The red Civic that cruises the level select's street, drawn at this many pixels per sprite
## pixel so it keeps the pack's own proportions. Its position along the road is a fraction of
## the page's whole road, 0 where the road runs in and 1 where it leaves.
const STREET_CAR_SCALE := 1.8
## It comes in from this far behind the edge of the page, so it drives onto the page rather
## than appearing on it, and waits a little way in on the first stretch of the road.
const STREET_CAR_ENTRY := -0.09
const STREET_CAR_PARK := 0.12
## How long the car takes to drive in from off the page, and how long it takes per length of
## road when it drives over to a level. A short hop still takes its time (`STREET_CAR_DRIVE_MIN`)
## rather than flicking over in a couple of frames, and a long run is capped so it never races.
const STREET_CAR_TIME := 0.85
const STREET_CAR_DRIVE_SPEED := 1.5
const STREET_CAR_DRIVE_MIN := 0.6
const STREET_CAR_DRIVE_MAX := 1.6
## It pulls up this far short of a level's stop, so it stands beside the card, not behind it.
const STREET_CAR_PULL_UP := 0.05
## Pavement tiles: the kerbed edge and corner pieces plus the plain fill. The plain slab
## sits on its own next to the set.
const CITY_PAVE := {
	"plain": Rect2(336, 640, 16, 16),
	"t": Rect2(448, 608, 16, 16),
	"tr": Rect2(512, 608, 16, 16),
	"r": Rect2(512, 640, 16, 16),
	"br": Rect2(512, 704, 16, 16),
	"b": Rect2(448, 704, 16, 16),
	"bl": Rect2(416, 704, 16, 16),
	"l": Rect2(416, 640, 16, 16),
	"tl": Rect2(416, 608, 16, 16),
}
## The buildings that line the top of the street, taken from the pack as they are. Each
## front faces the bottom of its sprite, so a building is placed by its base.
const CITY_SPRITES := {
	"tower_a": Rect2(32, 32, 48, 96),
	"tower_b": Rect2(112, 32, 48, 96),
	"tower_c": Rect2(192, 32, 48, 96),
	"tower_d": Rect2(272, 32, 80, 96),
	"tower_e": Rect2(288, 272, 48, 96),
	"shop_a": Rect2(16, 176, 64, 48),
	"shop_b": Rect2(112, 176, 48, 48),
	"shop_c": Rect2(192, 170, 64, 54),
	"shop_d": Rect2(288, 176, 48, 48),
	"shop_e": Rect2(16, 278, 64, 42),
	"shop_f": Rect2(112, 278, 48, 42),
	"house_a": Rect2(288, 176, 48, 48),
	"house_b": Rect2(112, 278, 48, 42),
}
## Each world's map has a look of its own. World 1 is a village: the street is a dirt lane
## edged in grass, the ground is meadow rather than pavement, and only small houses are
## built. World 2 is a low-rise town: low fronts only, no lane paint - it is a single lane -
## and a strip of meadow beyond the footway. World 3 is the full city, in blue.
const CITY_WORLD_THEMES := {"downtown": "village", "taxi": "lowrise"}
## The village ground and lane, taken from the pack's dirt-and-grass set. The lane tiles
## carry their own grass edge, so a lane laid with them melts into the field around it.
const CITY_FIELD := Rect2(80, 816, 16, 16)
const CITY_VILLAGE_ROAD_FILL := Color("#ffcd75")
const CITY_VILLAGE_ROAD := {
	"plain": Rect2(256, 800, 16, 16),
	"t": Rect2(256, 768, 16, 16),
	"tr": Rect2(288, 768, 16, 16),
	"r": Rect2(288, 800, 16, 16),
	"br": Rect2(288, 832, 16, 16),
	"b": Rect2(256, 832, 16, 16),
	"bl": Rect2(224, 832, 16, 16),
	"l": Rect2(224, 800, 16, 16),
	"tl": Rect2(224, 768, 16, 16),
}
const CITY_VILLAGE_BUILDINGS := ["house_a", "house_b"]
## The low fronts, two storeys at most, that world 2 builds with instead of towers. It
## favours the warm red and plum roofs and keeps away from the blue ones.
const CITY_LOW_BUILDINGS := ["shop_f", "shop_c", "shop_f", "shop_a", "house_a", "shop_e"]
## World 3's fronts, chosen for their blue roofs and glass.
const CITY_BLUE_BUILDINGS := [
	"tower_b", "shop_b", "tower_c", "shop_d", "tower_e", "tower_d", "shop_a", "tower_a",
]
## How many tiles back from the kerb the trees stand: clear of the kerb along the road.
const CITY_TREE_SETBACK := 2
## The map's own trees and lanterns stand well above the pack's pixel scale so they read at
## the size the buildings around them give them rather than as specks beside the roofs.
const CITY_TREE_SCALE := 2.0
const CITY_LANTERN_SCALE := 2.0
## How many rows apart the trees stand down each side of a vertical stretch: enough for the
## scaled trees to stand without their canopies crowding one another.
const CITY_TREE_SPACING := 6
## Buildings also stop below this row, which keeps the world's name and its buttons clear.
const CITY_BUILDING_TOP_ROW := 4
## How many building fronts may stand over the same tile, so a row behind another still
## shows over its roofline.
const CITY_MAX_DEPTH := 2
## What each look is built from: the fronts it uses, whether its street carries lane paint,
## how many tiles of footway ring the road before the ground turns to meadow (`verge` - 0
## paves the whole page, and the village needs none because its lane tiles carry their own
## grass edge), how many fronts may stand over one another, whether the kerb carries street
## furniture at all (`props` - lanterns, and the bins and hydrants among them; the village
## keeps only its trees), and how many tiles of the ground beside the road are kept clear of
## buildings for that furniture to stand on (`setback` - the town and the city leave a square,
## the village builds right at the edge of its lane).
const CITY_THEMES := {
	"city": {"buildings": CITY_BLUE_BUILDINGS, "paint": true, "verge": 0, "depth": CITY_MAX_DEPTH, "props": true, "setback": 1, "grid": true, "lane_paint": true},
	"lowrise": {"buildings": CITY_LOW_BUILDINGS, "paint": false, "verge": 2, "depth": 1, "props": true, "setback": 1, "grid": false, "lane_paint": true},
	"village": {"buildings": CITY_VILLAGE_BUILDINGS, "paint": false, "verge": 0, "depth": 1, "props": false, "setback": 0, "grid": false, "lane_paint": false},
}
## The stops on the street: a raised face with a light rim, dimmed while the level is shut.
const CITY_STOP_FACE := Color("#2b3550")
const CITY_STOP_RIM := Color("#c8d8e2")
const CITY_STOP_SHUT := Color("#1d2437")
const CITY_STOP_SHUT_RIM := Color("#4c5a78")
## One street lantern every this many kerb tiles, and one bin or hydrant every
## CITY_KERB_PROP_SPACING, so there are only a few of them along the whole street. The
## lanterns are set further apart than they once were: they stand twice as tall now.
const CITY_LANTERN_SPACING := 8
const CITY_KERB_PROP_SPACING := 21
## The trees that line the vertical stretches.
const CITY_TREES := {
	"tree_a": Rect2(382, 510, 18, 31),
	"tree_b": Rect2(413, 513, 18, 28),
}
## The street lanterns that stand on the kerb.
const CITY_LANTERNS := {
	"lamp_a": Rect2(388, 416, 9, 32),
	"lamp_b": Rect2(468, 416, 9, 32),
	"lamp_c": Rect2(499, 417, 9, 31),
}
## The odd bin and fire hydrant dotted along the kerb.
const CITY_KERB_PROPS := {
	"bin": Rect2(401, 160, 14, 16),
	"hydrant": Rect2(466, 162, 10, 14),
}

## Where the difficulty bands break, as the level stops' traffic lights show them: a level
## at or under `EASY_PAR_MAX` is green, at or under `MEDIUM_PAR_MAX` amber, and the rest red.
const EASY_PAR_MAX := 9
const MEDIUM_PAR_MAX := 14

const WARNING := Color("#ff9d65")
const STAR := Color("#f6c453")
const CLOSE_RED := Color("#e2544a")
## The two buttons on the level-clear card. The next level is the one to press, so it is the
## meadow's green with a bright rim and dark lettering; replay is a quiet slate that sits back
## on the dark card, lettered in near white.
const WIN_NEXT_FACE := Color("#38b764")
const WIN_NEXT_RIM := Color("#a7e86b")
const WIN_NEXT_INK := Color("#10281a")
const WIN_QUIET_FACE := Color("#414c66")
const WIN_QUIET_RIM := Color("#6f7d99")
const WIN_QUIET_INK := Color("#dfe7f2")
## The green the verdict writes its numbers in: the level's par on a NICE! card, and both
## the run's own moves and the par on a PERFECT! one.
const WIN_PAR_INK := Color("#5fd97b")
## The level-clear card's reveal: the three stars pop in one after another - the first
## `WIN_STAR_DELAY` after the card appears, each the next `WIN_STAR_STAGGER` after the one
## before and taking `WIN_STAR_POP_TIME` to land - and the verdict under them fades in over
## `WIN_TEXT_FADE_TIME` once the last star has landed.
const WIN_STAR_DELAY := 0.2
const WIN_STAR_STAGGER := 0.22
const WIN_STAR_POP_TIME := 0.22
const WIN_TEXT_FADE_TIME := 0.3
## Icons are pixel art like the header text, so the controls match the rest of the
## screen: every "#" is one square, scaled to fit the button. `CLOSE_ICON` is the X that
## closes a level and the X on the back button of the level select and the creator alike.
const CLOSE_ICON := [
	"##...##",
	"###.###",
	".#####.",
	"..###..",
	".#####.",
	"###.###",
	"##...##",
]
const STAR_ICON := [
	"....#....",
	"...###...",
	"...###...",
	"#########",
	".#######.",
	"..#####..",
	"..#####..",
	".##...##.",
	"##.....##",
]
## The padlock that sits on a level that has not been opened yet.
const LOCK_ICON := [
	"..###..",
	".#...#.",
	".#...#.",
	"#######",
	"###.###",
	"###.###",
	"#######",
]
## The cog that opens the settings from the world select and the level select is drawn from
## its own points by `_draw_gear`, so it needs no pattern here.
## The music: one track per world, played over the world select, the level select and the
## levels themselves, whichever world is on show.
const MUSIC_TRACKS := [
	"res://assets/audio/music/village.mp3",
	"res://assets/audio/music/town.mp3",
	"res://assets/audio/music/city.mp3",
]
## The short sounds the taps and swipes make. `select` is picking a world and leaving a level,
## `swipe` turning a page, `press` opening the settings and working its buttons, `toggle` the
## switches in the settings menu, and `error` the answer when something cannot be done - taking
## hold of a car with no moves left to spend on it, or setting a car down where the level
## creator cannot take it.
const SFX_CLIPS := {
	"select": "res://assets/audio/sfx/click1.ogg",
	"swipe": "res://assets/audio/sfx/rollover6.ogg",
	"press": "res://assets/audio/sfx/mouseclick1.ogg",
	"toggle": "res://assets/audio/sfx/switch33.ogg",
	"error": "res://assets/audio/sfx/back_001.ogg",
}
## How many of the short sounds may be in the air at once, and how loud they play.
const SFX_VOICES := 4
const SFX_VOLUME := -4.0
## The red Civic's own sounds: `start` as it drives onto the level list and `drive` as it pulls
## away - over to a level the player picked, on to the next one, and out through the exit. They
## are longer than the clicks, so they get players of their own rather than sharing the pool.
const CAR_SFX := {
	"start": "res://assets/audio/sfx/car_start.ogg",
	"drive": "res://assets/audio/sfx/car_drive.ogg",
}
const CAR_SFX_VOLUME := -3.0
## How loud the music plays, and how long it takes to fade in or out when the world changes or
## the player turns it off and on. `MUSIC_SILENT` is far enough down to be inaudible.
const MUSIC_VOLUME := -6.0
const MUSIC_FADE := 0.7
const MUSIC_SILENT := -60.0
## How many positions the level creator may look at when it checks a draft for a solution.
## A draft needs a proven solution before it can be saved, and the search has to answer while
## the player waits, so a board too tangled to prove inside this budget is reported rather
## than left searching.
const CREATOR_SEARCH_STATES := 25000
## How many saved custom levels the saved-levels card shows on a page.
const CREATOR_SAVED_PER_PAGE := 4
## How long a custom level's name may be.
const CREATOR_NAME_LENGTH := 10
## The strip of pieces: how tall its plate is, as a fraction of the screen's height, how much
## air the plate keeps round its pieces (`CREATOR_STRIP_PAD`, a fraction of its height) and how
## far apart the pieces are laid along it (`CREATOR_STRIP_GAP`, in squares of their own grid).
## The plate runs the length of the board and each piece takes only the room it needs, so every
## piece a world offers fits along the strip without scrolling.
const CREATOR_STRIP_HEIGHT := 0.11
const CREATOR_STRIP_PAD := 0.1
const CREATOR_STRIP_GAP := 0.8
## The strip left clear over the editor's board for the world's fronts and props to stand in,
## as a fraction of the screen's height.
const CREATOR_FRONT_ROOM := 0.16
## How far a touch on a piece card has to pull away from the strip before the model comes with
## it, and how far a sideways drag has to go before it turns the strip instead.
const CREATOR_STRIP_PULL := 14.0
## The colour each car length wears on the strip, so the three lengths read apart at a glance.
## The buses' sprites are all but white whatever colour they are named - only the band along the
## bottom of the sprite takes the colour - so the two bus lengths take the two that differ most:
## the magenta bus' near-black band against the white bus' pale one.
const CREATOR_LENGTH_COLORS := {2: "green", 3: "magenta", 4: "white"}
## The tutorial card: a share of the screen, capped so it does not stretch across a tablet,
## and the padding it keeps around its contents as a share of its own width.
const TUTORIAL_PANEL_WIDTH := 0.88
const TUTORIAL_PANEL_HEIGHT := 0.68
const TUTORIAL_PANEL_MAX_WIDTH := 640.0
const TUTORIAL_PANEL_MAX_HEIGHT := 880.0
const TUTORIAL_PANEL_PAD := 0.055
## The three moments the tutorial opens: entering a world's level list, entering a level, and
## leaving a level for the level list. Each part is shown once, in that order.
const TUTORIAL_STAGE_LEVELS := "levels"
const TUTORIAL_STAGE_PLAY := "play"
const TUTORIAL_STAGE_STREET := "street"
const TUTORIAL_STAGE_CREATE := "create"
const TUTORIAL_STAGES := [TUTORIAL_STAGE_LEVELS, TUTORIAL_STAGE_PLAY, TUTORIAL_STAGE_STREET]
## The optional checkbox on the tutorial: ticking it before closing mutes only the tutorial
## being shown.
const TUTORIAL_OPT_OUT_LABEL := "DON'T SHOW THIS AGAIN"
## The privacy notice linked from the settings menu, opened in the device's browser.
const PRIVACY_NOTICE_URL := "https://ferdifuchs22.github.io/Caruzzle/privacy-caruzzle.html"
const PRIVACY_NOTICE_LABEL := "PRIVACY NOTICE"

var worlds: Array = LevelData.get_worlds()
## Playtesting switch: while true every world and level is open, ignoring the star
## gates. Keep it false for the progression players see.
var playtest_unlock_all := false
var screen := "worlds"
var world_index := 0
var level_index := 0
var level_page := 0
## The level pages slide exactly like the world select's: `level_scroll` is the page under
## the middle of the screen, fractional while a swipe drags the pages along.
var level_scroll := 0.0
var level_scroll_dir := 1.0
var level_drag_start := 0.0
var level_settle_tween: Tween
## Whether the stops of the street are showing their stars (`true`) or their numbers
## (`false`). The star button in the foot's left corner toggles it (`_toggle_level_stops`), and
## the stops stay as they are while the pages are swiped between.
var level_stops_flipped := false
## How long the stops have been turning over, in seconds: the stops take turns from the lowest
## level up, so each one's flip reads off this clock (`_level_stop_flip`).
var level_flip_clock := 0.0
var level_flip_tween: Tween
## How far the sheen across the furthest level's stop has swept, 0 to 1: it loops for as
## long as the level select is on show (`_start_level_sheen`).
var level_sheen := 0.0
var level_sheen_tween: Tween
## Each page of the street baked once: the ground and street in one image, and the fronts,
## trees and street furniture that stand in front of the road in another, and the size those
## bakes were made for.
var page_textures: Dictionary = {}
var page_front_textures: Dictionary = {}
var page_size := Vector2i.ZERO
var city_atlas: Image
var city_dash_turned: Image
var current_blocks: Array = []
var world_unlocked: Dictionary = {}
var cleared_levels: Dictionary = {}
var level_stars: Dictionary = {}
var earned_stars := 0
var vehicle_textures: Dictionary = {}
var block_colors: Array = []
var block_shades: Array = []
var won := false
## How long the level-clear card has been up, driving its star pops and the fade-in of the
## verdict under them (`_win_star_scale`, `_win_text_alpha`). Large means fully shown.
var win_reveal_clock := 1000000.0
var win_reveal_tween: Tween
var pointer_active := false
var pointer_origin := Vector2.ZERO
var dragging_block := -1
var drag_indices: Array = []
var drag_starts: Dictionary = {}
var drag_start_positions: Array = []
## How far the car being dragged has been pulled from its cell, in pixels, clamped to the
## room it actually has. The car follows the finger exactly until it is let go.
var drag_offset := 0.0
## How far each car still has to travel, in cells, while an undo plays out.
var undo_slides: Dictionary = {}
## The cars driving into place when a level opens, and their stagger.
var entry_moves: Dictionary = {}
var entry_progress := 1.0
var entry_tween: Tween
var entering := false
## Each escaped car's drive-off down its lane, keyed by block: {"travel", "progress"}.
var exit_slides: Dictionary = {}
var exit_tweens: Dictionary = {}
var clearing := false
var undo_progress := 1.0
var undo_tween: Tween
var drag_delivered: Dictionary = {}
var drag_pending := false
var delivered: Dictionary = {}
var move_history: Array = []
var data_error := ""
var progress_path := "user://progress.cfg"
var city_texture: Texture2D
## The music: one player, swapping between the worlds' tracks as the world changes.
var music_player: AudioStreamPlayer
var music_streams: Array = []
var music_tween: Tween
## The short sounds, on a handful of players so a tap during another sound is still heard.
var sfx_clips: Dictionary = {}
var sfx_players: Array = []
var sfx_next := 0
## The car's own two sounds and the player each of them drives.
var car_clips: Dictionary = {}
var car_players: Dictionary = {}
## Which of the car's sounds was asked for last, so the tests can follow it.
var car_sfx_last := ""
## The safe area the screen is laid out inside, in the game's own coordinates, as the tests
## pin it to stand in for a notched phone. Empty means the display itself answers (`safe_area`).
var safe_area_override := Rect2()
## Which world's track is on the player, -1 for none, and whether the player wants music and
## sound effects at all. Both are kept in the progress file.
var music_track := -1
var music_on := true
var sfx_on := true
## Whether the settings menu is up over the world select or the level select.
var settings_open := false
## Opens a link tapped in the settings; the smoke test swaps it so no browser is launched.
var privacy_notice_opener: Callable = Callable()
## The tutorial shown in parts: `tutorial_stage` is the part on the card now. Each part keeps
## opening at its moment until the player ticks the card's checkbox, which mutes only that
## world's part, keyed in `tutorials_muted` and kept with the rest of the progress.
var tutorial_open := false
var tutorial_stage := ""
var tutorial_world := -1
var tutorial_page := 0
var tutorial_opt_out := false
var tutorials_muted: Dictionary = {}
## The world select is a sideways carousel: `world_scroll` is the world under the middle of
## the screen, counting fractionally while a swipe drags the pages along.
var world_scroll := 0.0
## Which way the pages are currently travelling: `1` towards the later worlds, `-1` back.
var world_scroll_dir := 1.0
var world_drag_start := 0.0
var world_settle_tween: Tween
## The level select's dot strip quick scroll: while the finger is held on the dots row
## `dots_scrub_target` is the page it points at, and that dot swells by `dots_grow`. The
## street stays where it is until the finger is lifted, then turns to that page.
var dots_scrub := false
var dots_scrub_target := -1
var dots_grow_page := -1
var dots_grow := 0.0
var dots_grow_tween: Tween
## How far the call to play has swollen, 0 to 1, stepped for the pixel art.
var tap_pulse := 0.0
var tap_pulse_step := -1
var tap_pulse_tween: Tween
## How far the red Civic has come down the level select's street, 0 at the edge of the page
## to 1 where the road leaves it. It waits parked just onto the road when nothing is driving.
var street_car := STREET_CAR_PARK
var street_car_tween: Tween
## The level the car is driving to, and the point along the road its stop stands at. Once
## the car arrives the level opens.
var street_car_level := -1
var street_car_goal := STREET_CAR_PARK
## How far round the world select's traffic clock has come, 0 to 1 of one crossing, and where
## each car of each world has got to along its own street. Each car keeps its own speed and
## starting place, so the streets are never empty all at once and no two cars fall into step.
var world_traffic := 0.0
var world_traffic_clock := 0.0
var world_car_runs: Array = []
var world_traffic_tween: Tween
## Each world's scene baked once - the street, and the scenery standing in front of it - and
## the size those bakes were made for.
var world_scenes: Dictionary = {}
var world_front_scenes: Dictionary = {}
var world_scene_size := Vector2i.ZERO
## The shade at the top and foot of the world select, and the rows it is made of.
var world_shade: ImageTexture
## The shade down the head of the level select, behind the header's white lettering.
var level_shade: ImageTexture
## Which world's map is being painted, when it is not the one on show.
var paint_world := -1
## The level creator. `creator_ruleset` is the world whose rules the draft is built under, and
## since the world's own look and music follow `world_index`, choosing a ruleset dresses the
## screen and the speakers in that world too. `creator_blocks` is the draft itself: it is put
## on `current_blocks` while the creator is up so the board is drawn and dragged with the
## level's own machinery, and keeps whatever is on it while a test run is played.
var creator_ruleset := 0
var creator_blocks: Array = []
var creator_length := 2
var creator_horizontal := true
var creator_taxi := false
var creator_selected := -1
var creator_message := ""
var creator_message_bad := false
## The name the player has given the draft, or "" to keep the automatic one. While the name is
## being edited `creator_renaming` is true and the keyboard types into `name_field`, which is
## laid over the name plate in the header.
var creator_name := ""
var creator_renaming := false
var name_field: LineEdit
## Set while the name field is being cut to length, so setting its text does not trip the
## change handler over again.
var creator_name_changing := false
## The saved level the draft belongs to, or -1 for a draft that has not been saved yet.
var creator_editing_id := -1
var creator_saved_open := false
var creator_saved_page := 0
## What the saved-levels card has to say for itself - that a level's world is still locked, say.
var creator_saved_message := ""
## The creator is a carousel of its own: one page per world it may build for, `creator_scroll`
## being the page under the middle of the screen, fractional while a swipe drags the pages
## along. A page whose world has not been finished is not there at all - a swipe toward it
## only gives a sliver, as the ends of the world map's row do.
var creator_scroll := 0.0
var creator_scroll_dir := 1.0
var creator_drag_start := 0.0
var creator_settle_tween: Tween
## The strip of pieces along the foot of the creator scrolls sideways: `creator_strip_scroll`
## is how far along it is, in pixels. A touch on a card either drags the strip along, pulls the
## model out towards the board, or - a tap - selects the model as the brush.
var creator_strip_scroll := 0.0
var creator_strip_active := false
var creator_strip_press := ""
var creator_strip_origin := Vector2.ZERO
var creator_strip_drag := 0.0
var creator_strip_scrolling := false
var creator_strip_settle: Tween
## A car being carried to the square it will be set down on - a new one pulled out of the
## strip, or one picked up off the board: `creator_carrying` is true while it is held,
## `creator_carry_block` is the car in hand, and `creator_carry_from` is the index it was lifted
## from, or -1 when it came from the strip. `creator_carry_color` is the colour the car wears
## while it is carried, `creator_carry_grip` the part of it the finger took hold of in pixels
## (so the car does not jump when it is lifted) and `creator_carry_grab` the square of it the
## finger took hold of, counted from its anchor, which is the square that goes under the finger
## when it is set down. The rest is the finger and the squares the car would snap to -
## `creator_carry_span` is the outline of those squares, or of the squares it cannot have when
## it will not fit. `creator_carry_ghost` is the car itself, riding unsnapped under the finger
## until it is let go, when it snaps onto the squares `creator_carry_span` lit.
var creator_carrying := false
var creator_carry_block: Dictionary = {}
var creator_carry_from := -1
var creator_carry_color := ""
var creator_carry_grip := Vector2.ZERO
var creator_carry_grab := 0
var creator_carry_position := Vector2.ZERO
var creator_carry_cell := Vector2i(-1, -1)
var creator_carry_anchor := -1
var creator_carry_span := Rect2()
var creator_carry_ghost := Rect2()
## The custom levels the player has saved, each `{"id", "name", "ruleset", "par", "blocks"}`,
## in the JSON file at `custom_levels_path`.
var custom_levels: Array = []
var custom_levels_path := "user://custom_levels.json"
## A test run of a custom level: the creator's own blocks are on the board rather than one of
## the worlds' levels, so nothing is scored or banked and leaving goes back to the draft.
var custom_play := false
var custom_par := 0
var custom_name := "CUSTOM"
## The blocks the custom level started with, so RESET and REPLAY can put it back.
var custom_blocks_start: Array = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	city_texture = load(CITY_MAP)
	_load_vehicle_textures()
	_load_music()
	_load_sfx()
	_load_progress()
	_load_custom_levels()
	_build_creator_name_field()
	_start_tap_pulse()
	_start_world_traffic()
	_update_music()
	for w in range(worlds.size()):
		var list: Array = worlds[w]["levels"]
		for index in range(list.size()):
			var error: String = PuzzleSolver.validate(list[index], str(worlds[w]["rule"]))
			if not error.is_empty():
				var message_text := "%s %d: %s" % [str(worlds[w]["name"]), index + 1, error]
				data_error += "\n" if not data_error.is_empty() else ""
				data_error += message_text
				push_error(message_text)
	queue_redraw()

## Lets the music and the short sounds go when the screen is torn down, so no playback is left
## holding a track open.
func _exit_tree() -> void:
	if music_tween != null and music_tween.is_valid():
		music_tween.kill()
	if music_player != null and is_instance_valid(music_player):
		music_player.stop()
		music_player.stream = null
	music_streams.clear()
	for player in sfx_players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	sfx_players.clear()
	sfx_clips.clear()
	for player in car_players.values():
		var car_player: AudioStreamPlayer = player
		if is_instance_valid(car_player):
			car_player.stop()
			car_player.stream = null
	car_players.clear()
	car_clips.clear()

# --- music and settings ------------------------------------------------------

## The player the music plays through, and the three tracks loaded behind it with looping on,
## so a world's music never stops part way through a level.
func _load_music() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "Music"
	music_player.bus = "Master"
	music_player.volume_db = MUSIC_SILENT
	add_child(music_player)
	music_streams.clear()
	for path in MUSIC_TRACKS:
		var stream: AudioStream = load(path)
		if stream == null:
			push_error("Missing music track: %s" % path)
			continue
		if stream is AudioStreamMP3:
			stream.loop = true
		elif stream is AudioStreamOggVorbis:
			stream.loop = true
		music_streams.append(stream)

## Which world's music belongs on the screen on show: the world select's current world, the
## world whose levels are open, or the world being played.
func current_track() -> int:
	return clampi(world_index, 0, mini(MUSIC_TRACKS.size(), music_streams.size()) - 1)

## Brings the music into line with the screen: the world on show's track while the player
## wants music, and silence while they do not.
func _update_music() -> void:
	_set_music(current_track() if music_on else -1)

## Puts a track on the player, fading one out and the next in so a world change never cuts
## the music short. `track` below zero means silence.
func _set_music(track: int) -> void:
	if music_player == null:
		music_track = track
		return
	if track == music_track and (music_player.playing or track < 0):
		return
	music_track = track
	if music_tween != null and music_tween.is_valid():
		music_tween.kill()
	if track < 0 or track >= music_streams.size():
		if not music_player.playing:
			return
		music_tween = create_tween()
		music_tween.tween_property(music_player, "volume_db", MUSIC_SILENT, MUSIC_FADE)
		music_tween.tween_callback(music_player.stop)
		return
	music_player.stop()
	music_player.stream = music_streams[track]
	music_player.volume_db = MUSIC_SILENT
	if not headless_audio():
		music_player.play()
		music_tween = create_tween()
		music_tween.tween_property(music_player, "volume_db", MUSIC_VOLUME, MUSIC_FADE)

## The headless runs the tests are made from have nobody to listen, and a playback started
## there is left open when the run exits, so the music and the short sounds are only ever put
## on their players' streams in them - everything that decides what should be heard still runs.
func headless_audio() -> bool:
	return DisplayServer.get_name() == "headless"

## The short sounds, loaded once and played on a small pool of players so a tap that lands
## while another sound is still ringing is heard rather than swallowed.
func _load_sfx() -> void:
	sfx_clips.clear()
	for key in SFX_CLIPS.keys():
		var stream: AudioStream = load(str(SFX_CLIPS[key]))
		if stream == null:
			push_error("Missing sound effect: %s" % str(SFX_CLIPS[key]))
			continue
		sfx_clips[key] = stream
	sfx_players.clear()
	for voice in range(SFX_VOICES):
		var player := AudioStreamPlayer.new()
		player.name = "Sfx%d" % voice
		player.bus = "Master"
		player.volume_db = SFX_VOLUME
		add_child(player)
		sfx_players.append(player)
	car_clips.clear()
	car_players.clear()
	for key in CAR_SFX.keys():
		var stream: AudioStream = load(str(CAR_SFX[key]))
		if stream == null:
			push_error("Missing car sound: %s" % str(CAR_SFX[key]))
			continue
		car_clips[key] = stream
		var car_player := AudioStreamPlayer.new()
		car_player.name = "Car_%s" % key
		car_player.bus = "Master"
		car_player.volume_db = CAR_SFX_VOLUME
		add_child(car_player)
		car_players[key] = car_player

## One of the car's own sounds - `start` as it drives onto the level list, `drive` as it pulls
## away to a level or out through the exit. A sound already playing is left to play out rather
## than being restarted, and anything else the car was saying is cut off first.
func play_car_sfx(key: String) -> void:
	if not sfx_on:
		return
	var player: AudioStreamPlayer = car_players.get(key)
	var stream: AudioStream = car_clips.get(key)
	if player == null or stream == null:
		return
	if player.playing:
		return
	for other in car_players.keys():
		var playing: AudioStreamPlayer = car_players[other]
		if playing.playing:
			playing.stop()
	player.stream = stream
	player.volume_db = CAR_SFX_VOLUME
	car_sfx_last = key
	if not headless_audio():
		player.play()

## Plays one of the short sounds: `select` for picking a world or leaving a level, `swipe` for
## turning a page, `press` for the settings and the level's own buttons, `toggle` for the
## switches. Does nothing while the player has turned the sound effects off.
func play_sfx(key: String) -> void:
	if not sfx_on or sfx_clips.is_empty() or sfx_players.is_empty():
		return
	var stream: AudioStream = sfx_clips.get(key)
	if stream == null:
		return
	var player: AudioStreamPlayer = sfx_players[sfx_next % sfx_players.size()]
	sfx_next = (sfx_next + 1) % sfx_players.size()
	player.stream = stream
	player.volume_db = SFX_VOLUME
	if not headless_audio():
		player.play()

func set_music_enabled(value: bool) -> void:
	music_on = value
	_update_music()
	_save_progress()

func set_sfx_enabled(value: bool) -> void:
	sfx_on = value
	_save_progress()

## Whether the settings menu can be opened from where the player is: the world select, a
## world's level select and a level under way all carry the cog, the level creator does not.
func settings_available() -> bool:
	return screen == "worlds" or screen == "levels" or screen == "game"

func open_settings() -> void:
	if not settings_available() or tutorial_open:
		return
	settings_open = true
	play_sfx("press")
	queue_redraw()

func close_settings() -> void:
	settings_open = false
	queue_redraw()

# --- world and level accessors ----------------------------------------------

func world() -> Dictionary:
	return worlds[world_index]

func rule() -> String:
	return str(world().get("rule", "classic"))

func level_list() -> Array:
	return world()["levels"]

func current_level_data() -> Dictionary:
	if custom_play:
		return {"name": custom_name, "par": custom_par, "blocks": current_blocks}
	return level_list()[level_index]

func level_key(index: int) -> String:
	return "%s/%d" % [str(world()["id"]), index]

func total_stars() -> int:
	var total := 0
	for value in level_stars.values():
		total += int(value)
	return total

func max_stars() -> int:
	var total := 0
	for index in range(worlds.size()):
		total += worlds[index]["levels"].size() * 3
	return total

## The stars earned on a level, 0 to 3.
func level_star_count(index: int) -> int:
	return clampi(int(level_stars.get(level_key(index), 0)), 0, 3)

func world_stars(index: int) -> int:
	var total := 0
	var prefix := str(worlds[index]["id"]) + "/"
	for key in level_stars.keys():
		if str(key).begins_with(prefix):
			total += int(level_stars[key])
	return total

## How cleanly a world has been finished, 1 to 3, or 0 while any of its levels is still
## unplayed: one star if any level is still only worth one, two if every level is worth more
## than one but not all are perfect, and three once every level in it is worth three.
func world_rating(index: int) -> int:
	var prefix := str(worlds[index]["id"]) + "/"
	var weakest := 3
	for level in range(worlds[index]["levels"].size()):
		var stars := clampi(int(level_stars.get(prefix + str(level), 0)), 0, 3)
		if stars <= 0:
			# not finished yet, so the world has nothing to show for itself
			return 0
		weakest = mini(weakest, stars)
	return weakest

func world_is_unlocked(index: int) -> bool:
	if playtest_unlock_all:
		return true
	return total_stars() >= int(worlds[index].get("stars_required", 0))

## Whether a world has been played right through: its last level has been cleared. This is the
## gate the level creator hangs from - the creator opens once a world is finished, and each
## world's ruleset once that world is.
func world_cleared(index: int) -> bool:
	if index < 0 or index >= worlds.size():
		return false
	var key := "%s/%d" % [str(worlds[index]["id"]), worlds[index]["levels"].size() - 1]
	return bool(cleared_levels.get(key, false))

## Whether the level creator can be opened at all - which takes a finished world somewhere, as
## each world's page carries its own CREATE pill only once that world is cleared (see
## `_creator_ruleset_open`). The playtest switch opens every world's pill.
func creator_available() -> bool:
	if playtest_unlock_all:
		return true
	for index in range(worlds.size()):
		if world_cleared(index):
			return true
	return false

## How far through this world the player has actually got, however the playtest switch is set:
## the last level opened, plus one.
func progress_levels() -> int:
	var world_id := str(world()["id"])
	var default_count := STARTING_UNLOCKED if world_index == 0 else 1
	return clampi(int(world_unlocked.get(world_id, default_count)), 1, level_list().size())

func unlocked_levels() -> int:
	if playtest_unlock_all:
		return level_list().size()
	return progress_levels()

func level_is_unlocked(index: int) -> bool:
	return index < unlocked_levels()

func page_count() -> int:
	return maxi(1, ceili(float(level_list().size()) / LEVELS_PER_PAGE))

func page_start(page := -1) -> int:
	var index := level_page if page < 0 else page
	return index * LEVELS_PER_PAGE

func page_level_count(page := -1) -> int:
	return mini(LEVELS_PER_PAGE, level_list().size() - page_start(page))

func level_page_for(index: int) -> int:
	@warning_ignore("integer_division")
	return index / LEVELS_PER_PAGE

## The page a player is up to: the one holding the furthest level they have opened, so coming
## into a world carries on where they left off instead of back at its first page.
func progress_page() -> int:
	return clampi(level_page_for(maxi(0, progress_levels() - 1)), 0, page_count() - 1)

func _show_page(page: int) -> void:
	_set_level_page(clampi(page, 0, page_count() - 1), false)

## Land on a page at once, as opening a level on it does, or slide to it as a swipe does. A
## page arrived at brings the red Civic down the street. The stops stay as they are - showing
## their numbers or their stars, whichever the star button last put them on - so turning the
## pages never turns them back.
func _set_level_page(page: int, animate := true) -> void:
	var landed := page != level_page
	level_page = clampi(page, 0, page_count() - 1)
	_stop_level_settle()
	if landed and animate:
		# turning the pages of the street sounds the same as turning the worlds, and the car
		# drives onto the page that comes in - unless its first level is still shut, in which
		# case no car drives on and there is nothing to hear
		play_sfx("swipe")
		if _street_car_open():
			play_car_sfx("drive")
	if landed or not animate:
		_start_street_car()
	if not animate:
		level_scroll = float(level_page)
		level_scroll_dir = 1.0
		queue_redraw()
		return
	if is_equal_approx(level_scroll, float(level_page)):
		level_scroll = float(level_page)
		queue_redraw()
		return
	var tween := create_tween()
	tween.tween_method(_set_level_scroll, level_scroll, float(level_page), WORLD_SWIPE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_stop_level_settle)
	level_settle_tween = tween

func _set_level_scroll(value: float) -> void:
	if not is_equal_approx(value, level_scroll):
		level_scroll_dir = signf(value - level_scroll)
	level_scroll = value
	queue_redraw()

func _stop_level_settle() -> void:
	if level_settle_tween != null and level_settle_tween.is_valid():
		level_settle_tween.kill()
	level_settle_tween = null

## Puts the level select's stops back to how they open: every level showing its number, with
## nothing turning over, and puts the sheen across the furthest level's stop back to the
## start of its loop. Entering the street calls this, so coming back to it from the world map
## or from a level starts on the numbers again.
func _reset_level_stops() -> void:
	_stop_level_flip()
	level_stops_flipped = false
	level_flip_clock = 0.0
	_start_level_sheen()
	queue_redraw()

## The star button in the foot's left corner: flips the stops over to their stars when they
## show their numbers, and back to their numbers when they show their stars.
func _toggle_level_stops() -> void:
	_flip_level_stops(not level_stops_flipped)

## Turns every stop of the page on show over - to its stars when `to_stars`, back to its
## number when not - one level after another, the lowest level leading and the first stop
## starting at once. Turning back runs the same way round as turning to the stars, so the
## numbers come back in the order the stars went on. The stops stay as they are once the turn
## is done, and stay as they are while the pages are swiped between.
func _flip_level_stops(to_stars: bool) -> void:
	_stop_level_flip()
	level_stops_flipped = to_stars
	var total := _level_flip_time()
	if total <= 0.0:
		level_flip_clock = 0.0
		queue_redraw()
		return
	level_flip_clock = 0.0
	var tween := create_tween()
	tween.tween_method(_set_level_flip_clock, 0.0, total, total).set_trans(Tween.TRANS_LINEAR)
	tween.finished.connect(_finish_level_flip)
	level_flip_tween = tween
	queue_redraw()

func _set_level_flip_clock(value: float) -> void:
	level_flip_clock = value
	queue_redraw()

## The turn is done: every stop stands at whichever face the flip was heading for.
func _finish_level_flip() -> void:
	level_flip_tween = null
	level_flip_clock = _level_flip_time() if level_stops_flipped else 0.0
	queue_redraw()

func _stop_level_flip() -> void:
	if level_flip_tween != null and level_flip_tween.is_valid():
		level_flip_tween.kill()
	level_flip_tween = null

## Whether the stops are turning over just now.
func _level_flip_running() -> bool:
	return level_flip_tween != null

## The level the player has unlocked and not finished yet: the furthest level they have
## reached. Its stop turns over like the completed ones, to a row of three empty stars.
func _level_stop_active(index: int) -> bool:
	return index == unlocked_levels() - 1 and level_star_count(index) <= 0

## Whether the stop at `index` takes a turn when the stops flip over: every completed stop
## turns to its stars, and the next level up turns to its row of empty stars.
func _level_stop_animated(index: int) -> bool:
	return level_star_count(index) > 0 or _level_stop_active(index)

## Whether the stop at `index` is swept by the pale sheen: the furthest level the player has
## reached in this world, for as long as the world is still unfinished. Once the world's last
## level is beaten there is no level left to point the player at.
func _level_stop_sheen(index: int) -> bool:
	return _level_stop_active(index) and not world_cleared(world_index)

## How many stops on the page take a turn before `slot`: this is the stop's place in the
## flip, so the lowest level turns first.
func _level_stop_order(page: int, slot: int) -> int:
	var order := 0
	for before in range(slot):
		if _level_stop_animated(page_start(page) + before):
			order += 1
	return order

## When the stop at `slot` takes its turn in the flip, in seconds after the flip starts. The
## first stop starts at once.
func _level_stop_turn(page: int, slot: int) -> float:
	return float(_level_stop_order(page, slot)) * LEVEL_FLIP_STAGGER

## How long the page's stops take to turn over: every stop that takes a turn, the last of
## them finishing its own turn at the end.
func _level_flip_time() -> float:
	var total := 0.0
	for slot in range(page_level_count(level_page)):
		var index := page_start(level_page) + slot
		if not _level_stop_animated(index):
			continue
		total = maxf(total, _level_stop_turn(level_page, slot) + LEVEL_FLIP_TIME)
	return total

## How far the stop at `slot` is showing its stars (0 for its number, 1 for its stars). Stops
## that do not take a turn, or belong to a page not on show, stand at whichever face the stops
## are on. Turning back to the numbers runs its turns in the same order as turning to the
## stars, so the numbers come back lowest level first too.
func _level_stop_flip(page: int, slot: int) -> float:
	var standing := 1.0 if level_stops_flipped else 0.0
	if page != level_page or not _level_flip_running():
		return standing
	if not _level_stop_animated(page_start(page) + slot):
		return standing
	var turned := clampf((level_flip_clock - _level_stop_turn(page, slot)) / LEVEL_FLIP_TIME, 0.0, 1.0)
	return turned if level_stops_flipped else 1.0 - turned

## Whether the car belongs on the page on show: it only drives onto a page whose first level
## is open, so a page of nothing but shut levels is left without traffic on it.
func _street_car_open() -> bool:
	return level_is_unlocked(page_start())

## The red Civic drives onto the street: from off the edge the road runs in at, up to where
## it waits just onto the first stretch. Opening a page or swiping to one calls this, so the
## car is always arriving on a page the eye has just landed on.
func _start_street_car() -> void:
	_stop_street_car()
	street_car_goal = STREET_CAR_PARK
	street_car = STREET_CAR_ENTRY
	if _street_car_open():
		street_car_tween = create_tween()
		street_car_tween.tween_method(_set_street_car, STREET_CAR_ENTRY, STREET_CAR_PARK, STREET_CAR_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	queue_redraw()

## The car's engine as it drives onto the level list, for the moments the list is opened rather
## than one of its pages turned - and only when the car really does drive on.
func _announce_street_car() -> void:
	if _street_car_open():
		play_car_sfx("start")

## The car drives over to a level's stop, and the level opens when it gets there.
func _drive_to_level(index: int) -> void:
	if screen != "levels":
		return
	_stop_street_car()
	play_car_sfx("drive")
	street_car_level = index
	street_car_goal = maxf(0.0, level_stop_progress(index - page_start()) - STREET_CAR_PULL_UP)
	var run := clampf(STREET_CAR_DRIVE_SPEED * absf(street_car_goal - street_car), STREET_CAR_DRIVE_MIN, STREET_CAR_DRIVE_MAX)
	street_car_tween = create_tween()
	street_car_tween.tween_method(_set_street_car, street_car, street_car_goal, run).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	street_car_tween.finished.connect(_arrive_at_level)
	queue_redraw()

## The car has reached the stop it was driving to: open that level.
func _arrive_at_level() -> void:
	var next := street_car_level
	_stop_street_car()
	street_car = street_car_goal
	if next >= 0 and screen == "levels":
		_start_level(next)

func _set_street_car(value: float) -> void:
	street_car = value
	queue_redraw()

## Stops any drive still playing where it is.
func _stop_street_car() -> void:
	if street_car_tween != null and street_car_tween.is_valid():
		street_car_tween.kill()
	street_car_tween = null
	street_car_level = -1

## Brings any drive still playing to its end at once - arriving at the level it was heading
## for, or parking - so the tests can step over the animation.
func _settle_street_car() -> void:
	if street_car_level >= 0:
		_arrive_at_level()
		return
	_stop_street_car()
	street_car = STREET_CAR_PARK if _street_car_open() else STREET_CAR_ENTRY
	street_car_goal = street_car
	queue_redraw()

## Drag the level pages along with the finger. The first and last pages give only a sliver.
func _drag_level(pointer_pos: Vector2) -> void:
	var width := maxf(1.0, get_viewport_rect().size.x)
	var last := float(maxi(0, page_count() - 1))
	var target := level_drag_start - (pointer_pos.x - pointer_origin.x) / width
	if target < 0.0:
		target = -minf(WORLD_OVERSHOOT, -target * 0.12)
	elif target > last:
		target = last + minf(WORLD_OVERSHOOT, (target - last) * 0.12)
	_set_level_scroll(target)

## Let go: settle on the page the swipe was heading for, with a flick carrying over one page.
func _end_level_swipe(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var last := float(maxi(0, page_count() - 1))
	var dx := pointer_pos.x - pointer_origin.x
	var target := roundf(clampf(level_scroll, 0.0, last))
	if absf(dx) > viewport.x * 0.12 and absf(dx) > absf(pointer_pos.y - pointer_origin.y):
		target = clampf(roundf(level_drag_start) - signf(dx), 0.0, last)
	_set_level_page(int(roundf(target)))

# --- drawing ----------------------------------------------------------------

func _draw() -> void:
	var viewport := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport), BACKGROUND)
	if not data_error.is_empty():
		_draw_centered_text("PUZZLE DATA ERROR", viewport.y * 0.46, 28, Color("#ff7373"))
		_draw_centered_text(data_error, viewport.y * 0.51, 18, TEXT)
	elif screen == "worlds":
		_draw_world_select(viewport)
	elif screen == "levels":
		_draw_level_select(viewport)
	elif screen == "creator":
		_draw_creator(viewport)
	else:
		_draw_game(viewport)
	if settings_open:
		_draw_settings(viewport)
	if tutorial_open:
		_draw_tutorial(viewport)

## The world map is one screen per world, over a city that runs the whole width of the row.
## The pages ride along with the finger, so the world on show slides off as the next one
## comes in, the backdrop panning underneath them, and white dots at the foot of the
## screen mark which world is on show.
func _draw_world_select(viewport: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport), BACKGROUND)
	_draw_world_backdrop(viewport)
	_draw_world_shade(viewport)
	# the game's name, the only writing at the top
	var title := "CARUZZLE"
	var title_units := float(title.length() * (GLYPH_WIDTH + TITLE_SPACING) - TITLE_SPACING)
	var title_pixel := minf(viewport.x * 0.0175, viewport.x * 0.86 / title_units)
	_draw_block_title(title, viewport.x * 0.5, viewport.y * 0.05 + safe_area(viewport).position.y, title_pixel)
	_draw_world_star_total(viewport)
	for index in range(worlds.size()):
		var offset := (float(index) - world_scroll) * viewport.x
		if absf(offset) >= viewport.x:
			continue
		_draw_world_page(index, viewport, offset)
	_draw_world_dots(viewport)
	_draw_settings_button(viewport)
	# while the pages sit still, the scenes either side are baked a frame at a time, so a
	# swipe never has to wait for a city to be built mid-gesture
	if world_settle_tween == null and not pointer_active:
		_prefetch_world_scenes.call_deferred()

## Bakes the next world's scene that has none yet, nearest the world on show first.
func _prefetch_world_scenes() -> void:
	if screen != "worlds":
		return
	var viewport := get_viewport_rect().size
	for offset in [1, -1, 2, -2]:
		var index: int = world_index + int(offset)
		if index < 0 or index >= worlds.size():
			continue
		var key := str(worlds[index].get("id", ""))
		if world_scenes.has(key) and world_front_scenes.has(key):
			continue
		_world_scene_texture(index, viewport)
		_world_front_texture(index, viewport)
		queue_redraw()
		return

## A soft shade at the top and foot of the screen, so the game's name and the world's own
## writing read against the street without a hard band cutting across the scenery. It is one
## vertical ramp baked into a texture, stretched over the screen, so it costs two draws.
func _draw_world_shade(viewport: Vector2) -> void:
	var shade := _world_shade_texture()
	if shade == null:
		return
	var depth := viewport.y * 0.30
	draw_texture_rect_region(shade, Rect2(0.0, 0.0, viewport.x, depth), Rect2(0, 0, 1, WORLD_SHADE_STEPS))
	var foot := viewport.y * 0.58
	draw_texture_rect_region(shade, Rect2(0.0, foot, viewport.x, viewport.y - foot), Rect2(0, WORLD_SHADE_STEPS, 1, WORLD_SHADE_STEPS))

## The shade ramp: `WORLD_SHADE_STEPS` rows fading in at the top of the image and out again
## at the bottom, in the same ink as the level select's own night.
func _world_shade_texture() -> ImageTexture:
	if world_shade != null:
		return world_shade
	var image := Image.create_empty(1, WORLD_SHADE_STEPS * 2, false, Image.FORMAT_RGBA8)
	var ink := Color("#08111b")
	for step in range(WORLD_SHADE_STEPS):
		var down := 1.0 - float(step) / float(WORLD_SHADE_STEPS)
		image.set_pixel(0, step, Color(ink, 0.58 * down * down))
		var up := float(step) / float(WORLD_SHADE_STEPS)
		image.set_pixel(0, WORLD_SHADE_STEPS + step, Color(ink, 0.86 * up))
	world_shade = ImageTexture.create_from_image(image)
	return world_shade

## The stars gathered across every world: a gold star and its count, under the game's name.
func _draw_world_star_total(viewport: Vector2) -> void:
	var pixel := viewport.x * 0.008
	var star_size := star_count_size(str(total_stars()), pixel)
	var centre_y := viewport.y * 0.132 + safe_area(viewport).position.y + star_size.y * 0.5
	_draw_star_count(viewport.x * 0.5 - star_size.x * 0.5, centre_y, str(total_stars()), pixel, Color("#ffffff"), Color("#0b1220", 0.68))

## How much room a gold star and its count take side by side at `pixel`.
func star_count_size(text: String, pixel: float) -> Vector2:
	var units := _pixel_text_size(text, 1.0)
	return Vector2(units.y * pixel + pixel * 1.6 + units.x * pixel, units.y * pixel)

## A gold star with a count beside it, the badge both the world select and a world's level
## screen use: drawn from `left`, with the star centred on `centre_y`. The star keeps a shadow
## of its own so it still reads on light ground, and the count's shadow is left out when it is
## passed a clear colour.
func _draw_star_count(left: float, centre_y: float, text: String, pixel: float, ink: Color, shadow: Color) -> void:
	var units := _pixel_text_size(text, 1.0)
	var icon_size := units.y * pixel
	var gap := pixel * 1.6
	var icon := Rect2(Vector2(left, centre_y - icon_size * 0.5), Vector2.ONE * icon_size)
	_draw_pixel_icon(STAR_ICON, Rect2(icon.position + Vector2.ONE * maxf(1.0, pixel * 0.5), icon.size), shadow, 1.0)
	_draw_pixel_icon(STAR_ICON, icon, STAR, 1.0)
	var text_left := left + icon_size + gap
	var top := centre_y - units.y * pixel * 0.5
	if shadow.a > 0.0:
		_draw_pixel_text(text, text_left + pixel, top + pixel, pixel, shadow)
	_draw_pixel_text(text, text_left, top, pixel, ink)

## The title in fat pixel blocks with a bevelled edge: a dark extrusion, then a lighter one
## a step nearer, then the white face, so the letters stand up off the city.
func _draw_block_title(value: String, centre_x: float, top: float, pixel: float) -> void:
	var units := float(value.length() * (GLYPH_WIDTH + TITLE_SPACING) - TITLE_SPACING)
	var left := centre_x - units * pixel * 0.5
	var depth := pixel * 1.4
	_draw_block_text(value, left + depth, top + depth, pixel, TITLE_SIDE_DARK)
	_draw_block_text(value, left + depth * 0.55, top + depth * 0.55, pixel, TITLE_SIDE)
	_draw_block_text(value, left, top, pixel, TITLE_FACE)

## Pixel letters with their strokes fattened by a third of a square, so each letter reads as
## one solid block instead of a thin outline.
func _draw_block_text(value: String, left: float, top: float, pixel: float, colour: Color) -> void:
	var text := value.to_upper()
	var grow := pixel * 0.34
	for index in range(text.length()):
		var glyph: Array = PIXEL_GLYPHS.get(text[index], PIXEL_GLYPHS[" "])
		var origin := left + float(index * (GLYPH_WIDTH + TITLE_SPACING)) * pixel
		for row in range(GLYPH_HEIGHT):
			var line := str(glyph[row])
			for column in range(line.length()):
				if line[column] != "#":
					continue
				var corner := Vector2(origin + float(column) * pixel, top + float(row) * pixel) - Vector2(grow, grow)
				draw_rect(Rect2(corner, Vector2.ONE * (pixel + grow * 2.0)), colour)

## The three scenes slid across the screen so a swipe carries the whole street past instead
## of swapping one picture for another. Each is the world's own city - the village lane, the
## low-rise town or the city - painted from the same tiles the level select uses, laid out as
## a grid of streets with its buildings and meadow in the blocks between, and the traffic
## going along those streets for good.
func _draw_world_backdrop(viewport: Vector2) -> void:
	for index in range(worlds.size()):
		var offset := (float(index) - world_scroll) * viewport.x
		if absf(offset) >= viewport.x:
			continue
		var scene := _world_scene_texture(index, viewport)
		if scene == null:
			continue
		draw_texture_rect(scene, Rect2(Vector2(offset, 0.0), viewport), false)
		_draw_world_traffic(viewport, offset, index)
		var front := _world_front_texture(index, viewport)
		if front != null:
			draw_texture_rect(front, Rect2(Vector2(offset, 0.0), viewport), false)
	_draw_world_seams(viewport)

## A soft shadow over each join, so two streets meet in shade rather than at a hard cut.
func _draw_world_seams(viewport: Vector2) -> void:
	var band := viewport.x * WORLD_SEAM
	for index in range(1, worlds.size()):
		var centre := (float(index) - world_scroll) * viewport.x
		if absf(centre) >= viewport.x + band:
			continue
		for step in range(8):
			var span := band * (1.0 - float(step) / 8.0)
			draw_rect(Rect2(centre - span * 0.5, 0.0, span, viewport.y), Color("#070b14", 0.05))

## One world's scene: the level select's own city for that world's look, ground, kerbs,
## fronts, furniture and streets, laid out as a grid of streets and baked once at full size so
## the world select and the level select are cut from the same cloth.
func _world_scene_texture(index: int, viewport: Vector2) -> ImageTexture:
	var scene_size := world_scene_size_for(viewport)
	if world_scene_size != scene_size:
		world_scenes.clear()
		world_front_scenes.clear()
		world_scene_size = scene_size
	var key := str(worlds[index].get("id", ""))
	var cached: ImageTexture = world_scenes.get(key)
	if cached != null:
		return cached
	var image := Image.create_empty(scene_size.x, scene_size.y, false, Image.FORMAT_RGBA8)
	paint_world = index
	_city_paint_grid_page(image, scene_size)
	paint_world = -1
	var texture := ImageTexture.create_from_image(image)
	world_scenes[key] = texture
	return texture

## The fronts, trees and street furniture of one world's scene, baked on their own with
## nothing on them but those sprites. It is drawn over the street and over the traffic on it,
## so a house, tree or lantern standing just below a road covers part of the road rather than
## being cut off by it, and the houses close to the road stand in front of the cars.
func _world_front_texture(index: int, viewport: Vector2) -> ImageTexture:
	var scene_size := world_scene_size_for(viewport)
	if world_scene_size != scene_size:
		world_scenes.clear()
		world_front_scenes.clear()
		world_scene_size = scene_size
	var key := str(worlds[index].get("id", ""))
	var cached: ImageTexture = world_front_scenes.get(key)
	if cached != null:
		return cached
	var image := Image.create_empty(scene_size.x, scene_size.y, false, Image.FORMAT_RGBA8)
	paint_world = index
	_city_paint_grid_front(image, scene_size)
	paint_world = -1
	var texture := ImageTexture.create_from_image(image)
	world_front_scenes[key] = texture
	return texture

## The size a world's scenery is baked at: the whole screen at one tile per CITY_TILE_SOURCE
## pixels, so a street is a street's width wide and the blocks between are wide enough to
## stand the world's buildings in.
func world_scene_size_for(viewport: Vector2) -> Vector2i:
	return Vector2i(int(ceilf(viewport.x)), int(ceilf(viewport.y)))

## The three streets running up the screen and the four running across it, in tile units.
## The first and last of each run along the very edge of the scene and the rest are spaced
## between them, so every street reaches an edge and the traffic drives in off one edge and
## out of the other, and the blocks between are wide enough to build on. Verticals first.
func _world_street_runs(image_size: Vector2i) -> Array:
	var columns := int(ceilf(float(image_size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(image_size.y) / float(CITY_TILE_SOURCE)))
	var runs: Array = []
	for index in range(WORLD_STREETS_ACROSS):
		runs.append(Rect2i(_world_street_line(columns, index, WORLD_STREETS_ACROSS), 0, WORLD_STREET_TILES, rows))
	for index in range(WORLD_STREETS_DOWN):
		runs.append(Rect2i(0, _world_street_line(rows, index, WORLD_STREETS_DOWN), columns, WORLD_STREET_TILES))
	return runs

## Where one street of a row of `count` falls across `tiles` tiles: the first at the left (or
## top) edge, the last at the right (or bottom) one, the rest evenly between.
func _world_street_line(tiles: int, index: int, count: int) -> int:
	var centre := int(roundf(float(tiles - 1) * float(index) / float(maxi(count - 1, 1))))
	@warning_ignore("integer_division")
	return clampi(centre - WORLD_STREET_TILES / 2, 0, maxi(tiles - WORLD_STREET_TILES, 0))

## The cars on the grid of streets, only those in the scene, at the place the traffic has
## driven them to. A car driving out of the page fades as its body leaves, so traffic melts
## away at the edge of the screen instead of blinking out of the world.
func _draw_world_traffic(viewport: Vector2, offset: float, index: int) -> void:
	var cars: Array = WORLD_TRAFFIC[index % WORLD_TRAFFIC.size()]
	var runs: Array = world_car_runs[index % WORLD_TRAFFIC.size()] if index < world_car_runs.size() else []
	var page := Rect2(Vector2(offset, 0.0), viewport)
	var wall := _world_street_wall()
	var reach := page.grow(wall)
	for slot in range(cars.size()):
		var car: Dictionary = cars[slot]
		var street := int(car["street"])
		var run := float(runs[slot]) if slot < runs.size() else float(car["phase"])
		var at := _world_car_point(viewport, street, run) + Vector2(offset, 0.0)
		# only the page the car belongs to, so a car at the seam does not run over the next one
		if not reach.has_point(at):
			continue
		var sideways := street >= WORLD_STREETS_ACROSS
		var alpha := _world_car_alpha(page, at, sideways, _world_car_box(str(car["sprite"]), sideways))
		if alpha <= 0.02:
			continue
		_draw_world_car(at, _world_street_heading(street, _world_street_direction(street)),
			str(car["sprite"]), WORLD_CAR_SCALE, alpha)

## How solidly a car is drawn: full while its body is on the page, easing away to nothing as
## the body runs out of an edge, so a car leaving the scene dissolves rather than vanishing.
func _world_car_alpha(page: Rect2, at: Vector2, sideways: bool, box: Vector2) -> float:
	var span := (box.x if sideways else box.y) * 2.0
	if span <= 0.0:
		return 1.0
	var visible_width := 0.0
	if sideways:
		visible_width = minf(at.x + box.x, page.end.x) - maxf(at.x - box.x, page.position.x)
	else:
		visible_width = minf(at.y + box.y, page.end.y) - maxf(at.y - box.y, page.position.y)
	return clampf(visible_width / span, 0.0, 1.0)

## Where a car of the traffic stands, `run` being how far through its street it has got,
## measured from the edge it came in at - the foot or the right for a street running that way.
func _world_car_point(viewport: Vector2, street: int, run: float) -> Vector2:
	return _world_street_point(viewport, street, run if _world_street_direction(street) > 0 else 1.0 - run)

## A car's box on screen, as half its width and height: the sprite of the way it is travelling
## is already laid out in the direction it goes, so its own size is the car's.
func _world_car_box(sprite: String, sideways: bool) -> Vector2:
	var texture: Texture2D = vehicle_textures.get("%s_%s" % [sprite, "h" if sideways else "v"])
	if texture == null:
		return Vector2.ONE * WORLD_CAR_SCALE * 12.0
	return Vector2(texture.get_size()) * WORLD_CAR_SCALE * 0.5

## A street's width on screen.
func _world_street_wall() -> float:
	return float(WORLD_STREET_TILES) * float(CITY_TILE_SOURCE)

## Where a car sits on a street at `progress` of its run: `0` at the edge it comes in at, `1`
## at the far edge, with `WORLD_CROSS_OVERSHOOT` of the screen beyond each so it is seen
## arriving and leaving rather than appearing on the edge. It keeps to the right of the lane
## marking, as the traffic on the street's one way does.
func _world_street_point(viewport: Vector2, street: int, progress: float) -> Vector2:
	var rect := _world_street_rect(viewport, street)
	var run := lerpf(-WORLD_CROSS_OVERSHOOT, 1.0 + WORLD_CROSS_OVERSHOOT, progress)
	var lane := _world_street_wall() * WORLD_STREET_LANE * float(_world_street_direction(street))
	if street < WORLD_STREETS_ACROSS:
		return Vector2(rect.get_center().x - lane, run * viewport.y)
	return Vector2(run * viewport.x, rect.get_center().y + lane)

## A street of the grid in screen pixels. The scenery is baked a tile to CITY_TILE_SOURCE
## pixels and drawn at its own size, so the street lands on the same pixels of the screen.
func _world_street_rect(viewport: Vector2, street: int) -> Rect2:
	var runs := _world_street_runs(world_scene_size_for(viewport))
	var run: Rect2i = runs[street % runs.size()]
	return Rect2(Vector2(run.position) * float(CITY_TILE_SOURCE), Vector2(run.size) * float(CITY_TILE_SOURCE))

## The way the traffic on a street runs. Each of the grid's streets is one way, so two cars
## never have to pass each other on a street this narrow.
func _world_street_direction(street: int) -> int:
	return int(WORLD_STREET_DIRECTIONS[street % WORLD_STREET_DIRECTIONS.size()])

## The way a car on a street is pointing: down the screen on a street running down it, but up
## when that one comes in at the foot, and likewise left or right across the cross streets.
func _world_street_heading(street: int, direction: int) -> Vector2:
	if street < WORLD_STREETS_ACROSS:
		return Vector2.DOWN if direction > 0 else Vector2.UP
	return Vector2.RIGHT if direction > 0 else Vector2.LEFT

## One car of the traffic, its nose pointing the way it is going, drawn at the same scale as
## every other car so a Civic, an SUV and a bus keep their own sizes to one another. The
## side-on sprite is mirrored leftwards rather than turned over, and up or down a street it
## switches to the plan-view sprite, exactly as the level select's own car does.
func _draw_world_car(at: Vector2, heading: Vector2, sprite: String, sprite_scale: float, alpha := 1.0) -> void:
	if heading.length_squared() < 0.000001:
		heading = Vector2.RIGHT
	var sideways := absf(heading.x) >= absf(heading.y) * 1.6
	var texture: Texture2D = vehicle_textures.get("%s_%s" % [sprite, "h" if sideways else "v"])
	if texture == null:
		return
	var drawn := Vector2(texture.get_size()) * sprite_scale
	var angle := 0.0
	var flip := 1.0
	if sideways:
		flip = -1.0 if heading.x < 0.0 else 1.0
	elif heading.y < 0.0:
		angle = PI
	draw_set_transform(at, angle, Vector2(flip, 1.0))
	draw_texture_rect(texture, Rect2(-drawn * 0.5, drawn), false, Color(1.0, 1.0, 1.0, clampf(alpha, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## The traffic on each world's streets, in a loop. Different colours of Civic, SUV and bus, so
## a glance shows several cars going about the grid rather than one shuttle. `street` counts
## the three streets up the screen before the four across it, and cars sharing a street go the
## same way and at the same speed so they keep their distance from each other.
const WORLD_TRAFFIC := [
	[
		{"sprite": "civic_blue", "street": 1, "speed": 1, "phase": 0.0},
		{"sprite": "suv_green", "street": 1, "speed": 1, "phase": 0.52},
		{"sprite": "bus_white", "street": 0, "speed": 1, "phase": 0.15},
		{"sprite": "suv_brown", "street": 2, "speed": 2, "phase": 0.34},
		{"sprite": "civic_red", "street": 3, "speed": 1, "phase": 0.2},
		{"sprite": "suv_magenta", "street": 4, "speed": 1, "phase": 0.72},
		{"sprite": "civic_blue", "street": 6, "speed": 2, "phase": 0.6},
		{"sprite": "suv_white", "street": 5, "speed": 1, "phase": 0.88},
	],
	[
		{"sprite": "taxi_yellow", "street": 1, "speed": 1, "phase": 0.0},
		{"sprite": "suv_green", "street": 1, "speed": 1, "phase": 0.46},
		{"sprite": "taxi_yellow", "street": 0, "speed": 2, "phase": 0.2},
		{"sprite": "bus_brown", "street": 2, "speed": 1, "phase": 0.62},
		{"sprite": "civic_blue", "street": 3, "speed": 2, "phase": 0.32},
		{"sprite": "suv_white", "street": 4, "speed": 1, "phase": 0.12},
		{"sprite": "taxi_yellow", "street": 6, "speed": 1, "phase": 0.74},
		{"sprite": "civic_blue", "street": 5, "speed": 2, "phase": 0.88},
	],
	[
		{"sprite": "taxi_yellow", "street": 1, "speed": 1, "phase": 0.06},
		{"sprite": "suv_magenta", "street": 1, "speed": 1, "phase": 0.58},
		{"sprite": "bus_green", "street": 0, "speed": 2, "phase": 0.42},
		{"sprite": "civic_blue", "street": 2, "speed": 1, "phase": 0.24},
		{"sprite": "suv_green", "street": 3, "speed": 1, "phase": 0.66},
		{"sprite": "taxi_yellow", "street": 4, "speed": 2, "phase": 0.16},
		{"sprite": "suv_white", "street": 5, "speed": 1, "phase": 0.8},
		{"sprite": "civic_red", "street": 6, "speed": 2, "phase": 0.5},
	],
]

## The traffic clock: a car at speed 1 crosses the scene in WORLD_CROSS_TIME. The clock loops
## for as long as the game is open, and the cars themselves are driven on a frame at a time
## from it (`_advance_world_traffic`) so one can brake for another.
func _start_world_traffic() -> void:
	if world_traffic_tween != null and world_traffic_tween.is_valid():
		return
	world_car_runs.clear()
	for cars: Array in WORLD_TRAFFIC:
		var runs: Array = []
		for car: Dictionary in cars:
			runs.append(float(car["phase"]))
		world_car_runs.append(runs)
	world_traffic_clock = 0.0
	world_traffic_tween = create_tween().set_loops()
	world_traffic_tween.tween_method(_set_world_traffic, 0.0, 1.0, WORLD_CROSS_TIME)

func _set_world_traffic(value: float) -> void:
	# however much of a crossing has gone by since the last frame is how far the cars move on,
	# rather than where the clock says they should be, so a car held at a junction picks up
	# from where it stopped instead of jumping on once the way is clear. The move is made in
	# short slices, so a frame the game spent baking a city cannot jump a car over another one.
	var step := value - world_traffic_clock
	if step < 0.0:
		step += 1.0
	world_traffic_clock = value
	world_traffic = value
	if is_inside_tree():
		var left := minf(step, 0.1)
		while left > 0.0:
			var slice := minf(left, WORLD_TRAFFIC_SLICE)
			_advance_world_traffic(slice)
			left -= slice
	if screen == "worlds":
		queue_redraw()

## Moves every car on every world's streets on by `step` of a crossing, each at the pace
## `_world_car_pace` allows, so a car eases off for a car crossing in front of it instead of
## driving over it.
func _advance_world_traffic(step: float) -> void:
	if world_car_runs.is_empty() or step <= 0.0:
		return
	var viewport := get_viewport_rect().size
	for index in range(WORLD_TRAFFIC.size()):
		var cars: Array = WORLD_TRAFFIC[index]
		var runs: Array = world_car_runs[index]
		for slot in range(cars.size()):
			var car: Dictionary = cars[slot]
			var pace := _world_car_pace(viewport, index, slot)
			if pace <= 0.0:
				continue
			runs[slot] = fposmod(float(runs[slot]) + step * float(car["speed"]) * pace, 1.0)

## How much of its own speed the car at `slot` may drive at on this frame, from 1 when the
## street ahead is clear down to a crawl as it closes on a car in front or on a junction it has
## to give way at. Giving way is judged junction by junction rather than car by car: the car
## already in a junction, or the one with less of its street still to cover before it, goes
## first, so the traffic never ends up nose to nose with both waiting for the other.
func _world_car_pace(viewport: Vector2, index: int, slot: int) -> float:
	var cars: Array = WORLD_TRAFFIC[index]
	var runs: Array = world_car_runs[index]
	var car: Dictionary = cars[slot]
	var street := int(car["street"])
	var sideways := street >= WORLD_STREETS_ACROSS
	var inward := float(_world_street_direction(street))
	var here := _world_car_point(viewport, street, float(runs[slot]))
	var box := _world_car_box(str(car["sprite"]), sideways)
	var along := here.x if sideways else here.y
	var half := box.x if sideways else box.y
	var wall := _world_street_wall()
	var pace := 1.0
	for other in range(cars.size()):
		if other == slot:
			continue
		var mate: Dictionary = cars[other]
		if int(mate["street"]) != street:
			continue
		var mate_box := _world_car_box(str(mate["sprite"]), sideways)
		var at := _world_car_point(viewport, street, float(runs[other]))
		var ahead := ((at.x if sideways else at.y) - along) * inward
		if ahead <= 0.0:
			continue
		var room := ahead - half - (mate_box.x if sideways else mate_box.y) - WORLD_CAR_GAP
		pace = minf(pace, clampf(room / WORLD_CAR_GIVE_WAY, 0.0, 1.0))
	for crossing in range(WORLD_STREETS_DOWN if not sideways else WORLD_STREETS_ACROSS):
		var other_street := WORLD_STREETS_ACROSS + crossing if not sideways else crossing
		var junction := _world_street_rect(viewport, other_street).get_center()
		var to_junction := ((junction.y if not sideways else junction.x) - along) * inward
		if to_junction < -wall:
			# the junction is behind us
			continue
		var to_stop := to_junction - wall * 0.5 - half - WORLD_CAR_GAP
		if to_stop <= 0.0:
			# already in the junction: carry on and clear it
			continue
		if not _world_junction_yield(viewport, index, slot, street, other_street, to_stop):
			continue
		pace = minf(pace, clampf(to_stop / WORLD_CAR_GIVE_WAY, 0.0, 1.0))
	return pace

## Whether the car at `slot` gives way at the junction of its own street with `other_street`:
## it does if a car on that street is in the junction now, or is nearer to it than we are.
func _world_junction_yield(viewport: Vector2, index: int, slot: int, street: int, other_street: int, to_stop: float) -> bool:
	var cars: Array = WORLD_TRAFFIC[index]
	var runs: Array = world_car_runs[index]
	var ours := _world_street_rect(viewport, street).get_center()
	var wall := _world_street_wall()
	for other in range(cars.size()):
		if other == slot:
			continue
		var mate: Dictionary = cars[other]
		if int(mate["street"]) != other_street:
			continue
		var mate_sideways := other_street >= WORLD_STREETS_ACROSS
		var mate_box := _world_car_box(str(mate["sprite"]), mate_sideways)
		var at := _world_car_point(viewport, other_street, float(runs[other]))
		var theirs_along := at.x if mate_sideways else at.y
		var their_junction := ours.x if mate_sideways else ours.y
		var theirs := (their_junction - theirs_along) * float(_world_street_direction(other_street))
		var mate_half := mate_box.x if mate_sideways else mate_box.y
		if absf(theirs) < mate_half + wall * 0.5:
			# in the junction already
			return true
		if theirs <= 0.0:
			# out of it and away, so nothing to wait for
			continue
		var their_stop := theirs - wall * 0.5 - mate_half - WORLD_CAR_GAP
		if their_stop < to_stop or (is_equal_approx(their_stop, to_stop) and other < slot):
			# less of their street to cover than we have, so they go first
			return true
	return false

## One world's screen, drawn `offset` pixels across from the middle of the viewport: its
## name and how far through it you are along the bottom, and the way in - or the padlock and
## the stars it wants - in the middle. The writing cross-fades with the page so two worlds
## never read at once.
func _draw_world_page(index: int, viewport: Vector2, offset: float) -> void:
	var centre := viewport.x * 0.5 + offset
	var fade := clampf(1.0 - absf(offset) / viewport.x * 2.0, 0.0, 1.0)
	if fade <= 0.01:
		return
	var world_name := str(worlds[index]["name"]).to_upper()
	var name_pixel := viewport.x * 0.0086
	var name_top := viewport.y * 0.785
	_draw_pixel_text_at_centre(world_name, centre + name_pixel, name_top + name_pixel, name_pixel, _faded(Color("#0b1220", 0.68), fade))
	_draw_pixel_text_at_centre(world_name, centre, name_top, name_pixel, _faded(Color("#ffffff"), fade))
	# a world played right through carries the stars it earned under its name: one for
	# finishing it at all, another once every level is worth more than one, and the third
	# once every level in it is perfect
	var rating := world_rating(index)
	if rating > 0:
		_draw_world_rating(centre, name_top + float(GLYPH_HEIGHT) * name_pixel + viewport.y * 0.022, rating, viewport.x * 0.032, fade)
	# the way into the creator rides on the page of a world that has been finished, and only
	# that page: an unfinished neighbour never shows a pill of its own
	_draw_creator_button(viewport, index, offset, fade)

	if not world_is_unlocked(index):
		# a world not opened yet says nothing about how far through it you are. The padlock
		# stands on a plate of its own, so it reads as a padlock rather than as part of the
		# rooftops behind it
		var plate := Rect2(Vector2(centre, viewport.y * 0.48) - Vector2.ONE * viewport.x * 0.105, Vector2.ONE * viewport.x * 0.21)
		_draw_road_surface(plate, plate.size.x * 0.22, maxf(2.0, viewport.x * 0.005), _faded(Color("#0b1220", 0.74), fade), _faded(Color("#ffd9a8", 0.8), fade))
		var lock := Rect2(plate.get_center() - Vector2.ONE * viewport.x * 0.07, Vector2.ONE * viewport.x * 0.14)
		_draw_pixel_icon(LOCK_ICON, Rect2(lock.position + Vector2.ONE * viewport.x * 0.006, lock.size), _faded(Color("#0b1220", 0.85), fade), 0.8)
		_draw_pixel_icon(LOCK_ICON, lock, _faded(Color("#f7f1e4"), fade), 0.8)
		var need := "NEED %d STARS" % int(worlds[index]["stars_required"])
		var need_pixel := viewport.x * 0.0068
		var need_top := viewport.y * 0.552
		# a dark rim all the way round, because the writing stands over rooftops and windows
		var rim := maxf(1.6, need_pixel * 0.7)
		for edge in [Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), Vector2(0.0, 1.0), Vector2(-0.7, -0.7), Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7)]:
			var step: Vector2 = edge
			_draw_pixel_text_at_centre(need, centre + step.x * rim, need_top + step.y * rim, need_pixel, _faded(Color("#0b1220", 0.82), fade))
		_draw_pixel_text_at_centre(need, centre, need_top, need_pixel, _faded(Color("#ffe0b4"), fade))
		return

	# the call to play breathes, so the screen never sits there looking asleep
	var pixel := viewport.x * 0.0082 * (1.0 + TAP_PULSE_SCALE * tap_pulse)
	var top := viewport.y * 0.5 - float(GLYPH_HEIGHT) * pixel * 0.5
	_draw_pixel_text_at_centre("TAP TO PLAY", centre + pixel, top + pixel, pixel, _faded(Color("#0b1220", 0.68), fade))
	_draw_pixel_text_at_centre("TAP TO PLAY", centre, top, pixel, _faded(Color("#ffffff"), fade))

## The three stars a finished world is rated out of, under its name: lit for the stars it has
## earned and left faint for the rest, in a row with a dark rim so they read over the rooftops.
func _draw_world_rating(centre_x: float, top: float, earned: int, star_size: float, fade: float) -> void:
	var gap := star_size * 0.28
	var left := centre_x - (star_size * 3.0 + gap * 2.0) * 0.5
	for index in range(3):
		var star := Rect2(Vector2(left + float(index) * (star_size + gap), top), Vector2.ONE * star_size)
		if index < earned:
			_draw_pixel_icon(STAR_ICON, Rect2(star.position + Vector2.ONE * maxf(1.0, star_size * 0.08), star.size), _faded(Color("#0b1220", 0.7), fade), 1.0)
			_draw_pixel_icon(STAR_ICON, star, _faded(STAR, fade), 1.0)
			continue
		_draw_pixel_icon(STAR_ICON, star, _faded(Color("#0b1220", 0.5), fade), 1.0)
		_draw_pixel_icon(STAR_ICON, star, _faded(Color("#ffffff", 0.2), fade), 1.0)

## The prompt swells and settles on a loop. Stepped rather than smooth, in keeping with the
## pixel art, and it only repaints while the world select is on screen.
func _start_tap_pulse() -> void:
	if tap_pulse_tween != null and tap_pulse_tween.is_valid():
		return
	var tween := create_tween().set_loops()
	tween.tween_method(_set_tap_pulse, 0.0, 1.0, TAP_PULSE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_tap_pulse, 1.0, 0.0, TAP_PULSE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tap_pulse_tween = tween

func _set_tap_pulse(value: float) -> void:
	var step := roundi(value * float(TAP_PULSE_STEPS))
	if step == tap_pulse_step:
		return
	tap_pulse_step = step
	tap_pulse = float(step) / float(TAP_PULSE_STEPS)
	if screen == "worlds":
		queue_redraw()

func _faded(color: Color, amount: float) -> Color:
	return Color(color, color.a * amount)

## Where the world select's dots sit: along the foot of the screen, clear of a home indicator
## (`safe_area`).
func _world_dots_baseline(viewport: Vector2) -> float:
	return safe_area(viewport).end.y - viewport.y * 0.055

## Where the level select's dots sit, in the same place at the other end of the street.
func _level_dots_baseline(viewport: Vector2) -> float:
	return safe_area(viewport).end.y - viewport.y * 0.035

## The white dots that mark which world is on screen.
func _draw_world_dots(viewport: Vector2) -> void:
	_draw_page_dots(viewport, worlds.size(), world_scroll, world_scroll_dir, _world_dots_baseline(viewport), Color("#ffffff", 0.32), Color("#ffffff"))

## The dots that mark which page of the street is on screen, in the map's own ink so they
## read against the light ground.
func _draw_level_dots(viewport: Vector2) -> void:
	_draw_page_dots(viewport, page_count(), level_scroll, level_scroll_dir, _level_dots_baseline(viewport), Color(CITY_INK, 0.3), CITY_INK, dots_grow_page, dots_grow)

## The strip of screen that answers as the level select's dots-row scrubber, the dots' own
## band across the whole width so a finger can press anywhere along the foot and slide right
## across the row. A page without dots - a world of a single page - has nothing to scrub, and
## the settings cog keeps its corner of the foot to itself.
func _dots_touch_rect(viewport: Vector2) -> Rect2:
	if page_count() <= 1:
		return Rect2()
	var baseline := _level_dots_baseline(viewport)
	var half := maxf(viewport.x * 0.011 * 3.0, viewport.y * DOTS_TOUCH_HALF)
	return Rect2(Vector2(0.0, baseline - half), Vector2(viewport.x, half * 2.0))

## The page a finger at `x` points at: the dot nearest it, with the screen beyond either end
## of the row counting as the first and the last dot.
func _page_dot_for_x(viewport: Vector2, count: int, x: float) -> int:
	if count <= 1:
		return 0
	var gap := _page_dot_gap(viewport)
	var index := float(count - 1) * 0.5 + (x - viewport.x * 0.5) / gap
	return clampi(roundi(index), 0, count - 1)

## Pressing the dots row starts the quick scroll: the dot under the finger begins to swell
## and the page it marks becomes the one letting go will turn to. The street itself stays
## where it is until the finger is lifted. The cog and the star button keep their corners of
## the foot.
func _begin_dots_scrub(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if not _dots_touch_rect(viewport).has_point(pointer_pos):
		return
	if settings_available() and settings_button_rect(viewport).has_point(pointer_pos):
		return
	if level_star_button_rect(viewport).has_point(pointer_pos):
		return
	dots_scrub = true
	_scrub_dots_to(_page_dot_for_x(viewport, page_count(), pointer_pos.x))

## The finger has slid along the dots row: the swelling dot follows it to the page it marks.
func _move_dots_scrub(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	_scrub_dots_to(_page_dot_for_x(viewport, page_count(), pointer_pos.x))

## Points the quick scroll at `page`: the dot swells so the finger can see which page
## letting go will turn to, while the pages themselves do not move yet.
func _scrub_dots_to(page: int) -> void:
	var target := clampi(page, 0, page_count() - 1)
	if dots_scrub_target == target:
		return
	dots_scrub_target = target
	_grow_dots_target(target)

## Swells the dot the scrub points at: every dot the finger reaches swells from its own
## plain size, so sliding along the row reads as one dot after another popping up.
func _grow_dots_target(page: int) -> void:
	dots_grow_page = page
	_stop_dots_grow()
	dots_grow = 0.0
	var tween := create_tween()
	tween.tween_method(_set_dots_grow, 0.0, 1.0, DOT_GROW_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_finish_dots_grow)
	dots_grow_tween = tween
	queue_redraw()

func _set_dots_grow(value: float) -> void:
	dots_grow = value
	queue_redraw()

func _finish_dots_grow() -> void:
	dots_grow = 1.0
	queue_redraw()

func _stop_dots_grow() -> void:
	if dots_grow_tween != null and dots_grow_tween.is_valid():
		dots_grow_tween.kill()
	dots_grow_tween = null

## Letting go of the dots: the street turns to the page the finger picked - the same landing
## a swipe gives, with its sound and its car - and the dot settles back down to plain size.
func _end_dots_scrub() -> void:
	var target := dots_scrub_target
	dots_scrub = false
	dots_scrub_target = -1
	_stop_dots_grow()
	dots_grow = 0.0
	dots_grow_page = -1
	if target >= 0:
		_set_level_page(target)
	queue_redraw()

## The cog that opens the settings, in the page's bottom-right corner - clear of the title and
## of the world's name, and of the page dots which mark the middle of the foot - and inside the
## screen's safe area, clear of a home indicator.
func _settings_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	var button_size := viewport.x * 0.10
	var foot := safe_area(viewport).end.y
	return Rect2(Vector2(viewport.x - margin - button_size, foot - margin - button_size), Vector2.ONE * button_size)

## Where the cog stands on the screen on show: the bottom-right corner of the world select and
## of the level select, and the top-right corner of a level, opposite its close button.
func settings_button_rect(viewport: Vector2) -> Rect2:
	if screen == "game":
		return game_button_rects(viewport, _board_rect(viewport))["settings"]
	return _settings_button_rect(viewport)

## The star button in the foot's bottom-left corner of the level select, the settings cog's
## mirror at the same height: pressing it flips the stops over to their stars, and pressing it
## again flips them back to their numbers.
func level_star_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	var cog := _settings_button_rect(viewport)
	return Rect2(Vector2(margin, cog.position.y), cog.size)

## The colour the star button's star is drawn in: black in BUSY VILLAGE, whose pale dirt the
## gold star barely shows on, and gold on the darker tarmac of the other two worlds.
func _level_star_colour() -> Color:
	return Color.BLACK if _city_theme() == "village" else STAR

## The star button: the road button the cog is cut from, stamped with its star.
func _draw_level_star_button(viewport: Vector2) -> void:
	var button := level_star_button_rect(viewport)
	_draw_road_button(button)
	_draw_pixel_icon(STAR_ICON, button, _level_star_colour(), 0.62)

## A slanted band of pale light sweeping over a control's face as `amount` runs 0 to 1, cut
## to the rounded face so no glint spills over the rim.
func _draw_face_sheen(rect: Rect2, radius: float, edge: float, amount: float) -> void:
	if amount <= 0.0 or amount >= 1.0:
		return
	var short := minf(rect.size.x, rect.size.y)
	var face := _rounded_rect_points(rect.grow(-edge), maxf(radius - edge, 1.0))
	var band := rect.size.x * 0.32
	var travel := rect.size.x + band * 2.0
	var centre := rect.position.x - band + travel * amount
	var lean := short * 0.5
	var over := short * 0.2
	var stripe := PackedVector2Array([
		Vector2(centre + lean, rect.position.y - over),
		Vector2(centre + band + lean, rect.position.y - over),
		Vector2(centre + band, rect.end.y + over),
		Vector2(centre, rect.end.y + over),
	])
	var clipped := _clip_polygon(stripe, face)
	if clipped.size() >= 3:
		draw_colored_polygon(clipped, Color("#ffffff", 0.45))

## The part of polygon `subject` that lies inside the convex polygon `clip` (Sutherland-Hodgman).
func _clip_polygon(subject: PackedVector2Array, clip: PackedVector2Array) -> PackedVector2Array:
	if subject.size() < 3 or clip.size() < 3:
		return PackedVector2Array()
	# the clip polygon's winding, so the inside of each edge is known whichever way it runs
	var winding := 0.0
	for index in range(clip.size()):
		var corner: Vector2 = clip[index]
		var after: Vector2 = clip[(index + 1) % clip.size()]
		winding += corner.x * after.y - after.x * corner.y
	var output := subject
	for index in range(clip.size()):
		var from: Vector2 = clip[index]
		var to: Vector2 = clip[(index + 1) % clip.size()]
		var input := output
		output = PackedVector2Array()
		if input.is_empty():
			break
		var previous: Vector2 = input[input.size() - 1]
		var previous_side := _polygon_side(previous, from, to) * winding
		for point in input:
			var side := _polygon_side(point, from, to) * winding
			if side >= 0.0:
				if previous_side < 0.0:
					output.append(_segment_line_hit(previous, point, from, to))
				output.append(point)
			elif previous_side >= 0.0:
				output.append(_segment_line_hit(previous, point, from, to))
			previous = point
			previous_side = side
	return output

## Which side of the line through `from` and `to` the point falls on - positive to one side,
## negative to the other.
func _polygon_side(point: Vector2, from: Vector2, to: Vector2) -> float:
	return (to - from).cross(point - from)

## Where the segment from `start` to `finish` crosses the endless line through `from` and `to`.
func _segment_line_hit(start: Vector2, finish: Vector2, from: Vector2, to: Vector2) -> Vector2:
	var start_side := _polygon_side(start, from, to)
	var finish_side := _polygon_side(finish, from, to)
	if is_equal_approx(start_side, finish_side):
		return finish
	return start.lerp(finish, start_side / (start_side - finish_side))

## Starts the sheen sweeping across the furthest level's stop, again and again: each pass
## over the stop is followed by a long rest, so the glint keeps catching the eye without
## becoming a blur.
func _start_level_sheen() -> void:
	_stop_level_sheen()
	var tween := create_tween().set_loops()
	tween.tween_method(_set_level_sheen, 0.0, 1.0, LEVEL_SHEEN_SWEEP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(LEVEL_SHEEN_PAUSE)
	level_sheen_tween = tween

func _set_level_sheen(value: float) -> void:
	level_sheen = value
	if screen == "levels":
		queue_redraw()

func _stop_level_sheen() -> void:
	if level_sheen_tween != null and level_sheen_tween.is_valid():
		level_sheen_tween.kill()
	level_sheen_tween = null
	level_sheen = 0.0

## The way into the level creator: a pill in the bottom-left corner of a world's page, the
## cog's mirror on the other side of the page dots, at the same height and cut from the same
## road materials. It belongs to the page of a world that has been played right through
## (`_creator_ruleset_open`), so the creator is something the player earns world by world
## rather than something that sits over the whole map from the first launch.
func creator_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	var cog := _settings_button_rect(viewport)
	return Rect2(Vector2(margin, cog.position.y), Vector2(viewport.x * 0.30, cog.size.y))

## Draws a world's pill on its own page, sliding and fading with the page's other writing so
## an unfinished page beside it has none. The pill takes the look of the world whose page it
## belongs to rather than the one currently in the middle of the screen.
func _draw_creator_button(viewport: Vector2, index: int, offset: float, fade: float) -> void:
	if not _creator_ruleset_open(index):
		return
	var button := creator_button_rect(viewport)
	var shifted := Rect2(button.position + Vector2(offset, 0.0), button.size)
	var painted := paint_world
	paint_world = index
	_draw_road_button(shifted, _faded(_play_road(), fade), _faded(_play_kerb(), fade))
	_draw_pixel_text_in("CREATE", shifted, _faded(_play_ink(), fade))
	paint_world = painted

## The cog that opens the settings, cut from the road's own materials so it sits with the rest
## of the controls. It follows the world on show, so it is a dirt tile in the village and
## asphalt in the city.
func _draw_settings_button(viewport: Vector2) -> void:
	var button := settings_button_rect(viewport)
	_draw_road_button(button)
	_draw_gear(button, _play_ink(), _play_road())

## A cog: a toothed wheel with a hole through the middle. It is built from its points rather
## than stamped from a few pixels, so the teeth stay teeth at any button size - a hand-drawn
## pattern this small only ever reads as a circle. The hole is punched in the face colour the
## gear is drawn on, so it works on the village's dirt and the city's asphalt alike.
func _draw_gear(rect: Rect2, colour: Color, face: Color) -> void:
	var centre := rect.get_center()
	var outer := minf(rect.size.x, rect.size.y) * 0.40
	var root := outer * 0.74
	var teeth := 8
	# each tooth is a flat-topped lug standing on a round root
	var points := PackedVector2Array()
	var span := TAU / float(teeth)
	for tooth in range(teeth):
		var base := span * float(tooth)
		points.append(centre + Vector2(cos(base), sin(base)) * root)
		points.append(centre + Vector2(cos(base + span * 0.12), sin(base + span * 0.12)) * outer)
		points.append(centre + Vector2(cos(base + span * 0.38), sin(base + span * 0.38)) * outer)
		points.append(centre + Vector2(cos(base + span * 0.5), sin(base + span * 0.5)) * root)
	draw_colored_polygon(points, colour)
	draw_circle(centre, outer * 0.30, face)

## The settings menu: a card over the screen with a switch for the music and one for the
## sound effects, a link to the privacy notice, and a button to put it away again.
func _draw_settings(viewport: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport), Color("#06101a", 0.72))
	var panel := _settings_panel_rect(viewport)
	var radius := panel.size.x * 0.08
	_draw_road_surface(panel, radius, maxf(3.0, panel.size.x * 0.012), Color("#101a26", 0.98), Color("#ffd9a8", 0.9))
	var rows := _settings_rows(viewport)

	var title := "SETTINGS"
	var title_pixel := _pixel_fit(title, panel.size.x * 0.075, panel.size.x * 0.7)
	_draw_pixel_text_at_centre(title, panel.get_center().x, panel.position.y + panel.size.y * 0.09, title_pixel, Color("#f7f1e4"))

	# both labels are set at the size the longer one fits, so they read as a pair
	var label_pixel := _pixel_fit("MUSIC", panel.size.y * 0.085, rows["music"].size.x * 0.46)
	for key in ["music", "sfx"]:
		var row: Rect2 = rows[key]
		var label := "MUSIC" if key == "music" else "SFX"
		_draw_pixel_text(label, row.position.x, row.get_center().y - float(GLYPH_HEIGHT) * label_pixel * 0.5, label_pixel, Color("#f7f1e4"))
		_draw_toggle(rows[key + "_switch"], bool(music_on) if key == "music" else bool(sfx_on))

	_draw_privacy_link(rows["privacy"])

	var done: Rect2 = rows["done"]
	_draw_road_button(done, Color("#38b764"), Color("#a7e86b"))
	_draw_pixel_text_in("DONE", done, Color("#10281a"))

## The privacy notice link: gold, underlined, and centred in its row so it reads as a link
## beside the switches rather than another setting of its own.
func _draw_privacy_link(rect: Rect2) -> void:
	var pixel := _pixel_fit(PRIVACY_NOTICE_LABEL, rect.size.y * 0.42, rect.size.x * 0.94)
	var text_size := _pixel_text_size(PRIVACY_NOTICE_LABEL, 1.0) * pixel
	var left := rect.get_center().x - text_size.x * 0.5
	var top := rect.get_center().y - text_size.y * 0.5
	var colour := Color("#ffd9a8")
	_draw_pixel_text(PRIVACY_NOTICE_LABEL, left, top, pixel, colour)
	draw_rect(Rect2(Vector2(left, top + text_size.y + pixel * 0.4), Vector2(text_size.x, maxf(1.0, pixel * 0.35))), colour)

## Opens the privacy notice in the device's browser. A device with no browser to hand it to
## fails quietly and leaves the settings card where it is.
func open_privacy_notice() -> void:
	if privacy_notice_opener.is_valid():
		privacy_notice_opener.call(PRIVACY_NOTICE_URL)
		return
	var result := OS.shell_open(PRIVACY_NOTICE_URL)
	if result != OK:
		push_warning("Could not open the privacy notice: %s" % error_string(result))

## A switch, drawn as a pill with the knob at the end the switch is set to: warm gold for on,
## the quiet slate of the level screen's secondary buttons for off.
func _draw_toggle(rect: Rect2, on: bool) -> void:
	_draw_road_surface(rect, rect.size.y * 0.5, maxf(2.0, rect.size.y * 0.12),
		Color("#f6c453") if on else Color("#2b3648"), Color("#ffd9a8") if on else Color("#5d6b82"))
	var knob := rect.size.y * 0.72
	var centre := Vector2(rect.end.x - rect.size.y * 0.5 if on else rect.position.x + rect.size.y * 0.5, rect.get_center().y)
	draw_circle(centre, knob * 0.5, Color("#10281a") if on else Color("#97a6bd"))

## Where the settings card stands and where its switches sit inside it.
func _settings_panel_rect(viewport: Vector2) -> Rect2:
	var width := minf(viewport.x * 0.8, viewport.y * 0.62)
	var height := viewport.y * 0.46
	return Rect2(Vector2((viewport.x - width) * 0.5, viewport.y * 0.27), Vector2(width, height))

func _settings_rows(viewport: Vector2) -> Dictionary:
	var panel := _settings_panel_rect(viewport)
	var inset := panel.size.x * 0.10
	var switch := Vector2(panel.size.x * 0.19, panel.size.y * 0.085)
	var left := panel.position.x + inset
	var right := panel.end.x - inset
	var music_y := panel.position.y + panel.size.y * 0.28
	var sfx_y := panel.position.y + panel.size.y * 0.43
	var privacy_y := panel.position.y + panel.size.y * 0.575
	return {
		"music": Rect2(Vector2(left, music_y), Vector2(right - left, switch.y)),
		"music_switch": Rect2(Vector2(right - switch.x, music_y), switch),
		"sfx": Rect2(Vector2(left, sfx_y), Vector2(right - left, switch.y)),
		"sfx_switch": Rect2(Vector2(right - switch.x, sfx_y), switch),
		"privacy": Rect2(Vector2(left, privacy_y), Vector2(right - left, switch.y)),
		"done": Rect2(Vector2(panel.get_center().x - panel.size.x * 0.2, panel.position.y + panel.size.y * 0.74), Vector2(panel.size.x * 0.4, panel.size.y * 0.13)),
	}

## A row of dots marking the page on show. The active dot bleeds into a capsule reaching
## for the dot being navigated to, and stays solid the whole way, so a swipe reads as one
## dot stretching into the next rather than two dots fading through grey. `grow_page` is the
## dot the dots-row scrub is pointing at, which swells by `grow` - a scrub skips the swipe
## altogether, and the swelling dot says which page letting go will land on.
func _draw_page_dots(viewport: Vector2, count: int, scroll_value: float, direction: float, baseline: float, dim: Color, bright: Color, grow_page := -1, grow := 0.0) -> void:
	var radius := viewport.x * 0.011
	for index in range(count):
		draw_circle(_page_dot_position(viewport, float(index), count, baseline), radius, dim)
	var bleed := _page_dot_bleed(viewport, count, scroll_value, direction, baseline)
	if bleed.is_empty():
		var scroll := clampf(scroll_value, 0.0, float(maxi(0, count - 1)))
		draw_circle(_page_dot_position(viewport, float(roundi(scroll)), count, baseline), radius, bright)
	else:
		var tail: Vector2 = bleed[0]
		var head: Vector2 = bleed[1]
		if absf(head.x - tail.x) > radius * 0.5:
			draw_line(tail, head, bright, radius * 2.0, true)
		draw_circle(tail, radius, bright)
		draw_circle(head, radius, bright)
	if grow_page >= 0 and grow_page < count and grow > 0.0:
		draw_circle(_page_dot_position(viewport, float(grow_page), count, baseline), radius * (1.0 + DOT_GROW_SCALE * grow), bright)

## The distance from one dot to the next.
func _page_dot_gap(viewport: Vector2) -> float:
	return viewport.x * 0.04

## Where a dot sits, counted in pages so it can be taken fractionally.
func _page_dot_position(viewport: Vector2, index: float, count: int, baseline: float) -> Vector2:
	var gap := _page_dot_gap(viewport)
	return Vector2(viewport.x * 0.5 + gap * (index - float(count - 1) * 0.5), baseline)

## The capsule the active dot bleeds into: the dot being left and the head reaching for the
## next one, in screen space. It leads the way the pages are travelling, so going back to
## the page before stretches the dot it came from leftwards rather than rightwards.
func _page_dot_bleed(viewport: Vector2, count: int, scroll_value: float, direction: float, baseline: float) -> Array:
	var scroll := clampf(scroll_value, 0.0, float(maxi(0, count - 1)))
	var root := int(floor(scroll))
	var bleed := scroll - float(root)
	if bleed <= 0.001 or root + 1 >= count:
		return []
	var tail := float(root + 1) if direction < 0.0 else float(root)
	var head := lerpf(float(root), float(root + 1), bleed)
	return [_page_dot_position(viewport, tail, count, baseline), _page_dot_position(viewport, head, count, baseline)]

func _world_dot_scroll() -> float:
	return clampf(world_scroll, 0.0, float(maxi(0, worlds.size() - 1)))

## The world dots' bleed, kept for the smoke test's swipe-direction check.
func _world_dot_bleed(viewport: Vector2) -> Array:
	return _page_dot_bleed(viewport, worlds.size(), world_scroll, world_scroll_dir, _world_dots_baseline(viewport))

## The tap target for a world: the whole screen, once that world is the one on show.
func world_card_rect(index: int) -> Rect2:
	if index != world_index:
		return Rect2()
	return Rect2(Vector2.ZERO, get_viewport_rect().size)

## Turn to a world's screen at once, without sliding, as opening it from a level list does.
func _show_world(index: int) -> void:
	world_index = clampi(index, 0, maxi(0, worlds.size() - 1))
	world_scroll = float(world_index)
	_stop_world_settle()
	_update_music()
	queue_redraw()

## Drag the world pages along with the finger. The row's ends give only a sliver, so a swipe
## that has nowhere to go stops early and says so.
func _drag_world(pointer_pos: Vector2) -> void:
	var width := maxf(1.0, get_viewport_rect().size.x)
	var last := float(maxi(0, worlds.size() - 1))
	var target := world_drag_start - (pointer_pos.x - pointer_origin.x) / width
	if target < 0.0:
		target = -minf(WORLD_OVERSHOOT, -target * 0.12)
	elif target > last:
		target = last + minf(WORLD_OVERSHOOT, (target - last) * 0.12)
	_set_world_scroll(target)

## Let go: settle on the world the swipe was heading for. A flick carries over one world
## even if it stopped short of halfway, and a swipe inside the swipe box turns nothing.
func _end_world_swipe(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var last := float(maxi(0, worlds.size() - 1))
	var dx := pointer_pos.x - pointer_origin.x
	var target := roundf(clampf(world_scroll, 0.0, last))
	if absf(dx) > viewport.x * 0.12 and absf(dx) > absf(pointer_pos.y - pointer_origin.y):
		target = clampf(roundf(world_drag_start) - signf(dx), 0.0, last)
	_settle_world(target)

func _settle_world(target: float) -> void:
	var moved := int(roundf(target)) != world_index
	world_index = int(roundf(target))
	_stop_world_settle()
	_update_music()
	if moved:
		play_sfx("swipe")
	if is_equal_approx(world_scroll, target):
		world_scroll = target
		queue_redraw()
		return
	var tween := create_tween()
	tween.tween_method(_set_world_scroll, world_scroll, target, WORLD_SWIPE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_stop_world_settle)
	world_settle_tween = tween

func _set_world_scroll(value: float) -> void:
	if not is_equal_approx(value, world_scroll):
		world_scroll_dir = signf(value - world_scroll)
	world_scroll = value
	queue_redraw()

func _stop_world_settle() -> void:
	if world_settle_tween != null and world_settle_tween.is_valid():
		world_settle_tween.kill()
	world_settle_tween = null

## Opens a world from the world map, on the page holding the furthest level the player has
## opened. The first part of the tutorial opens here when it has not been shown yet.
func _open_world_levels(index: int) -> void:
	if index < 0 or index >= worlds.size() or not world_is_unlocked(index):
		return
	play_sfx("select")
	world_index = index
	level_index = 0
	settings_open = false
	tutorial_open = false
	tutorial_stage = ""
	tutorial_world = -1
	tutorial_page = 0
	tutorial_opt_out = false
	# onto the street before the page is set, so the car arrives with its engine
	screen = "levels"
	_show_page(progress_page())
	_reset_level_stops()
	_announce_street_car()
	_maybe_open_tutorial_stage(TUTORIAL_STAGE_LEVELS)
	queue_redraw()

# --- tutorial ---------------------------------------------------------------

## Which part of the three-part tutorial `stage` is: 0 for the level list, 1 for a level,
## 2 for leaving a level. An empty stage asks about the one on the card now.
func tutorial_stage_index(stage := "") -> int:
	var target := tutorial_stage if stage.is_empty() else stage
	if target == TUTORIAL_STAGE_CREATE:
		return 0
	return maxi(0, TUTORIAL_STAGES.find(target))

## Whether a world gets the full three-part tutorial - a world with only classic cars, which
## has a new rule only at the level list. The other worlds teach their rules in one tutorial
## when the world is entered and leave the level screens uncluttered.
func world_uses_full_tutorial(index := -1) -> bool:
	if worlds.is_empty():
		return false
	var target := clampi(world_index if index < 0 else index, 0, worlds.size() - 1)
	return str(worlds[target].get("rule", "classic")) == "classic"

## How many tutorial parts this world has: three for the full breakdown, one for the other worlds.
func tutorial_stage_total(index := -1) -> int:
	return TUTORIAL_STAGES.size() if world_uses_full_tutorial(index) else 1

func is_tutorial_stage(stage: String) -> bool:
	return TUTORIAL_STAGES.has(stage) or stage == TUTORIAL_STAGE_CREATE

## The pages of one part of the tutorial. The world-enter part starts with an intro to the
## world: a world with only classic cars then explains picking a level and its difficulty
## light, while the taxi and dual-rule worlds explain their special rules instead. The other
## two parts open on entering a level and on leaving a level, and are only used by the full
## breakdown world. The creator part is a single page welcoming the player to the creator.
func tutorial_pages(stage := "") -> Array:
	var stage_id := tutorial_stage if stage.is_empty() else stage
	match stage_id:
		TUTORIAL_STAGE_PLAY:
			return [
				{
					"title": "HOW TO PLAY",
					"visual": "drag",
					"lines": [
						"DRAG A CAR ALONG ITS LANE.",
						"CARS ONLY MOVE FORWARD OR BACK.",
						"ONE DRAG COUNTS AS ONE MOVE.",
					],
				},
				{
					"title": "FREE THE RED CIVIC",
					"visual": "classic",
					"lines": [
						"HELP THE RED CIVIC ESCAPE",
						"THROUGH THE RIGHT EXIT.",
						"MOVE OTHER CARS OUT OF ITS ROW.",
						"EACH LEVEL HAS A MOVE LIMIT.",
					],
				},
			]
		TUTORIAL_STAGE_STREET:
			return [
				{
					"title": "MOVE BETWEEN LEVELS",
					"visual": "swipe",
					"lines": [
						"SWIPE LEFT OR RIGHT TO MOVE",
						"FORWARD AND BACK",
						"BETWEEN LEVEL PAGES.",
					],
				},
				{
					"title": "SEE YOUR STARS",
					"visual": "star_button",
					"lines": [
						"TAP THE STAR BUTTON",
						"TO SEE LEVEL STARS.",
						"STARS CAN UNLOCK NEW WORLDS.",
					],
				},
			]
		TUTORIAL_STAGE_CREATE:
			return [
				{
					"title": "WELCOME TO THE LEVEL CREATOR",
					"visual": "creator",
					"lines": [
						"CREATE CUSTOM LEVELS.",
						"DRAG A CAR ONTO THE BOARD -",
						"DRAG IT OFF TO REMOVE IT.",
					],
				},
			]
		TUTORIAL_STAGE_LEVELS:
			var world_at := clampi(tutorial_world if tutorial_world >= 0 else world_index, 0, maxi(0, worlds.size() - 1))
			var world_name := "CARUZZLE"
			var world_rule := "classic"
			if world_at < worlds.size():
				world_name = str(worlds[world_at].get("name", "CARUZZLE")).to_upper()
				world_rule = str(worlds[world_at].get("rule", "classic"))
			var welcome := [
				"A QUIET VILLAGE FULL OF PARKED CARS.",
				"HELP THE RED CIVIC ESCAPE.",
				"LET'S GET YOU ON THE ROAD.",
			]
			match world_rule:
				"taxi":
					welcome = [
						"A BUSY TOWN FULL OF TAXIS.",
						"SWIPE THEM CLEAR TO MAKE ROOM.",
						"LET'S GET YOU ON THE ROAD.",
					]
				"dual":
					welcome = [
						"A CROWDED CITY WITH TWO EXITS.",
						"BOTH GOAL CARS MUST ESCAPE.",
						"LET'S GET YOU ON THE ROAD.",
					]
			var intro_page := {
				"title": "WELCOME TO %s" % world_name,
				"visual": "welcome",
				"lines": welcome,
			}
			match world_rule:
				"taxi":
					return [
						intro_page,
						{
							"title": "MEET THE TAXIS",
							"visual": "taxi",
							"lines": [
								"SWIPE A YELLOW TAXI TO MOVE",
								"IT ALONG ITS LANE.",
								"IT DRIVES UNTIL BLOCKED.",
							],
						},
					]
				"dual":
					return [
						intro_page,
						{
							"title": "TWO WAYS OUT",
							"visual": "dual",
							"lines": [
								"TWO GOAL CARS MUST ESCAPE.",
								"RED LEAVES THROUGH THE RIGHT.",
								"BLUE LEAVES DOWN THE BOTTOM.",
								"FREE BOTH TO CLEAR THE LEVEL.",
							],
						},
					]
			return [
				intro_page,
				{
					"title": "PICK A LEVEL",
					"visual": "select",
					"lines": [
						"TAP A LEVEL CARD TO PLAY IT.",
						"THE TRAFFIC LIGHT UNDER THE NUMBER",
						"SHOWS THE LEVEL'S DIFFICULTY.",
						"GREEN EASY / AMBER MEDIUM / RED HARD.",
					],
				},
			]
	return []

## Where a tutorial part is remembered: the world's id and the part's stage.
func tutorial_key(stage := "", index := -1) -> String:
	var stage_id := tutorial_stage if stage.is_empty() else stage
	if stage_id == TUTORIAL_STAGE_CREATE:
		return TUTORIAL_STAGE_CREATE
	if worlds.is_empty():
		return stage_id
	var world_at := index
	if world_at < 0:
		world_at = tutorial_world if tutorial_world >= 0 else world_index
	world_at = clampi(world_at, 0, worlds.size() - 1)
	return "%s/%s" % [str(worlds[world_at].get("id", "")), stage_id]

## Whether this world's tutorial part has been muted with its checkbox.
func tutorial_stage_muted(stage := "", index := -1) -> bool:
	var key := tutorial_key(stage, index)
	return not key.is_empty() and bool(tutorials_muted.get(key, false))

func _maybe_open_tutorial_stage(stage: String) -> bool:
	if tutorial_open or not is_tutorial_stage(stage) or tutorial_stage_muted(stage, world_index):
		return false
	return open_tutorial(stage)

func open_tutorial(stage: String) -> bool:
	if tutorial_open or not is_tutorial_stage(stage):
		return false
	var world_at := clampi(world_index, 0, maxi(0, worlds.size() - 1))
	if stage != TUTORIAL_STAGE_LEVELS and stage != TUTORIAL_STAGE_CREATE and not world_uses_full_tutorial(world_at):
		return false
	if tutorial_stage_muted(stage, world_at):
		return false
	tutorial_stage = stage
	tutorial_world = world_at
	tutorial_page = 0
	tutorial_opt_out = false
	tutorial_open = true
	settings_open = false
	pointer_active = false
	dots_scrub = false
	queue_redraw()
	return true

## Puts the tutorial away. Ticking the card's checkbox before closing mutes only this world's
## tutorial part; leaving it clear means the part opens again the next time its moment comes.
func close_tutorial() -> void:
	if not tutorial_open:
		return
	var mute_tutorial := tutorial_opt_out
	var finished_key := tutorial_key(tutorial_stage, tutorial_world)
	tutorial_open = false
	tutorial_stage = ""
	tutorial_world = -1
	tutorial_page = 0
	tutorial_opt_out = false
	if mute_tutorial and not finished_key.is_empty() and not bool(tutorials_muted.get(finished_key, false)):
		tutorials_muted[finished_key] = true
		_save_progress()
	queue_redraw()

func _handle_tutorial_tap(pointer_pos: Vector2) -> void:
	var layout := tutorial_layout(get_viewport_rect().size)
	var pages := tutorial_pages()
	var last := maxi(0, pages.size() - 1)
	var check_rect: Rect2 = layout["check"]
	if check_rect.grow(check_rect.size.y * 0.25).has_point(pointer_pos):
		play_sfx("toggle")
		tutorial_opt_out = not tutorial_opt_out
		queue_redraw()
		return
	if (layout["skip"] as Rect2).has_point(pointer_pos):
		play_sfx("press")
		close_tutorial()
		return
	if (layout["back"] as Rect2).has_point(pointer_pos):
		_turn_tutorial_page(-1)
		return
	if (layout["next"] as Rect2).has_point(pointer_pos):
		if tutorial_page >= last:
			play_sfx("select")
			close_tutorial()
		else:
			_turn_tutorial_page(1)
		return

## Swiping the card turns its pages the way the NEXT and BACK buttons do: left for the next
## page and right for the one before, only when the swipe is mostly sideways.
func _handle_tutorial_swipe(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var dx := pointer_pos.x - pointer_origin.x
	var dy := pointer_pos.y - pointer_origin.y
	var reach := maxf(48.0, viewport.x * 0.07)
	if absf(dx) < reach or absf(dx) <= absf(dy):
		return
	_turn_tutorial_page(1 if dx < 0.0 else -1, true)

## Steps the tutorial one page the way `direction` leads, clamped to the pages it has.
func _turn_tutorial_page(direction: int, from_swipe := false) -> bool:
	var pages := tutorial_pages()
	var last := maxi(0, pages.size() - 1)
	var target := clampi(tutorial_page + direction, 0, last)
	if target == tutorial_page:
		return false
	tutorial_page = target
	play_sfx("swipe" if from_swipe else "press")
	queue_redraw()
	return true

## Where the tutorial card and its contents stand for this screen size.
func tutorial_layout(viewport: Vector2) -> Dictionary:
	var safe := safe_area(viewport)
	var panel_w := minf(viewport.x * TUTORIAL_PANEL_WIDTH, TUTORIAL_PANEL_MAX_WIDTH)
	var panel_h := minf(safe.size.y * TUTORIAL_PANEL_HEIGHT, TUTORIAL_PANEL_MAX_HEIGHT)
	var panel_rect := Rect2(
		Vector2((viewport.x - panel_w) * 0.5, safe.position.y + (safe.size.y - panel_h) * 0.5),
		Vector2(panel_w, panel_h)
	)
	var inner := panel_rect.grow(-panel_w * TUTORIAL_PANEL_PAD)
	var title_top := panel_rect.position.y + panel_h * 0.055
	var title_rect := Rect2(inner.position.x, title_top, inner.size.x, panel_h * 0.14)
	var visual_top := title_rect.end.y + panel_h * 0.015
	var visual_rect := Rect2(inner.position.x, visual_top, inner.size.x, panel_h * 0.285)
	var button_h := panel_h * 0.085
	var button_y := panel_rect.end.y - panel_h * 0.145
	var button_gap := panel_w * 0.035
	var button_w := (inner.size.x - button_gap * 2.0) / 3.0
	var dots_y := button_y - panel_h * 0.052
	var check_h := panel_h * 0.047
	var check_y := dots_y - panel_h * 0.034 - check_h
	var box_size := check_h * 0.78
	var label_units := maxf(_pixel_text_size(TUTORIAL_OPT_OUT_LABEL, 1.0).x, 1.0)
	var label_max := inner.size.x - box_size - check_h * 0.5
	var check_pixel := minf(panel_h * 0.0033, label_max * 0.98 / label_units)
	var check_gap := check_h * 0.35
	var check_w := box_size + check_gap + _pixel_text_size(TUTORIAL_OPT_OUT_LABEL, check_pixel).x
	var check_x := inner.get_center().x - check_w * 0.5
	var body_top := visual_rect.end.y + panel_h * 0.026
	var body_rect := Rect2(inner.position.x, body_top, inner.size.x, maxf(check_y - panel_h * 0.022 - body_top, 0.0))
	return {
		"panel": panel_rect,
		"inner": inner,
		"title": title_rect,
		"visual": visual_rect,
		"body": body_rect,
		"dots_y": dots_y,
		"check": Rect2(check_x, check_y + (check_h - box_size) * 0.5, check_w, box_size),
		"check_box": Rect2(check_x, check_y + (check_h - box_size) * 0.5, box_size, box_size),
		"check_gap": check_gap,
		"check_pixel": check_pixel,
		"back": Rect2(inner.position.x, button_y, button_w, button_h),
		"skip": Rect2(inner.position.x + button_w + button_gap, button_y, button_w, button_h),
		"next": Rect2(inner.position.x + (button_w + button_gap) * 2.0, button_y, button_w, button_h),
	}

## The tutorial card: the page's headline and illustrated guide, the copy under it, the page
## dots and the three controls that step through it or skip it.
func _draw_tutorial(viewport: Vector2) -> void:
	if tutorial_world < 0 or tutorial_world >= worlds.size():
		return
	var pages := tutorial_pages()
	if pages.is_empty():
		return
	tutorial_page = clampi(tutorial_page, 0, pages.size() - 1)
	var layout := tutorial_layout(viewport)
	var panel: Rect2 = layout["panel"]
	var title_rect: Rect2 = layout["title"]
	var visual_rect: Rect2 = layout["visual"]
	var body_rect: Rect2 = layout["body"]
	var page: Dictionary = pages[tutorial_page]
	var body_lines: Array = page.get("lines", [])
	var painted := paint_world
	paint_world = tutorial_world

	draw_rect(Rect2(Vector2.ZERO, viewport), Color("#06101a", 0.84))
	var radius := panel.size.x * 0.045
	draw_colored_polygon(_rounded_rect_points(Rect2(panel.position + Vector2(0.0, panel.size.y * 0.014), panel.size), radius), Color("#02070d", 0.5))
	_draw_road_surface(panel, radius, maxf(3.0, panel.size.x * 0.007), Color("#0d1c2b", 0.98), Color(_play_kerb(), 0.9))

	_draw_tutorial_title(title_rect, str(page.get("title", "")), Color("#ffffff"))
	_draw_tutorial_visual(visual_rect, str(page.get("visual", "drag")))
	_draw_tutorial_lines(body_rect, body_lines)
	_draw_tutorial_checkbox(layout)
	_draw_tutorial_dots(panel, pages.size(), tutorial_page, float(layout["dots_y"]))

	var back: Rect2 = layout["back"]
	var skip: Rect2 = layout["skip"]
	var next: Rect2 = layout["next"]
	if tutorial_page > 0:
		_draw_road_button(back, WIN_QUIET_FACE, WIN_QUIET_RIM)
		_draw_pixel_text_in("BACK", back, WIN_QUIET_INK)
	else:
		_draw_road_button(back, _faded(WIN_QUIET_FACE, 0.45), _faded(WIN_QUIET_RIM, 0.35))
		_draw_pixel_text_in("BACK", back, _faded(WIN_QUIET_INK, 0.35))
	_draw_road_button(skip, WIN_QUIET_FACE, WIN_QUIET_RIM)
	_draw_pixel_text_in("SKIP", skip, WIN_QUIET_INK)
	_draw_road_button(next, WIN_NEXT_FACE, WIN_NEXT_RIM)
	_draw_pixel_text_in("GOT IT" if tutorial_page >= pages.size() - 1 else "NEXT", next, WIN_NEXT_INK)
	paint_world = painted

func _tutorial_join_words(words: Array, begin: int, finish: int) -> String:
	var line := ""
	for index in range(begin, finish):
		if not line.is_empty():
			line += " "
		line += str(words[index])
	return line

## The tutorial headline fills the full width of the card, split onto two lines when a single
## line would have to shrink so far that it looks smaller than the headline on the next page.
func _draw_tutorial_title(area: Rect2, value: String, colour: Color) -> void:
	var text := value.to_upper()
	if text.is_empty():
		return
	var words := text.split(" ", false)
	var units := _pixel_text_size(text, 1.0).x
	var cap := 7.2
	var pixel := minf(cap, area.size.x * 0.94 / maxf(units, 1.0))
	pixel = minf(pixel, area.size.y / float(GLYPH_HEIGHT))
	if pixel < 4.5 and words.size() > 1:
		var best_split := 1
		var best_units := 1e9
		for split in range(1, words.size()):
			var first_text := _tutorial_join_words(words, 0, split)
			var second_text := _tutorial_join_words(words, split, words.size())
			var split_units := maxf(_pixel_text_size(first_text, 1.0).x, _pixel_text_size(second_text, 1.0).x)
			if split_units < best_units:
				best_units = split_units
				best_split = split
		var first_line := _tutorial_join_words(words, 0, best_split)
		var second_line := _tutorial_join_words(words, best_split, words.size())
		var gap_units := 2.0
		pixel = minf(cap, area.size.x * 0.94 / maxf(best_units, 1.0))
		pixel = minf(pixel, area.size.y / (float(GLYPH_HEIGHT) * 2.0 + gap_units))
		var line_h := float(GLYPH_HEIGHT) * pixel
		var gap_h := gap_units * pixel
		var total_h := line_h * 2.0 + gap_h
		var block_top := area.position.y + (area.size.y - total_h) * 0.5
		_draw_pixel_text_at_centre(first_line, area.get_center().x, block_top, pixel, colour)
		_draw_pixel_text_at_centre(second_line, area.get_center().x, block_top + line_h + gap_h, pixel, colour)
		return
	var text_top := area.position.y + (area.size.y - float(GLYPH_HEIGHT) * pixel) * 0.5
	_draw_pixel_text_at_centre(text, area.get_center().x, text_top, pixel, colour)

## The optional checkbox under the copy: ticking it mutes this tutorial once closed. The whole
## row answers to the finger, not just the square.
func _draw_tutorial_checkbox(layout: Dictionary) -> void:
	var check_rect: Rect2 = layout["check"]
	var box: Rect2 = layout["check_box"]
	var gap: float = layout["check_gap"]
	var pixel: float = layout["check_pixel"]
	var radius := box.size.x * 0.2
	_draw_road_surface(box, radius, maxf(2.0, box.size.x * 0.07), Color("#0a1621", 0.95), Color("#ffffff", 0.45))
	if tutorial_opt_out:
		var tick := PackedVector2Array([
			box.position + Vector2(box.size.x * 0.20, box.size.y * 0.52),
			box.position + Vector2(box.size.x * 0.42, box.size.y * 0.74),
			box.position + Vector2(box.size.x * 0.82, box.size.y * 0.26),
		])
		draw_polyline(tick, WIN_PAR_INK, maxf(3.0, box.size.x * 0.14), true)
	var text_colour := Color("#ffffff") if tutorial_opt_out else Color("#c9d6e3")
	var text_left := check_rect.position.x + box.size.x + gap
	var text_top := check_rect.get_center().y - float(GLYPH_HEIGHT) * pixel * 0.5
	_draw_pixel_text(TUTORIAL_OPT_OUT_LABEL, text_left, text_top, pixel, text_colour)

func _draw_tutorial_dots(panel: Rect2, count: int, current: int, baseline: float) -> void:
	if count <= 1:
		return
	var radius := maxf(4.0, panel.size.x * 0.009)
	var gap := radius * 4.2
	var left := panel.get_center().x - gap * float(count - 1) * 0.5
	for index in range(count):
		var centre := Vector2(left + float(index) * gap, baseline)
		if index == current:
			draw_circle(centre, radius * 1.25, ACCENT)
		else:
			draw_circle(centre, radius * 0.9, Color("#ffffff", 0.28))

func _draw_tutorial_lines(area: Rect2, lines: Array) -> void:
	if lines.is_empty() or area.size.y <= 0.0:
		return
	var longest := 1.0
	for line in lines:
		longest = maxf(longest, _pixel_text_size(str(line), 1.0).x)
	var gap_units := 3.4
	var total_units := float(GLYPH_HEIGHT) * float(lines.size()) + gap_units * float(lines.size() - 1)
	var line_pixel := minf(3.1, minf(area.size.x * 0.96 / longest, area.size.y / total_units))
	line_pixel = maxf(line_pixel, 1.5)
	var line_h := float(GLYPH_HEIGHT) * line_pixel
	var line_gap := gap_units * line_pixel
	var block_h := line_h * float(lines.size()) + line_gap * float(lines.size() - 1)
	var top := area.position.y + (area.size.y - block_h) * 0.5
	for index in range(lines.size()):
		_draw_pixel_text_at_centre(
			str(lines[index]),
			area.get_center().x,
			top + float(index) * (line_h + line_gap),
			line_pixel,
			Color("#e8eef5")
		)

## The illustrated guide on each tutorial page: a welcome road, level cards with their
## difficulty lights, a board showing how a car slides, the escaping red Civic, the swipe
## between level pages, and the star button that flips a level card over to its stars.
func _draw_tutorial_visual(area: Rect2, kind: String) -> void:
	_draw_road_surface(area, area.size.y * 0.09, maxf(2.0, area.size.x * 0.007), Color("#08131d", 0.86), Color(_play_kerb(), 0.38))
	match kind:
		"welcome":
			_draw_tutorial_welcome_visual(area)
		"select":
			_draw_tutorial_select_visual(area)
		"classic":
			_draw_tutorial_classic_visual(area)
		"taxi":
			_draw_tutorial_taxi_visual(area)
		"dual":
			_draw_tutorial_dual_visual(area)
		"swipe":
			_draw_tutorial_swipe_visual(area)
		"star_button":
			_draw_tutorial_star_button_visual(area)
		"creator":
			_draw_tutorial_creator_visual(area)
		_:
			_draw_tutorial_drag_visual(area)

## A level card for the tutorial's guides: its number over a traffic light, or its stars once
## the card has been flipped over.
func _draw_tutorial_level_card(rect: Rect2, number: String, band: String, stars := -1, fade := 1.0) -> void:
	var radius := rect.size.x * 0.2
	var edge := maxf(2.0, rect.size.x * 0.045)
	_draw_road_surface(rect, radius, edge, _faded(CITY_STOP_FACE, fade), _faded(CITY_STOP_RIM, fade))
	if stars >= 0:
		_draw_tutorial_star_row(rect, stars, fade)
		return
	var pixel := _pixel_fit(number, rect.size.x * 0.085, rect.size.x * 0.8)
	_draw_pixel_text_at_centre(number, rect.get_center().x, rect.position.y + rect.size.x * 0.08, pixel, _faded(Color("#ffffff"), fade))
	_draw_tutorial_difficulty_light(rect, band, fade)

func _draw_tutorial_difficulty_light(rect: Rect2, band: String, fade := 1.0) -> void:
	var card_size := rect.size.x
	var width := card_size * 0.70
	var height := card_size * 0.24
	var body := Rect2(Vector2(rect.get_center().x - width * 0.5, rect.position.y + card_size * 0.655), Vector2(width, height))
	draw_colored_polygon(_rounded_rect_points(body, height * 0.42), _faded(CITY_INK, fade))
	draw_polyline(_rounded_rect_points(body.grow(-maxf(1.0, height * 0.06)), maxf(1.0, height * 0.36)), _faded(Color(CITY_STOP_RIM, 0.5), fade), maxf(1.0, height * 0.1), true)
	var lamps := [
		["easy", Color("#38b764")],
		["medium", Color("#f6c453")],
		["hard", Color("#e2544a")],
	]
	var radius := height * 0.29
	for lamp in range(3):
		var lit: bool = str(lamps[lamp][0]) == band
		var shade: Color = lamps[lamp][1]
		var centre := Vector2(body.position.x + width * (0.22 + 0.28 * float(lamp)), body.get_center().y)
		draw_circle(centre, radius, _faded(Color(shade, 0.95 if lit else 0.16), fade))

func _draw_tutorial_star_row(rect: Rect2, stars: int, fade := 1.0) -> void:
	var star_size := rect.size.x * 0.22
	var gap := rect.size.x * 0.045
	var total := star_size * 3.0 + gap * 2.0
	var left := rect.get_center().x - total * 0.5
	var top := rect.get_center().y - star_size * 0.5
	for index in range(3):
		var spot := Rect2(Vector2(left + float(index) * (star_size + gap), top), Vector2.ONE * star_size)
		var colour := STAR if index < stars else Color("#ffffff", 0.16)
		_draw_pixel_icon(STAR_ICON, spot, _faded(colour, fade), 0.94)

## Three level cards with the green, amber and red difficulty lights.
func _draw_tutorial_select_visual(area: Rect2) -> void:
	var card_size := clampf(minf(area.size.x * 0.19, area.size.y * 0.52), 58.0, 112.0)
	var gap := card_size * 0.26
	var total := card_size * 3.0 + gap * 2.0
	var left := area.get_center().x - total * 0.5
	var row_h := card_size * 1.62
	var cards_top := area.position.y + (area.size.y - row_h) * 0.5
	var entries := [
		["1", "easy", "EASY"],
		["2", "medium", "MEDIUM"],
		["3", "hard", "HARD"],
	]
	var label_pixel := minf(card_size * 0.075, card_size * 1.35 * 0.96 / _pixel_text_size("MEDIUM", 1.0).x)
	for index in range(3):
		var card_rect := Rect2(Vector2(left + float(index) * (card_size + gap), cards_top), Vector2.ONE * card_size)
		_draw_tutorial_level_card(card_rect, str(entries[index][0]), str(entries[index][1]))
		_draw_pixel_text_at_centre(str(entries[index][2]), card_rect.get_center().x, card_rect.end.y + card_size * 0.1, label_pixel, Color("#c9d6e3"))

## A welcome road for the world, with a little traffic lined up along it.
func _draw_tutorial_welcome_visual(area: Rect2) -> void:
	var road_w := minf(area.size.x * 0.78, 420.0)
	var road_h := clampf(area.size.y * 0.30, 52.0, 96.0)
	var road := Rect2(area.get_center() - Vector2(road_w, road_h) * 0.5, Vector2(road_w, road_h))
	var kerb := maxf(3.0, road_h * 0.08)
	draw_rect(road.grow(kerb), _play_kerb())
	draw_rect(road, _play_road())
	var lane_h := maxf(2.0, road_h * 0.045)
	for dash in range(6):
		var dash_w := road_w / 14.0
		var dash_left := road.position.x + road_w * (0.08 + 0.15 * float(dash))
		draw_rect(Rect2(Vector2(dash_left, road.position.y + road_h * 0.5 - lane_h * 0.5), Vector2(dash_w, lane_h)), _faded(_play_line(), 0.7))
	var margin := road_w * 0.06
	var car_gap := road_w * 0.035
	var span_units := 2.0 + 2.0 + 2.8
	var cell := minf(road_h * 0.62, (road_w - margin * 2.0 - car_gap * 2.0) / span_units)
	var car_y := road.get_center().y - cell * 0.5
	var cursor := road.get_center().x - (cell * span_units + car_gap * 2.0) * 0.5
	var red_rect := Rect2(Vector2(cursor, car_y), Vector2(cell * 2.0, cell))
	_draw_tutorial_car("civic_red_h", red_rect)
	cursor += cell * 2.0 + car_gap
	var middle_rect := Rect2(Vector2(cursor, car_y), Vector2(cell * 2.0, cell))
	var welcome_world := clampi(tutorial_world if tutorial_world >= 0 else world_index, 0, maxi(0, worlds.size() - 1))
	var welcome_rule := str(worlds[welcome_world].get("rule", "classic")) if welcome_world < worlds.size() else "classic"
	var middle_key := "suv_green_h"
	if welcome_rule == "taxi":
		middle_key = "taxi_yellow_h"
	elif welcome_rule == "dual":
		middle_key = "civic_blue_h"
	_draw_tutorial_car(middle_key, middle_rect)
	cursor += cell * 2.0 + car_gap
	var bus_rect := Rect2(Vector2(cursor, car_y), Vector2(cell * 2.8, cell))
	_draw_tutorial_car("bus_white_h", bus_rect)

## Level cards either side of the middle one, with arrows showing the street swiped left or right.
func _draw_tutorial_swipe_visual(area: Rect2) -> void:
	var card_size := clampf(minf(area.size.x * 0.17, area.size.y * 0.48), 52.0, 102.0)
	var gap := card_size * 0.24
	var total := card_size * 3.0 + gap * 2.0
	var left := area.get_center().x - total * 0.5
	var top := area.get_center().y - card_size * 0.5
	var numbers := ["6", "7", "8"]
	var bands := ["easy", "medium", "hard"]
	for index in range(3):
		var card_rect := Rect2(Vector2(left + float(index) * (card_size + gap), top), Vector2.ONE * card_size)
		var fade := 1.0 if index == 1 else 0.45
		_draw_tutorial_level_card(card_rect, str(numbers[index]), str(bands[index]), -1, fade)
	var arrow_width := maxf(3.0, card_size * 0.075)
	var arrow_y := top + card_size * 0.5
	_draw_tutorial_arrow(Vector2(left - card_size * 0.18, arrow_y), Vector2(left - card_size * 0.72, arrow_y), Color.WHITE, arrow_width)
	_draw_tutorial_arrow(Vector2(left + total + card_size * 0.18, arrow_y), Vector2(left + total + card_size * 0.72, arrow_y), Color.WHITE, arrow_width)

## The star button beside level cards showing their stars.
func _draw_tutorial_star_button_visual(area: Rect2) -> void:
	var button_size := clampf(area.size.y * 0.34, 42.0, 72.0)
	var button := Rect2(Vector2(area.position.x + area.size.x * 0.11, area.get_center().y - button_size * 0.5), Vector2.ONE * button_size)
	_draw_road_button(button)
	_draw_pixel_icon(STAR_ICON, button, _level_star_colour(), 0.62)
	var card_size := clampf(minf(area.size.x * 0.13, area.size.y * 0.44), 46.0, 90.0)
	var gap := card_size * 0.22
	var total := card_size * 3.0 + gap * 2.0
	var right := area.end.x - area.size.x * 0.08
	var left := right - total
	var top := area.get_center().y - card_size * 0.5
	var stars := [3, 2, 1]
	for index in range(3):
		var card_rect := Rect2(Vector2(left + float(index) * (card_size + gap), top), Vector2.ONE * card_size)
		_draw_tutorial_level_card(card_rect, "", "", int(stars[index]))
	var arrow_width := maxf(3.0, button_size * 0.075)
	var arrow_y := area.get_center().y
	_draw_tutorial_arrow(Vector2(button.end.x + button_size * 0.16, arrow_y), Vector2(left - card_size * 0.2, arrow_y), Color("#f6c453"), arrow_width)

func _tutorial_board_metrics(area: Rect2, columns: int, rows: int, reserve := Vector2.ZERO) -> Dictionary:
	var cell := minf((area.size.x - reserve.x - 24.0) / float(columns), (area.size.y - reserve.y - 24.0) / float(rows))
	cell = floorf(clampf(cell, 16.0, 50.0))
	var board_size := Vector2(cell * float(columns), cell * float(rows))
	var centre := area.get_center() - reserve * 0.5
	var origin := (centre - board_size * 0.5).round()
	return {"cell": cell, "rect": Rect2(origin, board_size)}

func _draw_tutorial_board(board_rect: Rect2, columns: int, rows: int, cell: float, red_row := -1, blue_col := -1) -> void:
	var border := maxf(2.0, cell * 0.07)
	draw_rect(board_rect.grow(border), Color(_play_kerb(), 0.95))
	draw_rect(board_rect, _play_road().darkened(0.35))
	for row in range(rows):
		for col in range(columns):
			var cell_rect := Rect2(board_rect.position + Vector2(float(col), float(row)) * cell, Vector2.ONE * cell)
			var fill := _play_road().darkened(0.18)
			if col == blue_col:
				fill = _play_lane_colour("blue")
			if row == red_row:
				fill = _play_lane_colour("red")
			var face := cell_rect.grow(-1.0)
			draw_rect(face, fill)
			draw_rect(face, Color(_play_line(), 0.2), false, 1.0)

func _tutorial_car_rect(board_rect: Rect2, cell: float, row: int, col: int, length: int, horizontal: bool) -> Rect2:
	var span := Vector2(float(length), 1.0) if horizontal else Vector2(1.0, float(length))
	return Rect2(board_rect.position + Vector2(float(col), float(row)) * cell, span * cell)

func _draw_tutorial_car(texture_key: String, cell_rect: Rect2) -> void:
	var pad := maxf(2.0, minf(cell_rect.size.x, cell_rect.size.y) * 0.045)
	var face := cell_rect.grow(-pad)
	var texture: Texture2D = vehicle_textures.get(texture_key)
	if texture != null:
		draw_texture_rect(texture, face, false)
	else:
		draw_rect(face, Color("#e8798c") if texture_key.begins_with("civic_red") else Color("#8fb7d6"))
	if texture_key.begins_with("civic_"):
		draw_rect(face.grow(-1.0), Color("#ffffff", 0.5), false, 2.0)

func _draw_tutorial_arrow(from: Vector2, to: Vector2, colour: Color, width := 3.5) -> void:
	if from.distance_squared_to(to) < 4.0:
		return
	var direction := (to - from).normalized()
	var side := Vector2(-direction.y, direction.x)
	var head := maxf(width * 3.0, 10.0)
	var shaft_end := to - direction * head
	draw_line(from, shaft_end, colour, width, true)
	draw_colored_polygon(PackedVector2Array([to, shaft_end + side * head * 0.72, shaft_end - side * head * 0.72]), colour)

func _draw_tutorial_finish_strip(strip: Rect2, columns: int, rows: int) -> void:
	var tile := Vector2(strip.size.x / float(columns), strip.size.y / float(rows))
	for row in range(rows):
		for col in range(columns):
			var colour := FINISH_LIGHT if (row + col) % 2 == 0 else FINISH_DARK
			draw_rect(Rect2(strip.position + Vector2(float(col) * tile.x, float(row) * tile.y), tile), colour)

## The two boards of the level tutorial share their layout: the red Civic is held up by a
## vertical car in front of it on the first screen, and on the second that car has driven up
## out of the row to clear the red Civic's way to the exit.
func _draw_tutorial_play_board(area: Rect2, cleared: bool) -> Dictionary:
	var metrics := _tutorial_board_metrics(area, 5, 4, Vector2(120.0, 0.0))
	var cell: float = metrics["cell"]
	var board_rect: Rect2 = metrics["rect"]
	_draw_tutorial_board(board_rect, 5, 4, cell, 2)
	_draw_tutorial_car("suv_green_h", _tutorial_car_rect(board_rect, cell, 3, 0, 2, true))
	_draw_tutorial_car("suv_brown_v", _tutorial_car_rect(board_rect, cell, 0, 4, 2, false))
	var red_rect := _tutorial_car_rect(board_rect, cell, 2, 0, 2, true)
	_draw_tutorial_car("civic_red_h", red_rect)
	var blocker_row := 0 if cleared else 1
	var blocker_rect := _tutorial_car_rect(board_rect, cell, blocker_row, 2, 2, false)
	_draw_tutorial_car("suv_magenta_v", blocker_rect)
	return {"cell": cell, "rect": board_rect, "red": red_rect, "blocker": blocker_rect}

func _draw_tutorial_drag_visual(area: Rect2) -> void:
	var layout := _draw_tutorial_play_board(area, false)
	var cell: float = layout["cell"]
	var board_rect: Rect2 = layout["rect"]
	var blocker: Rect2 = layout["blocker"]
	var arrow_width := maxf(3.0, cell * 0.075)
	var hint := Color("#ffffff", 0.9)
	var axis_x := blocker.get_center().x
	_draw_tutorial_arrow(Vector2(axis_x, blocker.position.y - cell * 0.12), Vector2(axis_x, board_rect.position.y + cell * 0.18), hint, arrow_width)
	_draw_tutorial_arrow(Vector2(axis_x, blocker.end.y + cell * 0.12), Vector2(axis_x, board_rect.end.y - cell * 0.18), hint, arrow_width)

func _draw_tutorial_classic_visual(area: Rect2) -> void:
	var layout := _draw_tutorial_play_board(area, true)
	var cell: float = layout["cell"]
	var board_rect: Rect2 = layout["rect"]
	var red_rect: Rect2 = layout["red"]
	var strip := Rect2(board_rect.end.x + cell * 0.28, board_rect.position.y + 2.0 * cell, cell * 0.4, cell)
	_draw_tutorial_finish_strip(strip, 2, 4)
	var lane_y := board_rect.position.y + 2.5 * cell
	_draw_tutorial_arrow(
		Vector2(red_rect.end.x + cell * 0.12, lane_y),
		Vector2(board_rect.end.x + cell * 1.25, lane_y),
		Color("#ffffff", 0.9),
		maxf(3.0, cell * 0.075)
	)

## The level creator's single page: a board with the goal car and a car beside it that can be
## dragged on or off the board.
func _draw_tutorial_creator_visual(area: Rect2) -> void:
	var metrics := _tutorial_board_metrics(area, 5, 4, Vector2(120.0, 0.0))
	var cell: float = metrics["cell"]
	var board_rect: Rect2 = metrics["rect"]
	_draw_tutorial_board(board_rect, 5, 4, cell, 2)
	_draw_tutorial_car("suv_green_h", _tutorial_car_rect(board_rect, cell, 0, 1, 2, true))
	_draw_tutorial_car("civic_red_h", _tutorial_car_rect(board_rect, cell, 2, 0, 2, true))
	var loose_rect := Rect2(
		Vector2(board_rect.end.x + cell * 1.2, board_rect.position.y + 2.0 * cell),
		Vector2(cell * 2.0, cell)
	)
	_draw_tutorial_car("suv_white_h", loose_rect)
	var lane_y := board_rect.position.y + 2.5 * cell
	var arrow_width := maxf(3.0, cell * 0.075)
	_draw_tutorial_arrow(Vector2(loose_rect.position.x - cell * 0.1, lane_y), Vector2(board_rect.end.x + cell * 0.15, lane_y), Color("#ffffff", 0.9), arrow_width)
	_draw_tutorial_arrow(Vector2(loose_rect.end.x + cell * 0.1, lane_y), Vector2(area.end.x - cell * 0.2, lane_y), Color("#ffffff", 0.9), arrow_width)

## The taxi world's rule page: a yellow taxi with arrows either side of its lane.
func _draw_tutorial_taxi_visual(area: Rect2) -> void:
	var metrics := _tutorial_board_metrics(area, 5, 4, Vector2(60.0, 0.0))
	var cell: float = metrics["cell"]
	var board_rect: Rect2 = metrics["rect"]
	_draw_tutorial_board(board_rect, 5, 4, cell)
	_draw_tutorial_car("suv_green_h", _tutorial_car_rect(board_rect, cell, 0, 0, 2, true))
	_draw_tutorial_car("suv_magenta_v", _tutorial_car_rect(board_rect, cell, 0, 4, 2, false))
	_draw_tutorial_car("bus_white_h", _tutorial_car_rect(board_rect, cell, 3, 1, 3, true))
	var taxi_rect := _tutorial_car_rect(board_rect, cell, 2, 1, 2, true)
	_draw_tutorial_car("taxi_yellow_h", taxi_rect)
	var lane_y := board_rect.position.y + 2.5 * cell
	var arrow_width := maxf(3.0, cell * 0.075)
	_draw_tutorial_arrow(Vector2(taxi_rect.position.x - cell * 0.1, lane_y), Vector2(board_rect.position.x + cell * 0.18, lane_y), STAR, arrow_width)
	_draw_tutorial_arrow(Vector2(taxi_rect.end.x + cell * 0.1, lane_y), Vector2(board_rect.end.x - cell * 0.18, lane_y), STAR, arrow_width)

## The dual world's rule page: both goal cars and their separate exits.
func _draw_tutorial_dual_visual(area: Rect2) -> void:
	var metrics := _tutorial_board_metrics(area, 5, 5, Vector2(56.0, 56.0))
	var cell: float = metrics["cell"]
	var board_rect: Rect2 = metrics["rect"]
	_draw_tutorial_board(board_rect, 5, 5, cell, 2, 3)
	_draw_tutorial_car("suv_green_h", _tutorial_car_rect(board_rect, cell, 0, 0, 2, true))
	_draw_tutorial_car("suv_white_h", _tutorial_car_rect(board_rect, cell, 4, 1, 2, true))
	var red_rect := _tutorial_car_rect(board_rect, cell, 2, 0, 2, true)
	_draw_tutorial_car("civic_red_h", red_rect)
	var blue_rect := _tutorial_car_rect(board_rect, cell, 0, 3, 2, false)
	_draw_tutorial_car("civic_blue_v", blue_rect)
	var arrow_width := maxf(3.0, cell * 0.08)
	var red_y := board_rect.position.y + 2.5 * cell
	_draw_tutorial_arrow(Vector2(red_rect.end.x + cell * 0.12, red_y), Vector2(board_rect.end.x + cell * 0.9, red_y), Color("#ff8a80"), arrow_width)
	var blue_x := board_rect.position.x + 3.5 * cell
	_draw_tutorial_arrow(Vector2(blue_x, blue_rect.end.y + cell * 0.12), Vector2(blue_x, board_rect.end.y + cell * 0.9), Color("#8fc7ff"), arrow_width)

## The level select is a street that runs across the world's pages: each page is a full
## screen of the city, swiped between exactly like the world select, with dots at the foot
## of the screen marking the page on show.
## A dark shade across the head of the level select, so the world's name and the stars beside
## it read in white rather than blending into the buildings showing through there. It fades
## out before the first row of stops.
func _draw_level_shade(viewport: Vector2) -> void:
	var shade := _level_shade_texture()
	if shade == null:
		return
	draw_texture_rect_region(shade, Rect2(0.0, 0.0, viewport.x, viewport.y * 0.24), Rect2(0, 0, 1, WORLD_SHADE_STEPS))

## The level header's shade ramp: `WORLD_SHADE_STEPS` rows, darkest along the very top so the
## world's name stands out even over a row of bright facades, fading to nothing at the foot.
func _level_shade_texture() -> ImageTexture:
	if level_shade != null:
		return level_shade
	var image := Image.create_empty(1, WORLD_SHADE_STEPS, false, Image.FORMAT_RGBA8)
	var ink := Color("#08111b")
	for step in range(WORLD_SHADE_STEPS):
		var down := 1.0 - float(step) / float(WORLD_SHADE_STEPS)
		image.set_pixel(0, step, Color(ink, 0.82 * down * down))
	level_shade = ImageTexture.create_from_image(image)
	return level_shade

func _draw_level_select(viewport: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport), BACKGROUND)
	var last := float(maxi(0, page_count() - 1))
	var scroll := clampf(level_scroll, 0.0, last)
	var on_screen: Array = []
	for page in range(page_count()):
		var shift := (float(page) - scroll) * viewport.x
		if absf(shift) >= viewport.x:
			continue
		on_screen.append({"page": page, "shift": shift})
		draw_texture_rect(_city_page_texture(viewport, page), Rect2(Vector2(shift, 0.0), viewport), false)
	# the car rides the street, never baked into it, and the fronts, trees and furniture stand
	# over the road and over the car, so a house or lantern near the road covers part of it
	for entry: Dictionary in on_screen:
		var shift := float(entry["shift"])
		if int(entry["page"]) != level_page:
			continue
		draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)
		_draw_street_car(viewport, shift)
	for entry: Dictionary in on_screen:
		var shift := float(entry["shift"])
		draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)
		# the page's own shift is already in the transform, so the layer is drawn at the origin
		draw_texture_rect(_city_page_front_texture(viewport, int(entry["page"])), Rect2(Vector2.ZERO, viewport), false)
	# the stops are the last thing on the street, above the scenery the street is dressed in
	for entry: Dictionary in on_screen:
		var shift := float(entry["shift"])
		draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)
		_draw_level_stops(int(entry["page"]), shift)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_level_shade(viewport)
	_draw_level_header(viewport)
	if page_count() > 1:
		_draw_level_dots(viewport)
	_draw_level_star_button(viewport)
	_draw_settings_button(viewport)
	# while the pages sit still, their neighbours are baked a frame at a time, so a swipe
	# never has to wait for a city to be built mid-gesture
	if level_settle_tween == null and not pointer_active:
		_prefetch_pages.call_deferred()

## Bakes the next page that has none yet, nearest the page on show first.
func _prefetch_pages() -> void:
	if screen != "levels":
		return
	var viewport := get_viewport_rect().size
	var world_id := str(world().get("id", ""))
	for offset in [1, -1, 2, -2, 3, -3, 4, -4]:
		var page: int = level_page + int(offset)
		if page < 0 or page >= page_count():
			continue
		if page_textures.has("%s/%d" % [world_id, page]) and page_front_textures.has("%s/%d" % [world_id, page]):
			continue
		_city_page_texture(viewport, page)
		_city_page_front_texture(viewport, page)
		queue_redraw()
		return

## Where the car stands: that far along the road, or - while it is still coming in from off
## the page - back along the first stretch, past the edge the road runs in at.
func _street_car_point(viewport: Vector2, progress: float) -> Vector2:
	var points := level_road_points(viewport)
	var lengths := _path_lengths(points)
	if progress >= 0.0 or points.size() < 2:
		return _path_point_at(points, lengths, maxf(0.0, progress))
	var run := points[1] - points[0]
	if run.length_squared() <= 0.0:
		return points[0]
	return points[0] + run.normalized() * (progress * lengths[lengths.size() - 1])

## The red Civic on the street of the page it belongs to. The side-on sprite is mirrored for
## a car going left rather than turned over, which would put its wheels in the air; down a
## column the plan-view sprite is used, which is the same car seen from above and turns whole.
## The transform it borrows to draw itself is given back afterwards.
func _draw_street_car(viewport: Vector2, shift: float) -> void:
	if not _street_car_open():
		return
	var at := _street_car_point(viewport, street_car)
	var ahead := _street_car_point(viewport, street_car + 0.02)
	var heading := ahead - at
	if heading.length_squared() < 0.01:
		heading = Vector2.RIGHT
	var sideways := absf(heading.x) >= absf(heading.y)
	var texture: Texture2D = vehicle_textures.get("civic_red_h" if sideways else "civic_red_v")
	if texture == null:
		return
	var car_size := Vector2(texture.get_size()) * STREET_CAR_SCALE
	var angle := 0.0
	var flip := 1.0
	if sideways:
		flip = -1.0 if heading.x < 0.0 else 1.0
	elif heading.y < 0.0:
		angle = PI
	draw_set_transform(Vector2(shift, 0.0) + at, angle, Vector2(flip, 1.0))
	draw_texture_rect(texture, Rect2(-car_size * 0.5, car_size), false)
	draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)

## A page of the street - ground, fronts, furniture and road - baked once into one image and
## kept, so a page turn costs a couple of texture draws instead of drawing a whole city
## every frame. It is baked at the pack's own pixel scale and drawn at CITY_ART_SCALE, so it
## looks exactly as it would drawn tile by tile.
func _city_page_texture(viewport: Vector2, page: int) -> ImageTexture:
	var source_size := Vector2i(int(ceilf(viewport.x / float(CITY_ART_SCALE))), int(ceilf(viewport.y / float(CITY_ART_SCALE))))
	if page_size != source_size:
		page_textures.clear()
		page_front_textures.clear()
		page_size = source_size
	var key := "%s/%d" % [str(world().get("id", "")), page]
	var cached: ImageTexture = page_textures.get(key)
	if cached != null:
		return cached
	var image := Image.create_empty(source_size.x, source_size.y, false, Image.FORMAT_RGBA8)
	_city_paint_page(image, source_size, page)
	var texture := ImageTexture.create_from_image(image)
	page_textures[key] = texture
	return texture

## The fronts, trees and street furniture of a page, baked on their own: drawn over the
## street and over the red Civic on it, so a lantern or a house close to the road covers part
## of the road rather than being cut off by it.
func _city_page_front_texture(viewport: Vector2, page: int) -> ImageTexture:
	var source_size := Vector2i(int(ceilf(viewport.x / float(CITY_ART_SCALE))), int(ceilf(viewport.y / float(CITY_ART_SCALE))))
	if page_size != source_size:
		page_textures.clear()
		page_front_textures.clear()
		page_size = source_size
	var key := "%s/%d" % [str(world().get("id", "")), page]
	var cached: ImageTexture = page_front_textures.get(key)
	if cached != null:
		return cached
	var image := Image.create_empty(source_size.x, source_size.y, false, Image.FORMAT_RGBA8)
	_city_paint_page_front(image, source_size, page)
	var texture := ImageTexture.create_from_image(image)
	page_front_textures[key] = texture
	return texture

## Everything on a page that stands behind the car: the ground and the street itself. The
## fronts, trees and street furniture that stand over the road are baked into an image of
## their own (`_city_paint_page_front`), drawn over the car afterwards.
func _city_paint_page(image: Image, image_size: Vector2i, page: int) -> void:
	var atlas := _city_atlas_image()
	var columns := int(ceilf(float(image_size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(image_size.y) / float(CITY_TILE_SOURCE)))
	var runs: Array = _city_roads(page, columns, rows)
	var road := _city_road_cells(runs)
	_city_paint_ground(image, atlas, road, columns, rows)
	_city_paint_street(image, atlas, page, road, columns, runs)

## The fronts, trees and street furniture of a page, with nothing on the image but those
## sprites: drawn over the street and over the car on it, so a house or lantern near the road
## covers part of the road rather than being cut off by it, and the houses stand in front of
## the cars.
func _city_paint_page_front(image: Image, image_size: Vector2i, page: int) -> void:
	var atlas := _city_atlas_image()
	var columns := int(ceilf(float(image_size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(image_size.y) / float(CITY_TILE_SOURCE)))
	var runs: Array = _city_roads(page, columns, rows)
	var road := _city_road_cells(runs)
	_city_paint_scenery(image, atlas, page, road, columns, runs)

## The world select's own scenery: the grid of streets rather than the level select's
## winding S, so the world on show reads as a city block seen from above with its own
## buildings and meadow between the roads. The street is baked behind the traffic, the
## scenery standing over it in front (`_city_paint_grid_front`).
func _city_paint_grid_page(image: Image, image_size: Vector2i) -> void:
	var atlas := _city_atlas_image()
	var runs := _world_street_runs(image_size)
	var road := _city_road_cells(runs)
	var columns := int(ceilf(float(image_size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(image_size.y) / float(CITY_TILE_SOURCE)))
	_city_paint_ground(image, atlas, road, columns, rows)
	_city_paint_street(image, atlas, 0, road, columns, runs)

func _city_paint_grid_front(image: Image, image_size: Vector2i) -> void:
	var atlas := _city_atlas_image()
	var runs := _world_street_runs(image_size)
	var road := _city_road_cells(runs)
	var columns := int(ceilf(float(image_size.x) / float(CITY_TILE_SOURCE)))
	_city_paint_scenery(image, atlas, 0, road, columns, runs)

## The ground under everything: meadow for the village, and for the city the pavement, kerbed
## wherever it borders the road, with meadow beyond the theme's verge.
func _city_paint_ground(image: Image, atlas: Image, road: Dictionary, columns: int, rows: int) -> void:
	var village := _city_theme() == "village"
	var verge := _city_verge()
	var reach := _city_reach(road, verge, columns, rows) if verge > 0 and not village else {}
	for row in range(rows):
		for col in range(columns):
			var spot := Vector2i(col, row)
			if road.has(spot):
				continue
			if village or (verge > 0 and not reach.has(spot)):
				_city_blit(image, atlas, CITY_FIELD, spot)
				continue
			var key := "plain"
			var top := road.has(spot + Vector2i(0, -1))
			var bottom := road.has(spot + Vector2i(0, 1))
			var left := road.has(spot + Vector2i(-1, 0))
			var right := road.has(spot + Vector2i(1, 0))
			if top and left:
				key = "tl"
			elif top and right:
				key = "tr"
			elif bottom and left:
				key = "bl"
			elif bottom and right:
				key = "br"
			elif top:
				key = "t"
			elif bottom:
				key = "b"
			elif left:
				key = "l"
			elif right:
				key = "r"
			_city_blit(image, atlas, CITY_PAVE[key], spot)

## Everything that stands in front of the street, painted in one pass: the fronts, the trees
## and the street furniture together, each with the height its feet stand at. They are sorted
## by that height, the nearest the top of the page first, so where two sprites share the same
## ground the one from below covers the one above it - a row behind shows over the roofline of
## the one in front, a tree covers the building behind it and a lantern covers what stands
## further back than it does.
func _city_paint_scenery(image: Image, atlas: Image, page: int, road: Dictionary, columns: int, runs: Array = []) -> void:
	var layout := _city_building_layout(page, road, columns, runs, image.get_size())
	var sprites: Array = []
	for spot: Dictionary in layout["placed"]:
		sprites.append({"sprite": CITY_SPRITES[str(spot["name"])], "base": spot["base"], "scale": 1.0, "prop": false})
	for spot: Vector2i in layout["trees"]:
		var tree_name := "tree_a" if (spot.x + spot.y) % 2 == 0 else "tree_b"
		sprites.append({"sprite": CITY_TREES[tree_name], "base": spot, "scale": CITY_TREE_SCALE, "prop": true})
	for item: Dictionary in _city_furniture_layout(page, road, columns):
		sprites.append({"sprite": item["sprite"], "base": item["spot"], "scale": float(item["scale"]), "prop": true})
	sprites.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var first: Vector2i = a["base"]
		var second: Vector2i = b["base"]
		if first.y != second.y:
			return first.y < second.y
		if bool(a["prop"]) != bool(b["prop"]):
			return not bool(a["prop"])
		return first.x < second.x)
	for entry: Dictionary in sprites:
		if bool(entry["prop"]):
			_city_blit_prop(image, atlas, entry["sprite"], entry["base"], float(entry["scale"]))
		else:
			_city_blit_sprite(image, atlas, entry["sprite"], entry["base"])

## The street itself: the village lane, or the city's asphalt with its lane paint.
func _city_paint_street(image: Image, atlas: Image, page: int, road: Dictionary, columns: int, runs: Array = []) -> void:
	if _city_theme() == "village":
		_city_paint_lane(image, atlas, road, columns)
		return
	for cell: Vector2i in road.keys():
		image.fill_rect(Rect2i(cell * CITY_TILE_SOURCE, Vector2i.ONE * CITY_TILE_SOURCE), CITY_ROAD_FILL)
	if not _city_road_painted():
		# a single lane: bare asphalt, no markings to divide it
		return
	var turned := _city_dash_turned_image(atlas)
	var roads: Array = runs if not runs.is_empty() else _city_roads(page)
	for run: Rect2i in roads:
		if run.size.x >= run.size.y:
			for row in range(run.position.y + 1, run.end.y - 1):
				for col in range(run.position.x, run.end.x):
					if int(road[Vector2i(col, row)]) == 3:
						continue
					_city_blit(image, atlas, CITY_ROAD_DASH_H, Vector2i(col, row))
			continue
		for row in range(run.position.y, run.end.y):
			for col in range(run.position.x + 1, run.end.x - 1):
				if int(road[Vector2i(col, row)]) == 3:
					continue
				_city_blit_rect(image, turned, Rect2i(Vector2i.ZERO, Vector2i.ONE * CITY_TILE_SOURCE), Vector2i(col, row) * CITY_TILE_SOURCE)

## The village lane: plain dirt with a grass edge wherever it is open to the field, so the
## road melts into the meadow around it. The lane runs off the page at either side, so its
## edges never close there and it joins the next page without a gap.
func _city_paint_lane(image: Image, atlas: Image, road: Dictionary, columns: int) -> void:
	for cell: Vector2i in road.keys():
		image.fill_rect(Rect2i(cell * CITY_TILE_SOURCE, Vector2i.ONE * CITY_TILE_SOURCE), CITY_VILLAGE_ROAD_FILL)
	for cell: Vector2i in road.keys():
		var open_top := not road.has(cell + Vector2i(0, -1))
		var open_bottom := not road.has(cell + Vector2i(0, 1))
		var open_left := cell.x > 0 and not road.has(cell + Vector2i(-1, 0))
		var open_right := cell.x < columns - 1 and not road.has(cell + Vector2i(1, 0))
		var key := "plain"
		if open_top and open_left:
			key = "tl"
		elif open_top and open_right:
			key = "tr"
		elif open_bottom and open_left:
			key = "bl"
		elif open_bottom and open_right:
			key = "br"
		elif open_top:
			key = "t"
		elif open_bottom:
			key = "b"
		elif open_left:
			key = "l"
		elif open_right:
			key = "r"
		_city_blit(image, atlas, CITY_VILLAGE_ROAD[key], cell)

## The icon pack as pixels, kept for the bakes.
func _city_atlas_image() -> Image:
	if city_atlas == null:
		city_atlas = city_texture.get_image()
		city_atlas.convert(Image.FORMAT_RGBA8)
	return city_atlas

## The pack's lane marking turned a quarter, so a vertical run is painted with the pack's own
## dash rather than a stretched substitute.
func _city_dash_turned_image(atlas: Image) -> Image:
	if city_dash_turned == null:
		city_dash_turned = atlas.get_region(Rect2i(CITY_ROAD_DASH_H)).duplicate()
		city_dash_turned.rotate_90(CLOCKWISE)
	return city_dash_turned

## Draws one pack tile into the baked page.
func _city_blit(image: Image, atlas: Image, tile: Rect2, cell: Vector2i) -> void:
	_city_blit_rect(image, atlas, Rect2i(tile), cell * CITY_TILE_SOURCE)

## Building fronts stand on the bottom edge of their base tile and run right from its left
## edge, as wide as their footprint.
func _city_blit_sprite(image: Image, atlas: Image, sprite: Rect2, base: Vector2i) -> void:
	var top_left := Vector2i(base.x * CITY_TILE_SOURCE, (base.y + 1) * CITY_TILE_SOURCE - int(sprite.size.y))
	_city_blit_rect(image, atlas, Rect2i(sprite), top_left)

## A prop - a tree, a lantern, a bin - stood on its base tile: centred across the tile with
## its feet on the tile's bottom edge, scaled about that foot so it stays planted on the spot
## it was placed on. A prop near the page's edge is nudged the few pixels it takes to keep
## it wholly on the page rather than baked sliced off at the edge.
func _city_blit_prop(image: Image, atlas: Image, sprite: Rect2, base: Vector2i, sprite_scale: float) -> void:
	var width := maxi(1, roundi(sprite.size.x * sprite_scale))
	var height := maxi(1, roundi(sprite.size.y * sprite_scale))
	var piece := atlas.get_region(Rect2i(sprite))
	if width != piece.get_width() or height != piece.get_height():
		piece.resize(width, height, Image.INTERPOLATE_NEAREST)
	@warning_ignore("integer_division")
	var left := clampi(base.x * CITY_TILE_SOURCE + (CITY_TILE_SOURCE - width) / 2, 0, maxi(0, image.get_width() - width))
	var top := clampi((base.y + 1) * CITY_TILE_SOURCE - height, 0, maxi(0, image.get_height() - height))
	_city_blit_piece(image, piece, Vector2i(left, top))

## Blends a piece of art taken from the pack into the page at `destination`, clipped to the
## page's edges.
func _city_blit_piece(image: Image, piece: Image, destination: Vector2i) -> void:
	var piece_size := piece.get_size()
	var to := destination + piece_size
	var clip_from := Vector2i(maxi(destination.x, 0), maxi(destination.y, 0))
	var clip_to := Vector2i(mini(to.x, image.get_width()), mini(to.y, image.get_height()))
	if clip_to.x <= clip_from.x or clip_to.y <= clip_from.y:
		return
	image.blend_rect(piece, Rect2i(clip_from - destination, clip_to - clip_from), clip_from)

## Blends a piece of the pack into the page, clipped to the page's edges.
func _city_blit_rect(image: Image, atlas: Image, source: Rect2i, destination: Vector2i) -> void:
	var to := destination + source.size
	var clip_from := Vector2i(maxi(destination.x, 0), maxi(destination.y, 0))
	var clip_to := Vector2i(mini(to.x, image.get_width()), mini(to.y, image.get_height()))
	if clip_to.x <= clip_from.x or clip_to.y <= clip_from.y:
		return
	image.blend_rect(atlas, Rect2i(source.position + (clip_from - destination), clip_to - clip_from), clip_from)

## Which run each cell of the street belongs to: 1 for a horizontal run, 2 for a vertical one
## and 3 where two runs cross, so the lane markings stop at the corners.
func _city_road_cells(roads: Array) -> Dictionary:
	var cells := {}
	for run: Rect2i in roads:
		var flag := 1 if run.size.x >= run.size.y else 2
		for row in range(run.position.y, run.end.y):
			for col in range(run.position.x, run.end.x):
				var cell := Vector2i(col, row)
				cells[cell] = int(cells.get(cell, 0)) | flag
	return cells

## Every cell within `reach` tiles of the road, corners counting as one step, so the ground
## can be laid without asking the same question tile by tile.
func _city_reach(road: Dictionary, reach: int, columns: int, rows: int) -> Dictionary:
	var cells := {}
	if reach <= 0:
		return cells
	for cell: Vector2i in road.keys():
		for dy in range(-reach, reach + 1):
			for dx in range(-reach, reach + 1):
				var spot := cell + Vector2i(dx, dy)
				if spot.x < 0 or spot.y < 0 or spot.x >= columns or spot.y >= rows:
					continue
				cells[spot] = true
	return cells

## Where the fronts and the trees stand on one page. Fronts stand shoulder to shoulder
## wherever there is room, never on a tile of road and never on tiles another front stands
## on; each strip is packed from the road below it upwards and may go as many fronts deep as
## the theme allows, so a row behind the first shows over its roofline. The vertical stretches
## are planted with trees instead - except in the city, which builds on them. Nothing is built
## below the lowest run of street, which leaves the strip along the foot of the page open for
## the dots, and nothing reaches the header.
## Which front is tried at a spot comes from how far that spot is from the page's edge and
## which row it stands on, so the fronts cut off by the right edge of one page are the same
## fronts that carry on at the left edge of the next. `frame`, the page's pixel size when
## known, keeps every front wholly inside the page: the tile grid rounds the last partial
## tile up, and a front stood in it would be baked sliced off at the screen's right edge.
func _city_building_layout(page: int, road: Dictionary, columns: int, runs: Array = [], frame := Vector2i.ZERO) -> Dictionary:
	var setback := _city_setback()
	var blocked := {}
	for cell: Vector2i in road.keys():
		for dy in range(-setback, setback + 1):
			for dx in range(-setback, setback + 1):
				blocked[cell + Vector2i(dx, dy)] = true
	var last_base := 0
	for cell: Vector2i in road.keys():
		last_base = maxi(last_base, cell.y)
	var trees := _city_tree_spots(blocked, columns, page, runs)
	# a scaled tree stands taller and wider than its own tile, so the tiles its canopy and
	# trunk cover are kept clear of buildings too
	for spot: Vector2i in trees:
		for dy in range(-3, 1):
			for dx in range(-1, 2):
				blocked[spot + Vector2i(dx, dy)] = true
	var stands := {}
	var depth := {}
	var placed: Array = []
	var building_set := _city_building_set()
	for base_row in range(last_base, CITY_BUILDING_TOP_ROW - 1, -1):
		var col := 0
		while col < columns:
			var laid := false
			for offset in range(building_set.size()):
				var edge := mini(col, columns - 1 - col)
				var sprite_name: String = building_set[(edge * 5 + base_row * 3 + offset) % building_set.size()]
				var tile_size := _city_building_tiles(sprite_name)
				var base := Vector2i(col, base_row)
				if not _city_fits(blocked, stands, depth, columns, base, tile_size, frame):
					continue
				if _city_repeats_above(placed, sprite_name, base, tile_size):
					continue
				placed.append({"name": sprite_name, "base": base, "size": tile_size})
				for dx in range(tile_size.x):
					stands[Vector2i(col + dx, base_row)] = true
				for dy in range(tile_size.y):
					for dx in range(tile_size.x):
						var cell := Vector2i(col + dx, base_row - dy)
						depth[cell] = int(depth.get(cell, 0)) + 1
				col += tile_size.x
				laid = true
				break
			if not laid:
				col += 1
	placed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["base"].y) < int(b["base"].y))
	return {"placed": placed, "trees": trees}

## Whether a front of the same kind already stands directly above or below this one, in
## which case a different front is looked for and, failing that, the spot is left empty -
## so the same sprite never stamps its way up a narrow strip.
func _city_repeats_above(placed: Array, sprite_name: String, base: Vector2i, tile_size: Vector2i) -> bool:
	for spot: Dictionary in placed:
		if str(spot["name"]) != sprite_name:
			continue
		var other_base: Vector2i = spot["base"]
		var other_size: Vector2i = spot["size"]
		if base.x + tile_size.x <= other_base.x or other_base.x + other_size.x <= base.x:
			continue
		if absi(base.y - other_base.y) <= maxi(tile_size.y, other_size.y):
			return true
	return false

## The trees planted along the vertical stretches: one line on each side of a vertical run,
## `CITY_TREE_SETBACK` tiles back from the kerb so their canopies clear the lanterns on it,
## and every `CITY_TREE_SPACING` rows.
func _city_tree_spots(blocked: Dictionary, columns: int, page: int, runs: Array = []) -> Array:
	var spots: Array = []
	# the city is built, not planted: its blocks are packed with fronts instead of trees
	if _city_theme() == "city":
		return spots
	var seen := {}
	var roads: Array = runs if not runs.is_empty() else _city_roads(page)
	for rect: Rect2i in roads:
		if rect.size.y <= rect.size.x:
			continue
		for side in range(2):
			var col := rect.position.x - 1 - CITY_TREE_SETBACK
			if side == 1:
				col = rect.end.x + CITY_TREE_SETBACK
			if col < 0 or col >= columns:
				continue
			for row in range(rect.position.y + 1, rect.end.y - 1):
				if (row + page) % CITY_TREE_SPACING != 0:
					continue
				var spot := Vector2i(col, row)
				if seen.has(spot) or spot.y - 1 < CITY_BUILDING_TOP_ROW:
					continue
				if blocked.has(spot) or blocked.has(spot - Vector2i(0, 1)):
					continue
				seen[spot] = true
				spots.append(spot)
	return spots

## Street furniture on the kerb: lanterns every few tiles along the edge of the pavement that
## runs beside the road, standing on the kerb slab itself, and now and then a bin or a fire
## hydrant between them. They stand on the square the buildings leave clear beside the road
## (`_city_setback`). A lantern on the kerb below a street stands in front of the road, since
## the furniture is painted over the street (`_city_paint_page_front`). The village carries
## none of it: its only props are the trees.
func _city_furniture_layout(page: int, road: Dictionary, columns: int) -> Array:
	var items: Array = []
	if not bool(_city_look()["props"]):
		return items
	var seen := {}
	for cell: Vector2i in road.keys():
		for step: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var kerb := cell + step
			if kerb.x < 0 or kerb.y < 0 or kerb.x >= columns or road.has(kerb) or seen.has(kerb):
				continue
			seen[kerb] = true
			if kerb.y - 1 < CITY_BUILDING_TOP_ROW:
				continue
			var roll := kerb.x * 7 + kerb.y * 11 + page * 3
			var scatter := kerb.x * 8 + kerb.y * 11 + page * 3
			var sprite := Rect2()
			var prop_scale := 1.0
			if scatter % CITY_KERB_PROP_SPACING == 0:
				sprite = CITY_KERB_PROPS["hydrant" if (kerb.x + kerb.y) % 2 == 0 else "bin"]
			elif roll % CITY_LANTERN_SPACING == 0:
				sprite = CITY_LANTERNS[CITY_LANTERNS.keys()[(kerb.x + kerb.y) % CITY_LANTERNS.size()]]
				prop_scale = CITY_LANTERN_SCALE
			else:
				continue
			items.append({"sprite": sprite, "spot": kerb, "scale": prop_scale})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["spot"] as Vector2i).y < (b["spot"] as Vector2i).y)
	return items

## A building fits where its whole footprint is on the page, below the header, clear of the
## pavement kept free for the road and the trees, with its base on ground no other building
## stands on, and no more than CITY_MAX_DEPTH fronts over the same tile. When the page's
## pixel `frame` is known the front must also fit inside it in pixels: its faces are all
## whole tiles wide and stand on the bottom edge of their base tile, so the tile grid's
## rounded-up last column would otherwise let a front reach past the screen's right edge and
## be baked cut off.
func _city_fits(blocked: Dictionary, stands: Dictionary, depth: Dictionary, columns: int, base: Vector2i, tile_size: Vector2i, frame := Vector2i.ZERO) -> bool:
	if base.x < 0 or base.x + tile_size.x > columns or base.y - tile_size.y + 1 < CITY_BUILDING_TOP_ROW:
		return false
	if frame.x > 0 and (base.x + tile_size.x) * CITY_TILE_SOURCE > frame.x:
		return false
	if frame.y > 0 and (base.y + 1) * CITY_TILE_SOURCE > frame.y:
		return false
	for dx in range(tile_size.x):
		if stands.has(Vector2i(base.x + dx, base.y)):
			return false
	for dy in range(tile_size.y):
		for dx in range(tile_size.x):
			var cell := Vector2i(base.x + dx, base.y - dy)
			if blocked.has(cell) or int(depth.get(cell, 0)) >= _city_max_depth():
				return false
	return true

## How many fronts may stand over the same tile. Houses are small enough that doubling them
## up only reads as a pile, so the village keeps one deep.
func _city_max_depth() -> int:
	return int(_city_look()["depth"])

## How many tiles of ground beside the road no front may stand on, reserved for the lanterns,
## bins and hydrants that line the kerb. The town and the city leave a square; the village
## builds right up to the edge of its lane.
func _city_setback() -> int:
	return int(_city_look()["setback"])

## How long the cars take to slide back to their old cells on an undo, how long the goal cars
## take to drive in at the start of a level, and how long the escaped cars take to drive off
## the screen before the result shows.
const UNDO_TIME := 0.3
const RESET_TIME := 0.16
const EXIT_TIME := 0.65
const ENTRY_TIME := 0.5
## Seconds per cell a goal car takes to drive in at the start of a level, used to time the
## longer runs from further down the street. `ENTRY_TIME` is the shortest such drive.
const ENTRY_SPEED := 0.16
const TAXI_TIME := 0.25
## How far a finger has to travel along a taxi's lane, in cells, before the taxi pulls away.
const TAXI_SWIPE := 0.35
## The world select is three scenes side by side, slid across as the pages turn rather than
## swapping one picture for another. `WORLD_SEAM` shades the joins; `WORLD_OVERSHOOT` is how
## far the ends of the row give.
const WORLD_SEAM := 0.16
const WORLD_OVERSHOOT := 0.07
## How long the world select takes to settle onto the world a swipe was heading for.
const WORLD_SWIPE_TIME := 0.32
## The dots at the foot of the level select double as a scrubber: press the row and slide
## along it to pick a page, which the street turns to when the finger is lifted. The dot the
## scrub would land on swells by `DOT_GROW_SCALE` of its radius over `DOT_GROW_TIME`, and the
## strip answers to the finger `DOTS_TOUCH_HALF` of the screen's height either side of it.
const DOT_GROW_SCALE := 0.9
const DOT_GROW_TIME := 0.16
const DOTS_TOUCH_HALF := 0.022
## Pressing the star button on the level select turns its stops over one after another, lowest
## level first and the first stop starting at once, each turn taking `LEVEL_FLIP_TIME` and
## starting `LEVEL_FLIP_STAGGER` after the one before.
const LEVEL_FLIP_STAGGER := 0.16
const LEVEL_FLIP_TIME := 0.22
## The sheen that sweeps across the furthest level's stop: one pass takes `LEVEL_SHEEN_SWEEP`,
## then the stop rests for `LEVEL_SHEEN_PAUSE` before the next passes, so the glint comes
## round again and again without ever becoming a blur.
const LEVEL_SHEEN_SWEEP := 0.55
const LEVEL_SHEEN_PAUSE := 2.6

## The game's name in fat block letters with a bevelled extrusion, the only thing at the top
## of the world select, and the flat lettering used under the cities.
const TITLE_FACE := Color("#ffffff")
const TITLE_SIDE := Color("#365781")
const TITLE_SIDE_DARK := Color("#16283f")
## The title is spaced wider than body text so its fattened strokes never run together.
const TITLE_SPACING := 3
## How long the prompt takes to swell and settle, and how far it swells either way.
const TAP_PULSE_TIME := 0.75
const TAP_PULSE_SCALE := 0.16
## A dozen steps a cycle keeps the swell chunky, in keeping with the pixel art.
const TAP_PULSE_STEPS := 12

## How many tiles a building takes up.
func _city_building_tiles(sprite_name: String) -> Vector2i:
	var sprite: Rect2 = CITY_SPRITES[sprite_name]
	var sprite_size := sprite.size * CITY_ART_SCALE
	return Vector2i(int(ceilf(sprite_size.x / float(CITY_TILE))), int(ceilf(sprite_size.y / float(CITY_TILE))))

## The look this world's map is built in.
func _city_theme() -> String:
	var index := paint_world if paint_world >= 0 else world_index
	if index < 0 or index >= worlds.size():
		return "city"
	return str(CITY_WORLD_THEMES.get(str(worlds[index].get("id", "")), "city"))

## The look this world's map is built in: the village, the low-rise town or the city.
func _city_look() -> Dictionary:
	return CITY_THEMES[_city_theme()]

## The buildings this world's map is built from.
func _city_building_set() -> Array:
	return _city_look()["buildings"]

## Whether the street carries lane paint. A single-lane street has none.
func _city_road_painted() -> bool:
	return bool(_city_look()["paint"])

## How many tiles of footway ring the road before the ground turns to meadow.
func _city_verge() -> int:
	return int(_city_look()["verge"])

## Which S this page uses: pages that fall from the top left and pages that climb from the
## bottom left alternate, so the road always joins across the seam and every page is the
## mirror of the one before it.
func _city_road_key(page: int) -> String:
	return "up" if page % 2 == 1 else "down"

## How many tiles a page of `viewport` pixels is, across and down. A page is laid out in
## tiles of CITY_TILE screen pixels whether it is a phone's or a tablet's, so a tablet simply
## has more of them to fill.
func _city_page_grid(viewport: Vector2) -> Vector2i:
	return Vector2i(maxi(1, int(ceilf(viewport.x / float(CITY_TILE)))), maxi(1, int(ceilf(viewport.y / float(CITY_TILE)))))

## Where the street's arms sit on a page `columns` tiles wide and `rows` tall, all in tiles:
## how far across it the left and right arms turn, and the row each of the three horizontal
## runs stands on. Stretching the page moves them with it, so the street always runs from one
## edge of the page to the other.
func _city_street_grid(columns: int, rows: int) -> Dictionary:
	var widest := maxi(columns - CITY_STREET_WIDTH * 2 - CITY_STREET_MARGIN, 1)
	var left := clampi(roundi(float(columns) * CITY_STREET_INSET), 1, widest)
	var right := maxi(columns - CITY_STREET_MARGIN - CITY_STREET_WIDTH, left + CITY_STREET_WIDTH)
	var bands: Array = []
	for fraction: float in CITY_STREET_BANDS:
		bands.append(clampi(roundi(float(rows) * fraction), 1, maxi(rows - CITY_STREET_WIDTH - 1, 1)))
	return {"left": left, "right": right, "bands": bands}

## The corridors the street runs along on this page, in tile units. The first page falls from
## the left edge to the right, the next climbs back up, so the road leaves the right edge of
## one page and enters the left edge of the next on exactly the same rows.
func _city_roads(page: int, columns := CITY_PAGE_TILES.x, rows := CITY_PAGE_TILES.y) -> Array:
	var grid := _city_street_grid(columns, rows)
	var left: int = grid["left"]
	var right: int = grid["right"]
	var bands: Array = grid["bands"]
	var top: int = bands[0]
	var middle: int = bands[1]
	var bottom: int = bands[2]
	var across := right + CITY_STREET_WIDTH
	if _city_road_key(page) == "up":
		return [
			Rect2i(0, bottom, across, CITY_STREET_WIDTH),
			Rect2i(right, middle, CITY_STREET_WIDTH, bottom - middle + CITY_STREET_WIDTH),
			Rect2i(left, middle, across - left, CITY_STREET_WIDTH),
			Rect2i(left, top, CITY_STREET_WIDTH, middle - top + CITY_STREET_WIDTH),
			Rect2i(left, top, columns - left, CITY_STREET_WIDTH),
		]
	return [
		Rect2i(0, top, across, CITY_STREET_WIDTH),
		Rect2i(right, top, CITY_STREET_WIDTH, middle - top + CITY_STREET_WIDTH),
		Rect2i(left, middle, across - left, CITY_STREET_WIDTH),
		Rect2i(left, middle, CITY_STREET_WIDTH, bottom - middle + CITY_STREET_WIDTH),
		Rect2i(left, bottom, columns - left, CITY_STREET_WIDTH),
	]

## The same street as a centreline in tiles, used to space the level stops along it and to
## drive the red Civic down it.
func _city_road_path(page: int, columns := CITY_PAGE_TILES.x, rows := CITY_PAGE_TILES.y) -> Array:
	var grid := _city_street_grid(columns, rows)
	var left: int = grid["left"]
	var right: int = grid["right"]
	var bands: Array = grid["bands"]
	var arm := CITY_STREET_WIDTH * 0.5
	var top: float = float(bands[0]) + arm
	var middle: float = float(bands[1]) + arm
	var bottom: float = float(bands[2]) + arm
	var arm_left := float(left) + arm
	var arm_right := float(right) + arm
	if _city_road_key(page) == "up":
		return [Vector2(0.0, bottom), Vector2(arm_right, bottom), Vector2(arm_right, middle),
			Vector2(arm_left, middle), Vector2(arm_left, top), Vector2(float(columns), top)]
	return [Vector2(0.0, top), Vector2(arm_right, top), Vector2(arm_right, middle),
		Vector2(arm_left, middle), Vector2(arm_left, bottom), Vector2(float(columns), bottom)]

## Where the page's five level stops stand, in tiles: one on each of the street's four
## corners, then one on the last run, short of where the road leaves the page.
func _city_road_stops(page: int, columns := CITY_PAGE_TILES.x, rows := CITY_PAGE_TILES.y) -> Array:
	var grid := _city_street_grid(columns, rows)
	var left: int = grid["left"]
	var right: int = grid["right"]
	var bands: Array = grid["bands"]
	var arm := CITY_STREET_WIDTH * 0.5
	var top: float = float(bands[0]) + arm
	var middle: float = float(bands[1]) + arm
	var last: float = float(bands[2]) + arm
	var arm_left := float(left) + arm
	var arm_right := float(right) + arm
	var short := float(left) + float(columns - left) * 0.83
	if _city_road_key(page) == "up":
		return [Vector2(arm_right, last), Vector2(arm_right, middle), Vector2(arm_left, middle),
			Vector2(arm_left, top), Vector2(short, top)]
	return [Vector2(arm_right, top), Vector2(arm_right, middle), Vector2(arm_left, middle),
		Vector2(arm_left, last), Vector2(short, last)]

## Back to the world map on the left, then the world's name with the stars gathered in that
## world beside it, in the same pixel lettering as the level screen and the same gold star
## badge the world select counts every world with. The writing is white, rimmed with a dark
## shadow, over the shade across the head of the screen (`_draw_level_shade`), so it reads
## against any buildings showing through behind it.
func _draw_level_header(viewport: Vector2) -> void:
	var button := _back_button_rect(viewport)
	_draw_road_button(button)
	_draw_pixel_icon(CLOSE_ICON, button, CLOSE_RED)

	var centre_y := button.get_center().y
	var left := button.end.x + viewport.x * 0.035
	var right := viewport.x * 0.955
	var star_pixel := viewport.x * 0.008
	var count := str(world_stars(world_index))
	var star_size := star_count_size(count, star_pixel)
	var gap := viewport.x * 0.022

	var title := str(world().get("name", "")).to_upper()
	var title_pixel := _pixel_fit(title, viewport.x * 0.03, right - left - star_size.x - gap)
	var title_width := _pixel_text_size(title, title_pixel).x
	var width := title_width + gap + star_size.x
	var start := (left + right) * 0.5 - width * 0.5
	var top := centre_y - float(GLYPH_HEIGHT) * title_pixel * 0.5
	_draw_pixel_text(title, start + title_pixel, top + title_pixel, title_pixel, Color("#0b1220", 0.68))
	_draw_pixel_text(title, start, top, title_pixel, Color.WHITE)
	_draw_star_count(start + title_width + gap, centre_y, count, star_pixel, Color.WHITE, Color("#0b1220", 0.68))

## The street for this page, as a right-angled centreline in screen pixels. The first
## page runs in from the left edge and out of the right edge in an S; every page after
## that comes back in on the right where the page before left it and leaves again, so the
## road reads as one run from page to page.
func level_road_points(viewport: Vector2, page := -1) -> PackedVector2Array:
	var grid := _city_page_grid(viewport)
	var layout: Array = _city_road_path(level_page if page < 0 else page, grid.x, grid.y)
	var points := PackedVector2Array()
	for point: Vector2 in layout:
		points.append(point * float(CITY_TILE))
	return points

## Running length along a sampled path, so anything can be placed by distance rather
## than by sample index.
func _path_lengths(points: PackedVector2Array) -> PackedFloat32Array:
	var lengths := PackedFloat32Array()
	lengths.resize(points.size())
	if points.is_empty():
		return lengths
	lengths[0] = 0.0
	for index in range(1, points.size()):
		lengths[index] = lengths[index - 1] + points[index].distance_to(points[index - 1])
	return lengths

## The point `t` (0 to 1) of the way along the road.
func level_road_point(viewport: Vector2, t: float, page := -1) -> Vector2:
	var points := level_road_points(viewport, page)
	return _path_point_at(points, _path_lengths(points), t)

func _path_point_at(points: PackedVector2Array, lengths: PackedFloat32Array, t: float) -> Vector2:
	var target := clampf(t, 0.0, 1.0) * lengths[lengths.size() - 1]
	for index in range(1, lengths.size()):
		if lengths[index] < target:
			continue
		var span := lengths[index] - lengths[index - 1]
		var ratio := 0.0 if span <= 0.0 else (target - lengths[index - 1]) / span
		return points[index - 1].lerp(points[index], ratio)
	return points[points.size() - 1]

func level_box_size(viewport: Vector2) -> Vector2:
	return Vector2.ONE * clampf(viewport.x * 0.135, 56.0, 132.0)

## The page's stops - one on each corner of the street and one short of where it leaves the
## page - each a rounded square showing the stars earned so far, or a padlock while the
## level is still shut. An unlocked stop showing its number carries the level's band inside
## the card, under the number: a horizontal traffic light, green for easy, amber for medium
## and red for hard.
func _draw_level_stops(page: int, shift := 0.0) -> void:
	for slot in range(page_level_count(page)):
		var index := page_start(page) + slot
		var rect := level_card_rect(slot, page)
		var radius := rect.size.x * 0.2
		var edge := maxf(2.0, rect.size.x * 0.045)
		var shut := not level_is_unlocked(index)
		if shut:
			_draw_road_surface(rect, radius, edge, CITY_STOP_SHUT, CITY_STOP_SHUT_RIM)
			_draw_pixel_icon(LOCK_ICON, rect, Color("#93a4bd"), 0.44)
			continue
		var stars := level_star_count(index)
		_draw_road_surface(rect, radius, edge, CITY_STOP_FACE, CITY_STOP_RIM)
		# completed stops turn over to their stars, and the furthest level reached turns over
		# too - to its row of three empty stars; every stop shares the same plain border
		if stars > 0 or _level_stop_active(index):
			_draw_level_stop_face(rect, index, stars, _level_stop_flip(page, slot), shift)
		else:
			_draw_level_stop_number(rect, index)
		# the furthest level reached catches the eye with a pale sheen, for as long as its
		# world is unfinished
		if _level_stop_sheen(index):
			_draw_face_sheen(rect, radius, edge, level_sheen)

## Which band a level sits in, from its par: `easy`, `medium` or `hard`.
func level_band(index: int) -> String:
	var par := par_of(index)
	if par <= EASY_PAR_MAX:
		return "easy"
	if par <= MEDIUM_PAR_MAX:
		return "medium"
	return "hard"

## The level's band as a horizontal traffic light inside its stop: three lamps in a dark pill
## across the foot of the card, green on the left, amber in the middle and red on the right,
## with only the lamp for the level's band lit. It is drawn with the stop's number, so it
## shows while the number does - never while the stop shows its stars, and never on a shut
## level, which shows a padlock instead.
func _draw_level_stop_light(rect: Rect2, index: int) -> void:
	var card_size := rect.size.x
	var width := card_size * 0.70
	var height := card_size * 0.24
	var body := Rect2(Vector2(rect.get_center().x - width * 0.5, rect.position.y + card_size * 0.655), Vector2(width, height))
	draw_colored_polygon(_rounded_rect_points(body, height * 0.42), CITY_INK)
	draw_polyline(_rounded_rect_points(body.grow(-1.5), maxf(height * 0.36 - 1.5, 1.0)), Color(CITY_STOP_RIM, 0.5), 2.0, true)
	var band := level_band(index)
	var lamps := [
		["easy", Color("#38b764")],
		["medium", Color("#f6c453")],
		["hard", Color("#e2544a")],
	]
	var radius := height * 0.29
	for lamp in range(3):
		var lit: bool = str(lamps[lamp][0]) == band
		var shade: Color = lamps[lamp][1]
		var centre := Vector2(body.position.x + width * (0.22 + 0.28 * float(lamp)), body.get_center().y)
		draw_circle(centre, radius, Color(shade, 0.95 if lit else 0.16))

## The level's number and its traffic light: the number sits in the upper part of the card,
## clear of the light strip across the foot of it.
func _draw_level_stop_number(rect: Rect2, index: int) -> void:
	var card_size := rect.size.x
	var text := str(index + 1)
	var pixel := _pixel_fit(text, card_size * 0.08, card_size * 0.8)
	_draw_pixel_text_at_centre(text, rect.get_center().x, rect.position.y + card_size * 0.06 + (card_size * 0.56 - float(GLYPH_HEIGHT) * pixel) * 0.5, pixel, Color("#ffffff"))
	_draw_level_stop_light(rect, index)

## Three stars set in a triangle - one above, two below - so they have room to breathe,
## lit up to the number earned.
func _draw_level_stop_stars(rect: Rect2, earned: int) -> void:
	var star_size := rect.size.x * 0.25
	var gap := rect.size.x * 0.06
	var centre := rect.get_center()
	var spots := [
		Vector2(centre.x - star_size * 0.5, centre.y - star_size * 1.06),
		Vector2(centre.x - star_size - gap * 0.5, centre.y + star_size * 0.06),
		Vector2(centre.x + gap * 0.5, centre.y + star_size * 0.06),
	]
	for index in range(3):
		var star := Rect2(spots[index], Vector2.ONE * star_size)
		_draw_pixel_icon(STAR_ICON, star, STAR if index < earned else Color("#ffffff", 0.18), 0.98)

## A completed stop's face while the page reveals itself: it shows its number until its turn
## comes round (`flip`, 0 to 1), then turns over about its own middle - the number narrowing
## away to nothing, the stars opening out of the same middle - and settles as the stars. The
## page-wide scale has to be put back on top of the page's own `shift` after the turn.
func _draw_level_stop_face(rect: Rect2, index: int, stars: int, flip: float, shift: float) -> void:
	if flip >= 1.0:
		_draw_level_stop_stars(rect, stars)
		return
	if flip <= 0.0:
		_draw_level_stop_number(rect, index)
		return
	var narrow := absf(cos(flip * PI))
	var centre := rect.get_center()
	draw_set_transform(Vector2(shift + centre.x * (1.0 - narrow), 0.0), 0.0, Vector2(narrow, 1.0))
	if flip >= 0.5:
		_draw_level_stop_stars(rect, stars)
	else:
		_draw_level_stop_number(rect, index)
	draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)

## Where a level's stop stands on its page: pinned to that corner of the street, or to the
## spot on the last run that is short of the page's edge.
func level_stop_point(slot: int, page := -1, viewport := Vector2.ZERO) -> Vector2:
	var frame := viewport if viewport != Vector2.ZERO else get_viewport_rect().size
	var grid := _city_page_grid(frame)
	var stops: Array = _city_road_stops(level_page if page < 0 else page, grid.x, grid.y)
	var spot: Vector2 = stops[clampi(slot, 0, stops.size() - 1)]
	return spot * float(CITY_TILE)

## How far along the road a level's stop stands, 0 at the edge the road runs in at to 1 where
## it leaves the page - the point of the road nearest that stop.
func level_stop_progress(slot: int, page := -1) -> float:
	var spot := level_stop_point(slot, page)
	var points := level_road_points(get_viewport_rect().size, page)
	var lengths := _path_lengths(points)
	if lengths.is_empty() or lengths[lengths.size() - 1] <= 0.0:
		return 0.0
	var running := 0.0
	var nearest := 0.0
	var best := INF
	for index in range(points.size() - 1):
		var from := points[index]
		var run := points[index + 1] - from
		var ratio := 0.0
		if run.length_squared() > 0.0:
			ratio = clampf((spot - from).dot(run) / run.length_squared(), 0.0, 1.0)
		var distance := (from + run * ratio).distance_squared_to(spot)
		if distance < best:
			best = distance
			nearest = (running + run.length() * ratio) / lengths[lengths.size() - 1]
		running += run.length()
	return nearest

## A level's stop, kept wholly on its page so the stops of two pages never crowd each other
## at the seam while the pages slide.
func level_card_rect(slot: int, page := -1) -> Rect2:
	var viewport := get_viewport_rect().size
	var card_size := level_box_size(viewport)
	var centre := level_stop_point(slot, page)
	var half := card_size * 0.5
	centre.x = clampf(centre.x, half.x, viewport.x - half.x)
	centre.y = clampf(centre.y, half.y + 1.0, viewport.y - half.y - 1.0)
	return Rect2(centre - half, card_size)

## 5x7 pixel glyphs for the level header. Each row is one line of the glyph, with '#' 
## for a lit pixel, so the letters are drawn as solid blocks rather than font curves.
const PIXEL_GLYPHS := {
	"A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
	"C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
	"D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
	"E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
	"F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
	"G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
	"H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
	"I": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####"],
	"J": ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
	"K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
	"L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
	"M": ["#...#", "##.##", "#.#.#", "#...#", "#...#", "#...#", "#...#"],
	"N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
	"O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
	"Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
	"R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
	"S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
	"T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
	"U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	"V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
	"W": ["#...#", "#...#", "#...#", "#...#", "#.#.#", "##.##", "#...#"],
	"X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
	"Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
	"Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
	"0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
	"1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
	"2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
	"3": ["#####", "...#.", "..#..", "...#.", "....#", "#...#", ".###."],
	"4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
	"5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
	"6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
	"7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
	"8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
	"9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
	" ": [".....", ".....", ".....", ".....", ".....", ".....", "....."],
	"-": [".....", ".....", ".....", "#####", ".....", ".....", "....."],
	".": [".....", ".....", ".....", ".....", ".....", ".##..", ".##.."],
	"!": ["..#..", "..#..", "..#..", "..#..", "..#..", ".....", "..#.."],
	"'": ["..#..", "..#..", ".....", ".....", ".....", ".....", "....."],
	"/": ["....#", "....#", "...#.", "..#..", ".#...", "#....", "#...."],
	"(": ["..##.", ".#...", "#....", "#....", "#....", ".#...", "..##."],
	")": [".##..", "...#.", "....#", "....#", "....#", "...#.", ".##.."],
}
const GLYPH_WIDTH := 5
const GLYPH_HEIGHT := 7
const GLYPH_GAP := 1

## The world's ground, the goal lanes' tint, the lanterns about the street, the road with its
## cars, the fronts of its own buildings set back above the play area, the pixel header and
## the controls. The lanterns go down before the road so the board covers any part of one
## that reaches past the strip beside the level; the village has none beside its board, its
## whole scenery standing in the strip above the play area.
func _draw_game(viewport: Vector2) -> void:
	var board := _board_rect(viewport)
	var cell_size := board.size.x / BOARD_SIZE
	var controls := game_button_rects(viewport, board)
	_draw_play_ground(viewport, board, cell_size)
	_draw_screen_lanes(board, cell_size)
	_draw_play_props(board, cell_size)
	_draw_road(board, cell_size)
	_draw_city_fronts(viewport, board, cell_size)
	for block_index in range(current_blocks.size()):
		_draw_block(board, cell_size, block_index, current_blocks[block_index])
	_draw_header(viewport, board)
	_draw_controls(controls)
	if won:
		_draw_win_popup(board, cell_size)

## The ground the level sits on, laid from the pack's own materials so the screen matches the
## world's map: the village's meadow; the low-rise town's meadow with a slab of footway round
## the level; and the city's pavement, wall to wall. `confined` keeps the footway to the page
## itself: each page of the creator's carousel owns its own strip of the screen, so its
## footway must not reach across the page beside it while the pages slide past each other.
func _draw_play_ground(viewport: Vector2, board: Rect2, cell_size: float, confined := false) -> void:
	var theme_name := _city_theme()
	if theme_name == "city":
		draw_rect(Rect2(Vector2.ZERO, viewport), PLAY_PAVE)
		return
	draw_rect(Rect2(Vector2.ZERO, viewport), _play_grass())
	if theme_name == "lowrise":
		draw_rect(_footway_rect(viewport, board, cell_size, confined), PLAY_PAVE)

## The slab of footway round the low-rise town's level: one cell of it on every side, the way
## the town's map keeps its footway - more than a page of the creator has room for at its
## sides, so `confined` cuts it to the page, and a page sliding past its neighbours paints only
## on its own strip of the screen.
func _footway_rect(viewport: Vector2, board: Rect2, cell_size: float, confined := false) -> Rect2:
	var footway := Rect2(Vector2(board.position.x - cell_size, board.position.y - cell_size), board.size + Vector2.ONE * cell_size * 2.0)
	if not confined:
		return footway
	return footway.intersection(Rect2(Vector2.ZERO, viewport))

## Rows of fronts out of the world's own set, stood against the top wall of the play area so
## the level reads as a street walled in by its buildings, the way the map shows it. A
## stretch of that wall that a goal lane leaves through the top is left open, the way the map
## keeps its buildings clear of its streets. The city stands a second row behind the first at
## the very same scale, a step higher, so its rooflines show over the front ones. With
## `confined` every front and prop is kept inside the page's own strip (`bounds`), which is
## what the creator's pages need: each page of its carousel slides past its neighbours, so a
## sprite overhanging the edge would look like it belonged to the next page.
func _draw_city_fronts(viewport: Vector2, board: Rect2, cell_size: float, confined := false) -> void:
	var building_set := _city_building_set()
	var baseline := board.position.y
	var header_bottom: float = game_button_rects(viewport, board)["close"].end.y + cell_size * 0.2
	var room := maxf(48.0, baseline - header_bottom)
	var tallest := 1.0
	for sprite_name: String in building_set:
		tallest = maxf(tallest, (CITY_SPRITES[sprite_name] as Rect2).size.y)
	var back := _city_theme() == "city"
	# the city's row behind stands a step higher than the front one, at the same size, so the
	# room both rows have to share is the strip less that step up
	var rise := cell_size * 0.22 if back else 0.0
	var front_scale := minf(PLAY_FRONT_SCALE, maxf(48.0, room - rise) / tallest)
	var spans := _front_spans(board, cell_size)
	var bounds := Rect2(Vector2.ZERO, viewport) if confined else Rect2()
	if back:
		_draw_front_row(building_set, spans, baseline - rise, front_scale, cell_size, 1, bounds)
	var spare := _draw_front_row(building_set, spans, baseline, front_scale, cell_size, 0, bounds)
	_draw_front_gaps(spare, baseline, cell_size, bounds)

## The stretches of the strip above the play area that no goal lane runs across.
func _front_spans(board: Rect2, cell_size: float) -> Array:
	var spans: Array = [Rect2(board.position.x, 0.0, board.size.x, 1.0)]
	for lane in goal_lanes():
		if str(lane["axis"]) != "col":
			continue
		var drive := _screen_lane_rect(board, cell_size, lane).grow(cell_size * 0.2)
		var clear: Array = []
		for span: Rect2 in spans:
			if not span.intersects(drive):
				clear.append(span)
				continue
			if drive.position.x > span.position.x:
				clear.append(Rect2(span.position.x, 0.0, drive.position.x - span.position.x, 1.0))
			if drive.end.x < span.end.x:
				clear.append(Rect2(drive.end.x, 0.0, span.end.x - drive.end.x, 1.0))
		spans = clear
	return spans

## One row of fronts along every clear stretch, each gap taking the next front in the
## rotation that fits whole, so no front is ever left cut off in the middle of the street. A
## stretch too narrow for any of them takes one front at the street's own scale, running off
## the side of the screen where that is where the stretch ends, or shrunk to fit it where it
## is not - unless a `bounds` rect is given, in which case it is always shrunk to fit inside
## those bounds so nothing overhangs them. Whatever the row cannot fill is handed back, so
## street furniture can be stood in the gaps.
func _draw_front_row(building_set: Array, spans: Array, foot_y: float, front_scale: float, cell_size: float, seed_value: int, bounds := Rect2()) -> Array:
	var step := seed_value
	var gap := cell_size * 0.08
	var open: float = (spans[spans.size() - 1] as Rect2).end.x if not spans.is_empty() else 0.0
	var bounded := bounds.size.x > 0.0
	var spare: Array = []
	for span: Rect2 in spans:
		var foot := span.position.x
		var placed := 0
		while true:
			var fitted := false
			for attempt in range(building_set.size()):
				var sprite_name: String = building_set[(level_index + step + attempt) % building_set.size()]
				var sprite_size: Vector2 = (CITY_SPRITES[sprite_name] as Rect2).size * front_scale
				if foot + sprite_size.x > span.end.x:
					continue
				step += attempt + 1
				_draw_front(sprite_name, foot, foot_y, front_scale)
				foot += sprite_size.x + gap
				placed += 1
				fitted = true
				break
			if not fitted:
				break
		if placed == 0:
			var only: String = building_set[level_index % building_set.size()]
			var width: float = (CITY_SPRITES[only] as Rect2).size.x
			var local := front_scale
			if bounded:
				local = minf(front_scale, maxf(bounds.end.x - span.position.x, 0.0) / width)
			elif not is_equal_approx(span.end.x, open):
				local = minf(front_scale, span.size.x / width)
			if local > 0.0:
				_draw_front(only, span.position.x, foot_y, local)
				foot = span.position.x + width * local
		if span.end.x - foot > cell_size * 0.2:
			spare.append(Rect2(Vector2(foot, span.position.y), Vector2(span.end.x - foot, span.size.y)))
	return spare

## One front of the world's own set, its feet on `foot_y` and its left edge on `left`.
func _draw_front(sprite_name: String, left: float, foot_y: float, front_scale: float) -> void:
	var sprite: Rect2 = CITY_SPRITES[sprite_name]
	var sprite_size := sprite.size * front_scale
	draw_texture_rect_region(city_texture, Rect2(Vector2(left, foot_y - sprite_size.y), sprite_size), sprite)

## Street furniture stood in the gaps a row of fronts leaves, so a stretch with no room for a
## whole building is lined with lanterns and trees instead of standing empty. They stand at
## their full size in the strip above the play area, where nothing can be in their way: a gap
## narrower than the prop is overrun by it, over the front beside it or off the edge of the
## screen. With a `bounds` rect nothing is allowed to overhang it - a prop that would run past
## the right edge is left out instead, which keeps the creator's pages clean while they slide.
func _draw_front_gaps(spare: Array, foot_y: float, cell_size: float, bounds := Rect2()) -> void:
	var cycle: Array = [
		[CITY_LANTERNS["lamp_c"], LAMP_SCALE],
		[CITY_TREES["tree_a"], TREE_SCALE],
		[CITY_LANTERNS["lamp_b"], LAMP_SCALE],
		[CITY_TREES["tree_b"], TREE_SCALE],
	]
	if _city_theme() == "city":
		# the city has no trees: its kerbs carry bins and hydrants instead
		cycle = [
			[CITY_LANTERNS["lamp_c"], LAMP_SCALE],
			[CITY_KERB_PROPS["hydrant"], KERB_PROP_SCALE],
			[CITY_LANTERNS["lamp_b"], LAMP_SCALE],
			[CITY_KERB_PROPS["bin"], KERB_PROP_SCALE],
		]
	elif _city_theme() == "village":
		# the village has no lanterns: trees are its only props
		cycle = [
			[CITY_TREES["tree_a"], TREE_SCALE],
			[CITY_TREES["tree_b"], TREE_SCALE],
		]
	var bounded := bounds.size.x > 0.0
	for area: Rect2 in spare:
		var cursor := area.position.x
		var slot := int(area.position.x)
		while cursor < area.end.x:
			var sprite: Rect2 = cycle[slot % cycle.size()][0]
			var prop_scale: float = float(cycle[slot % cycle.size()][1])
			var width := sprite.size.x * prop_scale
			if bounded and (cursor < bounds.position.x or cursor + width > bounds.end.x):
				break
			_draw_pack_sprite(sprite, Vector2(cursor + width * 0.5, foot_y), prop_scale)
			cursor += width + cell_size * 0.08
			slot += 1

## A pack sprite stood on a spot on the ground, its bottom edge centred on the point.
func _draw_pack_sprite(sprite: Rect2, foot: Vector2, sprite_scale: float) -> void:
	var sprite_size := sprite.size * sprite_scale
	draw_texture_rect_region(city_texture, Rect2(foot - Vector2(sprite_size.x * 0.5, sprite_size.y), sprite_size), sprite)

## The street furniture, stood against the level on both sides so the play area is lined with
## it: lanterns, one above the exit lane and one below it on each side of the board. The
## village leaves the sides of its board clear - its props and buildings all stand in the
## strip above the play area (`_draw_city_fronts`). Anything that would stand in the mouth of
## a goal lane is left out, the way the map keeps its street corners clear.
func _draw_play_props(board: Rect2, cell_size: float) -> void:
	if _city_theme() == "village":
		return
	var strip := board.position.x
	# the exit lane's row crosses the whole screen two cells down, so the lanterns stand clear
	# of it: one above the lane and one in the longer run below it
	var sides: Array = [
		[[0.28, CITY_LANTERNS["lamp_a"], LAMP_SCALE], [0.82, CITY_LANTERNS["lamp_b"], LAMP_SCALE]],
		[[0.28, CITY_LANTERNS["lamp_c"], LAMP_SCALE], [0.82, CITY_LANTERNS["lamp_a"], LAMP_SCALE]],
	]
	var ground: Array = []
	for side in range(2):
		for spot: Array in sides[side]:
			var y := board.position.y + board.size.y * float(spot[0])
			var x := board.position.x - strip * 0.5 if side == 0 else board.end.x + strip * 0.5
			ground.append([Vector2(x, y), spot[1], float(spot[2])])
	var drives: Array = []
	for lane in goal_lanes():
		drives.append(_screen_lane_rect(board, cell_size, lane).grow(cell_size * 0.25))
	for item: Array in ground:
		var sprite: Rect2 = item[1]
		var prop_scale := float(item[2])
		var sprite_size := sprite.size * prop_scale
		var rect := Rect2(item[0] - Vector2(sprite_size.x * 0.5, sprite_size.y), sprite_size)
		var clear := true
		for drive: Rect2 in drives:
			if drive.intersects(rect):
				clear = false
				break
		if clear:
			_draw_pack_sprite(sprite, item[0], prop_scale)

## The level's name beside the close button and the move counter between the name and the
## settings cog, all on the line of the close button at the top of the screen. The glyph size
## follows the length of the two strings so they always fit between the button and the cog.
func _draw_header(viewport: Vector2, board: Rect2) -> void:
	var buttons := game_button_rects(viewport, board)
	var close: Rect2 = buttons["close"]
	var settings: Rect2 = buttons["settings"]
	var title := str(current_level_data().get("name", "")).to_upper()
	var counter := move_counter_text()
	var title_size := _pixel_text_size(title, 1.0)
	var counter_size := _pixel_text_size(counter, 1.0)
	var gap := float(GLYPH_WIDTH + GLYPH_GAP) * 3.0
	var left := close.end.x + viewport.x * 0.04
	var right := settings.position.x - viewport.x * 0.04
	var pixel := minf(close.size.y * 0.2, (right - left) / maxf(title_size.x + counter_size.x + gap, 1.0))
	var top := close.get_center().y - float(GLYPH_HEIGHT) * pixel * 0.5
	_draw_pixel_text(title, left, top, pixel)
	_draw_pixel_text(counter, right - counter_size.x * pixel, top, pixel, WARNING if _moves_exhausted() else Color.WHITE)

## Text in thick pixel letters: every lit cell of the 5x7 glyph becomes one square.
func _draw_pixel_text(value: String, left: float, top: float, pixel: float, colour: Color = Color.WHITE) -> void:
	var text := value.to_upper()
	for index in range(text.length()):
		var glyph: Array = PIXEL_GLYPHS.get(text[index], PIXEL_GLYPHS[" "])
		var origin := left + float(index * (GLYPH_WIDTH + GLYPH_GAP)) * pixel
		for row in range(GLYPH_HEIGHT):
			var line := str(glyph[row])
			for column in range(line.length()):
				if line[column] == "#":
					draw_rect(Rect2(Vector2(origin + float(column) * pixel, top + float(row) * pixel), Vector2.ONE * pixel), colour)

## The text's bounding box for a glyph square of `pixel` pixels.
func _pixel_text_size(value: String, pixel: float) -> Vector2:
	if value.is_empty():
		return Vector2.ZERO
	var columns := value.length() * (GLYPH_WIDTH + GLYPH_GAP) - GLYPH_GAP
	return Vector2(float(columns), float(GLYPH_HEIGHT)) * pixel

## Pixel letters centred in `rect`, sized so they keep clear of its edges.
func _draw_pixel_text_in(value: String, rect: Rect2, colour: Color = Color.WHITE) -> void:
	var units := _pixel_text_size(value, 1.0)
	if units == Vector2.ZERO:
		return
	var pixel := minf(rect.size.x * 0.74 / units.x, rect.size.y * 0.44 / units.y)
	var text_size := units * pixel
	_draw_pixel_text(value, rect.get_center().x - text_size.x * 0.5, rect.get_center().y - text_size.y * 0.5, pixel, colour)

## The glyph size that keeps `value` inside `width`, never above `max_pixel`.
func _pixel_fit(value: String, max_pixel: float, width: float) -> float:
	var units := _pixel_text_size(value, 1.0).x
	if units <= 0.0:
		return max_pixel
	return minf(max_pixel, width * 0.96 / units)

## Pixel text centred on `centre_x`, with its top edge at `top`.
func _draw_pixel_text_at_centre(value: String, centre_x: float, top: float, pixel: float, colour: Color) -> void:
	var width := _pixel_text_size(value, 1.0).x * pixel
	_draw_pixel_text(value, centre_x - width * 0.5, top, pixel, colour)

## A pixel-art icon centred in `rect`, scaled so the pattern covers `coverage` of it. The cell
## size is rounded down to whole pixels, so every icon stays crisp rather than having some of
## its pixels a fraction wider than others.
func _draw_pixel_icon(icon: Array, rect: Rect2, colour: Color, coverage := 0.54) -> void:
	var rows := icon.size()
	if rows == 0:
		return
	var columns := str(icon[0]).length()
	var pixel := maxf(1.0, floorf(minf(rect.size.x * coverage / float(columns), rect.size.y * coverage / float(rows))))
	var origin := (rect.get_center() - Vector2(float(columns), float(rows)) * pixel * 0.5).round()
	for row in range(rows):
		var line := str(icon[row])
		for column in range(line.length()):
			if line[column] == "#":
				draw_rect(Rect2(origin + Vector2(float(column), float(row)) * pixel, Vector2.ONE * pixel), colour)

## The moves spent so far, measured against the level's budget: e.g. `4/9`.
func move_counter_text() -> String:
	var limit := move_limit()
	return str(moves_used()) if limit <= 0 else "%d/%d" % [moves_used(), limit]

## The controls: close in the page's top-left corner with the settings cog opposite it, undo
## and reset in the foot's two corners so they keep well clear of the board and of the exits
## along its edges. Both rows keep inside the screen's safe area, clear of a notch above and a
## home indicator below (`safe_area`).
func game_button_rects(viewport: Vector2, board: Rect2) -> Dictionary:
	var cell_size := board.size.x / float(BOARD_SIZE)
	var button_box := Vector2.ONE * cell_size
	var close_size := cell_size * 0.7
	var margin := clampf(cell_size * 0.3, 12.0, minf(board.position.x, viewport.x * 0.035))
	var safe := safe_area(viewport)
	var top := margin + safe.position.y
	var foot := safe.end.y - button_box.y - maxf(margin, viewport.y * 0.02)
	return {
		"close": Rect2(Vector2(margin, top), Vector2.ONE * close_size),
		"settings": Rect2(Vector2(viewport.x - margin - close_size, top), Vector2.ONE * close_size),
		"undo": Rect2(Vector2(viewport.x - margin - button_box.x, foot), button_box),
		"reset": Rect2(Vector2(margin, foot), button_box),
	}

func _draw_controls(controls: Dictionary) -> void:
	_draw_road_button(controls["close"])
	_draw_pixel_icon(CLOSE_ICON, controls["close"], CLOSE_RED)
	_draw_road_button(controls["settings"])
	_draw_gear(controls["settings"], _play_ink(), _play_road())
	_draw_road_button(controls["undo"])
	_draw_pixel_text_in("UNDO", controls["undo"], Color(_play_ink(), 0.92 if not won and not move_history.is_empty() else 0.3))
	_draw_road_button(controls["reset"])
	_draw_pixel_text_in("RESET", controls["reset"], _play_ink())

## Every control is cut from the road's own materials: an asphalt face inside a
## kerbed outline with rounded corners. A button wider than it is tall - the level creator's
## pill buttons and its name plate - keeps its corners and its kerb in proportion to its
## height, so the kerb does not eat the face from the two long sides.
func _draw_road_button(rect: Rect2, fill := Color(0, 0, 0, 0), rim := Color(0, 0, 0, 0)) -> void:
	var edges := _road_button_edges(rect)
	_draw_road_surface(rect, edges.x, edges.y, fill, rim)

## The corner radius and kerb width of a control cut from the road's materials: `x` is the
## round of the corners, `y` the width of the kerb laid inside them.
func _road_button_edges(rect: Rect2) -> Vector2:
	var short := minf(rect.size.x, rect.size.y)
	return Vector2(minf(rect.size.x * 0.18, short * 0.5), maxf(2.0, minf(rect.size.x * 0.055, short * 0.12)))

## A face cut from the world's road materials unless it is given colours of its own.
func _draw_road_surface(rect: Rect2, radius: float, edge: float, fill: Color = Color(0, 0, 0, 0), rim: Color = Color(0, 0, 0, 0)) -> void:
	draw_colored_polygon(_rounded_rect_points(rect, radius), _play_road() if fill.a <= 0.0 else fill)
	draw_polyline(_rounded_rect_points(rect.grow(-edge * 0.5), radius - edge * 0.5), _play_kerb() if rim.a <= 0.0 else rim, edge, true)

## The level screen's materials, taken from the world's map: the pack's grass underfoot, and
## the village's dirt lane in place of the city's asphalt.
func _play_grass() -> Color:
	return PLAY_GRASS

func _play_road() -> Color:
	return PLAY_DIRT if _city_theme() == "village" else ROAD_ASPHALT

func _play_kerb() -> Color:
	return PLAY_DIRT_KERB if _city_theme() == "village" else ROAD_KERB

func _play_line() -> Color:
	return PLAY_DIRT_LINE if _city_theme() == "village" else ROAD_LINE

## A goal lane's colour: the world's road blended with its wash and taken opaque, so the
## lane is the same colour from one edge of the screen, through the play area, and on to the
## other - no band of grey where it crosses the board, and no step where it leaves it.
func _play_lane_colour(kind: String) -> Color:
	var wash := _play_lane_wash(kind)
	var lane := _play_road().lerp(wash, wash.a)
	lane.a = 1.0
	return lane

## The wash over a goal lane. The city paints its asphalt red and blue; the village washes
## its dirt in the same rose as its kerb and the same teal as its shade, at a strength that
## tints the ground without leaving a grey band on it.
func _play_lane_wash(kind: String) -> Color:
	if _city_theme() == "village":
		return Color(PLAY_DIRT_KERB, 0.2) if kind == "red" else Color(PLAY_DIRT_SHADE, 0.2)
	return ROAD_LANE_RED if kind == "red" else ROAD_LANE_BLUE

## Ink that reads on the world's road material: dark on the village's pale dirt, white on
## the city's asphalt.
func _play_ink() -> Color:
	return Color("#5a3a12") if _city_theme() == "village" else Color("#ffffff")

## Whether the play area is dotted out cell by cell, and whether the goal lane carries a
## dashed centre line. The village has neither, and the low-rise town has no cell guides.
func _play_grid() -> bool:
	return bool(_city_look()["grid"])

func _play_lane_paint() -> bool:
	return bool(_city_look()["lane_paint"])

## The plate a result is written on: the world's road, taken down dark enough for white
## text and gold stars to read on it.
func _play_plate() -> Color:
	return _play_road().darkened(0.72)

## The card that reports the result: the stars earned, the moves a perfect run
## needs, and the two ways on from here.
func _win_panel_rect(board: Rect2, cell_size: float) -> Rect2:
	var panel_size := Vector2(board.size.x * 0.86, cell_size * 3.55)
	return Rect2(board.get_center() - panel_size * 0.5, panel_size)

## The card's two buttons: replay first, then the primary action (the next level, or back to
## the list). The primary sits on the right, where the thumb ends up after reading the card.
func _win_button_rects(panel: Rect2, cell_size: float) -> Dictionary:
	var padding := cell_size * 0.45
	var gap := cell_size * 0.2
	var height := cell_size * 0.72
	var width := (panel.size.x - padding * 2.0 - gap) * 0.5
	var top := panel.end.y - padding - height
	var left := panel.position.x + padding
	return {
		"replay": Rect2(Vector2(left, top), Vector2(width, height)),
		"primary": Rect2(Vector2(left + width + gap, top), Vector2(width, height)),
	}

## How long the level-clear card's reveal runs in all: the three stars, then the verdict
## fading in under them.
func _win_reveal_time() -> float:
	return WIN_STAR_DELAY + 2.0 * WIN_STAR_STAGGER + WIN_STAR_POP_TIME + WIN_TEXT_FADE_TIME

## Starts the card's reveal from the top: the stars pop in one after another and the verdict
## under them fades in once they have all landed.
func _restart_win_reveal() -> void:
	_stop_win_reveal()
	win_reveal_clock = 0.0
	var tween := create_tween()
	tween.tween_method(_set_win_reveal_clock, 0.0, _win_reveal_time(), _win_reveal_time()).set_trans(Tween.TRANS_LINEAR)
	tween.finished.connect(_finish_win_reveal)
	win_reveal_tween = tween
	queue_redraw()

func _set_win_reveal_clock(value: float) -> void:
	win_reveal_clock = value
	queue_redraw()

## The reveal has run its course: every star has landed and the verdict stands fully shown.
func _finish_win_reveal() -> void:
	win_reveal_clock = 1000000.0
	win_reveal_tween = null
	queue_redraw()

func _stop_win_reveal() -> void:
	if win_reveal_tween != null and win_reveal_tween.is_valid():
		win_reveal_tween.kill()
	win_reveal_tween = null

## How big star `index` is as the card reveals itself: 0 before its turn, then a pop that
## overshoots a touch and lands at 1.
func _win_star_scale(index: int) -> float:
	var start := WIN_STAR_DELAY + float(index) * WIN_STAR_STAGGER
	var pop := clampf((win_reveal_clock - start) / WIN_STAR_POP_TIME, 0.0, 1.0)
	if pop <= 0.0:
		return 0.0
	if pop >= 1.0:
		return 1.0
	var back := 1.70158
	var t := pop - 1.0
	return 1.0 + t * t * ((back + 1.0) * t + back)

## How far the verdict under the stars has faded in: nothing until the last star has landed,
## then all the way in over `WIN_TEXT_FADE_TIME`.
func _win_text_alpha() -> float:
	var start := WIN_STAR_DELAY + 2.0 * WIN_STAR_STAGGER + WIN_STAR_POP_TIME
	return clampf((win_reveal_clock - start) / WIN_TEXT_FADE_TIME, 0.0, 1.0)

## What the card says under the stars, as runs of text with the ink each run is written in:
## the run's own moves against the level's par under "NICE!", the par in green to mark it as
## the target, and under "PERFECT!" both the moves and the par in green. A test run of a
## draft with no par of its own has no numbers to show.
func win_verdict_runs() -> Array:
	var plain := Color("#ffffff", 0.82)
	var par := par_of(level_index)
	if earned_stars >= 3:
		if par <= 0:
			return [["PERFECT!", plain]]
		return [["PERFECT! ", plain], [str(moves_used()), WIN_PAR_INK], ["/", plain], [str(par), WIN_PAR_INK]]
	if par <= 0:
		return [["NICE!", plain]]
	return [["NICE! %d/" % moves_used(), plain], [str(par), WIN_PAR_INK]]

## What the card says under the stars in one line: "PERFECT! x/y" for a three-star run,
## otherwise "NICE! x/y" with the run's own moves against the level's par.
func win_verdict_text() -> String:
	var line := ""
	for run in win_verdict_runs():
		line += str(run[0])
	return line

## The verdict, centred under the stars: every run in its own ink, the line as a whole sized
## to the card and fading in together.
func _draw_win_verdict(inner: Rect2, top: float, cell_size: float, fade: float) -> void:
	var runs := win_verdict_runs()
	var line := win_verdict_text()
	var pixel := _pixel_fit(line, cell_size * 0.05, inner.size.x)
	var left := inner.get_center().x - _pixel_text_size(line, 1.0).x * pixel * 0.5
	for run in runs:
		var text := str(run[0]).to_upper()
		var ink: Color = run[1]
		_draw_pixel_text(text, left, top, pixel, Color(ink, ink.a * fade))
		left += _pixel_text_size(text, 1.0).x * pixel + float(GLYPH_GAP) * pixel

## One of the card's three stars: it pops in on its turn, gold for a star earned and faint for
## one that was not.
func _draw_win_star(star: Rect2, index: int) -> void:
	var pop := _win_star_scale(index)
	if pop <= 0.0:
		return
	var colour := STAR if index < earned_stars else Color("#ffffff", 0.16)
	var shown := Rect2(star.get_center() - star.size * pop * 0.5, star.size * pop)
	_draw_pixel_icon(STAR_ICON, shown, colour, 0.96)

func _draw_win_popup(board: Rect2, cell_size: float) -> void:
	var screen_rect := Rect2(Vector2.ZERO, get_viewport_rect().size)
	draw_rect(screen_rect, Color("#0d1208", 0.58))
	var panel := _win_panel_rect(board, cell_size)
	_draw_road_surface(panel, cell_size * 0.3, maxf(3.0, cell_size * 0.06), _play_plate(), _play_road().darkened(0.4))
	var inner := panel.grow(-cell_size * 0.45)
	var buttons := _win_button_rects(panel, cell_size)

	var cursor := inner.position.y
	var title_pixel := _pixel_fit("LEVEL CLEAR", cell_size * 0.085, inner.size.x)
	_draw_pixel_text_at_centre("LEVEL CLEAR", inner.get_center().x, cursor, title_pixel, Color.WHITE)
	cursor += float(GLYPH_HEIGHT) * title_pixel + cell_size * 0.26

	var star_size := cell_size * 0.42
	var star_gap := cell_size * 0.16
	var star_left := inner.get_center().x - (star_size * 3.0 + star_gap * 2.0) * 0.5
	for index in range(3):
		var star := Rect2(Vector2(star_left + float(index) * (star_size + star_gap), cursor), Vector2.ONE * star_size)
		_draw_win_star(star, index)
	cursor += star_size + cell_size * 0.22

	var fade := _win_text_alpha()
	if fade > 0.0:
		_draw_win_verdict(inner, cursor, cell_size, fade)

	_draw_road_button(buttons["replay"], WIN_QUIET_FACE, WIN_QUIET_RIM)
	_draw_pixel_text_in("REPLAY", buttons["replay"], WIN_QUIET_INK)
	_draw_road_button(buttons["primary"], WIN_NEXT_FACE, WIN_NEXT_RIM)
	_draw_pixel_text_in(win_primary_label(), buttons["primary"], WIN_NEXT_INK)

## The headline action of the popup: the next level, unless this was the last one of
## a page of ten or of the world - then the player goes back to the level list.
func win_primary_label() -> String:
	# a test run of a custom level goes back to the creator that built it
	if custom_play:
		return "CREATE"
	return "NEXT" if _has_next_level() else "LEVELS"

func _has_next_level() -> bool:
	if custom_play:
		return false
	var next := level_index + 1
	return next < level_list().size() and next % LEVELS_PER_PAGE != 0

func _win_primary() -> void:
	if custom_play:
		_leave_custom_play()
		return
	if _has_next_level():
		# the next level's red Civic drives in from the street
		play_car_sfx("drive")
		_start_level(level_index + 1)
		return
	var next := level_index + 1
	if next < level_list().size():
		_show_page(level_page_for(next))
	screen = "levels"
	_reset_level_stops()
	_start_street_car()
	_announce_street_car()
	_maybe_open_tutorial_stage(TUTORIAL_STAGE_STREET)
	queue_redraw()

func rule_hint() -> String:
	match rule():
		"taxi":
			return "DRAG THE CARS - TAP A TAXI TO SLIDE IT"
		"dual":
			return "DRAG CARS AND TAP TAXIS - FREE BOTH GOAL CARS"
		_:
			return "DRAG BLOCKS ALONG THEIR TRACKS"

func move_limit() -> int:
	return limit_for(level_index)

func limit_for(index: int) -> int:
	var par := par_of(index)
	if par <= 0:
		return 0
	return par + clampi(ceili(par * 0.2), 2, 6)

func par_of(index: int) -> int:
	if custom_play:
		return custom_par
	return int(level_list()[index].get("par", 0))

func stars_goal_text(index: int) -> String:
	return "3 STARS AT %d MOVES OR FEWER" % par_of(index)

static func stars_for(par: int, limit: int, moves: int) -> int:
	if limit <= par or moves <= par:
		return 3
	if moves >= limit:
		return 1
	return 2

func moves_remaining() -> int:
	var limit := move_limit()
	return -1 if limit <= 0 else maxi(0, limit - move_history.size())

func moves_used() -> int:
	return move_history.size() + (1 if drag_pending else 0)

func _moves_exhausted() -> bool:
	return moves_remaining() == 0

## The back button in the top-left corner of the level select and the level creator, carrying
## the same close X as the gameplay screen's close button, clear of a notch above it
## (`safe_area`).
func _back_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	return Rect2(Vector2(margin, margin + safe_area(viewport).position.y), Vector2.ONE * viewport.x * 0.10)

func _draw_block(board: Rect2, cell_size: float, block_index: int, block: Dictionary) -> void:
	if delivered.has(block_index) and not exit_slides.has(block_index):
		return
	var cell_pos := Vector2(float(block["col"]), float(block["row"]))
	var span := Vector2(float(block["length"]), 1.0) if bool(block["horizontal"]) else Vector2(1.0, float(block["length"]))
	var held := Vector2.ZERO
	if block_index == dragging_block and not is_zero_approx(drag_offset):
		held = Vector2(drag_offset, 0.0) if bool(block["horizontal"]) else Vector2(0.0, drag_offset)
	elif undo_progress < 1.0 and undo_slides.has(block_index):
		var travel := float(undo_slides[block_index]) * (1.0 - undo_progress) * cell_size
		held = Vector2(travel, 0.0) if bool(block["horizontal"]) else Vector2(0.0, travel)
	var trim := Rect2()
	if entering and entry_moves.has(block_index):
		var move: Dictionary = entry_moves[block_index]
		var run := clampf((entry_progress - float(move["delay"])) / maxf(0.01, float(move["span"])), 0.0, 1.0)
		run = run * run * (3.0 - 2.0 * run)
		var approach := float(move["from"]) * (1.0 - run) * cell_size
		held += Vector2(approach, 0.0) if bool(block["horizontal"]) else Vector2(0.0, approach)
		# nothing of a car entering may be drawn past the edge of the screen, so it appears to
		# drive in off the street rather than hanging in mid-air over the verge
		trim = Rect2(Vector2.ZERO, get_viewport_rect().size)
	if exit_slides.has(block_index):
		var leaving: Dictionary = exit_slides[block_index]
		var away := float(leaving["travel"]) * float(leaving["progress"]) * cell_size
		held += Vector2(away, 0.0) if bool(block["horizontal"]) else Vector2(0.0, away)
	_draw_vehicle(Rect2(board.position + cell_pos * cell_size + held, span * cell_size), block_index, block, trim)

## A car drawn into its cell, off the edge of the screen by `trim` when it is given - the
## viewport, which stops a car on its way in from being drawn past the edge of the page.
func _draw_vehicle(cell: Rect2, block_index: int, block: Dictionary, trim := Rect2()) -> void:
	var texture: Texture2D = vehicle_textures.get(vehicle_key(block_index, block))
	var pad := Vector2.ONE * VEHICLE_INSET
	var inset := Rect2(cell.position + pad, cell.size - pad * 2.0)
	var trimmed := trim.size.x > 0.0 and trim.size.y > 0.0
	var shade := float(block_shades[block_index]) if block_index < block_shades.size() else 1.0
	var colour := Color(shade, shade, shade)
	var face := inset.intersection(trim) if trimmed else inset
	if face.size.x <= 0.0 or face.size.y <= 0.0:
		return
	if texture == null:
		draw_rect(face, Color("#e8798c") if PuzzleRules.is_target(block) else Color("#8fb7d6"))
		return
	if trimmed:
		var source := Vector2(float(texture.get_width()), float(texture.get_height()))
		var from := (face.position - inset.position) / inset.size * source
		draw_texture_rect_region(texture, face, Rect2(from, face.size / inset.size * source), colour)
	else:
		draw_texture_rect(texture, inset, false, colour)
	if PuzzleRules.is_target(block) and face == inset:
		draw_rect(inset.grow(-1.0), Color("#ffffff", 0.55), false, 2.0)

func vehicle_key(block_index: int, block: Dictionary) -> String:
	return _vehicle_key_for(block, str(block_colors[block_index]))

## The sprite a car wears when it is the colour given: its kind by its length, the way it
## lies, and the family its colour belongs to - the goal Civics and the taxi wear sprites of
## their own whatever colour is asked for.
func _vehicle_key_for(block: Dictionary, color: String) -> String:
	var suffix := "h" if bool(block["horizontal"]) else "v"
	if PuzzleRules.is_taxi(block):
		return "taxi_%s_%s" % [TAXI_COLOR, suffix]
	if PuzzleRules.is_target(block):
		return "civic_%s_%s" % [color, suffix]
	var kind := str(VEHICLE_KINDS.get(int(block["length"]), "suv"))
	return "%s_%s_%s" % [kind, color, suffix]

func _assign_block_colors() -> void:
	block_colors.clear()
	var block_cells: Array = []
	for block in current_blocks:
		var cells: Array = []
		for offset in range(int(block["length"])):
			cells.append(PuzzleRules.cell_of(block, PuzzleRules.anchor(block), offset))
		block_cells.append(cells)

	for index in range(current_blocks.size()):
		var block: Dictionary = current_blocks[index]
		if PuzzleRules.is_target(block):
			var civic := str(block.get("color", ""))
			block_colors.append(civic if CIVIC_COLORS.has(civic) else "red")
			continue
		if PuzzleRules.is_taxi(block):
			block_colors.append(TAXI_COLOR)
			continue
		var kind := str(VEHICLE_KINDS.get(int(block["length"]), "suv"))
		var declared := str(block.get("color", ""))
		# Only goal cars and taxis may wear a reserved colour, and two touching cars
		# must never share one - either way the rules and the layout stop reading.
		if declared != "" and not RESERVED_COLORS.has(declared) and not _colour_clashes(index, block_cells, declared):
			block_colors.append(declared)
			continue
		block_colors.append(_free_color(index, kind, block_cells))
	_resolve_colour_clashes(block_cells)
	_assign_block_shades(block_cells)


func _colour_clashes(index: int, block_cells: Array, color: String) -> bool:
	for other in range(index):
		if block_colors[other] == color and _cells_touch(block_cells[index], block_cells[other]):
			return true
	return false


## The greedy pass only looks backwards, so a car can still end up matching a
## neighbour assigned after it. Re-colour those cars with a colour no neighbour uses.
func _resolve_colour_clashes(block_cells: Array) -> void:
	for _pass in range(4):
		var changed := false
		for index in range(block_colors.size()):
			var block: Dictionary = current_blocks[index]
			if PuzzleRules.is_target(block) or PuzzleRules.is_taxi(block):
				continue
			if not _neighbour_uses(index, block_cells, str(block_colors[index])):
				continue
			var kind := str(VEHICLE_KINDS.get(int(block["length"]), "suv"))
			for color in VEHICLE_COLORS[kind]:
				if RESERVED_COLORS.has(color) or _neighbour_uses(index, block_cells, color):
					continue
				block_colors[index] = color
				changed = true
				break
		if not changed:
			return


func _neighbour_uses(index: int, block_cells: Array, color: String) -> bool:
	for other in range(block_colors.size()):
		if other == index or str(block_colors[other]) != color:
			continue
		if _cells_touch(block_cells[index], block_cells[other]):
			return true
	return false


## With only four blocker colours a crowded corner can run out of distinct ones, so
## touching cars of the same colour are also darkened to keep them apart. Taxis and goal
## cars are never shaded: a taxi is always the same yellow, so two of them read as two
## taxis rather than as a light and a dark one.
func _assign_block_shades(block_cells: Array) -> void:
	block_shades.clear()
	for index in range(block_colors.size()):
		var block: Dictionary = current_blocks[index]
		if PuzzleRules.is_taxi(block) or PuzzleRules.is_target(block):
			block_shades.append(1.0)
			continue
		var crowded := 0
		for other in range(index):
			if block_colors[other] == block_colors[index] and _cells_touch(block_cells[index], block_cells[other]):
				crowded += 1
		block_shades.append(1.0 - 0.2 * float(mini(crowded, 3)))


func _free_color(index: int, kind: String, block_cells: Array) -> String:
	var options: Array = VEHICLE_COLORS[kind]
	var blocked := {}
	for other in range(index):
		if block_colors[other] == "":
			continue
		if _cells_touch(block_cells[index], block_cells[other]):
			blocked[block_colors[other]] = true
	for step in range(options.size()):
		var color := str(options[(index + step) % options.size()])
		if RESERVED_COLORS.has(color) or blocked.has(color):
			continue
		return color
	return "green"

func _cells_touch(first: Array, second: Array) -> bool:
	for a in first:
		for b in second:
			if absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1:
				return true
	return false

## The goal cars' lanes running right across the screen and off both edges, so the roads read
## as passing through the level rather than stopping at it. They are laid under the street
## furniture so a lantern or tree beside the level stands in front of the paint.
func _draw_screen_lanes(board: Rect2, cell_size: float) -> void:
	for lane in goal_lanes():
		_draw_screen_lane(board, cell_size, lane)

## The screen is all grass. The board sits on it as a rounded asphalt plaza.
func _draw_road(board: Rect2, cell_size: float, confined := false) -> void:
	var radius := cell_size * 0.12
	draw_colored_polygon(_rounded_rect_points(board, radius), _play_road())
	for lane in goal_lanes():
		_draw_goal_lane(board, cell_size, lane)

	var kerb_width := maxf(2.0, cell_size * 0.04)
	# the kerb straddles the plate's edge, exactly like the kerb the drives carry, so
	# the two run into each other with no step where a lane leaves the level
	if _city_theme() == "village":
		# the lane tiles shade their kerb with a teal line just outside it
		draw_polyline(_rounded_rect_points(board.grow(kerb_width * 0.5), radius + kerb_width * 0.5), PLAY_DIRT_SHADE, kerb_width, false)
	draw_polyline(_rounded_rect_points(board, radius), _play_kerb(), kerb_width, false)
	var line_inset := kerb_width + maxf(2.0, cell_size * 0.05)
	draw_polyline(_rounded_rect_points(board.grow(-line_inset), radius), _play_line(), maxf(1.0, cell_size * 0.012), false)

	for bay in exit_bays():
		_open_exit_bay(board, cell_size, bay, confined)

	_draw_lane_edges(board, cell_size, confined)
	if _play_lane_paint():
		_draw_lane_centre_lines(board, cell_size, confined)
	if _play_grid():
		_draw_lane_markings(board, cell_size)
	if not confined:
		_draw_finish_lines(board, cell_size)

## The lane at its full length: a tinted band running from one edge of the screen to
## the other. The board is drawn over it afterwards; the paint on top comes from
## `_draw_lane_edges` and `_draw_lane_centre_lines`.
func _draw_screen_lane(board: Rect2, cell_size: float, lane: Dictionary) -> void:
	draw_rect(_screen_lane_rect(board, cell_size, lane), lane["tint"])

## The band across the whole screen, snapped to whole pixels so its tint cannot leave a
## half-covered pixel of itself on the road beside it.
func _screen_lane_rect(board: Rect2, cell_size: float, lane: Dictionary) -> Rect2:
	var screen_rect := Rect2(Vector2.ZERO, get_viewport_rect().size)
	var index := int(lane["index"])
	if str(lane["axis"]) == "row":
		return _pixel_aligned(Rect2(Vector2(screen_rect.position.x, board.position.y + float(index) * cell_size), Vector2(screen_rect.size.x, cell_size)))
	return _pixel_aligned(Rect2(Vector2(board.position.x + float(index) * cell_size, screen_rect.position.y), Vector2(cell_size, screen_rect.size.y)))

func _pixel_aligned(rect: Rect2) -> Rect2:
	var from := rect.position.round()
	return Rect2(from, rect.end.round() - from)

## The solid white edges of the marked lanes, from one edge of the screen to the other
## so the paint runs the whole length of the level. Each pair stops just clear of the
## cell where the lanes meet, so neither lane's paint lands on the other while the two
## outlines still join up.
func _draw_lane_edges(board: Rect2, cell_size: float, confined := false) -> void:
	var crossing := _lane_crossing_rect(board, cell_size)
	var clearance := LANE_EDGE_INSET - LANE_EDGE_WIDTH * 0.5
	for lane in goal_lanes():
		var horizontal := str(lane["axis"]) == "row"
		var hole_start := -1.0
		var hole_end := -1.0
		if crossing.size != Vector2.ZERO:
			hole_start = (crossing.position.x if horizontal else crossing.position.y) + clearance
			hole_end = (crossing.end.x if horizontal else crossing.end.y) - clearance
		var run := _goal_lane_rect(board, cell_size, lane) if confined else _screen_lane_rect(board, cell_size, lane)
		_draw_edge_run(run, str(lane["axis"]), hole_start, hole_end)

## Both edge lines of one lane, split around the stretch that runs into the other
## lane so the junction is left open.
func _draw_edge_run(rect: Rect2, axis: String, hole_start: float, hole_end: float) -> void:
	var horizontal := axis == "row"
	var start := rect.position.x if horizontal else rect.position.y
	var finish := rect.end.x if horizontal else rect.end.y
	var spans: Array = [[start, finish]]
	if hole_start >= 0.0 and hole_end > hole_start:
		spans = []
		if hole_start > start:
			spans.append([start, hole_start])
		if hole_end < finish:
			spans.append([hole_end, finish])
	for span in spans:
		var from := float(span[0])
		var to := float(span[1])
		if horizontal:
			draw_line(Vector2(from, rect.position.y + LANE_EDGE_INSET), Vector2(to, rect.position.y + LANE_EDGE_INSET), ROAD_LANE_EDGE, LANE_EDGE_WIDTH, false)
			draw_line(Vector2(from, rect.end.y - LANE_EDGE_INSET), Vector2(to, rect.end.y - LANE_EDGE_INSET), ROAD_LANE_EDGE, LANE_EDGE_WIDTH, false)
		else:
			draw_line(Vector2(rect.position.x + LANE_EDGE_INSET, from), Vector2(rect.position.x + LANE_EDGE_INSET, to), ROAD_LANE_EDGE, LANE_EDGE_WIDTH, false)
			draw_line(Vector2(rect.end.x - LANE_EDGE_INSET, from), Vector2(rect.end.x - LANE_EDGE_INSET, to), ROAD_LANE_EDGE, LANE_EDGE_WIDTH, false)

## A dotted line down the middle of every marked lane, drawn over the board and the
## exit drives so it runs unbroken from the entry to the finish line, straight through
## the junction.
func _draw_lane_centre_lines(board: Rect2, cell_size: float, confined := false) -> void:
	for lane in goal_lanes():
		var run := _goal_lane_rect(board, cell_size, lane) if confined else _screen_lane_rect(board, cell_size, lane)
		_draw_lane_dashes(run, str(lane["axis"]), cell_size)

## Dashes centred along `rect`, from one end to the other.
func _draw_lane_dashes(rect: Rect2, axis: String, cell_size: float) -> void:
	var dash := cell_size * 0.16
	var step := dash * 1.9
	var thickness := maxf(2.0, cell_size * 0.028)
	var horizontal := axis == "row"
	var travel := rect.size.x if horizontal else rect.size.y
	var start := rect.position.x if horizontal else rect.position.y
	var centre := rect.position.y + rect.size.y * 0.5 if horizontal else rect.position.x + rect.size.x * 0.5
	var offset := 0.0
	while offset < travel:
		var from := start + offset
		var to := minf(from + dash, start + travel)
		if horizontal:
			draw_line(Vector2(from, centre), Vector2(to, centre), ROAD_LANE_EDGE, thickness, false)
		else:
			draw_line(Vector2(centre, from), Vector2(centre, to), ROAD_LANE_EDGE, thickness, false)
		offset += step

## The red Civic's run is the exit row, the blue Civic's is the bottom exit column.
func goal_lanes() -> Array:
	var lanes: Array = [{"axis": "row", "index": PuzzleRules.EXIT_ROW, "dir": "E", "tint": _play_lane_colour("red")}]
	if rule() == PuzzleRules.RULE_DUAL:
		lanes.append({"axis": "col", "index": PuzzleRules.BOTTOM_EXIT_COL, "dir": "S", "tint": _play_lane_colour("blue")})
	return lanes

func _goal_lane_rect(board: Rect2, cell_size: float, lane: Dictionary) -> Rect2:
	var index := int(lane["index"])
	if str(lane["axis"]) == "row":
		return _pixel_aligned(Rect2(Vector2(board.position.x, board.position.y + float(index) * cell_size), Vector2(board.size.x, cell_size)))
	return _pixel_aligned(Rect2(Vector2(board.position.x + float(index) * cell_size, board.position.y), Vector2(cell_size, board.size.y)))

## Tint the run inside the play area, where the board's asphalt was drawn over it.
func _draw_goal_lane(board: Rect2, cell_size: float, lane: Dictionary) -> void:
	draw_rect(_goal_lane_rect(board, cell_size, lane), lane["tint"])

## The cell where the red and blue runs meet, or an empty rect in worlds without a
## second lane.
func _lane_crossing_rect(board: Rect2, cell_size: float) -> Rect2:
	var row_lane := {}
	var col_lane := {}
	for lane in goal_lanes():
		if str(lane["axis"]) == "row":
			row_lane = lane
		else:
			col_lane = lane
	if row_lane.is_empty() or col_lane.is_empty():
		return Rect2()
	return Rect2(
		Vector2(
			board.position.x + float(col_lane["index"]) * cell_size,
			board.position.y + float(row_lane["index"]) * cell_size
		),
		Vector2.ONE * cell_size
	)

## A chequered finish line across the end of each goal lane, as wide as the lane and
## running from the play area out to the edge of the screen. The entry drive and the
## opening the blue lane runs in through have no finish line.
func _draw_finish_lines(board: Rect2, cell_size: float) -> void:
	var screen_size := get_viewport_rect().size
	var lane_width := cell_size - 6.0
	var square := lane_width / 6.0
	for bay in exit_bays():
		var side := str(bay["side"])
		if side == "W" or side == "N":
			continue
		if side == "E":
			var origin := Vector2(board.end.x, board.position.y + (float(bay["row"]) + 0.5) * cell_size - lane_width * 0.5)
			var limit := screen_size.x - board.end.x
			for row in range(maxi(1, ceili(limit / square))):
				for column in range(6):
					var colour := FINISH_LIGHT if (row + column) % 2 == 0 else FINISH_DARK
					var pos := origin + Vector2(float(row) * square, float(column) * square)
					var tile_size := Vector2(minf(square * 1.02, screen_size.x - pos.x), square)
					if tile_size.x > 0.0:
						draw_rect(Rect2(pos, tile_size), colour)
		else:
			var origin := Vector2(board.position.x + (float(bay["col"]) + 0.5) * cell_size - lane_width * 0.5, board.end.y)
			var limit := screen_size.y - board.end.y
			for row in range(maxi(1, ceili(limit / square))):
				for column in range(6):
					var colour := FINISH_LIGHT if (row + column) % 2 == 0 else FINISH_DARK
					var pos := origin + Vector2(float(column) * square, float(row) * square)
					var tile_size := Vector2(square, minf(square * 1.02, screen_size.y - pos.y))
					if tile_size.y > 0.0:
						draw_rect(Rect2(pos, tile_size), colour)

## The drive keeps the colour of the marked lane it belongs to: the blue Civic has the
## bottom exit column top and bottom, the red Civic the exit row.
func _bay_fill(bay: Dictionary) -> Color:
	return _play_lane_colour("blue") if ["N", "S"].has(str(bay["side"])) else _play_lane_colour("red")

## The dashes are laid out per cell so they line up across cell borders, and stop
## short of the junction box in the middle of every cell. Marked lanes are skipped
## entirely, and a dash that runs up to one ends on its edge.
func _draw_lane_markings(board: Rect2, cell_size: float) -> void:
	var lane_rows: Array = []
	var lane_cols: Array = []
	for lane in goal_lanes():
		if str(lane["axis"]) == "row":
			lane_rows.append(int(lane["index"]))
		else:
			lane_cols.append(int(lane["index"]))
	for row in range(BOARD_SIZE):
		for col in range(BOARD_SIZE):
			if lane_rows.has(row) or lane_cols.has(col):
				continue
			var arms := _road_arms(row, col)
			var centre := board.position + Vector2(col + 0.5, row + 0.5) * cell_size
			if arms.contains("E"):
				_draw_arm_dashes(centre, Vector2.RIGHT, cell_size, lane_cols.has(col + 1))
			if arms.contains("W"):
				_draw_arm_dashes(centre, Vector2.LEFT, cell_size, lane_cols.has(col - 1))
			if arms.contains("S"):
				_draw_arm_dashes(centre, Vector2.DOWN, cell_size, lane_rows.has(row + 1))
			if arms.contains("N"):
				_draw_arm_dashes(centre, Vector2.UP, cell_size, lane_rows.has(row - 1))

## The pair of dashes that run down one arm of a cell. Where the arm points at a
## marked lane it gets a single dash that ends dead on the lane's edge, so no paint
## ever lands on the road.
func _draw_arm_dashes(centre: Vector2, direction: Vector2, cell_size: float, meets_lane: bool) -> void:
	var dash := cell_size * 0.16
	var edge := cell_size * 0.5
	if meets_lane:
		draw_line(centre + direction * (edge - dash), centre + direction * edge, ROAD_LINE, 2.0, true)
		return
	var offset := cell_size * 0.6
	while offset < cell_size:
		draw_line(centre + direction * offset, centre + direction * (offset + dash), ROAD_LINE, 2.0, true)
		offset += dash * 1.9

## Cut a drive through the verge so the lane runs off the board at an exit. `confined` keeps
## the bay to the board itself - the level creator edits on the board alone, so the lanes do
## not run out across its controls.
func _open_exit_bay(board: Rect2, cell_size: float, bay: Dictionary, confined := false) -> void:
	var width := cell_size
	var rim := cell_size * ROAD_RIM
	var overhang := rim + 2.0
	var inside := cell_size * 0.18
	var rect: Rect2
	match str(bay["side"]):
		"W":
			rect = Rect2(Vector2(board.position.x - overhang, board.position.y + (float(bay["row"]) + 0.5) * cell_size - width * 0.5), Vector2(overhang + inside, width))
		"E":
			rect = Rect2(Vector2(board.end.x - inside, board.position.y + (float(bay["row"]) + 0.5) * cell_size - width * 0.5), Vector2(overhang + inside, width))
		"N":
			rect = Rect2(Vector2(board.position.x + (float(bay["col"]) + 0.5) * cell_size - width * 0.5, board.position.y - overhang), Vector2(width, overhang + inside))
		_:
			rect = Rect2(Vector2(board.position.x + (float(bay["col"]) + 0.5) * cell_size - width * 0.5, board.end.y - inside), Vector2(width, overhang + inside))
	draw_rect(rect.intersection(board) if confined else rect, _bay_fill(bay))
	var screen_size := get_viewport_rect().size
	var top := rect.position.y
	var bottom := rect.position.y + rect.size.y
	var left_x := rect.position.x
	var right_x := rect.position.x + rect.size.x
	# the corners where the drive meets the wall are rounded off like the level's own
	# corners, and the cheeks then run to the edge of the screen, so the road outside
	# the level keeps the same border as the level itself
	var radius := cell_size * 0.12
	var outward: Vector2
	var along: Vector2
	var wall_centre: Vector2
	match str(bay["side"]):
		"W":
			outward = Vector2.LEFT
			along = Vector2.UP
			wall_centre = Vector2(board.position.x, board.position.y + (float(bay["row"]) + 0.5) * cell_size)
		"E":
			outward = Vector2.RIGHT
			along = Vector2.UP
			wall_centre = Vector2(board.end.x, board.position.y + (float(bay["row"]) + 0.5) * cell_size)
		"N":
			outward = Vector2.UP
			along = Vector2.LEFT
			wall_centre = Vector2(board.position.x + (float(bay["col"]) + 0.5) * cell_size, board.position.y)
		_:
			outward = Vector2.DOWN
			along = Vector2.LEFT
			wall_centre = Vector2(board.position.x + (float(bay["col"]) + 0.5) * cell_size, board.end.y)
	var half := cell_size * 0.5
	_mouth_corner(wall_centre + along * half, along, outward, cell_size)
	_mouth_corner(wall_centre - along * half, -along, outward, cell_size)
	if confined:
		return
	match str(bay["side"]):
		"W":
			_drive_edges(board.position.x - radius, 0.0, top, bottom, cell_size, true)
		"E":
			_drive_edges(board.end.x + radius, screen_size.x, top, bottom, cell_size, true)
		"N":
			_drive_edges(board.position.y - radius, 0.0, left_x, right_x, cell_size, false)
		_:
			_drive_edges(board.end.y + radius, screen_size.y, left_x, right_x, cell_size, false)

## Rounds one corner of a drive's mouth off with the level's kerb: the little flare it
## opens between the wall and the cheek is plain road, and the kerb runs round the curve
## only - the straight stretch of wall it replaces is covered over, so nothing is left
## standing outside the turn.
func _mouth_corner(corner: Vector2, away: Vector2, outward: Vector2, cell_size: float) -> void:
	var radius := cell_size * 0.12
	var kerb_width := maxf(2.0, cell_size * 0.04)
	var centre := corner + (away + outward) * radius
	var from := corner + outward * radius
	var to := corner + away * radius
	var start_angle := (from - centre).angle()
	var sweep := wrapf((to - centre).angle() - start_angle, -PI, PI)
	var steps := 8
	# the flare, plus the strip of wall (kerb and painted line) the turn replaces
	var flare := PackedVector2Array()
	for step in range(steps + 1):
		flare.append(centre + Vector2.RIGHT.rotated(start_angle + sweep * float(step) / float(steps)) * radius)
	flare.append(to - outward * radius)
	flare.append(corner - outward * radius)
	flare.append(corner)
	draw_colored_polygon(flare, _play_road())
	# one stroke from the wall, round the curve and on to the drive's cheek, so the
	# turn has no join in it at either end
	var kerb := PackedVector2Array([to + away * kerb_width, to])
	for step in range(1, steps + 1):
		kerb.append(centre + Vector2.RIGHT.rotated(start_angle + sweep * (1.0 - float(step) / float(steps))) * radius)
	kerb.append(from + outward * kerb_width)
	draw_polyline(kerb, _play_kerb(), kerb_width, false)

## The kerb of the level carried along a drive, so a lane leaving the play area keeps
## the same border as the level. The lane's own white edge line runs alongside it.
func _drive_edges(near: float, far: float, low: float, high: float, cell_size: float, horizontal: bool) -> void:
	var kerb_width := maxf(2.0, cell_size * 0.04)
	var low_edge := low
	var high_edge := high
	var kerb := _play_kerb()
	if horizontal:
		draw_line(Vector2(near, low_edge), Vector2(far, low_edge), kerb, kerb_width, false)
		draw_line(Vector2(near, high_edge), Vector2(far, high_edge), kerb, kerb_width, false)
	else:
		draw_line(Vector2(low_edge, near), Vector2(low_edge, far), kerb, kerb_width, false)
		draw_line(Vector2(high_edge, near), Vector2(high_edge, far), kerb, kerb_width, false)

func _rounded_rect_points(rect: Rect2, radius: float, segments := 8) -> PackedVector2Array:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	var points := PackedVector2Array()
	var centres := [
		Vector2(rect.position.x + r, rect.position.y + r),
		Vector2(rect.end.x - r, rect.position.y + r),
		Vector2(rect.end.x - r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.end.y - r),
	]
	for index in range(4):
		var centre: Vector2 = centres[index]
		var start := PI + PI * 0.5 * float(index)
		for step in range(segments + 1):
			var angle := start + PI * 0.5 * float(step) / float(segments)
			# Snap to a hundredth of a pixel: the arcs of two corners can otherwise land a hair
			# apart on a shared edge, and that wisp is enough for the polygon triangulator to
			# give up on the whole shape and draw nothing at all.
			var point := Vector2(snappedf(centre.x + cos(angle) * r, 0.01), snappedf(centre.y + sin(angle) * r, 0.01))
			# A radius as wide as half the shorter side lands one corner's arc end on the next
			# corner's arc start, so a repeated point is left out too.
			if not points.is_empty() and points[points.size() - 1].distance_squared_to(point) < 1e-6:
				continue
			points.append(point)
	if not points.is_empty() and points[points.size() - 1].distance_squared_to(points[0]) > 1e-6:
		points.append(points[0])
	return points

## Which sides of this cell the road leaves through: every in-board neighbour, plus
## the bays where the goal cars drive in and out of the board.
func _road_arms(row: int, col: int) -> String:
	var arms := ""
	if row > 0 or _opens_off_board("N", row, col):
		arms += "N"
	if row < BOARD_SIZE - 1 or _opens_off_board("S", row, col):
		arms += "S"
	if col > 0 or _opens_off_board("W", row, col):
		arms += "W"
	if col < BOARD_SIZE - 1 or _opens_off_board("E", row, col):
		arms += "E"
	return arms

func _opens_off_board(side: String, row: int, col: int) -> bool:
	var last := BOARD_SIZE - 1
	if rule() == PuzzleRules.RULE_DUAL and (side == "S" or side == "N"):
		# the blue lane runs in over the top wall and out through the bottom one
		if col != PuzzleRules.BOTTOM_EXIT_COL:
			return false
		return row == last if side == "S" else row == 0
	if side == "W":
		return col == 0 and row == PuzzleRules.EXIT_ROW
	if side == "E":
		return col == last and row == PuzzleRules.EXIT_ROW
	return false

## The drives that leave the board, as {side, row, col}. The blue lane's column is
## open top and bottom in the world with two exits; only the bottom one finishes.
func exit_bays() -> Array:
	var bays: Array = [
		{"side": "W", "row": PuzzleRules.EXIT_ROW, "col": 0},
		{"side": "E", "row": PuzzleRules.EXIT_ROW, "col": BOARD_SIZE - 1},
	]
	if rule() == PuzzleRules.RULE_DUAL:
		bays.append({"side": "S", "row": BOARD_SIZE - 1, "col": PuzzleRules.BOTTOM_EXIT_COL})
		bays.append({"side": "N", "row": 0, "col": PuzzleRules.BOTTOM_EXIT_COL})
	return bays

func _load_vehicle_textures() -> void:
	var families := {
		"civic": CIVIC_COLORS,
		"suv": VEHICLE_COLORS["suv"],
		"bus": VEHICLE_COLORS["bus"],
		"taxi": [TAXI_COLOR]
	}
	for kind in families:
		for color in families[kind]:
			for suffix in ["h", "v"]:
				var key := "%s_%s_%s" % [kind, color, suffix]
				var texture := load("%s/%s.png" % [VEHICLE_DIR, key])
				if texture is Texture2D:
					vehicle_textures[key] = texture
				else:
					push_error("Missing vehicle sprite: %s" % key)

func _draw_text(value: String, x: float, baseline: float, font_size: int, color: Color, width: float = -1.0, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, baseline), value, alignment, width, font_size, color)

func _draw_centered_text(value: String, baseline: float, font_size: int, color: Color) -> void:
	_draw_text(value, 0.0, baseline, font_size, color, get_viewport_rect().size.x, HORIZONTAL_ALIGNMENT_CENTER)

## The part of the screen that no notch, status bar or home indicator stands over, in the
## game's own coordinates. The display reports its safe area in screen pixels, and the game is
## stretched to fill the screen, so the insets are scaled into viewport units. Only phones
## have any: every desktop, and the headless test runs, take the whole screen.
func safe_area(viewport: Vector2) -> Rect2:
	if safe_area_override.size.x > 0.0 and safe_area_override.size.y > 0.0:
		return safe_area_override
	if not OS.has_feature("ios") and not OS.has_feature("android"):
		return Rect2(Vector2.ZERO, viewport)
	var window := Rect2(Vector2(DisplayServer.window_get_position()), Vector2(DisplayServer.window_get_size()))
	return safe_area_in(viewport, window, Rect2(DisplayServer.get_display_safe_area()))

## The safe area worked out from the display's own numbers: `window` is the window's rectangle
## on the display and `safe` the display's safe area, both in screen pixels. Nothing that does
## not read as an inset inside the window - a desktop whose "safe area" is a whole screen the
## window only partly covers - takes anything off the screen.
func safe_area_in(viewport: Vector2, window: Rect2, safe: Rect2) -> Rect2:
	var full := Rect2(Vector2.ZERO, viewport)
	if window.size.x <= 0.0 or window.size.y <= 0.0 or safe.size.x <= 0.0 or safe.size.y <= 0.0:
		return full
	var left := maxf(0.0, safe.position.x - window.position.x) * viewport.x / window.size.x
	var top := maxf(0.0, safe.position.y - window.position.y) * viewport.y / window.size.y
	var right := maxf(0.0, window.end.x - safe.end.x) * viewport.x / window.size.x
	var bottom := maxf(0.0, window.end.y - safe.end.y) * viewport.y / window.size.y
	if left + right >= viewport.x or top + bottom >= viewport.y:
		return full
	return Rect2(Vector2(left, top), Vector2(viewport.x - left - right, viewport.y - top - bottom))

func _board_rect(viewport: Vector2) -> Rect2:
	var top := viewport.y * 0.215
	var bottom := viewport.y - 148.0
	var available := maxf(bottom - top, 240.0)
	# the verge is drawn outside the play area, so leave room for it, the arrows and the
	# street furniture that lines both sides of the level
	var frame := 1.0 + 2.0 * ROAD_RIM / float(BOARD_SIZE)
	var board_size := maxf(minf(viewport.x - 100.0, available) / frame, 240.0)
	var y := top + (available - board_size * frame) * 0.5
	return Rect2(Vector2((viewport.x - board_size) * 0.5, y), Vector2.ONE * board_size)

# --- level creator ----------------------------------------------------------

## Opens the level creator from the world map, under the ruleset of the world on show so its
## look and music come along with it. A world that has not been finished cannot lend its
## creator, so opening from its page starts under the last world that has been finished. A
## draft already on the board is picked up where it was left; a fresh one starts with just the
## goal cars the ruleset asks for.
func open_creator() -> void:
	if not creator_available():
		return
	play_sfx("select")
	settings_open = false
	creator_saved_open = false
	creator_renaming = false
	creator_saved_message = ""
	creator_ruleset = _creator_starting_ruleset()
	world_index = creator_ruleset
	creator_selected = -1
	creator_message = ""
	creator_message_bad = false
	screen = "creator"
	_stop_world_settle()
	if creator_blocks.is_empty():
		creator_name = ""
		creator_editing_id = -1
	creator_strip_scroll = 0.0
	_creator_ready()
	_creator_sync_goals()
	_assign_block_colors()
	_update_music()
	_maybe_open_tutorial_stage(TUTORIAL_STAGE_CREATE)
	queue_redraw()

## The ruleset the creator opens under: the world on show when that world has been finished,
## and the last world that has been when it has not.
func _creator_starting_ruleset() -> int:
	var shown := clampi(world_index, 0, worlds.size() - 1)
	if _creator_ruleset_open(shown):
		return shown
	var best := 0
	for index in range(worlds.size()):
		if _creator_ruleset_open(index):
			best = index
	return best

## Whether a ruleset can be used: a world's rules come with its creator, so each ruleset opens
## only once its world has been played right through - or at any time while the playtest
## switch opens the game up.
func _creator_ruleset_open(index: int) -> bool:
	var wanted := clampi(index, 0, worlds.size() - 1)
	return playtest_unlock_all or world_cleared(wanted)

## Back to the world map, at the world whose ruleset the creator was left on. A name being
## typed is taken with it, so nothing the player wrote is dropped on the way out. A draft that
## has been saved is finished with: the next visit to the creator starts a new level, so a
## second one can be built and saved beside the first. A draft that was never saved is kept
## for the next visit.
func _leave_creator() -> void:
	if creator_renaming:
		_finish_creator_rename()
	creator_saved_open = false
	creator_saved_message = ""
	creator_selected = -1
	creator_message = ""
	_stop_creator_settle()
	_stop_creator_strip()
	_stop_creator_carry()
	if creator_editing_id >= 0:
		creator_blocks.clear()
		creator_name = ""
		creator_editing_id = -1
	screen = "worlds"
	world_scroll = float(world_index)
	_stop_world_settle()
	_update_music()
	queue_redraw()

## Puts the draft back on the board with the creator's own state cleared: whatever a level
## being played or a win left behind is put away first, so the editor draws and drags the
## draft exactly as the level screen draws and drags a level.
func _creator_ready() -> void:
	creator_scroll = float(creator_ruleset)
	creator_scroll_dir = 1.0
	_stop_creator_settle()
	_stop_creator_strip()
	_stop_creator_carry()
	creator_strip_scroll = clampf(creator_strip_scroll, 0.0, _creator_strip_reach(get_viewport_rect().size))
	current_blocks = creator_blocks
	_settle_entry()
	for key in exit_tweens.keys():
		var running: Tween = exit_tweens[key]
		if running != null and running.is_valid():
			running.kill()
	exit_tweens.clear()
	exit_slides.clear()
	if undo_tween != null and undo_tween.is_valid():
		undo_tween.kill()
	undo_slides.clear()
	undo_progress = 1.0
	delivered.clear()
	move_history.clear()
	drag_pending = false
	won = false
	clearing = false
	pointer_active = false
	dragging_block = -1
	drag_offset = 0.0
	_assign_block_colors()

## The editor's own message line: blank when there is nothing to say, and a warning colour for
## anything that stopped the edit from happening.
func _creator_say(text: String, bad := false) -> void:
	creator_message = text
	creator_message_bad = bad

## The rules the draft is built under: the rule of the world whose ruleset is selected.
func _creator_rule() -> String:
	return str(worlds[clampi(creator_ruleset, 0, worlds.size() - 1)].get("rule", "classic"))

## The first and last pages the creator can swipe between from the one in use: the run of
## finished worlds around it. A world that has not been finished is a wall the swipe only
## gives a sliver against, the way the ends of the world map's row do.
func _creator_swipe_bounds() -> Array:
	var lo := creator_ruleset
	while lo > 0 and _creator_ruleset_open(lo - 1):
		lo -= 1
	var hi := creator_ruleset
	while hi < worlds.size() - 1 and _creator_ruleset_open(hi + 1):
		hi += 1
	return [lo, hi]

## Drags the creator's ruleset pages along with the finger.
func _drag_creator(pointer_pos: Vector2) -> void:
	var width := maxf(1.0, get_viewport_rect().size.x)
	var bounds := _creator_swipe_bounds()
	var lo := float(bounds[0])
	var hi := float(bounds[1])
	var target := creator_drag_start - (pointer_pos.x - pointer_origin.x) / width
	if target < lo:
		target = lo - minf(WORLD_OVERSHOOT, (lo - target) * 0.12)
	elif target > hi:
		target = hi + minf(WORLD_OVERSHOOT, (target - hi) * 0.12)
	_set_creator_scroll(target)

## Let go: settle on the world the swipe was heading for. A flick carries over to the next
## finished world even if it stopped short of halfway, and a swipe toward an unfinished world
## springs back to the page it started from.
func _end_creator_swipe(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var bounds := _creator_swipe_bounds()
	var lo := float(bounds[0])
	var hi := float(bounds[1])
	var dx := pointer_pos.x - pointer_origin.x
	var target := roundf(clampf(creator_scroll, lo, hi))
	if absf(dx) > viewport.x * 0.12 and absf(dx) > absf(pointer_pos.y - pointer_origin.y):
		target = clampf(roundf(creator_drag_start) - signf(dx), lo, hi)
	_settle_creator(target)

## Turns to the page the swipe came to rest on: the rules, the look and the music of that
## world change over together, since the theme and the track both follow `world_index`.
func _settle_creator(target: float) -> void:
	var page := clampi(int(roundf(target)), 0, worlds.size() - 1)
	var moved := page != creator_ruleset and _creator_ruleset_open(page)
	_stop_creator_settle()
	if moved:
		creator_ruleset = page
		world_index = page
		creator_selected = -1
		creator_message = ""
		creator_message_bad = false
		_creator_sync_goals()
		_assign_block_colors()
		creator_strip_scroll = clampf(creator_strip_scroll, 0.0, _creator_strip_reach(get_viewport_rect().size))
		_update_music()
		play_sfx("swipe")
	if is_equal_approx(creator_scroll, target):
		creator_scroll = target
		queue_redraw()
		return
	var tween := create_tween()
	tween.tween_method(_set_creator_scroll, creator_scroll, target, WORLD_SWIPE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_stop_creator_settle)
	creator_settle_tween = tween

func _set_creator_scroll(value: float) -> void:
	if not is_equal_approx(value, creator_scroll):
		creator_scroll_dir = signf(value - creator_scroll)
	creator_scroll = value
	queue_redraw()

func _stop_creator_settle() -> void:
	if creator_settle_tween != null and creator_settle_tween.is_valid():
		creator_settle_tween.kill()
	creator_settle_tween = null

## A copy of the draft as it would be under the ruleset of the world at `index` - the goal cars
## that world wants and the taxi flags only where taxis exist - for the page a swipe is
## bringing into view. The draft itself is left alone until the swipe settles on that page.
func _creator_blocks_for(index: int) -> Array:
	if index == creator_ruleset:
		return current_blocks
	var saved_blocks := current_blocks
	var saved_selected := creator_selected
	var saved_taxi := creator_taxi
	var saved_ruleset := creator_ruleset
	current_blocks = saved_blocks.duplicate(true)
	creator_ruleset = clampi(index, 0, worlds.size() - 1)
	_creator_sync_goals()
	var result := current_blocks
	current_blocks = saved_blocks
	creator_selected = saved_selected
	creator_taxi = saved_taxi
	creator_ruleset = saved_ruleset
	return result

## Makes sure the draft carries exactly the goal cars its ruleset asks for: the red Civic
## along the exit row always, plus the blue Civic down the bottom exit column for CROWDED
## CITY. A goal car the ruleset does not have is taken off, a taxi in a world without them
## becomes an ordinary car, and a missing goal car is put back where it belongs.
func _creator_sync_goals() -> void:
	var rule_name := _creator_rule()
	var dual := rule_name == PuzzleRules.RULE_DUAL
	if rule_name == PuzzleRules.RULE_CLASSIC:
		creator_taxi = false
	var index := 0
	while index < current_blocks.size():
		var block: Dictionary = current_blocks[index]
		var drop := PuzzleRules.is_target(block) and not dual and not bool(block["horizontal"])
		if drop:
			current_blocks.remove_at(index)
			if creator_selected == index:
				creator_selected = -1
			elif creator_selected > index:
				creator_selected -= 1
			continue
		if rule_name == PuzzleRules.RULE_CLASSIC and PuzzleRules.is_taxi(block):
			block.erase("taxi")
		index += 1

	var red := -1
	var blue := -1
	for slot in range(current_blocks.size()):
		var block: Dictionary = current_blocks[slot]
		if not PuzzleRules.is_target(block):
			continue
		if bool(block["horizontal"]):
			red = slot
		else:
			blue = slot
	if red < 0:
		_creator_add_goal({"row": PuzzleRules.EXIT_ROW, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"})
	else:
		var red_block: Dictionary = current_blocks[red]
		red_block["row"] = PuzzleRules.EXIT_ROW
		red_block["color"] = "red"
		PuzzleRules.set_anchor(red_block, clampi(PuzzleRules.anchor(red_block), 0, BOARD_SIZE - int(red_block["length"]) - 1))
	if not dual:
		return
	if blue < 0:
		_creator_add_goal({"row": 1, "col": PuzzleRules.BOTTOM_EXIT_COL, "length": 2, "horizontal": false, "target": true, "color": "blue"})
	else:
		var blue_block: Dictionary = current_blocks[blue]
		blue_block["col"] = PuzzleRules.BOTTOM_EXIT_COL
		blue_block["color"] = "blue"
		PuzzleRules.set_anchor(blue_block, clampi(PuzzleRules.anchor(blue_block), 0, BOARD_SIZE - int(blue_block["length"]) - 1))

## Parks a goal car the ruleset needs. The square it asks for is used when it is clear; a
## vertical goal car may also stand elsewhere down its exit column, and only when nothing at
## all is free are the ordinary cars standing there cleared out of the way - a draft without
## its goal cars could not be a level at all.
func _creator_add_goal(block: Dictionary) -> void:
	var candidates: Array = [PuzzleRules.anchor(block)]
	if not bool(block["horizontal"]):
		candidates = [PuzzleRules.anchor(block), 0, 3, 2]
	var fallback: Dictionary = {}
	for value in candidates:
		var candidate: Dictionary = block.duplicate()
		PuzzleRules.set_anchor(candidate, int(value))
		if _creator_overlaps_goal(candidate):
			continue
		if _creator_fits(candidate, int(value), -1):
			current_blocks.append(candidate)
			return
		if fallback.is_empty():
			fallback = candidate
	if fallback.is_empty():
		fallback = block.duplicate()
	_creator_clear_cells(fallback)
	current_blocks.append(fallback)

## Whether `block` would stand on a goal car already on the board.
func _creator_overlaps_goal(block: Dictionary) -> bool:
	var cells := _creator_block_cells(block, PuzzleRules.anchor(block))
	for other in current_blocks:
		if not PuzzleRules.is_target(other):
			continue
		var taken := _creator_block_cells(other, PuzzleRules.anchor(other))
		for cell in cells:
			if taken.has(cell):
				return true
	return false

## Removes the ordinary cars standing where `block` has to go.
func _creator_clear_cells(block: Dictionary) -> void:
	var cells := _creator_block_cells(block, PuzzleRules.anchor(block))
	var index := 0
	while index < current_blocks.size():
		var other: Dictionary = current_blocks[index]
		var hit := false
		if not PuzzleRules.is_target(other):
			var taken := _creator_block_cells(other, PuzzleRules.anchor(other))
			for cell in cells:
				if taken.has(cell):
					hit = true
					break
		if hit:
			current_blocks.remove_at(index)
			if creator_selected == index:
				creator_selected = -1
			elif creator_selected > index:
				creator_selected -= 1
			continue
		index += 1

## The cells a block would take with its anchor moved to `anchor_value`.
func _creator_block_cells(block: Dictionary, anchor_value: int) -> Array:
	var cells: Array = []
	for offset in range(int(block["length"])):
		cells.append(PuzzleRules.cell_of(block, anchor_value, offset))
	return cells

## Whether `block` can stand at `anchor_value` without leaving the board or touching any car
## other than the one being turned or moved (`ignore`).
func _creator_fits(block: Dictionary, anchor_value: int, ignore: int) -> bool:
	var length := int(block["length"])
	if anchor_value < 0 or anchor_value + length > BOARD_SIZE:
		return false
	var cells := _creator_block_cells(block, anchor_value)
	for index in range(current_blocks.size()):
		if index == ignore:
			continue
		var other: Dictionary = current_blocks[index]
		var taken := _creator_block_cells(other, PuzzleRules.anchor(other))
		for cell in cells:
			if taken.has(cell):
				return false
	return true

## Taxis are a TRAFFIC TOWN and CROWDED CITY piece: a classic level has none.
func _creator_taxi_allowed() -> bool:
	return _creator_rule() != PuzzleRules.RULE_CLASSIC

## The piece cards the selected ruleset offers, in the order they lie along the strip: the
## three car lengths lying across the board and lying down it, and the taxi's two ways in a
## world that has taxis.
func _creator_palette_keys() -> Array:
	return _creator_palette_keys_for(_creator_taxi_allowed())

## The piece cards a world with or without taxis offers. A page of the carousel being swiped
## towards asks for its own world's set, not the one still in use.
func _creator_palette_keys_for(taxi_allowed: bool) -> Array:
	var keys: Array = ["len2_h", "len2_v", "len3_h", "len3_v", "len4_h", "len4_v"]
	if taxi_allowed:
		keys.append("taxi_h")
		keys.append("taxi_v")
	return keys

## The car a piece card shows: its length in squares, whether it lies across the board or down
## it, and - for the taxi's cards - that it is a taxi (always the two-cell cab).
func _creator_model_for(key: String) -> Dictionary:
	match key:
		"len2_h":
			return {"length": 2, "horizontal": true}
		"len2_v":
			return {"length": 2, "horizontal": false}
		"len3_h":
			return {"length": 3, "horizontal": true}
		"len3_v":
			return {"length": 3, "horizontal": false}
		"len4_h":
			return {"length": 4, "horizontal": true}
		"len4_v":
			return {"length": 4, "horizontal": false}
		"taxi_h":
			return {"length": 2, "horizontal": true, "taxi": true}
		"taxi_v":
			return {"length": 2, "horizontal": false, "taxi": true}
	return {}

## The colour a piece from the strip wears: one per car length, so the three lengths read apart
## at a glance, and the taxi's own yellow.
func _creator_model_color(model: Dictionary) -> String:
	if bool(model.get("taxi", false)):
		return TAXI_COLOR
	return str(CREATOR_LENGTH_COLORS.get(int(model["length"]), "green"))

## Selects a piece model from the strip as the brush. A longer car or a taxi takes over the
## brush in place of whatever it was set to, and any car that was selected is let go.
func _creator_pick_brush(key: String) -> void:
	var model := _creator_model_for(key)
	if model.is_empty():
		return
	creator_selected = -1
	creator_length = int(model["length"])
	creator_horizontal = bool(model["horizontal"])
	creator_taxi = bool(model.get("taxi", false))
	_creator_say("")
	play_sfx("press")
	queue_redraw()

## The anchor the car in hand would be set down on when held over `cell`: the square the car
## was taken hold of by - `prefer` squares in from its anchor, 0 for a car that came off the
## strip - goes under the finger, and the car shifts back only when it would run off the board
## or into something. A goal car never covers its exit square and stops one square short of
## it, so a finger over the exit itself reaches back to the last squares the car may stand
## on. -1 when there is no room for it there at all.
func _creator_anchor_for(block: Dictionary, cell: Vector2i, prefer := 0) -> int:
	var length := int(block["length"])
	var goal := PuzzleRules.is_target(block)
	var grab := clampi(prefer, 0, length - 1)
	var at := cell.x if bool(block["horizontal"]) else cell.y
	var first := at - grab
	if goal:
		first = mini(first, BOARD_SIZE - length - 1)
	for step in range(length):
		var anchor_value := first - step
		if goal and anchor_value > BOARD_SIZE - length - 1:
			continue
		if _creator_fits(block, anchor_value, -1):
			return anchor_value
	return -1

## The piece of the strip under a touch, or "" for the strip's own edges and the gaps between
## the pieces. Each piece is touched by its own car, given half the gap round it on top so a
## narrow one standing up is not hard to take hold of.
func _creator_strip_card_at(pointer_pos: Vector2, rects: Dictionary) -> String:
	var strip: Rect2 = rects["strip"]
	if not strip.has_point(pointer_pos):
		return ""
	var reach := _creator_strip_cell(strip) * CREATOR_STRIP_GAP * 0.5
	for key in _creator_palette_keys():
		if (rects[str(key)] as Rect2).grow(reach).has_point(pointer_pos):
			return str(key)
	return ""

## The square of a car's own grid on the strip: the longest car it shows is four squares, across
## the board or down it, so the piece gets the plate's inner height over four.
func _creator_strip_cell(strip: Rect2) -> float:
	var pad := strip.size.y * CREATOR_STRIP_PAD
	return (strip.size.y - pad * 2.0) / 4.0

## How many squares a piece takes along the strip: its length lying across the tray, one square
## wide standing up in it.
func _creator_model_span(model: Dictionary) -> Vector2:
	return Vector2(float(model["length"]), 1.0) if bool(model["horizontal"]) else Vector2(1.0, float(model["length"]))

## How far the strip scrolls: its pieces laid out along the plate, each taking only its own
## length, less the plate's own length. Nothing to scroll once they all fit.
func _creator_strip_reach(viewport: Vector2) -> float:
	var strip: Rect2 = _creator_rects(viewport)["strip"]
	var pad := strip.size.y * CREATOR_STRIP_PAD
	var cell := _creator_strip_cell(strip)
	var keys := _creator_palette_keys()
	var content := cell * CREATOR_STRIP_GAP * float(maxi(0, keys.size() - 1))
	for key in keys:
		content += _creator_model_span(_creator_model_for(str(key))).x * cell
	return maxf(0.0, content + pad * 2.0 - strip.size.x)

func _set_creator_strip_scroll(value: float) -> void:
	creator_strip_scroll = value
	queue_redraw()

## A touch on the strip: a sideways drag pulls the cards along, giving a little past either
## end the way the pages of the world map do, and a pull away from the strip towards the
## board picks the model under the finger up and carries it.
func _drag_creator_strip(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var delta := pointer_pos - creator_strip_origin
	if not creator_strip_scrolling:
		if not creator_strip_press.is_empty() and delta.y < -CREATOR_STRIP_PULL and absf(delta.y) > absf(delta.x):
			creator_strip_active = false
			_begin_creator_carry(creator_strip_press, pointer_pos)
			return
		if absf(delta.x) > CREATOR_STRIP_PULL and absf(delta.x) >= absf(delta.y):
			creator_strip_scrolling = true
	if not creator_strip_scrolling:
		return
	var reach := _creator_strip_reach(viewport)
	var value := creator_strip_drag - delta.x
	if value < 0.0:
		value = -minf(viewport.x * WORLD_OVERSHOOT, -value * 0.3)
	elif value > reach:
		value = reach + minf(viewport.x * WORLD_OVERSHOOT, (value - reach) * 0.3)
	creator_strip_scroll = value
	queue_redraw()

## Lets go of the strip: a scroll that went past either end slides back inside its reach.
func _settle_creator_strip() -> void:
	var reach := _creator_strip_reach(get_viewport_rect().size)
	var target := clampf(creator_strip_scroll, 0.0, reach)
	_stop_creator_strip_settle()
	if is_equal_approx(target, creator_strip_scroll):
		creator_strip_scroll = target
		queue_redraw()
		return
	var tween := create_tween()
	tween.tween_method(_set_creator_strip_scroll, creator_strip_scroll, target, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.finished.connect(_stop_creator_strip_settle)
	creator_strip_settle = tween

func _stop_creator_strip_settle() -> void:
	if creator_strip_settle != null and creator_strip_settle.is_valid():
		creator_strip_settle.kill()
	creator_strip_settle = null

## Leaves the strip: a touch still on it and a scroll tween are both put away.
func _stop_creator_strip() -> void:
	creator_strip_active = false
	creator_strip_press = ""
	creator_strip_scrolling = false
	_stop_creator_strip_settle()

## Puts a carried car away without setting it down anywhere, for when the editor leaves the
## screen by other means than letting go.
func _stop_creator_carry() -> void:
	creator_carrying = false
	creator_carry_block = {}
	creator_carry_from = -1
	creator_carry_color = ""
	creator_carry_grip = Vector2.ZERO
	creator_carry_grab = 0
	creator_carry_position = Vector2.ZERO
	creator_carry_cell = Vector2i(-1, -1)
	creator_carry_anchor = -1
	creator_carry_span = Rect2()
	creator_carry_ghost = Rect2()

## Picks a piece model up out of the strip and carries it under the finger, selecting it as the
## brush too so the strip keeps it lit while it is in hand.
func _begin_creator_carry(key: String, pointer_pos: Vector2) -> void:
	var model := _creator_model_for(key)
	if model.is_empty():
		return
	_creator_pick_brush(key)
	creator_carrying = true
	creator_carry_block = model
	creator_carry_from = -1
	creator_carry_color = _creator_model_color(model)
	creator_carry_grip = Vector2.ZERO
	creator_carry_grab = 0
	_move_creator_carry(pointer_pos)

## Picks a car already on the board up under the finger, the way the strip hands a new one
## over: it comes off the board so its own squares stop being in the way, keeps the colour it
## wore, and is carried under the finger - holding it by `pointer_pos`, so it does not jump - until
## it is let go. A touch that lets go without moving is only a tap, and `_finish_creator_carry`
## puts the car straight back and picks it.
func _creator_lift_block(index: int, pointer_pos: Vector2) -> void:
	if index < 0 or index >= current_blocks.size():
		return
	var block: Dictionary = current_blocks[index]
	var viewport := get_viewport_rect().size
	var board: Rect2 = _creator_rects(viewport)["board"]
	var cell_size := board.size.x / float(BOARD_SIZE)
	var middle := _creator_cell_span(board, cell_size, block).get_center()
	var colour := str(block_colors[index]) if index < block_colors.size() else ""
	# the square of the car under the finger: it is the square that goes under the finger when
	# the car is set down again, so the car follows the hand rather than its own middle
	var grabbed := (pointer_pos - board.position) / cell_size
	var length := int(block["length"])
	var grab := 0
	if bool(block["horizontal"]):
		grab = clampi(int(floor(grabbed.x)) - int(block["col"]), 0, length - 1)
	else:
		grab = clampi(int(floor(grabbed.y)) - int(block["row"]), 0, length - 1)
	creator_carrying = true
	creator_carry_block = block
	creator_carry_from = index
	creator_carry_color = colour if not colour.is_empty() else _creator_model_color(block)
	creator_carry_grip = pointer_pos - middle
	creator_carry_grab = grab
	current_blocks.remove_at(index)
	# the rest of the traffic keeps the colours it wore while one of its number is in the air
	if index < block_colors.size():
		block_colors.remove_at(index)
	if index < block_shades.size():
		block_shades.remove_at(index)
	creator_selected = -1
	_creator_say("")
	_move_creator_carry(pointer_pos)

## The car in hand squared up over `cell` as it would be set down: at the square under the
## finger, with a goal car kept on its own lane whatever row or column the finger is in.
func _creator_aimed_block(block: Dictionary, cell: Vector2i) -> Dictionary:
	var aimed: Dictionary = block.duplicate()
	aimed["row"] = cell.y
	aimed["col"] = cell.x
	if PuzzleRules.is_target(aimed):
		if bool(aimed["horizontal"]):
			aimed["row"] = PuzzleRules.EXIT_ROW
		else:
			aimed["col"] = PuzzleRules.BOTTOM_EXIT_COL
	return aimed

## Carries the car in hand to where the finger is: the car itself rides under the finger
## unsnapped, while the board reads the square under the finger and whether the car would fit
## with the square it was taken hold of by beneath it - the squares it would snap to when it
## would, the squares it is over when it would not.
func _move_creator_carry(pointer_pos: Vector2) -> void:
	creator_carry_position = pointer_pos
	creator_carry_cell = Vector2i(-1, -1)
	creator_carry_anchor = -1
	creator_carry_span = Rect2()
	var viewport := get_viewport_rect().size
	var board: Rect2 = _creator_rects(viewport)["board"]
	var cell_size := board.size.x / float(BOARD_SIZE)
	# nothing about the car in hand is squared to the grid until it is let go, and the draw of it
	# is where the finger took hold of it - not the middle - so it follows the hand exactly
	var held_span := Vector2(float(creator_carry_block["length"]), 1.0) if bool(creator_carry_block["horizontal"]) else Vector2(1.0, float(creator_carry_block["length"]))
	var ghost_centre := creator_carry_position - creator_carry_grip
	creator_carry_ghost = Rect2(ghost_centre - held_span * cell_size * 0.5, held_span * cell_size)
	if not board.has_point(creator_carry_position):
		queue_redraw()
		return
	var offset := (creator_carry_position - board.position) / cell_size
	var cell := Vector2i(clampi(int(floor(offset.x)), 0, BOARD_SIZE - 1), clampi(int(floor(offset.y)), 0, BOARD_SIZE - 1))
	creator_carry_cell = cell
	var probe := _creator_aimed_block(creator_carry_block, cell)
	var anchor_value := _creator_anchor_for(probe, cell, creator_carry_grab)
	creator_carry_anchor = anchor_value
	if anchor_value >= 0:
		PuzzleRules.set_anchor(probe, anchor_value)
	else:
		# no room for it: the car still squares up on the board under the finger, as far in as
		# it will go, so the squares it cannot have are the ones that show red
		var length := int(probe["length"])
		var last := BOARD_SIZE - length - (1 if PuzzleRules.is_target(probe) else 0)
		var at := cell.x if bool(probe["horizontal"]) else cell.y
		var want := clampi(at - creator_carry_grab, 0, maxi(0, last))
		if bool(probe["horizontal"]):
			probe["col"] = want
		else:
			probe["row"] = want
	creator_carry_span = _creator_cell_span(board, cell_size, probe)
	queue_redraw()

## The squares a car takes on the board, in screen space.
func _creator_cell_span(board: Rect2, cell_size: float, block: Dictionary) -> Rect2:
	var cell_pos := Vector2(float(block["col"]), float(block["row"]))
	var span := Vector2(float(block["length"]), 1.0) if bool(block["horizontal"]) else Vector2(1.0, float(block["length"]))
	return Rect2(board.position + cell_pos * cell_size, span * cell_size)

## Lets go of a carried car at `pointer_pos`. A car lifted off the board that was only tapped goes
## straight back where it was and is picked; one carried off the board is taken off the draft.
## Otherwise the car snaps into the squares it was held over, but only when the finger is over
## the board and they will take it: a square with no room for it refuses it, and a car that was
## already on the board goes back where it came from when it cannot land. A car from the strip
## let go off the board is simply put away.
func _finish_creator_carry(pointer_pos: Vector2) -> void:
	_move_creator_carry(pointer_pos)
	var block := creator_carry_block
	var from := creator_carry_from
	var cell := creator_carry_cell
	var anchor_value := creator_carry_anchor
	creator_carrying = false
	creator_carry_block = {}
	creator_carry_from = -1
	creator_carry_color = ""
	creator_carry_grip = Vector2.ZERO
	creator_carry_grab = 0
	creator_carry_cell = Vector2i(-1, -1)
	creator_carry_anchor = -1
	creator_carry_span = Rect2()
	creator_carry_ghost = Rect2()
	if from >= 0 and pointer_origin.distance_to(pointer_pos) < 14.0:
		# a tap on a car that was already on the board picks it, the way it always did
		_creator_put_back(block, from)
		_creator_say("")
		play_sfx("press")
		queue_redraw()
		return
	if cell.x >= 0 and anchor_value >= 0:
		var placed := _creator_aimed_block(block, cell)
		# a piece from the strip is set down in the colour it was picked up in, so the long
		# four-square van stays the white bus the strip showed instead of taking whatever colour
		# the board's traffic left free
		if from < 0 and not PuzzleRules.is_taxi(placed):
			placed["color"] = _creator_model_color(block)
		PuzzleRules.set_anchor(placed, anchor_value)
		current_blocks.append(placed)
		creator_selected = current_blocks.size() - 1
		_assign_block_colors()
		_creator_say("")
		play_sfx("swipe")
		queue_redraw()
		return
	if from >= 0:
		if cell.x < 0:
			# carried off the board: taken off the draft, unless it is a goal car, which
			# belongs to the ruleset and is only ever slid along its lane
			if PuzzleRules.is_target(block):
				_creator_put_back(block, from)
				_creator_say("GOAL CARS CANNOT BE REMOVED", true)
				play_sfx("error")
			else:
				creator_selected = -1
				_assign_block_colors()
				_creator_say("CAR REMOVED")
				play_sfx("press")
			queue_redraw()
			return
		_creator_put_back(block, from)
		_creator_say("NO ROOM THERE", true)
		play_sfx("error")
		queue_redraw()
		return
	if cell.x >= 0:
		_creator_say("NO ROOM THERE", true)
		play_sfx("error")
	queue_redraw()

## Puts a car that was lifted off the board back on the squares it came from, picked again.
func _creator_put_back(block: Dictionary, from: int) -> void:
	current_blocks.insert(clampi(from, 0, current_blocks.size()), block)
	creator_selected = clampi(from, 0, current_blocks.size() - 1)
	_assign_block_colors()

## Letting go in the creator: a carried car is set down where it was let go, the strip and the
## pages settle on what a swipe was heading for, and a touch that barely moved is a tap on the
## board, the strip or one of the controls.
func _creator_pointer_up(pointer_pos: Vector2) -> void:
	if creator_saved_open:
		if pointer_origin.distance_to(pointer_pos) < 14.0:
			_handle_creator_tap(pointer_pos)
		return
	if creator_carrying:
		_finish_creator_carry(pointer_pos)
		return
	if creator_strip_active:
		creator_strip_active = false
		var pressed := creator_strip_press
		creator_strip_press = ""
		if creator_strip_scrolling:
			creator_strip_scrolling = false
			_settle_creator_strip()
		elif pointer_origin.distance_to(pointer_pos) < 14.0 and not pressed.is_empty():
			_creator_pick_brush(pressed)
		return
	_end_creator_swipe(pointer_pos)
	if pointer_origin.distance_to(pointer_pos) < 14.0:
		_handle_creator_tap(pointer_pos)

## Tapping the board: a square with nothing on it lets the selection go. Cars are picked and
## moved by touching them, which lifts them off the board (`_creator_lift_block`); new cars
## are dragged onto the board from the strip of pieces.
func _creator_tap_board(pointer_pos: Vector2, board: Rect2) -> void:
	var index := _block_at_position(pointer_pos, board)
	if index >= 0:
		creator_selected = index
		_creator_say("")
		play_sfx("press")
		return
	if creator_selected >= 0:
		creator_selected = -1
		_creator_say("")
		queue_redraw()

## The name a draft has before the player names it: the name of the saved level it was loaded
## from, or the next custom number for a new one.
func _creator_default_name() -> String:
	var entry := _saved_level_by_id(creator_editing_id)
	if not entry.is_empty():
		return str(entry.get("name", "CUSTOM"))
	return "CUSTOM %d" % _next_custom_id()

## What the draft would be saved as: the name the player gave it, or the automatic one.
func _creator_name() -> String:
	return creator_name if not creator_name.is_empty() else _creator_default_name()

## What a typed name comes out as: trimmed, upper case as the pixel font draws it, only the
## characters that font can draw, and at most CREATOR_NAME_LENGTH characters. Empty when
## nothing usable is left.
func _creator_name_from(value: String) -> String:
	var upper := value.strip_edges().to_upper()
	var kept := ""
	for index in range(upper.length()):
		var letter := upper[index]
		if not PIXEL_GLYPHS.has(letter):
			continue
		kept += letter
		if kept.length() >= CREATOR_NAME_LENGTH:
			break
	return kept.strip_edges()

## How many characters the name field itself lets through. On a phone that is none: Android
## keeps a hidden text box for the keyboard and gives it the name the field opened with, then
## its own length filter counts that old name as already typed, so the keyboard refuses
## everything after `limit - existing` characters. The cut is made by
## `_on_creator_name_changed` on every platform instead, and the field's own limit is left to
## the desktop where it behaves.
func _creator_name_field_limit() -> int:
	return 0 if OS.has_feature("mobile") else CREATOR_NAME_LENGTH

## The name field the keyboard types into: a bare text field with no box of its own, laid over
## the name plate in the header while the name is being edited. Focus opens the on-screen
## keyboard on a phone.
func _build_creator_name_field() -> void:
	name_field = LineEdit.new()
	name_field.name = "CreatorName"
	name_field.max_length = _creator_name_field_limit()
	name_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_field.select_all_on_focus = true
	name_field.virtual_keyboard_enabled = true
	name_field.virtual_keyboard_show_on_focus = true
	name_field.caret_blink = true
	name_field.visible = false
	for style in ["normal", "focus"]:
		name_field.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	for colour in ["font_color", "font_selected_color", "font_uneditable_color", "caret_color"]:
		name_field.add_theme_color_override(colour, Color("#0b2420"))
	name_field.add_theme_color_override("selection_color", Color("#ffffff", 0.45))
	name_field.text_changed.connect(_on_creator_name_changed)
	name_field.text_submitted.connect(_on_creator_name_submitted)
	name_field.focus_exited.connect(_finish_creator_rename)
	add_child(name_field)

## Holds the name field to CREATOR_NAME_LENGTH characters as they are typed, keeping the caret
## where the player was putting it. This is the cut that counts on a phone, where the field's
## own limit is off (see `_creator_name_field_limit`).
func _on_creator_name_changed(value: String) -> void:
	if name_field == null or creator_name_changing or value.length() <= CREATOR_NAME_LENGTH:
		return
	var caret := name_field.caret_column
	creator_name_changing = true
	name_field.text = value.left(CREATOR_NAME_LENGTH)
	name_field.caret_column = mini(caret, CREATOR_NAME_LENGTH)
	creator_name_changing = false

## Lays the name field over the name plate for whatever size the screen is just now.
func _place_creator_name_field() -> void:
	var plate: Rect2 = _creator_rects(get_viewport_rect().size)["name"]
	var inset := plate.size.y * 0.12
	name_field.position = plate.position + Vector2(inset, 0.0)
	name_field.size = Vector2(plate.size.x - inset * 2.0, plate.size.y)
	name_field.add_theme_font_size_override("font_size", int(plate.size.y * 0.42))

## The on-screen keyboard resizes the window when it opens, and with it the name plate the
## field stands over, so the field follows the plate for as long as it is being typed into.
func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and creator_renaming:
		_place_creator_name_field()

## Starts renaming the draft: the name field is laid over the name plate, filled with the name
## the draft has now and given the keyboard's focus.
func _begin_creator_rename() -> void:
	if name_field == null or creator_renaming:
		return
	creator_renaming = true
	_place_creator_name_field()
	name_field.text = _creator_name()
	name_field.visible = true
	name_field.grab_focus()
	play_sfx("press")
	queue_redraw()

## Takes the name the field holds and closes the field. An empty name - or one with nothing the
## pixel font can draw in it - is refused, and the draft keeps the name it had.
func _finish_creator_rename() -> void:
	if not creator_renaming:
		return
	creator_renaming = false
	var cleaned := _creator_name_from(name_field.text if name_field != null else "")
	if name_field != null:
		name_field.visible = false
		if name_field.has_focus():
			name_field.release_focus()
	if cleaned.is_empty():
		_creator_say("A LEVEL NEEDS A NAME", true)
	else:
		creator_name = cleaned
		_creator_say("")
	queue_redraw()

func _on_creator_name_submitted(value: String) -> void:
	if name_field != null:
		name_field.text = value
	_finish_creator_rename()

## The draft as a level in the same shape the worlds' levels have.
func creator_level() -> Dictionary:
	return {"name": _creator_name(), "par": 0, "blocks": current_blocks.duplicate(true)}

## Tests the draft the way a world's levels are tested: the layout has to obey the ruleset, and
## the search has to find the goal cars a way out. Returns
## `{"valid", "error", "solvable", "par", "limited"}`; `limited` means the search hit
## CREATOR_SEARCH_STATES without an answer either way, which is not the same as no solution.
func creator_check() -> Dictionary:
	var setting := _creator_rule()
	var level := creator_level()
	var error := PuzzleSolver.validate(level, setting)
	if not error.is_empty():
		return {"valid": false, "error": error, "solvable": false, "par": 0, "limited": false}
	var result := PuzzleSolver.solve(level, setting, true, CREATOR_SEARCH_STATES)
	var solved := bool(result["solvable"])
	return {
		"valid": true,
		"error": "",
		"solvable": solved,
		"par": result["solution"].size() if solved else 0,
		"limited": bool(result.get("limited", false)),
	}

## Checks the draft and keeps it with the other saved levels when it has a solution, so every
## custom level the player can pick again is one the solver has proved solvable. A draft that
## was loaded from the saved list is updated in place; anything else becomes a new level.
func creator_save() -> Dictionary:
	var check := creator_check()
	check["saved"] = false
	check["name"] = _creator_name()
	if not bool(check["valid"]):
		_creator_say(str(check["error"]).to_upper(), true)
		queue_redraw()
		return check
	if not bool(check["solvable"]):
		_creator_say("TOO HARD TO CHECK - NOT SAVED" if bool(check["limited"]) else "NO SOLUTION - NOT SAVED", true)
		queue_redraw()
		return check
	var par := int(check["par"])
	var entry := _saved_level_by_id(creator_editing_id)
	if entry.is_empty():
		var id := _next_custom_id()
		var name_text := creator_name if not creator_name.is_empty() else "CUSTOM %d" % id
		entry = {"id": id, "name": name_text, "ruleset": creator_ruleset, "par": par, "blocks": current_blocks.duplicate(true)}
		custom_levels.append(entry)
		creator_editing_id = id
	else:
		entry["name"] = _creator_name()
		entry["ruleset"] = creator_ruleset
		entry["par"] = par
		entry["blocks"] = current_blocks.duplicate(true)
	check["name"] = str(entry["name"])
	check["saved"] = true
	_save_custom_levels()
	_creator_say("SAVED")
	play_sfx("select")
	queue_redraw()
	return check

## Tries the draft out on the level screen. A layout that breaks the ruleset cannot be played
## at all; one that is sound but has no solution the search could find inside its budget is
## still playable, only without a par to score against.
func _creator_play() -> void:
	var check := creator_check()
	if not bool(check["valid"]):
		_creator_say(str(check["error"]).to_upper(), true)
		queue_redraw()
		return
	play_sfx("select")
	play_custom_level({"name": _creator_name(), "par": int(check["par"]), "blocks": current_blocks.duplicate(true)}, creator_ruleset)

## Opens a custom level for a test run. The world the ruleset belongs to lends it its look, its
## rules and its music, but the run is kept out of the player's progress: no stars, no unlocks,
## and the way back is the creator rather than a level list.
func play_custom_level(level: Dictionary, ruleset: int) -> void:
	custom_play = true
	custom_par = int(level.get("par", 0))
	custom_name = str(level.get("name", "CUSTOM"))
	custom_blocks_start = (level.get("blocks", []) as Array).duplicate(true)
	creator_ruleset = clampi(ruleset, 0, worlds.size() - 1)
	world_index = creator_ruleset
	screen = "game"
	_update_music()
	_begin_level(level.get("blocks", []), true)

## Puts the creator - and the draft, under its own ruleset's look and music - back on screen.
func _leave_custom_play() -> void:
	custom_play = false
	custom_par = 0
	creator_selected = -1
	creator_message = ""
	creator_message_bad = false
	screen = "creator"
	_creator_ready()
	_update_music()
	queue_redraw()

## What a tap on the creator screen does: the overlay while it is up, the action buttons, or
## the board itself. The strip of pieces answers its own taps, since a touch there is also the
## start of a drag of the strip or of a car out of it.
func _handle_creator_tap(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if creator_saved_open:
		_handle_creator_saved_tap(pointer_pos, viewport)
		return
	var rects := _creator_rects(viewport)
	if (rects["back"] as Rect2).has_point(pointer_pos):
		play_sfx("press")
		_leave_creator()
		return
	if (rects["name"] as Rect2).has_point(pointer_pos):
		_begin_creator_rename()
		return
	for key in ["play", "save", "saved"]:
		if (rects[str(key)] as Rect2).has_point(pointer_pos):
			_creator_action(str(key))
			return
	if (rects["board"] as Rect2).has_point(pointer_pos):
		_creator_tap_board(pointer_pos, rects["board"])

func _creator_action(key: String) -> void:
	match key:
		"play":
			_creator_play()
		"save":
			creator_save()
		"saved":
			play_sfx("press")
			creator_saved_open = true
			creator_saved_message = ""
			_creator_clamp_saved_page()
			queue_redraw()

## What a tap on the saved-levels card does: the page buttons, DONE, one of the rows' PLAY,
## LOAD and DEL, or - off the card - putting it away. A level built under a world that is still
## locked - which only an old or hand-made file can hold - can be neither loaded nor played
## until its world is open, and the card says so.
func _handle_creator_saved_tap(pointer_pos: Vector2, viewport: Vector2) -> void:
	var layout := _creator_saved_rows(viewport)
	if (layout["prev"] as Rect2).has_point(pointer_pos):
		creator_saved_message = ""
		if creator_saved_page > 0:
			creator_saved_page -= 1
			play_sfx("swipe")
		queue_redraw()
		return
	if (layout["next"] as Rect2).has_point(pointer_pos):
		creator_saved_message = ""
		if creator_saved_page < _creator_saved_page_count() - 1:
			creator_saved_page += 1
			play_sfx("swipe")
		queue_redraw()
		return
	if (layout["done"] as Rect2).has_point(pointer_pos):
		play_sfx("press")
		creator_saved_open = false
		creator_saved_message = ""
		queue_redraw()
		return
	for entry: Dictionary in layout["rows"]:
		var index := int(entry["index"])
		if index < 0 or index >= custom_levels.size():
			continue
		var saved: Dictionary = custom_levels[index]
		var ruleset := clampi(int(saved.get("ruleset", 0)), 0, worlds.size() - 1)
		var locked := not _creator_ruleset_open(ruleset)
		if (entry["play"] as Rect2).has_point(pointer_pos):
			if locked:
				creator_saved_message = "FINISH %s FIRST" % str(worlds[ruleset]["name"])
				play_sfx("press")
				queue_redraw()
				return
			_creator_play_saved(saved)
			return
		if (entry["load"] as Rect2).has_point(pointer_pos):
			if locked:
				creator_saved_message = "FINISH %s FIRST" % str(worlds[ruleset]["name"])
				play_sfx("press")
				queue_redraw()
				return
			creator_load(saved)
			play_sfx("select")
			return
		if (entry["delete"] as Rect2).has_point(pointer_pos):
			creator_saved_message = ""
			creator_delete(int(saved.get("id", -1)))
			queue_redraw()
			return
	creator_saved_open = false
	creator_saved_message = ""
	queue_redraw()

## Plays a saved level straight away, leaving the editor on that level so the way back from the
## run is the board it was built on.
func _creator_play_saved(saved: Dictionary) -> void:
	creator_load(saved)
	play_sfx("select")
	play_custom_level({
		"name": str(saved.get("name", "CUSTOM")),
		"par": int(saved.get("par", 0)),
		"blocks": (saved.get("blocks", []) as Array).duplicate(true),
	}, creator_ruleset)

## Loads a saved custom level into the editor, under the ruleset it was built for.
func creator_load(entry: Dictionary) -> void:
	creator_editing_id = int(entry.get("id", -1))
	creator_ruleset = clampi(int(entry.get("ruleset", 0)), 0, worlds.size() - 1)
	world_index = creator_ruleset
	creator_blocks = _custom_blocks_from(entry.get("blocks", []))
	creator_name = str(entry.get("name", ""))
	creator_selected = -1
	creator_taxi = false
	creator_length = 2
	creator_horizontal = true
	creator_saved_open = false
	creator_saved_message = ""
	creator_message = ""
	creator_message_bad = false
	_creator_ready()
	_creator_sync_goals()
	_assign_block_colors()
	_update_music()
	queue_redraw()

## Takes a saved level off the list and out of the file.
func creator_delete(id: int) -> void:
	for index in range(custom_levels.size()):
		if int(custom_levels[index].get("id", -1)) == id:
			custom_levels.remove_at(index)
			if creator_editing_id == id:
				creator_editing_id = -1
			_save_custom_levels()
			play_sfx("press")
			_creator_clamp_saved_page()
			return

func _saved_level_by_id(id: int) -> Dictionary:
	if id < 0:
		return {}
	for entry in custom_levels:
		if int(entry.get("id", -1)) == id:
			return entry
	return {}

func _next_custom_id() -> int:
	var highest := 0
	for entry in custom_levels:
		highest = maxi(highest, int(entry.get("id", 0)))
	return highest + 1

func _creator_saved_page_count() -> int:
	return maxi(1, int(ceilf(float(custom_levels.size()) / float(CREATOR_SAVED_PER_PAGE))))

func _creator_clamp_saved_page() -> void:
	creator_saved_page = clampi(creator_saved_page, 0, _creator_saved_page_count() - 1)

## Reads the saved custom levels back. The file is the player's own and may be missing, empty
## or edited, so anything unreadable is skipped rather than bringing the game down.
func _load_custom_levels() -> void:
	custom_levels.clear()
	if not FileAccess.file_exists(custom_levels_path):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(custom_levels_path))
	if not (data is Dictionary):
		return
	var entries: Variant = (data as Dictionary).get("levels", [])
	if not (entries is Array):
		return
	for raw in entries:
		if not (raw is Dictionary):
			continue
		var entry: Dictionary = raw
		var blocks := _custom_blocks_from(entry.get("blocks", []))
		if blocks.is_empty():
			continue
		var name_text := _creator_name_from(str(entry.get("name", "")))
		if name_text.is_empty():
			name_text = "CUSTOM"
		custom_levels.append({
			"id": int(entry.get("id", custom_levels.size() + 1)),
			"name": name_text,
			"ruleset": clampi(int(entry.get("ruleset", 0)), 0, worlds.size() - 1),
			"par": int(entry.get("par", 0)),
			"blocks": blocks,
		})

func _save_custom_levels() -> void:
	var entries: Array = []
	for entry in custom_levels:
		entries.append({
			"id": int(entry.get("id", 0)),
			"name": str(entry.get("name", "CUSTOM")),
			"ruleset": int(entry.get("ruleset", 0)),
			"par": int(entry.get("par", 0)),
			"blocks": entry.get("blocks", []),
		})
	var file := FileAccess.open(custom_levels_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not save custom levels: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({"levels": entries}, "\t"))
	file.close()

## Raw JSON blocks back as level blocks: JSON has no integers, so every number is put back the
## way the rules and the solver expect to read it.
func _custom_blocks_from(raw: Variant) -> Array:
	var blocks: Array = []
	if not (raw is Array):
		return blocks
	for item in raw:
		if not (item is Dictionary):
			continue
		var data: Dictionary = item
		var block := {
			"row": int(data.get("row", 0)),
			"col": int(data.get("col", 0)),
			"length": int(data.get("length", 2)),
			"horizontal": bool(data.get("horizontal", true)),
		}
		if bool(data.get("target", false)):
			block["target"] = true
		if bool(data.get("taxi", false)):
			block["taxi"] = true
		var colour := str(data.get("color", ""))
		if not colour.is_empty():
			block["color"] = colour
		blocks.append(block)
	return blocks

## Where everything on the creator screen sits: the back button and the level's name plate at
## the top, the board under them, and under the board the status line, the strip of pieces,
## the row of actions - **PLAY**, **SAVE** and **SAVED** - and the page dots at the very foot
## of the screen. The board takes whatever room the rest leaves it, so it is as big as the
## screen allows. The top row and the foot keep inside the screen's safe area, clear of a
## notch above and a home indicator below (`safe_area`). The strip is a plate the length of
## the board; the piece cards lie along it from its left edge, scrolled by
## `creator_strip_scroll`, and are cut by its edges where the scroll takes them. `keys` lays
## the strip out for another page of the carousel than the one in use; empty means the page in
## use.
func _creator_rects(viewport: Vector2, keys: Array = []) -> Dictionary:
	var margin := viewport.x * 0.045
	var width := viewport.x - margin * 2.0
	var gap := viewport.x * 0.012
	var row_height := viewport.y * 0.052
	var back := _back_button_rect(viewport)
	var rects := {"back": back}
	var name_left := back.end.x + viewport.x * 0.03
	rects["name"] = Rect2(Vector2(name_left, back.position.y), Vector2(viewport.x - margin - name_left, back.size.y))

	# the page dots sit at the foot of the screen with the row of three actions just over
	# them, the strip of pieces over the actions and the status line over the strip
	var bottom := safe_area(viewport).end.y - margin
	var dots_height := viewport.y * 0.028
	var dots_top := bottom - dots_height
	rects["dots"] = Rect2(Vector2(margin, dots_top), Vector2(width, dots_height))
	var action_top := dots_top - gap - row_height
	var action_width := (width - gap * 2.0) / 3.0
	for slot in range(3):
		var key: String = ["play", "save", "saved"][slot]
		rects[key] = Rect2(Vector2(margin + float(slot) * (action_width + gap), action_top), Vector2(action_width, row_height))
	var strip_height := viewport.y * CREATOR_STRIP_HEIGHT
	var strip_top := action_top - gap - strip_height
	var status_height := viewport.y * 0.034
	var status_top := strip_top - gap - status_height
	rects["status"] = Rect2(Vector2(margin, status_top), Vector2(width, status_height))

	# the board sits at the foot of the room left for it, leaving the strip over it for the
	# world's fronts and props to stand in at the size they do on the level itself
	var board_top := back.end.y + viewport.y * 0.03
	var board_bottom := status_top - viewport.y * 0.02
	var fronts_room := minf(viewport.y * CREATOR_FRONT_ROOM, maxf(0.0, board_bottom - board_top - 240.0))
	var board_size := maxf(minf(width, board_bottom - board_top - fronts_room), 240.0)
	var board := Rect2(Vector2((viewport.x - board_size) * 0.5, board_top + maxf(0.0, board_bottom - board_top - board_size)), Vector2.ONE * board_size)
	rects["board"] = board

	# the strip is a plate the length of the board, so no piece ever scrolls out past the
	# board's own edges: each piece takes only the room it needs along the inside of it, with a
	# gap of its own grid between it and the next, and the row is centred while it all fits
	var strip := Rect2(Vector2(board.position.x, strip_top), Vector2(board.size.x, strip_height))
	rects["strip"] = strip
	var pad := strip.size.y * CREATOR_STRIP_PAD
	var cell := _creator_strip_cell(strip)
	var spacing := cell * CREATOR_STRIP_GAP
	var palette: Array = keys if not keys.is_empty() else _creator_palette_keys()
	var content := spacing * float(maxi(0, palette.size() - 1))
	for key in palette:
		content += _creator_model_span(_creator_model_for(str(key))).x * cell
	var cursor := strip.position.x + maxf(pad, (strip.size.x - content) * 0.5) - creator_strip_scroll
	var middle := strip.get_center().y
	for key in palette:
		var palette_size: Vector2 = _creator_model_span(_creator_model_for(str(key))) * cell
		rects[str(key)] = Rect2(Vector2(cursor, middle - palette_size.y * 0.5), palette_size)
		cursor += palette_size.x + spacing
	return rects

## The creator screen is a carousel of pages, one per world the draft may be built for: the
## page in use and any finished neighbour a swipe is bringing in (or carrying out) slide past
## each other, each in its own world's clothes. A world that has not been finished has no page
## at all, so a swipe toward it drags the page a sliver and springs back. A car in hand rides
## over everything, and the page dots and the saved-levels card stand still over the carousel.
func _draw_creator(viewport: Vector2) -> void:
	for index in range(worlds.size()):
		if not _creator_ruleset_open(index):
			continue
		var offset := (float(index) - creator_scroll) * viewport.x
		if absf(offset) >= viewport.x:
			continue
		_draw_creator_page(index, viewport, offset)
	if creator_carrying:
		_draw_creator_carry(viewport)
	_draw_creator_dots(viewport)
	if creator_saved_open:
		_draw_creator_saved(viewport)

## One world's page of the creator, drawn `offset` pixels across from the middle of the
## screen. A page that is not the one in use is a preview of what the draft would become under
## that world's rules (`_creator_blocks_for`), dressed in that world's own look and palette.
func _draw_creator_page(index: int, viewport: Vector2, offset: float) -> void:
	var active := index == creator_ruleset
	var saved_world := world_index
	var saved_blocks := current_blocks
	# the preview's colours are built in place, so the page in use needs its own copy kept
	var saved_colors := block_colors.duplicate()
	var saved_shades := block_shades.duplicate()
	world_index = index
	if not active:
		current_blocks = _creator_blocks_for(index)
		_assign_block_colors()
	var keys := _creator_palette_keys_for(rule() != PuzzleRules.RULE_CLASSIC)
	var rects := _creator_rects(viewport, keys)
	var board: Rect2 = rects["board"]
	var cell_size := board.size.x / float(BOARD_SIZE)
	draw_set_transform(Vector2(offset, 0.0), 0.0, Vector2.ONE)
	# the page's ground and lanes stop at the edges of the page itself: the game runs them out
	# to the screen, but a page of the carousel owns only its own strip of the screen, with
	# another page either side of it while they slide
	_draw_play_ground(viewport, board, cell_size, true)
	_draw_road(board, cell_size, true)
	# the world's fronts stand in the strip above the editor's board, with its props in the
	# gaps between them, the same scenery the level itself is dressed in - kept inside the
	# page's own strip, so nothing overhangs onto the page sliding in beside it
	_draw_city_fronts(viewport, board, cell_size, true)
	for block_index in range(current_blocks.size()):
		_draw_block(board, cell_size, block_index, current_blocks[block_index])
	if active:
		_draw_creator_selection(board, cell_size)
	_draw_creator_header(rects)
	_draw_creator_actions(rects)
	_draw_creator_status(viewport, rects, creator_message if active else "", active and creator_message_bad)
	_draw_creator_palette(rects, keys)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	current_blocks = saved_blocks
	block_colors = saved_colors
	block_shades = saved_shades
	world_index = saved_world

## How far the creator's dots have travelled: clamped to the pages the swipe can actually
## turn to, so a swipe against a world that is still shut leaves the dot where it is instead
## of lapping over the next dot with the sliver the pages give.
func _creator_dot_scroll() -> float:
	var bounds := _creator_swipe_bounds()
	return clampf(creator_scroll, float(bounds[0]), float(bounds[1]))

## The page dots, in the map's own ink so they read against the world's ground, standing still
## at the foot of the screen while the pages slide underneath.
func _draw_creator_dots(viewport: Vector2) -> void:
	var dots: Rect2 = _creator_rects(viewport)["dots"]
	_draw_page_dots(viewport, worlds.size(), _creator_dot_scroll(), creator_scroll_dir, dots.get_center().y, Color(CITY_INK, 0.3), CITY_INK)

## The car in hand while it is carried out of the strip: the car rides fluidly under the
## finger, unsnapped, all the way until it is let go, while the squares it would snap onto are
## lit on the board - green where the board will take it, red where it will not.
func _draw_creator_carry(viewport: Vector2) -> void:
	var block := creator_carry_block
	if block.is_empty():
		return
	var board: Rect2 = _creator_rects(viewport)["board"]
	var cell_size := board.size.x / float(BOARD_SIZE)
	var over_board := creator_carry_cell.x >= 0
	var legal := over_board and creator_carry_anchor >= 0
	var lit := creator_carry_span.grow(-cell_size * 0.04)
	if over_board:
		draw_rect(lit, Color(ACCENT, 0.36) if legal else Color("#e0524a", 0.32))
	var colour := creator_carry_color if not creator_carry_color.is_empty() else _creator_model_color(block)
	_draw_creator_model(creator_carry_ghost, block, colour, 0.9)
	# the frame goes over the car, so the squares it would snap to stay lit all round it
	if over_board:
		draw_rect(lit, Color("#ffffff", 0.95) if legal else Color("#ffb3ad", 0.95), false, maxf(2.0, cell_size * 0.06))

## The car the editor's actions would act on, ringed in white and teal so it is clear what
## ROTATE and DELETE are about.
func _draw_creator_selection(board: Rect2, cell_size: float) -> void:
	if creator_selected < 0 or creator_selected >= current_blocks.size():
		return
	var block: Dictionary = current_blocks[creator_selected]
	var cell_pos := Vector2(float(block["col"]), float(block["row"]))
	var span := Vector2(float(block["length"]), 1.0) if bool(block["horizontal"]) else Vector2(1.0, float(block["length"]))
	var rect := Rect2(board.position + cell_pos * cell_size, span * cell_size)
	draw_rect(rect.grow(-cell_size * 0.06), Color("#ffffff", 0.95), false, maxf(2.0, cell_size * 0.05))
	draw_rect(rect.grow(-cell_size * 0.14), Color("#53ddbf", 0.9), false, maxf(1.5, cell_size * 0.025))

## The back button and the level's name plate, on the line of the button. The plate is the
## level's name, and tapping it opens the keyboard to rename the level; while the name is being
## typed the plate carries the accent colour and the name field sits over it, drawing the
## letters.
func _draw_creator_header(rects: Dictionary) -> void:
	var back: Rect2 = rects["back"]
	_draw_road_button(back)
	_draw_pixel_icon(CLOSE_ICON, back, CLOSE_RED)
	var plate: Rect2 = rects["name"]
	if creator_renaming:
		_draw_road_button(plate, ACCENT, ACCENT.darkened(0.45))
		return
	_draw_road_button(plate)
	_draw_pixel_text_in(_creator_name(), plate, _play_ink())

## What the editor is telling the player: why the last thing they tried did not happen. The
## status line stays blank until there is something to say, and a page only being previewed
## says nothing of the page in use's messages.
func _draw_creator_status(viewport: Vector2, rects: Dictionary, message: String, bad: bool) -> void:
	if message.is_empty():
		return
	var rect: Rect2 = rects["status"]
	var pixel := _pixel_fit(message, viewport.x * 0.0062, rect.size.x)
	var colour := Color("#7a1b1b") if bad else CITY_INK
	_draw_pixel_text_at_centre(message, rect.get_center().x, rect.get_center().y - float(GLYPH_HEIGHT) * pixel * 0.5, pixel, colour)

## The strip of pieces along the foot of the creator: one plate the length of the board with a
## card per car model along it - the three lengths lying across the board and lying down it,
## and the taxi's two ways in a world that has taxis - each drawn as the car itself, with the
## model in hand picked out in the accent colour. The models need no buttons of their own: the
## plate is the border round the whole strip, and its edge cuts off the cards scrolling out of
## it rather than letting them spill over the grass.
func _draw_creator_palette(rects: Dictionary, keys: Array) -> void:
	var strip: Rect2 = rects["strip"]
	_draw_road_surface(strip, strip.size.y * 0.3, maxf(2.0, strip.size.y * 0.07))
	var inside := strip.grow(-maxf(2.0, strip.size.y * 0.07))
	var cell := _creator_strip_cell(strip)
	for key in keys:
		var part_key := str(key)
		var model_rect: Rect2 = rects[part_key]
		if not model_rect.intersects(inside):
			continue
		var model := _creator_model_for(part_key)
		if model.is_empty():
			continue
		if _creator_brush_active(part_key):
			var lit := model_rect.grow(cell * 0.22).intersection(inside)
			if lit.size.x > 1.0 and lit.size.y > 1.0:
				draw_colored_polygon(_rounded_rect_points(lit, minf(lit.size.x, lit.size.y) * 0.28), ACCENT)
		_draw_creator_model(model_rect, model, _creator_model_color(model), 1.0, inside)

## One car drawn for the editor - a piece on the strip or the car in hand - from the sprite of
## its kind, way round and colour, without the board's own blocks behind it. Given `clip`, the
## part of the car outside it is left out rather than drawn: a model half scrolled out of the
## strip is cut off at the plate's edge, not squashed to fit inside it.
func _draw_creator_model(cell: Rect2, block: Dictionary, color: String, alpha: float, clip := Rect2()) -> void:
	var texture: Texture2D = vehicle_textures.get(_vehicle_key_for(block, color))
	var pad := Vector2.ONE * VEHICLE_INSET
	var whole := Rect2(cell.position + pad, cell.size - pad * 2.0)
	var cropping := clip.size.x > 0.0 and clip.size.y > 0.0 and not clip.encloses(whole)
	var face := whole.intersection(clip) if cropping else whole
	if face.size.x <= 0.0 or face.size.y <= 0.0:
		return
	if texture == null:
		draw_rect(face, Color("#8fb7d6", alpha))
		return
	if cropping:
		var source := Vector2(float(texture.get_width()), float(texture.get_height()))
		var from := (face.position - whole.position) / whole.size * source
		draw_texture_rect_region(texture, face, Rect2(from, face.size / whole.size * source), Color(1.0, 1.0, 1.0, alpha))
		return
	draw_texture_rect(texture, face, false, Color(1.0, 1.0, 1.0, alpha))

## Whether the brush the strip has selected is the model that card shows.
func _creator_brush_active(key: String) -> bool:
	var model := _creator_model_for(key)
	if model.is_empty():
		return false
	return int(model["length"]) == creator_length and bool(model["horizontal"]) == creator_horizontal and bool(model.get("taxi", false)) == creator_taxi

## The row of actions under the board: PLAY, SAVE and the saved-levels card.
func _draw_creator_actions(rects: Dictionary) -> void:
	var play: Rect2 = rects["play"]
	_draw_road_button(play, Color("#3f7fbf"), Color("#8fc4f5"))
	_draw_pixel_text_in("PLAY", play, Color("#0c1c2c"))
	var save: Rect2 = rects["save"]
	_draw_road_button(save, Color("#38b764"), Color("#a7e86b"))
	_draw_pixel_text_in("SAVE", save, Color("#10281a"))
	var saved: Rect2 = rects["saved"]
	_draw_road_button(saved, WIN_QUIET_FACE, WIN_QUIET_RIM)
	_draw_pixel_text_in("SAVED", saved, WIN_QUIET_INK)

## The card the saved custom levels are listed on, over the creator.
func _creator_saved_panel_rect(viewport: Vector2) -> Rect2:
	var width := minf(viewport.x * 0.88, viewport.y * 0.68)
	var height := viewport.y * 0.78
	return Rect2(Vector2((viewport.x - width) * 0.5, viewport.y * 0.11), Vector2(width, height))

## Where the saved-levels card's title, rows and page buttons sit, and where each row's PLAY,
## LOAD and DEL buttons are. Every slot is returned whether or not a saved level fills it, so
## drawing and hit-testing read the same rectangles.
func _creator_saved_rows(viewport: Vector2) -> Dictionary:
	var panel := _creator_saved_panel_rect(viewport)
	var inset := panel.size.x * 0.06
	var left := panel.position.x + inset
	var width := panel.size.x - inset * 2.0
	var title_top := panel.position.y + panel.size.y * 0.05
	var title_height := panel.size.y * 0.07
	var footer_height := panel.size.y * 0.095
	var footer_top := panel.end.y - panel.size.y * 0.045 - footer_height
	var list_top := title_top + title_height + panel.size.y * 0.035
	# a line between the list and the footer carries whatever the card has to say for itself
	var message_height := panel.size.y * 0.035
	var message_top := footer_top - panel.size.y * 0.015 - message_height
	var list_bottom := message_top - panel.size.y * 0.02
	var gap := panel.size.y * 0.018
	var row_height := (list_bottom - list_top - gap * float(CREATOR_SAVED_PER_PAGE - 1)) / float(CREATOR_SAVED_PER_PAGE)
	var start := creator_saved_page * CREATOR_SAVED_PER_PAGE
	var button_gap := width * 0.012
	var button_width := width * 0.17
	var rows: Array = []
	for slot in range(CREATOR_SAVED_PER_PAGE):
		var top := list_top + float(slot) * (row_height + gap)
		var row := Rect2(Vector2(left, top), Vector2(width, row_height))
		var button_height := row_height * 0.62
		var button_y := row.get_center().y - button_height * 0.5
		var play := Rect2(Vector2(row.end.x - width * 0.02 - button_width * 3.0 - button_gap * 2.0, button_y), Vector2(button_width, button_height))
		var load_rect := Rect2(Vector2(play.end.x + button_gap, button_y), Vector2(button_width, button_height))
		var delete_rect := Rect2(Vector2(load_rect.end.x + button_gap, button_y), Vector2(button_width, button_height))
		rows.append({
			"index": start + slot,
			"row": row,
			"play": play,
			"load": load_rect,
			"delete": delete_rect,
			"text_right": play.position.x - width * 0.025,
		})
	var done_width := width * 0.34
	var side_width := width * 0.24
	return {
		"panel": panel,
		"title_top": title_top,
		"rows": rows,
		"message": Rect2(Vector2(left, message_top), Vector2(width, message_height)),
		"prev": Rect2(Vector2(left, footer_top), Vector2(side_width, footer_height)),
		"done": Rect2(Vector2(panel.get_center().x - done_width * 0.5, footer_top), Vector2(done_width, footer_height)),
		"next": Rect2(Vector2(left + width - side_width, footer_top), Vector2(side_width, footer_height)),
	}

## The saved-levels card: one row per saved level with its name, its world and its par, and
## PLAY, LOAD and DEL beside them; a page of at most CREATOR_SAVED_PER_PAGE rows at a time.
func _draw_creator_saved(viewport: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport), Color("#06101a", 0.72))
	var layout := _creator_saved_rows(viewport)
	var panel: Rect2 = layout["panel"]
	_draw_road_surface(panel, panel.size.x * 0.07, maxf(3.0, panel.size.x * 0.012), Color("#101a26", 0.98), Color("#ffd9a8", 0.9))
	var title := "SAVED LEVELS"
	var title_pixel := _pixel_fit(title, panel.size.y * 0.055, panel.size.x * 0.6)
	_draw_pixel_text_at_centre(title, panel.get_center().x, float(layout["title_top"]), title_pixel, Color("#f7f1e4"))
	var shown := 0
	for entry: Dictionary in layout["rows"]:
		var index := int(entry["index"])
		if index < 0 or index >= custom_levels.size():
			continue
		shown += 1
		var saved: Dictionary = custom_levels[index]
		var row: Rect2 = entry["row"]
		_draw_road_surface(row, row.size.y * 0.16, maxf(2.0, row.size.y * 0.035), Color("#1b2935", 0.96), Color("#3d5468", 0.9))
		var save_name := str(saved.get("name", "CUSTOM")).to_upper()
		var text_left := row.position.x + row.size.x * 0.03
		var text_width := float(entry["text_right"]) - text_left
		var name_pixel := _pixel_fit(save_name, row.size.y * 0.26, text_width)
		_draw_pixel_text(save_name, text_left, row.position.y + row.size.y * 0.16, name_pixel, Color("#f7f1e4"))
		var world_index_saved := clampi(int(saved.get("ruleset", 0)), 0, worlds.size() - 1)
		var detail := "%s   PAR %d" % [str(worlds[world_index_saved]["name"]), int(saved.get("par", 0))]
		var detail_pixel := _pixel_fit(detail, row.size.y * 0.14, text_width)
		_draw_pixel_text(detail, text_left, row.position.y + row.size.y * 0.58, detail_pixel, Color("#9fb4c7"))
		_draw_road_button(entry["play"], Color("#38b764"), Color("#a7e86b"))
		_draw_pixel_text_in("PLAY", entry["play"], Color("#10281a"))
		_draw_road_button(entry["load"], WIN_QUIET_FACE, WIN_QUIET_RIM)
		_draw_pixel_text_in("LOAD", entry["load"], WIN_QUIET_INK)
		_draw_road_button(entry["delete"], Color("#8c3540"), Color("#d98a94"))
		_draw_pixel_text_in("DEL", entry["delete"], Color("#ffe9ec"))
	if shown == 0:
		var empty := "NO SAVED LEVELS YET"
		_draw_pixel_text_at_centre(empty, panel.get_center().x, panel.position.y + panel.size.y * 0.45, _pixel_fit(empty, panel.size.y * 0.045, panel.size.x * 0.7), Color("#9fb4c7"))
	if not creator_saved_message.is_empty():
		var message_rect: Rect2 = layout["message"]
		var message_pixel := _pixel_fit(creator_saved_message, message_rect.size.y * 0.8, message_rect.size.x)
		_draw_pixel_text_at_centre(creator_saved_message, message_rect.get_center().x, message_rect.get_center().y - float(GLYPH_HEIGHT) * message_pixel * 0.5, message_pixel, Color("#ffb37a"))
	var pages := _creator_saved_page_count()
	var page := clampi(creator_saved_page, 0, pages - 1)
	_draw_road_button(layout["prev"], WIN_QUIET_FACE, WIN_QUIET_RIM)
	_draw_pixel_text_in("PREV", layout["prev"], Color(WIN_QUIET_INK, 1.0 if page > 0 else 0.3))
	_draw_road_button(layout["done"], Color("#38b764"), Color("#a7e86b"))
	_draw_pixel_text_in("DONE", layout["done"], Color("#10281a"))
	_draw_road_button(layout["next"], WIN_QUIET_FACE, WIN_QUIET_RIM)
	_draw_pixel_text_in("NEXT", layout["next"], Color(WIN_QUIET_INK, 1.0 if page < pages - 1 else 0.3))

# --- input ------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pointer_down(event.position)
		else:
			_pointer_up(event.position)
	elif event is InputEventMouseMotion and pointer_active:
		_pointer_move(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_pointer_down(event.position)
		else:
			_pointer_up(event.position)
	elif event is InputEventScreenDrag and pointer_active:
		_pointer_move(event.position)

func _pointer_down(pointer_pos: Vector2) -> void:
	pointer_active = true
	pointer_origin = pointer_pos
	dragging_block = -1
	drag_pending = false
	if tutorial_open:
		# the tutorial holds the whole screen until it is answered
		return
	if settings_open:
		# the menu has the touch; nothing on the screen beneath it moves
		return
	if screen == "worlds":
		# catch the pages where they are; a page turn already under way lands first, so a
		# touch during it cannot drag the pages back the way they came
		if world_settle_tween != null and world_settle_tween.is_valid():
			_stop_world_settle()
			world_scroll = float(world_index)
		world_drag_start = world_scroll
		return
	if screen == "levels":
		# the same, for the pages of the street
		if level_settle_tween != null and level_settle_tween.is_valid():
			_stop_level_settle()
			level_scroll = float(level_page)
		level_drag_start = level_scroll
		_begin_dots_scrub(pointer_pos)
		return
	if screen == "creator":
		if creator_renaming:
			# a tap anywhere off the name field finishes the renaming, and does nothing else
			_finish_creator_rename()
			pointer_active = false
			return
		if creator_saved_open:
			return
		# a page turn already under way lands first, as on the world map, so a touch during
		# it cannot drag the pages back the way they came
		if creator_settle_tween != null and creator_settle_tween.is_valid():
			_stop_creator_settle()
			creator_scroll = float(creator_ruleset)
		_stop_creator_strip_settle()
		creator_drag_start = creator_scroll
		var rects := _creator_rects(get_viewport_rect().size)
		creator_strip_active = false
		creator_strip_press = ""
		if (rects["strip"] as Rect2).has_point(pointer_pos):
			# a touch on the strip of pieces drags the strip along, pulls a model out of it, or
			# - a tap - selects one; the board and the pages wait until it is let go
			creator_strip_active = true
			creator_strip_press = _creator_strip_card_at(pointer_pos, rects)
			creator_strip_origin = pointer_pos
			creator_strip_drag = creator_strip_scroll
			creator_strip_scrolling = false
			return
		var creator_board: Rect2 = rects["board"]
		if not creator_board.has_point(pointer_pos):
			# anywhere off the board - the name plate, the actions, the status, the margins -
			# is a swipe or a tap, not a pickup of a car
			return
		var grabbed := _block_at_position(pointer_pos, creator_board)
		if grabbed < 0:
			return
		# a car already on the board is picked up the way a model is pulled from the strip
		_creator_lift_block(grabbed, pointer_pos)
		return
	if screen != "game" or won or clearing or entering:
		return
	var board := _board_rect(get_viewport_rect().size)
	if not board.has_point(pointer_pos):
		return
	var index := _block_at_position(pointer_pos, board)
	if index < 0 or delivered.has(index):
		return
	if _moves_exhausted():
		# the budget is spent: the car will not budge, so taking hold of it answers with the
		# error sound instead
		play_sfx("error")
		return
	dragging_block = index
	drag_offset = 0.0
	drag_start_positions = PuzzleRules.start_positions(current_blocks)
	drag_delivered = delivered.duplicate()

func _pointer_move(pointer_pos: Vector2) -> void:
	if tutorial_open:
		return
	if settings_open:
		return
	if screen == "worlds":
		if pointer_active:
			_drag_world(pointer_pos)
		return
	if screen == "levels":
		if pointer_active:
			if dots_scrub:
				_move_dots_scrub(pointer_pos)
			else:
				_drag_level(pointer_pos)
		return
	if screen == "creator":
		if not pointer_active or creator_saved_open:
			return
		if creator_carrying:
			_move_creator_carry(pointer_pos)
		elif creator_strip_active:
			_drag_creator_strip(pointer_pos)
		else:
			_drag_creator(pointer_pos)
		return
	if dragging_block < 0 or won:
		return
	var board := _board_rect(get_viewport_rect().size)
	var cell_size := board.size.x / BOARD_SIZE
	var block: Dictionary = current_blocks[dragging_block]
	if PuzzleRules.is_taxi(block):
		# a taxi is driven, not pushed: a swipe along its lane sends it on its way
		var swipe := _drag_cells(pointer_pos, block, cell_size)
		if absf(swipe) >= TAXI_SWIPE and _drive_taxi(dragging_block, 1 if swipe > 0.0 else -1):
			dragging_block = -1
		return
	var horizontal := bool(block["horizontal"])
	var delta := pointer_pos.x - pointer_origin.x if horizontal else pointer_pos.y - pointer_origin.y
	var ahead := PuzzleRules.free_run(current_blocks, drag_start_positions, dragging_block, 1, drag_delivered)
	var behind := PuzzleRules.free_run(current_blocks, drag_start_positions, dragging_block, -1, drag_delivered)
	drag_offset = clampf(delta, -float(behind) * cell_size, float(ahead) * cell_size)
	queue_redraw()

## How far the finger has travelled along a car's own lane, in cells, since it went down.
func _drag_cells(pointer_pos: Vector2, block: Dictionary, cell_size: float) -> float:
	var delta := pointer_pos.x - pointer_origin.x if bool(block["horizontal"]) else pointer_pos.y - pointer_origin.y
	return delta / cell_size

func _apply_drag(requested: int) -> void:
	if dragging_block < 0:
		return
	var direction := 1 if requested > 0 else -1
	var limit := PuzzleRules.free_run(current_blocks, drag_start_positions, dragging_block, direction, drag_delivered)
	var distance := mini(absi(requested), limit)
	PuzzleRules.set_anchor(current_blocks[dragging_block], int(drag_start_positions[dragging_block]) + direction * distance)
	drag_pending = distance > 0
	if drag_pending:
		_refresh_delivered()
		_try_complete()

func _refresh_delivered() -> void:
	for index in range(current_blocks.size()):
		if delivered.has(index):
			continue
		if PuzzleRules.is_delivered(current_blocks[index], PuzzleRules.anchor(current_blocks[index])):
			delivered[index] = true
			_start_exit(index)

func _all_goals_home() -> bool:
	return PuzzleRules.is_solved_at(current_blocks, PuzzleRules.start_positions(current_blocks), delivered)

## A goal car has reached its exit: it drives off down its own lane straight away, whether
## or not the other goal car is home yet. It stays drawn while it goes, so it is seen
## leaving rather than vanishing.
func _start_exit(index: int) -> void:
	var viewport := get_viewport_rect().size
	var board := _board_rect(viewport)
	var cell := board.size.x / float(BOARD_SIZE)
	var block: Dictionary = current_blocks[index]
	var horizontal := bool(block["horizontal"])
	# the goal car has reached its finish line: it pulls away and out of the level
	play_car_sfx("drive")
	var room := viewport.x - board.end.x if horizontal else viewport.y - board.end.y
	exit_slides[index] = {"travel": ceilf(room / cell) + float(int(block["length"])) + 2.0, "progress": 0.0}
	var running: Tween = exit_tweens.get(index)
	if running != null and running.is_valid():
		running.kill()
	var tween := create_tween()
	tween.tween_method(func(value: float) -> void: _set_exit_progress(index, value), 0.0, 1.0, EXIT_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.finished.connect(func() -> void: _end_exit(index))
	exit_tweens[index] = tween
	queue_redraw()

func _set_exit_progress(index: int, value: float) -> void:
	if exit_slides.has(index):
		exit_slides[index]["progress"] = value
	queue_redraw()

func _end_exit(index: int) -> void:
	exit_slides.erase(index)
	exit_tweens.erase(index)
	queue_redraw()
	if clearing and exit_tweens.is_empty():
		clearing = false
		_complete_level()

## Every goal car is home: the last one out closes the level when it has gone.
func _try_complete() -> void:
	if won or clearing or not _all_goals_home():
		return
	if exit_tweens.is_empty():
		_complete_level()
		return
	clearing = true

## Drops any drive-off still playing and closes the level out at once.
func _settle_exit() -> void:
	for key in exit_tweens.keys():
		var running: Tween = exit_tweens[key]
		if running != null and running.is_valid():
			running.kill()
	exit_tweens.clear()
	exit_slides.clear()
	if not clearing:
		queue_redraw()
		return
	clearing = false
	_complete_level()

func _pointer_up(pointer_pos: Vector2) -> void:
	if not pointer_active:
		return
	if tutorial_open:
		if pointer_origin.distance_to(pointer_pos) < 14.0:
			_handle_tutorial_tap(pointer_pos)
		else:
			_handle_tutorial_swipe(pointer_pos)
		pointer_active = false
		queue_redraw()
		return
	if settings_open:
		# a tap on the menu is all it takes; nothing was dragged
		if pointer_origin.distance_to(pointer_pos) < 14.0:
			_handle_tap(pointer_pos)
		pointer_active = false
		queue_redraw()
		return
	if screen == "creator":
		_creator_pointer_up(pointer_pos)
		pointer_active = false
		dragging_block = -1
		drag_offset = 0.0
		queue_redraw()
		return
	if dragging_block >= 0:
		var cell_size := _board_rect(get_viewport_rect().size).size.x / BOARD_SIZE
		if PuzzleRules.is_taxi(current_blocks[dragging_block]):
			# a swipe that ended without one being read on the way still drives the taxi
			var swipe := _drag_cells(pointer_pos, current_blocks[dragging_block], cell_size)
			if absf(swipe) >= TAXI_SWIPE:
				_drive_taxi(dragging_block, 1 if swipe > 0.0 else -1)
		else:
			_apply_drag(roundi(drag_offset / cell_size))
			if drag_pending:
				play_sfx("swipe")
				move_history.append({"from": {dragging_block: int(drag_start_positions[dragging_block])}, "delivered": drag_delivered})
		drag_pending = false
		drag_offset = 0.0
	elif screen == "worlds":
		_end_world_swipe(pointer_pos)
		if pointer_origin.distance_to(pointer_pos) < 14.0:
			_handle_tap(pointer_pos)
	elif screen == "levels":
		if dots_scrub:
			_end_dots_scrub()
		else:
			_end_level_swipe(pointer_pos)
			if pointer_origin.distance_to(pointer_pos) < 14.0:
				_handle_tap(pointer_pos)
	elif pointer_origin.distance_to(pointer_pos) < 14.0:
		_handle_tap(pointer_pos)
	pointer_active = false
	dragging_block = -1
	queue_redraw()

## Swiping a taxi sends it down its lane until something stops it, gliding there rather than
## jumping: it is a taxi, so it goes all the way rather than the one cell it was pushed. One
## move, and a swipe across its lane drives it nowhere.
func _drive_taxi(index: int, direction: int) -> bool:
	if won or clearing or entering or _moves_exhausted():
		return false
	var block: Dictionary = current_blocks[index]
	var anchor := PuzzleRules.anchor(block)
	var positions := PuzzleRules.start_positions(current_blocks)
	var target := PuzzleRules.taxi_target(current_blocks, positions, index, direction, delivered)
	if target == anchor:
		return false
	play_sfx("swipe")
	# a taxi is driven down its lane and past the traffic like a car pulling away, so it takes
	# the car's own drive sound along with the swipe
	play_car_sfx("drive")
	move_history.append({"from": {index: anchor}, "delivered": delivered.duplicate()})
	PuzzleRules.set_anchor(block, target)
	_play_undo(positions, TAXI_TIME)
	_refresh_delivered()
	_try_complete()
	queue_redraw()
	return true

## Taps inside the settings card: the two switches, the privacy notice link, the button that
## puts it away, and anywhere off the card, which closes it the way a menu should.
func _handle_settings_tap(pointer_pos: Vector2, viewport: Vector2) -> void:
	var rows := _settings_rows(viewport)
	if _settings_panel_rect(viewport).has_point(pointer_pos):
		if rows["music"].has_point(pointer_pos) or rows["music_switch"].has_point(pointer_pos):
			play_sfx("toggle")
			set_music_enabled(not music_on)
			queue_redraw()
			return
		if rows["sfx"].has_point(pointer_pos) or rows["sfx_switch"].has_point(pointer_pos):
			# the click of the switch is heard whichever way it is thrown, so it is started
			# before the effects go quiet and the switch is opened before it sounds again
			if sfx_on:
				play_sfx("toggle")
				set_sfx_enabled(false)
			else:
				set_sfx_enabled(true)
				play_sfx("toggle")
			queue_redraw()
			return
		if rows["privacy"].has_point(pointer_pos):
			play_sfx("press")
			open_privacy_notice()
			return
		if rows["done"].has_point(pointer_pos):
			play_sfx("select")
			close_settings()
		return
	close_settings()

func _handle_tap(pointer_pos: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if tutorial_open:
		_handle_tutorial_tap(pointer_pos)
		return
	if settings_open:
		_handle_settings_tap(pointer_pos, viewport)
		return
	if settings_available() and settings_button_rect(viewport).has_point(pointer_pos):
		open_settings()
		return
	if screen == "worlds":
		# the pill belongs to this world's page, so only a finished world answers to it
		if _creator_ruleset_open(world_index) and creator_button_rect(viewport).has_point(pointer_pos):
			open_creator()
			return
		if world_is_unlocked(world_index) and world_card_rect(world_index).has_point(pointer_pos):
			_open_world_levels(world_index)
		return

	if screen == "levels":
		if level_star_button_rect(viewport).has_point(pointer_pos):
			play_sfx("press")
			_toggle_level_stops()
			return
		for slot in range(page_level_count()):
			var index := page_start() + slot
			if level_card_rect(slot).has_point(pointer_pos) and level_is_unlocked(index):
				_drive_to_level(index)
				return
		if _back_button_rect(viewport).has_point(pointer_pos):
			play_sfx("press")
			screen = "worlds"
			_stop_level_sheen()
			queue_redraw()
		return

	var board := _board_rect(viewport)
	var buttons := game_button_rects(viewport, board)
	if buttons["close"].has_point(pointer_pos):
		play_sfx("select")
		if custom_play:
			# a test run came from the creator, so the X goes back to the draft
			_leave_custom_play()
			return
		screen = "levels"
		_reset_level_stops()
		_start_street_car()
		_announce_street_car()
		_maybe_open_tutorial_stage(TUTORIAL_STAGE_STREET)
		queue_redraw()
		return
	if won:
		var cell_size := board.size.x / BOARD_SIZE
		var win_buttons := _win_button_rects(_win_panel_rect(board, cell_size), cell_size)
		if win_buttons["primary"].has_point(pointer_pos):
			play_sfx("select")
			_win_primary()
		elif win_buttons["replay"].has_point(pointer_pos):
			play_sfx("press")
			if custom_play:
				_begin_level(custom_blocks_start, true)
			else:
				_start_level(level_index)
		return
	if buttons["undo"].has_point(pointer_pos):
		play_sfx("press")
		_undo()
		return
	if buttons["reset"].has_point(pointer_pos):
		play_sfx("press")
		_reset_level()
		return

## The level opens with its goal cars driving in along the street that leads to their places -
## The level opens with its goal cars driving in along the street that leads into their places -
## the red Civic in from the left along its exit row, the blue one in TWO EXITS down its column.
## Each starts clear of the grid, so the level reads as newly arrived at from the one before it,
## and drives onto its square. The rest of the traffic is already parked: the board reads as the
## puzzle it is from the first frame, and only the goal cars have anything to do. Nothing can be
## dragged until they arrive.
func _play_entry() -> void:
	entry_moves.clear()
	var positions := PuzzleRules.start_positions(current_blocks)
	var longest := 0.0
	for index in range(current_blocks.size()):
		var block: Dictionary = current_blocks[index]
		if not PuzzleRules.is_target(block):
			continue
		var anchor := PuzzleRules.anchor(block)
		# clear of the grid entirely, its leading edge on the wall of the level, so it drives
		# up the street outside and onto the board
		var shot := float(anchor + int(block["length"]))
		var behind := PuzzleRules.free_run(current_blocks, positions, index, -1)
		# traffic standing between the goal car and the wall stops it sooner, rather than being
		# driven through
		var shift := shot if behind == anchor else minf(shot, float(behind))
		if shift < 0.01:
			continue
		entry_moves[index] = {"from": -shift, "delay": 0.0, "span": 1.0}
		longest = maxf(longest, shift)
	if entry_moves.is_empty():
		return
	entering = true
	entry_progress = 0.0
	if entry_tween != null and entry_tween.is_valid():
		entry_tween.kill()
	entry_tween = create_tween()
	# a car coming from far down its street takes longer to arrive, so it drives at much the
	# same speed however far back it started
	entry_tween.tween_method(_set_entry_progress, 0.0, 1.0, clampf(ENTRY_SPEED * longest, ENTRY_TIME, 1.2))
	entry_tween.finished.connect(_finish_entry)
	queue_redraw()

func _set_entry_progress(value: float) -> void:
	entry_progress = value
	queue_redraw()

func _finish_entry() -> void:
	entering = false
	entry_progress = 1.0
	entry_moves.clear()
	queue_redraw()

func _settle_entry() -> void:
	if entry_tween != null and entry_tween.is_valid():
		entry_tween.kill()
	entering = false
	entry_progress = 1.0
	entry_moves.clear()

## Reset winds every car back to its opening cell, the way a run of undos would, but
## quicker - the cars slide home instead of the board jumping to its start.
func _reset_level() -> void:
	if screen != "game" or won or clearing:
		return
	var before: Array = PuzzleRules.start_positions(current_blocks)
	if custom_play:
		_begin_level(custom_blocks_start, false)
	else:
		_start_level(level_index, false)
	_play_undo(before, RESET_TIME)
	queue_redraw()

func _block_at_position(pointer_pos: Vector2, board: Rect2) -> int:
	var cell_size := board.size.x / BOARD_SIZE
	var cell := (pointer_pos - board.position) / cell_size
	for index in range(current_blocks.size()):
		if delivered.has(index):
			# a car that has driven off is no longer on the board, so it must not take a
			# tap meant for whatever has parked on the square it left behind
			continue
		var block: Dictionary = current_blocks[index]
		var row := int(block["row"])
		var col := int(block["col"])
		var length := int(block["length"])
		if bool(block["horizontal"]):
			if int(floor(cell.y)) == row and cell.x >= col and cell.x < col + length:
				return index
		elif int(floor(cell.x)) == col and cell.y >= row and cell.y < row + length:
			return index
	return -1

# --- level lifecycle --------------------------------------------------------

func _start_level(index: int, animate := true) -> void:
	level_index = index
	custom_play = false
	# the level screen is being left, so the street car does not announce itself as it is set
	# to the page this level sits on, and the sheen across the stops goes with it
	screen = "game"
	_stop_level_sheen()
	_show_page(level_page_for(index))
	_begin_level(level_list()[index]["blocks"], animate)
	_maybe_open_tutorial_stage(TUTORIAL_STAGE_PLAY)

## Puts a set of blocks on the board and starts the level. The worlds' levels arrive here from
## the level list and the creator's test runs from the draft, so the reset, replay, entry and
## win flow is the same whichever built the level.
func _begin_level(blocks: Array, animate: bool) -> void:
	current_blocks = blocks.duplicate(true)
	_assign_block_colors()
	delivered.clear()
	move_history.clear()
	earned_stars = 0
	drag_pending = false
	won = false
	_stop_win_reveal()
	win_reveal_clock = 1000000.0
	pointer_active = false
	dragging_block = -1
	drag_offset = 0.0
	drag_start_positions.clear()
	drag_delivered.clear()
	if undo_tween != null and undo_tween.is_valid():
		undo_tween.kill()
	undo_slides.clear()
	undo_progress = 1.0
	for key in exit_tweens.keys():
		var running: Tween = exit_tweens[key]
		if running != null and running.is_valid():
			running.kill()
	exit_tweens.clear()
	exit_slides.clear()
	clearing = false
	_settle_entry()
	if animate:
		_play_entry()
	queue_redraw()

func _undo() -> void:
	if won or clearing or move_history.is_empty():
		return
	var last: Dictionary = move_history.pop_back()
	var before: Array = PuzzleRules.start_positions(current_blocks)
	var from: Dictionary = last["from"]
	for member in from.keys():
		PuzzleRules.set_anchor(current_blocks[int(member)], int(from[member]))
	var restored: Dictionary = last.get("delivered", {})
	delivered.clear()
	for index in restored.keys():
		delivered[int(index)] = true
	_play_undo(before)
	queue_redraw()

## Sends the cars that the undo moved back to their old cells, easing them in rather than
## jumping: each keeps the distance it has to travel and gives it up over `duration`.
func _play_undo(before: Array, duration := UNDO_TIME) -> void:
	if undo_tween != null and undo_tween.is_valid():
		undo_tween.kill()
	undo_slides.clear()
	for index in range(current_blocks.size()):
		var travel := float(int(before[index]) - PuzzleRules.anchor(current_blocks[index]))
		if not is_zero_approx(travel):
			undo_slides[index] = travel
	if undo_slides.is_empty():
		undo_progress = 1.0
		return
	undo_progress = 0.0
	undo_tween = create_tween()
	undo_tween.tween_method(_set_undo_progress, 0.0, 1.0, duration)

func _set_undo_progress(value: float) -> void:
	undo_progress = value
	queue_redraw()

func _complete_level() -> void:
	if won:
		return
	won = true
	_restart_win_reveal()
	if custom_play:
		# a test run belongs to the creator, not to a world: nothing is banked or unlocked, and
		# the run is only scored against the draft's own par when the creator found one
		earned_stars = stars_for(custom_par, limit_for(level_index), moves_used()) if custom_par > 0 else 0
		queue_redraw()
		return
	var key := level_key(level_index)
	cleared_levels[key] = true
	earned_stars = _award_stars(level_index, moves_used())
	var world_id := str(world()["id"])
	var default_count := STARTING_UNLOCKED if world_index == 0 else 1
	var current_open := int(world_unlocked.get(world_id, default_count))
	world_unlocked[world_id] = clampi(maxi(current_open, level_index + 2), 1, level_list().size())
	_save_progress()
	queue_redraw()

func _awarded_stars() -> int:
	return earned_stars

func _award_stars(index: int, moves: int) -> int:
	var key := level_key(index)
	var stars := stars_for(par_of(index), limit_for(index), moves)
	level_stars[key] = maxi(int(level_stars.get(key, 0)), stars)
	return stars

# --- persistence ------------------------------------------------------------

func _load_progress() -> void:
	cleared_levels.clear()
	level_stars.clear()
	world_unlocked.clear()
	tutorials_muted.clear()
	tutorial_open = false
	tutorial_stage = ""
	tutorial_world = -1
	tutorial_page = 0
	tutorial_opt_out = false
	var config := ConfigFile.new()
	if config.load(progress_path) != OK:
		return
	var cleared: Variant = config.get_value("progress", "cleared", {})
	if cleared is Dictionary:
		for key in cleared.keys():
			if bool(cleared[key]):
				cleared_levels[_migrate_key(key)] = true
	elif cleared is Array:
		for value in cleared:
			cleared_levels[_migrate_key(value)] = true
	var stars: Variant = config.get_value("progress", "stars", {})
	if stars is Dictionary:
		for key in stars.keys():
			level_stars[_migrate_key(key)] = clampi(int(stars[key]), 0, 3)
	var unlocked: Variant = config.get_value("progress", "unlocked", {})
	if unlocked is Dictionary:
		for key in unlocked.keys():
			world_unlocked[str(key)] = int(unlocked[key])
	var muted: Variant = config.get_value("progress", "tutorials_muted", {})
	if muted is Dictionary:
		for key in muted.keys():
			if bool(muted[key]):
				tutorials_muted[str(key)] = true
	elif muted is Array:
		for key in muted:
			tutorials_muted[str(key)] = true
	music_on = bool(config.get_value("settings", "music", true))
	# saves written before the effects switch was called SFX keep their setting under "vfx"
	sfx_on = bool(config.get_value("settings", "sfx", config.get_value("settings", "vfx", true)))

## Older saves stored a single flat level list, so a bare index belongs to world 1.
func _migrate_key(key: Variant) -> String:
	var text := str(key)
	if text.contains("/"):
		return text
	return "downtown/%s" % text

func _save_progress() -> void:
	var config := ConfigFile.new()
	var cleared := {}
	for key in cleared_levels.keys():
		cleared[str(key)] = true
	config.set_value("progress", "cleared", cleared)
	var stars := {}
	for key in level_stars.keys():
		stars[str(key)] = int(level_stars[key])
	config.set_value("progress", "stars", stars)
	var unlocked := {}
	for key in world_unlocked.keys():
		unlocked[str(key)] = int(world_unlocked[key])
	config.set_value("progress", "unlocked", unlocked)
	var muted := {}
	for key in tutorials_muted.keys():
		muted[str(key)] = true
	config.set_value("progress", "tutorials_muted", muted)
	config.set_value("settings", "music", music_on)
	config.set_value("settings", "sfx", sfx_on)
	var error := config.save(progress_path)
	if error != OK:
		push_error("Could not save level progress: %s" % error_string(error))
