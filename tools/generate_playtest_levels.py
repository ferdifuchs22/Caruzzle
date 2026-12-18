"""Generate the levels for all three worlds.

classic  drag any car any distance along its axis; the red Civic leaves through the
         right edge of the exit row.
taxi     normal cars drag as usual; a taxi only moves when tapped, and then it slides
         until something stops it.
dual     the taxi rule still applies, and two goal cars must escape: the red Civic
         out of the right edge and a blue Civic that starts vertical in the bottom
         exit column and leaves through the bottom wall.

Every level is verified by breadth-first search under its own rules, has a par of at
least MIN_PAR, and the picked sets climb in difficulty. No goal car starts with a clear
run to its exit: every one of them must take at least two moves to leave the level, so a
board cannot be solved by dragging a goal car straight out. The opening taxi levels are
generated so that at least one taxi must be tapped to solve them. No car other than a
goal car or a taxi may wear red, blue or yellow.

Run:  python tools/generate_playtest_levels.py [--workers=N]
"""

import json
import multiprocessing
import random
import re
import sys
from collections import deque
from pathlib import Path

SIZE = 6
EXIT_ROW = 2
BOTTOM_EXIT_COL = 4
LEVEL_FILE = Path(__file__).resolve().parent.parent / "scripts" / "level_data.gd"
OTHER_COLOURS = ["green", "magenta", "brown", "white"]

MIN_PAR = 5
MAX_PAR = 20

DOWNTOWN_COUNT = 50
TAXI_COUNT = 50
DUAL_COUNT = 50
TAXI_FEATURE_SLOTS = 10

POOL_TARGETS = {"classic": 40, "taxi": 700, "dual": 250}
REPLACED_DOWNTOWN_PARS = (5, 5)  # replacement board difficulty for the downtown head


def cells_of(block, anchor=None):
    anchor = (block["col"] if block["horizontal"] else block["row"]) if anchor is None else anchor
    if block["horizontal"]:
        return [(block["row"], anchor + k) for k in range(block["length"])]
    return [(anchor + k, block["col"]) for k in range(block["length"])]


def delivered(block, anchor):
    if not block.get("target"):
        return False
    if block["horizontal"]:
        return anchor + block["length"] >= SIZE
    if block["col"] != BOTTOM_EXIT_COL:
        return False
    return anchor + block["length"] - 1 >= SIZE - 1


def occupancy(blocks, state, gone):
    occupied = {}
    for index, block in enumerate(blocks):
        if index in gone:
            continue
        for cell in cells_of(block, state[index]):
            occupied[cell] = index
    return occupied


def free_run(blocks, state, index, sign, gone):
    occupied = occupancy(blocks, state, gone)
    block = blocks[index]
    own = set(cells_of(block, state[index]))
    anchor = state[index] + sign
    steps = 0
    while 0 <= anchor and anchor + block["length"] <= SIZE:
        probe = cells_of(block, anchor)
        if any(cell in occupied and cell not in own for cell in probe):
            return steps
        steps += 1
        anchor += sign
    return steps


def solved(blocks, state, gone):
    for index, block in enumerate(blocks):
        if block.get("target") and index not in gone and not delivered(block, state[index]):
            return False
    return True


def goal_leaves_at_once(blocks):
    """True when a goal car can reach its exit in a single drag from the opening board -
    the blue Civic of the dual world with a clear column under it, say. Such a car is no
    part of the puzzle, so boards like that are never kept."""
    state = tuple(b["col"] if b["horizontal"] else b["row"] for b in blocks)
    for index, block in enumerate(blocks):
        if not block.get("target"):
            continue
        run = free_run(blocks, state, index, 1, frozenset())
        if state[index] + run + block["length"] >= SIZE:
            return True
    return False


def new_deliveries(blocks, state, gone):
    return {index for index, block in enumerate(blocks)
            if index not in gone and delivered(block, state[index])}


