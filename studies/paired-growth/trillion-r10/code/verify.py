"""Build the public results from the archived physical records. Python 3.11+."""
from pathlib import Path
import csv, hashlib, json, subprocess, sys, tarfile, tempfile

code = Path(__file__).resolve().parent
base = code.parent
sys.path.insert(0, str(code))
from analysis import (check, filehash, read, rows, output, put, decode, load_bytes,
                      classify, history, count_rows, LIMIT)
from approaches import approaches
from crossings import render
from viewer import viewer


def unpack(root):
    with tarfile.open(base / "evidence.tar.xz", "r:xz") as archive:
        for member in archive:
            dst = root / member.name
            check(member.isfile() and root in dst.resolve().parents, member.name)
            dst.parent.mkdir(exist_ok=True, parents=True)
            with dst.open("xb") as f:
                f.write(archive.extractfile(member).read())
    sums = (root / "SHA256SUMS").read_text().splitlines()
    check(len(sums) == 364, "incomplete raw manifest")
    for line in sums:
        h, name = line.split()
        check(filehash(root / name) == h, name)


def validate_prefix(src):
    # Recheck the early 45 and 8 write exceptions and the original streak.
    ev = {r["side"]: r for r in rows(src / "events.csv")}
    reads = {int(r["side"]): r["reads"] for r in read(src / "reads.csv")}
    for s in range(29, 148, 2):
        fields = {k: decode(ev[k], load_bytes(src, ev[k])) for k in (s-1, s, s+1)}
        test, _, _ = classify(s, ev, fields, reads[s], 10**11)
        if s < 33:
            check(test["observed_writes"] == {29: 45, 31: 8}[s] and
                  not test["two_write"], s)
        else:
            check(test["verdict"] == "PASS" and test["inset"] == 10, s)


def generate(root, out):
    src = root / "input"
    raw = root / "raw"
    validate_prefix(src)
    es, fields, readings, checks, last = history(raw, src)
    final = checks[-1]
    check(final["clock"] == LIMIT and final["side"] == 152, "horizon")
    cross, writes, traces = count_rows(es, fields, readings, LIMIT)
    check([r["side"] for r in cross] == [149, 151] and
          all(r["verdict"] == "PASS" and r["observed_two"] and r["inset"] == 10
              for r in cross), "streak")
    d = out / "dataset"
    d.mkdir()
    approaches(es, fields, cross, d)
    output(d / "checkpoints.csv", checks)
    output(d / "arrivals.csv", [
        dict(**{k: v for k, v in r.items() if k not in ("bytes", "offset")},
             from_previous=r["t"] - es[s-1]["t"])
        for s, r in es.items() if s >= 148])
    output(d / "crossings.csv", cross)
    output(d / "writes.csv", writes)
    with (d / "windows.csv").open("x", newline="") as f:
        w = csv.writer(f)
        w.writerow("side t x y heading read turn before_next_expansion".split())
        for s, trace in traces.items():
            for t, x, y, h, c, letter in trace:
                w.writerow((s, t, x, y, h, c, letter, int(t < es[s+1]["t"])))
    put(d / "summary.json", dict(horizon=LIMIT, chunks=len(checks)-1, final=final,
        first_arrivals=max(es)-148, completed_pairs=len(cross), verdicts={"PASS": len(cross)}))
    for script in ("home.py", "contact.py", "chart.py"):
        subprocess.run([sys.executable, "-IB", str(code / script), str(root)],
                       cwd=out, check=True)
    viewer(d, src, raw, out / "replay.html")
    render(d, out / "crossings.html")
    for p in d.glob("*.csv"):
        p.write_bytes(p.read_bytes().replace(b"\r\n", b"\n"))


def main():
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp).resolve()
        unpack(root)
        if len(sys.argv) == 3 and sys.argv[1] == "--build":
            out = Path(sys.argv[2]).resolve()
            out.mkdir()
        else:
            check(len(sys.argv) == 1, "usage: verify.py [--build fresh_directory]")
            out = root / "check"
            out.mkdir()
        generate(root, out)
        if len(sys.argv) == 1:
            for p in sorted(out.rglob("*")):
                if p.is_file():
                    name = p.relative_to(out)
                    check(filehash(p) == filehash(base / name), name)
            print("Matched the derived tables and three viewers. Swift is a separate check.")


if __name__ == "__main__":
    main()
