extends SceneTree

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")

var failures := 0

func _initialize() -> void:
	var levels: Array = LevelData.get_levels()
	_check(not levels.is_empty(), "level list is not empty")

	for index in range(levels.size()):
		var level: Dictionary = levels[index]
		var label := "Level %02d (%s)" % [index + 1, str(level.get("name", "unnamed"))]
		var result: Dictionary = PuzzleSolver.solve(level)
		if not _check(bool(result["valid"]), "%s: layout is valid%s" % [label, _suffix(result)]):
			continue
		if not _check(bool(result["solvable"]), "%s: has a solution" % label):
			continue
		_check(int(level.get("par", -1)) == result["solution"].size(), "%s: stored par matches the verified solution (%s vs %d)" % [label, level.get("par", "missing"), result["solution"].size()])
		_replay_solution(label, level, result["solution"])

	_check_rejects(
		"overlapping blocks are rejected",
		{"blocks": [
			{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
			{"row": 2, "col": 1, "length": 2, "horizontal": true}
		]}
	)
	_check_rejects(
		"blocks longer than four cells are rejected",
		{"blocks": [
			{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
			{"row": 0, "col": 0, "length": 5, "horizontal": true}
		]}
	)
	_check_rejects(
		"blocks hanging off the board are rejected",
		{"blocks": [
			{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
			{"row": 5, "col": 0, "length": 3, "horizontal": false}
		]}
	)
	_check_rejects(
		"levels without a target block are rejected",
		{"blocks": [
			{"row": 2, "col": 0, "length": 2, "horizontal": true}
		]}
	)

	var deadlocked := PuzzleSolver.solve({
		"blocks": [
			{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
			{"row": 0, "col": 2, "length": 3, "horizontal": false},
			{"row": 3, "col": 2, "length": 3, "horizontal": false}
		]
	})
	_check(bool(deadlocked["valid"]) and not bool(deadlocked["solvable"]), "a genuinely deadlocked level is reported as unsolvable")

	if failures == 0:
		print("PASS: %d levels validated." % levels.size())
		quit(0)
	else:
		printerr("FAIL: %d check(s) failed." % failures)
		quit(1)

func _replay_solution(label: String, level: Dictionary, solution: Array) -> void:
	var blocks: Array = level["blocks"].duplicate(true)
	if not _check(not PuzzleRules.is_solved(blocks), "%s: does not start solved" % label):
		return

	for move_index in range(solution.size()):
		var move: Dictionary = solution[move_index]
		var block_index := int(move["block_index"])
		var anchor := int(move["anchor"])
		if not _check(PuzzleRules.can_move(blocks, block_index, anchor), "%s: solution move %d is legal" % [label, move_index + 1]):
			return
		PuzzleRules.move(blocks, block_index, anchor)

	if not _check(PuzzleRules.is_solved(blocks), "%s: replaying the solution triggers the win" % label):
		return
	print("  %s solved in %d move(s)." % [label, solution.size()])

func _check_rejects(label: String, level: Dictionary) -> void:
	var result := PuzzleSolver.solve(level)
	_check(not bool(result["valid"]), label)

func _check(condition: bool, label: String) -> bool:
	if condition:
		return true
	failures += 1
	printerr("FAIL: " + label)
	return false

func _suffix(result: Dictionary) -> String:
	var message := str(result["error"])
	return "" if message.is_empty() else " (" + message + ")"
