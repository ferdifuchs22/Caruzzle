extends Control

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")

const BOARD_SIZE := 6
const LEVEL_COLUMNS := 5
const STARTING_UNLOCKED := 10
const BACKGROUND := Color("#101923")
const PANEL := Color("#1b2935")
const PANEL_LIGHT := Color("#253847")
const CELL := Color("#192732")
const TEXT := Color("#f3f5ef")
const MUTED := Color("#a6b6bd")
const ACCENT := Color("#53ddbf")
const VEHICLE_DIR := "res://assets/sprites/vehicles"
const VEHICLE_KINDS := {2: "suv", 3: "bus", 4: "bus"}
const VEHICLE_COLORS := {
	"suv": ["blue", "green", "yellow", "magenta", "brown", "white"],
	"bus": ["green", "yellow", "magenta", "brown", "white"]
}
const WARNING := Color("#ff9d65")
const STAR := Color("#f6c453")

var levels: Array = LevelData.get_levels()
var screen := "select"
var current_level := 0
var current_blocks: Array = []
var max_unlocked := 0
var cleared_levels: Dictionary = {}
var level_stars: Dictionary = {}
var earned_stars := 0
var vehicle_textures: Dictionary = {}
var block_colors: Array = []
var won := false
var pointer_active := false
var pointer_origin := Vector2.ZERO
var dragging_block := -1
var drag_start_anchor := 0
var drag_pending := false
var move_history: Array = []
var data_error := ""
var progress_path := "user://progress.cfg"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_load_vehicle_textures()
	_load_progress()
	for index in range(levels.size()):
		var level_error: String = PuzzleSolver.validate(levels[index])
		if not level_error.is_empty():
			var message_text := "Level %d: %s" % [index + 1, level_error]
			data_error += "\n" if not data_error.is_empty() else ""
			data_error += message_text
			push_error(message_text)
	queue_redraw()

func _draw() -> void:
	var viewport := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, viewport), BACKGROUND)
	if not data_error.is_empty():
		_draw_centered_text("PUZZLE DATA ERROR", viewport.y * 0.46, 28, Color("#ff7373"))
		_draw_centered_text(data_error, viewport.y * 0.51, 18, TEXT)
	elif screen == "select":
		_draw_level_select(viewport)
	else:
		_draw_game(viewport)

func _draw_level_select(viewport: Vector2) -> void:
	_draw_centered_text("SLIDE OUT", viewport.y * 0.105, 42, TEXT)
	_draw_centered_text("A little space. A clear escape.", viewport.y * 0.145, 19, MUTED)
	var total_stars := 0
	for value in level_stars.values():
		total_stars += int(value)
	_draw_centered_text("%d / %d CLEARED   %d / %d STARS" % [cleared_levels.size(), levels.size(), total_stars, levels.size() * 3], viewport.y * 0.205, 15, ACCENT)

	for index in range(levels.size()):
		var rect := level_card_rect(index)
		var unlocked := index <= max_unlocked
		var completed := cleared_levels.has(index)
		var fill := Color("#1d3340") if completed else PANEL if unlocked else Color("#151f28")
		draw_rect(rect, fill)
		var outline := Color("#2f6f68") if completed else Color("#2a3943")
		if index == current_level and unlocked:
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
			_draw_star_row(Vector2(rect.get_center().x, rect.position.y + rect.size.y * 0.6), minf(6.5, rect.size.y * 0.1), int(level_stars.get(index, 0)))
		var par_size := int(clampf(rect.size.y * 0.14, 9.0, 12.0))
		_draw_text("PAR %d" % par_of(index), rect.position.x, rect.position.y + rect.size.y * 0.87, par_size, MUTED, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)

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

func level_card_rect(index: int) -> Rect2:
	var viewport := get_viewport_rect().size
	var margin := 24.0
	var gap := 10.0
	var rows := maxi(1, ceili(float(levels.size()) / LEVEL_COLUMNS))
	var start_y := viewport.y * 0.265
	var available := viewport.y * 0.965 - start_y
	var card_height := clampf((available - gap * (rows - 1)) / rows, 40.0, 104.0)
	var card_width := (viewport.x - margin * 2.0 - gap * (LEVEL_COLUMNS - 1)) / LEVEL_COLUMNS
	var column := index % LEVEL_COLUMNS
	var row := floori(float(index) / LEVEL_COLUMNS)
	return Rect2(
		Vector2(margin + column * (card_width + gap), start_y + row * (card_height + gap)),
		Vector2(card_width, card_height)
	)

