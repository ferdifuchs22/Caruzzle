extends SceneTree

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")

const TEST_PROGRESS_PATH := "user://smoke_test_progress.cfg"
const TEST_CUSTOM_PATH := "user://smoke_test_custom_levels.json"
const TEST_TUTORIAL_OFF_PATH := "user://smoke_test_tutorial_off.cfg"
const LEVELS_ON_A_PAGE := 5

var failures := 0

func _process(_delta: float) -> bool:
	root.size = Vector2i(720, 1280)
	_remove_test_progress()

	var scene: Control = load("res://scenes/main.tscn").instantiate()
	scene.progress_path = TEST_PROGRESS_PATH
	scene.custom_levels_path = TEST_CUSTOM_PATH
	root.add_child(scene)

	var viewport: Vector2 = scene.get_viewport_rect().size
	_check(viewport.x > 0.0 and viewport.y > 0.0, "viewport has a usable size (%.0fx%.0f)" % [viewport.x, viewport.y])
	_check(scene.screen == "worlds", "game opens on the world map")

	var worlds: Array = LevelData.get_worlds()
	_check(worlds.size() == 3, "three worlds are listed (%d)" % worlds.size())
	# the playtest switch must ship off, and the run needs it off whatever it is set to now
	var source := FileAccess.get_file_as_string("res://scripts/game.gd")
	_check(source.contains("playtest_unlock_all := false"), "levels are gated for players by default")
	if scene.playtest_unlock_all:
		print("NOTE: playtest_unlock_all is on in the source; running the checks with it off")
		scene.playtest_unlock_all = false
	_check(scene.world_is_unlocked(0), "world 1 is open from the start")
	_check(not scene.level_is_unlocked(scene.STARTING_UNLOCKED), "level %d starts locked" % (scene.STARTING_UNLOCKED + 1))
	scene.playtest_unlock_all = true
	for index in range(worlds.size()):
		_check(scene.world_is_unlocked(index), "world %d is open with playtest unlocked" % (index + 1))
	for key in ["civic_red_h", "civic_blue_v", "taxi_yellow_h", "suv_green_v", "bus_white_h"]:
		_check(scene.vehicle_textures.get(key) is Texture2D, "vehicle sprite %s loads" % key)

	_check_star_thresholds(scene)
	_check_world_rating(scene)
	_check_tutorials(scene, worlds)
	_check_music(scene)
	_check_sfx(scene)
	_check_world_swiping(scene, worlds)
	_check_world_gates(scene, worlds)
	_check_level_map(scene)
	_check_scenery(scene)
	_check_paging(scene, worlds)
	_check_level_reveal(scene)

	for world_index in range(worlds.size()):
		_play_world(scene, world_index, worlds)

	_check_rules(scene, worlds)
	_check_undo_animation(scene)
	_check_road_layout(scene)
	_check_controls(scene)
	_check_safe_area(scene)
	_check_win_popup(scene)
	_check_level_intro(scene)
	_check_delivered_square(scene)
	_check_colour_separation(scene, worlds)
	_check_creator(scene, worlds)
	_check_persistence(scene, worlds)
	_remove_test_progress()

	if failures == 0:
		print("PASS: gameplay smoke test completed for %d worlds." % worlds.size())
		quit(0)
	else:
		printerr("FAIL: %d check(s) failed." % failures)
		quit(1)
	return true

func _play_world(scene: Control, world_index: int, worlds: Array) -> void:
	scene.screen = "worlds"
	_tap_world_card(scene, world_index)
	if not _check(scene.screen == "levels" and scene.world_index == world_index, "world %d opens its level list" % (world_index + 1)):
		return

	var world: Dictionary = worlds[world_index]
	var rule := str(world["rule"])
	var levels: Array = world["levels"]
	for index in range(mini(2, levels.size())):
		var label := "%s %02d" % [str(world["name"]), index + 1]
		scene._start_level(index, false)
		_check(_sprites_loaded(scene), "%s: every car draws a real sprite" % label)
		var solution: Array = PuzzleSolver.solve(levels[index], rule)["solution"]
		for move in solution:
			_apply_move(scene, move)
		_check(scene.clearing and not scene.won, "%s: the goal car drives off before the result shows" % label)
		_settle_animations(scene)
		_check(scene.won, "%s: playing the solution wins" % label)
		_check(scene.earned_stars == 3, "%s: a perfect run earns 3 stars (%d)" % [label, scene.earned_stars])
		_check(scene.move_history.size() == solution.size(), "%s: one move per solution step (%d of %d)" % [label, scene.move_history.size(), solution.size()])

func _check_rules(scene: Control, worlds: Array) -> void:
	# Classic: a drag moves exactly one car.
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	scene._start_level(0, false)
	var before: Array = _anchors(scene.current_blocks)
	_drag_block(scene, 0, 2)
	_check(_changed_indices(before, _anchors(scene.current_blocks)).size() <= 1, "classic world never moves two cars at once")

	# Taxi world: a taxi is driven by a swipe, not pushed a cell at a time, and a tap on it
	# does nothing at all.
	scene.screen = "worlds"
	_tap_world_card(scene, 1)
	scene._start_level(0, false)
	var taxi := _first_taxi(scene)
	if _check(taxi >= 0, "the taxi world has a taxi"):
		var taxi_anchor := PuzzleRules.anchor(scene.current_blocks[taxi])
		_tap_block(scene, taxi)
		_check(int(_anchors(scene.current_blocks)[taxi]) == taxi_anchor, "a tap leaves the taxi where it is")

		var cell := _board_cell(scene)
		var across := Vector2(0.0, cell) if bool(scene.current_blocks[taxi]["horizontal"]) else Vector2(cell, 0.0)
		_swipe_block(scene, taxi, across)
		_check(int(_anchors(scene.current_blocks)[taxi]) == taxi_anchor, "a swipe across a taxi's lane does not move it")

		var positions := PuzzleRules.start_positions(scene.current_blocks)
		var direction := 1
		if PuzzleRules.free_run(scene.current_blocks, positions, taxi, 1, scene.delivered) == 0:
			direction = -1
		var expected := PuzzleRules.taxi_target(scene.current_blocks, positions, taxi, direction, scene.delivered)
		if _check(expected != taxi_anchor, "the taxi has somewhere to drive"):
			_swipe_taxi(scene, taxi, direction)
			_check(int(_anchors(scene.current_blocks)[taxi]) == expected, "a swiped taxi drives until it is blocked (%d -> %d)" % [taxi_anchor, expected])
			_check(not scene.undo_slides.is_empty() and scene.undo_progress < 1.0, "a swiped taxi glides there instead of jumping")
			_check(scene.move_history.size() == 1, "a taxi swipe counts as one move (%d)" % scene.move_history.size())
			scene._undo()
			_check(int(_anchors(scene.current_blocks)[taxi]) == taxi_anchor, "undo puts the taxi back")

	# Dual world: two goal cars, both must arrive.
	scene.screen = "worlds"
	_tap_world_card(scene, 2)
	scene._start_level(0, false)
	var goals: Array = PuzzleRules.target_indices(scene.current_blocks)
	_check(goals.size() == 2, "the dual world has two goal cars (%d)" % goals.size())
	var vertical := -1
	for index in goals:
		if not bool(scene.current_blocks[index]["horizontal"]):
			vertical = index
			_check(str(scene.current_blocks[index].get("color", "")) == "blue", "the vertical goal car is the blue Civic")
			_check(int(scene.current_blocks[index]["col"]) == PuzzleRules.BOTTOM_EXIT_COL, "the blue Civic starts in the bottom exit column")
	_check(vertical >= 0, "one goal car starts vertical")
	_check(scene.block_colors[goals[0]] == "red" and scene.block_colors[vertical] == "blue", "the goal cars are a red and a blue Civic")
	for block in scene.current_blocks:
		if not PuzzleRules.is_target(block) and not PuzzleRules.is_taxi(block):
			_check(not ["red", "blue", "yellow"].has(str(block.get("color", ""))), "no other car wears a reserved colour")

	var dual_taxi := _first_taxi(scene)
	if _check(dual_taxi >= 0, "the dual world keeps the taxi rule"):
		var taxi_start := PuzzleRules.anchor(scene.current_blocks[dual_taxi])
		var dual_positions := PuzzleRules.start_positions(scene.current_blocks)
		var dual_sign := 1
		if PuzzleRules.free_run(scene.current_blocks, dual_positions, dual_taxi, 1, scene.delivered) == 0:
			dual_sign = -1
		var expected := PuzzleRules.taxi_target(scene.current_blocks, dual_positions, dual_taxi, dual_sign, scene.delivered)
		if _check(expected != taxi_start, "the dual world taxi has somewhere to drive"):
			_swipe_taxi(scene, dual_taxi, dual_sign)
			_check(int(PuzzleRules.anchor(scene.current_blocks[dual_taxi])) == expected, "swiping a taxi in the dual world drives it")
			scene._undo()

	var rule := str(worlds[2]["rule"])
	var solution: Array = PuzzleSolver.solve(worlds[2]["levels"][0], rule)["solution"]
	var solo_exit := false
	for move in solution:
		_apply_move(scene, move)
		if not scene.exit_slides.is_empty() and not scene.clearing:
			solo_exit = true
	_check(solo_exit, "a goal car drives off as soon as it arrives, before the level is over")
	_settle_animations(scene)
	_check(scene.won, "both goal cars reaching the exit wins the level")
	_check(scene.delivered.size() == 2, "both goal cars are marked delivered (%d)" % scene.delivered.size())
	scene.screen = "worlds"

func _check_road_layout(scene: Control) -> void:
	scene.world_index = 0
	scene.level_index = 0
	_check(scene._road_arms(1, 1) == "NSWE", "an inner cell is a four-way junction (%s)" % scene._road_arms(1, 1))
	_check(scene._road_arms(0, 0) == "SE", "the top-left corner turns (%s)" % scene._road_arms(0, 0))
	_check(scene._road_arms(0, 5) == "SW", "the top-right corner turns (%s)" % scene._road_arms(0, 5))
	_check(scene._road_arms(5, 0) == "NE", "the bottom-left corner turns (%s)" % scene._road_arms(5, 0))
	_check(scene._road_arms(5, 5) == "NW", "the bottom-right corner turns (%s)" % scene._road_arms(5, 5))
	_check(scene._road_arms(0, 2) == "SWE", "a top edge cell is kerbed at the top (%s)" % scene._road_arms(0, 2))
	_check(scene._road_arms(3, 5) == "NSW", "a right edge cell is kerbed at the right (%s)" % scene._road_arms(3, 5))
	_check(scene._road_arms(5, 2) == "NWE", "a bottom edge cell is kerbed at the bottom (%s)" % scene._road_arms(5, 2))

	var bays: Array = scene.exit_bays()
	_check(bays.size() == 2, "the classic board has the red car's entry and exit drives (%d)" % bays.size())
	_check(_has_bay(bays, "W", PuzzleRules.EXIT_ROW, 0), "the red car drives in from the left")
	_check(_has_bay(bays, "E", PuzzleRules.EXIT_ROW, 5), "the red car drives out to the right")

	var lanes: Array = scene.goal_lanes()
	if _check(lanes.size() == 1, "the classic board marks the red car's lane (%d)" % lanes.size()):
		_check(str(lanes[0]["axis"]) == "row" and int(lanes[0]["index"]) == PuzzleRules.EXIT_ROW, "the red lane is the exit row")
		_check(str(lanes[0]["dir"]) == "E", "the red lane points at the exit")

	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	_check(scene._lane_crossing_rect(board, cell).size == Vector2.ZERO, "the classic board has no crossing cell")

	scene.world_index = 2
	var dual_bays: Array = scene.exit_bays()
	_check(dual_bays.size() == 4, "the dual board opens the blue lane top and bottom (%d)" % dual_bays.size())
	_check(_has_bay(dual_bays, "S", 5, PuzzleRules.BOTTOM_EXIT_COL), "the blue car drives out through the bottom wall")
	_check(_has_bay(dual_bays, "N", 0, PuzzleRules.BOTTOM_EXIT_COL), "the blue lane comes in over the top wall")
	_check(scene._road_arms(5, PuzzleRules.BOTTOM_EXIT_COL) == "NSWE", "the bottom exit cell opens all four ways (%s)" % scene._road_arms(5, PuzzleRules.BOTTOM_EXIT_COL))
	_check(scene._road_arms(0, PuzzleRules.BOTTOM_EXIT_COL) == "NSWE", "the top opening joins the blue lane to the board (%s)" % scene._road_arms(0, PuzzleRules.BOTTOM_EXIT_COL))
	var crossing: Rect2 = scene._lane_crossing_rect(board, cell)
	_check(is_equal_approx(crossing.size.x, cell) and is_equal_approx(crossing.position.y, board.position.y + float(PuzzleRules.EXIT_ROW) * cell), "the lanes cross in one cell of the exit row")
	var dual_lanes: Array = scene.goal_lanes()
	if _check(dual_lanes.size() == 2, "the dual board marks both goal lanes (%d)" % dual_lanes.size()):
		_check(str(dual_lanes[1]["axis"]) == "col" and int(dual_lanes[1]["index"]) == PuzzleRules.BOTTOM_EXIT_COL, "the blue lane is its exit column")
		_check(str(dual_lanes[1]["dir"]) == "S", "the blue lane points down at its exit")
	scene.world_index = 0

## The controls under the board: the pixel move counter and the two road buttons.
func _check_controls(scene: Control) -> void:
	scene.world_index = 0
	scene._start_level(0, false)
	var viewport: Vector2 = scene.get_viewport_rect().size
	var board: Rect2 = scene._board_rect(viewport)
	var rects: Dictionary = scene.game_button_rects(viewport, board)
	var close: Rect2 = rects["close"]
	var undo: Rect2 = rects["undo"]
	var reset: Rect2 = rects["reset"]
	_check(Rect2(Vector2.ZERO, viewport).encloses(undo) and Rect2(Vector2.ZERO, viewport).encloses(reset) and Rect2(Vector2.ZERO, viewport).encloses(close), "every control stays on screen")
	_check(undo.position.y > board.end.y and reset.position.y > board.end.y, "both controls sit below the board")
	_check(not undo.intersects(reset), "the controls do not overlap")
	_check(reset.get_center().x < undo.get_center().x, "reset sits to the left of undo")
	_check(reset.get_center().x < viewport.x * 0.25 and undo.get_center().x > viewport.x * 0.75, "the two controls sit in the screen's left and right corners")
	_check(undo.position.y > viewport.y * 0.8 and reset.position.y > viewport.y * 0.8, "the two controls sit along the foot of the screen")
	_check(not close.intersects(board) and close.get_center().x < viewport.x * 0.5 and close.get_center().y < viewport.y * 0.5, "close sits in the page's top-left corner")
	_check(not close.intersects(undo) and not close.intersects(reset), "close does not overlap the other controls")

	var limit: int = scene.move_limit()
	_check(scene.move_counter_text() == "0/%d" % limit, "the counter starts at zero (%s)" % scene.move_counter_text())

	var start: Array = _anchors(scene.current_blocks)
	var solution: Array = PuzzleSolver.solve(scene.level_list()[0], scene.rule())["solution"]
	_apply_move(scene, solution[0])
	_check(scene.move_counter_text() == "1/%d" % limit, "the counter follows a move (%s)" % scene.move_counter_text())

	var undo_center: Vector2 = undo.get_center()
	scene._pointer_down(undo_center)
	scene._pointer_up(undo_center)
	_check(scene.moves_used() == 0, "tapping undo takes the move back (%d moves)" % scene.moves_used())
	_check(_anchors(scene.current_blocks) == start, "tapping undo restores the start positions")

	_apply_move(scene, solution[0])
	var reset_center: Vector2 = reset.get_center()
	scene._pointer_down(reset_center)
	scene._pointer_up(reset_center)
	_check(scene.moves_used() == 0, "tapping reset clears the move count (%d moves)" % scene.moves_used())
	_check(_anchors(scene.current_blocks) == start, "tapping reset restores the start positions")
	_check(not scene.undo_slides.is_empty() and scene.undo_progress < 1.0, "reset slides the cars home instead of jumping")

	var close_center: Vector2 = close.get_center()
	scene._pointer_down(close_center)
	scene._pointer_up(close_center)
	_check(scene.screen == "levels", "tapping close returns to the level list (%s)" % scene.screen)
	scene.screen = "worlds"

## The notch: on a phone the safe area is the part of the display no notch, status bar or home
## indicator stands over. The game reads the display's own safe area, scaled into its own
## coordinates, and keeps the header rows and the foot controls inside it.
func _check_safe_area(scene: Control) -> void:
	var viewport: Vector2 = scene.get_viewport_rect().size
	# an iPhone's screen is 1170x2532 pixels: the notch takes 141 off the top, the home
	# indicator 102 off the bottom
	var window := Rect2(Vector2.ZERO, Vector2(1170.0, 2532.0))
	var notched := Rect2(Vector2(0.0, 141.0), Vector2(1170.0, 2532.0 - 141.0 - 102.0))
	var phone := Vector2(viewport.x, viewport.x * 2532.0 / 1170.0)
	var scale := phone.x / window.size.x
	var safe: Rect2 = scene.safe_area_in(phone, window, notched)
	_check(is_equal_approx(safe.position.y, 141.0 * scale) and is_equal_approx(safe.end.y, phone.y - 102.0 * scale), "the notch and the home indicator are cut off the screen in the game's own coordinates (%s)" % str(safe))
	_check(is_zero_approx(safe.position.x) and is_equal_approx(safe.size.x, phone.x), "the sides of the screen are left alone (%s)" % str(safe))
	# a display with no notch - a desktop screen a window only partly covers - takes nothing off
	var desktop_window := Rect2(100.0, 60.0, viewport.x, viewport.y * 0.7)
	_check(scene.safe_area_in(viewport, desktop_window, Rect2(Vector2.ZERO, Vector2(1920.0, 1040.0))) == Rect2(Vector2.ZERO, viewport), "a display with no notch takes nothing off the game")
	_check(scene.safe_area_in(viewport, desktop_window, Rect2()) == Rect2(Vector2.ZERO, viewport), "nor does a display with nothing to report")
	_check(scene.safe_area_in(viewport, desktop_window, Rect2(3000.0, 3000.0, 800.0, 800.0)) == Rect2(Vector2.ZERO, viewport), "and a reading from somewhere else entirely is ignored")
	_check(scene.safe_area(viewport) == Rect2(Vector2.ZERO, viewport), "and on this desktop the whole screen is safe (%s)" % str(scene.safe_area(viewport)))

	# with a notch pinned over the game, every row that hugs an edge of the screen clears it
	scene.safe_area_override = safe
	var board: Rect2 = scene._board_rect(phone)
	var rects: Dictionary = scene.game_button_rects(phone, board)
	_check((rects["close"] as Rect2).position.y >= safe.position.y and (rects["settings"] as Rect2).position.y >= safe.position.y, "the level's close and settings buttons stand below the notch (%s, %s)" % [str(rects["close"]), str(rects["settings"])])
	_check((rects["undo"] as Rect2).end.y <= safe.end.y and (rects["reset"] as Rect2).end.y <= safe.end.y, "undo and reset stand above the home indicator (%s, %s)" % [str(rects["undo"]), str(rects["reset"])])
	_check(not (rects["close"] as Rect2).intersects(board) and not (rects["settings"] as Rect2).intersects(board), "the header still clears the board (%s in %s)" % [str(rects["settings"]), str(board)])
	var editor: Dictionary = scene._creator_rects(phone)
	var editor_board: Rect2 = editor["board"]
	_check((editor["back"] as Rect2).position.y >= safe.position.y and (editor["name"] as Rect2).position.y >= safe.position.y, "the creator's back arrow and name plate stand below the notch (%s, %s)" % [str(editor["back"]), str(editor["name"])])
	_check((editor["dots"] as Rect2).end.y <= safe.end.y, "the creator's page dots stand above the home indicator (%s)" % str(editor["dots"]))
	_check(editor_board.position.y >= (editor["name"] as Rect2).end.y and editor_board.end.y <= (editor["status"] as Rect2).position.y, "the board still fits between the header and the foot (%s)" % str(editor_board))
	scene.screen = "worlds"
	_check(scene._world_dots_baseline(phone) <= safe.end.y, "the world map's dots stand above the home indicator (%.1f)" % scene._world_dots_baseline(phone))
	_check(scene._settings_button_rect(phone).end.y <= safe.end.y, "and so does its cog (%s)" % str(scene._settings_button_rect(phone)))
	scene.screen = "levels"
	_check(scene._level_dots_baseline(phone) <= safe.end.y and scene._settings_button_rect(phone).end.y <= safe.end.y, "and the level select keeps its dots and cog above it too (%s)" % str(scene._settings_button_rect(phone)))
	scene.screen = "worlds"
	scene.safe_area_override = Rect2()

