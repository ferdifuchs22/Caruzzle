extends RefCounted

const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const BITS_PER_BLOCK := 4
const ANCHOR_MASK := 0xF

static func solve(level: Dictionary, rule := "", allow_taxis := true) -> Dictionary:
	var actual_rule: String = rule if rule != "" else str(level.get("rule", "classic"))
	var error := validate(level, actual_rule)
	if not error.is_empty():
		return {"valid": false, "solvable": false, "error": error, "solution": [], "first_move": {}}
	if actual_rule == PuzzleRules.RULE_CLASSIC:
		return _solve_classic(level)
	return _solve_generic(level, actual_rule, allow_taxis)

# --- classic: one car at a time, bitboard BFS --------------------------------

static func _solve_classic(level: Dictionary) -> Dictionary:
	var blocks: Array = level["blocks"]
	var masks := _block_masks(blocks)
	var target: int = int(PuzzleRules.target_indices(blocks)[0])
	var goal := PuzzleRules.BOARD_SIZE - int(blocks[target]["length"])
	var start := PuzzleRules.start_positions(blocks)
	if int(start[target]) >= goal:
		return _success([])

	var start_code := _encode(start)
	var frontier: Array[int] = [start_code]
	var parent: Dictionary = {start_code: -1}
	var step_of: Dictionary = {}
	var block_count := blocks.size()

	while not frontier.is_empty():
		var next_frontier: Array[int] = []
		for code in frontier:
			var occupied := 0
			for block_index in range(block_count):
				occupied |= int(masks[block_index][_anchor(code, block_index)])
			for block_index in range(block_count):
				var current := _anchor(code, block_index)
				var others := occupied & ~int(masks[block_index][current])
				var anchors: PackedInt64Array = masks[block_index]
				for sign in [-1, 1]:
					var anchor_value: int = current + sign
					while anchor_value >= 0 and anchor_value < anchors.size():
						if (int(anchors[anchor_value]) & others) != 0:
							break
						var next_code := _shift_anchor(code, block_index, anchor_value)
						if not parent.has(next_code):
							parent[next_code] = code
							step_of[next_code] = {"block_index": block_index, "sign": sign, "distance": absi(anchor_value - current)}
							if block_index == target and anchor_value >= goal:
								return _success(_path(parent, step_of, start_code, next_code))
							next_frontier.append(next_code)
						anchor_value += sign
		frontier = next_frontier

	return {"valid": true, "solvable": false, "error": "No solution was found.", "solution": [], "first_move": {}}

# --- taxi / dual: state includes which goal cars have driven away ------------

## `allow_taxis` is false when we want to know whether the taxis are needed at all:
## they then act as immovable obstacles.
static func _solve_generic(level: Dictionary, rule: String, allow_taxis: bool = true) -> Dictionary:
	var blocks: Array = level["blocks"]
	var start := PuzzleRules.start_positions(blocks)
	var start_key := _state_key(start, 0)
	var queue: Array = [[start, 0]]
	var parent: Dictionary = {start_key: ""}
	var step_of: Dictionary = {}
	var cursor := 0

	while cursor < queue.size():
		var entry: Array = queue[cursor]
		cursor += 1
		var positions: Array = entry[0]
		var mask: int = int(entry[1])
		var key := _state_key(positions, mask)
		var delivered := _mask_dict(mask)
		if PuzzleRules.is_solved_at(blocks, positions, delivered):
			return _success(_path_generic(parent, step_of, start_key, key))

		for block_index in range(blocks.size()):
			if delivered.has(block_index):
				continue
			var block: Dictionary = blocks[block_index]
			if not allow_taxis and PuzzleRules.is_taxi(block):
				continue
			for sign in [-1, 1]:
				var run := PuzzleRules.free_run(blocks, positions, block_index, sign, delivered)
				if run <= 0:
					continue
				var distances: Array = [run] if PuzzleRules.is_taxi(block) else range(1, run + 1)
				for distance in distances:
					var next_positions: Array = positions.duplicate()
					next_positions[block_index] = int(positions[block_index]) + sign * int(distance)
					var next_mask := mask | _delivered_after(blocks, next_positions, mask)
					var next_key := _state_key(next_positions, next_mask)
					if parent.has(next_key):
						continue
					parent[next_key] = key
					step_of[next_key] = {"block_index": block_index, "sign": sign, "distance": int(distance)}
					queue.append([next_positions, next_mask])

	return {"valid": true, "solvable": false, "error": "No solution was found.", "solution": [], "first_move": {}}

# --- validation --------------------------------------------------------------

