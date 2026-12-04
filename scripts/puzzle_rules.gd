extends RefCounted

const BOARD_SIZE := 6
const EXIT_ROW := 2

static func is_target(block: Dictionary) -> bool:
	return bool(block.get("target", false))

static func target_index(blocks: Array) -> int:
	for index in range(blocks.size()):
		if is_target(blocks[index]):
			return index
	return -1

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

static func occupancy(blocks: Array) -> Dictionary:
	return occupancy_at(blocks, start_positions(blocks))

static func occupancy_at(blocks: Array, positions: Array) -> Dictionary:
	var cells := {}
	for index in range(blocks.size()):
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

static func can_move(blocks: Array, block_index: int, anchor_value: int) -> bool:
	var current := anchor(blocks[block_index])
	if anchor_value == current:
		return true
	var occupied := occupancy(blocks)
	var step := 1 if anchor_value > current else -1
	var probe := current + step
	while probe != anchor_value:
		if not can_place_at(blocks, block_index, probe, occupied):
			return false
		probe += step
	return can_place_at(blocks, block_index, anchor_value, occupied)

static func move(blocks: Array, block_index: int, anchor_value: int) -> bool:
	if not can_move(blocks, block_index, anchor_value):
		return false
	set_anchor(blocks[block_index], anchor_value)
	return true

static func is_solved(blocks: Array) -> bool:
	return is_solved_at(blocks, start_positions(blocks))

static func is_solved_at(blocks: Array, positions: Array) -> bool:
	for index in range(blocks.size()):
		if is_target(blocks[index]):
			return int(positions[index]) + int(blocks[index]["length"]) >= BOARD_SIZE
	return false
