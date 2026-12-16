"""Name all transported crossings and split the end-board bound by column."""

import re, sys
from pathlib import Path
from propose import preamble, join


def generate(root):
    indices = []
    for i in range(6):
        s = (root / f"Edges{i}.lean").read_text()
        indices.extend(
            int(j) for j in re.findall(r"^theorem crossing(\d+) : ", s, re.M)
        )
    assert indices == sorted(set(indices)) and indices[0] == 0
    with (root / "Nines.lean").open("w") as f:
        f.write(preamble(["Cap", "Edges5"]))
        names = []
        for i in range(142, 252):
            names.append("col" + str(i))
            f.write(
                f"theorem col{i} : BandCap b19344 {i} {i + 1} := BandCap.checked (by decide +kernel)\n"
            )
        chain = join(names, "BandCap.join")
        f.write(f"""theorem cap : limited (inflate b19344) :=
  BandCap.all {chain}
""")
        terms = [f"(Interval.follow enter{i} rfl crossing{i})" for i in indices]
        chain = join(terms, "Interval.join")
        f.write(f"""theorem reads : Interval b0 b19344 0 0 19344 480 :=
  {chain}

theorem oldAtMostEight (i : Nat) (late : clock 0≤i) : lowRead (run w blankWalk i) :=
  Interval.all reads cap i late
end StripMotion.Triangle
#print axioms StripMotion.Triangle.oldAtMostEight
""")


if __name__ == "__main__":
    generate(Path(sys.argv[1]))
