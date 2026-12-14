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
## The packs' lanterns and trees are drawn well above their own scale so they read at a
## glance, then trimmed to whatever the strip beside the level can hold.
const LAMP_SCALE := 3.0
const TREE_SCALE := 3.5
## The pack's own pixel scale, which is the scale a page is baked at before being drawn.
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
## to turn before it runs out of the page.
const CITY_STREET_MARGIN := 4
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
## Buildings always stand this many tiles back from the road, so a slab of pavement is left
## between a front and the blacktop.
const CITY_BUILDING_SETBACK := 1
## Buildings also stop below this row, which keeps the world's name and its buttons clear.
const CITY_BUILDING_TOP_ROW := 4
## How many building fronts may stand over the same tile, so a row behind another still
## shows over its roofline.
const CITY_MAX_DEPTH := 2
## What each look is built from: the fronts it uses, whether its street carries lane paint,
## how many tiles of footway ring the road before the ground turns to meadow (`verge` - 0
## paves the whole page, and the village needs none because its lane tiles carry their own
## grass edge), how many fronts may stand over one another, and whether the kerb gets the
## bins and hydrants.
const CITY_THEMES := {
	"city": {"buildings": CITY_BLUE_BUILDINGS, "paint": true, "verge": 0, "depth": CITY_MAX_DEPTH, "props": true, "grid": true, "lane_paint": true},
	"lowrise": {"buildings": CITY_LOW_BUILDINGS, "paint": false, "verge": 2, "depth": 1, "props": true, "grid": false, "lane_paint": true},
	"village": {"buildings": CITY_VILLAGE_BUILDINGS, "paint": false, "verge": 0, "depth": 1, "props": false, "grid": false, "lane_paint": false},
}
## The stops on the street: a raised face with a light rim, dimmed while the level is shut.
const CITY_STOP_FACE := Color("#2b3550")
const CITY_STOP_RIM := Color("#c8d8e2")
const CITY_STOP_SHUT := Color("#1d2437")
const CITY_STOP_SHUT_RIM := Color("#4c5a78")
## One street lantern every this many kerb tiles, and one bin or hydrant every
## CITY_KERB_PROP_SPACING, so there are only a few of them along the whole street.
const CITY_LANTERN_SPACING := 5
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
## Icons are pixel art like the header text, so the controls match the rest of the
## screen: every "#" is one square, scaled to fit the button.
const UNDO_ICON := [
	"...#....",
	"..##....",
	".###....",
	"########",
	"########",
	".###....",
	"..##....",
	"...#....",
]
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
## switches in the settings menu.
const SFX_CLIPS := {
	"select": "res://assets/audio/sfx/click1.ogg",
	"swipe": "res://assets/audio/sfx/rollover6.ogg",
	"press": "res://assets/audio/sfx/mouseclick1.ogg",
	"toggle": "res://assets/audio/sfx/switch33.ogg",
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
## Each page of the street baked into one image, and the size those bakes were made for.
var page_textures: Dictionary = {}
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
## Which world's track is on the player, -1 for none, and whether the player wants music and
## sound effects at all. Both are kept in the progress file.
var music_track := -1
var music_on := true
var sfx_on := true
## Whether the settings menu is up over the world select or the level select.
var settings_open := false
## The world select is a sideways carousel: `world_scroll` is the world under the middle of
## the screen, counting fractionally while a swipe drags the pages along.
var world_scroll := 0.0
## Which way the pages are currently travelling: `1` towards the later worlds, `-1` back.
var world_scroll_dir := 1.0
var world_drag_start := 0.0
var world_settle_tween: Tween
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
## Each world's scene baked once, and the size it was baked at.
var world_scenes: Dictionary = {}
var world_scene_size := Vector2i.ZERO
## The shade at the top and foot of the world select, and the rows it is made of.
var world_shade: ImageTexture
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
## The saved level the draft belongs to, or -1 for a draft that has not been saved yet.
var creator_editing_id := -1
var creator_saved_open := false
var creator_saved_page := 0
## What the saved-levels card has to say for itself - that a level's world is still locked, say.
var creator_saved_message := ""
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

## Whether the settings menu can be opened from where the player is: the world select and a
## world's level select carry the cog, a level under way does not.
func settings_available() -> bool:
	return screen == "worlds" or screen == "levels"

func open_settings() -> void:
	if not settings_available():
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
	return index / LEVELS_PER_PAGE

## The page a player is up to: the one holding the furthest level they have opened, so coming
## into a world carries on where they left off instead of back at its first page.
func progress_page() -> int:
	return clampi(level_page_for(maxi(0, progress_levels() - 1)), 0, page_count() - 1)

func _show_page(page: int) -> void:
	_set_level_page(clampi(page, 0, page_count() - 1), false)

## Land on a page at once, as opening a level on it does, or slide to it as a swipe does. A
## page arrived at brings the red Civic down the street.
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
func _drag_level(position: Vector2) -> void:
	var width := maxf(1.0, get_viewport_rect().size.x)
	var last := float(maxi(0, page_count() - 1))
	var target := level_drag_start - (position.x - pointer_origin.x) / width
	if target < 0.0:
		target = -minf(WORLD_OVERSHOOT, -target * 0.12)
	elif target > last:
		target = last + minf(WORLD_OVERSHOOT, (target - last) * 0.12)
	_set_level_scroll(target)

## Let go: settle on the page the swipe was heading for, with a flick carrying over one page.
func _end_level_swipe(position: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var last := float(maxi(0, page_count() - 1))
	var dx := position.x - pointer_origin.x
	var target := roundf(clampf(level_scroll, 0.0, last))
	if absf(dx) > viewport.x * 0.12 and absf(dx) > absf(position.y - pointer_origin.y):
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
	_draw_block_title(title, viewport.x * 0.5, viewport.y * 0.05, title_pixel)
	_draw_world_star_total(viewport)
	for index in range(worlds.size()):
		var offset := (float(index) - world_scroll) * viewport.x
		if absf(offset) >= viewport.x:
			continue
		_draw_world_page(index, viewport, offset)
	_draw_world_dots(viewport)
	_draw_creator_button(viewport)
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
		if world_scenes.has(str(worlds[index].get("id", ""))):
			continue
		_world_scene_texture(index, viewport)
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
	var size := star_count_size(str(total_stars()), pixel)
	var centre_y := viewport.y * 0.132 + size.y * 0.5
	_draw_star_count(viewport.x * 0.5 - size.x * 0.5, centre_y, str(total_stars()), pixel, Color("#ffffff"), Color("#0b1220", 0.68))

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
	var size := world_scene_size_for(viewport)
	if world_scene_size != size:
		world_scenes.clear()
		world_scene_size = size
	var key := str(worlds[index].get("id", ""))
	var cached: ImageTexture = world_scenes.get(key)
	if cached != null:
		return cached
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	paint_world = index
	_city_paint_grid_page(image, size)
	paint_world = -1
	var texture := ImageTexture.create_from_image(image)
	world_scenes[key] = texture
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
func _world_street_runs(size: Vector2i) -> Array:
	var columns := int(ceilf(float(size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(size.y) / float(CITY_TILE_SOURCE)))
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
	var visible := 0.0
	if sideways:
		visible = minf(at.x + box.x, page.end.x) - maxf(at.x - box.x, page.position.x)
	else:
		visible = minf(at.y + box.y, page.end.y) - maxf(at.y - box.y, page.position.y)
	return clampf(visible / span, 0.0, 1.0)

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
func _draw_world_car(at: Vector2, heading: Vector2, sprite: String, scale: float, alpha := 1.0) -> void:
	if heading.length_squared() < 0.000001:
		heading = Vector2.RIGHT
	var sideways := absf(heading.x) >= absf(heading.y) * 1.6
	var texture: Texture2D = vehicle_textures.get("%s_%s" % [sprite, "h" if sideways else "v"])
	if texture == null:
		return
	var drawn := Vector2(texture.get_size()) * scale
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
	var name := str(worlds[index]["name"]).to_upper()
	var name_pixel := viewport.x * 0.0086
	var name_top := viewport.y * 0.785
	_draw_pixel_text_at_centre(name, centre + name_pixel, name_top + name_pixel, name_pixel, _faded(Color("#0b1220", 0.68), fade))
	_draw_pixel_text_at_centre(name, centre, name_top, name_pixel, _faded(Color("#ffffff"), fade))
	# a world played right through carries the stars it earned under its name: one for
	# finishing it at all, another once every level is worth more than one, and the third
	# once every level in it is perfect
	var rating := world_rating(index)
	if rating > 0:
		_draw_world_rating(centre, name_top + float(GLYPH_HEIGHT) * name_pixel + viewport.y * 0.022, rating, viewport.x * 0.032, fade)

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
func _draw_world_rating(centre_x: float, top: float, earned: int, size: float, fade: float) -> void:
	var gap := size * 0.28
	var left := centre_x - (size * 3.0 + gap * 2.0) * 0.5
	for index in range(3):
		var star := Rect2(Vector2(left + float(index) * (size + gap), top), Vector2.ONE * size)
		if index < earned:
			_draw_pixel_icon(STAR_ICON, Rect2(star.position + Vector2.ONE * maxf(1.0, size * 0.08), star.size), _faded(Color("#0b1220", 0.7), fade), 1.0)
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

## The white dots that mark which world is on screen.
func _draw_world_dots(viewport: Vector2) -> void:
	_draw_page_dots(viewport, worlds.size(), world_scroll, world_scroll_dir, viewport.y * 0.945, Color("#ffffff", 0.32), Color("#ffffff"))

## The dots that mark which page of the street is on screen, in the map's own ink so they
## read against the light ground.
func _draw_level_dots(viewport: Vector2) -> void:
	_draw_page_dots(viewport, page_count(), level_scroll, level_scroll_dir, viewport.y * 0.965, Color(CITY_INK, 0.3), CITY_INK)

## The cog that opens the settings, in the page's bottom-right corner - clear of the title and
## of the world's name, and of the page dots which mark the middle of the foot.
func _settings_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	var size := viewport.x * 0.10
	return Rect2(Vector2(viewport.x - margin - size, viewport.y - margin - size), Vector2.ONE * size)

## The way into the level creator: a pill in the bottom-left corner of the world select, the
## cog's mirror on the other side of the page dots, at the same height and cut from the same
## road materials. It is on every world's page, including the ones still locked, because
## building a level has nothing to do with how far the player has got.
func creator_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	var cog := _settings_button_rect(viewport)
	return Rect2(Vector2(margin, cog.position.y), Vector2(viewport.x * 0.30, cog.size.y))

func _draw_creator_button(viewport: Vector2) -> void:
	var button := creator_button_rect(viewport)
	_draw_road_button(button)
	_draw_pixel_text_in("CREATE", button, _play_ink())

## The cog that opens the settings, cut from the road's own materials so it sits with the rest
## of the controls. It follows the world on show, so it is a dirt tile in the village and
## asphalt in the city.
func _draw_settings_button(viewport: Vector2) -> void:
	var button := _settings_button_rect(viewport)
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
## sound effects, and a button to put it away again.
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

	var done: Rect2 = rows["done"]
	_draw_road_button(done, Color("#38b764"), Color("#a7e86b"))
	_draw_pixel_text_in("DONE", done, Color("#10281a"))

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
	var height := viewport.y * 0.40
	return Rect2(Vector2((viewport.x - width) * 0.5, viewport.y * 0.30), Vector2(width, height))

func _settings_rows(viewport: Vector2) -> Dictionary:
	var panel := _settings_panel_rect(viewport)
	var inset := panel.size.x * 0.10
	var switch := Vector2(panel.size.x * 0.19, panel.size.y * 0.085)
	var left := panel.position.x + inset
	var right := panel.end.x - inset
	var music_y := panel.position.y + panel.size.y * 0.31
	var sfx_y := panel.position.y + panel.size.y * 0.50
	return {
		"music": Rect2(Vector2(left, music_y), Vector2(right - left, switch.y)),
		"music_switch": Rect2(Vector2(right - switch.x, music_y), switch),
		"sfx": Rect2(Vector2(left, sfx_y), Vector2(right - left, switch.y)),
		"sfx_switch": Rect2(Vector2(right - switch.x, sfx_y), switch),
		"done": Rect2(Vector2(panel.get_center().x - panel.size.x * 0.2, panel.position.y + panel.size.y * 0.68), Vector2(panel.size.x * 0.4, panel.size.y * 0.13)),
	}

## A row of dots marking the page on show. The active dot bleeds into a capsule reaching
## for the dot being navigated to, and stays solid the whole way, so a swipe reads as one
## dot stretching into the next rather than two dots fading through grey.
func _draw_page_dots(viewport: Vector2, count: int, scroll_value: float, direction: float, baseline: float, dim: Color, bright: Color) -> void:
	var radius := viewport.x * 0.011
	for index in range(count):
		draw_circle(_page_dot_position(viewport, float(index), count, baseline), radius, dim)
	var bleed := _page_dot_bleed(viewport, count, scroll_value, direction, baseline)
	if bleed.is_empty():
		var scroll := clampf(scroll_value, 0.0, float(maxi(0, count - 1)))
		draw_circle(_page_dot_position(viewport, float(roundi(scroll)), count, baseline), radius, bright)
		return
	var tail: Vector2 = bleed[0]
	var head: Vector2 = bleed[1]
	if absf(head.x - tail.x) > radius * 0.5:
		draw_line(tail, head, bright, radius * 2.0, true)
	draw_circle(tail, radius, bright)
	draw_circle(head, radius, bright)

## Where a dot sits, counted in pages so it can be taken fractionally.
func _page_dot_position(viewport: Vector2, index: float, count: int, baseline: float) -> Vector2:
	var gap := viewport.x * 0.04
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
	return _page_dot_bleed(viewport, worlds.size(), world_scroll, world_scroll_dir, viewport.y * 0.945)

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
func _drag_world(position: Vector2) -> void:
	var width := maxf(1.0, get_viewport_rect().size.x)
	var last := float(maxi(0, worlds.size() - 1))
	var target := world_drag_start - (position.x - pointer_origin.x) / width
	if target < 0.0:
		target = -minf(WORLD_OVERSHOOT, -target * 0.12)
	elif target > last:
		target = last + minf(WORLD_OVERSHOOT, (target - last) * 0.12)
	_set_world_scroll(target)

## Let go: settle on the world the swipe was heading for. A flick carries over one world
## even if it stopped short of halfway, and a swipe inside the swipe box turns nothing.
func _end_world_swipe(position: Vector2) -> void:
	var viewport := get_viewport_rect().size
	var last := float(maxi(0, worlds.size() - 1))
	var dx := position.x - pointer_origin.x
	var target := roundf(clampf(world_scroll, 0.0, last))
	if absf(dx) > viewport.x * 0.12 and absf(dx) > absf(position.y - pointer_origin.y):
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

## The level select is a street that runs across the world's pages: each page is a full
## screen of the city, swiped between exactly like the world select, with dots at the foot
## of the screen marking the page on show.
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
	# the car and the stops are placed on top of the baked maps, never into them, so a car
	# driving in and the stars and locks stay live while the pages slide
	for entry: Dictionary in on_screen:
		var shift := float(entry["shift"])
		draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)
		if int(entry["page"]) == level_page:
			_draw_street_car(viewport, shift)
		draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)
		_draw_level_stops(viewport, int(entry["page"]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_level_header(viewport)
	if page_count() > 1:
		_draw_level_dots(viewport)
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
		if page_textures.has("%s/%d" % [world_id, page]):
			continue
		_city_page_texture(viewport, page)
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
	var size := Vector2(texture.get_size()) * STREET_CAR_SCALE
	var angle := 0.0
	var flip := 1.0
	if sideways:
		flip = -1.0 if heading.x < 0.0 else 1.0
	elif heading.y < 0.0:
		angle = PI
	draw_set_transform(Vector2(shift, 0.0) + at, angle, Vector2(flip, 1.0))
	draw_texture_rect(texture, Rect2(-size * 0.5, size), false)
	draw_set_transform(Vector2(shift, 0.0), 0.0, Vector2.ONE)

## A page of the street - ground, fronts, furniture and road - baked once into one image and
## kept, so a page turn costs a couple of texture draws instead of drawing a whole city
## every frame. It is baked at the pack's own pixel scale and drawn at CITY_ART_SCALE, so it
## looks exactly as it would drawn tile by tile.
func _city_page_texture(viewport: Vector2, page: int) -> ImageTexture:
	var size := Vector2i(int(ceilf(viewport.x / float(CITY_ART_SCALE))), int(ceilf(viewport.y / float(CITY_ART_SCALE))))
	if page_size != size:
		page_textures.clear()
		page_size = size
	var key := "%s/%d" % [str(world().get("id", "")), page]
	var cached: ImageTexture = page_textures.get(key)
	if cached != null:
		return cached
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	_city_paint_page(image, size, page)
	var texture := ImageTexture.create_from_image(image)
	page_textures[key] = texture
	return texture

## Everything on a page that does not change while the pages slide.
func _city_paint_page(image: Image, size: Vector2i, page: int) -> void:
	var atlas := _city_atlas_image()
	var columns := int(ceilf(float(size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(size.y) / float(CITY_TILE_SOURCE)))
	var runs: Array = _city_roads(page, columns, rows)
	var road := _city_road_cells(runs)
	_city_paint_ground(image, atlas, road, columns, rows)
	_city_paint_fronts(image, atlas, _city_building_layout(page, road, columns, runs))
	_city_paint_furniture(image, atlas, page, road, columns)
	_city_paint_street(image, atlas, page, road, columns, runs)

## The world select's own scenery: the grid of streets rather than the level select's
## winding S, so the world on show reads as a city block seen from above with its own
## buildings and meadow between the roads.
func _city_paint_grid_page(image: Image, size: Vector2i) -> void:
	var atlas := _city_atlas_image()
	var runs := _world_street_runs(size)
	var road := _city_road_cells(runs)
	var columns := int(ceilf(float(size.x) / float(CITY_TILE_SOURCE)))
	var rows := int(ceilf(float(size.y) / float(CITY_TILE_SOURCE)))
	_city_paint_ground(image, atlas, road, columns, rows)
	_city_paint_fronts(image, atlas, _city_building_layout(0, road, columns, runs))
	_city_paint_furniture(image, atlas, 0, road, columns)
	_city_paint_street(image, atlas, 0, road, columns, runs)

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

## The fronts and the trees, nearest the bottom of the page first so a row behind shows over
## the roofline of the one in front.
func _city_paint_fronts(image: Image, atlas: Image, layout: Dictionary) -> void:
	var placed: Array = layout["placed"]
	for spot: Dictionary in placed:
		_city_blit_sprite(image, atlas, CITY_SPRITES[str(spot["name"])], spot["base"])
	for spot: Vector2i in layout["trees"]:
		var name := "tree_a" if (spot.x + spot.y) % 2 == 0 else "tree_b"
		_city_blit_sprite(image, atlas, CITY_TREES[name], spot)

## Street furniture on the kerb.
func _city_paint_furniture(image: Image, atlas: Image, page: int, road: Dictionary, columns: int) -> void:
	for item: Dictionary in _city_furniture_layout(page, road, columns):
		_city_blit_sprite(image, atlas, item["sprite"], item["spot"])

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

## Sprites stand on the bottom edge of their base tile.
func _city_blit_sprite(image: Image, atlas: Image, sprite: Rect2, base: Vector2i) -> void:
	var top_left := Vector2i(base.x * CITY_TILE_SOURCE, (base.y + 1) * CITY_TILE_SOURCE - int(sprite.size.y))
	_city_blit_rect(image, atlas, Rect2i(sprite), top_left)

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
## wherever there is room, always a slab clear of the road (CITY_BUILDING_SETBACK) and never
## on tiles another front stands on; each strip is packed from the road below it upwards and
## may go as many fronts deep as the theme allows, so a row behind the first shows over its
## roofline. The vertical stretches are planted with trees instead. Nothing is built below
## the lowest run of street, which leaves the strip along the foot of the page open for the
## dots, and nothing reaches the header.
## Which front is tried at a spot comes from how far that spot is from the page's edge and
## which row it stands on, so the fronts cut off by the right edge of one page are the same
## fronts that carry on at the left edge of the next.
func _city_building_layout(page: int, road: Dictionary, columns: int, runs: Array = []) -> Dictionary:
	var blocked := {}
	for cell: Vector2i in road.keys():
		for dy in range(-CITY_BUILDING_SETBACK, CITY_BUILDING_SETBACK + 1):
			for dx in range(-CITY_BUILDING_SETBACK, CITY_BUILDING_SETBACK + 1):
				blocked[cell + Vector2i(dx, dy)] = true
	var last_base := 0
	for cell: Vector2i in road.keys():
		last_base = maxi(last_base, cell.y)
	var trees := _city_tree_spots(blocked, columns, page, runs)
	for spot: Vector2i in trees:
		blocked[spot] = true
		blocked[spot - Vector2i(0, 1)] = true
	var stands := {}
	var depth := {}
	var placed: Array = []
	var set := _city_building_set()
	for base_row in range(last_base, CITY_BUILDING_TOP_ROW - 1, -1):
		var col := 0
		while col < columns:
			var laid := false
			for offset in range(set.size()):
				var edge := mini(col, columns - 1 - col)
				var name: String = set[(edge * 5 + base_row * 3 + offset) % set.size()]
				var size := _city_building_tiles(name)
				var base := Vector2i(col, base_row)
				if not _city_fits(blocked, stands, depth, columns, base, size):
					continue
				if _city_repeats_above(placed, name, base, size):
					continue
				placed.append({"name": name, "base": base, "size": size})
				for dx in range(size.x):
					stands[Vector2i(col + dx, base_row)] = true
				for dy in range(size.y):
					for dx in range(size.x):
						var cell := Vector2i(col + dx, base_row - dy)
						depth[cell] = int(depth.get(cell, 0)) + 1
				col += size.x
				laid = true
				break
			if not laid:
				col += 1
	placed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["base"].y) < int(b["base"].y))
	return {"placed": placed, "trees": trees}

## Whether a front of the same kind already stands directly above or below this one, in
## which case a different front is looked for and, failing that, the spot is left empty -
## so the same sprite never stamps its way up a narrow strip.
func _city_repeats_above(placed: Array, name: String, base: Vector2i, size: Vector2i) -> bool:
	for spot: Dictionary in placed:
		if str(spot["name"]) != name:
			continue
		var other_base: Vector2i = spot["base"]
		var other_size: Vector2i = spot["size"]
		if base.x + size.x <= other_base.x or other_base.x + other_size.x <= base.x:
			continue
		if absi(base.y - other_base.y) <= maxi(size.y, other_size.y):
			return true
	return false

## The trees planted along the vertical stretches: one line on each side of a vertical run,
## a slab back from the kerb and every other row.
func _city_tree_spots(blocked: Dictionary, columns: int, page: int, runs: Array = []) -> Array:
	var spots: Array = []
	var seen := {}
	var roads: Array = runs if not runs.is_empty() else _city_roads(page)
	for rect: Rect2i in roads:
		if rect.size.y <= rect.size.x:
			continue
		for side in range(2):
			var col := rect.position.x - CITY_BUILDING_SETBACK - 1
			if side == 1:
				col = rect.end.x + CITY_BUILDING_SETBACK
			if col < 0 or col >= columns:
				continue
			for row in range(rect.position.y + 1, rect.end.y - 1):
				if (row + page) % 2 != 0:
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
## hydrant between them. A kerb on the far side of a street is skipped, because a lantern
## there would stand in front of the blacktop.
func _city_furniture_layout(page: int, road: Dictionary, columns: int) -> Array:
	var items: Array = []
	var seen := {}
	for cell: Vector2i in road.keys():
		for step: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var kerb := cell + step
			if kerb.x < 0 or kerb.y < 0 or kerb.x >= columns or road.has(kerb) or seen.has(kerb):
				continue
			seen[kerb] = true
			if road.has(kerb - Vector2i(0, 1)) or kerb.y - 1 < CITY_BUILDING_TOP_ROW:
				continue
			var roll := kerb.x * 7 + kerb.y * 11 + page * 3
			var scatter := kerb.x * 8 + kerb.y * 11 + page * 3
			var sprite := Rect2()
			if scatter % CITY_KERB_PROP_SPACING == 0:
				# bins and hydrants belong to the city; the village keeps its lamps
				if not bool(_city_look()["props"]):
					continue
				sprite = CITY_KERB_PROPS["hydrant" if (kerb.x + kerb.y) % 2 == 0 else "bin"]
			elif roll % CITY_LANTERN_SPACING == 0:
				sprite = CITY_LANTERNS[CITY_LANTERNS.keys()[(kerb.x + kerb.y) % CITY_LANTERNS.size()]]
			else:
				continue
			items.append({"sprite": sprite, "spot": kerb})
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["spot"] as Vector2i).y < (b["spot"] as Vector2i).y)
	return items

