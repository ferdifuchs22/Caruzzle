"""Match the three worlds' difficulty curves.

Each world is built from the same shape: an easy run, a medium run and a hard run, so a
player who has cleared level 20 of one world meets much the same difficulty as on level 20
of another. Boards are taken from the levels already in `scripts/level_data.gd` and from the
pools the old generator left behind; a board where a goal car could leave in a single drag is
never taken (`goal_leaves_at_once`). Where a band has too few boards, one is grown to fit it
- a car at a time, every step verified by breadth-first search - so the extra difficulty is
real and not just a bigger number.

    python tools/match_level_curves.py --minutes=20          # fill the cache, report
    python tools/match_level_curves.py --minutes=20 --write   # ... and rewrite the levels
    python tools/match_level_curves.py --report               # what is on hand, no work

The growing is the slow part and is cached in `tools/.pool_curve.json`: stop it whenever you
like, start it again, and it carries on from the boards it already has. When it has written
the levels, run the game's own validator over them:

    godot --headless --path . --script res://tests/validate_levels.gd
"""

import importlib.util
import json
import multiprocessing
import random
import re
import sys
import time
from pathlib import Path

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parent
LEVEL_FILE = ROOT / "scripts" / "level_data.gd"
CACHE = TOOLS / ".pool_curve.json"

spec = importlib.util.spec_from_file_location("gen", TOOLS / "generate_playtest_levels.py")
gen = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gen)

## The three bands a world is built from: (name, lowest par, highest par, levels wanted).
## Fifty levels in all, easiest first, so the curve climbs the same way in every world.
BANDS = [
    ("easy", 5, 9, 15),
    ("medium", 10, 14, 20),
    ("hard", 15, 25, 15),
]
## No board is ever given more cars than this, however hard it is being pushed.
MAX_CARS = 14
## How many seeds one band's growth gets per round, and how long each job may run.
SEEDS_PER_BAND = 6
JOB_SECONDS = 60.0

WORLD_RE = re.compile(r'\t\t\{\n\t\t\t"id": "(\w+)",\n\t\t\t"name": "([^"]+)",\n'
                      r'\t\t\t"rule": "(\w+)",\n\t\t\t"stars_required": (\d+),\n'
                      r'\t\t\t"levels": \[(.*?)\n\t\t\t\]', re.S)


def read_worlds(text):
    worlds = []
    for match in WORLD_RE.finditer(text):
        levels = []
        for level in gen.DOWNTOWN_LEVEL.finditer(match.group(5)):
            blocks = []
            for found in gen.DOWNTOWN_BLOCK.finditer(level.group(3)):
                block = {"row": int(found.group(1)), "col": int(found.group(2)),
                         "length": int(found.group(3)),
                         "horizontal": found.group(4) == "true"}
                flags = found.group(5)
                if '"target": true' in flags:
                    block["target"] = True
                if '"taxi": true' in flags:
                    block["taxi"] = True
                colour = re.search(r'"color": "(\w+)"', flags)
                if colour:
                    block["color"] = colour.group(1)
                blocks.append(block)
            levels.append({"name": level.group(1), "par": int(level.group(2)),
                           "blocks": blocks})
        worlds.append({"id": match.group(1), "name": match.group(2), "rule": match.group(3),
                       "stars": int(match.group(4)), "levels": levels})
    if len(worlds) != 3:
        raise SystemExit(f"parsed {len(worlds)} worlds of 3 from {LEVEL_FILE}")
    return worlds


def band_limits(name):
    for band, low, high, wanted in BANDS:
        if band == name:
            return low, high, wanted
    raise SystemExit(f"no band called {name}")


def band_of(par):
    for band, low, high, _ in BANDS:
        if low <= par <= high:
            return band
    return None


def difficulty(par):
    """The label written into the level data, naming the band the par falls in."""
    band = band_of(par)
    return band.upper() if band else "EXPERT"


