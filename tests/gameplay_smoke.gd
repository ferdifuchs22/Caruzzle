extends SceneTree

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")

const TEST_PROGRESS_PATH := "user://smoke_test_progress.cfg"

var failures := 0

func _process(_delta: float) -> bool:
	root.size = Vector2i(720, 1280)
	_remove_test_progress()

	var scene: Control = load("res://scenes/main.tscn").instantiate()
	scene.progress_path = TEST_PROGRESS_PATH
	root.add_child(scene)

	var viewport: Vector2 = scene.get_viewport_rect().size
	_check(viewport.x > 0.0 and viewport.y > 0.0, "viewport has a usable size (%.0fx%.0f)" % [viewport.x, viewport.y])
	_check(scene.screen == "select", "game opens on the level selector")
	for key in ["civic_red_h", "civic_red_v", "suv_blue_h", "suv_blue_v", "bus_green_h", "bus_green_v"]:
		_check(scene.vehicle_textures.get(key) is Texture2D, "vehicle sprite %s loads" % key)

	var levels: Array = LevelData.get_levels()
	_check(scene.max_unlocked >= 9, "the first 10 levels start unlocked (max index %d)" % scene.max_unlocked)
	_check(scene.cleared_levels.is_empty(), "a fresh profile has no cleared levels")

	var stale := ConfigFile.new()
	stale.set_value("progress", "max_unlocked", 2)
	stale.save(TEST_PROGRESS_PATH)
	var reloaded: Control = load("res://scenes/main.tscn").instantiate()
	reloaded.progress_path = TEST_PROGRESS_PATH
	root.add_child(reloaded)
	_check(reloaded.max_unlocked >= 9, "an older save cannot lock a starting level (%d)" % reloaded.max_unlocked)
	root.remove_child(reloaded)
	reloaded.free()
	_remove_test_progress()

	scene.max_unlocked = mini(scene.max_unlocked, 9)
	if levels.size() > 10:
		_tap_level_card(scene, 10)
		_check(scene.screen == "select", "levels past the first 10 stay locked")

	_tap_level_card(scene, 0)
	if _check(scene.screen == "game", "level 1 opens for the undo check"):
		var undo_blocks: Array = scene.current_blocks
		var first_move: Dictionary = PuzzleSolver.solve(levels[0])["first_move"]
		var block_index := int(first_move["block_index"])
		var original_anchor := PuzzleRules.anchor(undo_blocks[block_index])
		_drag_solution(scene, [first_move])
		_check(scene.move_history.size() == 1, "a drag counts as one move")
		_check(PuzzleRules.anchor(undo_blocks[block_index]) == int(first_move["anchor"]), "the drag moves the block")
		scene._undo()
		_check(scene.move_history.is_empty(), "undo resets the move counter")
		_check(PuzzleRules.anchor(undo_blocks[block_index]) == original_anchor, "undo restores the block position")
		_check(not scene.won, "undo leaves the level unsolved")
	scene.screen = "select"

	_tap_level_card(scene, 0)
	if _check(scene.screen == "game", "level 1 opens for the move limit check"):
		var par := int(levels[0]["par"])
		var limit: int = scene.move_limit()
		_check(limit > par, "move limit leaves room beyond par (%d > %d)" % [limit, par])
		var wasted := 0
		while wasted < limit and _waste_move(scene):
			wasted += 1
		_check(scene.move_history.size() == limit, "wasting moves reaches the limit (%d / %d)" % [scene.move_history.size(), limit])
		_check(scene.moves_remaining() == 0, "no moves remain at the limit")
		_check(not scene.won, "the level is still unsolved at the limit")
		_check(not _waste_move(scene), "further drags are refused at the limit")
		scene._undo()
		_check(scene.moves_remaining() == 1, "undo restores one move")
		_check(_waste_move(scene), "dragging works again after an undo")
		_check(scene.moves_remaining() == 0, "the restored move is spent again")
	scene.screen = "select"

	for index in range(levels.size()):
		var label := "Level %02d (%s)" % [index + 1, str(levels[index]["name"])]
		var solution: Array = PuzzleSolver.solve(levels[index])["solution"]
		if not _check(not solution.is_empty(), "%s: has a solution to replay" % label):
			continue
		scene.max_unlocked = index
		_tap_level_card(scene, index)
		if not _check(scene.screen == "game" and scene.current_level == index, "%s: level card starts the level" % label):
			continue
		_drag_solution(scene, solution)
		_check(scene.won, "%s: dragging the solution wins the level" % label)
		_check(scene.move_history.size() == solution.size(), "%s: move counter matches the solution length (%d)" % [label, scene.move_history.size()])
		_check(scene.earned_stars == 3, "%s: a perfect solution earns 3 stars (%d)" % [label, scene.earned_stars])
		_check(int(scene.level_stars.get(index, 0)) == 3, "%s: 3 stars are recorded for the level" % label)
		_check(scene.max_unlocked >= mini(index + 1, levels.size() - 1), "%s: progress unlocks the next level" % label)
		scene.screen = "select"

	_check_star_thresholds(scene, levels)
	_check_win_counts_last_move(scene, levels)
	_check_stars_persist(scene, levels)

	_check(FileAccess.file_exists(TEST_PROGRESS_PATH), "completed levels are persisted")
	_check(scene.cleared_levels.size() == levels.size(), "every cleared level is recorded (%d)" % scene.cleared_levels.size())
	_check(FileAccess.file_exists(TEST_PROGRESS_PATH), "progress file exists after the run")
	_remove_test_progress()

	if failures == 0:
		print("PASS: gameplay smoke test completed for %d levels." % levels.size())
		quit(0)
	else:
		printerr("FAIL: %d check(s) failed." % failures)
		quit(1)
	return true

