extends Control

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")

const BOARD_SIZE := 6
const LEVEL_COLUMNS := 5
const LEVELS_PER_PAGE := 10
const STARTING_UNLOCKED := 10
const BACKGROUND := Color("#101923")
const PANEL := Color("#1b2935")
const PANEL_LIGHT := Color("#253847")
const CELL := Color("#192732")
const TEXT := Color("#f3f5ef")
const MUTED := Color("#a6b6bd")
const ACCENT := Color("#53ddbf")
const VEHICLE_DIR := "res://assets/sprites/vehicles"
## Road surface: sampled from the Caruzzle road kit so the board matches the vehicles.
const ROAD_ASPHALT := Color("#6c6c6c")
const ROAD_GRASS := Color("#a0c070")
const ROAD_KERB := Color("#c89870")
const ROAD_LINE := Color("#8e8e8e")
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
const RULE_TAGLINES := {
	"classic": "STANDARD RULES",
	"taxi": "TAP A TAXI - IT SLIDES UNTIL BLOCKED",
	"dual": "TAP TAXIS - TWO GOAL CARS MUST ESCAPE"
}
const WARNING := Color("#ff9d65")
const STAR := Color("#f6c453")
const CLOSE_RED := Color("#e2544a")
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

var worlds: Array = LevelData.get_worlds()
## Playtesting switch: while true every world and level is open, ignoring the star
## gates. Set it to false to ship with the gates enforced.
var playtest_unlock_all := true
var screen := "worlds"
var world_index := 0
var level_index := 0
var level_page := 0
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
var drag_delivered: Dictionary = {}
var drag_pending := false
var delivered: Dictionary = {}
var move_history: Array = []
var data_error := ""
var progress_path := "user://progress.cfg"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_load_vehicle_textures()
	_load_progress()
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

# --- world and level accessors ----------------------------------------------

func world() -> Dictionary:
	return worlds[world_index]

func rule() -> String:
	return str(world().get("rule", "classic"))

func level_list() -> Array:
	return world()["levels"]

func current_level_data() -> Dictionary:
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

func world_stars(index: int) -> int:
	var total := 0
	var prefix := str(worlds[index]["id"]) + "/"
	for key in level_stars.keys():
		if str(key).begins_with(prefix):
			total += int(level_stars[key])
	return total

func world_cleared(index: int) -> int:
	var total := 0
	var prefix := str(worlds[index]["id"]) + "/"
	for key in cleared_levels.keys():
		if str(key).begins_with(prefix):
			total += 1
	return total

func world_is_unlocked(index: int) -> bool:
	if playtest_unlock_all:
		return true
	return total_stars() >= int(worlds[index].get("stars_required", 0))

func unlocked_levels() -> int:
	if playtest_unlock_all:
		return level_list().size()
	var world_id := str(world()["id"])
	var default_count := STARTING_UNLOCKED if world_index == 0 else 1
	return clampi(int(world_unlocked.get(world_id, default_count)), 1, level_list().size())

func level_is_unlocked(index: int) -> bool:
	return index < unlocked_levels()

func page_count() -> int:
	return maxi(1, ceili(float(level_list().size()) / LEVELS_PER_PAGE))

func page_start() -> int:
	return level_page * LEVELS_PER_PAGE

func page_level_count() -> int:
	return mini(LEVELS_PER_PAGE, level_list().size() - page_start())

func level_page_for(index: int) -> int:
	return index / LEVELS_PER_PAGE

func _show_page(page: int) -> void:
	level_page = clampi(page, 0, page_count() - 1)
	queue_redraw()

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
	else:
		_draw_game(viewport)