## level_data.gd is written with the generator's own layout, banded by difficulty.
gen.difficulty = difficulty


def loads_cache():
    if CACHE.exists():
        try:
            return json.loads(CACHE.read_text())
        except json.JSONDecodeError:
            print("  cache is unreadable, starting again", flush=True)
    return {}


def inside(blocks):
    """True when every car of the board is wholly on the grid."""
    for block in blocks:
        if block["horizontal"]:
            if block["col"] + block["length"] > gen.SIZE:
                return False
        elif block["row"] + block["length"] > gen.SIZE:
            return False
        if block["row"] >= gen.SIZE or block["col"] >= gen.SIZE:
            return False
    return True


## Two boards of one world may share no more than this many blocks (ignoring colours) or
## they read as the same puzzle twice - the boards grown from one seed differ by a car or two
## and were flooding the hard end of a world with near-copies.
SIMILAR_SHARED = 7


def shape(blocks):
    return frozenset(
        (b["row"], b["col"], b["length"], bool(b["horizontal"]),
         "target" if b.get("target") else ("taxi" if b.get("taxi") else "car"))
        for b in blocks)


def near_copy(candidate, shapes):
    return any(len(candidate & other) > SIMILAR_SHARED for other in shapes)


def unique(boards):
    seen = set()
    shapes = []
    out = []
    for blocks in boards:
        if not inside(blocks):
            continue
        key = gen.signature(blocks)
        if key in seen:
            continue
        board_shape = shape(blocks)
        if near_copy(board_shape, shapes):
            continue
        seen.add(key)
        shapes.append(board_shape)
        out.append(blocks)
    return out


def saves_cache(cache):
    clean = {rule: {par: unique(boards) for par, boards in pars.items()}
             for rule, pars in cache.items()}
    CACHE.write_text(json.dumps(clean))


def load_pool(rule):
    """Boards the older generator already collected for this rule, plus - for the taxi
    world - the levels that cannot be solved without driving a taxi, which teach the
    mechanic and are put at the head of that world."""
    names = [rule, "taxi_feature"] if rule == "taxi" else [rule]
    feature = set()
    boards = []
    for name in names:
        path = TOOLS / f".pool_play_{name}.json"
        if not path.exists():
            continue
        for par, blocks in json.loads(path.read_text()):
            boards.append((par, blocks))
            if name == "taxi_feature":
                feature.add(gen.signature(blocks))
    return boards, feature


def dedupe(pools):
    seen = set()
    shapes = []
    clean = {}
    for par in sorted(pools):
        for blocks in pools[par]:
            if not inside(blocks):
                continue
            # a goal car with a clear run to its exit is no puzzle at all, so a board that
            # would let one leave in a single drag is never put into a world
            if gen.goal_leaves_at_once(blocks):
                continue
            key = gen.signature(blocks)
            if key in seen:
                continue
            board_shape = shape(blocks)
            if near_copy(board_shape, shapes):
                continue
            seen.add(key)
            shapes.append(board_shape)
            clean.setdefault(par, []).append(blocks)
    return clean


def in_band(pools, band):
    low, high, _ = band_limits(band)
    return [(par, blocks) for par in range(low, high + 1) for blocks in pools.get(par, [])]


def additions(blocks, rng):
    """Every board one car heavier than `blocks`, in a shuffled order."""
    occupied = set()
    for block in blocks:
        occupied.update(gen.cells_of(block))
    free = [(row, col) for row in range(gen.SIZE) for col in range(gen.SIZE)
            if (row, col) not in occupied]
    rng.shuffle(free)
    for (row, col) in free:
        for length in (2, 3, 4):
            for horizontal in (True, False):
                if horizontal and col + length > gen.SIZE:
                    continue
                if not horizontal and row + length > gen.SIZE:
                    continue
                extra = {"row": row, "col": col, "length": length, "horizontal": horizontal,
                         "color": rng.choice(gen.OTHER_COLOURS)}
                if not gen.fits(occupied, extra):
                    continue
                yield blocks + [extra]


