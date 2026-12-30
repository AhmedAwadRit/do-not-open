"""Exact totals of the ending coverage. python tools/coverage.py [--missing COLUMN]

Reads docs/production/ENDING_COVERAGE.csv and compares it with game/core/endings.gd and walkthroughs.gd.
Exit code 1 if the table is behind the game: then run  bash tools/gd.sh --headless --script res://tests/inventory.gd
"""
import csv
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
REVIEWS = ["played in picture test", "model review", "material review", "animation review", "lighting review", "audio review", "story review", "save progression"]


def ids_in_game():
    text = (ROOT / "game/core/endings.gd").read_text(encoding="utf-8")
    return re.findall(r'_add\(out, d, b, "(\w+)"', text)


def main():
    with open(ROOT / "docs/production/ENDING_COVERAGE.csv", encoding="utf-8", newline="") as f:
        everything = list(csv.DictReader(f))
    rows = [r for r in everything if r["number"] != "gone"]
    if "--missing" in sys.argv:
        column = sys.argv[sys.argv.index("--missing") + 1]
        for r in rows:
            if r[column] in ("", "not reviewed", "no"):
                print(r["number"], r["id"], r["title"])
        return 0

    game, table = ids_in_game(), [r["id"] for r in rows]
    print(f"endings in the game          {len(game)}")
    print(f"endings in the table         {len(table)}")
    print(f"with a walkthrough           {sum(r['walkthrough exists'] == 'yes' for r in rows)}")
    print(f"reached in the rules test    {sum(r['reached in rules test'] == 'yes' for r in rows)}")
    for column in REVIEWS:
        n = sum(r[column] not in ("", "not reviewed", "no") for r in rows)
        print(f"{column:<28} {n}")
    print(f"with an evidence file        {sum(bool(r['evidence file']) for r in rows)}")
    print(f"with defects written down    {sum(bool(r['remaining defects']) for r in rows)}")
    print("status                       " + ", ".join(f"{k} {n}" for k, n in Counter(r["status"] or "empty" for r in rows).most_common()))
    print("by drawer                    " + ", ".join(f"{k} {n}" for k, n in Counter(r["drawer"] for r in rows).items()))
    if len(everything) > len(rows):
        print(f"no longer in the game        {len(everything) - len(rows)}")
    behind = sorted(set(game) ^ set(table))
    if behind:
        print("THE TABLE IS BEHIND: " + ", ".join(behind))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