func _draw_world_select(viewport: Vector2) -> void:
	_draw_centered_text("CARUZZLE", viewport.y * 0.09, 42, TEXT)
	_draw_centered_text("Choose a world", viewport.y * 0.128, 18, MUTED)
	_draw_centered_text("%d / %d STARS" % [total_stars(), max_stars()], viewport.y * 0.175, 16, STAR)

	for index in range(worlds.size()):
		var rect := world_card_rect(index)
		var unlocked := world_is_unlocked(index)
		draw_rect(rect, PANEL if unlocked else Color("#151f28"))
		draw_rect(rect, ACCENT if index == world_index and unlocked else Color("#2a3943"), false, 2.0)
		var name_size := int(clampf(rect.size.y * 0.19, 18.0, 26.0))
		_draw_text(str(worlds[index]["name"]), rect.position.x + 20.0, rect.position.y + rect.size.y * 0.33, name_size, TEXT if unlocked else Color("#56666f"))
		_draw_text(str(RULE_TAGLINES.get(str(worlds[index]["rule"]), "")), rect.position.x + 20.0, rect.position.y + rect.size.y * 0.53, 13, MUTED if unlocked else Color("#4a5b66"))
		var progress := "%d / %d LEVELS   %d STARS" % [world_cleared(index), worlds[index]["levels"].size(), world_stars(index)]
		_draw_text(progress, rect.position.x + 20.0, rect.position.y + rect.size.y * 0.75, 13, ACCENT if unlocked else Color("#4a5b66"))
		if not unlocked:
			_draw_text("NEED %d STARS" % int(worlds[index]["stars_required"]), rect.position.x + 20.0, rect.position.y + rect.size.y * 0.92, 12, WARNING)
			_draw_lock(rect.position + Vector2(rect.size.x - 26.0, 22.0), 16.0, Color("#7f95a3"))

func world_card_rect(index: int) -> Rect2:
	var viewport := get_viewport_rect().size
	var margin := 28.0
	var gap := 18.0
	var count := maxi(1, worlds.size())
	var top := viewport.y * 0.235
	var available := viewport.y * 0.94 - top
	var height := clampf((available - gap * (count - 1)) / count, 90.0, 250.0)
	var total := height * count + gap * (count - 1)
	var offset := top + maxf(0.0, (available - total) * 0.5)
	return Rect2(Vector2(margin, offset + index * (height + gap)), Vector2(viewport.x - margin * 2.0, height))

