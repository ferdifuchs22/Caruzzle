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
# The 8D sheets run E, NE, N, NW, W, SW, S, SE in row-major order, so [0,0] faces
# right (toward the exit) and [1,1] is its mirror facing left.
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
VEHICLES = {
    "civic": ("CIVIC TOPDOWN", "CIVIC"),
    "suv": ("SUV TOPDOWN", "SUV"),
    "bus": ("BUS TOPDOWN", "BUS"),
}


def frame(sheet: Image.Image, row: int, col: int) -> Image.Image:
    width = sheet.width // GRID
    height = sheet.height // GRID
    cell = sheet.crop((col * width, row * height, (col + 1) * width, (row + 1) * height))
    box = cell.getbbox()
    if box is None:
        raise ValueError("empty frame")
    return cell.crop(box)


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    written = 0
    for kind, (folder, token) in VEHICLES.items():
        colours = {"Red": "red"} if kind == "civic" else {
            name: slug for name, slug in COLOURS.items() if slug != "red"
        }
        for colour_folder, colour in colours.items():
            sheet_path = SOURCE / folder / colour_folder / f"{colour_folder}_{token}_CLEAN_8D_000-sheet.png"
            if not sheet_path.exists():
                print(f"missing: {sheet_path}")
                continue
            sheet = Image.open(sheet_path).convert("RGBA")
            for suffix, cell in (("h", HORIZONTAL_CELL), ("v", VERTICAL_CELL)):
                image = frame(sheet, *cell)
                target = OUTPUT / f"{kind}_{colour}_{suffix}.png"
                image.save(target)
                written += 1
    print(f"wrote {written} sprite frames to {OUTPUT}")


if __name__ == "__main__":
    main()