## The popup shown once a level is done: the stars, the perfect target, and its two
## ways forward.
func _check_win_popup(scene: Control) -> void:
	scene.world_index = 0
	scene._start_level(0, false)
	var viewport: Vector2 = scene.get_viewport_rect().size
	var board: Rect2 = scene._board_rect(viewport)
	var cell_size := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var panel: Rect2 = scene._win_panel_rect(board, cell_size)
	var buttons: Dictionary = scene._win_button_rects(panel, cell_size)
	_check(panel.encloses(buttons["primary"]) and panel.encloses(buttons["replay"]), "the popup buttons sit inside the card")
	_check(not buttons["primary"].intersects(buttons["replay"]), "the popup buttons do not overlap")
	_check(scene.win_primary_label() == "NEXT", "a mid-level offers the next level (%s)" % scene.win_primary_label())

	var solution: Array = PuzzleSolver.solve(scene.level_list()[0], scene.rule())["solution"]
	for move in solution:
		_apply_move(scene, move)
	_settle_animations(scene)
	_check(scene.won and scene.earned_stars == 3, "a perfect run wins with three stars (%d)" % scene.earned_stars)

	# the card deals its stars one after another and the verdict fades in once they have landed
	var perfect_par: int = scene.par_of(scene.level_index)
	_check(scene.win_verdict_text() == "PERFECT! %d/%d" % [scene.moves_used(), perfect_par], "a three-star run reads PERFECT! with its moves and the par (%s)" % scene.win_verdict_text())
	var perfect_runs: Array = scene.win_verdict_runs()
	_check(perfect_runs.size() == 4 and str(perfect_runs[0][0]) == "PERFECT! " and str(perfect_runs[1][0]) == str(scene.moves_used()) and str(perfect_runs[2][0]) == "/" and str(perfect_runs[3][0]) == str(perfect_par), "the numbers follow the headline without brackets (%s)" % str(perfect_runs))
	_check(perfect_runs[1][1] == scene.WIN_PAR_INK and perfect_runs[3][1] == scene.WIN_PAR_INK and perfect_runs[2][1] != scene.WIN_PAR_INK and perfect_runs[0][1] != scene.WIN_PAR_INK, "with both numbers in green and the slash between them left plain")
	_check(scene.win_reveal_tween != null and is_zero_approx(scene.win_reveal_clock), "the card's reveal starts when the level clears")
	scene._stop_win_reveal()
	scene.win_reveal_clock = 0.0
	_check(is_zero_approx(scene._win_star_scale(0)) and is_zero_approx(scene._win_star_scale(2)) and is_zero_approx(scene._win_text_alpha()), "no star or verdict is up the instant the card appears")
	scene.win_reveal_clock = scene.WIN_STAR_DELAY + 0.01
	_check(scene._win_star_scale(0) > 0.0 and is_zero_approx(scene._win_star_scale(1)) and is_zero_approx(scene._win_star_scale(2)), "the first star pops in on its own")
	scene.win_reveal_clock = scene.WIN_STAR_DELAY + scene.WIN_STAR_STAGGER + 0.01
	_check(scene._win_star_scale(1) > 0.0 and is_zero_approx(scene._win_star_scale(2)), "then the second follows it")
	var stars_landed: float = scene.WIN_STAR_DELAY + 2.0 * scene.WIN_STAR_STAGGER + scene.WIN_STAR_POP_TIME
	scene.win_reveal_clock = stars_landed - 0.01
	_check(is_zero_approx(scene._win_text_alpha()), "the verdict waits until the last star has landed (%s)" % scene.win_verdict_text())
	scene.win_reveal_clock = stars_landed + 0.01
	_check(scene._win_star_scale(2) > 0.9 and scene._win_text_alpha() > 0.0 and scene._win_text_alpha() < 1.0, "and then fades in")
	scene.win_reveal_clock = scene._win_reveal_time()
	_check(is_equal_approx(scene._win_star_scale(2), 1.0) and is_equal_approx(scene._win_text_alpha(), 1.0), "until the stars and the verdict are fully shown")
	scene._restart_win_reveal()
	scene.win_reveal_tween.custom_step(scene._win_reveal_time() + 0.1)
	_check(scene.win_reveal_tween == null and is_equal_approx(scene._win_text_alpha(), 1.0), "the reveal plays out on its own clock and tidies up after itself")

	# one or two stars read NICE! with the moves played against the par, and just the par is
	# written in green so it stands out as the target
	var saved_stars: int = scene.earned_stars
	var saved_history: Array = scene.move_history.duplicate()
	var par: int = scene.par_of(scene.level_index)
	scene.earned_stars = 2
	scene.move_history.append({})
	_check(scene.win_verdict_text() == "NICE! %d/%d" % [par + 1, par], "a two-star run says NICE! with its moves and the par (%s)" % scene.win_verdict_text())
	var nice_runs: Array = scene.win_verdict_runs()
	_check(nice_runs.size() == 2 and str(nice_runs[0][0]) == "NICE! %d/" % (par + 1) and str(nice_runs[1][0]) == str(par), "the moves stand in white with only the par split off (%s)" % str(nice_runs))
	_check(nice_runs[1][1] == scene.WIN_PAR_INK and nice_runs[0][1] != scene.WIN_PAR_INK, "and only the par is written in green")
	scene.earned_stars = 1
	scene.move_history.append({})
	_check(scene.win_verdict_text() == "NICE! %d/%d" % [par + 2, par], "and so does a one-star run (%s)" % scene.win_verdict_text())
	scene.move_history = saved_history
	scene.earned_stars = saved_stars
	scene.custom_play = true
	scene.custom_par = 0
	scene.earned_stars = 3
	_check(scene.win_verdict_text() == "PERFECT!", "a perfect test run with no par of its own has no numbers to show (%s)" % scene.win_verdict_text())
	scene.earned_stars = 0
	_check(scene.win_verdict_text() == "NICE!", "a test run with no par of its own still says NICE! (%s)" % scene.win_verdict_text())
	scene.custom_play = false
	scene.custom_par = 0
	scene.earned_stars = saved_stars
	scene.win_reveal_clock = 1000000.0

	var replay_center: Vector2 = buttons["replay"].get_center()
	scene.car_sfx_last = ""
	scene._pointer_down(replay_center)
	scene._pointer_up(replay_center)
	_check(not scene.won and scene.moves_used() == 0, "replay restarts the level")
	_check(_last_sfx(scene) == "mouseclick1.ogg", "REPLAY clicks (%s)" % _last_sfx(scene))

	for move in solution:
		_apply_move(scene, move)
	_settle_animations(scene)
	var next_center: Vector2 = buttons["primary"].get_center()
	scene.car_sfx_last = ""
	scene._pointer_down(next_center)
	scene._pointer_up(next_center)
	_check(scene.level_index == 1 and not scene.won, "the primary button opens level 2 (level %d)" % (scene.level_index + 1))
	_check(_last_sfx(scene) == "click1.ogg", "NEXT clicks (%s)" % _last_sfx(scene))

	scene.level_index = LEVELS_ON_A_PAGE - 1
	scene.won = true
	_check(scene.win_primary_label() == "LEVELS", "the last level of a page offers the level list (%s)" % scene.win_primary_label())
	scene._pointer_down(next_center)
	scene._pointer_up(next_center)
	_check(scene.screen == "levels" and scene.level_page == 1, "the last level of a page returns to the list on the next page (%s, page %d)" % [scene.screen, scene.level_page + 1])
	scene.screen = "worlds"

func _has_bay(bays: Array, side: String, row: int, col: int) -> bool:
	for bay in bays:
		if str(bay["side"]) == side and int(bay["row"]) == row and int(bay["col"]) == col:
			return true
	return false

func _check_colour_separation(scene: Control, worlds: Array) -> void:
	var clashes := 0
	var shaded_taxis := 0
	for world_index in range(worlds.size()):
		var levels: Array = worlds[world_index]["levels"]
		for index in range(levels.size()):
			scene.world_index = world_index
			scene.level_index = index
			scene._start_level(index, false)
			var cells := _block_cells(scene.current_blocks)
			for a in range(scene.current_blocks.size()):
				var block: Dictionary = scene.current_blocks[a]
				if PuzzleRules.is_taxi(block) and not is_equal_approx(scene.block_shades[a], 1.0):
					shaded_taxis += 1
				if not _is_plain_car(block):
					continue
				for b in range(a + 1, scene.current_blocks.size()):
					if not _is_plain_car(scene.current_blocks[b]):
						continue
					if scene.block_colors[a] != scene.block_colors[b]:
						continue
					if scene.block_shades[a] != scene.block_shades[b]:
						continue
					if _cells_adjacent(cells[a], cells[b]):
						clashes += 1
	_check(clashes == 0, "touching cars never share a colour (%d clash(es))" % clashes)
	_check(shaded_taxis == 0, "every taxi is the same yellow (%d shaded)" % shaded_taxis)
	_check(_check_level_bands(scene, worlds), "every level's light matches its par")
	scene.screen = "worlds"

## The level stops' traffic lights name the difficulty band the par falls in.
func _check_level_bands(scene: Control, worlds: Array) -> bool:
	var wrong := 0
	for world_index in range(worlds.size()):
		scene.world_index = world_index
		for index in range(scene.level_list().size()):
			var par: int = scene.par_of(index)
			var band: String = scene.level_band(index)
			var expected := "easy" if par <= 9 else ("medium" if par <= 14 else "hard")
			if band != expected:
				wrong += 1
	if wrong > 0:
		printerr("%d level(s) show the wrong traffic light" % wrong)
	return wrong == 0

func _is_plain_car(block: Dictionary) -> bool:
	return not PuzzleRules.is_target(block) and not PuzzleRules.is_taxi(block)

func _block_cells(blocks: Array) -> Array:
	var cells: Array = []
	for block in blocks:
		var list: Array = []
		for offset in range(int(block["length"])):
			list.append(PuzzleRules.cell_of(block, PuzzleRules.anchor(block), offset))
		cells.append(list)
	return cells

func _cells_adjacent(first: Array, second: Array) -> bool:
	for a in first:
		for b in second:
			if absi(a.x - b.x) <= 1 and absi(a.y - b.y) <= 1:
				return true
	return false

func _check_star_thresholds(scene: Control) -> void:
	_check(scene.stars_for(5, 7, 5) == 3, "par moves earns 3 stars")
	_check(scene.stars_for(5, 7, 6) == 2, "one over par earns 2 stars")
	_check(scene.stars_for(5, 7, 7) == 1, "the last allowed move earns 1 star")

## A finished world is rated by its weakest level: one star while any is only worth one, two
## while every one is worth more than one but not all are perfect, three when all are.
func _check_world_rating(scene: Control) -> void:
	var saved_stars: Dictionary = scene.level_stars.duplicate()
	var count: int = scene.worlds[0]["levels"].size()
	scene.level_stars.clear()
	_check(scene.world_rating(0) == 0, "a world with nothing played has no rating")
	for level in range(count):
		scene.level_stars["downtown/%d" % level] = 3
	scene.level_stars["downtown/0"] = 2
	scene.level_stars["downtown/1"] = 1
	_check(scene.world_rating(0) == 1, "a world with a one-star level is rated one")
	scene.level_stars["downtown/1"] = 2
	_check(scene.world_rating(0) == 2, "a world with a two-star level is rated two")
	scene.level_stars["downtown/0"] = 3
	scene.level_stars["downtown/1"] = 3
	_check(scene.world_rating(0) == 3, "a world of perfect levels is rated three")
	scene.level_stars.clear()
	for level in range(count - 1):
		scene.level_stars["downtown/%d" % level] = 3
	_check(scene.world_rating(0) == 0, "a world one level short of finished has no rating")
	scene.level_stars = saved_stars

func _check_world_gates(scene: Control, worlds: Array) -> void:
	for index in range(worlds.size()):
		_check(scene.world_is_unlocked(index), "world %d is open with playtest enabled" % (index + 1))

	var playtest: bool = scene.playtest_unlock_all
	var saved_stars: Dictionary = scene.level_stars.duplicate()
	scene.playtest_unlock_all = false
	scene.level_stars.clear()
	_check(scene.world_is_unlocked(0), "world 1 stays open with no stars")
	_check(not scene.world_is_unlocked(1), "world 2 is locked with no stars")
	_check(not scene.world_is_unlocked(2), "world 3 is locked with no stars")

	var gate := int(worlds[1]["stars_required"])
	while scene.total_stars() < gate:
		scene.level_stars["filler/%d" % scene.total_stars()] = 3
	_check(scene.world_is_unlocked(1), "world 2 opens at %d stars" % gate)
	_check(not scene.world_is_unlocked(2), "world 3 stays locked below its own gate")

	var third_gate := int(worlds[2]["stars_required"])
	while scene.total_stars() < third_gate:
		scene.level_stars["filler/%d" % scene.total_stars()] = 3
	_check(scene.world_is_unlocked(2), "world 3 opens at %d stars" % third_gate)

	scene.level_stars.clear()
	scene.playtest_unlock_all = playtest
	scene.level_stars = saved_stars