func _draw_level_select(viewport: Vector2) -> void:
	_draw_button(_back_button_rect(viewport), "WORLDS", false)
	_draw_centered_text(str(world().get("name", "")), viewport.y * 0.10, 30, TEXT)
	_draw_centered_text(str(RULE_TAGLINES.get(rule(), "")), viewport.y * 0.142, 14, MUTED)
	_draw_centered_text("%d / %d LEVELS   %d / %d STARS" % [world_cleared(world_index), level_list().size(), world_stars(world_index), level_list().size() * 3], viewport.y * 0.178, 14, ACCENT)

	for slot in range(page_level_count()):
		var index := page_start() + slot
		var rect := level_card_rect(slot)
		var unlocked := level_is_unlocked(index)
		var key := level_key(index)
		var completed := cleared_levels.has(key)
		var fill := Color("#1d3340") if completed else PANEL if unlocked else Color("#151f28")
		draw_rect(rect, fill)
		var outline := Color("#2f6f68") if completed else Color("#2a3943")
		if index == level_index and unlocked:
			outline = ACCENT
		draw_rect(rect, outline, false, 2.0)
		var number_size := int(clampf(rect.size.y * 0.36, 13.0, 26.0))
		var center_ratio := 0.34 if completed else 0.44
		var baseline := rect.position.y + rect.size.y * center_ratio + number_size * 0.36
		_draw_text(str(index + 1), rect.position.x, baseline, number_size, TEXT if unlocked else Color("#56666f"), rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		if not unlocked:
			_draw_lock(rect.position + Vector2(rect.size.x - 14.0, 13.0), 11.0, Color("#7f95a3"))
			continue
		if completed:
			_draw_star_row(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.6), minf(6.5, rect.size.y * 0.1), int(level_stars.get(key, 0)))
		var par_size := int(clampf(rect.size.y * 0.14, 9.0, 12.0))
		_draw_text("PAR %d" % par_of(index), rect.position.x, rect.position.y + rect.size.y * 0.87, par_size, MUTED, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)

	if page_count() > 1:
		var nav := _page_button_rects(viewport)
		_draw_button(nav["prev"], "PREV", false, level_page > 0)
		_draw_button(nav["next"], "NEXT", false, level_page < page_count() - 1)
		_draw_text("%d / %d" % [level_page + 1, page_count()], nav["label"].position.x, nav["label"].position.y + nav["label"].size.y * 0.62, 20, TEXT, nav["label"].size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _level_layout() -> Dictionary:
	var viewport := get_viewport_rect().size
	var gap := 10.0
	var rows := 2
	var header_bottom := viewport.y * 0.235
	var nav_height := 60.0
	var nav_gap := 26.0
	var available := viewport.y * 0.95 - header_bottom
	var card_height := clampf((available - nav_gap - nav_height - gap * (rows - 1)) / rows, 44.0, 150.0)
	var content := card_height * rows + gap * (rows - 1) + nav_gap + nav_height
	var offset := header_bottom
	return {
		"card_height": card_height,
		"offset": offset,
		"gap": gap,
		"nav_top": offset + card_height * rows + gap * (rows - 1) + nav_gap,
		"nav_height": nav_height
	}

func level_card_rect(slot: int) -> Rect2:
	var viewport := get_viewport_rect().size
	var layout := _level_layout()
	var margin := 24.0
	var gap := float(layout["gap"])
	var card_height := float(layout["card_height"])
	var offset := float(layout["offset"])
	var card_width := (viewport.x - margin * 2.0 - gap * (LEVEL_COLUMNS - 1)) / LEVEL_COLUMNS
	var column := slot % LEVEL_COLUMNS
	var row := floori(float(slot) / LEVEL_COLUMNS)
	return Rect2(
		Vector2(margin + column * (card_width + gap), offset + row * (card_height + gap)),
		Vector2(card_width, card_height)
	)

func _page_button_rects(viewport: Vector2) -> Dictionary:
	var layout := _level_layout()
	var gap := 16.0
	var width := 116.0
	var height := float(layout["nav_height"])
	var top := float(layout["nav_top"])
	var center := viewport.x * 0.5
	return {
		"prev": Rect2(Vector2(center - width - gap - 40.0, top), Vector2(width, height)),
		"next": Rect2(Vector2(center + gap + 40.0, top), Vector2(width, height)),
		"label": Rect2(Vector2(center - 40.0, top), Vector2(80.0, height))
	}

func _draw_lock(center: Vector2, size: float, color: Color) -> void:
	draw_rect(Rect2(center - Vector2(size * 0.5, -size * 0.02), Vector2(size, size * 0.68)), color)
	draw_arc(center - Vector2(0.0, size * 0.16), size * 0.31, PI, TAU, 10, color, 1.6, true)

func _draw_star(center: Vector2, radius: float, filled: bool) -> void:
	var points := PackedVector2Array()
	for point_index in range(10):
		var angle := -PI / 2.0 + point_index * PI / 5.0
		var length := radius if point_index % 2 == 0 else radius * 0.45
		points.append(center + Vector2(cos(angle), sin(angle)) * length)
	if filled:
		draw_colored_polygon(points, STAR)
	else:
		var outline := points.duplicate()
		outline.append(points[0])
		draw_polyline(outline, Color("#4a5b66"), maxf(1.0, radius * 0.12), true)

func _draw_star_row(center: Vector2, radius: float, earned: int, dim: bool = false) -> void:
	var spacing := radius * 2.4
	for index in range(3):
		var filled := index < earned
		if dim and not filled:
			continue
		_draw_star(center + Vector2((index - 1) * spacing, 0.0), radius, filled)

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

## Grass, the road with its cars, the pixel header and the controls. Nothing else is
## drawn on the level screen.
func _draw_game(viewport: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, viewport), ROAD_GRASS)

	var board := _board_rect(viewport)
	var cell_size := board.size.x / BOARD_SIZE
	var controls := game_button_rects(viewport, board)
	_draw_road(board, cell_size)
	for block_index in range(current_blocks.size()):
		_draw_block(board, cell_size, block_index, current_blocks[block_index])
	_draw_header(board, cell_size)
	_draw_controls(controls)
	if won:
		_draw_win_popup(board, cell_size)