def solve(blocks, allow_taxis=True, limit=200000):
    start = tuple(b["col"] if b["horizontal"] else b["row"] for b in blocks)
    start_gone = frozenset()
    if solved(blocks, start, start_gone):
        return 0
    queue = deque([(start, start_gone, 0)])
    seen = {(start, start_gone)}
    while queue:
        state, gone, depth = queue.popleft()
        for index, block in enumerate(blocks):
            if index in gone:
                continue
            if not allow_taxis and block.get("taxi"):
                continue
            for sign in (-1, 1):
                run = free_run(blocks, state, index, sign, gone)
                if run <= 0:
                    continue
                distances = [run] if block.get("taxi") else range(1, run + 1)
                for distance in distances:
                    nxt = list(state)
                    nxt[index] += sign * distance
                    nxt = tuple(nxt)
                    nxt_gone = frozenset(gone | new_deliveries(blocks, nxt, gone))
                    key = (nxt, nxt_gone)
                    if key in seen:
                        continue
                    seen.add(key)
                    if solved(blocks, nxt, nxt_gone):
                        return depth + 1
                    if len(seen) > limit:
                        return None
                    queue.append((nxt, nxt_gone, depth + 1))
    return None


def fits(occupied, block):
    return all(cell not in occupied for cell in cells_of(block))


def place(blocks, occupied, rng, length, horizontal, colour=None, taxi=False):
    for _ in range(120):
        if horizontal:
            row = rng.randrange(SIZE)
            col = rng.randrange(SIZE - length + 1)
        else:
            row = rng.randrange(SIZE - length + 1)
            col = rng.randrange(SIZE)
        block = {"row": row, "col": col, "length": length, "horizontal": horizontal}
        if colour:
            block["color"] = colour
        if taxi:
            block["taxi"] = True
        if not fits(occupied, block):
            continue
        blocks.append(block)
        occupied.update(cells_of(block))
        return True
    return False


def layout_classic(rng):
    target = {"row": EXIT_ROW, "col": 0, "length": 2, "horizontal": True, "target": True}
    blocks = [target]
    occupied = set(cells_of(target))
    for _ in range(rng.randint(6, 9)):
        place(blocks, occupied, rng, rng.choice([2, 2, 3, 4]), rng.random() < 0.5,
              colour=rng.choice(OTHER_COLOURS))
    return blocks


def layout_taxi(rng):
    target = {"row": EXIT_ROW, "col": 0, "length": 2, "horizontal": True, "target": True}
    blocks = [target]
    occupied = set(cells_of(target))
    for _ in range(rng.randint(1, 2)):
        place(blocks, occupied, rng, 2, rng.random() < 0.5, taxi=True)
    for _ in range(rng.randint(5, 9)):
        place(blocks, occupied, rng, rng.choice([2, 2, 3, 4]), rng.random() < 0.5,
              colour=rng.choice(OTHER_COLOURS))
    return blocks


def layout_dual(rng):
    red = {"row": EXIT_ROW, "col": 0, "length": 2, "horizontal": True, "target": True, "color": "red"}
    blue = {"row": rng.randint(0, 3), "col": BOTTOM_EXIT_COL, "length": 2, "horizontal": False,
            "target": True, "color": "blue"}
    blocks = [red, blue]
    occupied = set(cells_of(red)) | set(cells_of(blue))
    for _ in range(rng.randint(1, 2)):
        place(blocks, occupied, rng, 2, rng.random() < 0.5, taxi=True)
    for _ in range(rng.randint(4, 8)):
        place(blocks, occupied, rng, rng.choice([2, 2, 3, 4]), rng.random() < 0.5,
              colour=rng.choice(OTHER_COLOURS))
    return blocks


def signature(blocks):
    return tuple(sorted((b["row"], b["col"], b["length"], b["horizontal"],
                         b.get("taxi", False), b.get("target", False), b.get("color", ""))
                        for b in blocks))