func _check_star_thresholds(scene: Control, levels: Array) -> void:
	var par := int(levels[0]["par"])
	var limit: int = scene.limit_for(0)
	_check(scene.par_of(0) == par, "par is exposed for each level (%d)" % scene.par_of(0))
	_check(scene.stars_goal_text(0) == "3 STARS AT %d MOVES OR FEWER" % par, "the star goal text names the required moves (%s)" % scene.stars_goal_text(0))
	_check(scene.stars_for(par, limit, par) == 3, "par moves earns 3 stars")
	_check(scene.stars_for(par, limit, par - 1) == 3, "beating par still earns 3 stars")
	_check(scene.stars_for(par, limit, par + 1) == 2, "one move over par earns 2 stars")
	_check(scene.stars_for(par, limit, limit - 1) == 2, "the last move before the limit earns 2 stars")
	_check(scene.stars_for(par, limit, limit) == 1, "using the full budget earns 1 star")

	scene.level_stars[0] = 3
	_check(scene._award_stars(0, limit) == 1, "a worse replay scores 1 star")
	_check(int(scene.level_stars[0]) == 3, "a worse replay does not lower the best score")
	scene.level_stars[0] = 1
	_check(scene._award_stars(0, par) == 3, "a perfect replay upgrades a 1-star score")
	_check(int(scene.level_stars[0]) == 3, "the best score is kept")

func _check_win_counts_last_move(scene: Control, levels: Array) -> void:
	var par := int(levels[13]["par"])
	var limit: int = scene.limit_for(13)
	_check(par == 7 and limit == 9, "level 14 keeps its 7-move par and 9-move limit (par %d, limit %d)" % [par, limit])
	_check(scene.stars_for(par, limit, limit) == 1, "level 14 at the 9-move limit scores 1 star")
	_check(scene.stars_for(par, limit, limit - 1) == 2, "level 14 one move under the limit scores 2 stars")

	for index in [0, 13]:
		var solution: Array = PuzzleSolver.solve(levels[index])["solution"]
		scene.max_unlocked = maxi(scene.max_unlocked, index)
		scene._start_level(index)
		for move_index in range(solution.size() - 1):
			_drag_block(scene, int(solution[move_index]["block_index"]), int(solution[move_index]["anchor"]))

		var last: Dictionary = solution[solution.size() - 1]
		var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
		var cell_size := board.size.x / float(PuzzleRules.BOARD_SIZE)
		var block: Dictionary = scene.current_blocks[int(last["block_index"])]
		var before: int = scene.move_history.size()
		scene._pointer_down(_block_center(block, PuzzleRules.anchor(block), board, cell_size))
		scene._pointer_move(_block_center(block, int(last["anchor"]), board, cell_size))

		var label := "Level %02d" % (index + 1)
		_check(scene.won, "%s: the win fires during the final drag" % label)
		_check(scene.move_history.size() == before, "%s: the counter only moves on release" % label)
		_check(scene.moves_used() == solution.size(), "%s: the in-flight winning move is counted for scoring (%d of %d)" % [label, scene.moves_used(), solution.size()])
		_check(int(scene.level_stars.get(index, 0)) == 3, "%s: the winning move is included in the star score" % label)
		scene._pointer_up(_block_center(block, int(last["anchor"]), board, cell_size))
		_check(scene.move_history.size() == solution.size(), "%s: releasing the pointer records the move once" % label)
		_check(scene.moves_used() == solution.size(), "%s: the released move is not double counted" % label)
	scene.screen = "select"

	var limit_solution: Array = PuzzleSolver.solve(levels[13])["solution"]
	scene.level_stars[13] = 0
	scene._start_level(13)
	for move_index in range(limit_solution.size() - 1):
		_drag_block(scene, int(limit_solution[move_index]["block_index"]), int(limit_solution[move_index]["anchor"]))
	while scene.move_history.size() < limit - 1:
		scene.move_history.append({"block_index": 0, "from": 0, "to": 0})
	var finish: Dictionary = limit_solution[limit_solution.size() - 1]
	var finish_board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var finish_cell := finish_board.size.x / float(PuzzleRules.BOARD_SIZE)
	var finish_block: Dictionary = scene.current_blocks[int(finish["block_index"])]
	scene._pointer_down(_block_center(finish_block, PuzzleRules.anchor(finish_block), finish_board, finish_cell))
	scene._pointer_move(_block_center(finish_block, int(finish["anchor"]), finish_board, finish_cell))
	_check(scene.won, "level 14 wins on the move that reaches the limit")
	_check(scene.moves_used() == limit, "level 14 finishing move counts as move %d" % scene.moves_used())
	_check(scene.earned_stars == 1, "level 14 finishing on the %d-move limit earns 1 star (got %d)" % [limit, scene.earned_stars])
	_check(int(scene.level_stars.get(13, 0)) == 1, "the 1-star result is recorded for level 14")
	scene._pointer_up(_block_center(finish_block, int(finish["anchor"]), finish_board, finish_cell))
	scene.screen = "select"

	scene._start_level(0)
	_drag_block(scene, int(PuzzleSolver.solve(levels[0])["first_move"]["block_index"]), int(PuzzleSolver.solve(levels[0])["first_move"]["anchor"]))
	_check(scene.move_history.size() == 1, "a completed drag records exactly one move")

	var net_zero: Array = scene.current_blocks.duplicate(true)
	var mover := 0
	for block_index in range(scene.current_blocks.size()):
		if not PuzzleRules.is_target(scene.current_blocks[block_index]):
			mover = block_index
			break
	var anchor := PuzzleRules.anchor(net_zero[mover])
	var step := 1 if PuzzleRules.can_move(net_zero, mover, anchor + 1) else -1
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell_size := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var block: Dictionary = net_zero[mover]
	var before: int = scene.move_history.size()
	scene._pointer_down(_block_center(block, anchor, board, cell_size))
	scene._pointer_move(_block_center(block, anchor + step, board, cell_size))
	_check(scene.move_history.size() == before, "the counter stays put while a drag is in progress")
	scene._pointer_move(_block_center(block, anchor, board, cell_size))
	_check(scene.move_history.size() == before, "dragging back does not change the counter")
	scene._pointer_up(_block_center(block, anchor, board, cell_size))
	_check(scene.move_history.size() == before, "a drag that returns to its start is not a move")
	scene.screen = "select"