## The level's name on the left and the move counter on the right, both on one line
## above the board. The glyph size follows the length of the two strings so they
## always fit between the board's edges.
func _draw_header(board: Rect2, cell_size: float) -> void:
	var title := str(current_level_data().get("name", "")).to_upper()
	var counter := move_counter_text()
	var title_size := _pixel_text_size(title, 1.0)
	var counter_size := _pixel_text_size(counter, 1.0)
	var gap := float(GLYPH_WIDTH + GLYPH_GAP) * 3.0
	var pixel := minf(cell_size * 0.105, board.size.x * 0.94 / maxf(title_size.x + counter_size.x + gap, 1.0))
	var top := board.position.y - float(GLYPH_HEIGHT) * pixel - cell_size * 0.3
	_draw_pixel_text(title, board.position.x, top, pixel)
	_draw_pixel_text(counter, board.end.x - counter_size.x * pixel, top, pixel, WARNING if _moves_exhausted() else Color.WHITE)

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

## A pixel-art icon centred in `rect`, scaled so the pattern covers `coverage` of it.
func _draw_pixel_icon(icon: Array, rect: Rect2, colour: Color, coverage := 0.54) -> void:
	var rows := icon.size()
	if rows == 0:
		return
	var columns := str(icon[0]).length()
	var pixel := minf(rect.size.x * coverage / float(columns), rect.size.y * coverage / float(rows))
	var origin := rect.get_center() - Vector2(float(columns), float(rows)) * pixel * 0.5
	for row in range(rows):
		var line := str(icon[row])
		for column in range(line.length()):
			if line[column] == "#":
				draw_rect(Rect2(origin + Vector2(float(column), float(row)) * pixel, Vector2.ONE * pixel), colour)

## The moves spent so far, measured against the level's budget: e.g. `4/9`.
func move_counter_text() -> String:
	var limit := move_limit()
	return str(moves_used()) if limit <= 0 else "%d/%d" % [moves_used(), limit]

## The controls: close in the page's top-left corner, undo and reset under the board.
func game_button_rects(viewport: Vector2, board: Rect2) -> Dictionary:
	var cell_size := board.size.x / float(BOARD_SIZE)
	var size := Vector2.ONE * cell_size
	var top := board.end.y + cell_size * 0.42
	var close_size := cell_size * 0.8
	var margin := clampf(cell_size * 0.42, 12.0, minf(board.position.x, viewport.x * 0.06))
	return {
		"close": Rect2(Vector2(margin, margin), Vector2.ONE * close_size),
		"undo": Rect2(Vector2(board.get_center().x - size.x * 0.5, top), size),
		"reset": Rect2(Vector2(board.position.x, top), size),
	}

func _draw_controls(controls: Dictionary) -> void:
	_draw_road_button(controls["close"])
	_draw_pixel_icon(CLOSE_ICON, controls["close"], CLOSE_RED)
	_draw_road_button(controls["undo"])
	_draw_pixel_icon(UNDO_ICON, controls["undo"], Color("#ffffff", 0.92 if not won and not move_history.is_empty() else 0.3), 0.62)
	_draw_road_button(controls["reset"])
	_draw_pixel_text_in("RESET", controls["reset"])

## Every control is cut from the road's own materials: an asphalt face inside a
## kerbed outline with rounded corners.
func _draw_road_button(rect: Rect2) -> void:
	_draw_road_surface(rect, rect.size.x * 0.18, maxf(2.0, rect.size.x * 0.055))

func _draw_road_surface(rect: Rect2, radius: float, edge: float, fill: Color = ROAD_ASPHALT, rim: Color = ROAD_KERB) -> void:
	draw_colored_polygon(_rounded_rect_points(rect, radius), fill)
	draw_polyline(_rounded_rect_points(rect.grow(-edge * 0.5), radius - edge * 0.5), rim, edge, true)

