"""Extract the frames Caruzzle uses from the MinZiin top-down vehicle pack.

Source pack: "Topdown Cars" by @MinZiin_ (https://minzinn.itch.io/),
licensed CC BY 4.0. Only the frames the game needs are copied into
assets/sprites/vehicles so the project stays small.

Each *_8D_* sheet is a 3x3 grid of 8 directions (the last cell is empty), ordered
E, NE, N, NW, W, SW, S, SE:
  [0,0] faces right -> used for horizontal blocks (the exit is on the right)
  [0,2] faces the viewer (down) -> used for vertical blocks

Run:  python tools/extract_vehicle_sprites.py
"""

from pathlib import Path

from PIL import Image

SOURCE = Path(r"C:\Users\ferdi\Documents\Sprites\Caruzzle\Cars")
OUTPUT = Path(__file__).resolve().parent.parent / "assets" / "sprites" / "vehicles"

GRID = 3
HORIZONTAL_CELL = (0, 0)
VERTICAL_CELL = (0, 2)

COLOURS = {
    "White": "white",
    "Blue": "blue",
    "Green": "green",
    "Yellow": "yellow",
    "Magenta": "magenta",
    "Brown": "brown",
    "Red": "red",
}

# kind -> (folder, token, colours)
# The Civics are the goal cars (red and blue), the taxi is yellow. Everything else
# has to stay clear of those three colours so the rules read at a glance.
VEHICLES = {
    "civic": ("CIVIC TOPDOWN", "CIVIC", ["Red", "Blue"]),
    "suv": ("SUV TOPDOWN", "SUV", ["Green", "Magenta", "Brown", "White"]),
    "bus": ("BUS TOPDOWN", "BUS", ["Green", "Magenta", "Brown", "White"]),
}
TAXI = ("TAXI TOPDOWN/ALL DIRECTION", "TAXI", "TAXI_CLEAN_8D0000-sheet.png", "yellow")


def frame(sheet: Image.Image, row: int, col: int) -> Image.Image:
    width = sheet.width // GRID
    height = sheet.height // GRID
    cell = sheet.crop((col * width, row * height, (col + 1) * width, (row + 1) * height))
    box = cell.getbbox()
    if box is None:
        raise ValueError("empty frame")
    return cell.crop(box)


def save_frames(sheet: Image.Image, key: str, written: int) -> int:
    for suffix, cell in (("h", HORIZONTAL_CELL), ("v", VERTICAL_CELL)):
        image = frame(sheet, *cell)
        image.save(OUTPUT / f"{key}_{suffix}.png")
        written += 1
    return written


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    written = 0
    for kind, (folder, token, colour_folders) in VEHICLES.items():
        for colour_folder in colour_folders:
            colour = COLOURS[colour_folder]
            sheet_path = SOURCE / folder / colour_folder / f"{colour_folder}_{token}_CLEAN_8D_000-sheet.png"
            if not sheet_path.exists():
                print(f"missing: {sheet_path}")
                continue
            written = save_frames(Image.open(sheet_path).convert("RGBA"), f"{kind}_{colour}", written)

    folder, _token, file_name, colour = TAXI
    sheet_path = SOURCE / folder / file_name
    if sheet_path.exists():
        written = save_frames(Image.open(sheet_path).convert("RGBA"), f"taxi_{colour}", written)
    else:
        print(f"missing: {sheet_path}")
    print(f"wrote {written} sprite frames to {OUTPUT}")


if __name__ == "__main__":
    main()