"""Optional slow reconstruction from blank on a 64-bit host, preserving all supplied files."""

from pathlib import Path
import subprocess as sp, sys, csv, shutil

w = sys.argv[1]
assert w in {a["rule"] for a in csv.DictReader(open("depth/predictions.csv"))}
p = Path(sys.argv[2]).resolve()
p.mkdir(parents=True)
for d in ("anchors", "baseline", "new"):
    (p / d).mkdir()


def run(*a):
    sp.run(a, check=True)


def txt(f):
    return Path(f).read_text().splitlines()


lines = txt(Path("depth/anchors") / w)
(p / "to12").write_text("".join(" ".join(s.split()[:6]) + "\n" for s in lines[:73]))
run("build/depth", w, p / "to12", p / "baseline" / w, "1000000000000")
assert txt(p / "baseline" / (w + ".samples")) == lines[:73]
shutil.copy("depth/join.txt", p / "join.txt")
records = Path("depth/records")
obs = txt(records / (w + ".samples"))
done = txt(records / (w + ".done"))
stop = int(done[0].split()[1])
# Make the recorded actual stop a requested endpoint for this separate run.
rows = [q for q in lines if int(q.split()[0]) <= stop]
if int(rows[-1].split()[0]) < stop:
    rows.append(str(stop) + " 0 0 0 0 0 0 0 0 0 0")
(p / "anchors" / w).write_text("\n".join(rows) + "\n")
run("build/batch", p / "anchors", p / "new", p / "baseline", str(stop), w)
new = txt(p / "new" / (w + ".samples"))
assert new[: len(obs)] == obs
got = txt(p / "new" / (w + ".done"))
assert got[0] == done[0]
if done[0].startswith("verified_highway"):
    assert got[1] == done[1]
print(w, "all archived observations and stop reproduced")
