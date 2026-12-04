extends RefCounted

const BOARD_SIZE := 6

static func get_levels() -> Array:
	return [
		{
			"name": "Opening Move",
			"difficulty": "EASY",
			"par": 3,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Squeeze Play",
			"difficulty": "EASY",
			"par": 3,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 3, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 4, "col": 2, "length": 3, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Crossroads",
			"difficulty": "EASY",
			"par": 3,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 3, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Traffic Jam",
			"difficulty": "EASY",
			"par": 4,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Bottleneck",
			"difficulty": "EASY",
			"par": 4,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 2, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": false},
				{"row": 4, "col": 2, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Chain Reaction",
			"difficulty": "EASY",
			"par": 4,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 3, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Gridlock",
			"difficulty": "EASY",
			"par": 5,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 4, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Deadlock",
			"difficulty": "EASY",
			"par": 5,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 3, "horizontal": false},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 3, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "The Gauntlet",
			"difficulty": "EASY",
			"par": 5,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 3, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 3, "horizontal": false},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Last Exit",
			"difficulty": "TRICKY",
			"par": 6,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 4, "length": 3, "horizontal": false},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 2, "col": 0, "length": 2, "horizontal": false},
				{"row": 2, "col": 3, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Back Alley",
			"difficulty": "TRICKY",
			"par": 6,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": true},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Rush Hour",
			"difficulty": "TRICKY",
			"par": 6,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 4, "length": 3, "horizontal": false},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Side Street",
			"difficulty": "TRICKY",
			"par": 7,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 3, "horizontal": false},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Detour",
			"difficulty": "TRICKY",
			"par": 7,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 5, "col": 1, "length": 3, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 3, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 1, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "One Way",
			"difficulty": "TRICKY",
			"par": 8,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 2, "length": 3, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 5, "length": 3, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Slow Lane",
			"difficulty": "TRICKY",
			"par": 8,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 3, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Tailback",
			"difficulty": "HARD",
			"par": 9,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Merge Lane",
			"difficulty": "HARD",
			"par": 9,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Pile Up",
			"difficulty": "HARD",
			"par": 10,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 4, "length": 3, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Tight Turn",
			"difficulty": "HARD",
			"par": 10,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 1, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Blind Corner",
			"difficulty": "HARD",
			"par": 11,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 3, "horizontal": false}
			]
		},
		{
			"name": "Hard Shoulder",
			"difficulty": "HARD",
			"par": 11,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 5, "col": 2, "length": 4, "horizontal": true},
				{"row": 1, "col": 2, "length": 2, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 3, "horizontal": false},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Toll Gate",
			"difficulty": "HARD",
			"par": 12,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 2, "col": 2, "length": 2, "horizontal": false},
				{"row": 2, "col": 3, "length": 3, "horizontal": false},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 4, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Roadblock",
			"difficulty": "HARD",
			"par": 12,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 3, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false}
			]
		},
		{
			"name": "Choke Point",
			"difficulty": "EXPERT",
			"par": 13,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 1, "length": 4, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Hairpin",
			"difficulty": "EXPERT",
			"par": 13,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 5, "length": 3, "horizontal": false},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 3, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 4, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Wrong Turn",
			"difficulty": "EXPERT",
			"par": 14,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 3, "horizontal": false},
				{"row": 3, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Switchback",
			"difficulty": "EXPERT",
			"par": 14,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 0, "length": 3, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Overpass",
			"difficulty": "EXPERT",
			"par": 15,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 1, "length": 3, "horizontal": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Underpass",
			"difficulty": "EXPERT",
			"par": 15,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 0, "col": 5, "length": 3, "horizontal": false},
				{"row": 1, "col": 0, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 3, "horizontal": true},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 1, "col": 2, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Lane Change",
			"difficulty": "EXPERT",
			"par": 16,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 1, "col": 2, "length": 3, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Lockdown",
			"difficulty": "EXPERT",
			"par": 16,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 3, "length": 3, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 2, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 3, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 0, "length": 2, "horizontal": true},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Standstill",
			"difficulty": "EXPERT",
			"par": 17,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 1, "length": 3, "horizontal": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": false},
				{"row": 1, "col": 0, "length": 3, "horizontal": true},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 2, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Backfire",
			"difficulty": "EXPERT",
			"par": 17,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 3, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 2, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 3, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": true},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 1, "col": 2, "length": 3, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Cross Traffic",
			"difficulty": "MASTER",
			"par": 18,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 2, "length": 3, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 3, "col": 5, "length": 3, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 3, "horizontal": true},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Red Light",
			"difficulty": "MASTER",
			"par": 18,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 5, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 2, "col": 2, "length": 2, "horizontal": false},
				{"row": 3, "col": 3, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 3, "horizontal": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 0, "length": 3, "horizontal": true},
				{"row": 0, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Green Light",
			"difficulty": "MASTER",
			"par": 19,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 0, "length": 3, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 4, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 2, "col": 4, "length": 3, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Fast Lane",
			"difficulty": "MASTER",
			"par": 19,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 2, "length": 3, "horizontal": true},
				{"row": 1, "col": 2, "length": 4, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 3, "horizontal": true},
				{"row": 4, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 2, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": false},
				{"row": 2, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 1, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Exit Only",
			"difficulty": "MASTER",
			"par": 20,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 0, "col": 0, "length": 3, "horizontal": true},
				{"row": 3, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 0, "length": 3, "horizontal": true},
				{"row": 5, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 4, "col": 2, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 2, "col": 2, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "No Through Road",
			"difficulty": "MASTER",
			"par": 20,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 0, "col": 5, "length": 3, "horizontal": false},
				{"row": 0, "col": 0, "length": 3, "horizontal": true},
				{"row": 0, "col": 4, "length": 3, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Jammed",
			"difficulty": "MASTER",
			"par": 21,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 3, "horizontal": false},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 1, "length": 3, "horizontal": true},
				{"row": 3, "col": 4, "length": 2, "horizontal": true},
				{"row": 5, "col": 2, "length": 2, "horizontal": true},
				{"row": 0, "col": 5, "length": 3, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Sector Seven",
			"difficulty": "MASTER",
			"par": 21,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 1, "length": 2, "horizontal": true},
				{"row": 5, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 3, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 0, "col": 4, "length": 3, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": true},
				{"row": 3, "col": 1, "length": 2, "horizontal": false},
				{"row": 3, "col": 2, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Concrete Maze",
			"difficulty": "MASTER",
			"par": 22,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 2, "col": 5, "length": 3, "horizontal": false},
				{"row": 0, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 3, "col": 4, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "The Wedge",
			"difficulty": "MASTER",
			"par": 22,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 2, "length": 3, "horizontal": true},
				{"row": 5, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 3, "col": 5, "length": 3, "horizontal": false},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": false},
				{"row": 1, "col": 3, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Pressure Point",
			"difficulty": "MASTER",
			"par": 23,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 5, "length": 2, "horizontal": false},
				{"row": 5, "col": 3, "length": 3, "horizontal": true},
				{"row": 1, "col": 4, "length": 3, "horizontal": false},
				{"row": 1, "col": 2, "length": 2, "horizontal": false},
				{"row": 1, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 1, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 3, "horizontal": false},
				{"row": 1, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 0, "length": 3, "horizontal": true}
			]
		},
		{
			"name": "Labyrinth",
			"difficulty": "MASTER",
			"par": 25,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 3, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 5, "col": 2, "length": 3, "horizontal": true},
				{"row": 0, "col": 0, "length": 3, "horizontal": true},
				{"row": 2, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 3, "horizontal": false}
			]
		},
		{
			"name": "Iron Gate",
			"difficulty": "MASTER",
			"par": 25,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 4, "length": 2, "horizontal": true},
				{"row": 2, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 4, "col": 1, "length": 2, "horizontal": false},
				{"row": 2, "col": 2, "length": 2, "horizontal": false},
				{"row": 5, "col": 3, "length": 2, "horizontal": true},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 3, "horizontal": false}
			]
		},
		{
			"name": "Final Approach",
			"difficulty": "MASTER",
			"par": 26,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 2, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 3, "horizontal": true},
				{"row": 1, "col": 0, "length": 4, "horizontal": true},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 5, "col": 1, "length": 3, "horizontal": true},
				{"row": 3, "col": 5, "length": 3, "horizontal": false},
				{"row": 4, "col": 3, "length": 2, "horizontal": true},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 4, "col": 0, "length": 2, "horizontal": false},
				{"row": 0, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": true}
			]
		},
		{
			"name": "Endgame",
			"difficulty": "MASTER",
			"par": 27,
			"blocks": [
				{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
				{"row": 3, "col": 3, "length": 2, "horizontal": false},
				{"row": 5, "col": 2, "length": 2, "horizontal": true},
				{"row": 4, "col": 5, "length": 2, "horizontal": false},
				{"row": 0, "col": 4, "length": 2, "horizontal": true},
				{"row": 0, "col": 2, "length": 2, "horizontal": false},
				{"row": 2, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 3, "length": 2, "horizontal": false},
				{"row": 4, "col": 0, "length": 3, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": false},
				{"row": 3, "col": 0, "length": 2, "horizontal": true},
				{"row": 1, "col": 0, "length": 2, "horizontal": false}
			]
		},
		{
			"name": "Escape Velocity",
			"difficulty": "MASTER",
			"par": 29,
			"blocks": [
				{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
				{"row": 4, "col": 3, "length": 2, "horizontal": false},
				{"row": 0, "col": 0, "length": 2, "horizontal": true},
				{"row": 0, "col": 5, "length": 3, "horizontal": false},
				{"row": 3, "col": 1, "length": 3, "horizontal": true},
				{"row": 4, "col": 4, "length": 2, "horizontal": true},
				{"row": 1, "col": 3, "length": 2, "horizontal": false},
				{"row": 1, "col": 4, "length": 2, "horizontal": false},
				{"row": 0, "col": 2, "length": 3, "horizontal": false},
				{"row": 4, "col": 0, "length": 2, "horizontal": false}
			]
		},
	]
