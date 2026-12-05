extends RefCounted

const BOARD_SIZE := 6

const RULE_CLASSIC := "classic"
const RULE_TAXI := "taxi"
const RULE_DUAL := "dual"

static func get_worlds() -> Array:
	return [
		{
			"id": "downtown",
			"name": "DOWNTOWN",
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
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 2, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 1, "length": 3, "horizontal": false, "color": "white"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
				"difficulty": "EXPERT",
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
		},
		{
			"id": "taxi",
			"name": "TAXI RANK",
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
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 3, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Cab Stand",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 0, "length": 3, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Meter",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 0, "length": 3, "horizontal": true, "color": "white"},
					{"row": 1, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 2, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Night Shift",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Short Cut",
				"difficulty": "TRICKY",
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
				"name": "Gridlock",
				"difficulty": "TRICKY",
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
				"name": "Fare War",
				"difficulty": "TRICKY",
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
				"name": "Detour",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 1, "col": 5, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 4, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Rank Rush",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 4, "col": 0, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Yellow Line",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Fender",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "green"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Bumper",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 3, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "color": "green"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "green"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Traffic Jam",
				"difficulty": "TRICKY",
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
				"name": "Squeeze",
				"difficulty": "TRICKY",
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
				"name": "Cross Town",
				"difficulty": "TRICKY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "white"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Rush Hour",
				"difficulty": "TRICKY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Late Fare",
				"difficulty": "TRICKY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 0, "length": 4, "horizontal": true, "color": "white"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 2, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Switchback",
				"difficulty": "TRICKY",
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
				"name": "Side Street",
				"difficulty": "TRICKY",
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
				"name": "Alley",
				"difficulty": "TRICKY",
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
				"name": "Meter Run",
				"difficulty": "TRICKY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 2, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 4, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Long Haul",
				"difficulty": "TRICKY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "green"},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "green"},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Drop Off",
				"difficulty": "HARD",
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
				"name": "Pick Up",
				"difficulty": "HARD",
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
				"name": "Loop",
				"difficulty": "HARD",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 5, "col": 2, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 3, "col": 3, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "green"}
				]
			},
			{
				"name": "Back Lane",
				"difficulty": "HARD",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "color": "white"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "green"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Tight Turn",
				"difficulty": "HARD",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 2, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "white"},
					{"row": 4, "col": 4, "length": 2, "horizontal": false, "color": "green"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Corner",
				"difficulty": "HARD",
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
				"name": "Terminal",
				"difficulty": "HARD",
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
				"name": "Curb",
				"difficulty": "HARD",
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
				"name": "Signal",
				"difficulty": "HARD",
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
				"name": "Blinker",
				"difficulty": "HARD",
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
				"name": "Handbrake",
				"difficulty": "HARD",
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
				"name": "Horn",
				"difficulty": "HARD",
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
				"name": "Meter Maid",
				"difficulty": "HARD",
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
				"name": "Speeding",
				"difficulty": "HARD",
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
				"name": "Right of Way",
				"difficulty": "HARD",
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
				"name": "Free Ride",
				"difficulty": "HARD",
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
				"name": "Night Owl",
				"difficulty": "EXPERT",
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
				"name": "Double Park",
				"difficulty": "EXPERT",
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
				"name": "Layover",
				"difficulty": "EXPERT",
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
				"name": "Shift Change",
				"difficulty": "EXPERT",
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
				"name": "Fleet",
				"difficulty": "EXPERT",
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
				"name": "Depot",
				"difficulty": "EXPERT",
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
				"name": "Dispatch Two",
				"difficulty": "EXPERT",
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
				"name": "Last Call",
				"difficulty": "EXPERT",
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
				"name": "End of Shift",
				"difficulty": "EXPERT",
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
			]
		},
		{
			"id": "dual",
			"name": "TWO EXITS",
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
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 2, "length": 4, "horizontal": true, "color": "green"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Shared Rank",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 3, "col": 3, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 5, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "green"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Side Door",
				"difficulty": "EASY",
				"par": 5,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 5, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 3, "length": 3, "horizontal": false, "color": "brown"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Back Gate",
				"difficulty": "TRICKY",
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
				"name": "Corner Lot",
				"difficulty": "TRICKY",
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
				"name": "Underpass",
				"difficulty": "TRICKY",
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
				"name": "Two Doors",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 1, "length": 4, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Split Route",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 1, "length": 2, "horizontal": true, "color": "green"},
					{"row": 3, "col": 3, "length": 2, "horizontal": false, "color": "brown"}
				]
			},
			{
				"name": "Yard Exit",
				"difficulty": "TRICKY",
				"par": 6,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 3, "length": 3, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "white"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 4, "col": 0, "length": 2, "horizontal": false, "color": "white"}
				]
			},
			{
				"name": "Rear Lane",
				"difficulty": "TRICKY",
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
				"name": "Far Side",
				"difficulty": "TRICKY",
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
				"name": "Cross Traffic",
				"difficulty": "TRICKY",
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
				"name": "Hand Off",
				"difficulty": "TRICKY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 2, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"},
					{"row": 1, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 0, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 0, "length": 4, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Double Back",
				"difficulty": "TRICKY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 3, "length": 2, "horizontal": false, "taxi": true},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 2, "col": 2, "length": 3, "horizontal": false, "color": "green"},
					{"row": 5, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 3, "length": 2, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Run Around",
				"difficulty": "TRICKY",
				"par": 7,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 2, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 4, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 1, "col": 1, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 2, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Split Shift",
				"difficulty": "TRICKY",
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
				"name": "Low Clearance",
				"difficulty": "TRICKY",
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
				"name": "Corner Turn",
				"difficulty": "TRICKY",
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
				"name": "Two Lanes",
				"difficulty": "TRICKY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 4, "col": 2, "length": 2, "horizontal": true, "color": "green"},
					{"row": 1, "col": 2, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 5, "col": 0, "length": 4, "horizontal": true, "color": "magenta"},
					{"row": 3, "col": 2, "length": 4, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 3, "horizontal": true, "color": "white"}
				]
			},
			{
				"name": "Back Street",
				"difficulty": "TRICKY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 1, "col": 1, "length": 2, "horizontal": true, "taxi": true},
					{"row": 2, "col": 5, "length": 2, "horizontal": false, "taxi": true},
					{"row": 3, "col": 1, "length": 3, "horizontal": true, "color": "magenta"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 4, "col": 5, "length": 2, "horizontal": false, "color": "white"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 4, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 0, "length": 2, "horizontal": true, "color": "green"},
					{"row": 0, "col": 0, "length": 4, "horizontal": true, "color": "brown"}
				]
			},
			{
				"name": "Front Street",
				"difficulty": "TRICKY",
				"par": 8,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 2, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": false, "taxi": true},
					{"row": 1, "col": 2, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 4, "horizontal": true, "color": "white"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "white"},
					{"row": 3, "col": 0, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 3, "length": 2, "horizontal": false, "color": "brown"},
					{"row": 1, "col": 5, "length": 2, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "North Gate",
				"difficulty": "HARD",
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
				"name": "South Gate",
				"difficulty": "HARD",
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
				"name": "East Door",
				"difficulty": "HARD",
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
				"name": "West Door",
				"difficulty": "HARD",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 0, "length": 2, "horizontal": true, "taxi": true},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 0, "col": 4, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 3, "col": 2, "length": 3, "horizontal": false, "color": "magenta"},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "color": "magenta"},
					{"row": 0, "col": 0, "length": 4, "horizontal": true, "color": "green"},
					{"row": 1, "col": 0, "length": 3, "horizontal": true, "color": "magenta"}
				]
			},
			{
				"name": "Bay Door",
				"difficulty": "HARD",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 1, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 5, "col": 3, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 4, "length": 2, "horizontal": true, "taxi": true},
					{"row": 4, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "brown"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "green"},
					{"row": 3, "col": 0, "length": 3, "horizontal": false, "color": "green"}
				]
			},
			{
				"name": "Loading Bay",
				"difficulty": "HARD",
				"par": 9,
				"blocks": [
					{"row": 2, "col": 0, "length": 2, "horizontal": true, "target": true, "color": "red"},
					{"row": 3, "col": 4, "length": 2, "horizontal": false, "target": true, "color": "blue"},
					{"row": 3, "col": 0, "length": 2, "horizontal": false, "taxi": true},
					{"row": 0, "col": 1, "length": 2, "horizontal": true, "color": "white"},
					{"row": 4, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 2, "col": 2, "length": 2, "horizontal": false, "color": "magenta"},
					{"row": 0, "col": 5, "length": 2, "horizontal": false, "color": "green"},
					{"row": 1, "col": 3, "length": 3, "horizontal": false, "color": "white"},
					{"row": 5, "col": 1, "length": 3, "horizontal": true, "color": "white"},
					{"row": 0, "col": 4, "length": 2, "horizontal": false, "color": "magenta"}
				]
			},
			{
				"name": "Service Road",
				"difficulty": "HARD",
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
				"name": "Toll Both",
				"difficulty": "HARD",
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
				"name": "Second Exit",
				"difficulty": "HARD",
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
				"name": "Chain Link",
				"difficulty": "HARD",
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
				"name": "Lock Up",
				"difficulty": "HARD",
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
				"name": "Grid Square",
				"difficulty": "HARD",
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
				"name": "Short Hop",
				"difficulty": "HARD",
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
				"name": "Long Way",
				"difficulty": "HARD",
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
				"name": "Side Step",
				"difficulty": "HARD",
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
				"name": "Double Time",
				"difficulty": "HARD",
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
				"name": "Pair Up",
				"difficulty": "HARD",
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
				"name": "Twin Lanes",
				"difficulty": "HARD",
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
				"name": "Split Load",
				"difficulty": "HARD",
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
				"name": "Split Fare",
				"difficulty": "HARD",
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
				"name": "Back Out",
				"difficulty": "EXPERT",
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
				"name": "Front Gate",
				"difficulty": "EXPERT",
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
				"name": "Odd Turn",
				"difficulty": "EXPERT",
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
				"name": "Tight Squeeze",
				"difficulty": "EXPERT",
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
				"name": "Final Call",
				"difficulty": "EXPERT",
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
				"name": "Both Out",
				"difficulty": "EXPERT",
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
			]
		},
	]