static func validate(level: Dictionary, rule := "") -> String:
	var blocks: Array = level.get("blocks", [])
	if blocks.is_empty():
		return "Level has no blocks."

	var occupied := {}
	var targets: Array = []
	var taxis := 0
	for block_index in range(blocks.size()):
		var block: Dictionary = blocks[block_index]
		for field in ["row", "col", "length", "horizontal"]:
			if not block.has(field):
				return "Block %d is missing '%s'." % [block_index, field]

		var row := int(block["row"])
		var col := int(block["col"])
		var block_length := int(block["length"])
		var horizontal := bool(block["horizontal"])
		if block_length < 2 or block_length > 4:
			return "Block %d must be 2 to 4 cells long." % block_index
		if row < 0 or col < 0 or row >= PuzzleRules.BOARD_SIZE or col >= PuzzleRules.BOARD_SIZE:
			return "Block %d starts outside the board." % block_index
		if horizontal and col + block_length > PuzzleRules.BOARD_SIZE:
			return "Block %d extends beyond the board." % block_index
		if not horizontal and row + block_length > PuzzleRules.BOARD_SIZE:
			return "Block %d extends beyond the board." % block_index

		if PuzzleRules.is_target(block):
			targets.append(block_index)
			if horizontal and row != PuzzleRules.EXIT_ROW:
				return "A horizontal goal car must be on the exit row."
			if not horizontal and rule != PuzzleRules.RULE_DUAL:
				return "Only the dual world may use a vertical goal car."
		if PuzzleRules.is_taxi(block):
			taxis += 1
			if PuzzleRules.is_target(block):
				return "A goal car cannot be a taxi."

		for offset in range(block_length):
			var cell := PuzzleRules.cell_of(block, PuzzleRules.anchor(block), offset)
			if occupied.has(cell):
				return "Blocks overlap at column %d, row %d." % [cell.x, cell.y]
			occupied[cell] = block_index

	if rule == PuzzleRules.RULE_DUAL:
		if targets.size() != 2:
			return "The dual world needs exactly two goal cars."
		var vertical := -1
		for index in targets:
			if not bool(blocks[index]["horizontal"]):
				vertical = index
		if vertical < 0:
			return "One goal car must start vertical."
		if int(blocks[vertical]["col"]) != PuzzleRules.BOTTOM_EXIT_COL:
			return "The vertical goal car must sit in the bottom exit column."
		if PuzzleRules.is_delivered(blocks[vertical], PuzzleRules.anchor(blocks[vertical])):
			return "The vertical goal car already sits in its exit."
	else:
		if targets.size() != 1:
			return "Level must contain exactly one target block."
	if rule == PuzzleRules.RULE_TAXI and taxis == 0:
		return "A taxi world level needs at least one taxi."
	return ""

# --- helpers -----------------------------------------------------------------

static func _mask_dict(mask: int) -> Dictionary:
	var result := {}
	for index in range(16):
		if (mask >> index) & 1 == 1:
			result[index] = true
	return result

static func _delivered_after(blocks: Array, positions: Array, mask: int) -> int:
	var extra := 0
	for index in range(blocks.size()):
		if delivered_flag(mask, index):
			continue
		if PuzzleRules.is_delivered(blocks[index], int(positions[index])):
			extra |= 1 << index
	return extra

static func delivered_flag(mask: int, index: int) -> bool:
	return ((mask >> index) & 1) == 1

static func _state_key(positions: Array, mask: int) -> String:
	var parts := PackedStringArray()
	for position in positions:
		parts.append(str(int(position)))
	return "%s|%d" % [",".join(parts), mask]

static func _block_masks(blocks: Array) -> Array:
	var masks := []
	for block in blocks:
		var block_length := int(block["length"])
		var anchors := PackedInt64Array()
		for anchor_value in range(PuzzleRules.BOARD_SIZE - block_length + 1):
			var mask := 0
			for offset in range(block_length):
				var cell := PuzzleRules.cell_of(block, anchor_value, offset)
				mask |= 1 << (cell.y * PuzzleRules.BOARD_SIZE + cell.x)
			anchors.append(mask)
		masks.append(anchors)
	return masks

static func _encode(positions: Array) -> int:
	var code := 0
	for index in range(positions.size()):
		code |= int(positions[index]) << (BITS_PER_BLOCK * index)
	return code

static func _anchor(code: int, block_index: int) -> int:
	return (code >> (BITS_PER_BLOCK * block_index)) & ANCHOR_MASK

static func _shift_anchor(code: int, block_index: int, anchor_value: int) -> int:
	var shift := BITS_PER_BLOCK * block_index
	return (code & ~(ANCHOR_MASK << shift)) | (anchor_value << shift)

static func _success(solution: Array) -> Dictionary:
	return {
		"valid": true,
		"solvable": true,
		"error": "",
		"solution": solution,
		"first_move": solution[0] if not solution.is_empty() else {}
	}

static func _path(parent: Dictionary, step_of: Dictionary, start_code: int, goal_code: int) -> Array:
	var solution: Array = []
	var code := goal_code
	while code != start_code:
		solution.push_front(step_of[code])
		code = int(parent[code])
	return solution

static func _path_generic(parent: Dictionary, step_of: Dictionary, start_key: String, goal_key: String) -> Array:
	var solution: Array = []
	var key := goal_key
	while key != start_key:
		solution.push_front(step_of[key])
		key = str(parent[key])
	return solution