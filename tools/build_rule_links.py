"""Pair the frozen short sweep with live coverage links. No labels are updated."""
import argparse
import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data/short-sweep"
ATLAS = "https://lcww1.github.io/turmite-highway-atlas/coverage.html#"


def index():
    with (DATA / "rules.csv").open(newline="") as stream:
        rules = list(csv.DictReader(stream))
    words = {r["rule"] for r in rules}
    if len(words) != len(rules) or any(not w.startswith("L") or set(w) - set("LR") for w in words):
        raise ValueError("Expected unique L-first literal rules")
    lines = ["# The short sweep and subsequent evidence", "",
             "The middle columns reproduce the original [physical stops](rules.csv). "
             "Follow a literal rule to see its current Highway Atlas classification. "
             "The link preserves the starting phase. A compact finish leaves later behaviour open.", "",
             "For example, [LRRLRLLR](replication/exit/) entered a highway after the original study ended.", "",
             "[Induction on LRL return radius](induction/) forces radius at least seven in every 3,636,021 moves. [Boundary proof](induction/six/) · [What a cap of seven would require](induction/seven/) · [How often earlier writes must be replaced](induction/seven/renewal/) · [Lifetime and upper bounds](induction/seven/renewal/upper/) · [One to four crossings](induction/seven/renewal/upper/short/).", "",
             "[First returns](excursions/) give age and width bounds that hold at arbitrarily late times.", "",
             "[Short powers and onset bounds](short-powers/) extend the four deep hunts and compare five slow phases.", "",
             "[Five earlier exclusions](exclusions/) include a late column sweeper and four expanding walks. "
             "The [finite-seed theorem](https://github.com/lcww1/turmite-lean/tree/a6182cffaedc56688d76156540d62d51bbbc6fb7/studies/delayed) "
             "adds logarithmic growth for LLLRR, LLLLLRR, LLLLRRL and LLLRRLL.", "",
             "The [open-problem register](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#short-rules) "
             "keeps all 157 original entries, including the four repeated spellings omitted from this sweep. "
             "On 31 December 2026, 148 spellings representing 144 primitive roots remain open.", "",
             "| Literal rule | Original label | Moves at stop |",
             "|---|---|---:|"]
    for r in sorted(rules, key=lambda z: (len(z["rule"]), z["rule"])):
        w = r["rule"]
        lines.append(f'| [{w}]({ATLAS}{w}) | {r["final"]} | {int(r["moves"]):,} |')
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    target = DATA / "current-evidence.md"
    expected = index()
    if parser.parse_args().check:
        if target.read_text() != expected:
            raise SystemExit("Regenerate the rule links with tools/build_rule_links.py")
    else:
        target.write_text(expected)