LAYOUTS = {"classic": layout_classic, "taxi": layout_taxi, "dual": layout_dual}


def _collect_batch(job):
    layout_name, seed, attempts, low, high, need_taxi = job
    layout_fn = LAYOUTS[layout_name]
    rng = random.Random(seed)
    found = []
    for _ in range(attempts):
        blocks = layout_fn(rng)
        if goal_leaves_at_once(blocks):
            continue
        par = solve(blocks)
        if par is None or par < low or par > high:
            continue
        if need_taxi and solve(blocks, allow_taxis=False) is not None:
            continue
        found.append((par, blocks))
    return found


def collect(layout_name, target, workers, batch=16, low=MIN_PAR, high=MAX_PAR,
            need_taxi=False, cache_name=None):
    cache = Path(__file__).resolve().parent / f".pool_play_{cache_name or layout_name}.json"
    found = {}
    if cache.exists():
        for par, blocks in json.loads(cache.read_text()):
            if low <= par <= high:
                found[signature(blocks)] = (par, blocks)
        print(f"  {layout_name}: resuming with {len(found)} cached boards", flush=True)

    seed = 1000 + len(found) * 7919
    with multiprocessing.Pool(workers) as pool:
        while len(found) < target:
            jobs = [(layout_name, seed + index * 104729, batch, low, high, need_taxi)
                    for index in range(workers * 2)]
            seed += len(jobs) * 104729
            added = 0
            for result in pool.imap_unordered(_collect_batch, jobs):
                for par, blocks in result:
                    key = signature(blocks)
                    if key in found:
                        continue
                    found[key] = (par, blocks)
                    added += 1
            cache.write_text(json.dumps(list(found.values())))
            print(f"  {layout_name}: {len(found)} / {target} boards (+{added})", flush=True)

    return sorted(found.values(), key=lambda item: (item[0], signature(item[1])))


def spread(ordered, count, head=(), low=MIN_PAR):
    """Pick `count` boards climbing in par; `head` boards go first, unchanged.

    Levels are spread evenly across the difficulty buckets the pool can support, so
    each par is used about as often as the pool allows instead of drowning in the
    many easy boards a random search produces.
    """
    used = {signature(blocks) for _, blocks in head}
    buckets = {}
    for par, blocks in ordered:
        if signature(blocks) in used or par < low:
            continue
        buckets.setdefault(par, []).append((par, blocks))

    picked = list(head)
    last = picked[-1][0] if picked else low
    wanted = count - len(picked)
    if wanted <= 0:
        return picked

    pars = sorted(par for par in buckets if par >= last and buckets[par])
    counts = {par: 0 for par in pars}
    taken = 0
    while taken < wanted:
        progressed = False
        for par in pars:
            if taken >= wanted:
                break
            if counts[par] < len(buckets[par]):
                counts[par] += 1
                taken += 1
                progressed = True
        if not progressed:
            raise SystemExit(f"pool ran out with {len(picked) + taken} of {count} levels")

    for par in pars:
        for _ in range(counts[par]):
            picked.append(buckets[par].pop(0))
    return picked


def block_text(block, indent="\t\t\t\t"):
    parts = ['"row": %d' % block["row"], '"col": %d' % block["col"],
             '"length": %d' % block["length"],
             '"horizontal": %s' % ("true" if block["horizontal"] else "false")]
    if block.get("target"):
        parts.append('"target": true')
    if block.get("taxi"):
        parts.append('"taxi": true')
    if block.get("color"):
        parts.append('"color": "%s"' % block["color"])
    return indent + "{" + ", ".join(parts) + "}"


def difficulty(par):
    if par <= 5:
        return "EASY"
    if par <= 8:
        return "TRICKY"
    if par <= 12:
        return "HARD"
    return "EXPERT"


LEVEL_INDENT = "\t\t\t"
DOWNTOWN_INDENT = "\t\t\t"