## The card that reports the result: the stars earned, the moves a perfect run
## needs, and the two ways on from here.
func _win_panel_rect(board: Rect2, cell_size: float) -> Rect2:
	var size := Vector2(board.size.x * 0.86, cell_size * 3.55)
	return Rect2(board.get_center() - size * 0.5, size)

## The primary action first (next level, or back to the list), replay second.
func _win_button_rects(panel: Rect2, cell_size: float) -> Dictionary:
	var padding := cell_size * 0.45
	var gap := cell_size * 0.2
	var height := cell_size * 0.72
	var width := (panel.size.x - padding * 2.0 - gap) * 0.5
	var top := panel.end.y - padding - height
	var left := panel.position.x + padding
	return {
		"primary": Rect2(Vector2(left, top), Vector2(width, height)),
		"replay": Rect2(Vector2(left + width + gap, top), Vector2(width, height)),
	}

func _draw_win_popup(board: Rect2, cell_size: float) -> void:
	var screen := Rect2(Vector2.ZERO, get_viewport_rect().size)
	draw_rect(screen, Color("#0d1208", 0.58))
	var panel := _win_panel_rect(board, cell_size)
	_draw_road_surface(panel, cell_size * 0.3, maxf(3.0, cell_size * 0.06))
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

	var goal := "3 STARS AT %d MOVES" % par_of(level_index)
	_draw_pixel_text_at_centre(goal, inner.get_center().x, cursor, _pixel_fit(goal, cell_size * 0.05, inner.size.x), Color("#ffffff", 0.82))

	_draw_road_surface(buttons["primary"], buttons["primary"].size.x * 0.18, maxf(2.0, buttons["primary"].size.x * 0.055), ROAD_KERB, Color("#f0d0a6"))
	_draw_pixel_text_in(win_primary_label(), buttons["primary"], Color("#241a12"))
	_draw_road_button(buttons["replay"])
	_draw_pixel_text_in("REPLAY", buttons["replay"])

## The headline action of the popup: the next level, unless this was the last one of
## a page of ten or of the world - then the player goes back to the level list.
func win_primary_label() -> String:
	return "NEXT" if _has_next_level() else "LEVELS"

func _has_next_level() -> bool:
	var next := level_index + 1
	return next < level_list().size() and next % LEVELS_PER_PAGE != 0

func _win_primary() -> void:
	if _has_next_level():
		_start_level(level_index + 1)
		return
	var next := level_index + 1
	if next < level_list().size():
		level_page = level_page_for(next)
	screen = "levels"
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
	var par := int(level_list()[index].get("par", 0))
	if par <= 0:
		return 0
	return par + clampi(ceili(par * 0.2), 2, 6)

func par_of(index: int) -> int:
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
	return Rect2(Vector2(24.0, viewport.y * 0.045), Vector2(102.0, 54.0))

func _draw_block(board: Rect2, cell_size: float, block_index: int, block: Dictionary) -> void:
	if delivered.has(block_index):
		return
	var position := Vector2(float(block["col"]), float(block["row"]))
	var span := Vector2(float(block["length"]), 1.0) if bool(block["horizontal"]) else Vector2(1.0, float(block["length"]))
	_draw_vehicle(Rect2(board.position + position * cell_size, span * cell_size), block_index, block)

