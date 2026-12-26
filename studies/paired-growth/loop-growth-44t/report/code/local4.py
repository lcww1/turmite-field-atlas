"""Exploratory diagnostic. When did the four-move Q to P bypass disappear?"""

from prospective28 import *
from arcs28 import poses
from waits import catalog, chain, home
from observe import save


def earlier(old):
    for k in ["21", "22", "23", "24", "old", "new"]:
        src = (
            old / "reference" / ("archive-" + k)
            if k.isdigit()
            else old / ("reference" if k == "old" else "data")
        )
        shared = {
            int(r["trial"])
            for r in read(old / "data" / (k + "-waits.csv"))
            if int(r["start_together"])
        }
        for i, r, d, *_ in catalog(src):
            if i in shared:
                yield k, i, r, d


def current(folder):
    windows = {(q["group"], int(q["trial"])): q for q in read(folder / "windows.csv")}
    with (folder / "frozen.bin").open("rb") as f:
        while line := f.readline():
            info = json.loads(line)
            d = f.read(20064)
            if info["stage"] == "O" and info["shared"]:
                g, i = info["group"], info["trial"]
                yield g, i, windows[g, i], d


def check(job):
    g, i, r, d, a = job
    x, y, k = key(r)
    dx, dy = D[k]
    t = int(r["after_open"])
    until = int(a["end"] if a else r["through"])
    p, q = poses(r)
    cycle = chain.ring(d, q)
    need(p in cycle)
    arg = f"{t} {until} {ix(x, y)} {ix(x - dx, y - dy)} {k}\n".encode() + d
    folder = Path("work/local4-results")
    folder.mkdir(exist_ok=True)
    path = (
        folder
        / hashlib.sha256(Path("report/code/local4.cpp").read_bytes() + arg).hexdigest()
    )
    if not path.exists():
        path.write_bytes(
            subprocess.check_output(["nice", "-n", "16", "work/local4"], input=arg)
        )
    first, last, total, on, gain, loss, begin, latest = map(
        int, path.read_bytes().split()
    )
    need(first == int(cycle.index(p) == 4) and first + gain == last + loss)
    ends = int(bool(loss) and latest == until and bool(a))
    if a:
        need(not last and ends == int(int(a["qp"]) == 4))
    return dict(
        group=g,
        trial=i,
        x=x,
        y=y,
        rotation=k,
        opening=t,
        until=until,
        separated=int(bool(a)),
        trips=total,
        protected=on,
        initial=first,
        final=last,
        gains=gain,
        losses=loss,
        first_loss=begin,
        last_loss=latest,
        final_loss=ends,
        earlier_losses=loss - ends,
    )


def run(archive=False, live=False):
    folder = Path("work/preview") if live else P
    trips = list(earlier(Path(sys.argv[-1])) if archive else current(folder))
    arcs = read(P / "earlier-arcs.csv" if archive else folder / "arcs.csv")
    idx = {(r["group"], int(r["trial"])): r for r in arcs}
    jobs = [(g, i, r, d, idx.get((g, i))) for g, i, r, d in trips]
    with ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(check, jobs))
    need(sum(q["separated"] for q in results) == len(idx))
    for g in ["previous"] if archive else ["main", "extra"]:
        s = [r for r in results if archive or r["group"] == g]
        print(
            g,
            len(s),
            {
                k: sum(r[k] for r in s)
                for k in [
                    "initial",
                    "separated",
                    "trips",
                    "protected",
                    "gains",
                    "losses",
                    "final_loss",
                    "earlier_losses",
                ]
            },
        )
    if archive:
        (LOCK / "earlier-opening.bin").write_bytes(b"".join(d for g, i, r, d in trips))
    if not live:
        save("earlier-local.csv" if archive else "local.csv", results)
    else:
        import csv

        with (folder / "local.csv").open("w") as f:
            w = csv.DictWriter(f, fieldnames=results[0], lineterminator="\n")
            w.writeheader()
            w.writerows(results)


if __name__ == "__main__":
    run("--earlier" in sys.argv, "--live" in sys.argv)