def level_entry(name, par, blocks, indent=LEVEL_INDENT, block_indent=None):
    inner = indent + "\t"
    cells = block_indent or (indent + "\t\t")
    return "\n".join([
        indent + "{",
        f'{inner}"name": "{name}",',
        f'{inner}"difficulty": "{difficulty(par)}",',
        f'{inner}"par": {par},',
        f'{inner}"blocks": [',
        ",\n".join(block_text(block, cells) for block in blocks),
        inner + "]",
        indent + "}",
    ])


def emit(world_id, name, rule, stars, levels, names):
    lines = ["\t\t{",
             f'\t\t\t"id": "{world_id}",',
             f'\t\t\t"name": "{name}",',
             f'\t\t\t"rule": "{rule}",',
             f'\t\t\t"stars_required": {stars},',
             '\t\t\t"levels": [']
    for index, (par, blocks) in enumerate(levels):
        lines.append(level_entry(names[index], par, blocks) + ",")
    lines.append("\t\t\t]")
    lines.append("\t\t},")
    return "\n".join(lines)


TAXI_NAMES = [
    "Hail", "Fare", "Dispatch", "Rank", "Cab Stand", "Meter", "Night Shift",
    "Short Cut", "Gridlock", "Fare War", "Detour", "Rank Rush", "Yellow Line",
    "Fender", "Bumper", "Traffic Jam", "Squeeze", "Cross Town", "Rush Hour",
    "Late Fare", "Switchback", "Side Street", "Alley", "Meter Run", "Long Haul",
    "Drop Off", "Pick Up", "Loop", "Back Lane", "Tight Turn", "Corner",
    "Terminal", "Curb", "Signal", "Blinker", "Handbrake", "Horn", "Meter Maid",
    "Speeding", "Right of Way", "Free Ride", "Night Owl", "Double Park",
    "Layover", "Shift Change", "Fleet", "Depot", "Dispatch Two", "Last Call",
    "End of Shift",
]

DUAL_NAMES = [
    "Double Fare", "Two Way", "Twin Exit", "Both Ways", "Shared Rank",
    "Side Door", "Back Gate", "Corner Lot", "Underpass", "Two Doors",
    "Split Route", "Yard Exit", "Rear Lane", "Far Side", "Cross Traffic",
    "Hand Off", "Double Back", "Run Around", "Split Shift", "Low Clearance",
    "Corner Turn", "Two Lanes", "Back Street", "Front Street", "North Gate",
    "South Gate", "East Door", "West Door", "Bay Door", "Loading Bay",
    "Service Road", "Toll Both", "Second Exit", "Chain Link", "Lock Up",
    "Grid Square", "Short Hop", "Long Way", "Side Step", "Double Time",
    "Pair Up", "Twin Lanes", "Split Load", "Split Fare", "Back Out",
    "Front Gate", "Odd Turn", "Tight Squeeze", "Final Call", "Both Out",
]

DOWNTOWN_NAMES = ["Opening Move", "First Turn", "Side Street", "Crosswalk",
                  "Lane Change", "Junction"]

DOWNTOWN_TRAILER = "\t\t\t]\n\t\t},\n"
DOWNTOWN_BLOCK = re.compile(
    r'\{"row": (\d+), "col": (\d+), "length": (\d+), "horizontal": (true|false)([^}]*)\}'
)
DOWNTOWN_LEVEL = re.compile(
    r'"name": "([^"]+)",\s*"difficulty": "[^"]+",\s*"par": (\d+),\s*"blocks": \[(.*?)\n\s*\]\n',
    re.S,
)