func _draw_vehicle(cell: Rect2, block_index: int, block: Dictionary) -> void:
	var texture: Texture2D = vehicle_textures.get(vehicle_key(block_index, block))
	var pad := Vector2.ONE * VEHICLE_INSET
	var inset := Rect2(cell.position + pad, cell.size - pad * 2.0)
	if texture == null:
		draw_rect(inset, Color("#e8798c") if PuzzleRules.is_target(block) else Color("#8fb7d6"))
		return
	var shade := float(block_shades[block_index]) if block_index < block_shades.size() else 1.0
	draw_texture_rect(texture, inset, false, Color(shade, shade, shade))
	if PuzzleRules.is_target(block):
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
## touching cars of the same colour are also darkened to keep them apart.
func _assign_block_shades(block_cells: Array) -> void:
	block_shades.clear()
	for index in range(block_colors.size()):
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
func _draw_road(board: Rect2, cell_size: float) -> void:
	var radius := cell_size * 0.12
	for lane in goal_lanes():
		_draw_screen_lane(board, cell_size, lane)

	draw_colored_polygon(_rounded_rect_points(board, radius), ROAD_ASPHALT)
	for lane in goal_lanes():
		_draw_goal_lane(board, cell_size, lane)

	var kerb_width := maxf(2.0, cell_size * 0.04)
	# the kerb straddles the plate's edge, exactly like the kerb the drives carry, so
	# the two run into each other with no step where a lane leaves the level
	draw_polyline(_rounded_rect_points(board, radius), ROAD_KERB, kerb_width, false)
	var line_inset := kerb_width + maxf(2.0, cell_size * 0.05)
	draw_polyline(_rounded_rect_points(board.grow(-line_inset), radius), ROAD_LINE, maxf(1.0, cell_size * 0.012), false)

	for bay in exit_bays():
		_open_exit_bay(board, cell_size, bay)

	_draw_lane_edges(board, cell_size)
	_draw_lane_centre_lines(board, cell_size)
	_draw_lane_markings(board, cell_size)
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
func _draw_lane_edges(board: Rect2, cell_size: float) -> void:
	var crossing := _lane_crossing_rect(board, cell_size)
	var clearance := LANE_EDGE_INSET - LANE_EDGE_WIDTH * 0.5
	for lane in goal_lanes():
		var horizontal := str(lane["axis"]) == "row"
		var hole_start := -1.0
		var hole_end := -1.0
		if crossing.size != Vector2.ZERO:
			hole_start = (crossing.position.x if horizontal else crossing.position.y) + clearance
			hole_end = (crossing.end.x if horizontal else crossing.end.y) - clearance
		_draw_edge_run(_screen_lane_rect(board, cell_size, lane), str(lane["axis"]), hole_start, hole_end)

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
func _draw_lane_centre_lines(board: Rect2, cell_size: float) -> void:
	for lane in goal_lanes():
		_draw_lane_dashes(_screen_lane_rect(board, cell_size, lane), str(lane["axis"]), cell_size)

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
	var lanes: Array = [{"axis": "row", "index": PuzzleRules.EXIT_ROW, "dir": "E", "tint": ROAD_LANE_RED}]
	if rule() == PuzzleRules.RULE_DUAL:
		lanes.append({"axis": "col", "index": PuzzleRules.BOTTOM_EXIT_COL, "dir": "S", "tint": ROAD_LANE_BLUE})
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
	return ROAD_LANE_BLUE if ["N", "S"].has(str(bay["side"])) else ROAD_LANE_RED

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

## Cut a drive through the verge so the lane runs off the board at an exit.
func _open_exit_bay(board: Rect2, cell_size: float, bay: Dictionary) -> void:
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
	draw_rect(rect, _bay_fill(bay))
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
	draw_colored_polygon(flare, ROAD_ASPHALT)
	# one stroke from the wall, round the curve and on to the drive's cheek, so the
	# turn has no join in it at either end
	var kerb := PackedVector2Array([to + away * kerb_width, to])
	for step in range(1, steps + 1):
		kerb.append(centre + Vector2.RIGHT.rotated(start_angle + sweep * (1.0 - float(step) / float(steps))) * radius)
	kerb.append(from + outward * kerb_width)
	draw_polyline(kerb, ROAD_KERB, kerb_width, false)

