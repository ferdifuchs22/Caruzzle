extends SceneTree

const LevelData = preload("res://scripts/level_data.gd")
const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const PuzzleSolver = preload("res://scripts/puzzle_solver.gd")

var failures := 0
var quick := false

func _initialize() -> void:
	# `--quick` checks the level data without solving anything. Use it for changes
	# that cannot affect gameplay (art, layout, UI); the full run costs minutes
	# because every level is searched for its shortest solution.
	for argument in OS.get_cmdline_user_args():
		if argument == "--quick":
			quick = true
	var worlds: Array = LevelData.get_worlds()
	print("mode: %s" % ("quick (data only, no search)" if quick else "full (solves every level)"))
	_check(worlds.size() == 3, "three worlds are defined (%d)" % worlds.size())
	_check(str(worlds[0]["rule"]) == "classic", "world 1 uses the classic rule")
	_check(str(worlds[1]["rule"]) == "taxi", "world 2 uses the taxi rule")
	_check(str(worlds[2]["rule"]) == "dual", "world 3 uses the dual-goal rule")
	_check(worlds[1]["levels"].size() == 50, "TRAFFIC TOWN has 50 levels (%d)" % worlds[1]["levels"].size())
	_check(worlds[2]["levels"].size() == 50, "CROWDED CITY has 50 levels (%d)" % worlds[2]["levels"].size())

	var min_par := 5
	var taxi_opening := 10

	for world_index in range(worlds.size()):
		var world: Dictionary = worlds[world_index]
		_check_distinct_levels(world)
		var rule := str(world["rule"])
		var levels: Array = world["levels"]
		var previous_par := 0
		for index in range(levels.size()):
			var label := "%s %02d" % [str(world["name"]), index + 1]
			var par := int(levels[index].get("par", -1))
			_check(par >= previous_par, "%s: difficulty does not drop (%d after %d)" % [label, par, previous_par])
			previous_par = par
			_check(par >= min_par, "%s: par is at least %d (%d)" % [label, min_par, par])
			_check(_reserved_colours_ok(levels[index]), "%s: no other car wears red, blue or yellow" % label)
			if rule == "taxi":
				_check(_taxi_count(levels[index]) >= 1, "%s: has a taxi" % label)
			if rule == "dual":
				_check(_dual_is_sane(levels[index]), "%s: has a red exit car and a blue car in the bottom exit column" % label)
				_check(_taxi_count(levels[index]) >= 1, "%s: keeps the taxi rule (%d taxis)" % [label, _taxi_count(levels[index])])
			_check(not _goal_leaves_at_once(levels[index]), "%s: no goal car can leave the level in one move" % label)
			if quick:
				var layout_error := PuzzleSolver.validate(levels[index], rule)
				_check(layout_error.is_empty(), "%s: layout is valid (%s)" % [label, layout_error])
				continue
			var result: Dictionary = PuzzleSolver.solve(levels[index], rule)
			if not _check(bool(result["valid"]), "%s: layout is valid%s" % [label, _suffix(result)]):
				continue
			if not _check(bool(result["solvable"]), "%s: has a solution" % label):
				continue
			_check(par == result["solution"].size(), "%s: stored par matches the solver (%d vs %d)" % [label, par, result["solution"].size()])
			_replay(label, levels[index], rule, result["solution"])
			if rule == "taxi" and index < taxi_opening:
				var without: Dictionary = PuzzleSolver.solve(levels[index], rule, false)
				_check(not bool(without["solvable"]), "%s: needs a taxi to be tapped" % label)

	_check_rejects("overlapping blocks are rejected", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
		{"row": 2, "col": 1, "length": 2, "horizontal": true}
	]}, "classic")
	_check_rejects("a movable 1x1 block is rejected", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
		{"row": 0, "col": 0, "length": 1, "horizontal": true}
	]}, "classic")
	_check_rejects("the dual world needs two goal cars", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"}
	]}, "dual")
	_check_rejects("the dual world needs a vertical goal car", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
		{"row": 2, "col": 4, "length": 2, "horizontal": true, "target": true, "color": "blue"}
	]}, "dual")
	_check_rejects("the vertical goal car must use the bottom exit column", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
		{"row": 0, "col": 5, "length": 2, "horizontal": false, "target": true, "color": "blue"}
	]}, "dual")
	_check_rejects("a goal car may not start in its exit", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
		{"row": 4, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"}
	]}, "dual")
	_check_rejects("a taxi world level needs a taxi", {"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true}
	]}, "taxi")

	var deadlocked := PuzzleSolver.solve({"blocks": [
		{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
		{"row": 0, "col": 2, "length": 3, "horizontal": false},
		{"row": 3, "col": 2, "length": 3, "horizontal": false}
	]}, "classic")
	_check(bool(deadlocked["valid"]) and not bool(deadlocked["solvable"]), "a genuinely deadlocked level is reported as unsolvable")

	if failures == 0:
		print("PASS: %d levels validated across %d worlds." % [_count_levels(worlds), worlds.size()])
		quit(0)
	else:
		printerr("FAIL: %d check(s) failed." % failures)
		quit(1)

## How many blocks two levels of one world may share before they read as the same puzzle
## twice. Each level's shape ignores colours - only where each car stands, how long it is and
## what it is (goal car, taxi or plain car) counts. A pair over this limit is reported.
const SIMILAR_SHARED_MAX := 7

func _check_distinct_levels(world: Dictionary) -> void:
	var levels: Array = world["levels"]
	var shapes: Array = []
	for level in levels:
		shapes.append(_level_shape(level))
	for first in range(levels.size()):
		for second in range(first + 1, levels.size()):
			var shared := 0
			for key in shapes[first].keys():
				if shapes[second].has(key):
					shared += 1
			if shared > SIMILAR_SHARED_MAX:
				_check(false, "%s: levels %d and %d are almost the same board (%d blocks shared)" % [str(world["name"]), first + 1, second + 1, shared])
				return

## A level's blocks as a set of keys, ignoring the colours the cars are painted.
func _level_shape(level: Dictionary) -> Dictionary:
	var shape := {}
	for block in level["blocks"]:
		var kind := "T" if PuzzleRules.is_target(block) else ("X" if PuzzleRules.is_taxi(block) else "C")
		var key := "%d/%d/%d/%d/%s" % [int(block["row"]), int(block["col"]), int(block["length"]), 1 if bool(block["horizontal"]) else 0, kind]
		shape[key] = true
	return shape

func _count_levels(worlds: Array) -> int:
	var total := 0
	for world in worlds:
		total += world["levels"].size()
	return total

func _taxi_count(level: Dictionary) -> int:
	var count := 0
	for block in level["blocks"]:
		if PuzzleRules.is_taxi(block):
			count += 1
	return count

## A goal car parked with a clear run to its exit would be dragged straight out in one move,
## leaving the opening board no puzzle at all - the blue Civic of the dual world sits in the
## bottom exit column, so a clear lane under it is enough. Every goal car has to be held back
## by at least one other car and take at least two moves to leave.
func _goal_leaves_at_once(level: Dictionary) -> bool:
	var blocks: Array = level["blocks"]
	var positions := PuzzleRules.start_positions(blocks)
	for index in PuzzleRules.target_indices(blocks):
		var block: Dictionary = blocks[index]
		var run := PuzzleRules.free_run(blocks, positions, index, 1)
		if int(positions[index]) + run + int(block["length"]) >= PuzzleRules.BOARD_SIZE:
			return true
	return false

func _dual_is_sane(level: Dictionary) -> bool:
	var reds := 0
	var blues := 0
	for block in level["blocks"]:
		if not PuzzleRules.is_target(block):
			continue
		var colour := str(block.get("color", ""))
		if bool(block["horizontal"]) and colour == "red":
			reds += 1
		elif not bool(block["horizontal"]) and colour == "blue" and int(block["col"]) == PuzzleRules.BOTTOM_EXIT_COL:
			blues += 1
	return reds == 1 and blues == 1

## Red, blue and yellow belong to the goal cars and the taxis.
func _reserved_colours_ok(level: Dictionary) -> bool:
	for block in level["blocks"]:
		if PuzzleRules.is_target(block) or PuzzleRules.is_taxi(block):
			continue
		if ["red", "blue", "yellow"].has(str(block.get("color", ""))):
			return false
	return true

func _replay(label: String, level: Dictionary, _rule: String, solution: Array) -> void:
	var blocks: Array = level["blocks"].duplicate(true)
	var delivered := {}
	if not _check(not PuzzleRules.is_solved_at(blocks, PuzzleRules.start_positions(blocks), delivered), "%s: does not start solved" % label):
		return
	for move_index in range(solution.size()):
		var move: Dictionary = solution[move_index]
		var index := int(move["block_index"])
		var positions := PuzzleRules.start_positions(blocks)
		if not _check(not delivered.has(index), "%s: move %d does not move a delivered car" % [label, move_index + 1]):
			return
		var direction := int(move["sign"])
		var limit := PuzzleRules.free_run(blocks, positions, index, direction, delivered)
		if not _check(int(move["distance"]) <= limit, "%s: move %d is within reach" % [label, move_index + 1]):
			return
		if PuzzleRules.is_taxi(blocks[index]):
			_check(int(move["distance"]) == limit, "%s: taxi move %d slides to the stop" % [label, move_index + 1])
		PuzzleRules.set_anchor(blocks[index], int(positions[index]) + direction * int(move["distance"]))
		for target_index in PuzzleRules.target_indices(blocks):
			if not delivered.has(target_index) and PuzzleRules.is_delivered(blocks[target_index], PuzzleRules.anchor(blocks[target_index])):
				delivered[target_index] = true
	if not _check(PuzzleRules.is_solved_at(blocks, PuzzleRules.start_positions(blocks), delivered), "%s: replaying the solution triggers the win" % label):
		return
	print("  %s solved in %d move(s)." % [label, solution.size()])

func _check_rejects(label: String, level: Dictionary, rule: String) -> void:
	var result := PuzzleSolver.solve(level, rule)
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