## The tutorial opens in three parts per world - on opening a world's level list, on entering a
## level, and on leaving a level for the list - plus one page for the level creator. Each part
## keeps opening at its moment until its checkbox is ticked to put that tutorial away for good.
func _check_tutorials(scene: Control, _worlds: Array) -> void:
	var playtest: bool = scene.playtest_unlock_all
	scene.playtest_unlock_all = true
	var viewport: Vector2 = scene.get_viewport_rect().size
	_check(scene.TUTORIAL_OPT_OUT_LABEL == "DON'T SHOW THIS AGAIN", "the opt-out checkbox offers not to show the tutorial again")
	scene.screen = "worlds"
	scene._show_world(0)
	_check(scene.tutorials_muted.is_empty() and not scene.tutorial_open, "the tutorial starts with no tutorial muted")
	_tap_world_card(scene, 0, false)
	if not _check(scene.screen == "levels" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_LEVELS, "opening a world shows the first tutorial part"):
		return
	_check(scene.tutorial_stage_index() == 0 and scene.TUTORIAL_STAGES.size() == 3, "the first part is tutorial 1 of 3")
	var pages: Array = scene.tutorial_pages()
	_check(pages.size() == 2, "the level-list tutorial has two pages (%d)" % pages.size())
	_check(str(pages[0]["title"]) == "WELCOME TO BUSY VILLAGE" and _tutorial_copy(pages[0]).contains("VILLAGE"), "the first page welcomes the player to the world")
	_check(str(pages[1]["title"]) == "PICK A LEVEL" and _tutorial_copy(pages[1]).contains("TAP A LEVEL CARD") and _tutorial_copy(pages[1]).contains("DIFFICULT"), "the second page explains selecting a level and its difficulty")
	_check(not _tutorial_copy(pages[1]).contains("TOP RIGHT") and not _tutorial_copy(pages[0]).contains("TOP RIGHT"), "the level-list tutorial does not explain the stars in the top right")
	# the card is modal: a tap on a level under it moves nothing
	var slot: Vector2 = scene.level_card_rect(0).get_center()
	scene._pointer_down(slot)
	scene._pointer_up(slot)
	_check(scene.screen == "levels" and scene.tutorial_open and scene.street_car_level < 0, "the tutorial holds the screen until it is dismissed")
	var layout: Dictionary = scene.tutorial_layout(viewport)
	_check(not scene.tutorial_opt_out, "the tutorial opens with its checkbox clear")
	# swiping the card turns its pages: left forward, right back
	scene._pointer_down(Vector2(viewport.x * 0.25, viewport.y * 0.5))
	scene._pointer_move(Vector2(viewport.x * 0.75, viewport.y * 0.5))
	scene._pointer_up(Vector2(viewport.x * 0.75, viewport.y * 0.5))
	_check(scene.tutorial_page == 0, "swiping right on the first page leaves it there")
	scene.play_sfx("select")
	scene._pointer_down(Vector2(viewport.x * 0.75, viewport.y * 0.5))
	scene._pointer_move(Vector2(viewport.x * 0.25, viewport.y * 0.5))
	scene._pointer_up(Vector2(viewport.x * 0.25, viewport.y * 0.5))
	_check(scene.tutorial_page == 1, "swiping left turns to the next tutorial page (%d)" % scene.tutorial_page)
	_check(_last_sfx(scene) == "rollover6.ogg", "a tutorial swipe rolls over (%s)" % _last_sfx(scene))
	scene._pointer_down(Vector2(viewport.x * 0.25, viewport.y * 0.5))
	scene._pointer_move(Vector2(viewport.x * 0.75, viewport.y * 0.5))
	scene._pointer_up(Vector2(viewport.x * 0.75, viewport.y * 0.5))
	_check(scene.tutorial_page == 0, "swiping right returns to the first tutorial page (%d)" % scene.tutorial_page)
	scene._pointer_down(Vector2(viewport.x * 0.5, viewport.y * 0.35))
	scene._pointer_move(Vector2(viewport.x * 0.5, viewport.y * 0.75))
	scene._pointer_up(Vector2(viewport.x * 0.5, viewport.y * 0.75))
	_check(scene.tutorial_page == 0, "a mostly vertical drag is not a tutorial swipe")
	# buttons and the optional checkbox
	_tap_rect(scene, layout["back"])
	_check(scene.tutorial_open and scene.tutorial_page == 0, "BACK is inert on the first page")
	_tap_rect(scene, layout["check"])
	_check(scene.tutorial_opt_out, "tapping the checkbox ticks it")
	_tap_rect(scene, layout["next"])
	_check(scene.tutorial_page == 1 and scene.tutorial_opt_out, "the tick stays with the tutorial across pages")
	_tap_rect(scene, layout["check"])
	_check(not scene.tutorial_opt_out, "tapping it again clears it")
	_tap_rect(scene, layout["back"])
	_check(scene.tutorial_page == 0, "BACK returns to the first page")
	_tap_rect(scene, layout["next"])
	_check(scene.tutorial_page == 1, "NEXT reaches the second page (%d)" % scene.tutorial_page)
	_tap_rect(scene, layout["next"])
	_check(not scene.tutorial_open and not scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_LEVELS, 0), "GOT IT closes the tutorial without muting it")
	# reopening the world shows the first part again
	scene.screen = "worlds"
	scene._show_world(0)
	_tap_world_card(scene, 0, false)
	_check(scene.screen == "levels" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_LEVELS, "opening a world again repeats the first tutorial part")
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["skip"])
	_check(not scene.tutorial_open and not scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_LEVELS, 0), "SKIP closes it without muting it")
	# the second part opens on entering a level
	scene._start_level(0, false)
	if not _check(scene.screen == "game" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_PLAY, "entering a level shows the second tutorial part"):
		return
	_check(scene.tutorial_stage_index() == 1, "the level part is tutorial 2 of 3")
	pages = scene.tutorial_pages()
	_check(pages.size() == 2, "the level tutorial has two pages (%d)" % pages.size())
	_check(str(pages[0]["title"]) == "HOW TO PLAY" and _tutorial_copy(pages[0]).contains("DRAG A CAR"), "the level tutorial explains how cars move")
	_check(str(pages[1]["title"]) == "FREE THE RED CIVIC" and _tutorial_copy(pages[1]).contains("ESCAPE") and _tutorial_copy(pages[1]).contains("MOVE LIMIT"), "and what the goal and move limit of the game are")
	_check((pages[1]["lines"] as Array).size() <= 4, "the goal page is summarised in four lines or fewer (%d)" % (pages[1]["lines"] as Array).size())
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["skip"])
	_check(not scene.tutorial_open and not scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_PLAY, 0), "SKIP closes the level tutorial without muting it")
	# entering another level repeats it
	scene._start_level(1, false)
	_check(scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_PLAY, "entering another level repeats the level tutorial")
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["skip"])
	_check(not scene.tutorial_open, "closing the repeated level tutorial works")
	# the last part opens when a level is left for the level list
	var board: Rect2 = scene._board_rect(viewport)
	var buttons: Dictionary = scene.game_button_rects(viewport, board)
	_tap_rect(scene, buttons["close"])
	if not _check(scene.screen == "levels" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_STREET, "leaving a level shows the last tutorial part"):
		return
	_check(scene.tutorial_stage_index() == 2, "the level-list part is tutorial 3 of 3")
	pages = scene.tutorial_pages()
	_check(pages.size() == 2, "the final tutorial has two pages (%d)" % pages.size())
	_check(str(pages[0]["title"]) == "MOVE BETWEEN LEVELS" and _tutorial_copy(pages[0]).contains("SWIPE") and _tutorial_copy(pages[0]).contains("FORWARD AND BACK"), "the final tutorial explains swiping between levels without mentioning the street")
	_check(not _tutorial_copy(pages[0]).contains("STREET"), "the swipe page no longer says on the street")
	_check(str(pages[1]["title"]) == "SEE YOUR STARS" and _tutorial_copy(pages[1]).contains("STAR BUTTON") and _tutorial_copy(pages[1]).contains("STARS"), "and the star button that shows each level's stars")
	_check(_tutorial_copy(pages[1]).contains("UNLOCK NEW WORLDS"), "and that stars unlock new worlds")
	_check((pages[1]["lines"] as Array).size() <= 3 and not _tutorial_copy(pages[1]).contains("TAP IT AGAIN"), "the stars page is summarised to its most important info")
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["next"])
	_tap_rect(scene, layout["next"])
	_check(not scene.tutorial_open and not scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_STREET, 0), "GOT IT closes the last tutorial part without muting it")
	# after all three parts, the first still repeats while the checkbox is clear
	scene.screen = "worlds"
	scene._show_world(0)
	_tap_world_card(scene, 0, false)
	_check(scene.screen == "levels" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_LEVELS, "tutorials keep repeating until the checkbox is ticked")
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["skip"])
	# worlds 2 and 3 show only one tutorial, when the world is entered: an intro and their rules
	for world_at in [1, 2]:
		scene.screen = "worlds"
		scene._show_world(world_at)
		_tap_world_card(scene, world_at, false)
		if not _check(scene.screen == "levels" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_LEVELS, "world %d opens its tutorial when entered" % (world_at + 1)):
			return
		_check(scene.tutorial_stage_total() == 1, "world %d has only one tutorial part (%d)" % [world_at + 1, scene.tutorial_stage_total()])
		pages = scene.tutorial_pages()
		_check(pages.size() == 2, "world %d's tutorial has two pages (%d)" % [world_at + 1, pages.size()])
		var expected_intro := "WELCOME TO TRAFFIC TOWN" if world_at == 1 else "WELCOME TO CROWDED CITY"
		_check(str(pages[0]["title"]) == expected_intro, "world %d's tutorial opens with its intro (%s)" % [world_at + 1, str(pages[0]["title"])])
		var expected_rules := "MEET THE TAXIS" if world_at == 1 else "TWO WAYS OUT"
		_check(str(pages[1]["title"]) == expected_rules, "world %d's tutorial explains its special rules (%s)" % [world_at + 1, str(pages[1]["title"])])
		var rule_text := _tutorial_copy(pages[1])
		if world_at == 1:
			_check(rule_text.contains("SWIPE A YELLOW TAXI TO MOVE IT ALONG ITS LANE") and rule_text.contains("IT DRIVES UNTIL BLOCKED"), "world 2's rules page explains the taxis")
			_check(not rule_text.contains("TAP A TAXI"), "world 2's rules page no longer mentions tapping taxis")
			_check((pages[1]["lines"] as Array).size() == 3, "world 2's rules page is summarised in three short lines (%d)" % (pages[1]["lines"] as Array).size())
		else:
			_check(rule_text.contains("TWO GOAL CARS") and rule_text.contains("RED") and rule_text.contains("BLUE"), "world 3's rules page explains both exits")
			_check(not rule_text.contains("TAXI"), "world 3's rules page does not repeat the taxis")
		layout = scene.tutorial_layout(viewport)
		_tap_rect(scene, layout["skip"])
		_check(not scene.tutorial_open and not scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_LEVELS, world_at), "world %d's tutorial closes without muting it" % (world_at + 1))
		scene._start_level(0, false)
		_check(not scene.tutorial_open, "world %d shows no tutorial when entering a level" % (world_at + 1))
		board = scene._board_rect(viewport)
		buttons = scene.game_button_rects(viewport, board)
		_tap_rect(scene, buttons["close"])
		_check(scene.screen == "levels" and not scene.tutorial_open, "world %d shows no tutorial when leaving a level" % (world_at + 1))
		scene.screen = "worlds"
		scene._show_world(world_at)
		_tap_world_card(scene, world_at, false)
		_check(scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_LEVELS, "world %d's tutorial repeats when not opted out" % (world_at + 1))
		layout = scene.tutorial_layout(viewport)
		_tap_rect(scene, layout["skip"])
	# the level creator has one tutorial page, shown each time the creator opens until muted
	scene.screen = "worlds"
	scene._show_world(0)
	scene.open_creator()
	if not _check(scene.screen == "creator" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_CREATE, "opening the level creator shows its tutorial"):
		return
	pages = scene.tutorial_pages()
	_check(pages.size() == 1, "the creator tutorial has one page (%d)" % pages.size())
	_check(str(pages[0]["title"]) == "WELCOME TO THE LEVEL CREATOR", "the creator tutorial welcomes the player to the level creator (%s)" % str(pages[0]["title"]))
	var creator_text := _tutorial_copy(pages[0])
	_check(creator_text.contains("CREATE CUSTOM LEVELS") and creator_text.contains("DRAG A CAR ONTO THE BOARD") and creator_text.contains("DRAG IT OFF TO REMOVE IT"), "the creator tutorial explains dragging a car on and off the board")
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["next"])
	_check(not scene.tutorial_open and not scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_CREATE), "GOT IT closes the creator tutorial without muting it")
	scene._leave_creator()
	scene.screen = "worlds"
	scene._show_world(0)
	scene.open_creator()
	_check(scene.screen == "creator" and scene.tutorial_open and scene.tutorial_stage == scene.TUTORIAL_STAGE_CREATE, "the creator tutorial repeats until muted")
	layout = scene.tutorial_layout(viewport)
	_tap_rect(scene, layout["check"])
	_tap_rect(scene, layout["skip"])
	_check(scene.tutorial_stage_muted(scene.TUTORIAL_STAGE_CREATE), "the creator tutorial can be muted on its own")
	scene._leave_creator()
	scene.screen = "worlds"
	scene._show_world(0)
	scene.open_creator()
	_check(scene.screen == "creator" and not scene.tutorial_open, "the muted creator tutorial does not open again")
	scene._leave_creator()
	scene.creator_blocks.clear()
	scene.creator_name = ""
	scene.creator_editing_id = -1
	scene.screen = "worlds"
	scene._show_world(0)
	# ticking the checkbox mutes only the tutorial it was ticked on
	if FileAccess.file_exists(TEST_TUTORIAL_OFF_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_TUTORIAL_OFF_PATH))
	var muted_scene: Control = load("res://scenes/main.tscn").instantiate()
	muted_scene.progress_path = TEST_TUTORIAL_OFF_PATH
	muted_scene.custom_levels_path = TEST_CUSTOM_PATH
	root.add_child(muted_scene)
	muted_scene.playtest_unlock_all = true
	muted_scene.screen = "worlds"
	muted_scene._show_world(0)
	muted_scene._open_world_levels(0)
	_check(muted_scene.tutorial_open and muted_scene.tutorial_stage == muted_scene.TUTORIAL_STAGE_LEVELS, "a fresh save opens the first tutorial part")
	layout = muted_scene.tutorial_layout(viewport)
	_tap_rect(muted_scene, layout["check"])
	_tap_rect(muted_scene, layout["skip"])
	_check(muted_scene.tutorial_stage_muted(muted_scene.TUTORIAL_STAGE_LEVELS, 0), "ticking the checkbox mutes that tutorial")
	_check(not muted_scene.tutorial_stage_muted(muted_scene.TUTORIAL_STAGE_PLAY, 0) and not muted_scene.tutorial_stage_muted(muted_scene.TUTORIAL_STAGE_STREET, 0), "muting one tutorial leaves the other tutorials on")
	muted_scene.screen = "worlds"
	muted_scene._show_world(0)
	muted_scene._open_world_levels(0)
	_check(not muted_scene.tutorial_open, "the muted tutorial does not open again")
	muted_scene._start_level(0, false)
	if not _check(muted_scene.tutorial_open and muted_scene.tutorial_stage == muted_scene.TUTORIAL_STAGE_PLAY, "entering a level still shows the level tutorial"):
		return
	layout = muted_scene.tutorial_layout(viewport)
	_tap_rect(muted_scene, layout["check"])
	_tap_rect(muted_scene, layout["skip"])
	_check(muted_scene.tutorial_stage_muted(muted_scene.TUTORIAL_STAGE_PLAY, 0), "the level tutorial can be muted on its own")
	# the mutes survive a reload, and the unmuted last tutorial still opens
	muted_scene._save_progress()
	var muted_reloaded: Control = load("res://scenes/main.tscn").instantiate()
	muted_reloaded.progress_path = TEST_TUTORIAL_OFF_PATH
	muted_reloaded.custom_levels_path = TEST_CUSTOM_PATH
	root.add_child(muted_reloaded)
	muted_reloaded.playtest_unlock_all = true
	_check(muted_reloaded.tutorial_stage_muted(muted_reloaded.TUTORIAL_STAGE_LEVELS, 0) and muted_reloaded.tutorial_stage_muted(muted_reloaded.TUTORIAL_STAGE_PLAY, 0), "the muted tutorials survive a reload")
	_check(not muted_reloaded.tutorial_stage_muted(muted_reloaded.TUTORIAL_STAGE_STREET, 0), "the unmuted tutorial is not affected")
	muted_reloaded.screen = "worlds"
	muted_reloaded._show_world(0)
	muted_reloaded._open_world_levels(0)
	_check(not muted_reloaded.tutorial_open, "the muted first tutorial stays away after a reload")
	muted_reloaded._start_level(0, false)
	_check(not muted_reloaded.tutorial_open, "the muted level tutorial stays away after a reload")
	var muted_board: Rect2 = muted_reloaded._board_rect(viewport)
	var muted_buttons: Dictionary = muted_reloaded.game_button_rects(viewport, muted_board)
	_tap_rect(muted_reloaded, muted_buttons["close"])
	_check(muted_reloaded.screen == "levels" and muted_reloaded.tutorial_open and muted_reloaded.tutorial_stage == muted_reloaded.TUTORIAL_STAGE_STREET, "the unmuted last tutorial still opens")
	muted_reloaded.close_tutorial()
	root.remove_child(muted_reloaded)
	muted_reloaded.free()
	root.remove_child(muted_scene)
	muted_scene.free()
	if FileAccess.file_exists(TEST_TUTORIAL_OFF_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_TUTORIAL_OFF_PATH))
	# later gameplay checks do not need tutorials interrupting them
	_mute_tutorials_for_tests(scene)
	scene.screen = "worlds"
	scene._show_world(0)
	scene.playtest_unlock_all = playtest

func _mute_tutorials_for_tests(scene: Control) -> void:
	for world_at in range(scene.worlds.size()):
		for stage in scene.TUTORIAL_STAGES:
			if str(stage) == scene.TUTORIAL_STAGE_LEVELS or scene.world_uses_full_tutorial(world_at):
				scene.tutorials_muted[scene.tutorial_key(str(stage), world_at)] = true
	scene._save_progress()

func _tutorial_copy(page: Dictionary) -> String:
	var text := ""
	for line in page.get("lines", []):
		text += str(line) + " "
	return text

## The level select map: a right-angled street that runs in from the left edge of the
## first page and out of the right edge, with the page's stops along it.
func _check_level_map(scene: Control) -> void:
	scene.world_index = 0
	scene.level_page = 0
	var viewport: Vector2 = scene.get_viewport_rect().size
	var screen := Rect2(Vector2.ZERO, viewport)
	var start: Vector2 = scene.level_road_point(viewport, 0.0)
	var finish: Vector2 = scene.level_road_point(viewport, 1.0)
	_check(is_zero_approx(start.x), "the road starts at the left edge (%.0f)" % start.x)
	_check(finish.x >= viewport.x, "the road leaves past the right edge (%.0f)" % finish.x)

	var points: PackedVector2Array = scene.level_road_points(viewport)
	var square := true
	for index in range(points.size() - 1):
		var step: Vector2 = points[index + 1] - points[index]
		if not (is_zero_approx(step.x) or is_zero_approx(step.y)):
			square = false
	_check(square, "every run of the road is straight and every corner a right angle")

	# a tablet has more tiles across than a phone, and the road has to fill them rather than
	# leaving a strip of rooftops where it should run out of the page
	var wide := Vector2(960.0, 1280.0)
	var wide_finish: Vector2 = scene.level_road_point(wide, 1.0)
	_check(wide_finish.x >= wide.x, "on a wider screen the road still leaves past the right edge (%.0f of %.0f)" % [wide_finish.x, wide.x])
	for slot in range(scene.page_level_count()):
		var spot: Vector2 = scene.level_stop_point(slot, 0, wide)
		if not _check(spot.x > 0.0 and spot.x < wide.x and spot.y > 0.0 and spot.y < wide.y, "stop %d stays on a wider page (%.0f, %.0f)" % [slot + 1, spot.x, spot.y]):
			break
	var grid: Vector2i = scene._city_page_grid(wide)
	var last_run: Rect2i = scene._city_roads(0, grid.x, grid.y)[scene.page_level_count() - 1]
	_check(last_run.end.x >= grid.x, "the street itself runs to the right edge of a wide page (%d of %d tiles)" % [last_run.end.x, grid.x])

	# the red car only drives onto a page whose first level is open
	var world_id := str(scene.world()["id"])
	var opened := int(scene.world_unlocked.get(world_id, 1))
	scene.world_unlocked[world_id] = scene.level_list().size()
	scene._show_page(1)
	var enters: Vector2 = scene.level_road_point(viewport, 0.0)
	var leaves: Vector2 = scene.level_road_point(viewport, 1.0)
	_check(is_zero_approx(enters.x) and is_equal_approx(enters.y, finish.y), "page 2 carries the road on at the left edge, level with where page 1 left off")
	_check(leaves.x >= viewport.x, "page 2 leaves past the right edge (%.0f)" % leaves.x)
	_check(scene.street_car < 0.0 and scene.street_car_tween != null, "reaching an open page brings the red car in from off the page (%.2f)" % scene.street_car)
	scene._settle_street_car()
	var parked: Vector2 = scene.level_road_point(viewport, scene.street_car)
	_check(screen.has_point(parked), "the red car pulls up on the street (%.0f, %.0f)" % [parked.x, parked.y])
	_check(scene.street_car > 0.05 and scene.street_car < 0.95, "the red car parks on the page, not at its edge (%.2f)" % scene.street_car)

	var playtest: bool = scene.playtest_unlock_all
	scene.playtest_unlock_all = false
	scene.world_unlocked[world_id] = 1
	scene._show_page(1)
	_check(not scene.level_is_unlocked(scene.page_start()), "page 2 starts on a shut level with only level 1 open")
	_check(scene.street_car_tween == null and not scene._street_car_open(), "the red car stays off a page whose first level is shut (%.2f)" % scene.street_car)
	scene.playtest_unlock_all = playtest
	scene.world_unlocked[world_id] = opened
	scene._show_page(2)
	var next_enters: Vector2 = scene.level_road_point(viewport, 0.0)
	_check(is_zero_approx(next_enters.x) and is_equal_approx(next_enters.y, leaves.y), "page 3 carries the road on at the left edge, level with where page 2 left off")
	scene._show_page(0)

	var previous := Rect2()
	for slot in range(scene.page_level_count()):
		var rect: Rect2 = scene.level_card_rect(slot)
		_check(screen.encloses(rect), "level box %d stays on screen" % (slot + 1))
		if slot > 0:
			_check(not rect.intersects(previous), "level boxes %d and %d do not overlap" % [slot, slot + 1])
		previous = rect
	# the header stands on a dark shade that fades out down the page, so its white lettering
	# reads against whatever buildings show through behind it
	var shade: ImageTexture = scene._level_shade_texture()
	var shade_image: Image = shade.get_image()
	_check(shade_image.get_height() == scene.WORLD_SHADE_STEPS, "the level header's shade is a ramp of %d rows (%d)" % [scene.WORLD_SHADE_STEPS, shade_image.get_height()])
	_check(shade_image.get_pixel(0, 0).a >= 0.8, "darkest at the very top of the screen (%.2f)" % shade_image.get_pixel(0, 0).a)
	_check(shade_image.get_pixel(0, scene.WORLD_SHADE_STEPS - 1).a <= 0.01, "and fading to nothing at its foot (%.2f)" % shade_image.get_pixel(0, scene.WORLD_SHADE_STEPS - 1).a)
	_check(scene._world_shade_texture().get_image().get_pixel(0, 0).a < shade_image.get_pixel(0, 0).a, "the level header's shade is deeper than the world select's top ramp")
	scene.screen = "worlds"

## The scenery's trees and lanterns: drawn well above the pack's own scale, stood centred on
## the tile they are planted on with their feet on its bottom edge, left at their own size for
## the bins and hydrants - and only what each world actually uses.
func _check_scenery(scene: Control) -> void:
	var atlas := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	atlas.fill_rect(Rect2i(0, 0, 9, 32), Color.WHITE)
	var page := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	scene._city_blit_prop(page, atlas, Rect2(0, 0, 9, 32), Vector2i(2, 3), 2.0)
	# a 9x32 lamp scaled twice stands 18x64 with its feet on the bottom of tile (2, 3),
	# centred across that tile
	_check(_opaque_bounds(page) == Rect2i(31, 0, 18, 64), "a prop stands centred on its tile at the scale it is given (%s)" % str(_opaque_bounds(page)))
	var grid: Vector2i = scene._city_page_grid(scene.get_viewport_rect().size)
	var runs: Array = scene._city_roads(0, grid.x, grid.y)
	var road: Dictionary = scene._city_road_cells(runs)
	# the village carries no lanterns, bins or hydrants: trees are its only props
	_check(scene._city_furniture_layout(0, road, grid.x).is_empty(), "the village's kerb carries no lanterns, bins or hydrants")
	var layout: Dictionary = scene._city_building_layout(0, road, grid.x, runs)
	var on_road := false
	for spot: Dictionary in layout["placed"]:
		var base: Vector2i = spot["base"]
		var size: Vector2i = spot["size"]
		for dy in range(size.y):
			for dx in range(size.x):
				if road.has(base + Vector2i(dx, -dy)):
					on_road = true
	_check(not on_road, "no front is built over a tile of street")
	_check(not (layout["trees"] as Array).is_empty(), "the village plants trees between its streets (%d)" % (layout["trees"] as Array).size())
	# the town and the city carry lanterns at the scenery's larger scale and bins and hydrants
	# at their own, and keep a square clear between their buildings and the road for them
	scene.world_index = 1
	var lamps := 0
	var sized := true
	for item: Dictionary in scene._city_furniture_layout(0, road, grid.x):
		var lantern: bool = scene.CITY_LANTERNS.values().has(item["sprite"])
		if lantern:
			lamps += 1
		sized = sized and is_equal_approx(float(item["scale"]), scene.CITY_LANTERN_SCALE if lantern else 1.0)
	_check(lamps > 0 and sized, "the lanterns stand at the scenery's larger scale and the bins at their own (%d lanterns)" % lamps)
	for world in [1, 2]:
		scene.world_index = world
		var placed: Dictionary = scene._city_building_layout(0, road, grid.x, runs)
		var clear := true
		for spot: Dictionary in placed["placed"]:
			var base: Vector2i = spot["base"]
			var size: Vector2i = spot["size"]
			for dy in range(size.y):
				for dx in range(size.x):
					var cell := Vector2i(base.x + dx, base.y - dy)
					for step in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						if road.has(cell + step):
							clear = false
		_check(clear, "world %d keeps a square clear between its buildings and the road for its props" % (world + 1))
	# the city builds on its vertical stretches instead of planting them
	var city_blocked := {}
	for cell: Vector2i in road.keys():
		city_blocked[cell] = true
	scene.world_index = 2
	_check(scene._city_tree_spots(city_blocked, grid.x, 0, runs).is_empty(), "the city leaves its blocks to the buildings, with no trees among them")
	scene.world_index = 0
	# the street and the scenery standing over it are baked as two layers: the fronts, trees
	# and furniture go down over the road and over the traffic on it, so a house or a lantern
	# near the road covers part of the road instead of being cut off by it
	var viewport: Vector2 = scene.get_viewport_rect().size
	var page_front: ImageTexture = scene._city_page_front_texture(viewport, 0)
	var page_back: ImageTexture = scene._city_page_texture(viewport, 0)
	_check(page_front != null and page_front.get_image().get_size() == page_back.get_image().get_size() and page_front.get_image().get_used_rect().size.x > 0, "a page's scenery is baked as a layer of its own over the street")
	_check(page_front.get_image().get_pixel(0, 0).a < 0.01, "with nothing painted where nothing stands in front of the road")
	var world_front: ImageTexture = scene._world_front_texture(0, viewport)
	var world_back: ImageTexture = scene._world_scene_texture(0, viewport)
	_check(world_front != null and world_front.get_image().get_size() == world_back.get_image().get_size() and world_front.get_image().get_used_rect().size.x > 0, "and a world's scene is dressed the same way")
	# nothing stands over the edge of the page it is baked into: fronts are kept inside the
	# page's own pixels (the tile grid's rounded-up last column would otherwise let a front
	# reach past the screen's right edge), and a prop at the edge is nudged onto the page
	var source := Vector2i(int(ceilf(viewport.x / float(scene.CITY_ART_SCALE))), int(ceilf(viewport.y / float(scene.CITY_ART_SCALE))))
	for world in [0, 1, 2]:
		scene.world_index = world
		var framed: Dictionary = scene._city_building_layout(0, road, grid.x, runs, source)
		var inside := true
		for spot: Dictionary in framed["placed"]:
			var base: Vector2i = spot["base"]
			var size: Vector2i = spot["size"]
			if (base.x + size.x) * int(scene.CITY_TILE_SOURCE) > source.x or (base.y + 1) * int(scene.CITY_TILE_SOURCE) > source.y:
				inside = false
		_check(inside, "world %d keeps every front inside the page's own pixels, with none sliced off at the edge" % (world + 1))
	var edge_atlas := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	edge_atlas.fill_rect(Rect2i(0, 0, 9, 20), Color.WHITE)
	var edge_page := Image.create_empty(40, 48, false, Image.FORMAT_RGBA8)
	scene._city_blit_prop(edge_page, edge_atlas, Rect2(0, 0, 9, 20), Vector2i(2, 2), 2.0)
	_check(_opaque_bounds(edge_page) == Rect2i(22, 8, 18, 40), "a prop at the page's edge is nudged wholly onto the page rather than baked cut off (%s)" % str(_opaque_bounds(edge_page)))
	scene.world_index = 0