## A building fits where its whole footprint is on the page, below the header, clear of the
## pavement kept free for the road and the trees, with its base on ground no other building
## stands on, and no more than CITY_MAX_DEPTH fronts over the same tile.
func _city_fits(blocked: Dictionary, stands: Dictionary, depth: Dictionary, columns: int, base: Vector2i, size: Vector2i) -> bool:
	if base.x < 0 or base.x + size.x > columns or base.y - size.y + 1 < CITY_BUILDING_TOP_ROW:
		return false
	for dx in range(size.x):
		if stands.has(Vector2i(base.x + dx, base.y)):
			return false
	for dy in range(size.y):
		for dx in range(size.x):
			var cell := Vector2i(base.x + dx, base.y - dy)
			if blocked.has(cell) or int(depth.get(cell, 0)) >= _city_max_depth():
				return false
	return true

## How many fronts may stand over the same tile. Houses are small enough that doubling them
## up only reads as a pile, so the village keeps one deep.
func _city_max_depth() -> int:
	return int(_city_look()["depth"])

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
func _city_building_tiles(name: String) -> Vector2i:
	var sprite: Rect2 = CITY_SPRITES[name]
	var size := sprite.size * CITY_ART_SCALE
	return Vector2i(int(ceilf(size.x / float(CITY_TILE))), int(ceilf(size.y / float(CITY_TILE))))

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
## badge the world select counts every world with.
func _draw_level_header(viewport: Vector2) -> void:
	var button := _back_button_rect(viewport)
	_draw_road_button(button)
	_draw_pixel_icon(UNDO_ICON, button, Color("#ffffff", 0.9), 0.62)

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
	_draw_pixel_text(title, start, centre_y - float(GLYPH_HEIGHT) * title_pixel * 0.5, title_pixel, CITY_INK)
	_draw_star_count(start + title_width + gap, centre_y, count, star_pixel, CITY_INK, Color("#ffffff", 0.55))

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
## level is still shut. A small traffic light stands beside it, its colour naming the band
## the level sits in: green for easy, amber for medium, red for hard.
func _draw_level_stops(viewport: Vector2, page: int) -> void:
	for slot in range(page_level_count(page)):
		var index := page_start(page) + slot
		var rect := level_card_rect(slot, page)
		var radius := rect.size.x * 0.2
		var edge := maxf(2.0, rect.size.x * 0.045)
		var shut := not level_is_unlocked(index)
		_draw_level_stop_light(viewport, rect, index, shut)
		if shut:
			_draw_road_surface(rect, radius, edge, CITY_STOP_SHUT, CITY_STOP_SHUT_RIM)
			_draw_pixel_icon(LOCK_ICON, rect, Color("#93a4bd"), 0.44)
			continue
		var next_up := index == unlocked_levels() - 1
		if next_up:
			_draw_road_surface(rect, radius, edge * 1.9, CITY_STOP_FACE.lightened(0.12), STAR)
		else:
			_draw_road_surface(rect, radius, edge, CITY_STOP_FACE, CITY_STOP_RIM)
		var stars := level_star_count(index)
		if stars > 0:
			_draw_level_stop_stars(rect, stars)
		else:
			_draw_level_stop_number(rect, index + 1)

