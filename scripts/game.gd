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
const GLASS := Color("#1c2a35")
const TIRE := Color("#0a1116")
const WARNING := Color("#ff9d65")
const BLOCK_PALETTE := [
	{"name": "RED", "color": Color("#ff5f5d")},
	{"name": "TEAL", "color": Color("#43d3c2")},
	{"name": "AMBER", "color": Color("#f6c453")},
	{"name": "BLUE", "color": Color("#6aa9ff")},
	{"name": "VIOLET", "color": Color("#b48cff")},
	{"name": "ORANGE", "color": Color("#ff9d65")},
	{"name": "LIME", "color": Color("#a3dd5f")},
	{"name": "PINK", "color": Color("#ff8fb1")},
	{"name": "CYAN", "color": Color("#63d9ef")},
	{"name": "MINT", "color": Color("#7ee0a8")},
	{"name": "PLUM", "color": Color("#c988d9")},
	{"name": "SAND", "color": Color("#d8b48c")}
]

var levels: Array = LevelData.get_levels()
var screen := "select"
var current_level := 0
var current_blocks: Array = []
var max_unlocked := 0
var cleared_levels: Dictionary = {}
var won := false
var message := ""
var pointer_active := false
var pointer_origin := Vector2.ZERO
var dragging_block := -1
var drag_start_anchor := 0
var solutions: Array = []
var move_history: Array = []
var data_error := ""
var progress_path := "user://progress.cfg"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_load_progress()
	for index in range(levels.size()):
		var level_error: String = PuzzleSolver.validate(levels[index])
		if not level_error.is_empty():
			var message_text := "Level %d: %s" % [index + 1, level_error]
			data_error += "\n" if not data_error.is_empty() else ""
			data_error += message_text
			push_error(message_text)
		solutions.append({})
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
	_draw_centered_text("%d / %d CLEARED" % [cleared_levels.size(), levels.size()], viewport.y * 0.205, 15, ACCENT)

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
		var number_size := int(clampf(rect.size.y * 0.42, 14.0, 28.0))
		var baseline := rect.position.y + rect.size.y * 0.5 + number_size * 0.36
		_draw_text(str(index + 1), rect.position.x, baseline, number_size, TEXT if unlocked else Color("#56666f"), rect.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		if not unlocked:
			_draw_lock(rect.position + Vector2(rect.size.x - 14.0, 13.0), 11.0, Color("#7f95a3"))

func _draw_lock(center: Vector2, size: float, color: Color) -> void:
	draw_rect(Rect2(center - Vector2(size * 0.5, -size * 0.02), Vector2(size, size * 0.68)), color)
	draw_arc(center - Vector2(0.0, size * 0.16), size * 0.31, PI, TAU, 10, color, 1.6, true)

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
		_draw_centered_text("LEVEL COMPLETE!", overlay.position.y + 70.0, 27, ACCENT)
		_draw_centered_text("Escaped in %d of %d moves." % [move_history.size(), move_limit()], overlay.position.y + 115.0, 17, TEXT)
	elif _moves_exhausted():
		_draw_centered_text("OUT OF MOVES - UNDO OR RESTART", board.position.y + board.size.y + 38.0, 15, WARNING)
	elif not message.is_empty():
		_draw_centered_text(message, board.position.y + board.size.y + 38.0, 16, ACCENT)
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
		_draw_button(buttons["hint"], "HINT", true)
		_draw_button(buttons["undo"], "UNDO", false, not move_history.is_empty())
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
	var par := int(levels[current_level].get("par", 0))
	if par <= 0:
		return 0
	return par + clampi(ceili(par * 0.2), 2, 6)

func moves_remaining() -> int:
	var limit := move_limit()
	return -1 if limit <= 0 else maxi(0, limit - move_history.size())

func _moves_exhausted() -> bool:
	return moves_remaining() == 0

func _levels_button_rect(viewport: Vector2) -> Rect2:
	return Rect2(Vector2(24.0, viewport.y * 0.045), Vector2(102.0, 54.0))

func _action_button_rects(viewport: Vector2, board: Rect2) -> Dictionary:
	var gap := 12.0
	var width := (viewport.x - 48.0 - gap * 2.0) / 3.0
	var top := board.position.y + board.size.y + 66.0
	return {
		"hint": Rect2(Vector2(24.0, top), Vector2(width, 68.0)),
		"undo": Rect2(Vector2(24.0 + width + gap, top), Vector2(width, 68.0)),
		"restart": Rect2(Vector2(24.0 + (width + gap) * 2.0, top), Vector2(width, 68.0))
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
	_draw_vehicle(Rect2(board.position + position * cell_size, span * cell_size), block, _block_color(block_index))

func _draw_vehicle(cell: Rect2, block: Dictionary, color: Color) -> void:
	var block_length := int(block["length"])
	var is_van := block_length >= 3
	var size := minf(cell.size.x, cell.size.y)
	var radius := maxi(3, int(size * (0.14 if is_van else 0.26)))

	var wheel_starts: Array = [0.13, 0.71] if is_van else [0.11, 0.69]
	var wheel_length := 0.17 if is_van else 0.20
	for along in wheel_starts:
		for across in [0.0, 0.85]:
			draw_rect(_part(cell, block, along, along + wheel_length, across, across + 0.15), TIRE)

	var body := _part(cell, block, 0.03, 0.97, 0.06, 0.94)
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = color.darkened(0.45)
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.shadow_color = Color("#05090d", 0.45)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0.0, 2.0)
	draw_style_box(style, body)

	if is_van:
		_panel(cell, block, 0.13, 0.70, color.lightened(0.12), radius)
		for across in [0.30, 0.66]:
			draw_rect(_part(cell, block, 0.20, 0.63, across, across + 0.04), color.darkened(0.22))
		_panel(cell, block, 0.73, 0.83, GLASS, radius)
		_panel(cell, block, 0.08, 0.125, GLASS, radius)
	else:
		_panel(cell, block, 0.30, 0.68, color.lightened(0.16), radius)
		_panel(cell, block, 0.71, 0.82, GLASS, radius)
		_panel(cell, block, 0.16, 0.27, GLASS, radius)

	for across in [0.16, 0.70]:
		draw_rect(_part(cell, block, 0.885, 0.945, across, across + 0.14), Color("#fff3c4", 0.85))
		draw_rect(_part(cell, block, 0.055, 0.115, across, across + 0.14), Color("#d9494a", 0.85))

func _part(cell: Rect2, block: Dictionary, along_from: float, along_to: float, across_from: float, across_to: float) -> Rect2:
	var from := Vector2(along_from, across_from)
	var to := Vector2(along_to, across_to)
	if not bool(block["horizontal"]):
		from = Vector2(across_from, along_from)
		to = Vector2(across_to, along_to)
	return Rect2(cell.position + from * cell.size, (to - from) * cell.size)

func _panel(cell: Rect2, block: Dictionary, along_from: float, along_to: float, fill: Color, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(maxi(2, int(radius * 0.6)))
	draw_style_box(style, _part(cell, block, along_from, along_to, 0.18, 0.82))

func _block_color(block_index: int) -> Color:
	return _block_style(block_index)["color"]

func _block_style(block_index: int) -> Dictionary:
	if PuzzleRules.is_target(current_blocks[block_index]):
		return BLOCK_PALETTE[0]
	var color_index := 1
	for index in range(block_index):
		if not PuzzleRules.is_target(current_blocks[index]):
			color_index += 1
	return BLOCK_PALETTE[color_index % BLOCK_PALETTE.size()]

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
		if PuzzleRules.is_solved(current_blocks):
			_complete_level()
			break
	queue_redraw()

func _pointer_up(position: Vector2) -> void:
	if not pointer_active:
		return
	if dragging_block >= 0:
		var end_anchor := PuzzleRules.anchor(current_blocks[dragging_block])
		if end_anchor != drag_start_anchor:
			move_history.append({"block_index": dragging_block, "from": drag_start_anchor, "to": end_anchor})
			message = ""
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
			message = ""
			queue_redraw()
		elif win_buttons["next"].has_point(position):
			if current_level + 1 < levels.size():
				_start_level(current_level + 1)
			else:
				screen = "select"
				message = ""
				queue_redraw()
		return

	var buttons := _action_button_rects(viewport, board)
	if buttons["hint"].has_point(position):
		_show_hint()
	elif buttons["undo"].has_point(position):
		_undo()
	elif buttons["restart"].has_point(position):
		_start_level(current_level)
	elif _levels_button_rect(viewport).has_point(position):
		screen = "select"
		message = ""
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
	move_history.clear()
	screen = "game"
	won = false
	message = ""
	pointer_active = false
	dragging_block = -1
	queue_redraw()

func _undo() -> void:
	if won or move_history.is_empty():
		return
	var last: Dictionary = move_history.pop_back()
	PuzzleRules.set_anchor(current_blocks[int(last["block_index"])], int(last["from"]))
	message = ""
	queue_redraw()

func _complete_level() -> void:
	if won:
		return
	won = true
	cleared_levels[current_level] = true
	max_unlocked = maxi(max_unlocked, mini(current_level + 1, levels.size() - 1))
	_save_progress()
	queue_redraw()

func _show_hint() -> void:
	if solutions[current_level].is_empty():
		solutions[current_level] = PuzzleSolver.solve(levels[current_level])
	if not bool(solutions[current_level]["solvable"]):
		message = "No validated hint is available."
		queue_redraw()
		return
	var move: Dictionary = solutions[current_level]["first_move"]
	if move.is_empty():
		message = "The exit is already clear."
	else:
		var block: Dictionary = current_blocks[int(move["block_index"])]
		var delta: int = int(move["anchor"]) - PuzzleRules.anchor(block)
		var color_name := str(_block_style(int(move["block_index"]))["name"]).to_lower()
		var direction := ""
		if bool(block["horizontal"]):
			direction = "right" if delta > 0 else "left"
		else:
			direction = "down" if delta > 0 else "up"
		message = "Slide the %s block %s." % [color_name, direction]
	queue_redraw()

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

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "max_unlocked", max_unlocked)
	var cleared: Array = []
	for index in cleared_levels.keys():
		cleared.append(int(index))
	cleared.sort()
	config.set_value("progress", "cleared", cleared)
	var error := config.save(progress_path)
	if error != OK:
		push_error("Could not save level progress: %s" % error_string(error))
