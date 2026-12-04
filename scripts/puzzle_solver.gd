extends RefCounted

const PuzzleRules = preload("res://scripts/puzzle_rules.gd")
const BITS_PER_BLOCK := 4
const ANCHOR_MASK := 0xF

static func solve(level: Dictionary) -> Dictionary:
	var error := validate(level)
	if not error.is_empty():
		return {"valid": false, "solvable": false, "error": error, "solution": [], "first_move": {}}

	var blocks: Array = level["blocks"]
	var masks := _block_masks(blocks)
	var target := PuzzleRules.target_index(blocks)
	var goal := PuzzleRules.BOARD_SIZE - int(blocks[target]["length"])
	var start := PuzzleRules.start_positions(blocks)
	if int(start[target]) >= goal:
		return {"valid": true, "solvable": true, "error": "", "solution": [], "first_move": {}}

	var start_code := _encode(start)
	var frontier: Array[int] = [start_code]
	var parent: Dictionary = {start_code: -1}
	var moved_block: Dictionary = {}
	var moved_to: Dictionary = {}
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
				for direction in [-1, 1]:
					var anchor_value: int = current + direction
					while anchor_value >= 0 and anchor_value < anchors.size():
						if (int(anchors[anchor_value]) & others) != 0:
							break
						var next_code: int = (code & ~(ANCHOR_MASK << (BITS_PER_BLOCK * block_index))) | (anchor_value << (BITS_PER_BLOCK * block_index))
						if not parent.has(next_code):
							parent[next_code] = code
							moved_block[next_code] = block_index
							moved_to[next_code] = anchor_value
							if block_index == target and anchor_value >= goal:
								var solution := _path(parent, moved_block, moved_to, start_code, next_code)
								return {
									"valid": true,
									"solvable": true,
									"error": "",
									"solution": solution,
									"first_move": solution[0]
								}
							next_frontier.append(next_code)
						anchor_value += direction
		frontier = next_frontier

	return {"valid": true, "solvable": false, "error": "No solution was found.", "solution": [], "first_move": {}}

static func validate(level: Dictionary) -> String:
	var blocks: Array = level.get("blocks", [])
	if blocks.is_empty():
		return "Level has no blocks."

	var occupied := {}
	var target_count := 0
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
			target_count += 1
			if not horizontal or row != PuzzleRules.EXIT_ROW:
				return "The target block must be horizontal on the exit row."

		for offset in range(block_length):
			var cell := PuzzleRules.cell_of(block, PuzzleRules.anchor(block), offset)
			if occupied.has(cell):
				return "Blocks overlap at column %d, row %d." % [cell.x, cell.y]
			occupied[cell] = block_index

	if target_count != 1:
		return "Level must contain exactly one target block."
	return ""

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

static func _path(parent: Dictionary, moved_block: Dictionary, moved_to: Dictionary, start_code: int, goal_code: int) -> Array:
	var solution: Array = []
	var code := goal_code
	while code != start_code:
		solution.push_front({"block_index": int(moved_block[code]), "anchor": int(moved_to[code])})
		code = int(parent[code])
	return solution