## Which band a level sits in, from its par: `easy`, `medium` or `hard`.
func level_band(index: int) -> String:
	var par := par_of(index)
	if par <= EASY_PAR_MAX:
		return "easy"
	if par <= MEDIUM_PAR_MAX:
		return "medium"
	return "hard"

## A three-lamp traffic light beside a level's stop, standing against the side of the card
## that faces the street so it never runs off the page. Only the lamp for the level's band
## is lit; the others stay dark.
func _draw_level_stop_light(viewport: Vector2, rect: Rect2, index: int, shut: bool) -> void:
	var width := rect.size.x * 0.24
	var height := width * 2.9
	var margin := maxf(3.0, rect.size.x * 0.06)
	var at := rect.get_center().x < viewport.x * 0.5
	var left := rect.end.x + margin if at else rect.position.x - margin - width
	left = clampf(left, margin, viewport.x - margin - width)
	var top := clampf(rect.get_center().y - height * 0.5, margin, viewport.y - margin - height)
	var body := Rect2(Vector2(left, top), Vector2(width, height))
	draw_colored_polygon(_rounded_rect_points(body, width * 0.42), CITY_INK)
	draw_polyline(_rounded_rect_points(body.grow(-1.5), width * 0.36), Color(CITY_STOP_RIM, 0.5), 2.0, true)
	var band := level_band(index)
	var lamps := [
		["hard", Color("#e2544a")],
		["medium", Color("#f6c453")],
		["easy", Color("#38b764")],
	]
	var radius := width * 0.29
	for lamp in range(3):
		var lit: bool = str(lamps[lamp][0]) == band
		var shade: Color = lamps[lamp][1]
		var colour := Color(shade, 0.95 if lit else 0.16) if not shut else Color(shade, 0.28 if lit else 0.1)
		var centre := Vector2(body.get_center().x, body.position.y + height * (0.22 + 0.28 * float(lamp)))
		draw_circle(centre, radius, colour)