## The bounding box of the painted pixels of an image, or an empty rect when it is blank.
func _opaque_bounds(image: Image) -> Rect2i:
	var from := Vector2i(image.get_width(), image.get_height())
	var to := Vector2i(-1, -1)
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y).a > 0.0:
				from.x = mini(from.x, x)
				from.y = mini(from.y, y)
				to.x = maxi(to.x, x)
				to.y = maxi(to.y, y)
	if to.x < from.x:
		return Rect2i()
	return Rect2i(from, to - from + Vector2i.ONE)

func _check_paging(scene: Control, _worlds: Array) -> void:
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	_check(scene.screen == "levels", "world 1 opens from the map")
	_check(scene.level_list().size() == 50, "world 1 has 50 levels (%d)" % scene.level_list().size())
	_check(scene.page_count() == 10, "50 levels paginate into 10 pages (%d)" % scene.page_count())
	_check(scene.page_level_count() == LEVELS_ON_A_PAGE, "a full page shows %d levels" % scene.page_level_count())

	# coming into a world lands on the page holding the furthest level opened, not page 1
	var world_id := str(scene.world()["id"])
	var opened := int(scene.world_unlocked.get(world_id, scene.STARTING_UNLOCKED))
	scene.world_unlocked[world_id] = LEVELS_ON_A_PAGE * 3 + 2
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	_check(scene.level_page == 3, "opening a world turns to the page the player is up to (%d)" % (scene.level_page + 1))
	_check(scene.progress_page() == scene.level_page, "and that page is the one holding their furthest level")
	scene.world_unlocked[world_id] = opened

	scene._show_page(0)
	var page_viewport: Vector2 = scene.get_viewport_rect().size
	var middle := page_viewport * 0.5
	var from := Vector2(page_viewport.x * 0.62, middle.y)
	var to := Vector2(page_viewport.x * 0.18, middle.y)
	scene._pointer_down(from)
	scene._pointer_move(from.lerp(to, 0.5))
	_check(absf(scene.level_scroll - 0.22) < 0.03, "the pages ride along with the finger (%.2f)" % scene.level_scroll)
	scene._pointer_up(to)
	_check(scene.level_page == 1, "swiping left turns to page 2 (%d)" % (scene.level_page + 1))
	_check(scene.level_scroll < 0.9, "the pages slide rather than jump (%.2f)" % scene.level_scroll)

	var first_slot: Vector2 = scene.level_card_rect(0).get_center()
	scene._pointer_down(first_slot)
	scene._pointer_up(first_slot)
	_check(scene.street_car_level == LEVELS_ON_A_PAGE, "picking a level sends the red car to it (%d)" % scene.street_car_level)
	_check(scene.screen == "levels", "the level opens only once the car has driven over")
	scene._settle_street_car()
	_check(scene.screen == "game" and scene.level_index == LEVELS_ON_A_PAGE, "the first tile on page 2 opens level %d" % (LEVELS_ON_A_PAGE + 1))
	scene.screen = "levels"

	_swipe_scene(scene, Vector2(page_viewport.x * 0.18, middle.y), Vector2(page_viewport.x * 0.62, middle.y))
	_check(scene.level_page == 0, "swiping right returns to page 1 (%d)" % (scene.level_page + 1))

	# the dots at the foot of the street are a scrubber: press the row and slide along it to
	# pick a page, the dot the finger points at swelling until it is let go - the pages only
	# turn once the finger is lifted
	scene._show_page(0)
	var page_baseline: float = scene._level_dots_baseline(page_viewport)
	var third_dot: Vector2 = scene._page_dot_position(page_viewport, 2.0, scene.page_count(), page_baseline)
	var seventh_dot: Vector2 = scene._page_dot_position(page_viewport, 6.0, scene.page_count(), page_baseline)
	_check(scene._dots_touch_rect(page_viewport).has_point(third_dot) and scene._dots_touch_rect(page_viewport).has_point(seventh_dot), "the level dots row answers to the finger")
	scene._pointer_down(third_dot)
	_check(scene.dots_scrub and scene.dots_scrub_target == 2, "pressing the third dot picks page 3 (%d)" % (scene.dots_scrub_target + 1))
	_check(is_zero_approx(scene.level_scroll) and scene.level_page == 0, "the street stays on its page while the dots are held (%.2f)" % scene.level_scroll)
	_check(scene.dots_grow_page == 2 and scene.dots_grow_tween != null, "the dot it would land on begins to swell")
	scene.dots_grow_tween.custom_step(0.08)
	_check(scene.dots_grow > 0.0 and scene.dots_grow < 1.0, "and it grows while the finger is held (%.2f)" % scene.dots_grow)
	scene.dots_grow_tween.custom_step(1.0)
	_check(is_equal_approx(scene.dots_grow, 1.0), "until it has swollen to its full size (%.2f)" % scene.dots_grow)
	scene._pointer_move(seventh_dot)
	_check(scene.dots_scrub_target == 6 and is_zero_approx(scene.level_scroll), "sliding along the row picks the page under the finger without turning it yet (%.2f)" % scene.level_scroll)
	_check(scene.dots_grow_page == 6, "the swelling dot follows it (%d)" % scene.dots_grow_page)
	scene._pointer_up(seventh_dot)
	_check(scene.level_page == 6, "letting go turns the street to the page the finger picked (%d)" % (scene.level_page + 1))
	_check(scene.level_scroll < 1.0 and scene.level_settle_tween != null, "and the pages slide there rather than jump (%.2f)" % scene.level_scroll)
	_check(not scene.dots_scrub and scene.dots_grow_page < 0 and is_zero_approx(scene.dots_grow), "and the dot settles back down")
	_check(scene.screen == "levels", "the scrub turns the pages without opening a level (%s)" % scene.screen)
	_check(_last_sfx(scene) == "rollover6.ogg", "the jump rolls over like a swipe (%s)" % _last_sfx(scene))
	# the settings cog keeps its corner of the foot: pressing it opens the settings, not a scrub
	scene._show_page(0)
	var cog: Vector2 = scene._settings_button_rect(page_viewport).get_center()
	scene._pointer_down(cog)
	_check(not scene.dots_scrub, "the settings cog is no part of the dots row")
	scene._pointer_up(cog)
	_check(scene.settings_open, "and still opens the settings")
	scene.close_settings()
	scene._show_page(0)

	scene.screen = "worlds"
	_tap_world_card(scene, 1)
	_check(scene.screen == "levels" and scene.world_index == 1, "world 2 opens from the map")
	_check(scene.level_list().size() == 50, "world 2 has 50 levels (%d)" % scene.level_list().size())
	_check(scene.page_count() == 10, "50 taxi levels paginate into 10 pages (%d)" % scene.page_count())
	scene.screen = "worlds"
	_tap_world_card(scene, 2)
	_check(scene.screen == "levels" and scene.world_index == 2, "world 3 opens from the map")
	_check(scene.level_list().size() == 50, "world 3 has 50 levels (%d)" % scene.level_list().size())
	_check(scene.page_count() == 10, "50 dual levels paginate into 10 pages (%d)" % scene.page_count())
	scene.screen = "worlds"

## The level select's stops show their numbers until the star button in the foot's left corner
## is pressed: then every completed level - and the furthest level reached, as a row of three
## empty stars - turns over to its stars one after another, lowest level first. The stops stay
## as they are while the pages are swiped between, and pressing the button again turns them
## back to their numbers.
func _check_level_reveal(scene: Control) -> void:
	scene.screen = "worlds"
	scene._show_world(0)
	var world_id := str(scene.world()["id"])
	var saved_stars: Dictionary = scene.level_stars.duplicate()
	var saved_unlocked: Dictionary = scene.world_unlocked.duplicate()
	var playtest: bool = scene.playtest_unlock_all
	scene.playtest_unlock_all = false
	scene.world_unlocked[world_id] = 3
	scene.level_stars.clear()
	# levels 1 and 2 are completed, level 3 is the furthest level reached, levels 4 and 5 are
	# still shut
	scene.level_stars["%s/0" % world_id] = 2
	scene.level_stars["%s/1" % world_id] = 3

	# opening the level select from the world map leaves the stops showing their numbers
	_tap_world_card(scene, 0)
	_check(scene.screen == "levels" and scene.level_page == 0, "the world map opens the level select on the player's page")
	_check(not scene.level_stops_flipped and not scene._level_flip_running(), "the stops open showing their numbers, with nothing turning over")
	_check(is_zero_approx(scene._level_stop_flip(0, 0)) and is_zero_approx(scene._level_stop_flip(0, 1)) and is_zero_approx(scene._level_stop_flip(0, 2)), "levels 1, 2 and the furthest level 3 all stand at their numbers")
	_check(scene._level_stop_active(2) and not scene._level_stop_active(1), "the furthest level reached is the one unlocked and not completed")

	# the furthest level reached wears a pale sheen, so the level to play next catches the
	# eye - but only while its world is still unfinished
	_check(scene._level_stop_sheen(2), "the furthest level reached in an unfinished world is swept by the sheen")
	_check(not scene._level_stop_sheen(0) and not scene._level_stop_sheen(1) and not scene._level_stop_sheen(3), "completed and shut stops stay plain")
	var saved_cleared: Dictionary = scene.cleared_levels.duplicate()
	var world_size: int = scene.level_list().size()
	var last_key := "%s/%d" % [world_id, world_size - 1]
	scene.world_unlocked[world_id] = world_size
	scene.cleared_levels[last_key] = true
	_check(scene._level_stop_active(world_size - 1) and not scene._level_stop_sheen(world_size - 1), "beating the world's last level puts the sheen away")
	scene.cleared_levels = saved_cleared
	scene.world_unlocked[world_id] = 3

	# the star button sits in the foot's bottom-left corner, the settings cog's mirror
	var viewport: Vector2 = scene.get_viewport_rect().size
	var star_button: Rect2 = scene.level_star_button_rect(viewport)
	var cog: Rect2 = scene.settings_button_rect(viewport)
	_check(Rect2(Vector2.ZERO, viewport).encloses(star_button), "the star button stays on screen (%s)" % str(star_button))
	_check(star_button.get_center().x < viewport.x * 0.25 and is_equal_approx(star_button.position.y, cog.position.y) and star_button.size.is_equal_approx(cog.size), "it sits in the bottom-left corner, the settings cog's mirror (%s)" % str(star_button))
	_check(not star_button.intersects(cog), "clear of the settings cog on the other side of the dots")
	# the dots row keeps its band to itself: pressing the star button turns the stops, not pages
	scene.play_sfx("select")
	var button_centre := star_button.get_center()
	scene._pointer_down(button_centre)
	_check(not scene.dots_scrub and scene.dots_grow_page < 0, "the star button is no part of the dots row")
	scene._pointer_up(button_centre)
	_check(_last_sfx(scene) == "mouseclick1.ogg", "pressing the star button clicks (%s)" % _last_sfx(scene))
	_check(scene.level_stops_flipped and scene._level_flip_running() and is_zero_approx(scene.level_flip_clock), "and starts the stops turning over to their stars")

	# the stops turn over one after another, the lowest level first and the first stop starting
	# at once; the furthest level turns last, to its row of three empty stars
	_check(is_zero_approx(scene._level_stop_turn(0, 0)), "the first stop has no delay at all (%.2f)" % scene._level_stop_turn(0, 0))
	var total: float = scene._level_flip_time()
	_check(is_equal_approx(total, 2.0 * scene.LEVEL_FLIP_STAGGER + scene.LEVEL_FLIP_TIME), "the flip runs through every stop's turn (%.2f)" % total)
	scene.level_flip_tween.custom_step(0.02)
	_check(scene._level_stop_flip(0, 0) > 0.0 and is_zero_approx(scene._level_stop_flip(0, 1)) and is_zero_approx(scene._level_stop_flip(0, 2)), "the lowest completed level starts turning at once")
	scene.level_flip_tween.custom_step(scene.LEVEL_FLIP_STAGGER - 0.02 + 0.01)
	_check(scene._level_stop_flip(0, 0) > scene._level_stop_flip(0, 1) and scene._level_stop_flip(0, 1) > 0.0 and is_zero_approx(scene._level_stop_flip(0, 2)), "and the next level follows once the one before has started")
	scene.level_flip_tween.custom_step(scene.LEVEL_FLIP_STAGGER)
	_check(scene._level_stop_flip(0, 2) > 0.0, "the furthest level turns to its empty stars last")
	scene.level_flip_tween.custom_step(total)
	_check(not scene._level_flip_running() and scene.level_stops_flipped, "the flip finishes with every stop on its stars")
	_check(is_equal_approx(scene._level_stop_flip(0, 0), 1.0) and is_equal_approx(scene._level_stop_flip(0, 1), 1.0) and is_equal_approx(scene._level_stop_flip(0, 2), 1.0), "levels 1 and 2 stand as their stars, the furthest level as three empty stars")

	# turning to another page leaves the stops as they are, with nothing turning over
	scene._set_level_page(1)
	_check(scene.level_page == 1 and scene.level_stops_flipped and not scene._level_flip_running(), "turning to another page keeps the stops flipped, with nothing turning over")
	_check(is_equal_approx(scene._level_stop_flip(1, 0), 1.0), "so a stop on the new page stands at whichever face the stops are on")
	scene._set_level_page(0)
	scene._settle_street_car()

	# pressing the star button again turns the stops back to their numbers, in the same order as
	# they turned to their stars: the lowest level first
	scene.play_sfx("select")
	button_centre = scene.level_star_button_rect(viewport).get_center()
	scene._pointer_down(button_centre)
	scene._pointer_up(button_centre)
	_check(not scene.level_stops_flipped and scene._level_flip_running(), "pressing the star button again turns the stops back")
	_check(is_equal_approx(scene._level_stop_flip(0, 0), 1.0) and is_equal_approx(scene._level_stop_flip(0, 2), 1.0), "the stops stand at their stars until their turn comes round")
	scene.level_flip_tween.custom_step(0.02)
	_check(scene._level_stop_flip(0, 0) < 1.0 and is_equal_approx(scene._level_stop_flip(0, 1), 1.0) and is_equal_approx(scene._level_stop_flip(0, 2), 1.0), "the lowest level turns back to its number first, the same order as the stars went on")
	scene.level_flip_tween.custom_step(scene.LEVEL_FLIP_STAGGER - 0.02 + 0.01)
	_check(scene._level_stop_flip(0, 0) < scene._level_stop_flip(0, 1) and scene._level_stop_flip(0, 1) < 1.0 and is_equal_approx(scene._level_stop_flip(0, 2), 1.0), "then the next level follows it")
	scene.level_flip_tween.custom_step(scene.LEVEL_FLIP_STAGGER)
	_check(scene._level_stop_flip(0, 2) < 1.0, "and the furthest level turns back last")
	scene.level_flip_tween.custom_step(total)
	_check(not scene._level_flip_running() and not scene.level_stops_flipped, "until every stop stands at its number again")
	_check(is_zero_approx(scene._level_stop_flip(0, 0)) and is_zero_approx(scene._level_stop_flip(0, 1)) and is_zero_approx(scene._level_stop_flip(0, 2)), "with the flip tidy and nothing left turning")

	# leaving the street for the world map and coming back opens on the numbers again
	scene._toggle_level_stops()
	scene.level_flip_tween.custom_step(total)
	_check(scene.level_stops_flipped and not scene._level_flip_running(), "the stops can be left flipped")
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	_check(scene.screen == "levels" and not scene.level_stops_flipped and not scene._level_flip_running(), "and coming back to the street starts on the numbers again")
	_check(is_zero_approx(scene._level_stop_flip(0, 0)), "every stop back on its number")
	scene._settle_street_car()

	# the sheen across the furthest level's stop loops for as long as the street is on show,
	# with a long rest between its passes
	scene._start_level_sheen()
	var sheen: Tween = scene.level_sheen_tween
	_check(sheen != null, "the furthest level's stop carries a sheen while the street is on show")
	sheen.custom_step(scene.LEVEL_SHEEN_SWEEP * 0.5)
	_check(scene.level_sheen > 0.0 and scene.level_sheen < 1.0, "which sweeps across the stop (%.2f)" % scene.level_sheen)
	sheen.custom_step(scene.LEVEL_SHEEN_SWEEP)
	_check(is_equal_approx(scene.level_sheen, 1.0), "completes its pass and rests (%.2f)" % scene.level_sheen)
	sheen.custom_step(scene.LEVEL_SHEEN_PAUSE * 0.5)
	_check(is_equal_approx(scene.level_sheen, 1.0), "for a good while before the next pass")
	sheen.custom_step(scene.LEVEL_SHEEN_PAUSE * 0.5)
	_check(scene.level_sheen > 0.0 and scene.level_sheen < 1.0, "when it sweeps across the stop again (%.2f)" % scene.level_sheen)
	_check(scene.level_sheen_tween == sheen and sheen.is_valid(), "looping as long as the street is on show")
	# the sheen is cut to the stop's face, not spilling past it
	var clipped: PackedVector2Array = scene._clip_polygon(
		PackedVector2Array([Vector2(-5.0, -5.0), Vector2(5.0, -5.0), Vector2(5.0, 15.0), Vector2(-5.0, 15.0)]),
		PackedVector2Array([Vector2(0.0, 0.0), Vector2(10.0, 0.0), Vector2(10.0, 10.0), Vector2(0.0, 10.0)]))
	_check(clipped.size() >= 3 and is_equal_approx(_polygon_area(clipped), 50.0), "the sheen is cut to the rounded face of the stop (%.1f)" % _polygon_area(clipped))
	# and it is put away when the street is left for a level
	scene._start_level(0, false)
	_check(scene.level_sheen_tween == null and is_zero_approx(scene.level_sheen), "stepping into a level puts the sheen away")

	# the star button's star is black in world 1, whose pale dirt a gold star barely shows on,
	# and gold on the darker tarmac of the other two worlds
	scene.world_index = 0
	var village_star: Color = scene._level_star_colour()
	scene.world_index = 1
	var town_star: Color = scene._level_star_colour()
	scene.world_index = 2
	var city_star: Color = scene._level_star_colour()
	scene.world_index = 0
	_check(village_star == Color.BLACK, "the star button's star is black in world 1 (%s)" % str(village_star))
	_check(town_star == scene.STAR and city_star == scene.STAR, "and gold in worlds 2 and 3 (%s, %s)" % [str(town_star), str(city_star)])

	scene.level_stars = saved_stars
	scene.world_unlocked = saved_unlocked
	scene.playtest_unlock_all = playtest
	scene.screen = "worlds"
	scene._show_world(0)
	scene._show_page(0)
	scene._reset_level_stops()
	scene._stop_level_sheen()

## The area of a polygon by the shoelace formula.
func _polygon_area(points: PackedVector2Array) -> float:
	var total := 0.0
	for index in range(points.size()):
		var point: Vector2 = points[index]
		var after: Vector2 = points[(index + 1) % points.size()]
		total += point.x * after.y - after.x * point.y
	return absf(total) * 0.5