func _draw_game(viewport: Vector2) -> void:
	_draw_button(_levels_button_rect(viewport), "LEVELS", false)
	_draw_centered_text("LEVEL %02d" % (current_level + 1), viewport.y * 0.10, 28, TEXT)
	_draw_centered_text(str(levels[current_level]["name"]), viewport.y * 0.145, 17, MUTED)
	_draw_centered_text(str(levels[current_level]["difficulty"]), viewport.y * 0.176, 12, ACCENT)
	_draw_centered_text(stars_goal_text(current_level), viewport.y * 0.204, 13, MUTED)
	_draw_move_counter(_move_counter_rect(viewport))
	var board := _board_rect(viewport)
	var cell_size := board.size.x / BOARD_SIZE
	draw_rect(board, PANEL)
	for row in range(BOARD_SIZE):
		for col in range(BOARD_SIZE):
			var cell_rect := Rect2(board.position + Vector2(col, row) * cell_size, Vector2.ONE * cell_size)
			draw_rect(cell_rect, CELL)
			draw_rect(cell_rect, Color("#2d3e48"), false, 1.0)
	draw_rect(board, Color("#3d5360"), false, 3.0)
	for block_index in range(current_blocks.size()):
		_draw_block(board, cell_size, block_index, current_blocks[block_index])
	_draw_exit(board, cell_size)

	if won:
		var overlay := Rect2(Vector2(32.0, board.position.y + board.size.y * 0.52), Vector2(viewport.x - 64.0, 180.0))
		draw_rect(overlay, Color("#101923"))
		draw_rect(overlay, ACCENT, false, 2.0)
		_draw_centered_text("LEVEL COMPLETE!", overlay.position.y + 58.0, 27, ACCENT)
		_draw_star_row(Vector2(overlay.get_center().x, overlay.position.y + 100.0), 20.0, _awarded_stars())
		_draw_centered_text("Escaped in %d of %d moves." % [moves_used(), move_limit()], overlay.position.y + 148.0, 17, TEXT)
	elif _moves_exhausted():
		_draw_centered_text("OUT OF MOVES - UNDO OR RESTART", board.position.y + board.size.y + 38.0, 15, WARNING)
	else:
		_draw_centered_text("DRAG BLOCKS ALONG THEIR TRACKS", board.position.y + board.size.y + 38.0, 14, MUTED)

	if won:
		var win_buttons := _win_button_rects(viewport, board)
		_draw_button(win_buttons["levels"], "LEVEL SELECT", false)
		if current_level + 1 < levels.size():
			_draw_button(win_buttons["next"], "NEXT LEVEL", true)
		else:
			_draw_button(win_buttons["next"], "ALL DONE!", false)
	else:
		var buttons := _action_button_rects(viewport, board)
		_draw_button(buttons["undo"], "UNDO", true, not move_history.is_empty())
		_draw_button(buttons["restart"], "RESTART", false)

func _move_counter_rect(viewport: Vector2) -> Rect2:
	return Rect2(Vector2(viewport.x - 24.0 - 116.0, viewport.y * 0.045), Vector2(116.0, 54.0))