## The level's number, for a stop that has not been played yet.
func _draw_level_stop_number(rect: Rect2, number: int) -> void:
	var text := str(number)
	var pixel := _pixel_fit(text, rect.size.x * 0.34, rect.size.x * 0.56)
	_draw_pixel_text_at_centre(text, rect.get_center().x, rect.get_center().y - float(GLYPH_HEIGHT) * pixel * 0.5, pixel, Color("#ffffff"))

## Three stars set in a triangle - one above, two below - so they have room to breathe,
## lit up to the number earned.
func _draw_level_stop_stars(rect: Rect2, earned: int) -> void:
	var size := rect.size.x * 0.25
	var gap := rect.size.x * 0.06
	var centre := rect.get_center()
	var spots := [
		Vector2(centre.x - size * 0.5, centre.y - size * 1.06),
		Vector2(centre.x - size - gap * 0.5, centre.y + size * 0.06),
		Vector2(centre.x + gap * 0.5, centre.y + size * 0.06),
	]
	for index in range(3):
		var star := Rect2(spots[index], Vector2.ONE * size)
		_draw_pixel_icon(STAR_ICON, star, STAR if index < earned else Color("#ffffff", 0.18), 0.98)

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
	var size := level_box_size(viewport)
	var centre := level_stop_point(slot, page)
	var half := size * 0.5
	centre.x = clampf(centre.x, half.x, viewport.x - half.x)
	centre.y = clampf(centre.y, half.y + 1.0, viewport.y - half.y - 1.0)
	return Rect2(centre - half, size)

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
}
const GLYPH_WIDTH := 5
const GLYPH_HEIGHT := 7
const GLYPH_GAP := 1

## The world's ground, the fronts of its own buildings set back above the play area, the
## props about the street, the road with its cars, the pixel header and the controls.
func _draw_game(viewport: Vector2) -> void:
	var board := _board_rect(viewport)
	var cell_size := board.size.x / BOARD_SIZE
	var controls := game_button_rects(viewport, board)
	_draw_play_ground(viewport, board, cell_size)
	_draw_road(board, cell_size)
	_draw_city_fronts(viewport, board, cell_size)
	_draw_play_props(board, cell_size)
	for block_index in range(current_blocks.size()):
		_draw_block(board, cell_size, block_index, current_blocks[block_index])
	_draw_header(viewport, board, cell_size)
	_draw_controls(controls)
	if won:
		_draw_win_popup(board, cell_size)

## The ground the level sits on, laid from the pack's own materials so the screen matches the
## world's map: the village's meadow; the low-rise town's meadow with a slab of footway round
## the level; and the city's pavement, wall to wall.
func _draw_play_ground(viewport: Vector2, board: Rect2, cell_size: float) -> void:
	var theme := _city_theme()
	if theme == "city":
		draw_rect(Rect2(Vector2.ZERO, viewport), PLAY_PAVE)
		return
	draw_rect(Rect2(Vector2.ZERO, viewport), _play_grass())
	if theme == "lowrise":
		# one cell of footway round the level, the way the town's map keeps its footway
		draw_rect(Rect2(Vector2(board.position.x - cell_size, board.position.y - cell_size), board.size + Vector2.ONE * cell_size * 2.0), PLAY_PAVE)

## Rows of fronts out of the world's own set, stood against the top wall of the play area so
## the level reads as a street walled in by its buildings, the way the map shows it. A
## stretch of that wall that a goal lane leaves through the top is left open, the way the map
## keeps its buildings clear of its streets. The city stands a second row behind the first,
## its rooflines showing over the front ones.
func _draw_city_fronts(viewport: Vector2, board: Rect2, cell_size: float) -> void:
	var set := _city_building_set()
	var baseline := board.position.y
	var header_bottom: float = game_button_rects(viewport, board)["close"].end.y + cell_size * 0.2
	var room := maxf(48.0, baseline - header_bottom)
	var tallest := 1.0
	for name: String in set:
		tallest = maxf(tallest, (CITY_SPRITES[name] as Rect2).size.y)
	var scale := minf(PLAY_FRONT_SCALE, room / tallest)
	var spans := _front_spans(board, cell_size)
	if _city_theme() == "city":
		# the row behind stands high enough for its roofline to clear the one in front
		var back_scale := scale * 0.66
		var foot := baseline - tallest * scale + tallest * back_scale - cell_size * 0.22
		_draw_front_row(set, spans, foot, back_scale, cell_size, 1)
	var spare := _draw_front_row(set, spans, baseline, scale, cell_size, 0)
	_draw_front_gaps(spare, baseline, cell_size)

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
## is not. Whatever the row cannot fill is handed back, so street furniture can be stood in
## the gaps.
func _draw_front_row(set: Array, spans: Array, foot_y: float, scale: float, cell_size: float, seed: int) -> Array:
	var step := seed
	var gap := cell_size * 0.08
	var open: float = (spans[spans.size() - 1] as Rect2).end.x if not spans.is_empty() else 0.0
	var spare: Array = []
	for span: Rect2 in spans:
		var foot := span.position.x
		var placed := 0
		while true:
			var fitted := false
			for attempt in range(set.size()):
				var name: String = set[(level_index + step + attempt) % set.size()]
				var size: Vector2 = (CITY_SPRITES[name] as Rect2).size * scale
				if foot + size.x > span.end.x:
					continue
				step += attempt + 1
				_draw_front(name, foot, foot_y, scale)
				foot += size.x + gap
				placed += 1
				fitted = true
				break
			if not fitted:
				break
		if placed == 0:
			var only: String = set[level_index % set.size()]
			var width: float = (CITY_SPRITES[only] as Rect2).size.x
			var local := scale if is_equal_approx(span.end.x, open) else minf(scale, span.size.x / width)
			_draw_front(only, span.position.x, foot_y, local)
			foot = span.position.x + width * local
		if span.end.x - foot > cell_size * 0.2:
			spare.append(Rect2(Vector2(foot, span.position.y), Vector2(span.end.x - foot, span.size.y)))
	return spare

## One front of the world's own set, its feet on `foot_y` and its left edge on `left`.
func _draw_front(name: String, left: float, foot_y: float, scale: float) -> void:
	var sprite: Rect2 = CITY_SPRITES[name]
	var size := sprite.size * scale
	draw_texture_rect_region(city_texture, Rect2(Vector2(left, foot_y - size.y), size), sprite)

## Street furniture stood in the gaps a row of fronts leaves, so a stretch with no room for a
## whole building is lined with lanterns, trees, bins and hydrants instead of standing empty.
func _draw_front_gaps(spare: Array, foot_y: float, cell_size: float) -> void:
	var pavement := _city_theme() == "city"
	var cycle: Array = [
		CITY_LANTERNS["lamp_c"],
		CITY_KERB_PROPS["hydrant"] if pavement else CITY_TREES["tree_a"],
		CITY_LANTERNS["lamp_b"],
		CITY_KERB_PROPS["bin"] if pavement else CITY_TREES["tree_b"],
	]
	for area: Rect2 in spare:
		var count := maxi(1, int(area.size.x / (cell_size * 0.35)))
		var room := area.size.x / float(count)
		for slot in range(count):
			var sprite: Rect2 = cycle[(slot + int(area.position.x)) % cycle.size()]
			var scale := minf(TREE_SCALE, room * 0.9 / sprite.size.x)
			_draw_pack_sprite(sprite, Vector2(area.position.x + room * (float(slot) + 0.5), foot_y), scale)

## A pack sprite stood on a spot on the ground, its bottom edge centred on the point.
func _draw_pack_sprite(sprite: Rect2, foot: Vector2, scale: float) -> void:
	var size := sprite.size * scale
	draw_texture_rect_region(city_texture, Rect2(foot - Vector2(size.x * 0.5, size.y), size), sprite)

## The street furniture, stood against the level on both sides so the play area is lined with
## it: a lantern and a tree alternating down each side, or the city's bins and hydrants in
## place of the trees. Anything that would stand in the mouth of a goal lane is left out, the
## way the map keeps its street corners clear.
func _draw_play_props(board: Rect2, cell_size: float) -> void:
	var strip := board.position.x
	var pavement := _city_theme() == "city"
	var spots: Array = [
		[0.08, CITY_LANTERNS["lamp_a"], LAMP_SCALE],
		[0.27, CITY_KERB_PROPS["bin"] if pavement else CITY_TREES["tree_a"], TREE_SCALE],
		[0.46, CITY_LANTERNS["lamp_c"], LAMP_SCALE],
		[0.65, CITY_KERB_PROPS["hydrant"] if pavement else CITY_TREES["tree_b"], TREE_SCALE],
		[0.84, CITY_LANTERNS["lamp_b"], LAMP_SCALE],
	]
	var ground: Array = []
	for slot in range(spots.size()):
		var y := board.position.y + board.size.y * float(spots[slot][0])
		ground.append([Vector2(board.position.x - strip * 0.5, y), spots[slot][1], float(spots[slot][2])])
		ground.append([Vector2(board.end.x + strip * 0.5, y + board.size.y * 0.11), spots[slot][1], float(spots[slot][2])])
	var drives: Array = []
	for lane in goal_lanes():
		drives.append(_screen_lane_rect(board, cell_size, lane).grow(cell_size * 0.25))
	for item: Array in ground:
		var sprite: Rect2 = item[1]
		var scale := minf(float(item[2]), strip * 0.9 / sprite.size.x)
		var size := sprite.size * scale
		var rect := Rect2(item[0] - Vector2(size.x * 0.5, size.y), size)
		var clear := true
		for drive: Rect2 in drives:
			if drive.intersects(rect):
				clear = false
				break
		if clear:
			_draw_pack_sprite(sprite, item[0], scale)

