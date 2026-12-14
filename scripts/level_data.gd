extends RefCounted

const BOARD_SIZE := 6

const RULE_CLASSIC := "classic"
const RULE_TAXI := "taxi"
const RULE_DUAL := "dual"

static func get_worlds() -> Array:
	return [
		{
			"id": "downtown",
			"name": "BUSY VILLAGE",
			"rule": "classic",
			"stars_required": 0,
			"levels": [
			{
				"name": "Opening Move",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Squeeze Play",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 4, "horizontal": true, "color": "green"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 0, "length": 4, "horizontal": true, "color": "white"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Crossroads",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Traffic Jam",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 0, "length": 4, "horizontal": true, "color": "white"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 0, "length": 4, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Bottleneck",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 3, "col": 2, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "green"},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Chain Reaction",
				"difficulty": "EASY",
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
				"name": "Gridlock",
				"difficulty": "EASY",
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
				"name": "Deadlock",
				"difficulty": "EASY",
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
				"name": "The Gauntlet",
				"difficulty": "EASY",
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
				"name": "Last Exit",
				"difficulty": "EASY",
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
				"name": "Back Alley",
				"difficulty": "EASY",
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
				"name": "Rush Hour",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": true},
					{"row": 0, "col": 3, "length": 3, "horizontal": true},
					{"row": 1, "col": 0, "length": 2, "horizontal": false},
					{"row": 1, "col": 4, "length": 3, "horizontal": false},
					{"row": 2, "col": 3, "length": 2, "horizontal": false},
					{"row": 3, "col": 2, "length": 2, "horizontal": false},
					{"row": 4, "col": 3, "length": 2, "horizontal": true},
					{"row": 4, "col": 5, "length": 2, "horizontal": false},
					{"row": 5, "col": 0, "length": 2, "horizontal": true},
					{"row": 5, "col": 2, "length": 2, "horizontal": true}
				]
			},
			{
				"name": "Side Street",
				"difficulty": "EASY",
				"par": 8,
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
					{"row": 1, "col": 0, "length": 2, "horizontal": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Detour",
				"difficulty": "EASY",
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
				"name": "One Way",
				"difficulty": "EASY",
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
				"name": "Slow Lane",
				"difficulty": "MEDIUM",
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
				"name": "Tailback",
				"difficulty": "MEDIUM",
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
				"name": "Merge Lane",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 0, "length": 4, "horizontal": true, "color": "green"},
					{"row": 4, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Pile Up",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Tight Turn",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 0, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Blind Corner",
				"difficulty": "MEDIUM",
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
				"difficulty": "MEDIUM",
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
				"difficulty": "MEDIUM",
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
				"difficulty": "MEDIUM",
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
				"difficulty": "MEDIUM",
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
				"difficulty": "MEDIUM",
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
				"difficulty": "MEDIUM",
				"par": 13,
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
					{"row": 3, "col": 1, "length": 2, "horizontal": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Switchback",
				"difficulty": "MEDIUM",
				"par": 13,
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
					{"row": 1, "col": 4, "length": 3, "horizontal": false},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Overpass",
				"difficulty": "MEDIUM",
				"par": 13,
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
					{"row": 0, "col": 5, "length": 2, "horizontal": false},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Underpass",
				"difficulty": "MEDIUM",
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
				"name": "Lane Change",
				"difficulty": "MEDIUM",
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
				"name": "Lockdown",
				"difficulty": "MEDIUM",
				"par": 14,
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
					{"row": 3, "col": 1, "length": 2, "horizontal": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Standstill",
				"difficulty": "MEDIUM",
				"par": 14,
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
					{"row": 1, "col": 4, "length": 3, "horizontal": false},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Backfire",
				"difficulty": "MEDIUM",
				"par": 14,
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
					{"row": 1, "col": 5, "length": 2, "horizontal": false},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Cross Traffic",
				"difficulty": "MEDIUM",
				"par": 14,
				"blocks": [
					{"row": 2, "col": 1, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false},
					{"row": 0, "col": 3, "length": 2, "horizontal": true},
					{"row": 1, "col": 1, "length": 2, "horizontal": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false},
					{"row": 1, "col": 4, "length": 3, "horizontal": false},
					{"row": 1, "col": 5, "length": 3, "horizontal": false},
					{"row": 3, "col": 1, "length": 2, "horizontal": false},
					{"row": 3, "col": 2, "length": 2, "horizontal": false},
					{"row": 4, "col": 0, "length": 2, "horizontal": false},
					{"row": 4, "col": 4, "length": 2, "horizontal": true},
					{"row": 5, "col": 1, "length": 2, "horizontal": true},
					{"row": 5, "col": 4, "length": 2, "horizontal": true}
				]
			},
			{
				"name": "Red Light",
				"difficulty": "HARD",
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
				"name": "Green Light",
				"difficulty": "HARD",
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
				"name": "Fast Lane",
				"difficulty": "HARD",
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
				"name": "Exit Only",
				"difficulty": "HARD",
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
				"name": "No Through Road",
				"difficulty": "HARD",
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
				"name": "Jammed",
				"difficulty": "HARD",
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
				"name": "Sector Seven",
				"difficulty": "HARD",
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
				"name": "Concrete Maze",
				"difficulty": "HARD",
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
				"name": "The Wedge",
				"difficulty": "HARD",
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
				"name": "Pressure Point",
				"difficulty": "HARD",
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
				"name": "Labyrinth",
				"difficulty": "HARD",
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
				"name": "Iron Gate",
				"difficulty": "HARD",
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
				"name": "Final Approach",
				"difficulty": "HARD",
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
				"name": "Endgame",
				"difficulty": "HARD",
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
				"name": "Escape Velocity",
				"difficulty": "HARD",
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
			]
		},
		{
			"id": "taxi",
			"name": "TRAFFIC TOWN",
			"rule": "taxi",
			"stars_required": 40,
			"levels": [
			{
				"name": "Hail",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 2, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Fare",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 0, "length": 3, "horizontal": true, "color": "white"},
					{"row": 5, "col": 0, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 0, "length": 4, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Dispatch",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Rank",
				"difficulty": "EASY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 1, "col": 4, "length": 3, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Cab Stand",
				"difficulty": "EASY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 0, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 4, "horizontal": true, "color": "white"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Meter",
				"difficulty": "EASY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 0, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Night Shift",
				"difficulty": "EASY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Short Cut",
				"difficulty": "EASY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "green"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Gridlock",
				"difficulty": "EASY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "white"},
					{"row": 3, "col": 2, "length": 3, "horizontal": false, "color": "green"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Fare War",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Detour",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 1, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 5, "col": 0, "length": 3, "horizontal": true, "color": "green"},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Rank Rush",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 1, "length": 4, "horizontal": true, "color": "white"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Yellow Line",
				"difficulty": "EASY",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Fender",
				"difficulty": "EASY",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Bumper",
				"difficulty": "EASY",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Traffic Jam",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "green"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 0, "length": 3, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Squeeze",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "green"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 4, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Cross Town",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 1, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 2, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Rush Hour",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "white"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "green"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Late Fare",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 0, "length": 4, "horizontal": true, "color": "green"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 1, "col": 4, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Switchback",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 1, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Side Street",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Alley",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 2, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Meter Run",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Long Haul",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 0, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 3, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Drop Off",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Pick Up",
				"difficulty": "MEDIUM",
				"par": 12,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "green"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Loop",
				"difficulty": "MEDIUM",
				"par": 12,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 4, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 1, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Back Lane",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 2, "length": 3, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Tight Turn",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "green"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Corner",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 2, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Terminal",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 1, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "green"},
					{"row": 4, "col": 2, "length": 4, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Curb",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Signal",
				"difficulty": "MEDIUM",
				"par": 14,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Blinker",
				"difficulty": "MEDIUM",
				"par": 14,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Handbrake",
				"difficulty": "HARD",
				"par": 15,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Horn",
				"difficulty": "HARD",
				"par": 16,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Meter Maid",
				"difficulty": "HARD",
				"par": 17,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Speeding",
				"difficulty": "HARD",
				"par": 17,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Right of Way",
				"difficulty": "HARD",
				"par": 17,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Free Ride",
				"difficulty": "HARD",
				"par": 18,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Night Owl",
				"difficulty": "HARD",
				"par": 19,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Double Park",
				"difficulty": "HARD",
				"par": 20,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Layover",
				"difficulty": "HARD",
				"par": 20,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Shift Change",
				"difficulty": "HARD",
				"par": 20,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Fleet",
				"difficulty": "HARD",
				"par": 20,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Depot",
				"difficulty": "HARD",
				"par": 21,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Dispatch Two",
				"difficulty": "HARD",
				"par": 21,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Last Call",
				"difficulty": "HARD",
				"par": 23,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "End of Shift",
				"difficulty": "HARD",
				"par": 23,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			]
		},
		{
			"id": "dual",
			"name": "CROWDED CITY",
			"rule": "dual",
			"stars_required": 90,
			"levels": [
			{
				"name": "Double Fare",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 1, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Two Way",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Twin Exit",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Both Ways",
				"difficulty": "EASY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Shared Rank",
				"difficulty": "EASY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Side Door",
				"difficulty": "EASY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Back Gate",
				"difficulty": "EASY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Corner Lot",
				"difficulty": "EASY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Underpass",
				"difficulty": "EASY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 0, "length": 4, "horizontal": true, "color": "green"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "green"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Two Doors",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Split Route",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Yard Exit",
				"difficulty": "EASY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Rear Lane",
				"difficulty": "EASY",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 4, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Far Side",
				"difficulty": "EASY",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Cross Traffic",
				"difficulty": "EASY",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 3, "horizontal": false, "color": "white"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Hand Off",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Double Back",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 4, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Run Around",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Split Shift",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Low Clearance",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Corner Turn",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Two Lanes",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Back Street",
				"difficulty": "MEDIUM",
				"par": 10,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 1, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 3, "length": 3, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Front Street",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "North Gate",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "South Gate",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "green"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "East Door",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "West Door",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Bay Door",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Loading Bay",
				"difficulty": "MEDIUM",
				"par": 11,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "green"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 1, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Service Road",
				"difficulty": "MEDIUM",
				"par": 12,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"},
					{"row": 4, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Toll Both",
				"difficulty": "MEDIUM",
				"par": 12,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Second Exit",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 3, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Chain Link",
				"difficulty": "MEDIUM",
				"par": 13,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Lock Up",
				"difficulty": "MEDIUM",
				"par": 14,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Grid Square",
				"difficulty": "HARD",
				"par": 15,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Short Hop",
				"difficulty": "HARD",
				"par": 15,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Long Way",
				"difficulty": "HARD",
				"par": 16,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Side Step",
				"difficulty": "HARD",
				"par": 17,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Double Time",
				"difficulty": "HARD",
				"par": 17,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Pair Up",
				"difficulty": "HARD",
				"par": 18,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Twin Lanes",
				"difficulty": "HARD",
				"par": 19,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Split Load",
				"difficulty": "HARD",
				"par": 19,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Split Fare",
				"difficulty": "HARD",
				"par": 20,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Back Out",
				"difficulty": "HARD",
				"par": 20,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Front Gate",
				"difficulty": "HARD",
				"par": 21,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Odd Turn",
				"difficulty": "HARD",
				"par": 21,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Tight Squeeze",
				"difficulty": "HARD",
				"par": 21,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Final Call",
				"difficulty": "HARD",
				"par": 21,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Both Out",
				"difficulty": "HARD",
				"par": 22,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			]
		},
	]