func _draw_move_counter(rect: Rect2) -> void:
	draw_rect(rect, PANEL_LIGHT if not _moves_exhausted() else Color("#3a2733"))
	_draw_text("MOVES", rect.position.x, rect.position.y + 20.0, 11, MUTED, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	var value := str(move_history.size())
	if move_limit() > 0:
		value = "%d / %d" % [move_history.size(), move_limit()]
	_draw_text(value, rect.position.x, rect.position.y + 46.0, 20, WARNING if _moves_exhausted() else TEXT, rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)

func move_limit() -> int:
	return limit_for(current_level)

func limit_for(index: int) -> int:
	var par := int(levels[index].get("par", 0))
	if par <= 0:
		return 0
	return par + clampi(ceili(par * 0.2), 2, 6)

func par_of(index: int) -> int:
	return int(levels[index].get("par", 0))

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

func _levels_button_rect(viewport: Vector2) -> Rect2:
	return Rect2(Vector2(24.0, viewport.y * 0.045), Vector2(102.0, 54.0))

func _action_button_rects(viewport: Vector2, board: Rect2) -> Dictionary:
	var gap := 12.0
	var width := (viewport.x - 48.0 - gap) / 2.0
	var top := board.position.y + board.size.y + 66.0
	return {
		"undo": Rect2(Vector2(24.0, top), Vector2(width, 68.0)),
		"restart": Rect2(Vector2(24.0 + width + gap, top), Vector2(width, 68.0))
	}

func _win_button_rects(viewport: Vector2, board: Rect2) -> Dictionary:
	var width := (viewport.x - 72.0) / 2.0
	var top := board.position.y + board.size.y + 66.0
	return {
		"levels": Rect2(Vector2(24.0, top), Vector2(width, 68.0)),
		"next": Rect2(Vector2(48.0 + width, top), Vector2(width, 68.0))
	}

func _draw_exit(board: Rect2, cell_size: float) -> void:
	var exit_y := board.position.y + (PuzzleRules.EXIT_ROW + 0.29) * cell_size
	var exit_height := cell_size * 0.42
	var right := board.position.x + board.size.x
	var middle := exit_y + exit_height * 0.5
	var tip := right + 14.0
	draw_rect(Rect2(Vector2(right - 2.0, exit_y), Vector2(5.0, exit_height)), BACKGROUND)
	draw_line(Vector2(right + 3.0, middle), Vector2(tip, middle), ACCENT, 3.0)
	draw_line(Vector2(tip - 5.0, middle - 5.0), Vector2(tip, middle), ACCENT, 3.0)
	draw_line(Vector2(tip - 5.0, middle + 5.0), Vector2(tip, middle), ACCENT, 3.0)

func _draw_block(board: Rect2, cell_size: float, block_index: int, block: Dictionary) -> void:
	var position := Vector2(float(block["col"]), float(block["row"]))
	var span := Vector2(float(block["length"]), 1.0) if bool(block["horizontal"]) else Vector2(1.0, float(block["length"]))
	_draw_vehicle(Rect2(board.position + position * cell_size, span * cell_size), block_index, block)

func _draw_vehicle(cell: Rect2, block_index: int, block: Dictionary) -> void:
	var texture: Texture2D = vehicle_textures.get(vehicle_key(block_index, block))
	var inset := Rect2(cell.position + Vector2.ONE * 2.0, cell.size - Vector2.ONE * 4.0)
	if texture == null:
		draw_rect(inset, Color("#e8798c") if PuzzleRules.is_target(block) else Color("#8fb7d6"))
		return
	draw_texture_rect(texture, inset, false, Color.WHITE)

func vehicle_key(block_index: int, block: Dictionary) -> String:
	var suffix := "h" if bool(block["horizontal"]) else "v"
	if PuzzleRules.is_target(block):
		return "civic_red_" + suffix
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
		if PuzzleRules.is_target(current_blocks[index]):
			block_colors.append("red")
			continue
		var kind := str(VEHICLE_KINDS.get(int(current_blocks[index]["length"]), "suv"))
		var options: Array = VEHICLE_COLORS[kind]
		var blocked := {}
		for other in range(index):
			if _cells_touch(block_cells[index], block_cells[other]):
				blocked[block_colors[other]] = true
		var chosen := ""
		for step in range(options.size()):
			var color := str(options[(index + step) % options.size()])
			if not blocked.has(color):
				chosen = color
				break
		block_colors.append(chosen if chosen != "" else options[index % options.size()])

func _cells_touch(first: Array, second: Array) -> bool:
	for a in first:
		for b in second:
			if absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1:
				return true
	return false

func _load_vehicle_textures() -> void:
	var families := {"civic": ["red"], "suv": VEHICLE_COLORS["suv"], "bus": VEHICLE_COLORS["bus"]}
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
	var top := viewport.y * 0.20
	var bottom := viewport.y - 148.0
	var available := maxf(bottom - top, 240.0)
	var board_size := maxf(minf(viewport.x - 48.0, available), 240.0)
	var y := top + (available - board_size) * 0.5
	return Rect2(Vector2((viewport.x - board_size) * 0.5, y), Vector2.ONE * board_size)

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
	if screen == "game" and not won and not _moves_exhausted():
		var board := _board_rect(get_viewport_rect().size)
		if board.has_point(position):
			dragging_block = _block_at_position(position, board)
			if dragging_block >= 0:
				drag_start_anchor = PuzzleRules.anchor(current_blocks[dragging_block])

func _pointer_move(position: Vector2) -> void:
	if dragging_block < 0 or won:
		return
	var board := _board_rect(get_viewport_rect().size)
	var block: Dictionary = current_blocks[dragging_block]
	var cell_size := board.size.x / BOARD_SIZE
	var horizontal := bool(block["horizontal"])
	var delta := position.x - pointer_origin.x if horizontal else position.y - pointer_origin.y
	var desired := drag_start_anchor + roundi(delta / cell_size)
	var current := PuzzleRules.anchor(block)
	var step := 1 if desired > current else -1
	while current != desired:
		if not PuzzleRules.move(current_blocks, dragging_block, current + step):
			break
		current = PuzzleRules.anchor(current_blocks[dragging_block])
		drag_pending = current != drag_start_anchor
		if PuzzleRules.is_solved(current_blocks):
			_complete_level()
			break
	queue_redraw()

func _pointer_up(position: Vector2) -> void:
	if not pointer_active:
		return
	if dragging_block >= 0:
		if drag_pending:
			move_history.append({
				"block_index": dragging_block,
				"from": drag_start_anchor,
				"to": PuzzleRules.anchor(current_blocks[dragging_block])
			})
		drag_pending = false
	elif pointer_origin.distance_to(position) < 14.0:
		_handle_tap(position)
	pointer_active = false
	dragging_block = -1
	queue_redraw()

func _handle_tap(position: Vector2) -> void:
	var viewport := get_viewport_rect().size
	if screen == "select":
		for index in range(levels.size()):
			if level_card_rect(index).has_point(position) and index <= max_unlocked:
				_start_level(index)
				return
		return

	var board := _board_rect(viewport)
	if won:
		var win_buttons := _win_button_rects(viewport, board)
		if win_buttons["levels"].has_point(position):
			screen = "select"
			queue_redraw()
		elif win_buttons["next"].has_point(position):
			if current_level + 1 < levels.size():
				_start_level(current_level + 1)
			else:
				screen = "select"
				queue_redraw()
		return

	var buttons := _action_button_rects(viewport, board)
	if buttons["undo"].has_point(position):
		_undo()
	elif buttons["restart"].has_point(position):
		_start_level(current_level)
	elif _levels_button_rect(viewport).has_point(position):
		screen = "select"
		queue_redraw()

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

func _start_level(index: int) -> void:
	current_level = index
	current_blocks = levels[index]["blocks"].duplicate(true)
	_assign_block_colors()
	move_history.clear()
	earned_stars = 0
	drag_pending = false
	screen = "game"
	won = false
	pointer_active = false
	dragging_block = -1
	queue_redraw()

func _undo() -> void:
	if won or move_history.is_empty():
		return
	var last: Dictionary = move_history.pop_back()
	PuzzleRules.set_anchor(current_blocks[int(last["block_index"])], int(last["from"]))
	queue_redraw()

func _complete_level() -> void:
	if won:
		return
	won = true
	cleared_levels[current_level] = true
	earned_stars = _award_stars(current_level, moves_used())
	max_unlocked = maxi(max_unlocked, mini(current_level + 1, levels.size() - 1))
	_save_progress()
	queue_redraw()

func _awarded_stars() -> int:
	return earned_stars

func _award_stars(index: int, moves: int) -> int:
	var stars := stars_for(int(levels[index].get("par", 0)), limit_for(index), moves)
	level_stars[index] = maxi(int(level_stars.get(index, 0)), stars)
	return stars

func _load_progress() -> void:
	var first_open := mini(STARTING_UNLOCKED - 1, levels.size() - 1)
	max_unlocked = first_open
	cleared_levels.clear()
	var config := ConfigFile.new()
	if config.load(progress_path) != OK:
		return
	max_unlocked = clampi(int(config.get_value("progress", "max_unlocked", first_open)), first_open, levels.size() - 1)
	for value in config.get_value("progress", "cleared", []):
		cleared_levels[int(value)] = true
	level_stars.clear()
	var stored_stars: Dictionary = config.get_value("progress", "stars", {})
	for key in stored_stars.keys():
		level_stars[int(key)] = clampi(int(stored_stars[key]), 0, 3)

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "max_unlocked", max_unlocked)
	var cleared: Array = []
	for index in cleared_levels.keys():
		cleared.append(int(index))
	cleared.sort()
	config.set_value("progress", "cleared", cleared)
	var stars := {}
	for index in level_stars.keys():
		stars[int(index)] = int(level_stars[index])
	config.set_value("progress", "stars", stars)
	var error := config.save(progress_path)
	if error != OK:
		push_error("Could not save level progress: %s" % error_string(error))