## The level's name beside the close button and the move counter at the far right, all on
## the line of the close button at the top of the screen. The glyph size follows the length
## of the two strings so they always fit between the button and the margin.
func _draw_header(viewport: Vector2, board: Rect2, cell_size: float) -> void:
	var close: Rect2 = game_button_rects(viewport, board)["close"]
	var title := str(current_level_data().get("name", "")).to_upper()
	var counter := move_counter_text()
	var title_size := _pixel_text_size(title, 1.0)
	var counter_size := _pixel_text_size(counter, 1.0)
	var gap := float(GLYPH_WIDTH + GLYPH_GAP) * 3.0
	var left := close.end.x + viewport.x * 0.04
	var right := viewport.x - close.position.x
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
	var size := units * pixel
	_draw_pixel_text(value, rect.get_center().x - size.x * 0.5, rect.get_center().y - size.y * 0.5, pixel, colour)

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

## The controls: close in the page's top-left corner, undo and reset in the foot's two corners
## so they keep well clear of the board and of the exits along its edges.
func game_button_rects(viewport: Vector2, board: Rect2) -> Dictionary:
	var cell_size := board.size.x / float(BOARD_SIZE)
	var size := Vector2.ONE * cell_size
	var close_size := cell_size * 0.7
	var margin := clampf(cell_size * 0.3, 12.0, minf(board.position.x, viewport.x * 0.035))
	var foot := viewport.y - size.y - maxf(margin, viewport.y * 0.02)
	return {
		"close": Rect2(Vector2(margin, margin), Vector2.ONE * close_size),
		"undo": Rect2(Vector2(viewport.x - margin - size.x, foot), size),
		"reset": Rect2(Vector2(margin, foot), size),
	}

func _draw_controls(controls: Dictionary) -> void:
	_draw_road_button(controls["close"])
	_draw_pixel_icon(CLOSE_ICON, controls["close"], CLOSE_RED)
	_draw_road_button(controls["undo"])
	_draw_pixel_text_in("UNDO", controls["undo"], Color(_play_ink(), 0.92 if not won and not move_history.is_empty() else 0.3))
	_draw_road_button(controls["reset"])
	_draw_pixel_text_in("RESET", controls["reset"], _play_ink())

## Every control is cut from the road's own materials: an asphalt face inside a
## kerbed outline with rounded corners. A button wider than it is tall - the level creator's
## pill buttons and its name plate - keeps its corners and its kerb in proportion to its
## height, so the kerb does not eat the face from the two long sides.
func _draw_road_button(rect: Rect2, fill := Color(0, 0, 0, 0), rim := Color(0, 0, 0, 0)) -> void:
	var short := minf(rect.size.x, rect.size.y)
	_draw_road_surface(rect, minf(rect.size.x * 0.18, short * 0.5), maxf(2.0, minf(rect.size.x * 0.055, short * 0.12)), fill, rim)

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
	var size := Vector2(board.size.x * 0.86, cell_size * 3.55)
	return Rect2(board.get_center() - size * 0.5, size)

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

func _draw_win_popup(board: Rect2, cell_size: float) -> void:
	var screen := Rect2(Vector2.ZERO, get_viewport_rect().size)
	draw_rect(screen, Color("#0d1208", 0.58))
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
		_draw_pixel_icon(STAR_ICON, star, STAR if index < earned_stars else Color("#ffffff", 0.16), 0.96)
	cursor += star_size + cell_size * 0.22

	var run := "%d MOVES   PAR %d" % [moves_used(), par_of(level_index)] if par_of(level_index) > 0 else "%d MOVES" % moves_used()
	_draw_pixel_text_at_centre(run, inner.get_center().x, cursor, _pixel_fit(run, cell_size * 0.05, inner.size.x), Color("#ffffff", 0.82))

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
	_start_street_car()
	_announce_street_car()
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

func _back_button_rect(viewport: Vector2) -> Rect2:
	var margin := viewport.x * 0.045
	return Rect2(Vector2(margin, margin), Vector2.ONE * viewport.x * 0.10)

func _draw_block(board: Rect2, cell_size: float, block_index: int, block: Dictionary) -> void:
	if delivered.has(block_index) and not exit_slides.has(block_index):
		return
	var position := Vector2(float(block["col"]), float(block["row"]))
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
	_draw_vehicle(Rect2(board.position + position * cell_size + held, span * cell_size), block_index, block, trim)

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
	var suffix := "h" if bool(block["horizontal"]) else "v"
	if PuzzleRules.is_taxi(block):
		return "taxi_%s_%s" % [TAXI_COLOR, suffix]
	if PuzzleRules.is_target(block):
		return "civic_%s_%s" % [block_colors[block_index], suffix]
	var kind := str(VEHICLE_KINDS.get(int(block["length"]), "suv"))
	return "%s_%s_%s" % [kind, block_colors[block_index], suffix]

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

## The screen is all grass. The board sits on it as a rounded asphalt plaza, and the
## goal cars' lanes run right across the screen and off both edges, so the roads read
## as passing through the level rather than stopping at it.
func _draw_road(board: Rect2, cell_size: float, confined := false) -> void:
	var radius := cell_size * 0.12
	if not confined:
		for lane in goal_lanes():
			_draw_screen_lane(board, cell_size, lane)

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
	var screen := Rect2(Vector2.ZERO, get_viewport_rect().size)
	var index := int(lane["index"])
	if str(lane["axis"]) == "row":
		return _pixel_aligned(Rect2(Vector2(screen.position.x, board.position.y + float(index) * cell_size), Vector2(screen.size.x, cell_size)))
	return _pixel_aligned(Rect2(Vector2(board.position.x + float(index) * cell_size, screen.position.y), Vector2(cell_size, screen.size.y)))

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
	var screen := get_viewport_rect().size
	var lane_width := cell_size - 6.0
	var square := lane_width / 6.0
	for bay in exit_bays():
		var side := str(bay["side"])
		if side == "W" or side == "N":
			continue
		if side == "E":
			var origin := Vector2(board.end.x, board.position.y + (float(bay["row"]) + 0.5) * cell_size - lane_width * 0.5)
			var limit := screen.x - board.end.x
			for row in range(maxi(1, ceili(limit / square))):
				for column in range(6):
					var colour := FINISH_LIGHT if (row + column) % 2 == 0 else FINISH_DARK
					var pos := origin + Vector2(float(row) * square, float(column) * square)
					var size := Vector2(minf(square * 1.02, screen.x - pos.x), square)
					if size.x > 0.0:
						draw_rect(Rect2(pos, size), colour)
		else:
			var origin := Vector2(board.position.x + (float(bay["col"]) + 0.5) * cell_size - lane_width * 0.5, board.end.y)
			var limit := screen.y - board.end.y
			for row in range(maxi(1, ceili(limit / square))):
				for column in range(6):
					var colour := FINISH_LIGHT if (row + column) % 2 == 0 else FINISH_DARK
					var pos := origin + Vector2(float(column) * square, float(row) * square)
					var size := Vector2(square, minf(square * 1.02, screen.y - pos.y))
					if size.y > 0.0:
						draw_rect(Rect2(pos, size), colour)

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
	var screen := get_viewport_rect().size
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
			_drive_edges(board.end.x + radius, screen.x, top, bottom, cell_size, true)
		"N":
			_drive_edges(board.position.y - radius, 0.0, left_x, right_x, cell_size, false)
		_:
			_drive_edges(board.end.y + radius, screen.y, left_x, right_x, cell_size, false)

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
## look and music come along with it. A world that is still locked cannot lend its creator, so
## opening from its page starts under the last ruleset the player has unlocked. A draft already
## on the board is picked up where it was left; a fresh one starts with just the goal cars the
## ruleset asks for.
func open_creator() -> void:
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
	_creator_ready()
	_creator_sync_goals()
	_assign_block_colors()
	_update_music()
	queue_redraw()

## The ruleset the creator opens under: the world on show when that world is open, and the
## last world the player has unlocked when it is not.
func _creator_starting_ruleset() -> int:
	if world_is_unlocked(clampi(world_index, 0, worlds.size() - 1)):
		return clampi(world_index, 0, worlds.size() - 1)
	var best := 0
	for index in range(worlds.size()):
		if world_is_unlocked(index):
			best = index
	return best

## Whether a ruleset can be used: a world's rules come with the world, so its creator opens only
## once the player has unlocked it.
func _creator_ruleset_open(index: int) -> bool:
	return world_is_unlocked(clampi(index, 0, worlds.size() - 1))

## Back to the world map, at the world whose ruleset the creator was left on. A name being
## typed is taken with it, so nothing the player wrote is dropped on the way out.
func _leave_creator() -> void:
	if creator_renaming:
		_finish_creator_rename()
	creator_saved_open = false
	creator_saved_message = ""
	creator_selected = -1
	creator_message = ""
	screen = "worlds"
	world_scroll = float(world_index)
	_stop_world_settle()
	_update_music()
	queue_redraw()

## Puts the draft back on the board with the creator's own state cleared: whatever a level
## being played or a win left behind is put away first, so the editor draws and drags the
## draft exactly as the level screen draws and drags a level.
func _creator_ready() -> void:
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

## The editor's own message line: the default hint when it is empty, and a warning colour for
## anything that stopped the edit from happening.
func _creator_say(text: String, bad := false) -> void:
	creator_message = text
	creator_message_bad = bad

## The rules the draft is built under: the rule of the world whose ruleset is selected.
func _creator_rule() -> String:
	return str(worlds[clampi(creator_ruleset, 0, worlds.size() - 1)].get("rule", "classic"))

## The ruleset a ruleset button carries: the last word of its world's name - VILLAGE, TOWN,
## CITY - which is short enough to read on a button.
func _creator_rule_label(index: int) -> String:
	var name := str(worlds[index]["name"]).to_upper()
	var words := name.split(" ", false)
	return words[words.size() - 1] if not words.is_empty() else name

## Chooses the ruleset the draft is built under. The rules, the look and the music of that
## world change over together, since the theme and the track both follow `world_index`. A
## locked world's ruleset stays shut and says how many stars it wants.
func _set_creator_ruleset(index: int) -> void:
	var wanted := clampi(index, 0, worlds.size() - 1)
	if wanted == creator_ruleset:
		return
	if not _creator_ruleset_open(wanted):
		_creator_say("%s IS LOCKED - NEED %d STARS" % [_creator_rule_label(wanted), int(worlds[wanted].get("stars_required", 0))], true)
		play_sfx("press")
		queue_redraw()
		return
	creator_ruleset = wanted
	world_index = wanted
	creator_selected = -1
	creator_message = ""
	creator_message_bad = false
	_creator_sync_goals()
	_assign_block_colors()
	_update_music()
	play_sfx("select")
	queue_redraw()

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