def read_downtown(existing):
    """Parse DOWNTOWN into its world header and a list of levels."""
    start = existing.index('\t\t{\n\t\t\t"id": "downtown"')
    end = existing.index('\t\t{\n\t\t\t"id": "taxi"')
    section = existing[start:end]
    header = section[: section.index('"levels": [')] + '"levels": [\n'
    entries = []
    for match in DOWNTOWN_LEVEL.finditer(section):
        blocks = []
        for found in DOWNTOWN_BLOCK.finditer(match.group(3)):
            block = {"row": int(found.group(1)), "col": int(found.group(2)),
                     "length": int(found.group(3)), "horizontal": found.group(4) == "true"}
            flags = found.group(5)
            if '"target": true' in flags:
                block["target"] = True
            if '"taxi": true' in flags:
                block["taxi"] = True
            colour = re.search(r'"color": "(\w+)"', flags)
            if colour:
                block["color"] = colour.group(1)
            blocks.append(block)
        entries.append({"name": match.group(1), "par": int(match.group(2)), "blocks": blocks})
    if len(entries) != DOWNTOWN_COUNT:
        raise SystemExit(f"parsed {len(entries)} of {DOWNTOWN_COUNT} DOWNTOWN levels")
    return header, entries


def rebuild_downtown(header, entries):
    body = "".join(
        level_entry(entry["name"], entry["par"], entry["blocks"],
                    DOWNTOWN_INDENT, DOWNTOWN_INDENT + "\t\t") + ",\n"
        for entry in entries
    )
    return header + body + DOWNTOWN_TRAILER


def main():
    workers = multiprocessing.cpu_count()
    for argument in sys.argv[1:]:
        if argument.startswith("--workers="):
            workers = max(1, int(argument.split("=", 1)[1]))
    print(f"using {workers} workers", flush=True)

    existing = LEVEL_FILE.read_text(encoding="utf-8")
    prefix, entries = read_downtown(existing)

    cheap = [index for index, entry in enumerate(entries) if entry["par"] < MIN_PAR]
    print(f"  downtown: replacing {len(cheap)} level(s) below par {MIN_PAR}", flush=True)

    classic = collect("classic", POOL_TARGETS["classic"], workers,
                      low=REPLACED_DOWNTOWN_PARS[0], high=REPLACED_DOWNTOWN_PARS[1])
    head = classic[:len(cheap)]
    if len(head) < len(cheap):
        raise SystemExit(f"only found {len(head)} of {len(cheap)} easy classic boards")
    for slot, (par, blocks) in zip(cheap, head):
        entries[slot]["par"] = par
        entries[slot]["blocks"] = blocks

    feature = collect("taxi", TAXI_FEATURE_SLOTS, workers, need_taxi=True,
                      cache_name="taxi_feature")
    taxi_pool = collect("taxi", POOL_TARGETS["taxi"], workers)
    taxi_head = feature[:TAXI_FEATURE_SLOTS]
    taxi = spread(taxi_pool, TAXI_COUNT, head=taxi_head)
    dual_pool = collect("dual", POOL_TARGETS["dual"], workers)
    dual = spread(dual_pool, DUAL_COUNT)

    print("taxi pars:", [par for par, _ in taxi], flush=True)
    print("dual pars:", [par for par, _ in dual], flush=True)
    print("town head pars:", [par for par, _ in head], flush=True)

    body = "\n".join([
        "extends RefCounted",
        "",
        "const BOARD_SIZE := 6",
        "",
        'const RULE_CLASSIC := "classic"',
        'const RULE_TAXI := "taxi"',
        'const RULE_DUAL := "dual"',
        "",
        "static func get_worlds() -> Array:",
        "\treturn [",
        rebuild_downtown(prefix, entries).rstrip(),
        emit("taxi", "TAXI RANK", "taxi", 40, taxi, TAXI_NAMES),
        emit("dual", "TWO EXITS", "dual", 90, dual, DUAL_NAMES),
        "\t]",
    ]) + "\n"
    LEVEL_FILE.write_text(body, encoding="utf-8")
    print("wrote", LEVEL_FILE)


if __name__ == "__main__":
    main()
