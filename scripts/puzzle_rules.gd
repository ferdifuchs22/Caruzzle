extends RefCounted

const BOARD_SIZE := 6
const EXIT_ROW := 2
## Column of the bay in the bottom wall, where the vertical goal car leaves.
const BOTTOM_EXIT_COL := 4

const RULE_CLASSIC := "classic"
const RULE_TAXI := "taxi"
const RULE_DUAL := "dual"

static func is_target(block: Dictionary) -> bool:
	return bool(block.get("target", false))

static func is_taxi(block: Dictionary) -> bool:
	return bool(block.get("taxi", false))

static func target_indices(blocks: Array) -> Array:
	var result: Array = []
	for index in range(blocks.size()):
		if is_target(blocks[index]):
			result.append(index)
	return result

static func anchor(block: Dictionary) -> int:
	return int(block["col"]) if bool(block["horizontal"]) else int(block["row"])

static func set_anchor(block: Dictionary, value: int) -> void:
	if bool(block["horizontal"]):
		block["col"] = value
	else:
		block["row"] = value

static func cell_of(block: Dictionary, anchor_value: int, offset: int) -> Vector2i:
	if bool(block["horizontal"]):
		return Vector2i(anchor_value + offset, int(block["row"]))
	return Vector2i(int(block["col"]), anchor_value + offset)

static func start_positions(blocks: Array) -> Array[int]:
	var positions: Array[int] = []
	for block in blocks:
		positions.append(anchor(block))
	return positions

## A goal car has "arrived" once it sits in the exit bay and drives away.
## Horizontal cars leave through the right edge; a vertical goal car leaves through
## the bottom wall, so it must reach the last row in the bottom exit column.
static func is_delivered(block: Dictionary, anchor_value: int) -> bool:
	if not is_target(block):
		return false
	if bool(block["horizontal"]):
		return anchor_value + int(block["length"]) >= BOARD_SIZE
	if int(block["col"]) != BOTTOM_EXIT_COL:
		return false
	return anchor_value + int(block["length"]) - 1 >= BOARD_SIZE - 1

static func occupancy(blocks: Array) -> Dictionary:
	return occupancy_at(blocks, start_positions(blocks))

static func occupancy_at(blocks: Array, positions: Array, delivered: Dictionary = {}) -> Dictionary:
	var cells := {}
	for index in range(blocks.size()):
		if delivered.has(index) or is_delivered(blocks[index], int(positions[index])):
			continue
		var block: Dictionary = blocks[index]
		for offset in range(int(block["length"])):
			cells[cell_of(block, int(positions[index]), offset)] = index
	return cells

static func can_place_at(blocks: Array, block_index: int, anchor_value: int, occupied: Dictionary) -> bool:
	var block: Dictionary = blocks[block_index]
	var block_length := int(block["length"])
	if anchor_value < 0 or anchor_value + block_length > BOARD_SIZE:
		return false
	for offset in range(block_length):
		var cell := cell_of(block, anchor_value, offset)
		if cell.x < 0 or cell.x >= BOARD_SIZE or cell.y < 0 or cell.y >= BOARD_SIZE:
			return false
		var other := int(occupied.get(cell, -1))
		if other != -1 and other != block_index:
			return false
	return true

## How many cells the car at `index` can advance along its own axis.
static func free_run(blocks: Array, positions: Array, index: int, direction: int, delivered: Dictionary = {}) -> int:
	var occupied := occupancy_at(blocks, positions, delivered)
	var block: Dictionary = blocks[index]
	var own := {}
	for offset in range(int(block["length"])):
		own[cell_of(block, int(positions[index]), offset)] = true
	var steps := 0
	var anchor_value: int = int(positions[index])
	while true:
		anchor_value += direction
		if anchor_value < 0 or anchor_value + int(block["length"]) > BOARD_SIZE:
			return steps
		var blocked := false
		for offset in range(int(block["length"])):
			var cell := cell_of(block, anchor_value, offset)
			if occupied.has(cell) and not own.has(cell):
				blocked = true
				break
		if blocked:
			return steps
		steps += 1
	return steps

## Where a taxi ends up when tapped: it keeps going until something stops it.
static func taxi_target(blocks: Array, positions: Array, index: int, direction: int, delivered: Dictionary = {}) -> int:
	return int(positions[index]) + direction * free_run(blocks, positions, index, direction, delivered)

static func is_solved_at(blocks: Array, positions: Array, delivered: Dictionary = {}) -> bool:
	var has_target := false
	for index in range(blocks.size()):
		if not is_target(blocks[index]):
			continue
		has_target = true
		if not (delivered.has(index) or is_delivered(blocks[index], int(positions[index]))):
			return false
	return has_target

static func is_solved(blocks: Array, delivered: Dictionary = {}) -> bool:
	return is_solved_at(blocks, start_positions(blocks), delivered)