## The piece buttons the selected ruleset offers, in the order they are laid out.
func _creator_palette_keys() -> Array:
	var keys: Array = ["len2", "len3", "len4", "horiz", "vert"]
	if _creator_taxi_allowed():
		keys.append("taxi")
	return keys

## The car the brush is set to draw: its length, whether it lies across or down the board, and
## whether it is a taxi (always the two-cell cab).
func _creator_brush_block() -> Dictionary:
	var block := {
		"row": 0,
		"col": 0,
		"length": creator_length,
		"horizontal": creator_horizontal,
	}
	if creator_taxi and _creator_taxi_allowed():
		block["length"] = 2
		block["taxi"] = true
	return block

## Picks up a piece from the palette. A longer car or a taxi takes over the brush in place of
## whatever it was set to, and any car that was selected is let go.
func _creator_pick_brush(key: String) -> void:
	creator_selected = -1
	_creator_say("")
	match key:
		"len2":
			creator_length = 2
			creator_taxi = false
		"len3":
			creator_length = 3
			creator_taxi = false
		"len4":
			creator_length = 4
			creator_taxi = false
		"horiz":
			creator_horizontal = true
		"vert":
			creator_horizontal = false
		"taxi":
			creator_taxi = true
			creator_length = 2
	play_sfx("press")
	queue_redraw()

## The anchor nearest the tapped square that sets the car down over it - starting on the square
## itself and reaching away from the finger, shifting back only when the car would run off the
## board or into something. -1 when there is no room for it there at all.
func _creator_anchor_for(block: Dictionary, cell: Vector2i) -> int:
	var length := int(block["length"])
	var at := cell.x if bool(block["horizontal"]) else cell.y
	for offset in range(length):
		var anchor_value := at - offset
		if _creator_fits(block, anchor_value, -1):
			return anchor_value
	return -1

## Moves the car at `index` to `anchor_value` if it fits there, telling the caller whether it
## moved. A goal car stops one square short of its exit, since a level cannot start with one
## of its goal cars already gone.
func _creator_move_block(index: int, anchor_value: int) -> bool:
	var block: Dictionary = current_blocks[index]
	var length := int(block["length"])
	if anchor_value < 0 or anchor_value + length > BOARD_SIZE:
		return false
	if PuzzleRules.is_target(block) and anchor_value > BOARD_SIZE - length - 1:
		return false
	if not _creator_fits(block, anchor_value, index):
		return false
	PuzzleRules.set_anchor(block, anchor_value)
	return true

## How far the car at `index` can be pulled back and forward without touching anything, in
## cells. A goal car stops one square short of its exit.
func _creator_drag_room(index: int) -> Array:
	var behind := PuzzleRules.free_run(current_blocks, drag_start_positions, index, -1, {})
	var ahead := PuzzleRules.free_run(current_blocks, drag_start_positions, index, 1, {})
	if PuzzleRules.is_target(current_blocks[index]):
		var last := BOARD_SIZE - int(current_blocks[index]["length"]) - 1
		ahead = mini(ahead, maxi(0, last - int(drag_start_positions[index])))
	return [behind, ahead]

## The preview while a car is held in the creator: it follows the finger along its own lane,
## but never further than the room it has on the board.
func _creator_drag(position: Vector2) -> void:
	var board: Rect2 = _creator_rects(get_viewport_rect().size)["board"]
	var cell_size := board.size.x / float(BOARD_SIZE)
	var block: Dictionary = current_blocks[dragging_block]
	var delta := position.x - pointer_origin.x if bool(block["horizontal"]) else position.y - pointer_origin.y
	var room := _creator_drag_room(dragging_block)
	drag_offset = clampf(delta, -float(room[0]) * cell_size, float(room[1]) * cell_size)
	queue_redraw()

## Letting go in the creator: a car that was dragged settles into the cell it was pulled to,
## and anything else is a tap on the board or on one of the controls.
func _creator_pointer_up(position: Vector2) -> void:
	if creator_saved_open:
		if pointer_origin.distance_to(position) < 14.0:
			_handle_creator_tap(position)
		return
	if dragging_block >= 0 and dragging_block < current_blocks.size():
		var board: Rect2 = _creator_rects(get_viewport_rect().size)["board"]
		var cell_size := board.size.x / float(BOARD_SIZE)
		var steps := roundi(drag_offset / cell_size) if pointer_origin.distance_to(position) >= 14.0 else 0
		if steps != 0 and _creator_move_block(dragging_block, int(drag_start_positions[dragging_block]) + steps):
			creator_selected = dragging_block
			_assign_block_colors()
			_creator_say("")
			play_sfx("swipe")
		elif steps != 0:
			_creator_say("IT DOES NOT FIT THERE", true)
		else:
			creator_selected = dragging_block
			_creator_say("")
			play_sfx("press")
		return
	if pointer_origin.distance_to(position) < 14.0:
		_handle_creator_tap(position)

## Tapping the board: on a car it picks that car for ROTATE and DELETE, on an empty square it
## sets the brush's car down there if it fits.
func _creator_tap_board(position: Vector2, board: Rect2) -> void:
	var cell_size := board.size.x / float(BOARD_SIZE)
	var offset := (position - board.position) / cell_size
	var cell := Vector2i(int(floor(offset.x)), int(floor(offset.y)))
	if cell.x < 0 or cell.y < 0 or cell.x >= BOARD_SIZE or cell.y >= BOARD_SIZE:
		return
	var index := _block_at_position(position, board)
	if index >= 0:
		creator_selected = index
		_creator_say("")
		play_sfx("press")
		return
	var block := _creator_brush_block()
	block["row"] = cell.y
	block["col"] = cell.x
	var anchor_value := _creator_anchor_for(block, cell)
	if anchor_value < 0:
		_creator_say("NO ROOM THERE", true)
		return
	PuzzleRules.set_anchor(block, anchor_value)
	current_blocks.append(block)
	creator_selected = current_blocks.size() - 1
	_assign_block_colors()
	_creator_say("")
	play_sfx("swipe")

## Turns the selected car a quarter turn on the square it stands on, when the turned car still
## fits on the board and clear of the traffic.
func _creator_rotate() -> void:
	if creator_selected < 0 or creator_selected >= current_blocks.size():
		_creator_say("TAP A CAR TO SELECT IT", true)
		queue_redraw()
		return
	var block: Dictionary = current_blocks[creator_selected]
	if PuzzleRules.is_target(block):
		_creator_say("GOAL CARS STAY ON THEIR LANE", true)
		queue_redraw()
		return
	var turned: Dictionary = block.duplicate()
	turned["horizontal"] = not bool(block["horizontal"])
	if not _creator_fits(turned, PuzzleRules.anchor(turned), creator_selected):
		_creator_say("IT DOES NOT FIT THERE", true)
		queue_redraw()
		return
	current_blocks[creator_selected] = turned
	_assign_block_colors()
	_creator_say("")
	play_sfx("swipe")
	queue_redraw()

## Takes the selected car off the board. The goal cars belong to the ruleset, so they stay.
func _creator_delete_selected() -> void:
	if creator_selected < 0 or creator_selected >= current_blocks.size():
		_creator_say("TAP A CAR TO SELECT IT", true)
		queue_redraw()
		return
	if PuzzleRules.is_target(current_blocks[creator_selected]):
		_creator_say("GOAL CARS CANNOT BE REMOVED", true)
		queue_redraw()
		return
	current_blocks.remove_at(creator_selected)
	creator_selected = -1
	_assign_block_colors()
	_creator_say("")
	play_sfx("press")
	queue_redraw()

## Back to a clean sheet: the goal cars the ruleset wants, on the squares they start on, and
## nothing else - ready to be saved as a new level rather than over the one the draft came
## from.
func _creator_clear() -> void:
	creator_selected = -1
	creator_editing_id = -1
	creator_name = ""
	current_blocks.clear()
	_creator_sync_goals()
	_assign_block_colors()
	_creator_say("NEW LEVEL")
	play_sfx("press")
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

## The name field the keyboard types into: a bare text field with no box of its own, laid over
## the name plate in the header while the name is being edited. Focus opens the on-screen
## keyboard on a phone.
func _build_creator_name_field() -> void:
	name_field = LineEdit.new()
	name_field.name = "CreatorName"
	name_field.max_length = CREATOR_NAME_LENGTH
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
	name_field.text_submitted.connect(_on_creator_name_submitted)
	name_field.focus_exited.connect(_finish_creator_rename)
	add_child(name_field)

## Starts renaming the draft: the name field is laid over the name plate, filled with the name
## the draft has now and given the keyboard's focus.
func _begin_creator_rename() -> void:
	if name_field == null or creator_renaming:
		return
	creator_renaming = true
	var plate: Rect2 = _creator_rects(get_viewport_rect().size)["name"]
	var inset := plate.size.y * 0.12
	name_field.position = plate.position + Vector2(inset, 0.0)
	name_field.size = Vector2(plate.size.x - inset * 2.0, plate.size.y)
	name_field.add_theme_font_size_override("font_size", int(plate.size.y * 0.42))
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