## The kerb of the level carried along a drive, so a lane leaving the play area keeps
## the same border as the level. The lane's own white edge line runs alongside it.
func _drive_edges(near: float, far: float, low: float, high: float, cell_size: float, horizontal: bool) -> void:
	var kerb_width := maxf(2.0, cell_size * 0.04)
	var low_edge := low
	var high_edge := high
	if horizontal:
		draw_line(Vector2(near, low_edge), Vector2(far, low_edge), ROAD_KERB, kerb_width, false)
		draw_line(Vector2(near, high_edge), Vector2(far, high_edge), ROAD_KERB, kerb_width, false)
	else:
		draw_line(Vector2(low_edge, near), Vector2(low_edge, far), ROAD_KERB, kerb_width, false)
		draw_line(Vector2(high_edge, near), Vector2(high_edge, far), ROAD_KERB, kerb_width, false)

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
			points.append(centre + Vector2(cos(angle), sin(angle)) * r)
	if not points.is_empty():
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

func _draw_button(rect: Rect2, label: String, primary: bool, enabled: bool = true) -> void:
	var fill := ACCENT if primary else PANEL_LIGHT
	var text_color := Color("#10221f") if primary else TEXT
	if not enabled:
		fill = Color("#18222a")
		text_color = Color("#4f606b")
	draw_rect(rect, fill)
	draw_rect(rect, Color("#ffffff", 0.08 if not enabled else 0.18), false, 2.0)
	_draw_text(label, rect.position.x, rect.position.y + rect.size.y * 0.64, 15, text_color, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _draw_text(value: String, x: float, baseline: float, font_size: int, color: Color, width: float = -1.0, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, baseline), value, alignment, width, font_size, color)

func _draw_centered_text(value: String, baseline: float, font_size: int, color: Color) -> void:
	_draw_text(value, 0.0, baseline, font_size, color, get_viewport_rect().size.x, HORIZONTAL_ALIGNMENT_CENTER)

func _board_rect(viewport: Vector2) -> Rect2:
	var top := viewport.y * 0.215
	var bottom := viewport.y - 148.0
	var available := maxf(bottom - top, 240.0)
	# the verge is drawn outside the play area, so leave room for it and the arrows
	var frame := 1.0 + 2.0 * ROAD_RIM / float(BOARD_SIZE)
	var board_size := maxf(minf(viewport.x - 72.0, available) / frame, 240.0)
	var y := top + (available - board_size * frame) * 0.5
	return Rect2(Vector2((viewport.x - board_size) * 0.5, y), Vector2.ONE * board_size)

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
	if screen != "game" or won or _moves_exhausted():
		return
	var board := _board_rect(get_viewport_rect().size)
	if not board.has_point(position):
		return
	var index := _block_at_position(position, board)
	if index < 0 or delivered.has(index):
		return
	if PuzzleRules.is_taxi(current_blocks[index]):
		# taxis move on tap, not drag
		return
	dragging_block = index
	drag_start_positions = PuzzleRules.start_positions(current_blocks)
	drag_delivered = delivered.duplicate()

func _pointer_move(position: Vector2) -> void:
	if dragging_block < 0 or won:
		return
	if PuzzleRules.is_taxi(current_blocks[dragging_block]):
		return
	var board := _board_rect(get_viewport_rect().size)
	var cell_size := board.size.x / BOARD_SIZE
	var block: Dictionary = current_blocks[dragging_block]
	var horizontal := bool(block["horizontal"])
	var delta := position.x - pointer_origin.x if horizontal else position.y - pointer_origin.y
	_apply_drag(roundi(delta / cell_size))
	queue_redraw()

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
		if _all_goals_home():
			_complete_level()

func _refresh_delivered() -> void:
	for index in range(current_blocks.size()):
		if delivered.has(index):
			continue
		if PuzzleRules.is_delivered(current_blocks[index], PuzzleRules.anchor(current_blocks[index])):
			delivered[index] = true

func _all_goals_home() -> bool:
	return PuzzleRules.is_solved_at(current_blocks, PuzzleRules.start_positions(current_blocks), delivered)

func _pointer_up(position: Vector2) -> void:
	if not pointer_active:
		return
	if dragging_block >= 0:
		if drag_pending:
			move_history.append({"from": {dragging_block: int(drag_start_positions[dragging_block])}, "delivered": drag_delivered})
		drag_pending = false
	elif pointer_origin.distance_to(position) < 14.0:
		_handle_tap(position)
	pointer_active = false
	dragging_block = -1
	queue_redraw()

