extends RefCounted

const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const BITS_PER_BLOCK := 4
const ANCHOR_MASK := 0xF

## `max_states` caps how many positions the search may look at, so a caller that has to
## answer while the player waits - the level creator checking a draft - cannot be held up by
## a board too tangled to prove; 0 means no cap. A search cut short that way comes back
## `limited`, which is not the same as a board that has no solution.
static func solve(level: Dictionary, rule := "", allow_taxis := true, max_states := 0) -> Dictionary:
	var actual_rule: String = rule if rule != "" else str(level.get("rule", "classic"))
	var error := validate(level, actual_rule)
	if not error.is_empty():
		return {"valid": false, "solvable": false, "limited": false, "error": error, "solution": [], "first_move": {}}
	if actual_rule == PuzzleRules.RULE_CLASSIC:
		return _solve_classic(level, max_states)
	return _solve_generic(level, actual_rule, allow_taxis, max_states)

# --- classic: one car at a time, bitboard BFS --------------------------------

static func _solve_classic(level: Dictionary, max_states: int = 0) -> Dictionary:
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
		if max_states > 0 and parent.size() > max_states:
			return _limited()
		var next_frontier: Array[int] = []
		for code in frontier:
			var occupied := 0
			for block_index in range(block_count):
				occupied |= int(masks[block_index][_anchor(code, block_index)])
			for block_index in range(block_count):
				var current := _anchor(code, block_index)
				var others := occupied & ~int(masks[block_index][current])
				var anchors: PackedInt64Array = masks[block_index]
				for direction in [-1, 1]:
					var anchor_value: int = current + direction
					while anchor_value >= 0 and anchor_value < anchors.size():
						if (int(anchors[anchor_value]) & others) != 0:
							break
						var next_code := _shift_anchor(code, block_index, anchor_value)
						if not parent.has(next_code):
							parent[next_code] = code
							step_of[next_code] = {"block_index": block_index, "sign": direction, "distance": absi(anchor_value - current)}
							if block_index == target and anchor_value >= goal:
								return _success(_path(parent, step_of, start_code, next_code))
							next_frontier.append(next_code)
						anchor_value += direction
		frontier = next_frontier

	return {"valid": true, "solvable": false, "limited": false, "error": "No solution was found.", "solution": [], "first_move": {}}

# --- taxi / dual: state includes which goal cars have driven away ------------

## `allow_taxis` is false when we want to know whether the taxis are needed at all:
## they then act as immovable obstacles.
static func _solve_generic(level: Dictionary, _rule: String, allow_taxis: bool = true, max_states: int = 0) -> Dictionary:
	var blocks: Array = level["blocks"]
	var targets: Array = PuzzleRules.target_indices(blocks)
	var target_mask := 0
	for index in targets:
		target_mask |= 1 << int(index)
	var start := PuzzleRules.start_positions(blocks)
	var start_mask := _delivered_after(blocks, start, 0, targets)
	var start_key := _state_key(start, start_mask)
	var queue: Array = [[start, start_mask]]
	var parent: Dictionary = {start_key: null}
	var step_of: Dictionary = {}
	var cursor := 0

	while cursor < queue.size():
		if max_states > 0 and parent.size() > max_states:
			return _limited()
		var entry: Array = queue[cursor]
		cursor += 1
		var positions: Array = entry[0]
		var mask: int = int(entry[1])
		var key := _state_key(positions, mask)
		if (mask & target_mask) == target_mask:
			return _success(_path_generic(parent, step_of, start_key, key))

		# the board's occupancy is the same for every car's move out of this position, so it
		# is laid out once and each car's run read off it rather than rebuilt per car
		var occupied := _occupied(blocks, positions, mask)
		for block_index in range(blocks.size()):
			if delivered_flag(mask, block_index):
				continue
			var block: Dictionary = blocks[block_index]
			if not allow_taxis and PuzzleRules.is_taxi(block):
				continue
			var taxi := PuzzleRules.is_taxi(block)
			for direction in [-1, 1]:
				var run := _free_run_from(blocks, positions, occupied, block_index, direction)
				if run <= 0:
					continue
				var distances: Array = [run] if taxi else range(1, run + 1)
				for distance in distances:
					var next_positions: Array = positions.duplicate()
					next_positions[block_index] = int(positions[block_index]) + direction * int(distance)
					var next_mask := mask | _delivered_after(blocks, next_positions, mask, targets)
					var next_key := _state_key(next_positions, next_mask)
					if parent.has(next_key):
						continue
					parent[next_key] = key
					step_of[next_key] = {"block_index": block_index, "sign": direction, "distance": int(distance)}
					queue.append([next_positions, next_mask])

	return {"valid": true, "solvable": false, "limited": false, "error": "No solution was found.", "solution": [], "first_move": {}}