def grow(seed, low, high, rng, deadline, avoid):
    """Add cars to `seed` until its par lands in the band, every step verified. A board the
    world already holds is stepped past, so growth keeps turning up new ones."""
    current = list(seed)
    value = gen.solve(current)
    if value is None or value > high:
        return None
    while True:
        if low <= value <= high and gen.signature(current) not in avoid:
            return value, current
        if time.time() >= deadline or len(current) >= MAX_CARS:
            return None
        stepped = False
        for trial in additions(current, rng):
            if time.time() >= deadline:
                return None
            got = gen.solve(trial)
            if got is None or got <= value or got > high:
                continue
            if gen.signature(trial) in avoid:
                continue
            current, value = trial, got
            stepped = True
            break
        if not stepped:
            return None


def _job(job):
    rule, seed, low, high, seconds, salt, kind, avoid = job
    rng = random.Random(salt)
    deadline = time.time() + seconds
    held = set(avoid)
    if kind == "random":
        layout = gen.LAYOUTS[rule]
        while time.time() < deadline:
            for _ in range(20):
                blocks = layout(rng)
                if gen.goal_leaves_at_once(blocks):
                    continue
                par = gen.solve(blocks)
                if par is not None and low <= par <= high and gen.signature(blocks) not in held:
                    return par, blocks
                if time.time() >= deadline:
                    break
        return None
    return grow(seed, low, high, rng, deadline, held)


def spawn(pools, rule, band, wanted, workers, deadline):
    """Hunt for boards for one band: a flat random search, plus growth from the boards
    closest to the band that the world already has."""
    low, high, _ = band_limits(band)
    held = in_band(pools, band)
    avoid = [gen.signature(blocks) for _, blocks in held]
    seeds = sorted(held, key=lambda item: -item[0])
    if not seeds:
        seeds = sorted(((par, blocks) for par in pools if par < low
                        for blocks in pools[par]), key=lambda item: -item[0])
    jobs = [(rule, None, low, high, JOB_SECONDS, random.randrange(1 << 30), "random", avoid)]
    if band != "easy":
        for par, blocks in seeds[:SEEDS_PER_BAND]:
            jobs.append((rule, blocks, low, high, JOB_SECONDS,
                         random.randrange(1 << 30), "grow", avoid))
    found = []
    with multiprocessing.Pool(workers) as pool:
        for index, result in enumerate(pool.imap_unordered(_job, jobs), 1):
            if result is not None and gen.signature(result[1]) not in set(avoid):
                found.append(result)
                avoid.append(gen.signature(result[1]))
                print(f"    {rule}: {band} board at par {result[0]}"
                      f" ({index}/{len(jobs)} jobs, {wanted - len(found)} still wanted)",
                      flush=True)
                if len(found) >= wanted:
                    pool.terminate()
                    break
            if time.time() >= deadline:
                pool.terminate()
                break
    return found


def pick_band(boards, wanted):
    """Take `wanted` boards from a band, spread evenly over the pars it holds, so the band
    climbs across its whole range instead of sitting at its easiest par. Boards come back in
    par order, which keeps the world's curve climbing."""
    by_par = {}
    for par, blocks in sorted(boards, key=lambda item: item[0]):
        by_par.setdefault(par, []).append(blocks)
    pars = sorted(by_par)
    if not pars:
        return []
    counts = {par: 0 for par in pars}
    taken = 0
    while taken < wanted and any(counts[par] < len(by_par[par]) for par in pars):
        for par in pars:
            if taken >= wanted:
                break
            if counts[par] < len(by_par[par]):
                counts[par] += 1
                taken += 1
    picked = []
    for par in pars:
        picked.extend((par, blocks) for blocks in by_par[par][:counts[par]])
    return picked