func _check_persistence(scene: Control, _worlds: Array) -> void:
	_check(FileAccess.file_exists(TEST_PROGRESS_PATH), "progress is written")
	_check(scene.total_stars() > 0, "stars are totalled across worlds (%d)" % scene.total_stars())
	# the switches in the settings are kept with the rest of the save
	var was_music: bool = scene.music_on
	var was_sfx: bool = scene.sfx_on
	scene.set_music_enabled(false)
	scene.set_sfx_enabled(false)
	var reloaded: Control = load("res://scenes/main.tscn").instantiate()
	reloaded.progress_path = TEST_PROGRESS_PATH
	reloaded.custom_levels_path = TEST_CUSTOM_PATH
	root.add_child(reloaded)
	_check(reloaded.total_stars() == scene.total_stars(), "stars survive a reload")
	_check(reloaded.world_stars(0) > 0 and reloaded.world_stars(1) > 0 and reloaded.world_stars(2) > 0, "each world keeps its own stars")
	_check(not reloaded.music_on and not reloaded.sfx_on, "the music and sfx switches survive a reload")
	_check(reloaded.music_track < 0, "a save with the music off starts silent (%d)" % reloaded.music_track)
	root.remove_child(reloaded)
	reloaded.free()
	scene.set_music_enabled(was_music)
	scene.set_sfx_enabled(was_sfx)

## The music: one track per world, following the world on show, and the settings menu that
## carries the switches for it and for the sound effects.
func _check_music(scene: Control) -> void:
	_check(scene.music_streams.size() == scene.MUSIC_TRACKS.size(), "every world has its own track (%d of %d)" % [scene.music_streams.size(), scene.MUSIC_TRACKS.size()])
	scene.screen = "worlds"
	for index in range(mini(scene.music_streams.size(), scene.worlds.size())):
		scene._show_world(index)
		_check(scene.music_track == index, "world %d plays track %d (%d)" % [index + 1, index + 1, scene.music_track])
	var was_on: bool = scene.music_on
	scene.set_music_enabled(false)
	_check(not scene.music_on and scene.music_track < 0, "turning the music off silences it")
	scene.set_music_enabled(true)
	_check(scene.music_on and scene.music_track == scene.current_track(), "turning it back on plays the world's track again")
	scene.set_music_enabled(was_on)

	_check(scene.settings_available(), "the settings open from the world select")
	scene.open_settings()
	_check(scene.settings_open, "the cog opens the settings")
	var rows: Dictionary = scene._settings_rows(scene.get_viewport_rect().size)
	_check(rows.has("music_switch") and rows.has("sfx_switch") and rows.has("done"), "the menu carries a switch for the music, one for the sfx and a way out")
	_check(rows.has("privacy") and scene.PRIVACY_NOTICE_URL == "https://ferdifuchs22.github.io/Caruzzle/privacy-caruzzle.html", "the menu carries the privacy notice link to its URL (%s)" % scene.PRIVACY_NOTICE_URL)
	var settings_panel: Rect2 = scene._settings_panel_rect(scene.get_viewport_rect().size)
	var privacy_row: Rect2 = rows["privacy"]
	_check(settings_panel.encloses(privacy_row) and privacy_row.position.y >= (rows["sfx"] as Rect2).end.y and privacy_row.end.y <= (rows["done"] as Rect2).position.y, "the privacy notice link sits inside the card between the switches and DONE (%s)" % str(privacy_row))
	# the link opens its URL and leaves the card up behind it; the opener is swapped out so
	# the test does not launch a browser
	var opened: Array = []
	scene.privacy_notice_opener = func(url: String) -> void:
		opened.append(url)
	scene.play_sfx("error")
	scene._handle_settings_tap(privacy_row.get_center(), scene.get_viewport_rect().size)
	_check(opened.size() == 1 and str(opened[0]) == scene.PRIVACY_NOTICE_URL, "tapping the privacy notice opens its URL (%s)" % str(opened))
	_check(scene.settings_open and _last_sfx(scene) == "mouseclick1.ogg", "and the settings stay open with a click (%s)" % _last_sfx(scene))
	scene.privacy_notice_opener = Callable()
	scene.close_settings()
	_check(not scene.settings_open, "and it closes again")
	scene.screen = "levels"
	_check(scene.settings_available(), "the settings open from a world's level select")
	scene.screen = "game"
	_check(scene.settings_available(), "and over a level being played")
	var viewport: Vector2 = scene.get_viewport_rect().size
	var board: Rect2 = scene._board_rect(viewport)
	var buttons: Dictionary = scene.game_button_rects(viewport, board)
	var cog: Rect2 = scene.settings_button_rect(viewport)
	_check(cog == buttons["settings"] and is_equal_approx(cog.position.y, (buttons["close"] as Rect2).position.y), "the cog stands in the level's top-right corner, opposite the close button (%s)" % str(cog))
	_check(not cog.intersects(board) and cog.get_center().x > viewport.x * 0.75 and cog.get_center().y < viewport.y * 0.25, "clear of the board and the header's counters")
	_tap_rect(scene, cog)
	_check(scene.settings_open, "and a tap on it opens the settings over the level")
	scene.close_settings()
	scene.screen = "worlds"

## The short sounds: the right clip for each thing the player does, silence while the player
## has the effects switched off, and nothing taken off the pool of players when muted.
func _check_sfx(scene: Control) -> void:
	var wanted := {"select": "click1.ogg", "swipe": "rollover6.ogg", "press": "mouseclick1.ogg", "toggle": "switch33.ogg", "error": "back_001.ogg"}
	for key in wanted.keys():
		_check(scene.sfx_clips.has(key), "the %s sound is loaded" % key)
		scene.play_sfx(key)
		_check(_last_sfx(scene) == str(wanted[key]), "%s plays %s (%s)" % [key, wanted[key], _last_sfx(scene)])

	# the sound each screen makes
	scene.screen = "worlds"
	scene._show_world(0)
	_tap_world_card(scene, 0)
	_check(_last_sfx(scene) == "click1.ogg", "picking a world clicks (%s)" % _last_sfx(scene))
	scene.screen = "worlds"
	scene._show_world(0)
	scene._settle_world(1.0)
	_check(_last_sfx(scene) == "rollover6.ogg", "swiping to the next world rolls over (%s)" % _last_sfx(scene))
	scene.screen = "levels"
	scene._show_page(0)
	scene._set_level_page(1)
	_check(_last_sfx(scene) == "rollover6.ogg", "turning the pages of the street rolls over too (%s)" % _last_sfx(scene))
	scene.open_settings()
	_check(_last_sfx(scene) == "mouseclick1.ogg", "opening the settings clicks (%s)" % _last_sfx(scene))
	var rows: Dictionary = scene._settings_rows(scene.get_viewport_rect().size)
	scene._handle_settings_tap(rows["music_switch"].get_center(), scene.get_viewport_rect().size)
	_check(_last_sfx(scene) == "switch33.ogg", "a switch in the settings throws with a click (%s)" % _last_sfx(scene))
	scene.set_music_enabled(true)
	scene._handle_settings_tap(rows["done"].get_center(), scene.get_viewport_rect().size)
	_check(not scene.settings_open and _last_sfx(scene) == "click1.ogg", "DONE puts the settings away with a click (%s)" % _last_sfx(scene))
	scene.close_settings()
	scene.screen = "worlds"

	# switched off, no clip is taken off the pool at all
	var was_sfx: bool = scene.sfx_on
	scene.set_sfx_enabled(false)
	var voice: int = scene.sfx_next
	scene.play_sfx("press")
	_check(scene.sfx_next == voice, "with the effects off no clip is played")
	scene.set_sfx_enabled(was_sfx)

	# moving a car on the board swipes; a tap that moves nothing stays quiet
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	scene._start_level(0, false)
	_settle_animations(scene)
	var positions: Array = PuzzleRules.start_positions(scene.current_blocks)
	var mover := -1
	var way := 1
	for slot in range(scene.current_blocks.size()):
		for direction in [1, -1]:
			if PuzzleRules.free_run(scene.current_blocks, positions, slot, direction, scene.delivered) > 0:
				mover = slot
				way = direction
				break
		if mover >= 0:
			break
	if _check(mover >= 0, "the first level has a car that can move"):
		scene.play_sfx("select")
		scene.car_sfx_last = ""
		_drag_block(scene, mover, way)
		_check(scene.moves_used() == 1 and _last_sfx(scene) == "rollover6.ogg", "moving a car swipes (%s)" % _last_sfx(scene))
		_check(scene.car_sfx_last == "", "a pushed car makes no drive sound (%s)" % scene.car_sfx_last)
	scene.play_sfx("select")
	_tap_block(scene, 0)
	_check(_last_sfx(scene) == "click1.ogg", "a tap that moves no car makes no swipe (%s)" % _last_sfx(scene))

	# with the move budget spent, taking hold of a car answers with the out-of-moves sound
	scene._start_level(0, false)
	_settle_animations(scene)
	var limit: int = scene.move_limit()
	scene.move_history.resize(limit)
	_check(scene._moves_exhausted(), "the move budget is spent (%d of %d)" % [scene.moves_used(), limit])
	scene.play_sfx("select")
	var spent: int = scene.current_blocks.size() - 1
	var spent_board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var spent_centre := _block_center(scene.current_blocks[spent], PuzzleRules.anchor(scene.current_blocks[spent]), spent_board, _board_cell(scene))
	scene._pointer_down(spent_centre)
	_check(_last_sfx(scene) == "back_001.ogg", "trying to move with no moves left plays back_001 (%s)" % _last_sfx(scene))
	_check(scene.dragging_block < 0, "and the car does not come away with the finger")
	scene._pointer_up(spent_centre)
	scene.move_history.clear()

	# driving a taxi down its lane is a move too, and the taxi takes the car's drive sound with it
	scene.screen = "worlds"
	_tap_world_card(scene, 2)
	scene._start_level(0, false)
	_settle_animations(scene)
	var taxi := _first_taxi(scene)
	if _check(taxi >= 0, "the dual world has a taxi to drive"):
		var taxi_positions: Array = PuzzleRules.start_positions(scene.current_blocks)
		var taxi_way := 1
		if PuzzleRules.free_run(scene.current_blocks, taxi_positions, taxi, 1, scene.delivered) == 0:
			taxi_way = -1
		scene.play_sfx("select")
		scene.car_sfx_last = ""
		_swipe_taxi(scene, taxi, taxi_way)
		_check(_last_sfx(scene) == "rollover6.ogg", "driving a taxi swipes (%s)" % _last_sfx(scene))
		_check(scene.car_sfx_last == "drive", "and the taxi is driven off with the car's drive sound (%s)" % scene.car_sfx_last)
	scene.screen = "worlds"

	# the car's own two sounds: onto the level list, and away to a level, on to the next one or
	# out through the exit
	_check(scene.car_clips.has("start") and scene.car_clips.has("drive") and scene.car_clips.size() == 2, "the car has its two driving sounds")
	scene.screen = "worlds"
	scene._show_world(0)
	_tap_world_card(scene, 0)
	_check(scene.car_sfx_last == "start", "the car drives onto the level list it opens (%s)" % scene.car_sfx_last)
	scene._settle_street_car()
	scene.screen = "levels"
	scene.car_sfx_last = ""
	scene._set_level_page(1)
	_check(scene.car_sfx_last == "drive", "swiping to the next page drives the car on (%s)" % scene.car_sfx_last)
	# a page whose first level is still shut has no car on it, so there is nothing to hear
	var opened := int(scene.world_unlocked.get(str(scene.world()["id"]), 1))
	scene.playtest_unlock_all = false
	scene.world_unlocked[str(scene.world()["id"])] = 1
	scene._set_level_page(3)
	scene.car_sfx_last = ""
	scene._set_level_page(4)
	_check(scene.car_sfx_last == "", "but a page with no car on it is silent (%s)" % scene.car_sfx_last)
	scene.playtest_unlock_all = true
	scene.world_unlocked[str(scene.world()["id"])] = opened
	scene._show_page(0)
	scene._settle_street_car()
	scene._drive_to_level(scene.page_start())
	_check(scene.car_sfx_last == "drive", "picking a level sets the car driving (%s)" % scene.car_sfx_last)
	scene._settle_street_car()
	# no stop sound is wanted when the level opens and the car parks
	scene.car_sfx_last = ""
	scene._start_level(0, true)
	scene._finish_entry()
	_check(scene.car_sfx_last == "", "opening the level asks for no car sound, so the drive plays out (%s)" % scene.car_sfx_last)
	var goal := -1
	for index in range(scene.current_blocks.size()):
		if bool(scene.current_blocks[index].get("target", false)):
			goal = index
			break
	if _check(goal >= 0, "the level has a goal car to drive out"):
		scene.car_sfx_last = ""
		scene._start_exit(goal)
		_check(scene.car_sfx_last == "drive", "and pulls away with a drive when it reaches the finish (%s)" % scene.car_sfx_last)
		scene._settle_exit()
	# NEXT on the win card sends the next level's car in
	scene._start_level(0, false)
	scene.car_sfx_last = ""
	scene._win_primary()
	_check(scene.car_sfx_last == "drive", "NEXT drives the next level's car in (%s)" % scene.car_sfx_last)
	scene.screen = "levels"
	scene.set_sfx_enabled(false)
	scene.car_sfx_last = ""
	scene.play_car_sfx("drive")
	_check(scene.car_sfx_last == "", "with the effects off the car is silent too")
	scene.set_sfx_enabled(was_sfx)
	scene.screen = "worlds"

## The clip on the player that was used last.
func _last_sfx(scene: Control) -> String:
	if scene.sfx_players.is_empty():
		return ""
	var index: int = (scene.sfx_next - 1 + scene.sfx_players.size()) % scene.sfx_players.size()
	var player: AudioStreamPlayer = scene.sfx_players[index]
	if player.stream == null:
		return ""
	return str(player.stream.resource_path).get_file()

## The intro and the drive-off are animations; settle them so the board can be driven and
## the result can be checked without waiting on real time.
func _settle_animations(scene: Control) -> void:
	if scene.entering:
		scene._finish_entry()
	scene._settle_exit()
	scene._settle_street_car()

func _apply_move(scene: Control, move: Dictionary) -> void:
	if scene.entering:
		scene._finish_entry()
	var index := int(move["block_index"])
	var direction := int(move["sign"])
	if PuzzleRules.is_taxi(scene.current_blocks[index]):
		_swipe_taxi(scene, index, direction)
	else:
		_drag_block(scene, index, direction * int(move["distance"]))

## Grabs a taxi and swipes along its lane: it is driven that way, as far as it can go.
func _swipe_taxi(scene: Control, index: int, direction: int) -> void:
	var block: Dictionary = scene.current_blocks[index]
	var cell := _board_cell(scene)
	var swipe := Vector2(float(direction) * cell, 0.0) if bool(block["horizontal"]) else Vector2(0.0, float(direction) * cell)
	_swipe_block(scene, index, swipe)

## Grabs a car and drags it by `offset` before letting go.
func _swipe_block(scene: Control, index: int, offset: Vector2) -> void:
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var centre := _block_center(scene.current_blocks[index], PuzzleRules.anchor(scene.current_blocks[index]), board, cell)
	scene._pointer_down(centre)
	scene._pointer_move(centre + offset)
	scene._pointer_up(centre + offset)

func _board_cell(scene: Control) -> float:
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	return board.size.x / float(PuzzleRules.BOARD_SIZE)

## A plain tap on a car: down and up in the same place, which moves nothing.
func _tap_block(scene: Control, index: int) -> void:
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var centre := _block_center(scene.current_blocks[index], PuzzleRules.anchor(scene.current_blocks[index]), board, cell)
	scene._pointer_down(centre)
	scene._pointer_up(centre)

## A car standing on the square a delivered goal car left behind must still be grabbable.
func _check_delivered_square(scene: Control) -> void:
	scene.screen = "worlds"
	_tap_world_card(scene, 2)
	scene._start_level(0, false)
	_settle_animations(scene)
	var red := -1
	for index in range(scene.current_blocks.size()):
		if PuzzleRules.is_target(scene.current_blocks[index]) and bool(scene.current_blocks[index]["horizontal"]):
			red = index
			break
	if not _check(red >= 0, "the dual world has a horizontal goal car"):
		return
	var goal: Dictionary = scene.current_blocks[red]
	PuzzleRules.set_anchor(goal, PuzzleRules.BOARD_SIZE - int(goal["length"]))
	scene._refresh_delivered()
	if not _check(scene.delivered.has(red), "the goal car is delivered in its bay"):
		return
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell_size := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var parked := false
	for offset in range(int(goal["length"])):
		var cell: Vector2i = PuzzleRules.cell_of(goal, PuzzleRules.anchor(goal), offset)
		var expected := -1
		for index in range(scene.current_blocks.size()):
			if index == red:
				continue
			var car: Dictionary = scene.current_blocks[index]
			for step in range(int(car["length"])):
				if PuzzleRules.cell_of(car, PuzzleRules.anchor(car), step) == cell:
					expected = index
					break
			if expected >= 0:
				break
		parked = parked or expected >= 0
		var centre := Vector2(board.position.x + (cell.x + 0.5) * cell_size, board.position.y + (cell.y + 0.5) * cell_size)
		_check(scene._block_at_position(centre, board) == expected, "the emptied bay answers taps with the car parked on it")
	_check(parked, "the bay has a car parked on the square the goal car left")
	scene.screen = "worlds"

## A level opens with its goal car driving in from the mouth of its lane; the rest of the
## traffic is already parked, so nothing else has to arrive.
func _check_level_intro(scene: Control) -> void:
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	var slot: Vector2 = scene.level_card_rect(0).get_center()
	scene._pointer_down(slot)
	scene._pointer_up(slot)
	scene._settle_street_car()
	if not _check(scene.entering and scene.entry_progress < 1.0, "opening a level drives the goal car in"):
		return
	var target := -1
	for index in range(scene.current_blocks.size()):
		if PuzzleRules.is_target(scene.current_blocks[index]):
			target = index
			break
	_check(scene.entry_moves.has(target), "the goal car is the one that drives in")
	_check(scene.entry_moves.size() == 1, "only the goal car drives in (%d car(s) moving)" % scene.entry_moves.size())
	var block: Dictionary = scene.current_blocks[target]
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var move: Dictionary = scene.entry_moves[target]
	var start := float(PuzzleRules.anchor(block)) + float(move["from"])
	var lead := start + float(int(block["length"]))
	var nose := board.position.x + lead * cell if bool(block["horizontal"]) else board.position.y + lead * cell
	_check(float(move["from"]) < -0.01, "the goal car starts back down its lane")
	_check(lead <= 0.01, "the goal car starts clear of the grid (its nose at %.2f cells)" % lead)
	_check(nose > 1.0, "the goal car is at the edge of the page when the level opens (%.0f px)" % nose)
	_drag_block(scene, target, 1)
	_check(scene.move_history.is_empty(), "nothing moves while the goal car is driving in")
	_settle_animations(scene)
	_check(not scene.entering, "the intro settles")
	scene.screen = "worlds"

## Undo restores the model straight away but eases the car back on screen.
func _check_undo_animation(scene: Control) -> void:
	scene.screen = "worlds"
	_tap_world_card(scene, 0)
	scene._start_level(0, false)
	var positions: Array = PuzzleRules.start_positions(scene.current_blocks)
	var index := -1
	var way := 1
	for slot in range(scene.current_blocks.size()):
		if PuzzleRules.is_taxi(scene.current_blocks[slot]):
			continue
		for direction in [1, -1]:
			if PuzzleRules.free_run(scene.current_blocks, positions, slot, direction, scene.delivered) > 0:
				index = slot
				way = direction
				break
		if index >= 0:
			break
	if not _check(index >= 0, "a car can move for the undo check"):
		return
	var home := int(positions[index])
	_drag_block(scene, index, way)
	if not _check(PuzzleRules.anchor(scene.current_blocks[index]) != home, "the drag moved the car away"):
		return
	scene._undo()
	_check(PuzzleRules.anchor(scene.current_blocks[index]) == home, "undo puts the car back in the model at once")
	_check(not scene.undo_slides.is_empty() and scene.undo_progress < 1.0, "undo eases the car back instead of snapping")
	_check(scene.undo_slides.has(index), "the car that moved is the one that slides back")