## What a tap on the creator screen does: the overlay while it is up, the ruleset buttons, the
## piece palette, the action buttons, or the board itself.
func _handle_creator_tap(position: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if creator_saved_open:
		_handle_creator_saved_tap(position, viewport)
		return
	var rects := _creator_rects(viewport)
	if (rects["back"] as Rect2).has_point(position):
		play_sfx("press")
		_leave_creator()
		return
	if (rects["name"] as Rect2).has_point(position):
		_begin_creator_rename()
		return
	for index in range(worlds.size()):
		if (rects["rule%d" % index] as Rect2).has_point(position):
			_set_creator_ruleset(index)
			return
	for key in _creator_palette_keys():
		if (rects[str(key)] as Rect2).has_point(position):
			_creator_pick_brush(str(key))
			return
	for key in ["rotate", "delete", "clear", "play", "save", "saved"]:
		if (rects[str(key)] as Rect2).has_point(position):
			_creator_action(str(key))
			return
	if (rects["board"] as Rect2).has_point(position):
		_creator_tap_board(position, rects["board"])

func _creator_action(key: String) -> void:
	match key:
		"rotate":
			_creator_rotate()
		"delete":
			_creator_delete_selected()
		"clear":
			_creator_clear()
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
func _handle_creator_saved_tap(position: Vector2, viewport: Vector2) -> void:
	var layout := _creator_saved_rows(viewport)
	if (layout["prev"] as Rect2).has_point(position):
		creator_saved_message = ""
		if creator_saved_page > 0:
			creator_saved_page -= 1
			play_sfx("swipe")
		queue_redraw()
		return
	if (layout["next"] as Rect2).has_point(position):
		creator_saved_message = ""
		if creator_saved_page < _creator_saved_page_count() - 1:
			creator_saved_page += 1
			play_sfx("swipe")
		queue_redraw()
		return
	if (layout["done"] as Rect2).has_point(position):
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
		if (entry["play"] as Rect2).has_point(position):
			if locked:
				creator_saved_message = "%s IS LOCKED" % _creator_rule_label(ruleset)
				play_sfx("press")
				queue_redraw()
				return
			_creator_play_saved(saved)
			return
		if (entry["load"] as Rect2).has_point(position):
			if locked:
				creator_saved_message = "%s IS LOCKED" % _creator_rule_label(ruleset)
				play_sfx("press")
				queue_redraw()
				return
			creator_load(saved)
			play_sfx("select")
			return
		if (entry["delete"] as Rect2).has_point(position):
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

## Where everything on the creator screen sits: the back arrow, the level's name plate, the
## three ruleset buttons, the editing board, the row of piece buttons and the two rows of
## actions. The board takes whatever room the rows leave it, so it is as big as the screen
## allows.
func _creator_rects(viewport: Vector2) -> Dictionary:
	var margin := viewport.x * 0.045
	var width := viewport.x - margin * 2.0
	var gap := viewport.x * 0.012
	var row_height := viewport.y * 0.052
	var back := _back_button_rect(viewport)
	var rects := {"back": back}
	var name_left := back.end.x + viewport.x * 0.03
	rects["name"] = Rect2(Vector2(name_left, back.position.y), Vector2(viewport.x - margin - name_left, back.size.y))

	var rules_top := back.end.y + viewport.y * 0.035
	var rules_height := viewport.y * 0.05
	var rule_width := (width - gap * 2.0) / 3.0
	for index in range(worlds.size()):
		rects["rule%d" % index] = Rect2(Vector2(margin + float(index) * (rule_width + gap), rules_top), Vector2(rule_width, rules_height))

	# the rows of controls stack up from the foot of the screen, and the board takes the room
	# left between them and the ruleset buttons
	var bottom := viewport.y - margin
	var action2_top := bottom - row_height
	var action1_top := action2_top - gap - row_height
	var palette_top := action1_top - gap - row_height
	var status_height := viewport.y * 0.034
	var status_top := palette_top - gap - status_height
	var board_top := rules_top + rules_height + viewport.y * 0.03
	var board_bottom := status_top - gap
	var board_size := maxf(minf(width, board_bottom - board_top), 240.0)
	rects["board"] = Rect2(Vector2((viewport.x - board_size) * 0.5, board_top + maxf(0.0, board_bottom - board_top - board_size) * 0.5), Vector2.ONE * board_size)
	rects["status"] = Rect2(Vector2(margin, status_top), Vector2(width, status_height))

	var palette := _creator_palette_keys()
	var palette_width := (width - gap * float(palette.size() - 1)) / float(palette.size())
	for slot in range(palette.size()):
		rects[str(palette[slot])] = Rect2(Vector2(margin + float(slot) * (palette_width + gap), palette_top), Vector2(palette_width, row_height))

	var action_width := (width - gap * 2.0) / 3.0
	var rows: Array = [["rotate", "delete", "clear"], ["play", "save", "saved"]]
	for row in range(rows.size()):
		var top := action1_top if row == 0 else action2_top
		for slot in range(3):
			rects[str(rows[row][slot])] = Rect2(Vector2(margin + float(slot) * (action_width + gap), top), Vector2(action_width, row_height))
	return rects

## The creator screen: the draft on the board in the ruleset's own world - its ground, its
## road, its goal lanes and its cars - with the ruleset buttons above and the piece brush and
## actions below.
func _draw_creator(viewport: Vector2) -> void:
	var rects := _creator_rects(viewport)
	var board: Rect2 = rects["board"]
	var cell_size := board.size.x / float(BOARD_SIZE)
	_draw_play_ground(viewport, board, cell_size)
	# the lanes stop at the edge of the board here: the game runs them out of the screen, but
	# the editor has controls all round the board that they would run across
	_draw_road(board, cell_size, true)
	_draw_play_props(board, cell_size)
	for block_index in range(current_blocks.size()):
		_draw_block(board, cell_size, block_index, current_blocks[block_index])
	_draw_creator_selection(board, cell_size)
	_draw_creator_header(rects)
	_draw_creator_rules(rects)
	_draw_creator_status(viewport, rects)
	_draw_creator_palette(rects)
	_draw_creator_actions(rects)
	if creator_saved_open:
		_draw_creator_saved(viewport)

## The car the editor's actions would act on, ringed in white and teal so it is clear what
## ROTATE and DELETE are about.
func _draw_creator_selection(board: Rect2, cell_size: float) -> void:
	if creator_selected < 0 or creator_selected >= current_blocks.size():
		return
	var block: Dictionary = current_blocks[creator_selected]
	var position := Vector2(float(block["col"]), float(block["row"]))
	var span := Vector2(float(block["length"]), 1.0) if bool(block["horizontal"]) else Vector2(1.0, float(block["length"]))
	var held := Vector2.ZERO
	if creator_selected == dragging_block and not is_zero_approx(drag_offset):
		held = Vector2(drag_offset, 0.0) if bool(block["horizontal"]) else Vector2(0.0, drag_offset)
	var rect := Rect2(board.position + position * cell_size + held, span * cell_size)
	draw_rect(rect.grow(-cell_size * 0.06), Color("#ffffff", 0.95), false, maxf(2.0, cell_size * 0.05))
	draw_rect(rect.grow(-cell_size * 0.14), Color("#53ddbf", 0.9), false, maxf(1.5, cell_size * 0.025))

## The back arrow and the level's name plate, on the line of the arrow. The plate is the
## level's name, and tapping it opens the keyboard to rename the level; while the name is being
## typed the plate carries the accent colour and the name field sits over it, drawing the
## letters.
func _draw_creator_header(rects: Dictionary) -> void:
	var back: Rect2 = rects["back"]
	_draw_road_button(back)
	_draw_pixel_icon(UNDO_ICON, back, _play_ink(), 0.62)
	var plate: Rect2 = rects["name"]
	if creator_renaming:
		_draw_road_button(plate, ACCENT, ACCENT.darkened(0.45))
		return
	_draw_road_button(plate)
	_draw_pixel_text_in(_creator_name(), plate, _play_ink())

## The three rulesets, by the name of the world whose rules they are. The one in use carries
## the accent colour, so it is plain which world's rules, look and music the draft is under. A
## ruleset whose world is still locked wears a padlock instead of being offered.
func _draw_creator_rules(rects: Dictionary) -> void:
	for index in range(worlds.size()):
		var rect: Rect2 = rects["rule%d" % index]
		var label := _creator_rule_label(index)
		if index == creator_ruleset:
			_draw_road_button(rect, ACCENT, ACCENT.darkened(0.45))
			_draw_pixel_text_in(label, rect, Color("#0b2420"))
			continue
		_draw_road_button(rect)
		if not _creator_ruleset_open(index):
			var ink := Color(_play_ink(), 0.55)
			var lock := Rect2(Vector2(rect.position.x + rect.size.x * 0.12, rect.get_center().y - rect.size.y * 0.3), Vector2(rect.size.y * 0.6, rect.size.y * 0.6))
			_draw_pixel_icon(LOCK_ICON, lock, ink, 0.8)
			var label_rect := Rect2(Vector2(rect.position.x + rect.size.x * 0.3, rect.position.y), Vector2(rect.size.x * 0.62, rect.size.y))
			_draw_pixel_text_in(label, label_rect, ink)
			continue
		_draw_pixel_text_in(label, rect, _play_ink())

## What the editor is telling the player: how to use it, or why the last thing they tried did
## not happen.
func _draw_creator_status(viewport: Vector2, rects: Dictionary) -> void:
	var rect: Rect2 = rects["status"]
	var message := creator_message if not creator_message.is_empty() else "TAP A SQUARE TO PLACE - TAP A CAR TO SELECT"
	var pixel := _pixel_fit(message, viewport.x * 0.0062, rect.size.x)
	var colour := Color("#7a1b1b") if creator_message_bad else CITY_INK
	_draw_pixel_text_at_centre(message, rect.get_center().x, rect.get_center().y - float(GLYPH_HEIGHT) * pixel * 0.5, pixel, colour)

## The piece palette: the length of the car, the way it lies, and - in a world with taxis -
## the taxi itself, with the brush in hand picked out in the accent colour.
func _draw_creator_palette(rects: Dictionary) -> void:
	for key in _creator_palette_keys():
		var name := str(key)
		var rect: Rect2 = rects[name]
		var label := _creator_palette_label(name)
		if _creator_brush_active(name):
			_draw_road_button(rect, ACCENT, ACCENT.darkened(0.45))
			_draw_pixel_text_in(label, rect, Color("#0b2420"))
			continue
		_draw_road_button(rect)
		_draw_pixel_text_in(label, rect, _play_ink())

## What a piece button is called: the three car lengths by their length in squares, the two
## ways a car can lie by the first letter of each, and the taxi by its name. A taxi is always
## two squares long, so the two-length button stays lit while the taxi is in hand.
func _creator_palette_label(key: String) -> String:
	match key:
		"len2":
			return "2"
		"len3":
			return "3"
		"len4":
			return "4"
		"horiz":
			return "H"
		"vert":
			return "V"
		"taxi":
			return "TAXI"
	return ""

func _creator_brush_active(key: String) -> bool:
	match key:
		"len2":
			return creator_length == 2
		"len3":
			return creator_length == 3
		"len4":
			return creator_length == 4
		"horiz":
			return creator_horizontal
		"vert":
			return not creator_horizontal
		"taxi":
			return creator_taxi
	return false

## The two rows of actions: what ROTATE and DELETE can do to the selected car beside CLEAR,
## then PLAY, SAVE and the saved-levels card.
func _draw_creator_actions(rects: Dictionary) -> void:
	var armed := creator_selected >= 0 and creator_selected < current_blocks.size()
	for key in ["rotate", "delete", "clear"]:
		var name := str(key)
		var rect: Rect2 = rects[name]
		_draw_road_button(rect)
		var ink := _play_ink()
		if name != "clear" and not armed:
			ink = Color(ink, 0.32)
		_draw_pixel_text_in(name.to_upper(), rect, ink)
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
		var name := str(saved.get("name", "CUSTOM")).to_upper()
		var text_left := row.position.x + row.size.x * 0.03
		var text_width := float(entry["text_right"]) - text_left
		var name_pixel := _pixel_fit(name, row.size.y * 0.26, text_width)
		_draw_pixel_text(name, text_left, row.position.y + row.size.y * 0.16, name_pixel, Color("#f7f1e4"))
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

func _pointer_down(position: Vector2) -> void:
	pointer_active = true
	pointer_origin = position
	dragging_block = -1
	drag_pending = false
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
		return
	if screen == "creator":
		if creator_renaming:
			# a tap anywhere off the name field finishes the renaming, and does nothing else
			_finish_creator_rename()
			pointer_active = false
			return
		if creator_saved_open:
			return
		var board: Rect2 = _creator_rects(get_viewport_rect().size)["board"]
		if not board.has_point(position):
			return
		var grabbed := _block_at_position(position, board)
		if grabbed < 0:
			return
		dragging_block = grabbed
		drag_offset = 0.0
		drag_start_positions = PuzzleRules.start_positions(current_blocks)
		drag_delivered.clear()
		return
	if screen != "game" or won or clearing or entering or _moves_exhausted():
		return
	var board := _board_rect(get_viewport_rect().size)
	if not board.has_point(position):
		return
	var index := _block_at_position(position, board)
	if index < 0 or delivered.has(index):
		return
	dragging_block = index
	drag_offset = 0.0
	drag_start_positions = PuzzleRules.start_positions(current_blocks)
	drag_delivered = delivered.duplicate()

func _pointer_move(position: Vector2) -> void:
	if settings_open:
		return
	if screen == "worlds":
		if pointer_active:
			_drag_world(position)
		return
	if screen == "levels":
		if pointer_active:
			_drag_level(position)
		return
	if screen == "creator":
		if pointer_active and dragging_block >= 0 and dragging_block < current_blocks.size():
			_creator_drag(position)
		return
	if dragging_block < 0 or won:
		return
	var board := _board_rect(get_viewport_rect().size)
	var cell_size := board.size.x / BOARD_SIZE
	var block: Dictionary = current_blocks[dragging_block]
	if PuzzleRules.is_taxi(block):
		# a taxi is driven, not pushed: a swipe along its lane sends it on its way
		var swipe := _drag_cells(position, block, cell_size)
		if absf(swipe) >= TAXI_SWIPE and _drive_taxi(dragging_block, 1 if swipe > 0.0 else -1):
			dragging_block = -1
		return
	var horizontal := bool(block["horizontal"])
	var delta := position.x - pointer_origin.x if horizontal else position.y - pointer_origin.y
	var ahead := PuzzleRules.free_run(current_blocks, drag_start_positions, dragging_block, 1, drag_delivered)
	var behind := PuzzleRules.free_run(current_blocks, drag_start_positions, dragging_block, -1, drag_delivered)
	drag_offset = clampf(delta, -float(behind) * cell_size, float(ahead) * cell_size)
	queue_redraw()

## How far the finger has travelled along a car's own lane, in cells, since it went down.
func _drag_cells(position: Vector2, block: Dictionary, cell_size: float) -> float:
	var delta := position.x - pointer_origin.x if bool(block["horizontal"]) else position.y - pointer_origin.y
	return delta / cell_size

func _apply_drag(requested: int) -> void:
	if dragging_block < 0:
		return
	var sign := 1 if requested > 0 else -1
	var limit := PuzzleRules.free_run(current_blocks, drag_start_positions, dragging_block, sign, drag_delivered)
	var distance := mini(absi(requested), limit)
	PuzzleRules.set_anchor(current_blocks[dragging_block], int(drag_start_positions[dragging_block]) + sign * distance)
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

func _pointer_up(position: Vector2) -> void:
	if not pointer_active:
		return
	if settings_open:
		# a tap on the menu is all it takes; nothing was dragged
		if pointer_origin.distance_to(position) < 14.0:
			_handle_tap(position)
		pointer_active = false
		queue_redraw()
		return
	if screen == "creator":
		_creator_pointer_up(position)
		pointer_active = false
		dragging_block = -1
		drag_offset = 0.0
		queue_redraw()
		return
	if dragging_block >= 0:
		var cell_size := _board_rect(get_viewport_rect().size).size.x / BOARD_SIZE
		if PuzzleRules.is_taxi(current_blocks[dragging_block]):
			# a swipe that ended without one being read on the way still drives the taxi
			var swipe := _drag_cells(position, current_blocks[dragging_block], cell_size)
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
		_end_world_swipe(position)
		if pointer_origin.distance_to(position) < 14.0:
			_handle_tap(position)
	elif screen == "levels":
		_end_level_swipe(position)
		if pointer_origin.distance_to(position) < 14.0:
			_handle_tap(position)
	elif pointer_origin.distance_to(position) < 14.0:
		_handle_tap(position)
	pointer_active = false
	dragging_block = -1
	queue_redraw()

## Swiping a taxi sends it down its lane until something stops it, gliding there rather than
## jumping: it is a taxi, so it goes all the way rather than the one cell it was pushed. One
## move, and a swipe across its lane drives it nowhere.
func _drive_taxi(index: int, sign: int) -> bool:
	if won or clearing or entering or _moves_exhausted():
		return false
	var block: Dictionary = current_blocks[index]
	var anchor := PuzzleRules.anchor(block)
	var positions := PuzzleRules.start_positions(current_blocks)
	var target := PuzzleRules.taxi_target(current_blocks, positions, index, sign, delivered)
	if target == anchor:
		return false
	play_sfx("swipe")
	move_history.append({"from": {index: anchor}, "delivered": delivered.duplicate()})
	PuzzleRules.set_anchor(block, target)
	_play_undo(positions, TAXI_TIME)
	_refresh_delivered()
	_try_complete()
	queue_redraw()
	return true

## Taps inside the settings card: the two switches, the button that puts it away, and
## anywhere off the card, which closes it the way a menu should.
func _handle_settings_tap(position: Vector2, viewport: Vector2) -> void:
	var rows := _settings_rows(viewport)
	if _settings_panel_rect(viewport).has_point(position):
		if rows["music"].has_point(position) or rows["music_switch"].has_point(position):
			play_sfx("toggle")
			set_music_enabled(not music_on)
			queue_redraw()
			return
		if rows["sfx"].has_point(position) or rows["sfx_switch"].has_point(position):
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
		if rows["done"].has_point(position):
			play_sfx("select")
			close_settings()
		return
	close_settings()

func _handle_tap(position: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if settings_open:
		_handle_settings_tap(position, viewport)
		return
	if settings_available() and _settings_button_rect(viewport).has_point(position):
		open_settings()
		return
	if screen == "worlds":
		if creator_button_rect(viewport).has_point(position):
			open_creator()
			return
		if world_is_unlocked(world_index) and world_card_rect(world_index).has_point(position):
			play_sfx("select")
			level_index = 0
			# onto the street before the page is set, so the car arrives with its engine
			screen = "levels"
			_show_page(progress_page())
			_announce_street_car()
			queue_redraw()
		return

	if screen == "levels":
		for slot in range(page_level_count()):
			var index := page_start() + slot
			if level_card_rect(slot).has_point(position) and level_is_unlocked(index):
				_drive_to_level(index)
				return
		if _back_button_rect(viewport).has_point(position):
			play_sfx("press")
			screen = "worlds"
			queue_redraw()
		return

	var board := _board_rect(viewport)
	var buttons := game_button_rects(viewport, board)
	if buttons["close"].has_point(position):
		play_sfx("select")
		if custom_play:
			# a test run came from the creator, so the X goes back to the draft
			_leave_custom_play()
			return
		screen = "levels"
		_start_street_car()
		_announce_street_car()
		queue_redraw()
		return
	if won:
		var cell_size := board.size.x / BOARD_SIZE
		var win_buttons := _win_button_rects(_win_panel_rect(board, cell_size), cell_size)
		if win_buttons["primary"].has_point(position):
			play_sfx("select")
			_win_primary()
		elif win_buttons["replay"].has_point(position):
			play_sfx("press")
			if custom_play:
				_begin_level(custom_blocks_start, true)
			else:
				_start_level(level_index)
		return
	if buttons["undo"].has_point(position):
		play_sfx("press")
		_undo()
		return
	if buttons["reset"].has_point(position):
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

func _block_at_position(position: Vector2, board: Rect2) -> int:
	var cell_size := board.size.x / BOARD_SIZE
	var cell := (position - board.position) / cell_size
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
	# to the page this level sits on
	screen = "game"
	_show_page(level_page_for(index))
	_begin_level(level_list()[index]["blocks"], animate)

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
	config.set_value("settings", "music", music_on)
	config.set_value("settings", "sfx", sfx_on)
	var error := config.save(progress_path)
	if error != OK:
		push_error("Could not save level progress: %s" % error_string(error))