## The cells taken by the cars still on the board at `positions`, keyed by cell.
static func _occupied(blocks: Array, positions: Array, mask: int) -> Dictionary:
	var occupied := {}
	for index in range(blocks.size()):
		if delivered_flag(mask, index):
			continue
		var block: Dictionary = blocks[index]
		var anchor_value := int(positions[index])
		for offset in range(int(block["length"])):
			occupied[PuzzleRules.cell_of(block, anchor_value, offset)] = index
	return occupied

## PuzzleRules.free_run read off an occupancy already laid out for the position.
static func _free_run_from(blocks: Array, positions: Array, occupied: Dictionary, index: int, direction: int) -> int:
	var block: Dictionary = blocks[index]
	var length := int(block["length"])
	var anchor_value := int(positions[index])
	var own := {}
	for offset in range(length):
		own[PuzzleRules.cell_of(block, anchor_value, offset)] = true
	var steps := 0
	anchor_value += direction
	while anchor_value >= 0 and anchor_value + length <= PuzzleRules.BOARD_SIZE:
		var blocked := false
		for offset in range(length):
			var cell := PuzzleRules.cell_of(block, anchor_value, offset)
			if occupied.has(cell) and not own.has(cell):
				blocked = true
				break
		if blocked:
			return steps
		steps += 1
		anchor_value += direction
	return steps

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

## The goal cars that have just reached their exits in `positions`, given the ones that had
## already gone (`mask`).
static func _delivered_after(blocks: Array, positions: Array, mask: int, targets: Array) -> int:
	var extra := 0
	for index in targets:
		if delivered_flag(mask, int(index)):
			continue
		if PuzzleRules.is_delivered(blocks[int(index)], int(positions[int(index)])):
			extra |= 1 << int(index)
	return extra

static func delivered_flag(mask: int, index: int) -> bool:
	return ((mask >> index) & 1) == 1

## A position and its delivered mask as one small key: each car's anchor is a byte, and the
## mask follows as four more, so the search can hash states without building strings.
static func _state_key(positions: Array, mask: int) -> PackedByteArray:
	var key := PackedByteArray()
	key.resize(positions.size() + 4)
	for index in range(positions.size()):
		key[index] = int(positions[index])
	key[positions.size()] = mask & 0xFF
	key[positions.size() + 1] = (mask >> 8) & 0xFF
	key[positions.size() + 2] = (mask >> 16) & 0xFF
	key[positions.size() + 3] = (mask >> 24) & 0xFF
	return key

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
		"limited": false,
		"error": "",
		"solution": solution,
		"first_move": solution[0] if not solution.is_empty() else {}
	}

## The search gave up at the caller's cap before it could answer either way.
static func _limited() -> Dictionary:
	return {
		"valid": true,
		"solvable": false,
		"limited": true,
		"error": "The search was cut short.",
		"solution": [],
		"first_move": {}
	}

static func _path(parent: Dictionary, step_of: Dictionary, start_code: int, goal_code: int) -> Array:
	var solution: Array = []
	var code := goal_code
	while code != start_code:
		solution.push_front(step_of[code])
		code = int(parent[code])
	return solution

static func _path_generic(parent: Dictionary, step_of: Dictionary, start_key: PackedByteArray, goal_key: PackedByteArray) -> Array:
	var solution: Array = []
	var key: PackedByteArray = goal_key
	while key != start_key:
		solution.push_front(step_of[key])
		key = parent[key]
	return solution