func _check_world_swiping(scene: Control, worlds: Array) -> void:
	scene.screen = "worlds"
	# every world's scenery is baked on demand, and each is the world's own look
	for index in range(worlds.size()):
		scene._show_world(index)
		var scene_texture: ImageTexture = scene._world_scene_texture(index, scene.get_viewport_rect().size)
		if not _check(scene_texture != null, "world %d has a scene of its own" % (index + 1)):
			return
	_check(scene.world_scenes.size() == worlds.size(), "each world's scene is baked once (%d)" % scene.world_scenes.size())
	var frame: Vector2 = scene.get_viewport_rect().size
	var runs: Array = scene._world_street_runs(scene.world_scene_size_for(frame))
	if not _check(runs.size() == 7, "the scenery is a grid of seven streets, three up and four across (%d)" % runs.size()):
		return
	var to_edges := true
	var columns := 0
	var rows := 0
	for index in range(runs.size()):
		var run: Rect2i = runs[index]
		if run.size.y > run.size.x:
			rows = maxi(rows, run.size.y)
		else:
			columns = maxi(columns, run.size.x)
	for index in range(runs.size()):
		var run: Rect2i = runs[index]
		if run.size.y > run.size.x:
			to_edges = to_edges and run.position.y == 0 and run.size.y >= rows
		else:
			to_edges = to_edges and run.position.x == 0 and run.size.x >= columns
	_check(to_edges, "every street runs from one edge of the scenery to the other")
	var entering: Vector2 = scene._world_street_point(frame, 1, 0.0)
	var halfway: Vector2 = scene._world_street_point(frame, 1, 0.5)
	var leaving: Vector2 = scene._world_street_point(frame, 1, 1.0)
	_check(entering.y < 0.0 and is_equal_approx(halfway.y, frame.y * 0.5) and leaving.y > frame.y, "a car comes in off the top edge, crosses the scene and leaves by the foot")
	_check(absf(halfway.x - frame.x * 0.5) < frame.x * 0.15, "the middle street runs down the middle of the screen (%.0f of %.0f)" % [halfway.x, frame.x])
	_check(scene._world_street_point(frame, 4, 0.0).x < 0.0, "a car on a cross street comes in off the left edge")
	_check(scene._world_street_rect(frame, 1).get_center().x != scene._world_street_rect(frame, 4).get_center().x, "a cross street is laid across the screen, not along it")
	_check(scene._world_street_heading(1, 1) == Vector2.DOWN and scene._world_street_heading(1, -1) == Vector2.UP, "cars on a street face the way they are going")
	# a car driving out of the scene fades as its body leaves, rather than blinking away
	var page := Rect2(Vector2.ZERO, frame)
	var car_box: Vector2 = scene._world_car_box("suv_white", true)
	var inside := Vector2(frame.x * 0.5, frame.y * 0.5)
	var halfway_out := Vector2(frame.x + car_box.x * 0.5, frame.y * 0.5)
	var gone := Vector2(frame.x + car_box.x * 2.0, frame.y * 0.5)
	_check(is_equal_approx(scene._world_car_alpha(page, inside, true, car_box), 1.0), "a car in the middle of the scene is drawn solid")
	var edge: float = scene._world_car_alpha(page, halfway_out, true, car_box)
	_check(edge > 0.1 and edge < 0.6, "a car half out of the edge is drawn half faded (%.2f)" % edge)
	_check(is_zero_approx(scene._world_car_alpha(page, gone, true, car_box)), "a car well past the edge is gone altogether")
	_check(scene._world_street_heading(4, 1) == Vector2.RIGHT and scene._world_street_heading(4, -1) == Vector2.LEFT, "and the same across the cross streets")
	# the traffic keeps out of its own way: run a few crossings and make sure no car is ever
	# left sitting inside another one. A graze at a junction is possible on a frame where two
	# cars arrive together, a car driving through another one is not
	var streak := 0
	var worst := 0
	for step in range(2000):
		scene._advance_world_traffic(0.002)
		streak = streak + 1 if _world_car_clashes(scene, frame) > 0 else 0
		worst = maxi(worst, streak)
	_check(worst <= 4, "no two cars ever stay in the same square of street (%d frames at worst)" % worst)
	scene._show_world(0)
	var viewport: Vector2 = scene.get_viewport_rect().size
	var middle := viewport.y * 0.5
	_check(scene.world_card_rect(0).has_point(viewport * 0.5) and scene.world_card_rect(1) == Rect2(), "only the world on show has a tap target")

	scene._pointer_down(Vector2(viewport.x * 0.8, middle))
	scene._pointer_move(Vector2(viewport.x * 0.2, middle))
	_check(scene.world_index == 0 and absf(scene.world_scroll - 0.6) < 0.02, "the pages ride along with the finger (%.2f)" % scene.world_scroll)
	scene._pointer_up(Vector2(viewport.x * 0.2, middle))
	_check(scene.world_index == 1, "swiping left turns to the next world (%d)" % (scene.world_index + 1))
	_check(scene.world_scroll > 0.5 and scene.world_scroll < 1.0, "the pages settle on the world just swiped to instead of snapping (%.2f)" % scene.world_scroll)

	scene._pointer_down(Vector2(viewport.x * 0.2, middle))
	scene._pointer_up(Vector2(viewport.x * 0.8, middle))
	_check(scene.world_index == 0 and scene.world_scroll > 0.0 and scene.world_scroll <= 1.0, "swiping right turns back and slides the pages home (%.2f)" % scene.world_scroll)

	scene._show_world(worlds.size() - 1)
	scene._pointer_down(Vector2(viewport.x * 0.8, middle))
	scene._pointer_up(Vector2(viewport.x * 0.2, middle))
	_check(scene.world_index == worlds.size() - 1, "swiping past the last world stays on it (%d)" % (scene.world_index + 1))

	scene._pointer_down(Vector2(viewport.x * 0.5, middle))
	scene._pointer_up(Vector2(viewport.x * 0.5 + 6.0, middle))
	_check(scene.world_index == worlds.size() - 1, "a short drag does not turn the page")

	# the dot leads the way the swipe is running, backwards for a world back
	scene.screen = "worlds"
	scene._show_world(1)
	scene._pointer_down(Vector2(viewport.x * 0.2, middle))
	scene._pointer_move(Vector2(viewport.x * 0.8, middle))
	var back: Array = scene._world_dot_bleed(viewport)
	scene._pointer_up(Vector2(viewport.x * 0.8, middle))
	_check(back.size() == 2 and back[1].x < back[0].x, "heading back bleeds the dot leftwards")

	scene._show_world(0)
	scene._pointer_down(Vector2(viewport.x * 0.8, middle))
	scene._pointer_move(Vector2(viewport.x * 0.2, middle))
	var ahead: Array = scene._world_dot_bleed(viewport)
	scene._pointer_up(Vector2(viewport.x * 0.2, middle))
	_check(ahead.size() == 2 and ahead[1].x > ahead[0].x, "heading on bleeds the dot rightwards")

	# the ends of the row give a sliver and no more, so a dead end says so early
	scene.screen = "worlds"
	scene._show_world(0)
	scene._pointer_down(Vector2(viewport.x * 0.1, middle))
	scene._pointer_move(Vector2(viewport.x * 0.9, middle))
	_check(scene.world_scroll < 0.0 and scene.world_scroll >= -0.08, "the first world gives only a sliver when pulled past (%.2f)" % scene.world_scroll)
	scene._pointer_up(Vector2(viewport.x * 0.9, middle))
	_check(scene.world_index == 0, "pulling past the first world stays on it")

	var last := float(worlds.size() - 1)
	scene._show_world(worlds.size() - 1)
	scene._pointer_down(Vector2(viewport.x * 0.9, middle))
	scene._pointer_move(Vector2(viewport.x * 0.1, middle))
	_check(scene.world_scroll > last and scene.world_scroll <= last + 0.08, "the last world gives only a sliver when pulled past (%.2f)" % scene.world_scroll)
	scene._pointer_up(Vector2(viewport.x * 0.1, middle))
	_check(scene.world_index == worlds.size() - 1, "pulling past the last world stays on it")

	# the world select keeps its plain swipes on the dots: the scrub belongs to the street
	scene.screen = "worlds"
	scene._show_world(0)
	var dots_baseline: float = scene._world_dots_baseline(viewport)
	var last_dot: Vector2 = scene._page_dot_position(viewport, float(worlds.size() - 1), worlds.size(), dots_baseline)
	scene._pointer_down(last_dot)
	_check(not scene.dots_scrub and scene.dots_grow_page < 0, "the world select's dots are no scrubber")
	scene._pointer_move(last_dot + Vector2(viewport.x * 0.4, 0.0))
	scene._pointer_up(last_dot + Vector2(viewport.x * 0.4, 0.0))
	scene._show_world(0)

## Drags across the screen: down at `from`, partway along on the way, then up at `to`, which
## is what turns a page.
func _swipe_scene(scene: Control, from: Vector2, to: Vector2) -> void:
	scene._pointer_down(from)
	scene._pointer_move(from.lerp(to, 0.5))
	scene._pointer_up(to)

func _tap_world_card(scene: Control, index: int, dismiss_tutorial := true) -> void:
	scene._show_world(index)
	var center: Vector2 = scene.world_card_rect(index).get_center()
	scene._pointer_down(center)
	scene._pointer_up(center)
	if dismiss_tutorial and scene.tutorial_open:
		scene.close_tutorial()

func _drag_block(scene: Control, block_index: int, signed_cells: int) -> void:
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var block: Dictionary = scene.current_blocks[block_index]
	var start := _block_center(block, PuzzleRules.anchor(block), board, cell)
	var offset := Vector2(float(signed_cells) * cell, 0.0) if bool(block["horizontal"]) else Vector2(0.0, float(signed_cells) * cell)
	scene._pointer_down(start)
	scene._pointer_move(start + offset)
	scene._pointer_up(start + offset)

func _block_center(block: Dictionary, anchor_value: int, board: Rect2, cell: float) -> Vector2:
	var block_length := int(block["length"])
	if bool(block["horizontal"]):
		return board.position + Vector2(anchor_value + block_length * 0.5, int(block["row"]) + 0.5) * cell
	return board.position + Vector2(int(block["col"]) + 0.5, anchor_value + block_length * 0.5) * cell

func _sprites_loaded(scene: Control) -> bool:
	for index in range(scene.current_blocks.size()):
		var block: Dictionary = scene.current_blocks[index]
		var key := str(scene.vehicle_key(index, block))
		if not (scene.vehicle_textures.get(key) is Texture2D):
			printerr("missing sprite: ", key)
			return false
	return true

func _first_taxi(scene: Control) -> int:
	var positions := PuzzleRules.start_positions(scene.current_blocks)
	for index in range(scene.current_blocks.size()):
		if not PuzzleRules.is_taxi(scene.current_blocks[index]):
			continue
		if PuzzleRules.free_run(scene.current_blocks, positions, index, 1, scene.delivered) > 0:
			return index
		if PuzzleRules.free_run(scene.current_blocks, positions, index, -1, scene.delivered) > 0:
			return index
	return -1

func _anchors(blocks: Array) -> Array:
	var out: Array = []
	for block in blocks:
		out.append(PuzzleRules.anchor(block))
	return out

func _changed_indices(before: Array, after: Array) -> Array:
	var out: Array = []
	for index in range(before.size()):
		if int(before[index]) != int(after[index]):
			out.append(index)
	return out

## How many pairs of cars on crossing streets are standing in the same square of street.
func _world_car_clashes(scene: Control, viewport: Vector2) -> int:
	var clashes := 0
	for index in range(scene.WORLD_TRAFFIC.size()):
		var cars: Array = scene.WORLD_TRAFFIC[index]
		var runs: Array = scene.world_car_runs[index]
		for a in range(cars.size()):
			for b in range(a + 1, cars.size()):
				var first: Dictionary = cars[a]
				var second: Dictionary = cars[b]
				var first_across: bool = int(first["street"]) >= scene.WORLD_STREETS_ACROSS
				var second_across: bool = int(second["street"]) >= scene.WORLD_STREETS_ACROSS
				if first_across == second_across:
					continue
				var here: Vector2 = scene._world_car_point(viewport, int(first["street"]), float(runs[a]))
				var there: Vector2 = scene._world_car_point(viewport, int(second["street"]), float(runs[b]))
				if not _on_screen(here, viewport) or not _on_screen(there, viewport):
					continue
				var box: Vector2 = scene._world_car_box(str(first["sprite"]), first_across) + scene._world_car_box(str(second["sprite"]), second_across)
				if absf(here.x - there.x) < box.x and absf(here.y - there.y) < box.y:
					clashes += 1
	return clashes

func _on_screen(at: Vector2, viewport: Vector2) -> bool:
	return at.x >= 0.0 and at.y >= 0.0 and at.x <= viewport.x and at.y <= viewport.y

func _check(condition: bool, label: String) -> bool:
	if condition:
		return true
	failures += 1
	printerr("FAIL: " + label)
	return false

