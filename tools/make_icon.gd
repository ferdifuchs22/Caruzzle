extends SceneTree

## Composes the app icon - the game's own red Civic standing in the middle of a street - from
## the same palette the level screen uses, so the icon matches the game it opens. Run it with:
##
##     godot --headless --path . --script res://tools/make_icon.gd
##
## It writes `assets/sprites/branding/app_icon.png`, which `project.godot` names as the icon.
const SIZE := 1024
## The meadow the street runs through, the kerbs that edge it, and the asphalt between them.
const VERGE := 140
const KERB := 24
## The dashed lane lines above and below the car, and the car itself, doubled whole so its
## pixels stay square.
const LANE_THICK := 26
const LANE_DASH := 128
const LANE_GAP := 80
const LANE_COUNT := 5
const LANE_TOP := 240
const CAR_SCALE := 12

const GRASS := Color("#38b764")
const ASPHALT := Color("#333c57")
const KERB_RED := Color("#b13e53")
const LANE := Color("#e6ecf5")
const CAR := "res://assets/sprites/vehicles/civic_red_h.png"
const OUT := "res://assets/sprites/branding/app_icon.png"

func _initialize() -> void:
	_build()
	quit()

func _build() -> void:
	var icon := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	icon.fill(GRASS)
	var road := Rect2i(0, VERGE, SIZE, SIZE - VERGE * 2)
	icon.fill_rect(road, ASPHALT)
	icon.fill_rect(Rect2i(0, road.position.y, SIZE, KERB), KERB_RED)
	icon.fill_rect(Rect2i(0, road.end.y - KERB, SIZE, KERB), KERB_RED)
	var dashes := LANE_COUNT * LANE_DASH + (LANE_COUNT - 1) * LANE_GAP
	for lane in [LANE_TOP, SIZE - LANE_TOP - LANE_THICK]:
		for dash in range(LANE_COUNT):
			@warning_ignore("integer_division")
			icon.fill_rect(Rect2i((SIZE - dashes) / 2 + dash * (LANE_DASH + LANE_GAP), int(lane), LANE_DASH, LANE_THICK), LANE)
	var car := Image.load_from_file(ProjectSettings.globalize_path(CAR))
	car.convert(Image.FORMAT_RGBA8)
	car.resize(car.get_width() * CAR_SCALE, car.get_height() * CAR_SCALE, Image.INTERPOLATE_NEAREST)
	@warning_ignore("integer_division")
	var at := (Vector2i(SIZE, SIZE) - car.get_size()) / 2
	icon.blend_rect(car, Rect2i(Vector2i.ZERO, car.get_size()), at)
	var error := icon.save_png(ProjectSettings.globalize_path(OUT))
	print("app icon %dx%d, car %dx%d at %s (%s)" % [SIZE, SIZE, car.get_width(), car.get_height(), at, error_string(error)])