## Tapping a taxi sends it along its axis until something stops it. One move.
func _tap_taxi(position: Vector2) -> bool:
	var board := _board_rect(get_viewport_rect().size)
	var index := _block_at_position(position, board)
	if index < 0 or delivered.has(index) or not PuzzleRules.is_taxi(current_blocks[index]):
		return false
	var cell_size := board.size.x / BOARD_SIZE
	var block: Dictionary = current_blocks[index]
	var anchor := PuzzleRules.anchor(block)
	var local_cell := (position - board.position) / cell_size
	var along := local_cell.x if bool(block["horizontal"]) else local_cell.y
	var centre := float(anchor) + float(block["length"]) * 0.5
	var sign := 1 if along > centre else -1
	var positions := PuzzleRules.start_positions(current_blocks)
	var target := PuzzleRules.taxi_target(current_blocks, positions, index, sign, delivered)
	if target == anchor:
		return false
	move_history.append({"from": {index: anchor}, "delivered": delivered.duplicate()})
	PuzzleRules.set_anchor(block, target)
	_refresh_delivered()
	if _all_goals_home():
		_complete_level()
	queue_redraw()
	return true
func _handle_tap(position: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if screen == "worlds":
		for index in range(worlds.size()):
			if world_card_rect(index).has_point(position) and world_is_unlocked(index):
				world_index = index
				level_index = 0
				level_page = 0
				screen = "levels"
				queue_redraw()
				return
		return

	if screen == "levels":
		for slot in range(page_level_count()):
			var index := page_start() + slot
			if level_card_rect(slot).has_point(position) and level_is_unlocked(index):
				_start_level(index)
				return
		if page_count() > 1:
			var nav := _page_button_rects(viewport)
			if nav["prev"].has_point(position) and level_page > 0:
				_show_page(level_page - 1)
				return
			if nav["next"].has_point(position) and level_page < page_count() - 1:
				_show_page(level_page + 1)
				return
		if _back_button_rect(viewport).has_point(position):
			screen = "worlds"
			queue_redraw()
		return

	var board := _board_rect(viewport)
	var buttons := game_button_rects(viewport, board)
	if buttons["close"].has_point(position):
		screen = "levels"
		queue_redraw()
		return
	if won:
		var cell_size := board.size.x / BOARD_SIZE
		var win_buttons := _win_button_rects(_win_panel_rect(board, cell_size), cell_size)
		if win_buttons["primary"].has_point(position):
			_win_primary()
		elif win_buttons["replay"].has_point(position):
			_start_level(level_index)
		return
	if buttons["undo"].has_point(position):
		_undo()
		return
	if buttons["reset"].has_point(position):
		_start_level(level_index)
		return
	if board.has_point(position):
		_tap_taxi(position)

func _block_at_position(position: Vector2, board: Rect2) -> int:
	var cell_size := board.size.x / BOARD_SIZE
	var cell := (position - board.position) / cell_size
	for index in range(current_blocks.size()):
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

func _start_level(index: int) -> void:
	level_index = index
	level_page = level_page_for(index)
	current_blocks = level_list()[index]["blocks"].duplicate(true)
	_assign_block_colors()
	delivered.clear()
	move_history.clear()
	earned_stars = 0
	drag_pending = false
	screen = "game"
	won = false
	pointer_active = false
	dragging_block = -1
	drag_start_positions.clear()
	drag_delivered.clear()
	queue_redraw()

func _undo() -> void:
	if won or move_history.is_empty():
		return
	var last: Dictionary = move_history.pop_back()
	var from: Dictionary = last["from"]
	for member in from.keys():
		PuzzleRules.set_anchor(current_blocks[int(member)], int(from[member]))
	var restored: Dictionary = last.get("delivered", {})
	delivered.clear()
	for index in restored.keys():
		delivered[int(index)] = true
	queue_redraw()

func _complete_level() -> void:
	if won:
		return
	won = true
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
	var error := config.save(progress_path)
	if error != OK:
		push_error("Could not save level progress: %s" % error_string(error))