func _remove_test_progress() -> void:
	for path in [TEST_PROGRESS_PATH, TEST_CUSTOM_PATH, TEST_TUTORIAL_OFF_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

## The level creator: the CREATE pill on the world map, the rulesets that dress the board and
## the music in their own world, building a puzzle with the palette and the board, the solver
## check that keeps only solvable drafts, and saving, listing, loading, playing and reloading
## custom levels.
func _check_creator(scene: Control, worlds: Array) -> void:
	scene.screen = "worlds"
	scene._show_world(0)
	var viewport: Vector2 = scene.get_viewport_rect().size
	var pill: Rect2 = scene.creator_button_rect(viewport)
	_check(Rect2(Vector2.ZERO, viewport).encloses(pill), "the world map has room for the creator button")

	# the creator is earned: with the playtest switch off and no world finished there is no
	# button, tapping where it will sit goes to the world, and a half-finished world is not
	# enough - it takes the world's last level to clear it
	var was_playtest: bool = scene.playtest_unlock_all
	var was_cleared: Dictionary = scene.cleared_levels.duplicate()
	scene.playtest_unlock_all = false
	scene.cleared_levels.clear()
	_check(not scene.creator_available(), "the creator stays shut until a world has been cleared")
	_check(not scene.world_cleared(0) and not scene.world_cleared(1) and not scene.world_cleared(2), "no world counts as cleared yet")
	_tap_rect(scene, pill)
	_check(scene.screen == "levels", "and a tap where CREATE would be opens the world instead (%s)" % scene.screen)
	scene.screen = "worlds"
	scene._show_world(0)
	scene.cleared_levels["downtown/0"] = true
	_check(not scene.creator_available() and not scene.world_cleared(0), "clearing a level short of the last does not finish a world")
	scene.cleared_levels["downtown/%d" % (worlds[0]["levels"].size() - 1)] = true
	_check(scene.creator_available() and scene.world_cleared(0), "clearing the last level finishes the world and opens the creator")
	_check(not scene.world_cleared(1) and not scene.world_cleared(2), "and TOWN and CITY are not finished yet")
	_check(scene._creator_ruleset_open(0) and not scene._creator_ruleset_open(1) and not scene._creator_ruleset_open(2), "the CREATE pill belongs to the finished world's page alone")
	# the next world's page, unfinished, shows no pill and answers no tap at that spot
	scene._show_world(1)
	_tap_rect(scene, pill)
	_check(scene.screen != "creator", "an unfinished world's page has no CREATE pill to tap (%s)" % scene.screen)
	scene.screen = "worlds"
	scene._show_world(0)

	_tap_rect(scene, pill)
	if not _check(scene.screen == "creator", "CREATE opens the level creator once a world is cleared"):
		return
	_check(scene.creator_ruleset == 0 and scene.rule() == "classic", "the creator opens under the world on show (%s)" % scene.rule())
	_check(scene._city_theme() == "village", "a village ruleset dresses the creator in the village (%s)" % scene._city_theme())
	_check(scene.music_track == 0, "and keeps the village's music (%d)" % scene.music_track)
	var red := _creator_goal(scene, true)
	var blue := _creator_goal(scene, false)
	if _check(red >= 0 and blue < 0, "a classic draft carries the red Civic alone"):
		_check(int(scene.current_blocks[red]["row"]) == PuzzleRules.EXIT_ROW and int(scene.current_blocks[red]["col"]) == 0, "the red Civic starts on the exit row")

	# the creator is a carousel of the worlds it may build for. With only VILLAGE finished its
	# page is the only one there is: a swipe toward TOWN drags it a sliver - the same sliver the
	# world map gives at the ends of its row - and springs back without changing the ruleset
	_check(not scene._creator_ruleset_open(1) and not scene._creator_ruleset_open(2), "the TOWN and CITY pages stay shut until their worlds are finished")
	# the screen's furniture: the board under the header, the status line and the strip of
	# pieces under it, the actions under the strip and the page dots at the very foot, and no
	# world is named anywhere
	var rects: Dictionary = scene._creator_rects(viewport)
	_check(rects.has("strip") and not rects.has("world") and not rects.has("rule0"), "the creator carries a strip of pieces, not ruleset buttons or a world band")
	var strip: Rect2 = rects["strip"]
	var board_rect: Rect2 = rects["board"]
	var dots: Rect2 = rects["dots"]
	for key in ["play", "save", "saved"]:
		_check((rects[key] as Rect2).position.y >= strip.end.y and (rects[key] as Rect2).position.y >= (rects["status"] as Rect2).end.y, "%s sits under the tray and the status line" % str(key).to_upper())
		_check((rects[key] as Rect2).end.y <= dots.position.y, "%s sits just above the page dots" % str(key).to_upper())
	_check((rects["back"] as Rect2).end.y <= board_rect.position.y, "the header stands over the board (%s in %s)" % [str(rects["back"]), str(board_rect)])
	_check(not rects.has("rotate") and not rects.has("delete") and not rects.has("clear"), "the creator carries no ROTATE, DELETE or CLEAR buttons")
	_check(strip.position.y >= board_rect.end.y, "the strip of pieces sits under the board")
	_check(is_equal_approx(strip.position.x, board_rect.position.x) and is_equal_approx(strip.size.x, board_rect.size.x), "the strip is confined to the length of the board (%s in %s)" % [str(strip), str(board_rect)])
	_check(dots.position.y >= strip.end.y and dots.end.y <= viewport.y, "the page dots sit at the foot of the screen")
	# each page of the carousel owns its own strip of the screen: the town's footway is cut to
	# the page in the creator, so it cannot spill over the page beside it while they slide
	var footway_cell: float = board_rect.size.x / float(PuzzleRules.BOARD_SIZE)
	var loose_footway: Rect2 = scene._footway_rect(viewport, board_rect, footway_cell, false)
	var page_footway: Rect2 = scene._footway_rect(viewport, board_rect, footway_cell, true)
	_check(loose_footway.position.x < 0.0, "the town's footway reaches a cell past the board on the play screen (%s)" % str(loose_footway))
	_check(Rect2(Vector2.ZERO, viewport).encloses(page_footway) and page_footway.size.x > 0.0, "and is cut to the page in the creator, so it cannot spill onto the page beside it (%s)" % str(page_footway))
	_check(is_zero_approx(scene._creator_strip_reach(viewport)), "every piece fits in the tray without scrolling (%.0f px spare)" % scene._creator_strip_reach(viewport))
	var narrow := Vector2(viewport.x * 0.6, viewport.y)
	_check(scene._creator_strip_reach(narrow) > 0.0, "a narrower screen scrolls the strip instead (%.0f px over)" % scene._creator_strip_reach(narrow))
	var tray: Rect2 = scene._creator_rects(viewport)["strip"]
	for key in scene._creator_palette_keys():
		_check(tray.encloses(rects[key]), "%s fits inside the tray (%s in %s)" % [str(key), str(rects[key]), str(tray)])
	var swipe_from := (rects["status"] as Rect2).get_center() + Vector2(viewport.x * 0.2, 0.0)
	var swipe_to := (rects["status"] as Rect2).get_center() - Vector2(viewport.x * 0.2, 0.0)
	scene._pointer_down(swipe_from)
	scene._pointer_move(swipe_to)
	_check(scene.creator_scroll > 0.0 and scene.creator_scroll <= scene.WORLD_OVERSHOOT + 0.001, "a swipe toward an unfinished world only gives a sliver (%.3f)" % scene.creator_scroll)
	_check(is_zero_approx(scene._creator_dot_scroll()), "while the page dots stay put rather than lapping over the next dot")
	scene._pointer_up(swipe_to)
	_check(scene.creator_ruleset == 0 and scene.rule() == "classic", "and springs back to the village page (%s)" % scene.rule())
	_check(scene._city_theme() == "village" and scene.music_track == 0, "with the finished world's look and music kept")
	_check(scene._creator_palette_keys() == ["len2_h", "len2_v", "len3_h", "len3_v", "len4_h", "len4_v"], "a village strip offers both ways round of the three lengths, and no taxi (%s)" % str(scene._creator_palette_keys()))
	# finishing TOWN gives the carousel a second page: a swipe left turns to it, and its rules,
	# look, music and palette all come with it
	scene.cleared_levels["taxi/%d" % (worlds[1]["levels"].size() - 1)] = true
	_check(scene.world_cleared(1) and scene._creator_ruleset_open(1) and not scene._creator_ruleset_open(2), "finishing TOWN opens its page and leaves CITY shut")
	scene._pointer_down(swipe_from)
	scene._pointer_move(swipe_to)
	_check(scene.creator_scroll > 0.05 and scene.creator_scroll < 0.95, "the pages ride along with the finger (%.2f)" % scene.creator_scroll)
	_check(is_equal_approx(scene._creator_dot_scroll(), scene.creator_scroll), "and the dot travels between the two open pages with it (%.2f)" % scene._creator_dot_scroll())
	scene._pointer_up(swipe_to)
	_check(scene.creator_ruleset == 1 and scene.rule() == "taxi", "swiping left turns to the finished world's ruleset (%s)" % scene.rule())
	_check(scene._city_theme() == "lowrise" and scene.music_track == 1, "with that world's look and music (theme %s, track %d)" % [scene._city_theme(), scene.music_track])
	_check(scene._creator_palette_keys().has("taxi_h") and scene._creator_palette_keys().has("taxi_v"), "and the taxi's cards on its strip")
	_check(scene.creator_scroll > 0.05 and scene.creator_scroll < 1.0, "settling onto the page swiped to instead of snapping (%.2f)" % scene.creator_scroll)
	# CITY is still unfinished, so a swipe toward it only gives the same sliver
	scene._pointer_down(swipe_from)
	scene._pointer_move(swipe_to)
	_check(scene.creator_scroll > 1.0 and scene.creator_scroll <= 1.0 + scene.WORLD_OVERSHOOT + 0.001, "a swipe toward the unfinished CITY only gives a sliver (%.3f)" % scene.creator_scroll)
	_check(is_equal_approx(scene._creator_dot_scroll(), 1.0), "and the dots keep to the town's page, with no bleed toward CITY's dot (%.3f)" % scene._creator_dot_scroll())
	scene._pointer_up(swipe_to)
	_check(scene.creator_ruleset == 1 and scene.rule() == "taxi", "and springs back to the town page (%s)" % scene.rule())
	# swiping back the other way turns to the village page again
	scene._pointer_down(swipe_to)
	scene._pointer_move(swipe_from)
	scene._pointer_up(swipe_from)
	_check(scene.creator_ruleset == 0 and scene.rule() == "classic", "swiping right turns back to the village page (%s)" % scene.rule())
	_tap_rect(scene, rects["back"])
	scene._show_world(2)
	_check(scene.screen == "worlds" and not scene.world_is_unlocked(2), "CITY is still locked on the map")
	_check(not scene._creator_ruleset_open(2), "and its page carries no CREATE pill while it is unfinished")
	_tap_rect(scene, pill)
	_check(scene.screen != "creator", "so a tap where the pill would sit opens no creator (%s)" % scene.screen)
	scene.screen = "worlds"
	# TOWN has been finished, so its page carries a pill and opens the creator under its ruleset
	scene._show_world(1)
	_tap_rect(scene, pill)
	_check(scene.screen == "creator" and scene.creator_ruleset == 1, "CREATE on the finished world's page opens its creator (%d)" % scene.creator_ruleset)
	_check(scene._city_theme() == "lowrise" and scene.music_track == 1, "with that world's look and music (theme %s, track %d)" % [scene._city_theme(), scene.music_track])
	# a swipe toward the still-unfinished CITY only gives the sliver here too
	scene._pointer_down(swipe_from)
	scene._pointer_move(swipe_to)
	_check(scene.creator_scroll > 1.0 and scene.creator_scroll <= 1.0 + scene.WORLD_OVERSHOOT + 0.001, "a swipe toward CITY gives only the sliver here too (%.3f)" % scene.creator_scroll)
	scene._pointer_up(swipe_to)
	_check(scene.creator_ruleset == 1 and scene.rule() == "taxi", "and leaves the town page in use (%s)" % scene.rule())
	# open the rest of the game up again for the checks that follow
	scene.playtest_unlock_all = was_playtest
	scene.cleared_levels = was_cleared
	_creator_swipe(scene, -1)
	_check(scene.creator_ruleset == 0 and scene.rule() == "classic", "and the unlocked pages are all on offer again (%s)" % scene.rule())

	# the carousel changes the rules, the look and the music together
	_creator_swipe(scene, 1)
	_check(scene.creator_ruleset == 1 and scene.rule() == "taxi", "swiping to the TOWN page puts the taxi rules in hand (%s)" % scene.rule())
	_check(scene._city_theme() == "lowrise" and scene.music_track == 1, "and brings the town's look and music (theme %s, track %d)" % [scene._city_theme(), scene.music_track])
	_check(scene._creator_palette_keys().has("taxi_h") and scene._creator_palette_keys().has("taxi_v"), "the taxi's cards are on the strip in a taxi world")
	_creator_swipe(scene, 1)
	_check(scene.creator_ruleset == 2 and scene.rule() == "dual", "swiping on to the CITY page puts the two-exit rules in hand (%s)" % scene.rule())
	_check(scene._city_theme() == "city" and scene.music_track == 2, "and brings the city's look and music (theme %s, track %d)" % [scene._city_theme(), scene.music_track])
	red = _creator_goal(scene, true)
	blue = _creator_goal(scene, false)
	if _check(red >= 0 and blue >= 0, "a dual draft carries both goal cars"):
		_check(int(scene.current_blocks[blue]["col"]) == PuzzleRules.BOTTOM_EXIT_COL and not bool(scene.current_blocks[blue]["horizontal"]), "the blue Civic stands vertical in the bottom exit column")
	_creator_swipe(scene, -1)
	_creator_swipe(scene, -1)
	_check(scene.creator_ruleset == 0 and scene.rule() == "classic" and scene.music_track == 0, "swiping back to the VILLAGE page restores its ruleset, look and music")
	_check(_creator_goal(scene, false) < 0, "and the blue Civic is taken off the board again")

	# the strip of pieces: a tap picks a model as the brush, a sideways drag scrolls the strip
	# without picking one up, and a model pulled out of the strip rides under the finger
	rects = scene._creator_rects(viewport)
	var board: Rect2 = rects["board"]
	var cell_size := board.size.x / float(PuzzleRules.BOARD_SIZE)
	_creator_pick(scene, "len2_h")
	_check(scene.creator_length == 2 and scene.creator_horizontal and not scene.creator_taxi, "tapping a piece card selects that model as the brush (%d, %s, %s)" % [scene.creator_length, str(scene.creator_horizontal), str(scene.creator_taxi)])
	_creator_pick(scene, "len3_v")
	_check(scene.creator_length == 3 and not scene.creator_horizontal and not scene.creator_taxi, "and another card takes the brush over (%d, %s)" % [scene.creator_length, str(scene.creator_horizontal)])
	# the buses' sprites are all but white - only the band along the bottom takes the colour -
	# so the two bus lengths are given the two bus colours that differ most: the magenta bus'
	# near-black band against the white bus' pale one
	var three_bus: String = scene._creator_model_color(scene._creator_model_for("len3_h"))
	var four_bus: String = scene._creator_model_color(scene._creator_model_for("len4_h"))
	_check(three_bus == "magenta" and four_bus == "white", "the three- and four-square buses take the two bus colours that differ most (%s, %s)" % [three_bus, four_bus])
	_check(scene._vehicle_key_for(scene._creator_model_for("len3_h"), three_bus) == "bus_magenta_h" and scene._vehicle_key_for(scene._creator_model_for("len4_h"), four_bus) == "bus_white_h", "which are sprites of their own (%s, %s)" % [scene._vehicle_key_for(scene._creator_model_for("len3_h"), three_bus), scene._vehicle_key_for(scene._creator_model_for("len4_h"), four_bus)])
	_check(scene._creator_model_color(scene._creator_model_for("len3_v")) == three_bus and scene._creator_model_color(scene._creator_model_for("len4_v")) == four_bus, "the same either way round")
	_check(scene._creator_model_color(scene._creator_model_for("len2_h")) == "green" and scene._creator_model_color(scene._creator_model_for("taxi_h")) == "yellow", "the two-square cars stay green SUVs and the taxi stays yellow (%s, %s)" % [scene._creator_model_color(scene._creator_model_for("len2_h")), scene._creator_model_color(scene._creator_model_for("taxi_h"))])
	scene.creator_strip_scroll = 0.0
	scene._stop_creator_strip_settle()
	var first_card: Rect2 = scene._creator_rects(viewport)["len2_h"]
	scene._pointer_down(first_card.get_center())
	scene._pointer_move(first_card.get_center() + Vector2(-viewport.x * 0.2, 0.0))
	_check(scene.creator_strip_scroll > 0.0 and scene.creator_strip_scroll <= viewport.x * scene.WORLD_OVERSHOOT + 0.001 and not scene.creator_carrying, "dragging the full tray sideways only gives a sliver and picks nothing up (%.1f px)" % scene.creator_strip_scroll)
	scene._pointer_up(first_card.get_center() + Vector2(-viewport.x * 0.2, 0.0))
	scene.creator_strip_scroll = 0.0
	scene._stop_creator_strip_settle()

	# a car laid across the board, then taken off it again by dragging it off the board
	var before: int = scene.current_blocks.size()
	_creator_hold(scene, "len2_h", 4, 0)
	_check(scene.creator_carrying and scene.creator_carry_cell == Vector2i(0, 4) and scene.creator_carry_anchor == 0, "a model pulled out of the strip is held over the square under the finger (%s, anchor %d)" % [str(scene.creator_carry_cell), scene.creator_carry_anchor])
	_check(scene.current_blocks.size() == before, "and is not set down while it is still held")
	_check(scene.creator_carry_span.is_equal_approx(Rect2(board.position + Vector2(0.0, 4.0) * cell_size, Vector2(2.0, 1.0) * cell_size)), "with the squares it would snap to highlighted (%s)" % str(scene.creator_carry_span))
	# the car in hand rides under the finger fluidly: part of a square's travel moves the car
	# by that much, while the squares it would snap to wait on the grid until it is let go
	var ghost_before: Vector2 = scene.creator_carry_ghost.position
	scene._pointer_move(_creator_board_point(scene, 4, 0) + Vector2(cell_size * 0.3, cell_size * 0.2))
	_check(scene.creator_carry_ghost.position.is_equal_approx(ghost_before + Vector2(cell_size * 0.3, cell_size * 0.2)), "the car in hand follows the finger unsnapped")
	_check(scene.creator_carry_ghost.position.distance_to(scene.creator_carry_span.position) > 1.0, "so it does not jump onto the square it would snap to (%s)" % str(scene.creator_carry_ghost.position))
	_check(scene.creator_carry_anchor == 0 and scene.creator_carry_span.is_equal_approx(Rect2(board.position + Vector2(0.0, 4.0) * cell_size, Vector2(2.0, 1.0) * cell_size)), "while the squares it would snap to stay put on the grid (%s)" % str(scene.creator_carry_span))
	scene._pointer_move(_creator_board_point(scene, 4, 0))
	scene._pointer_up(_creator_board_point(scene, 4, 0))
	if _check(scene.current_blocks.size() == before + 1, "letting go of the car sets it down"):
		var placed: Dictionary = scene.current_blocks[scene.current_blocks.size() - 1]
		_check(int(placed["length"]) == 2 and bool(placed["horizontal"]) and int(placed["row"]) == 4 and int(placed["col"]) == 0, "a horizontal two-square car lands where it was let go")
		_check(scene.creator_selected == scene.current_blocks.size() - 1, "the new car is the one picked once it is down")
		_check(str(placed.get("color", "")) == "green" and scene.block_colors[before] == "green", "in the colour the strip showed it in (%s, %s)" % [str(placed.get("color", "")), str(scene.block_colors[before])])
	# a car dragged off the board is taken off the draft
	_creator_hold_block(scene, before, 4, 0)
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(not scene.creator_carrying and scene.current_blocks.size() == before and scene.creator_selected < 0, "a car dragged off the board is taken off the draft (%d left)" % scene.current_blocks.size())
	_check(not scene.creator_message_bad and not scene.creator_message.is_empty(), "with a word in the status line to say so (%s)" % scene.creator_message)

	# a long car cannot be laid where the squares around the finger cannot hold it: the car
	# is refused there and nothing is set down
	_creator_drop(scene, "len4_h", 4, 0)
	_check(scene.current_blocks.size() == before + 1 and int(scene.current_blocks[before]["length"]) == 4, "the four-square card lays a four-square car")
	_check(str(scene.current_blocks[before].get("color", "")) == "white" and scene.block_colors[before] == "white" and scene._vehicle_key_for(scene.current_blocks[before], scene.block_colors[before]) == "bus_white_h", "and the long four-square van keeps the strip's white bus on the board (%s, %s)" % [str(scene.current_blocks[before].get("color", "")), str(scene.block_colors[before])])
	_creator_hold(scene, "len4_h", 4, 5)
	_check(scene.creator_carrying and scene.creator_carry_cell == Vector2i(5, 4) and scene.creator_carry_anchor < 0, "a square with no room around it refuses the car in hand (anchor %d)" % scene.creator_carry_anchor)
	scene.play_sfx("select")
	scene._pointer_up(_creator_board_point(scene, 4, 5))
	_check(scene.current_blocks.size() == before + 1 and scene.creator_message_bad, "and letting go there places nothing (%s)" % scene.creator_message)
	_check(_last_sfx(scene) == "back_001.ogg", "and the refusal sounds the error sound (%s)" % _last_sfx(scene))
	_creator_hold_block(scene, before, 4, 0)
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(scene.current_blocks.size() == before, "and the four-square car can be dragged off the board again")

	# a car already on the board is moved the same way: touching it lifts it off the board, it
	# rides under the finger unsnapped, and it snaps into the grid only when it is let go
	_creator_drop(scene, "len2_v", 4, 3)
	var dragged := _creator_last_block(scene)
	if _check(dragged >= 0 and not bool(scene.current_blocks[dragged]["horizontal"]), "a vertical two-square car is placed"):
		var anchor_before := PuzzleRules.anchor(scene.current_blocks[dragged])
		# taken hold of by its lower square, the squares the car would snap to follow that
		# square: moving the finger one square up takes them a square up with it, rather than
		# waiting for the middle of the car to catch up
		_creator_hold_block_at(scene, dragged, 5, 3, 4, 3)
		_check(scene.creator_carrying and scene.current_blocks.size() == before, "touching a placed car and dragging lifts it off the board (%d left)" % scene.current_blocks.size())
		_check(scene.creator_carry_grab == 1, "with the square the finger took hold of remembered (%d)" % scene.creator_carry_grab)
		_check(scene.creator_carry_anchor == anchor_before - 1, "and the squares it would snap to follow that square, not the middle of the car (%d)" % scene.creator_carry_anchor)
		_check(scene.creator_carry_span.is_equal_approx(Rect2(board.position + Vector2(3.0, 3.0) * cell_size, Vector2(1.0, 2.0) * cell_size)), "one square up from where it stood (%s)" % str(scene.creator_carry_span))
		var lifted_ghost: Vector2 = scene.creator_carry_ghost.position
		scene._pointer_move(_creator_board_point(scene, 4, 3) + Vector2(cell_size * 0.2, 0.0))
		_check(scene.creator_carry_ghost.position.is_equal_approx(lifted_ghost + Vector2(cell_size * 0.2, 0.0)), "the car in hand follows the finger unsnapped")
		_check(scene.creator_carry_anchor == anchor_before - 1, "while the squares it would snap to stay on the grid")
		scene._pointer_move(_creator_board_point(scene, 4, 3))
		scene._pointer_up(_creator_board_point(scene, 4, 3))
		dragged = scene.creator_selected
		_check(scene.current_blocks.size() == before + 1 and dragged >= 0 and PuzzleRules.anchor(scene.current_blocks[dragged]) == anchor_before - 1, "letting go snaps the car into its new squares (%d)" % PuzzleRules.anchor(scene.current_blocks[dragged]))
		_check(not bool(scene.current_blocks[dragged]["horizontal"]) and int(scene.current_blocks[dragged]["col"]) == 3, "keeping its way round and its column")
	_creator_hold_block(scene, dragged, 3, 3)
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(scene.current_blocks.size() == before, "and dragging it off the board takes it off again")
	# letting go of a car off the board puts it away without placing or refusing it
	_creator_hold(scene, "len2_v", 4, 3)
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(not scene.creator_carrying and scene.current_blocks.size() == before and not scene.creator_message_bad, "letting go off the board puts the car away (%s)" % scene.creator_message)

	# a placed car let go where it cannot go goes back where it came from, and one dragged off
	# the board is taken off the draft
	_creator_drop(scene, "len2_h", 4, 0)
	_creator_drop(scene, "len2_h", 4, 2)
	var neighbour := _creator_last_block(scene)
	_creator_hold_block(scene, neighbour, 4, 1)
	_check(scene.creator_carrying and scene.creator_carry_anchor < 0, "a placed car carried onto squares that are taken has no room (%d)" % scene.creator_carry_anchor)
	scene.play_sfx("select")
	scene._pointer_up(_creator_board_point(scene, 4, 1))
	_check(scene.current_blocks.size() == before + 2 and scene.creator_selected == neighbour and PuzzleRules.anchor(scene.current_blocks[neighbour]) == 2, "and letting go puts it back where it came from (%d)" % PuzzleRules.anchor(scene.current_blocks[neighbour]))
	_check(scene.creator_message_bad, "with a word in the status line (%s)" % scene.creator_message)
	_check(_last_sfx(scene) == "back_001.ogg", "and the refusal sounds the error sound (%s)" % _last_sfx(scene))
	_creator_hold_block(scene, neighbour, 4, 1)
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(not scene.creator_carrying and scene.current_blocks.size() == before + 1 and not scene.creator_message_bad, "and a placed car let go off the board is taken off the draft (%d left)" % scene.current_blocks.size())
	# a tap on a car that was already there only picks it
	_creator_tap_cell(scene, board, 4, 0)
	_check(scene.current_blocks.size() == before + 1 and scene.creator_selected == before, "a tap on a placed car picks it without moving it (%d)" % scene.creator_selected)
	_creator_hold_block(scene, before, 4, 0)
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(scene.current_blocks.size() == before, "and the last car can be dragged off the board too (%d left)" % scene.current_blocks.size())

	# the goal cars belong to the ruleset: they keep to their lane and are never taken off the
	# draft
	red = _creator_goal(scene, true)
	_creator_tap_cell(scene, board, PuzzleRules.EXIT_ROW, 0)
	_check(scene.creator_selected == red, "tapping a goal car selects it (%d)" % scene.creator_selected)
	_creator_hold_block(scene, red, 0, 4)
	scene.play_sfx("select")
	scene._pointer_up((rects["status"] as Rect2).get_center())
	_check(scene.current_blocks.size() == before and int(scene.current_blocks[red]["row"]) == PuzzleRules.EXIT_ROW and PuzzleRules.anchor(scene.current_blocks[red]) == 0 and scene.creator_message_bad, "a goal car dragged off the board is put back, not removed (%s)" % scene.creator_message)
	_check(_last_sfx(scene) == "back_001.ogg", "and that refusal sounds the error sound too (%s)" % _last_sfx(scene))
	# carried towards its exit, a goal car stays on its lane and stops one square short of it
	var red_length := int(scene.current_blocks[red]["length"])
	_creator_hold_block(scene, red, 0, PuzzleRules.BOARD_SIZE - 1)
	_check(scene.creator_carry_anchor == PuzzleRules.BOARD_SIZE - red_length - 1, "a goal car carried to its exit stops one square short of it (%d)" % scene.creator_carry_anchor)
	_check(scene.creator_carry_span.is_equal_approx(Rect2(board.position + Vector2(float(PuzzleRules.BOARD_SIZE - red_length - 1), float(PuzzleRules.EXIT_ROW)) * cell_size, Vector2(float(red_length), 1.0) * cell_size)), "with its squares highlighted on the exit row (%s)" % str(scene.creator_carry_span))
	scene._pointer_up(_creator_board_point(scene, 0, PuzzleRules.BOARD_SIZE - 1))
	red = scene.creator_selected
	_check(red >= 0 and int(scene.current_blocks[red]["row"]) == PuzzleRules.EXIT_ROW and PuzzleRules.anchor(scene.current_blocks[red]) == PuzzleRules.BOARD_SIZE - red_length - 1, "letting go puts it on the last squares before the exit (%d, row %d)" % [PuzzleRules.anchor(scene.current_blocks[red]), int(scene.current_blocks[red]["row"])])
	_check(not PuzzleRules.is_delivered(scene.current_blocks[red], PuzzleRules.anchor(scene.current_blocks[red])), "so it never starts already gone")
	# and it can be carried back to the start of its row the same way
	_creator_hold_block(scene, red, 0, 0)
	scene._pointer_up(_creator_board_point(scene, 0, 0))
	red = scene.creator_selected
	_check(scene.current_blocks.size() == 1 and PuzzleRules.anchor(scene.current_blocks[red]) == 0 and int(scene.current_blocks[red]["row"]) == PuzzleRules.EXIT_ROW, "a goal car can be carried back to the start of its row (%d, row %d)" % [PuzzleRules.anchor(scene.current_blocks[red]), int(scene.current_blocks[red]["row"])])

	# the name plate: the level's name stands on the header, and tapping it opens the name
	# field - which holds the keyboard's focus, so the on-screen keyboard comes up on a phone
	rects = scene._creator_rects(viewport)
	_check(scene._creator_name() == "CUSTOM 1", "a new draft carries the next custom name (%s)" % scene._creator_name())
	_tap_rect(scene, rects["name"])
	_check(scene.creator_renaming and scene.name_field != null and scene.name_field.visible, "tapping the name opens the name field")
	_check(scene.name_field.has_focus(), "and gives the keyboard the focus")
	var native_limit: int = 0 if OS.has_feature("mobile") else scene.CREATOR_NAME_LENGTH
	_check(scene.name_field.max_length == native_limit and scene.CREATOR_NAME_LENGTH == 10, "the field's own limit is ten characters on desktop and off on mobile (%d)" % scene.name_field.max_length)
	_check(scene.name_field.virtual_keyboard_enabled and scene.name_field.virtual_keyboard_show_on_focus, "and asks for the on-screen keyboard")
	_check(scene.name_field.text == "CUSTOM 1", "the field starts with the name the level has (%s)" % scene.name_field.text)
	# a name typed in is taken, in the upper case the pixel font draws
	scene.name_field.text = "my level"
	scene.name_field.text_submitted.emit(scene.name_field.text)
	_check(not scene.creator_renaming and not scene.name_field.visible, "submitting the name closes the name field")
	_check(scene._creator_name() == "MY LEVEL", "the typed name becomes the level's (%s)" % scene._creator_name())
	# an empty name is refused and the draft keeps the name it had
	_tap_rect(scene, rects["name"])
	scene.name_field.text = "   "
	scene._finish_creator_rename()
	_check(scene._creator_name() == "MY LEVEL" and scene.creator_message_bad, "an empty name is refused (%s)" % scene.creator_message)
	_check(not scene.creator_renaming and not scene.name_field.visible, "and the name field closes")
	# a name longer than ten characters is cut to ten
	_tap_rect(scene, rects["name"])
	scene.name_field.text = "ABCDEFGHIJK"
	scene._finish_creator_rename()
	_check(scene._creator_name() == "ABCDEFGHIJ" and scene._creator_name().length() == 10, "a name is cut to ten characters (%s)" % scene._creator_name())
	# typing past ten characters is cut as it is typed, even on a phone where the field has no
	# limit of its own - Android's hidden text box miscounts one that opens holding a name
	_tap_rect(scene, rects["name"])
	var saved_limit: int = scene.name_field.max_length
	scene.name_field.max_length = 0
	scene.name_field.text = "ABCDEFGHIJKLM"
	scene.name_field.caret_column = 13
	scene._on_creator_name_changed(scene.name_field.text)
	_check(scene.name_field.text == "ABCDEFGHIJ" and scene.name_field.caret_column == 10, "typing is cut to ten characters with the caret left at the end (%s, %d)" % [scene.name_field.text, scene.name_field.caret_column])
	scene.name_field.max_length = saved_limit
	scene._finish_creator_rename()
	_check(scene._creator_name() == "ABCDEFGHIJ", "and the cut name is the one the level gets (%s)" % scene._creator_name())
	# the field sits over the name plate, which is where the screen's resize puts it back when
	# the on-screen keyboard opens
	_tap_rect(scene, rects["name"])
	var plate_now: Rect2 = scene._creator_rects(viewport)["name"]
	_check(plate_now.has_point(scene.name_field.position + scene.name_field.size * 0.5), "the name field sits over the name plate (%s in %s)" % [scene.name_field.position, plate_now])
	scene._finish_creator_rename()
	# a tap off the name field takes the name as well and closes it
	_tap_rect(scene, rects["name"])
	scene.name_field.text = "tight fit"
	_creator_tap_cell(scene, board, 5, 5)
	_check(not scene.creator_renaming and scene._creator_name() == "TIGHT FIT", "a tap off the name field takes the name (%s)" % scene._creator_name())
	_check(scene.current_blocks.size() == 1, "and places no car while the name was being typed (%d)" % scene.current_blocks.size())

	# a tiny classic level: the red Civic and a vertical car beside its lane
	_creator_drop(scene, "len2_v", 1, 3)
	if not _check(scene.current_blocks.size() == 2, "the draft has the red Civic and one blocker"):
		return
	var check: Dictionary = scene.creator_check()
	_check(bool(check["valid"]) and bool(check["solvable"]) and int(check["par"]) == 2, "the solver finds the draft's two-move solution (%s, par %d)" % [str(check["solvable"]), int(check["par"])])
	var saved: Dictionary = scene.creator_save()
	_check(bool(saved["saved"]) and scene.custom_levels.size() == 1, "SAVE keeps a solvable draft (%s)" % str(saved))
	_check(str(scene.custom_levels[0]["name"]) == "TIGHT FIT" and int(scene.custom_levels[0]["par"]) == 2, "the saved level carries the renamed name at par 2 (%s, %d)" % [str(scene.custom_levels[0]["name"]), int(scene.custom_levels[0]["par"])])
	_check(FileAccess.file_exists(TEST_CUSTOM_PATH), "and it is written to the custom levels file")

	# a level with no way out is refused rather than saved: a wall of cars fills column 2,
	# which is the only way past the red Civic's lane
	_creator_drop(scene, "len2_v", 0, 2)
	_creator_drop(scene, "len2_v", 2, 2)
	_creator_drop(scene, "len2_v", 4, 2)
	check = scene.creator_check()
	_check(bool(check["valid"]) and not bool(check["solvable"]) and not bool(check["limited"]), "a drafted dead end is reported as unsolvable (%s)" % str(check))
	var refused: Dictionary = scene.creator_save()
	_check(not bool(refused["saved"]) and scene.custom_levels.size() == 1 and scene.creator_message_bad, "and SAVE refuses it (%s)" % scene.creator_message)
	_check(int(scene.custom_levels[0]["par"]) == 2, "leaving the level that was saved alone (%d)" % int(scene.custom_levels[0]["par"]))
	# taking the wall away again: each car tapped to pick it, then dragged off the board
	for row in [0, 2, 4]:
		_creator_tap_cell(scene, board, row, 2)
		var victim: int = scene.creator_selected
		_creator_hold_block(scene, victim, row, 2)
		scene._pointer_up((rects["status"] as Rect2).get_center())
	check = scene.creator_check()
	_check(scene.current_blocks.size() == 2 and bool(check["solvable"]), "taking the wall off makes it solvable again")

	# a taxi world wants a taxi, and the taxi piece supplies one
	_creator_swipe(scene, 1)
	check = scene.creator_check()
	_check(not bool(check["valid"]) and str(check["error"]).contains("taxi"), "a taxi world refuses a draft without a taxi (%s)" % str(check["error"]))
	_creator_drop(scene, "taxi_h", 0, 0)
	var taxi := _creator_last_block(scene)
	if _check(taxi >= 0 and PuzzleRules.is_taxi(scene.current_blocks[taxi]), "the taxi card sets a taxi down"):
		_check(int(scene.current_blocks[taxi]["length"]) == 2, "a taxi is always two squares long (%d)" % int(scene.current_blocks[taxi]["length"]))
	check = scene.creator_check()
	_check(bool(check["valid"]) and bool(check["solvable"]), "with a taxi in it the draft checks out under the town rules (%s, %s)" % [str(check["valid"]), str(check["solvable"])])
	saved = scene.creator_save()
	_check(bool(saved["saved"]) and scene.custom_levels.size() == 1, "saving the edited draft updates the same level (%d saved)" % scene.custom_levels.size())
	_check(int(scene.custom_levels[0]["ruleset"]) == 1 and int(scene.custom_levels[0]["par"]) == 2, "now under the town ruleset at par 2 (%d, %d)" % [int(scene.custom_levels[0]["ruleset"]), int(scene.custom_levels[0]["par"])])
	# renaming the draft renames the saved level it belongs to
	rects = scene._creator_rects(viewport)
	_tap_rect(scene, rects["name"])
	scene.name_field.text = "cab stand"
	scene._finish_creator_rename()
	_check(scene._creator_name() == "CAB STAND", "a saved level can be renamed in the editor (%s)" % scene._creator_name())
	saved = scene.creator_save()
	_check(bool(saved["saved"]) and str(scene.custom_levels[0]["name"]) == "CAB STAND", "and SAVE writes the new name (%s)" % str(scene.custom_levels[0].get("name", "")))

	# the saved level survives being read back from the file
	scene.custom_levels.clear()
	scene._load_custom_levels()
	_check(scene.custom_levels.size() == 1 and int(scene.custom_levels[0]["par"]) == 2, "the saved level is read back from its file (%d)" % scene.custom_levels.size())
	_check(str(scene.custom_levels[0]["name"]) == "CAB STAND", "with the name it was given (%s)" % str(scene.custom_levels[0]["name"]))
	var reloaded: Control = load("res://scenes/main.tscn").instantiate()
	reloaded.progress_path = TEST_PROGRESS_PATH
	reloaded.custom_levels_path = TEST_CUSTOM_PATH
	root.add_child(reloaded)
	_check(reloaded.custom_levels.size() == 1 and str(reloaded.custom_levels[0]["name"]) == "CAB STAND", "and loads with the game, name and all (%d)" % reloaded.custom_levels.size())
	root.remove_child(reloaded)
	reloaded.free()

	# the saved-levels card lists it, loads it into the editor and deletes it
	rects = scene._creator_rects(viewport)
	_tap_rect(scene, rects["saved"])
	_check(scene.creator_saved_open, "SAVED opens the saved-levels card")
	var layout: Dictionary = scene._creator_saved_rows(viewport)
	var rows: Array = layout["rows"]
	if _check(rows.size() > 0 and int((rows[0] as Dictionary)["index"]) == 0, "the card shows the saved level on its first row"):
		# a saved level whose world has not been finished can be neither loaded nor played
		var was_playtest_card: bool = scene.playtest_unlock_all
		var was_cleared_card: Dictionary = scene.cleared_levels.duplicate()
		scene.playtest_unlock_all = false
		scene.cleared_levels.clear()
		_tap_rect(scene, (rows[0] as Dictionary)["load"])
		_check(scene.creator_saved_open and scene.creator_saved_message.contains("TRAFFIC TOWN"), "a saved level in an unfinished world cannot be loaded (%s)" % scene.creator_saved_message)
		_tap_rect(scene, (rows[0] as Dictionary)["play"])
		_check(scene.screen == "creator" and scene.creator_saved_message.contains("TRAFFIC TOWN"), "nor played (%s)" % scene.creator_saved_message)
		scene.playtest_unlock_all = was_playtest_card
		scene.cleared_levels = was_cleared_card
		scene.creator_saved_message = ""
		# play it straight from the card
		var stars_before: Dictionary = scene.level_stars.duplicate()
		var unlocked_before: Dictionary = scene.world_unlocked.duplicate()
		var level: Dictionary = (scene.custom_levels[0] as Dictionary).duplicate(true)
		_tap_rect(scene, (rows[0] as Dictionary)["play"])
		if _check(scene.screen == "game" and scene.custom_play, "PLAY on a saved level opens it for a test run"):
			_check(scene.world_index == 1 and scene.rule() == "taxi", "the test run plays under its own ruleset (%d, %s)" % [scene.world_index, scene.rule()])
			_check(scene.current_blocks.size() == level["blocks"].size(), "with the saved blocks on the board")
			var solution: Array = PuzzleSolver.solve(level, "taxi")["solution"]
			for move in solution:
				_apply_move(scene, move)
			_settle_animations(scene)
			_check(scene.won, "playing the solution wins the custom level")
			_check(scene.win_primary_label() == "CREATE", "the win card leads back to the creator (%s)" % scene.win_primary_label())
			_check(scene.level_stars == stars_before and scene.world_unlocked == unlocked_before, "a test run banks no stars and unlocks nothing")
			scene._win_primary()
			_check(scene.screen == "creator" and not scene.custom_play, "CREATE goes back to the editor")
			_check(scene.current_blocks.size() == level["blocks"].size(), "with the draft still on the board")
	scene.creator_saved_open = true
	scene._creator_clamp_saved_page()
	layout = scene._creator_saved_rows(viewport)
	rows = layout["rows"]
	if _check(scene.custom_levels.size() == 1, "one saved level is left"):
		_tap_rect(scene, (rows[0] as Dictionary)["load"])
		_check(not scene.creator_saved_open and scene.creator_editing_id == int(scene.custom_levels[0]["id"]), "LOAD puts the saved level into the editor")
		_check(scene.current_blocks.size() == (scene.custom_levels[0]["blocks"] as Array).size(), "with its blocks on the board")
		scene.creator_saved_open = true
		scene._creator_clamp_saved_page()
		layout = scene._creator_saved_rows(viewport)
		rows = layout["rows"]
		_tap_rect(scene, (rows[0] as Dictionary)["delete"])
		_check(scene.custom_levels.is_empty(), "DEL removes the saved level")
		_check(scene.creator_editing_id < 0, "and lets go of the draft that belonged to it")
		_tap_rect(scene, layout["done"])
		_check(not scene.creator_saved_open, "DONE puts the saved-levels card away")

	# the back arrow returns to the world map, on the world whose ruleset was in use
	rects = scene._creator_rects(viewport)
	_tap_rect(scene, rects["back"])
	_check(scene.screen == "worlds" and scene.world_index == 1, "the back arrow returns to the world map (%s, world %d)" % [scene.screen, scene.world_index + 1])
	scene._show_world(0)
	_check(scene.music_track == 0, "and the map carries on with its own world's music (%d)" % scene.music_track)

	# a draft that has been saved is finished with once the creator is left: coming back in
	# starts a new level, so a second one can be saved beside the first
	scene.playtest_unlock_all = true
	scene.custom_levels.clear()
	scene.creator_blocks.clear()
	scene.creator_name = ""
	scene.creator_editing_id = -1
	scene.screen = "worlds"
	scene._show_world(0)
	_tap_rect(scene, pill)
	if _check(scene.screen == "creator" and scene.creator_ruleset == 0, "the creator opens again from the world map (%d)" % scene.creator_ruleset):
		# an unsaved draft is kept for the next visit
		_creator_drop(scene, "len2_v", 1, 3)
		var kept: int = scene.current_blocks.size()
		rects = scene._creator_rects(viewport)
		_tap_rect(scene, rects["back"])
		scene._show_world(0)
		_tap_rect(scene, pill)
		_check(scene.screen == "creator" and scene.current_blocks.size() == kept and scene.creator_editing_id < 0, "an unsaved draft is kept when the creator is opened again (%d blocks)" % scene.current_blocks.size())
		# saved, it is done with on the way out
		var first_save: Dictionary = scene.creator_save()
		_check(bool(first_save["saved"]) and scene.custom_levels.size() == 1 and scene.creator_editing_id >= 0, "the draft saves as a new level (%d saved)" % scene.custom_levels.size())
		rects = scene._creator_rects(viewport)
		_tap_rect(scene, rects["back"])
		scene._show_world(0)
		_tap_rect(scene, pill)
		_check(scene.screen == "creator" and scene.creator_editing_id < 0 and scene.creator_name.is_empty(), "coming back after saving starts a new level (editing %d, name %s)" % [scene.creator_editing_id, scene.creator_name])
		_check(scene.current_blocks.size() == 1 and _creator_goal(scene, true) >= 0, "on a clean board holding just the goal cars (%d)" % scene.current_blocks.size())
		_check(scene._creator_name() != str(scene.custom_levels[0]["name"]), "with a name of its own (%s)" % scene._creator_name())
		_creator_drop(scene, "len2_v", 1, 3)
		var second_save: Dictionary = scene.creator_save()
		_check(bool(second_save["saved"]) and scene.custom_levels.size() == 2, "a second level can be saved beside the first (%d saved)" % scene.custom_levels.size())
		_check(str(scene.custom_levels[0]["name"]) != str(scene.custom_levels[1]["name"]), "under names of their own (%s, %s)" % [str(scene.custom_levels[0]["name"]), str(scene.custom_levels[1]["name"])])
	scene.playtest_unlock_all = was_playtest

## The index of the goal car that lies across (`true`) or down (`false`) the board.
func _creator_goal(scene: Control, horizontal: bool) -> int:
	for index in range(scene.current_blocks.size()):
		var block: Dictionary = scene.current_blocks[index]
		if bool(block.get("target", false)) and bool(block["horizontal"]) == horizontal:
			return index
	return -1

## The index of the car last set down on the board, or -1.
func _creator_last_block(scene: Control) -> int:
	return scene.creator_selected if scene.creator_selected >= 0 and scene.creator_selected < scene.current_blocks.size() else -1

## A tap on a rect, through the scene's own pointer handling.
func _tap_rect(scene: Control, rect: Rect2) -> void:
	var centre := rect.get_center()
	scene._pointer_down(centre)
	scene._pointer_up(centre)

## A tap on one square of the creator's board.
func _creator_tap_cell(scene: Control, board: Rect2, row: int, col: int) -> void:
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var centre := board.position + Vector2(float(col) + 0.5, float(row) + 0.5) * cell
	scene._pointer_down(centre)
	scene._pointer_up(centre)

## Swipes the creator's ruleset pages one page over: `direction` 1 towards the later worlds (the
## finger goes left), -1 towards the earlier ones, from the status line under the board where
## nothing is draggable.
func _creator_swipe(scene: Control, direction: int) -> void:
	var viewport: Vector2 = scene.get_viewport_rect().size
	var middle: Vector2 = (scene._creator_rects(viewport)["status"] as Rect2).get_center()
	var from := middle + Vector2(float(direction) * viewport.x * 0.25, 0.0)
	var to := middle - Vector2(float(direction) * viewport.x * 0.25, 0.0)
	scene._pointer_down(from)
	scene._pointer_move(to)
	scene._pointer_up(to)

## The middle of a board square on the creator's screen.
func _creator_board_point(scene: Control, row: int, col: int) -> Vector2:
	var viewport: Vector2 = scene.get_viewport_rect().size
	var board: Rect2 = scene._creator_rects(viewport)["board"]
	var cell := board.size.x / float(PuzzleRules.BOARD_SIZE)
	return board.position + Vector2(float(col) + 0.5, float(row) + 0.5) * cell

## Returns the middle of the piece `key` on the creator's strip, with the strip scrolled back to
## its start: every piece fits in the tray, so nothing has to be scrolled into reach first.
func _creator_reveal_card(scene: Control, key: String) -> Vector2:
	var viewport: Vector2 = scene.get_viewport_rect().size
	scene._stop_creator_strip_settle()
	scene.creator_strip_scroll = 0.0
	return (scene._creator_rects(viewport)[key] as Rect2).get_center()

## Taps a piece card on the creator's strip, picking that model as the brush.
func _creator_pick(scene: Control, key: String) -> void:
	var card := _creator_reveal_card(scene, key)
	scene._pointer_down(card)
	scene._pointer_up(card)

## Pulls a piece model out of the strip and carries it over a board square, leaving the finger
## down: the car is in hand and not yet set down.
func _creator_hold(scene: Control, key: String, row: int, col: int) -> void:
	var from := _creator_reveal_card(scene, key)
	scene._pointer_down(from)
	scene._pointer_move(from + Vector2(0.0, -scene.CREATOR_STRIP_PULL - 6.0))
	scene._pointer_move(_creator_board_point(scene, row, col))

## Drags a piece model out of the strip and lets go of it over a board square.
func _creator_drop(scene: Control, key: String, row: int, col: int) -> void:
	_creator_hold(scene, key, row, col)
	scene._pointer_up(_creator_board_point(scene, row, col))

## Presses a car on the creator's board at its first square, carries it over a board square
## and leaves the finger down: the car is lifted off the board and in hand, not yet set down.
func _creator_hold_block(scene: Control, index: int, row: int, col: int) -> void:
	var block: Dictionary = scene.current_blocks[index]
	_creator_hold_block_at(scene, index, int(block["row"]), int(block["col"]), row, col)

## The same, taking hold of the car at the board square `grab_row`, `grab_col` - a square the
## car covers - and carrying it until the finger is over the square `row`, `col`.
func _creator_hold_block_at(scene: Control, _index: int, grab_row: int, grab_col: int, row: int, col: int) -> void:
	scene._pointer_down(_creator_board_point(scene, grab_row, grab_col))
	scene._pointer_move(_creator_board_point(scene, row, col))