func _check_stars_persist(scene: Control, levels: Array) -> void:
	scene.level_stars[0] = 2
	scene.level_stars[1] = 1
	scene._save_progress()
	var reloaded: Control = load("res://scenes/main.tscn").instantiate()
	reloaded.progress_path = TEST_PROGRESS_PATH
	root.add_child(reloaded)
	_check(int(reloaded.level_stars.get(0, 0)) == 2, "stars survive a reload")
	_check(int(reloaded.level_stars.get(1, 0)) == 1, "each level keeps its own stars")
	_check(int(reloaded.level_stars.get(2, 0)) == 3, "previous stars are retained")
	root.remove_child(reloaded)
	reloaded.free()

func _tap_level_card(scene: Control, index: int) -> void:
	var center: Vector2 = scene.level_card_rect(index).get_center()
	scene._pointer_down(center)
	scene._pointer_up(center)

func _drag_solution(scene: Control, solution: Array) -> void:
	for move in solution:
		_drag_block(scene, int(move["block_index"]), int(move["anchor"]))

func _drag_block(scene: Control, block_index: int, target_anchor: int) -> void:
	var board: Rect2 = scene._board_rect(scene.get_viewport_rect().size)
	var cell_size := board.size.x / float(PuzzleRules.BOARD_SIZE)
	var block: Dictionary = scene.current_blocks[block_index]
	var start := _block_center(block, PuzzleRules.anchor(block), board, cell_size)
	var target := _block_center(block, target_anchor, board, cell_size)
	scene._pointer_down(start)
	scene._pointer_move(target)
	scene._pointer_up(target)

func _waste_move(scene: Control) -> bool:
	var before: int = scene.move_history.size()
	for index in range(scene.current_blocks.size()):
		if PuzzleRules.is_target(scene.current_blocks[index]):
			continue
		var anchor := PuzzleRules.anchor(scene.current_blocks[index])
		for step in [1, -1]:
			var target: int = anchor + step
			if not PuzzleRules.can_move(scene.current_blocks, index, target):
				continue
			var probe: Array = scene.current_blocks.duplicate(true)
			PuzzleRules.set_anchor(probe[index], target)
			if PuzzleRules.is_solved(probe):
				continue
			_drag_block(scene, index, target)
			return scene.move_history.size() > before
	return false

func _block_center(block: Dictionary, anchor_value: int, board: Rect2, cell_size: float) -> Vector2:
	var block_length := int(block["length"])
	if bool(block["horizontal"]):
		return board.position + Vector2(anchor_value + block_length * 0.5, int(block["row"]) + 0.5) * cell_size
	return board.position + Vector2(int(block["col"]) + 0.5, anchor_value + block_length * 0.5) * cell_size

func _check(condition: bool, label: String) -> bool:
	if condition:
		return true
	failures += 1
	printerr("FAIL: " + label)
	return false

func _remove_test_progress() -> void:
	if FileAccess.file_exists(TEST_PROGRESS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PROGRESS_PATH))