def main():
    minutes = 20.0
    workers = max(1, multiprocessing.cpu_count())
    write = False
    report_only = False
    for argument in sys.argv[1:]:
        if argument.startswith("--minutes="):
            minutes = float(argument.split("=", 1)[1])
        elif argument.startswith("--workers="):
            workers = max(1, int(argument.split("=", 1)[1]))
        elif argument == "--write":
            write = True
        elif argument == "--report":
            report_only = True
        else:
            raise SystemExit(f"unknown argument {argument}")

    worlds = read_worlds(LEVEL_FILE.read_text(encoding="utf-8"))
    shape = ", ".join(f"{wanted} {band} ({low}-{high})" for band, low, high, wanted in BANDS)
    print(f"every world: {shape}", flush=True)

    cache = loads_cache()
    deadline = time.time() + minutes * 60.0
    pools = {}
    features = {}
    for world in worlds:
        built = {}
        for level in world["levels"]:
            built.setdefault(level["par"], []).append(level["blocks"])
        extra, feature = load_pool(world["rule"])
        for par, blocks in extra:
            built.setdefault(par, []).append(blocks)
        for key, boards in cache.get(world["rule"], {}).items():
            for blocks in boards:
                built.setdefault(int(key), []).append(blocks)
        pools[world["id"]] = dedupe(built)
        features[world["id"]] = feature

    def short_of(world):
        return {band: max(0, wanted - len(in_band(pools[world["id"]], band)))
                for band, _, _, wanted in BANDS}

    if report_only:
        for world in worlds:
            have = ", ".join(f"{band} {len(in_band(pools[world['id']], band))}"
                             for band, _, _, _ in BANDS)
            print(f"  {world['id']}: {have} (short {sum(short_of(world).values())})",
                  flush=True)
        return 0

    while time.time() < deadline:
        waiting = [world for world in worlds if any(short_of(world).values())]
        if not waiting:
            break
        for world in waiting:
            for band, _, _, _ in BANDS:
                missing = short_of(world)[band]
                if missing <= 0 or time.time() >= deadline:
                    continue
                print(f"  {world['id']}: {missing} more {band} board(s) wanted", flush=True)
                found = spawn(pools[world["id"]], world["rule"], band, missing, workers,
                              min(deadline, time.time() + 150.0))
                if not found:
                    continue
                bucket = cache.setdefault(world["rule"], {})
                for par, blocks in found:
                    bucket.setdefault(str(par), []).append(blocks)
                    pools[world["id"]].setdefault(par, []).append(blocks)
                saves_cache(cache)

    left = {world["id"]: short_of(world) for world in worlds}
    if any(any(counts.values()) for counts in left.values()):
        for world in worlds:
            if any(left[world["id"]].values()):
                print(f"  {world['id']}: still short {left[world['id']]}", flush=True)
        print("run me again to keep growing boards", flush=True)
        return 1 if write else 0

    if not write:
        print("boards are all in hand - run again with --write to rebuild the levels", flush=True)
        return 0

    rebuilt = []
    for world in worlds:
        available = pools[world["id"]]
        picked = []
        for band, _, _, wanted in BANDS:
            boards = in_band(available, band)
            if world["rule"] == "taxi" and band == "easy":
                # the taxi levels that cannot be solved without a taxi come first
                boards.sort(key=lambda item: (item[0], 0 if gen.signature(item[1]) in features[world["id"]] else 1))
            picked.extend(pick_band(boards, wanted))
        names = [level["name"] for level in world["levels"]]
        rebuilt.append(gen.emit(world["id"], world["name"], world["rule"], world["stars"],
                                picked, names))
        print(f"  {world['id']} pars: {[par for par, _ in picked]}", flush=True)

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
        *rebuilt,
        "\t]",
    ]) + "\n"
    LEVEL_FILE.write_text(body, encoding="utf-8")
    print("wrote", LEVEL_FILE, flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
